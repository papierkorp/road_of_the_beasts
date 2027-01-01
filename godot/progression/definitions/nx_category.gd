class_name NxCategory
extends RefCounted
## Which category a skill or a node belongs to, by what it adds (docs/battle/monsters.md §9): “group/part”, one of
## `BattleTerms.CATEGORIES`, the main one first, at most a second of another group. A skill names its own in its file
## (`NxSkill.category`), the words of a mark have theirs in `NxBasics.CATEGORY`; passives and the rest stand here.

## A passive (`BattleTerms.TRAITS`) → its categories.
const TRAITS := {
	&"updraft": "movement/steps", &"runfirst": "movement/runs", &"smooth": "movement/steps", &"deepsoil": "protection/unmoved",
	&"firstspark": "attack/larger", &"breeze": "movement/steps", &"wetfeet": "movement/steps", &"cairn": "terrain/block",
	&"sapling": "protection/hp", &"burrs": "attack/damage", &"warmup": "tempo/speed", &"dusk": "protection/immune",
	&"opensky": "movement/steps", &"ghostwalk": "movement/steps", &"irongarden": "attack/damage", &"stormspeed": "tempo/speed",
	&"shareddark": "protection/immune", &"rubbled": "attack/damage",
	&"statuepush": "statue/guard", &"statuepull": "statue/guard",
	&"brood": "statue/sooner", &"pursuit": "movement/steps", &"suction": "hindering/hold",
	&"lastcall": "statue/sooner tempo/uses",
	&"bodiless": "protection/immune",
	&"evasive": "protection/immune", &"relentless": "tempo/uses",
	&"flowstep": "movement/steps",
	&"sure": "protection/unmoved", &"surefoot": "protection/less", &"eager": "tempo/ap",
	&"hunt": "tempo/uses",
	 &"overgrowth": "attack/larger",
	 &"everhot": "attack/larger",
	&"trample": "others/push", &"seedflight": "movement/steps",
	&"wellspring": "tempo/ap",

	&"relight": "statue/sooner",
}
## The upgrades of the Seal have none: kinds of Seal take their place (T97).
const TAMER_PASSIVES := {
	&"first": "tempo/speed", &"head": "tempo/ap", &"slot": "tempo/uses", &"bond": "tempo/uses", &"opening": "tempo/uses",
	&"quick": "tempo/uses",
}
## `all` is more of what the skill itself is.
const TAMER_FLAGS := {&"fresh": "tempo/uses", &"again": "tempo/uses", &"all": "", &"firm": "protection/unmoved", &"any": "others/places", &"hush": "hindering/attacks"}
## An effect that is always the same thing, whatever skill or Statue it changes.
const EFFECTS := {
	"hp": "protection/hp", "ap": "tempo/ap", "movement": "movement/steps", "speed": "tempo/speed",
	"cost": "tempo/cheaper", "uses": "tempo/uses", "hits": "attack/damage",
	"copies": "statue/copies", "copy_rounds": "statue/sooner", "power": "statue/guard",
}
## What an attack does as it is announced, and what a Copy does to who fells it (`NxUnit.felled`).
const ANNOUNCES := {"pull": "others/pull", "push": "others/push", "hold": "hindering/hold", "slow": "hindering/slow", "turn": "hindering/attacks", "statue": "statue/guard"}
const FELLED := {"damage": "attack/damage", "home": "others/places", "onto": "others/places"}
## Skills whose `damage` is no damage but how much of their own thing they give.
const NO_DAMAGE: Array[StringName] = [&"rally"]


## The categories of a node of a monster's or the tamer's tree, one or two, each with another sign; empty only when something is not
## sorted.
static func of(n: Dictionary) -> Array[StringName]:
	if n.has("pool"):
		return NxBasics.category(n)
	if EFFECTS.has(n.effect):
		return _list(EFFECTS[n.effect]) if not (n.value is int and n.value < 0) else [] as Array[StringName]      # what it costs is no category
	match n.effect:
		"learn": return NxContent.skill(StringName(n.target)).category if NxContent.skill(StringName(n.target)) != null else NxContent.tamer_skill(StringName(n.target)).category
		"trait": return _list(TRAITS.get(StringName(n.target), ""))
		"passive": return _list(TAMER_PASSIVES.get(StringName(n.value), ""))
		"announce", "felled":
			var words: Dictionary = ANNOUNCES if n.effect == "announce" else FELLED
			for key: String in n.value:
				if words.has(key):
					return _list(words[key])
	var sk := NxContent.tamer_skill(StringName(n.get("target", "")))      # an upgrade of a tamer skill: the sign of that first
	return [] as Array[StringName] if sk == null or sk.category.is_empty() else BattleTerms.joined([sk.category[0]], _changed(sk, n))


static func group(category: StringName) -> StringName:
	return StringName(String(category).get_slice("/", 0))


static func _changed(sk: NxSkill, n: Dictionary) -> Array[StringName]:
	var own: Array[StringName] = [sk.category[0]]
	match n.effect:
		"push": return _list("others/push")
		"damage": return own if sk.kind in NO_DAMAGE else _list("attack/damage")
		"flag": return own if TAMER_FLAGS.get(StringName(n.value), "") == "" else _list(TAMER_FLAGS[StringName(n.value)])
		"shape": return _list("attack/larger") if group(own[0]) == &"attack" else own
	return own


static func _list(words: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for w in words.split(" ", false):
		out.append(StringName(w))
	return out


## Every node there is, once: [the node, who has it, whether the tamer has it], those of the tamer last; the upgrades of the Seal are left out.
static func everything() -> Array[Array]:
	var out: Array[Array] = []
	for id in NxBasics.all_basics():
		out.append([NxContent.learn_node(id), "Basic skills", false])
	for id in NxContent.pool_ids():
		for n in NxContent.pool_nodes(id):
			out.append([n, NxBasics.pool_name(id), false])
	for e in NxStats.BODY:                     # sorted by the stat it is for
		out.append([{name = NxStats.body_text(e), effect = e.favours, value = e.gives[e.favours]}, "Body", false])
	for id in NxContent.species_ids():
		for n in NxContent.pool_nodes(id):
			out.append([n, NxContent.species(id).display_name, false])
	for id in NxContent.tamer_skill_ids():
		out.append([{id = "learn_%s" % id, name = NxContent.tamer_skill(id).display_name, needs = "", effect = "learn", target = String(id), value = 0}, "Tamer", true])
	for n in NxContent.tamer_nodes():
		if not String(n.id).begins_with("seal"):
			out.append([n, "Tamer", true])
	return out
