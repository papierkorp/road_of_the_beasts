class_name NxCategory
extends RefCounted
## Which category a skill or a node belongs to, by what it adds (docs/battle/monsters.md §9): “group/part”, one of
## `BattleTerms.CATEGORIES`, the main one first, at most a second of another group. A skill names its own in its file
## (`NxSkill.category`), an upgrade only where it gives something else than its effect says (`category` in the upgrade);
## passives and what a skill does besides stand here.

## A passive (`BattleTerms.TRAITS`) → its categories.
const TRAITS := {
	&"updraft": "movement/steps", &"runfirst": "movement/runs", &"smooth": "movement/steps", &"deepsoil": "protection/unmoved",
	&"firstspark": "attack/larger", &"breeze": "movement/steps", &"wetfeet": "movement/steps", &"cairn": "terrain/block",
	&"sapling": "protection/hp", &"burrs": "attack/damage", &"warmup": "tempo/speed", &"dusk": "protection/immune",
	&"opensky": "movement/steps", &"ghostwalk": "movement/steps", &"irongarden": "attack/damage", &"stormspeed": "tempo/speed",
	&"shareddark": "protection/immune", &"rubbled": "attack/damage",
	&"statuepush": "statue/guard", &"statuepull": "statue/guard",
	&"brood": "statue/sooner", &"pursuit": "movement/steps", &"suction": "hindering/hold",
	&"burstout": "attack/damage others/push",
	&"lastcall": "statue/sooner tempo/uses",
	&"bodiless": "protection/immune", &"bloodscent": "attack/damage",
	&"grip": "attack/damage",
	&"evasive": "protection/immune", &"steadfast": "protection/immune", &"relentless": "tempo/uses",
	&"flowstep": "movement/steps",
	&"sure": "protection/unmoved", &"eager": "tempo/ap",
	&"monolith": "protection/less", &"hunt": "tempo/uses", &"firstblow": "tempo/uses",
	&"restless": "tempo/uses", &"overgrowth": "attack/larger",
	&"bankedheat": "protection/unmoved",
	&"kilnwall": "protection/less", &"everhot": "attack/larger",
	&"anchored": "protection/unmoved", &"trample": "others/push", &"seedflight": "movement/steps",
	&"wellspring": "tempo/ap",
	&"tollspare": "others/push", &"tollpin": "hindering/hold",
	&"flightpush": "others/push", &"flighthaste": "tempo/speed",
	&"relight": "statue/sooner",
}
## What a skill does besides (`BattleTerms.ALSO`) → its categories; empty: more of what the skill itself is.
const ALSO := {
	&"fromstatue": "statue/guard",
	&"lead": "movement/steps",
	&"glide": "movement/steps",
	&"hold": "hindering/hold", &"block": "terrain/block",
	&"rouse": "tempo/ap",
	&"held": "attack/damage", &"through": "attack/larger",
	&"ward": "protection/immune",
	&"atstatue": "statue/guard", &"atboth": "attack/larger", &"atcopies": "attack/larger", &"holdround": "hindering/hold",
	&"twice": "tempo/uses",
	&"pilfer": "hindering/steal", &"flarefall": "attack/damage",
	&"advance": "movement/leaps",
	&"triumph": "tempo/ap",
	&"stoop": "movement/leaps",
	&"splash": "attack/larger",
	&"spreads": "attack/larger",
	&"crossed": "attack/larger",
	&"carries": "others/push",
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
## What an attack does as it is announced (`NxSkill.announces`), and what a Copy does to who fells it (`NxUnit.felled`).
const ANNOUNCES := {"pull": "others/pull", "push": "others/push", "hold": "hindering/hold", "slow": "hindering/slow", "turn": "hindering/attacks", "statue": "statue/guard"}
const FELLED := {"damage": "attack/damage", "home": "others/places", "onto": "others/places"}
## Skills whose `damage` is no damage but how much of their own thing they give.
const NO_DAMAGE: Array[StringName] = BattleTerms.SELF_KINDS + ([&"rally"] as Array[StringName])


## The categories of a node of a monster's or the tamer's tree, one or two, each with another sign; empty only when something is not
## sorted. An upgrade of an own skill has the sign of that skill first, as those of the basic skills have.
static func of(n: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	var on := NxContent.skill(StringName(n.get("on", n.get("target", "")))) if not n.get("effect", "") in ["learn", "trait"] or n.has("on") else null
	if on != null and on.kind != &"passive" and not on.category.is_empty():
		out.append(on.category[0])
	for part: Dictionary in [n] + n.get("more", []).filter(func(m: Dictionary) -> bool: return not (m.get("value") is int and m.value < 0)):      # what it costs is no category
		out = BattleTerms.joined(out, _part(part))
	return out


static func group(category: StringName) -> StringName:
	return StringName(String(category).get_slice("/", 0))


static func _part(n: Dictionary) -> Array[StringName]:
	if n.has("category"):
		return _list(n.category)
	if n.has("pool"):
		return NxBasics.category(n)
	if EFFECTS.has(n.effect):
		return _list(EFFECTS[n.effect])
	match n.effect:
		"trait": return _list(TRAITS.get(StringName(n.target), ""))
		"passive": return _list(TAMER_PASSIVES.get(StringName(n.value), ""))
		"announce", "felled":
			var words: Dictionary = ANNOUNCES if n.effect == "announce" else FELLED
			for key: String in n.value:
				if words.has(key):
					return _list(words[key])
	var id := StringName(n.get("target", ""))
	var sk := NxContent.skill(id) if NxContent.skill(id) != null else NxContent.tamer_skill(id)
	if sk == null or sk.category.is_empty():
		return []
	var own: Array[StringName] = [sk.category[0]]
	match n.effect:
		"learn": return sk.category
		"push": return _list("others/pull" if sk.push < 0 else "others/push")
		"damage": return own if sk.kind in NO_DAMAGE else _list("attack/damage")
		"also", "twist", "flag":
			var words: Dictionary = TAMER_FLAGS if n.effect == "flag" else ALSO
			if not words.has(StringName(n.value)):
				return []
			return own if words[StringName(n.value)] == "" else _list(words[StringName(n.value)])
		"shape", "larger", "reach":
			if group(own[0]) == &"attack":
				return _list("attack/larger")
			return _list("movement/runs") if n.effect == "reach" and sk.kind == &"dash" else own
	return []


static func _list(words: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for w in words.split(" ", false):
		out.append(StringName(w))
	return out


## Every node there is, once: [the node, who has it, whether the tamer has it], those of the tamer last; the upgrades of the Seal are left out.
static func everything() -> Array[Array]:
	var out: Array[Array] = []
	var whose := {}                           # a skill → who has it
	for id in NxContent.species_ids():
		if NxContent.species(id).signature != &"":
			whose[NxContent.species(id).signature] = NxContent.species(id).display_name
	for id in NxContent.kin_ids() + NxContent.element_ids():
		for n in NxBasics.nodes(id):
			out.append([n, NxContent.tree_name(id), false])
			if n.effect == "learn":
				whose.erase(StringName(n.target))
	for id: StringName in whose:
		out.append([NxContent.learn_node(id), whose[id], false])
	for e in NxStats.BODY:                     # sorted by the stat it is for
		out.append([{name = NxStats.body_text(e), effect = e.favours, value = e.gives[e.favours]}, "Body", false])
	for id in NxContent.species_ids():
		for n in NxContent.own_nodes(NxContent.species(id)):
			out.append([n, NxContent.species(id).display_name, false])
	for id in NxContent.tamer_skill_ids():
		out.append([{id = "learn_%s" % id, name = NxContent.tamer_skill(id).display_name, needs = "", effect = "learn", target = String(id), value = 0}, "Tamer", true])
	for n in NxContent.tamer_nodes():
		if not String(n.id).begins_with("seal"):
			out.append([n, "Tamer", true])
	return out
