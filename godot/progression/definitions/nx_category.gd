class_name NxCategory
extends RefCounted
## Which category a skill or a node belongs to, by what it adds (docs/battle/monsters.md §9): “group/part”, one of
## `BattleTerms.CATEGORIES`, the main one first, at most a second of another group. A skill names its own in its file
## (`NxSkill.category`), an upgrade only where it gives something else than its effect says (`category` in the upgrade);
## passives and what a skill does besides stand here.

## A passive (`BattleTerms.TRAITS`) → its categories.
const TRAITS := {
	&"heavy": "protection/unmoved", &"braced": "protection/immune", &"aloft": "movement/steps protection/unmoved",
	&"runup": "movement/runs", &"flyby": "movement/steps", &"planted": "tempo/ap", &"roots": "attack/larger",
	&"brood": "statue/sooner", &"pursuit": "movement/steps", &"suction": "hindering/hold",
	&"strongarm": "tempo/cheaper others/push", &"shedward": "protection/immune", &"fullrun": "movement/runs attack/damage",
	&"highflight": "tempo/uses movement/leaps", &"skydance": "movement/steps", &"pin": "attack/damage hindering/hold",
	&"shieldwall": "protection/unmoved tempo/uses", &"entangle": "attack/damage hindering/hold", &"manyrunners": "tempo/uses",
	&"deeproots": "tempo/cheaper", &"flicker": "tempo/uses others/places", &"phase": "tempo/uses protection/immune",
	&"ghoststep": "movement/steps hindering/hold", &"pack2": "tempo/cheaper others/push", &"split3": "statue/copies",
	&"burstout": "attack/damage others/push", &"overrun": "attack/damage others/push", &"longchase": "movement/steps",
	&"deadweight": "attack/damage hindering/hold", &"widesuction": "hindering/hold", &"veil": "protection/immune",
	&"veilcall": "protection/immune", &"ashes": "tempo/ap", &"retaliation": "tempo/ap", &"bodyguard": "statue/guard",
	&"splinter": "others/push", &"farcall": "statue/sooner", &"lastcall": "statue/sooner tempo/uses", &"freshcall": "tempo/ap",
	&"wrath": "attack/damage", &"bodiless": "protection/immune movement/steps", &"bloodscent": "attack/damage",
	&"grip": "attack/damage", &"juggernaut": "others/push attack/damage", &"stubborn": "tempo/ap", &"raptor": "tempo/ap",
	&"evasive": "protection/immune", &"steadfast": "protection/immune", &"fierce": "attack/damage", &"relentless": "tempo/uses",
	&"stride": "movement/steps", &"sure": "protection/unmoved", &"eager": "tempo/ap", &"fixedpoint": "hindering/attacks",
	&"monolith": "protection/less", &"sting": "attack/damage", &"hunt": "tempo/uses", &"firstblow": "tempo/uses",
	&"reserve": "tempo/ap", &"restless": "tempo/uses", &"overgrowth": "attack/larger", &"flutter": "movement/steps",
	&"flutter2": "movement/steps", &"petalveil": "protection/immune", &"chorus": "tempo/speed", &"choir": "tempo/ap",
	&"supple": "tempo/ap movement/steps", &"flowfed": "tempo/ap protection/unmoved", &"bouldered": "protection/unmoved",
	&"boulderskin": "protection/less", &"pearl": "tempo/ap", &"pearl2": "tempo/ap", &"clamshut": "protection/immune",
	&"firststep": "movement/steps", &"firststep2": "movement/steps", &"riptide": "movement/steps", &"riptide2": "movement/steps",
	&"feast": "protection/hp tempo/ap", &"plate": "protection/immune", &"plateshare": "protection/immune",
	&"ringing": "hindering/steal", &"slipstream": "tempo/ap", &"slipstream2": "tempo/ap", &"mistbody": "protection/immune",
	&"dowry": "protection/hp", &"longveil": "terrain/flow", &"flowspeed": "tempo/speed", &"nightbloom": "tempo/ap",
	&"nightdrift": "movement/steps", &"earlydusk": "tempo/ap", &"mourning": "protection/hp", &"wake": "tempo/ap",
	&"mournall": "protection/hp", &"carrion": "tempo/ap", &"carrion2": "tempo/ap", &"carrionfeast": "tempo/ap",
	&"ironmane": "protection/less", &"manehold": "protection/unmoved", &"bloodup": "tempo/ap", &"pride": "protection/less",
	&"ironskin": "protection/less", &"onrush": "movement/steps tempo/ap", &"bankedheat": "attack/larger",
	&"kilnwall": "protection/less", &"everhot": "attack/larger", &"strongback": "tempo/ap", &"bearstand": "protection/unmoved",
	&"greatbear": "tempo/ap", &"longsleep": "protection/hp", &"overgrown": "protection/hp", &"idlemoss": "protection/hp",
	&"oldidol": "tempo/ap", &"oldmoss": "protection/hp", &"uncoil": "movement/steps", &"uncoilpush": "others/push",
	&"uncoilap": "tempo/ap", &"prowl": "movement/steps", &"prowlnear": "movement/steps", &"ambush": "tempo/ap",
	&"lastember": "movement/steps", &"emberspeed": "tempo/speed", &"emberlarge": "attack/larger", &"undying": "protection/immune",
	&"slide": "movement/steps", &"longslide": "movement/steps", &"riverborn": "tempo/ap", &"slickfur": "protection/immune",
	&"anchored": "protection/unmoved", &"trample": "others/push", &"seedflight": "movement/steps", &"strucktree": "tempo/ap",
	&"struckspeed": "tempo/speed", &"strucklarge": "attack/larger", &"stillmind": "tempo/speed",
	&"stillguard": "protection/immune", &"insight": "tempo/ap", &"stormfront": "tempo/ap", &"stormwing": "movement/steps",
	&"stormeye": "protection/immune", &"deepwell": "tempo/ap", &"wellspring": "tempo/ap", &"wellhp": "protection/hp",
	&"sharedwell": "tempo/ap", &"glide": "movement/steps", &"tailfeathers": "tempo/speed", &"paperkite": "protection/less",
	&"grasp": "others/pull", &"grasp3": "others/pull", &"graspap": "tempo/ap", &"grasphold": "hindering/hold",
	&"tigerpounce": "movement/leaps", &"tigerpounce2": "movement/leaps", &"tigerpouncefree": "movement/steps",
	&"tigerpounceover": "movement/leaps", &"tollspare": "others/push", &"tollpin": "hindering/hold",
	&"slipstep": "movement/steps", &"hamstring": "hindering/hold", &"halfturn": "others/places hindering/hold",
	&"dizzy": "hindering/attacks", &"snap": "hindering/hold", &"snapwide": "hindering/hold", &"snapslow": "hindering/slow",
	&"jaws": "attack/damage", &"drown": "attack/damage hindering/hold", &"sandward": "protection/immune",
	&"quicksand": "hindering/hold", &"echo": "attack/announced", &"echowide": "attack/larger", &"echo2": "attack/announced",
	&"flightpush": "others/push", &"flighthaste": "tempo/speed", &"haze": "hindering/steal", &"hazewide": "hindering/steal",
	&"hazegain": "tempo/ap", &"pyre": "attack/announced", &"pyrewide": "attack/larger", &"blind": "hindering/hold",
	&"blindslow": "hindering/slow", &"blindall": "hindering/hold", &"farfork": "attack/larger", &"sown": "statue/sooner",
	&"sownap": "tempo/ap", &"sownall": "statue/sooner", &"gatepin": "hindering/hold", &"fairyring": "attack/larger",
	&"fairyring2": "attack/larger", &"ringhold": "hindering/hold", &"bewitch": "hindering/hold", &"witchstep": "movement/steps",
	&"witchsteal": "hindering/steal", &"witchturn": "hindering/attacks", &"digest": "tempo/ap", &"thread": "protection/immune",
	&"threadap": "tempo/ap", &"thread2": "protection/immune", &"threadhold": "attack/damage hindering/hold",
	&"static": "hindering/steal", &"staticslow": "hindering/slow", &"staticdeep": "hindering/steal",
	&"staticwide": "hindering/steal", &"impale": "attack/damage", &"impalehold": "hindering/hold", &"larder": "tempo/ap",
	&"ball": "movement/leaps", &"ballpush": "others/push", &"ballward": "protection/immune", &"gnawap": "tempo/ap",
	&"mound": "statue/sooner", &"shock": "others/push", &"shock2": "others/push", &"shockslow": "hindering/slow",
	&"shockstatue": "others/push", &"rapids": "others/push", &"twopools": "terrain/flow", &"relight": "statue/sooner",
}
## What a skill does besides (`BattleTerms.ALSO`) → its categories; empty: more of what the skill itself is.
const ALSO := {
	&"glow": "attack/larger", &"riposte": "attack/damage", &"sap": "protection/hp", &"gap": "attack/larger",
	&"fork": "attack/larger", &"cover": "terrain/block", &"cover2": "terrain/block", &"divert": "hindering/attacks",
	&"follow": "movement/steps", &"pack": "others/push", &"toward": "terrain/flow", &"bright": "attack/damage",
	&"glide": "movement/steps", &"hale": "protection/hp", &"slow2": "hindering/slow", &"breach": "movement/runs",
	&"broad": "attack/larger", &"surging": "others/push", &"moat": "terrain/flow", &"flank": "attack/damage",
	&"flowunder": "terrain/flow", &"hold": "hindering/hold", &"block": "terrain/block", &"flow": "terrain/flow",
	&"gather": "tempo/ap", &"flowon": "terrain/flow", &"waiting": "attack/damage", &"embers": "attack/damage",
	&"held": "attack/damage", &"through": "attack/larger", &"onward": "attack/larger", &"back": "movement/runs",
	&"ward": "protection/immune", &"oath": "statue/guard", &"pyre": "attack/larger", &"quickest": "attack/larger",
	&"fury": "tempo/uses", &"grows": "attack/larger", &"swallow": "hindering/hold", &"twice": "tempo/uses",
	&"pilfer": "hindering/steal", &"grudge": "attack/damage", &"flarefall": "attack/damage", &"either": "attack/larger",
	&"shatter": "attack/damage", &"corner": "attack/damage", &"windup": "movement/steps", &"momentum": "attack/damage",
	&"chain": "attack/damage", &"kindle": "attack/larger", &"recoil": "attack/damage", &"tideborne": "attack/larger",
	&"wet": "attack/damage", &"ripe": "attack/damage", &"wallin": "terrain/block", &"both": "attack/larger",
	&"pure": "attack/damage", &"switch": "movement/leaps", &"leech": "hindering/steal", &"early": "tempo/cheaper",
	&"outpace": "attack/damage", &"drift": "movement/steps", &"harvest": "movement/steps", &"firm": "attack/announced",
	&"bigger": "attack/damage", &"advance": "movement/leaps", &"home": "movement/leaps", &"reverse": "hindering/attacks",
	&"hasten": "tempo/speed", &"undertow": "terrain/flow", &"slow": "hindering/slow", &"triumph": "tempo/ap",
	&"late": "attack/announced", &"column": "attack/larger", &"river": "attack/larger", &"conduct": "attack/larger",
	&"shrapnel": "attack/larger", &"host": "attack/larger", &"twin": "attack/larger", &"lob": "attack/larger",
	&"lobany": "attack/larger", &"geyser": "attack/larger", &"guise": "attack/larger", &"sail": "movement/runs",
	&"stoop": "movement/leaps", &"steady": "attack/larger", &"chased": "tempo/cheaper", &"strider": "tempo/cheaper",
	&"omen": "attack/announced", &"reel": "others/pull", &"clutch": "hindering/hold", &"nailed": "hindering/hold",
	&"shake": "others/push", &"afterstep": "movement/steps", &"splash": "attack/larger", &"pincer": "attack/damage",
	&"breed": "statue/sooner", &"breednow": "statue/sooner tempo/uses", &"homeward": "movement/leaps protection/immune",
	&"ray": "attack/larger", &"spreads": "attack/larger", &"pour": "attack/damage", &"rubble": "attack/larger",
	&"runs": "attack/damage", &"unseen": "attack/damage", &"halve": "attack/damage", &"vise": "hindering/hold attack/damage",
	&"crossed": "attack/larger", &"cloud": "attack/larger", &"cloud2": "attack/larger", &"patient": "tempo/cheaper",
	&"carries": "others/push", &"mire": "hindering/hold", &"giant": "attack/damage", &"swept": "attack/damage",
	&"wallall": "terrain/block", &"chainall": "attack/damage", &"closed": "attack/damage", &"gate": "attack/larger",
	&"gate2": "attack/larger", &"slower": "attack/damage", &"distant": "attack/damage", &"distant2": "attack/damage",
	&"lasting": "", &"shared": "", &"later": "", &"anywhere": "",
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
	"hp": "protection/hp", "copy_hp": "protection/hp", "ap": "tempo/ap", "movement": "movement/steps", "speed": "tempo/speed",
	"cost": "tempo/cheaper", "uses": "tempo/uses", "slot": "tempo/uses", "hits": "attack/damage",
	"copies": "statue/copies", "copies_start": "statue/copies", "copy_rounds": "statue/sooner",
	"statue_hits": "statue/guard", "statue_moves": "statue/guard", "statue_strides": "statue/guard",
}
## Skills whose `damage` is no damage but how much of their own thing they give.
const NO_DAMAGE: Array[StringName] = BattleTerms.SELF_KINDS + ([&"gnaw", &"swallow", &"rally"] as Array[StringName])


## The categories of a node of a monster's or the tamer's tree, one or two; empty only when something is not sorted.
static func of(n: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	for part: Dictionary in [n] + n.get("more", []).filter(func(m: Dictionary) -> bool: return not (m.get("value") is int and m.value < 0)):      # what it costs is no category
		for c in _part(part):
			if out.is_empty() or out.size() < 2 and group(c) != group(out[0]):
				out.append(c)
	return out


static func group(category: StringName) -> StringName:
	return StringName(String(category).get_slice("/", 0))


static func _part(n: Dictionary) -> Array[StringName]:
	if n.has("category"):
		return _list(n.category)
	if EFFECTS.has(n.effect):
		return _list(EFFECTS[n.effect])
	match n.effect:
		"trait": return _list(TRAITS.get(StringName(n.target), ""))
		"passive": return _list(TAMER_PASSIVES.get(StringName(n.value), ""))
	var id := StringName(n.get("target", ""))
	var sk := NxContent.skill(id) if NxContent.skill(id) != null else NxContent.tamer_skill(id)
	if sk == null or sk.category.is_empty():
		return []
	var own: Array[StringName] = [sk.category[0]]
	match n.effect:
		"learn", "gift": return sk.category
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
			return _list("movement/runs") if n.effect == "reach" and sk.kind in [&"dash", &"leap"] else own
	return []


static func _list(words: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for w in words.split(" ", false):
		out.append(StringName(w))
	return out


## Every node there is, once: [the node, who has it, whether the tamer has it], those of the tamer last. The trainings of a
## stat are one; the upgrades of the Seal are left out.
static func everything() -> Array[Array]:
	var out: Array[Array] = []
	var whose := {}                           # a skill → who has it
	for id in NxContent.species_ids():
		whose[NxContent.species(id).signature] = NxContent.species(id).display_name
	for id in NxContent.kin_ids() + NxContent.element_ids():
		for sk in NxContent.tree(id).skills:
			whose[sk] = NxContent.tree_name(id)
	for id in NxContent.skill_ids():
		out.append([{id = "learn_%s" % id, name = NxContent.skill(id).display_name, needs = "", effect = "learn", target = String(id), value = 0}, whose.get(id, "nobody"), false])
		for n in NxContent.skill_nodes(id, 1, true):
			out.append([n, whose.get(id, "nobody"), false])
	for id in NxContent.kin_ids() + NxContent.element_ids():
		for n in NxContent.tree_nodes(id):
			if n.effect in ["trait", "slot"] and (n.id in ["kin_passive", "elem_statue"] or n.get("mastery", false) or n.effect == "slot" and id == NxContent.kin_ids()[0]):
				out.append([n, NxContent.tree_name(id) if n.effect != "slot" else "every Kin", false])
	for n: Dictionary in NxContent.tree(NxContent.STATUE_TREE).nodes:
		out.append([n, "Statue", false])
	for id in NxContent.natures():
		for n in NxContent.stat_nodes(id):
			if n.get("mastery", false) or id == NxContent.natures()[0] and String(n.id).ends_with("_1"):
				out.append([n, NxContent.tree_name(id) if n.get("mastery", false) else "every stat branch", false])
	for kind: StringName in NxContent.COMPANIES:
		var who := NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).company == kind)
		for n: Dictionary in NxContent.COMPANIES[kind]:
			out.append([n, "%d monsters" % who.size(), false])
	for id in NxContent.species_ids():
		var its := NxContent.nodes(NxContent.species(id)).filter(func(n: Dictionary) -> bool: return n.name == NxContent.LONER_CALL.name)
		if not its.is_empty():
			out.append([its[0], "Loners, in place of Quick Call", false])
			break
	for id in NxContent.species_ids():
		for n in NxContent.own_nodes(NxContent.species(id)):
			if n.get("mastery", false):
				out.append([n, NxContent.species(id).display_name, false])
	for id in NxContent.tamer_skill_ids():
		out.append([{id = "learn_%s" % id, name = NxContent.tamer_skill(id).display_name, needs = "", effect = "learn", target = String(id), value = 0}, "Tamer", true])
	for n in NxContent.tamer_nodes():
		if not String(n.id).begins_with("seal"):
			out.append([n, "Tamer", true])
	return out


## What a node does in words, of a monster or the tamer (`everything`).
static func text(row: Array) -> String:
	if not row[2]:
		return NxContent.node_text(row[0])
	if row[0].effect == "learn":
		return BattleTerms.tamer_card_text(NxContent.tamer_card(StringName(row[0].target)))
	return NxContent.tamer_node_text(row[0])
