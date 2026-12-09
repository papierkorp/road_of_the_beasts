class_name NxContent
extends RefCounted
## The content of the battle: skills, species and shared trees from res://data/next_*, and the two
## vocabularies the rules name (shapes and auras). Docs: docs/battle.md.

const SKILL_DIR := "res://data/skills"
const SPECIES_DIR := "res://data/species"
const TREE_DIR := "res://data/trees"
const TAMER_SKILL_DIR := "res://data/tamer_skills"
## The tree of the tamer (one of `TREE_DIR`).
const TAMER_TREE := &"tamer"
## Every tamer has it; it takes no slot.
const SEAL := &"seal"
## The stat blueprint of a single monster, drawn when it spawns: what each stage after the first adds to its
## stats, as [HP, AP, Tempo] for Foundation, Core and Immortal. `lean`: the Kin branches that draw it more often.
const BLUEPRINTS := {
	&"sturdy": {name = "Sturdy", growth = [[2, 0, 0], [2, 0, 0], [2, 0, 0]], lean = [&"kin_scaled", &"kin_stone"]},
	&"swift": {name = "Swift", growth = [[0, 0, 1], [1, 0, 1], [0, 0, 1]], lean = [&"kin_winged", &"kin_swarm", &"kin_beast"]},
	&"tireless": {name = "Tireless", growth = [[1, 0, 0], [0, 1, 0], [1, 0, 0]], lean = [&"kin_spirit"]},
	&"even": {name = "Even", growth = [[1, 0, 1], [1, 0, 0], [1, 0, 1]], lean = [&"kin_flora", &"kin_aquatic"]},
}
## The stages of the tamer and of a monster, and the steps of each. A stage gives a skill, a slot and the next tier of upgrades; a
## step between two stages gives a point for one upgrade.
const TAMER_STAGES: Array[String] = ["Qi Gathering", "Foundation", "Core", "Immortal"]
const TAMER_STEPS := 4
const TAMER_WHERE := {&"single": "a square", &"plus": "a square and the 4 around it", &"square": "a square and the 8 around it"}
## What an upgrade of a tamer skill adds that is no number.
const TAMER_FLAGS := {
	&"pull": "When it is laid, every monster up to 2 squares away in a straight line is pulled 1 square toward its centre.",
	&"walls": "Blocks rise on the free Plain squares around it and go when it goes.",
	&"bind": "An enemy pays 1 AP more for a step that starts on Seal Ground.",
	&"over_harm": "Harm Ground in its squares becomes Springs too.",
	&"fresh": "The monster may use its skills again in this turn.",
	&"again": "When its turn ends, the monster takes another turn at once.",
	&"all": "Acts on every announced attack it could be aimed at.",
	&"scorch": "The Plain squares it strikes become Harm Ground.",
	&"firm_seal": "A wild monster on Seal Ground is caught at 2 HP or less.",
	&"firm": "The guarded monster is not pushed or pulled either.",
	&"any": "The second monster may be an enemy.",
	&"hush": "Its announced attack lapses with the turn.",
	&"ready": "It acts in the round it returns in, last.",
}
## What the tamer has beside its skills, bought with the same points: name → [shown name, what it does].
const TAMER_PASSIVES := {
	&"first": ["First Move", "On a tie in Tempo your side always goes first."],
	&"place": ["Placement", "Before the battle you set your monsters on the squares of your two back rows."],
	&"head": ["Head Start", "Your monsters have 1 AP more in round 1."],
	&"slot": ["Extra Slot", "You carry one more skill into a battle."],
	&"bond": ["Bond", "When an own monster falls, you may use one more skill in this battle."],
	&"quick": ["Quick Hand", "Once per battle you may use a tamer skill at the start of an enemy's turn."],
	&"tree_life": ["Living Tree", "Your Tree of Life has the aura Lifesap: an own monster that starts its turn beside it heals 1 HP."],
	&"roots2": ["Deep Roots", "Your Tree of Life stands one announced attack and falls to the second."],
	&"tree_thorns": ["Thorned Tree", "Your Tree of Life has the aura Thorn Hide: an enemy that comes beside it takes 1 damage. It takes the place of Living Tree."],
	&"roots3": ["Ancient Roots", "Your Tree of Life stands two announced attacks and falls to the third."],
	&"reserve": ["Reserve", "A fourth monster waits outside: once per battle, in the turn of an own monster, it takes that monster's place and turn."],
}

## Squares of a shape as (forward, sideways) from the user.
const SHAPES := {
	&"front": [Vector2i(1, 0)],
	&"line2": [Vector2i(1, 0), Vector2i(2, 0)],
	&"line3": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	&"line4": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)],
	&"far": [Vector2i(2, 0)],
	&"reach23": [Vector2i(2, 0), Vector2i(3, 0)],
	&"arc": [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1)],
	&"wide": [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1)],
	&"cross": [Vector2i(2, 0), Vector2i(1, 0), Vector2i(3, 0), Vector2i(2, -1), Vector2i(2, 1)],
	&"block": [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1),
		Vector2i(3, -1), Vector2i(3, 0), Vector2i(3, 1)],
	&"ring": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)],
	&"ring2": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)],
	&"cup": [Vector2i(3, 0), Vector2i(2, -1), Vector2i(2, 1)],
}
## The square a cup stands around: a Current laid in a cup carries toward it.
const CUP_CENTRE := Vector2i(2, 0)
const SHAPE_NAMES := {
	&"front": "the square ahead", &"line2": "a line of 2", &"line3": "a line of 3", &"line4": "a line of 4", &"far": "the second square ahead",
	&"reach23": "the second and third square ahead", &"arc": "the 3 squares ahead", &"wide": "a block of 3 × 2 ahead",
	&"cross": "a cross, two squares ahead", &"block": "a block of 3 × 3 ahead",
	&"ring": "the 4 squares around", &"ring2": "2 squares in all 4 directions",
	&"cup": "3 sides of the second square ahead, open toward the user",
}
## The ladder of the shapes: the next wider shape of each, the same for every skill; a shape upgrade of a skill is
## one step on it. Every step holds the squares of the one before. Shapes without an entry are the widest.
const SHAPE_NEXT := {
	&"front": &"arc", &"arc": &"wide", &"wide": &"block", &"cross": &"block",
	&"far": &"reach23", &"reach23": &"line3", &"line2": &"line3", &"line3": &"line4",
	&"ring": &"ring2",
}
## The ladders as they are shown: [name, the shapes from the smallest on].
const SHAPE_LADDERS := [
	["Breadth", [&"front", &"arc", &"wide", &"block"]],
	["Line", [&"line2", &"line3", &"line4"]],
	["Distance", [&"far", &"reach23", &"line3", &"line4"]],
	["Cross", [&"cross", &"block"]],
	["Around", [&"ring", &"ring2"]],
	["Cup (terrain only)", [&"cup"]],
]


## Whether `to` is `from` or a wider step of its ladder.
static func shape_reaches(from: StringName, to: StringName) -> bool:
	var at := from
	for k in 6:
		if at == to:
			return true
		if not SHAPE_NEXT.has(at):
			return false
		at = SHAPE_NEXT[at]
	return false


## Shapes that push away from the user in every direction; all others push the way the skill faces.
const OUTWARD: Array[StringName] = [&"ring", &"ring2"]

## The auras: name → [shown name, what it does, what the stronger aura does instead]. Each Element has two.
const AURAS := {
	&"frenzy": ["Frenzy", "Allies in the aura deal 1 more damage with skills that act at once.", "2 more damage."],
	&"scorch": ["Scorch", "An enemy that starts its turn in the aura takes 1 damage.", "2 damage."],
	&"mire": ["Mire", "An enemy pays 1 AP on top for a step that starts in the aura.", "2 AP on top."],
	&"slick": ["Slick", "An enemy pushed or pulled while it stands in the aura moves 1 square further.", "2 squares further."],
	&"thorns": ["Thorn Hide", "An enemy that comes into the aura takes 1 damage, whoever is moved (not by a step of its own monster).", "2 damage."],
	&"lifesap": ["Lifesap", "An ally that starts its turn in the aura heals 1 HP.", "2 HP."],
	&"ward": ["Ward", "Allies in the aura take 1 less damage.", "2 less damage."],
	&"bastion": ["Bastion", "Allies in the aura take no collision damage.", "Nor damage from Harm Ground and Thorn Hide."],
	&"dread": ["Dread", "Enemies in the aura deal 1 less damage with their skills.", "2 less damage."],
	&"plating": ["Plating", "Allies in the aura take no damage from Harm Ground and Thorn Hide.", "Nor collision damage."],
	&"gale": ["Tailwind", "An ally that starts its turn in the aura has 1 AP more in that turn.", "2 AP more."],
	&"slipstream": ["Slipstream", "An ally that starts its turn in the aura takes its first step of that turn for nothing.", "Its first 2 steps."],
	&"static": ["Static", "An enemy that announces an attack while it stands in the aura takes 1 damage.", "2 damage."],
	&"stormcall": ["Storm Call", "Allies in the aura deal 1 more damage with announced attacks.", "2 more damage."],
	&"chill": ["Chill", "An enemy that starts its turn in the aura has 1 AP less in that turn.", "2 AP less."],
	&"gloom": ["Gloom", "Enemies in the aura push and pull 1 square less with their skills.", "2 squares less."],
}
## Passives of a monster: name → [shown name, what it does]. The first of a Kin, its masteries, and some of the pool.
const TRAITS := {
	&"armoured": ["Armoured", "takes no collision damage when it is the one moved"],
	&"aloft": ["Aloft", "Harm Ground does not hurt it"],
	&"heavy": ["Heavy", "is never moved more than 1 square"],
	&"barbed": ["Barbed", "a monster pushed into it takes 1 more damage"],
	&"bodiless": ["Bodiless", "takes no damage when a monster is pushed into it"],
	&"skitter": ["Skitter", "its first step of a turn costs nothing"],
	&"bloodscent": ["Blood Scent", "its skills deal 1 more damage to a monster below half its HP"],
	&"bristling": ["Bristling", "its Thorn Hide also hurts the enemies it steps to"],
	&"grip": ["Barbed Grip", "an enemy it pulls with a skill at once takes 1 damage"],
	&"packleader": ["Pack Leader", "allies on the 4 squares around it deal 1 more damage with skills that act at once"],
	&"juggernaut": ["Juggernaut", "its skills push and pull 1 square further"],
	&"ramming": ["Ramming", "a monster its skills move into something takes 1 more collision damage"],
	&"stubborn": ["Stubborn", "after it was pushed, pulled or carried, its first step of its next turn costs nothing"],
	&"bulwark": ["Bulwark", "allies on the 4 squares around it take no collision damage"],
	&"raptor": ["Raptor", "its rushes deal 2 more damage"],
	&"highflight": ["High Flight", "takes no collision damage at all"],
	&"evasive": ["Evasive", "takes 1 less damage from skills that act at once"],
	&"steadfast": ["Steadfast", "takes 1 less damage from announced attacks"],
	&"crushing": ["Crushing", "a monster pushed into it takes 2 more damage"],
	&"springfed": ["Springfed", "a Spring heals it 3 HP instead of 1"],
	&"bark": ["Bark", "takes 1 less damage from collisions and Harm Ground"],
	&"untouchable": ["Untouchable", "Harm Ground does not hurt it and a Current does not carry it"],
	&"fierce": ["Fierce", "deals 1 more damage with skills that act at once"],
	&"relentless": ["Relentless", "may use each of its skills twice in a turn"],
	&"stride": ["Long Stride", "a step it pays for carries one square further, if it wants"],
	&"sure": ["Surefooted", "a Current does not carry it"],
	&"eager": ["Eager", "has 1 AP more in round 1"],
	&"regrowth": ["Regrowth", "heals 1 HP at the start of its turn while it is below half its HP"],
}
## The pool the special branch of a monster is drawn from (one of `TREE_DIR`). It opens at Core; how many nodes a
## monster draws and how many rises it gets on top when the branch opens follow its talent (1 to 3).
const SPECIAL_POOL := &"special_pool"
const SPECIAL_STAGE := 3
const TALENT_NODES: Array[int] = [3, 4, 6]
const TALENT_RISES: Array[int] = [0, 1, 2]
const TALENT_NAMES: Array[String] = ["Common", "Gifted", "Blessed"]
## Of 100 monsters that spawn, how many have talent 1, 2 and 3.
const TALENT_ODDS: Array[int] = [60, 30, 10]

static var _skills := {}
static var _species := {}
static var _trees := {}
static var _tamer_skills := {}
static var _loaded := false


static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	_skills = _load_dir(SKILL_DIR)
	_species = _load_dir(SPECIES_DIR)
	_trees = _load_dir(TREE_DIR)
	_tamer_skills = _load_dir(TAMER_SKILL_DIR)


## Every .tres of a folder by its id (exported builds list the files with the ending .remap).
static func _load_dir(dir: String) -> Dictionary:
	var out := {}
	for f in ResourceLoader.list_directory(dir):
		var file := String(f).trim_suffix(".remap")
		if not file.ends_with(".tres"):
			continue
		var res := load(dir.path_join(file))
		if res == null or String(res.get("id")).is_empty():
			push_error("NxContent: %s has no id" % dir.path_join(file))
			continue
		out[res.get("id")] = res
	return out


static func skill(id: StringName) -> NxSkill:
	_ensure()
	return _skills.get(id)


## A branch of `data/trees`, or null.
static func tree(id: StringName) -> NxTree:
	_ensure()
	return _trees.get(id)


static func species(id: StringName) -> NxSpecies:
	_ensure()
	return _species.get(id)


## What a skill is, for reading and for filtering: when it acts (AT ONCE, ANNOUNCED), what it does (DAMAGE, PUSH,
## PULL, MOVE, TERRAIN, SUMMON, SELF, TURN, HOLD; several may hold) and where (NEAR: the squares next to it, FAR,
## AROUND, SELF). Made from the fields of the card; nothing is written down for it.
static func skill_tags(c: Dictionary) -> Dictionary:
	var what: Array[String] = []
	if int(c.damage) > 0 and not c.kind in [&"gather", &"overdrive", &"wind"]:
		what.append("DAMAGE")
	if int(c.push) > 0:
		what.append("PUSH")
	elif int(c.push) < 0:
		what.append("PULL")
	match c.kind:
		&"dash", &"leap", &"marker", &"swap", &"jump": what.append("MOVE")
		&"terrain": what.append("TERRAIN")
		&"summon": what.append("SUMMON")
		&"gather", &"overdrive", &"wind": what.append("SELF")
		&"turn": what.append("TURN")
		&"hold": what.append("HOLD")
	var where := "FAR"
	if c.kind in [&"gather", &"overdrive", &"wind", &"marker"]:
		where = "SELF"
	elif c.kind in [&"dash", &"leap", &"jump"]:
		where = "FAR"
	elif c.shape in [&"front", &"arc"]:
		where = "NEAR"
	elif c.shape in OUTWARD:
		where = "AROUND"
	return {when = "ANNOUNCED" if c.kind in [&"surge", &"leap", &"overdrive"] else "AT ONCE", what = what, where = where}


static func skill_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	ids.assign(_skills.keys())
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## The Kin branches (one of `TREE_DIR` each, named `kin_*`).
static func kin_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	for id: StringName in _trees:
		if String(id).begins_with("kin_"):
			ids.append(id)
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


static func species_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	ids.assign(_species.keys())
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## Every node a monster can take: the branches of its species, the branch of its Kin (the trees the species names)
## and its stat branch, drawn when it spawns (`nature`, one of `natures()`).
## Every node a monster can take: its own skill, its Kin, its Element, its stat branch (`nature`) and the nodes it
## drew from the special pool (`specials`).
static func nodes(sp: NxSpecies, nature: StringName = &"", specials: Array = []) -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	out.append_array(own_nodes(sp))
	out.append_array(tree_nodes(sp.kin, sp.skills))
	out.append_array(tree_nodes(sp.element, sp.skills))
	if _trees.has(nature):
		out.append_array(_trees[nature].nodes)
	out.append_array(special_nodes(specials))
	return out


## A skill as nodes: the node that teaches it at `tier` (none when the monster knows it from the start) and its
## three upgrades, each a stage later than the one before.
static func skill_nodes(id: StringName, tier: int, known: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var sk := skill(id)
	if sk == null:
		return out
	var learn := "learn_%s" % id
	if not known:
		out.append({id = learn, name = sk.display_name, needs = "", effect = "learn", target = String(id), value = 0, tier = tier})
	for k in sk.upgrades.size():
		var up: Dictionary = sk.upgrades[k]
		out.append({id = "%s_up%d" % [id, k + 1], name = up.name, needs = "" if known else learn, effect = up.effect, target = String(id), value = up.value, tier = mini(4, tier + k)})
	return out


## The small branch of a monster itself: the three upgrades of its own skill and, at Immortal, its mastery: a strong
## skill of its own, a passive or a change to its own skill.
static func own_nodes(sp: NxSpecies) -> Array[Dictionary]:
	var out := skill_nodes(sp.signature, 1, true)
	if not sp.mastery.is_empty():
		var given: bool = sp.mastery.effect in ["learn", "trait"]          # a skill or a passive of its own; else a change to its own skill
		out.append({id = "own_mastery", name = sp.mastery.name, needs = "", effect = sp.mastery.effect, target = String(sp.mastery.value) if given else String(sp.signature),
			value = 0 if given else sp.mastery.value, tier = 4, mastery = true})
	return out


## The nodes of a branch. A Kin: its passive, its two skills (Qi Gathering, Foundation) with their upgrades, a skill
## slot and three masteries of which one is taken. An Element: its two skills (Qi Gathering: its announced attack; Foundation) with their
## upgrades, the wider and the stronger aura. `known`: skills the monster has from the start.
static func tree_nodes(id: StringName, known: Array = []) -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	if not _trees.has(id):
		return out
	var t: NxTree = _trees[id]
	if String(id).begins_with("kin_"):
		out.append({id = "kin_passive", name = TRAITS[t.passive][0], needs = "", effect = "trait", target = String(t.passive), value = 0, tier = 1})
		for k in t.skills.size():
			out.append_array(skill_nodes(t.skills[k], 1 + k, known.has(t.skills[k])))
		out.append({id = "repertoire", name = "Repertoire", needs = "", effect = "slot", target = "", value = 1, tier = 2})
		for m in t.masteries:
			out.append({id = "mastery_%s" % m, name = TRAITS[m][0], needs = "", effect = "trait", target = String(m), value = 0, tier = 4, group = "kin_mastery", mastery = true})
	elif String(id).begins_with("elem_"):
		for k in t.skills.size():
			out.append_array(skill_nodes(t.skills[k], 1 + k, known.has(t.skills[k])))
		out.append({id = "aura_wide", name = "Wider Aura", needs = "", effect = "aura_wide", target = "", value = 0, tier = 2})
		out.append({id = "aura_strong", name = "Stronger Aura", needs = "", effect = "aura_strong", target = "", value = 0, tier = 4})
	else:
		out.append_array(t.nodes)
	return out


## The nodes of a special branch: those of the pool a monster drew; a skill of the pool brings its upgrades.
static func special_nodes(specials: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in tree_nodes(SPECIAL_POOL):
		if not specials.has(n.id):
			continue
		if n.effect == "learn":
			var made := skill_nodes(StringName(n.target), int(n.tier), false)
			made[0]["id"] = n.id                          # the drawn node is the one that teaches it
			for k in range(1, made.size()):
				made[k]["needs"] = n.id
			out.append_array(made)
		else:
			out.append(n)
	return out


## What of the pool a monster can draw: a node may shut out a Kin or an Element.
static func special_pool(sp: NxSpecies) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in tree_nodes(SPECIAL_POOL):
		var shut: Array = n.get("not_for", [])
		if not shut.has(String(sp.kin)) and not shut.has(String(sp.element)):
			out.append(n)
	return out


## The Element branches (one of `TREE_DIR` each, named `elem_*`).
static func element_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	for id: StringName in _trees:
		if String(id).begins_with("elem_"):
			ids.append(id)
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


static func blueprint_text(id: StringName) -> String:
	var parts: Array[String] = []
	var growth: Array = BLUEPRINTS[id].growth
	for k in growth.size():
		var g: Array = growth[k]
		var gives: Array[String] = []
		for j in 3:
			if g[j] > 0:
				gives.append("+%d %s" % [g[j], ["HP", "AP", "Tempo"][j]])
		parts.append("%s %s" % [TAMER_STAGES[k + 1], ", ".join(gives)])
	return " · ".join(parts)


## The stat branches a monster can be drawn with.
static func natures() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	for id: StringName in _trees:
		if String(id).begins_with("nature_"):
			ids.append(id)
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## What is wrong with the content, one line each; empty when it is sound.
static func problems() -> Array[String]:
	_ensure()
	var out: Array[String] = []
	for id in _skills:
		var s: NxSkill = _skills[id]
		if not SHAPES.has(s.shape) and not s.kind in [&"dash", &"leap", &"marker"]:
			out.append("skill %s: unknown shape %s" % [id, s.shape])
		var at: StringName = s.shape          # a shape upgrade is the next step of the ladder (a cup is a shape of its own)
		for up: Dictionary in s.upgrades:
			if up.effect == "shape" and StringName(up.value) != &"cup" and s.kind != &"summon":      # a Sprite is set on a square, not laid over a shape
				if SHAPE_NEXT.get(at, &"") != StringName(up.value):
					out.append("skill %s: %s is no step of the ladder from %s" % [id, up.value, at])
				at = StringName(up.value)
		if not s.kind in [&"strike", &"surge", &"dash", &"leap", &"terrain", &"marker", &"summon", &"swap", &"gather", &"overdrive", &"wind", &"turn", &"hold", &"jump"]:
			out.append("skill %s: unknown kind %s" % [id, s.kind])
	for n in tamer_nodes():
		if n.effect == "passive" and not TAMER_PASSIVES.has(StringName(n.value)):
			out.append("tamer node %s: unknown passive %s" % [n.id, n.value])
		if n.effect != "passive" and not _tamer_skills.has(StringName(n.target)):
			out.append("tamer node %s: unknown skill %s" % [n.id, n.target])
		if not n.has("tier") or not n.effect in ["shape", "reach", "push", "damage", "uses", "flag", "passive"]:
			out.append("tamer node %s: no tier or unknown effect %s" % [n.id, n.effect])
	for id in _skills:
		if (_skills[id] as NxSkill).upgrades.size() != 3:
			out.append("skill %s: %d upgrades instead of three" % [id, (_skills[id] as NxSkill).upgrades.size()])
	for id: StringName in _trees:
		var t: NxTree = _trees[id]
		var kin := String(id).begins_with("kin_")
		if kin or String(id).begins_with("elem_"):
			if t.skills.size() != 2:
				out.append("branch %s: %d skills instead of two" % [id, t.skills.size()])
			for sk in t.skills:
				if not _skills.has(sk):
					out.append("branch %s: unknown skill %s" % [id, sk])
		if not kin and String(id).begins_with("elem_") and t.skills.size() == 2 and _skills.has(t.skills[0]) and (_skills[t.skills[0]] as NxSkill).kind != &"surge":
			out.append("Element %s: its first skill %s is no announced attack" % [id, t.skills[0]])
		if kin and (not TRAITS.has(t.passive) or t.masteries.size() != 3 or t.masteries.any(func(m: StringName) -> bool: return not TRAITS.has(m))):
			out.append("Kin %s: its passive or its three masteries are not known" % id)
		if String(id).begins_with("elem_") and (t.auras.size() != 2 or t.auras.any(func(x: StringName) -> bool: return not AURAS.has(x))):
			out.append("Element %s: its two auras are not known" % id)
	var owners := {}
	for id in _species:
		var sp: NxSpecies = _species[id]
		if not _trees.has(sp.kin) or not String(sp.kin).begins_with("kin_"):
			out.append("monster %s: unknown Kin %s" % [id, sp.kin])
			continue
		if not _trees.has(sp.element) or not String(sp.element).begins_with("elem_"):
			out.append("monster %s: unknown Element %s" % [id, sp.element])
			continue
		if not (_trees[sp.element] as NxTree).auras.has(sp.aura):
			out.append("monster %s: the aura %s is none of its Element" % [id, sp.aura])
		if not _skills.has(sp.signature):
			out.append("monster %s: unknown own skill %s" % [id, sp.signature])
		elif not (_skills[sp.signature] as NxSkill).kind in [&"strike", &"dash"] or (_skills[sp.signature] as NxSkill).push == 0:
			out.append("monster %s: its own skill %s is no push or pull at once" % [id, sp.signature])
		elif (_skills[sp.signature] as NxSkill).damage < 1:
			out.append("monster %s: its own skill %s deals no damage" % [id, sp.signature])
		if sp.mastery.get("effect", "") == "learn" and not _skills.has(StringName(sp.mastery.value)):
			out.append("monster %s: its mastery teaches an unknown skill %s" % [id, sp.mastery.value])
		if sp.mastery.get("effect", "") == "trait" and not TRAITS.has(StringName(sp.mastery.value)):
			out.append("monster %s: its mastery gives an unknown passive %s" % [id, sp.mastery.value])
		if owners.has(sp.signature):
			out.append("monster %s: its own skill %s is that of %s too" % [id, sp.signature, owners[sp.signature]])
		owners[sp.signature] = id
		var all := nodes(sp, &"", special_pool(sp).map(func(n: Dictionary) -> String: return n.id))
		for nature in natures():
			all.append_array(_trees[nature].nodes)
		var ids := {}
		for n in all:
			if ids.has(n.id):
				out.append("monster %s: node %s twice" % [id, n.id])
			ids[n.id] = true
		for n in all:
			if String(n.needs) != "" and not ids.has(n.needs):
				out.append("monster %s: node %s needs the unknown %s" % [id, n.id, n.needs])
			if n.effect in ["learn", "damage", "push", "shape", "cost", "reach", "lasts"] and not _skills.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown skill %s" % [id, n.id, n.target])
			if n.effect == "trait" and not TRAITS.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown trait %s" % [id, n.id, n.target])
			if n.effect == "shape" and not SHAPES.has(StringName(n.value)):
				out.append("monster %s: node %s names the unknown shape %s" % [id, n.id, n.value])
	return out


## A skill as a monster carries it: a plain copy the tree may change.
static func card(id: StringName) -> Dictionary:
	var s := skill(id)
	return {id = s.id, name = s.display_name, kind = s.kind, cost = s.cost, damage = s.damage, push = s.push,
		shape = s.shape, reach = s.reach, lays = s.lays, lasts = NxBattle.SPRITE_ROUNDS}


## One line that says everything a skill does.
static func card_text(c: Dictionary, brief := false) -> String:
	var parts: Array[String] = ["%d AP" % c.cost]
	var shape: String = SHAPE_NAMES.get(c.shape, String(c.shape))
	match c.kind:
		&"strike":
			parts.append("at once")
		&"surge":
			parts.append("announced" if brief else "announced: acts at the start of its next turn, ends the turn")
		&"dash":
			parts.append(("rush %d" % c.reach) if brief else "rushes up to %d squares straight; the first monster in the way is struck" % c.reach)
		&"leap":
			parts.append(("announced rush %d" % c.reach) if brief else "announced: at the start of its next turn it rushes up to %d squares straight and strikes the first monster in the way; ends the turn" % c.reach)
		&"terrain":
			var what: String = {&"harm": "Harm Ground", &"block": "a Block", &"spring": "a Spring"}.get(c.get("lays", &"harm"), "a Current the way it faces")
			parts.append("lays %s on %s" % [what, shape])
			if c.damage > 0:
				parts.append("%d damage to an enemy standing on it" % c.damage)
			return " · ".join(parts)
		&"marker":
			var around := (" and pushes %d all around" % c.push) if c.push > 0 else ""
			if c.push > 0 and c.damage > 0:
				around += ", with %d damage to enemies" % c.damage
			parts.append("marks its square; used again it returns there%s" % around if brief else "the first use marks the square it stands on; the next one brings it back there, once%s" % around)
			return " · ".join(parts)
		&"summon":
			parts.append(("a Sprite with %d HP on %s" % [c.reach, shape]) if brief else "calls a Sprite with %d HP on %s: it has no turn, can be struck and moved, and an enemy that comes into the squares around it takes 1 damage; it fades after %d rounds" % [c.reach, shape, int(c.get("lasts", NxBattle.SPRITE_ROUNDS))])
			return " · ".join(parts)
		&"swap":
			parts.append("at once · changes places with the first monster on %s" % shape)
			if c.damage > 0:
				parts.append("%d damage to an enemy it changes with" % c.damage)
			if c.push > 0:
				parts.append("then pushes it %d" % c.push)
			return " · ".join(parts)
		&"jump":
			parts.append("at once · leaps over everything onto the furthest free square within %d ahead" % c.reach)
			if c.push > 0:
				parts.append("pushes %d all around where it lands" % c.push)
			return " · ".join(parts)
		&"turn":
			parts.append("at once · an announced attack of a monster on %s now faces the way this skill faces" % shape)
			if c.damage > 0:
				parts.append("%d damage" % c.damage)
			if c.push > 0:
				parts.append("pushes %d" % c.push)
			return " · ".join(parts)
		&"hold":
			parts.append("at once · an enemy on %s cannot step in its next turn; it can still be moved" % shape)
			if c.damage > 0:
				parts.append("%d damage" % c.damage)
			return " · ".join(parts)
		&"gather":
			parts.append("at once · %d AP more in its next turn" % c.damage)
			if c.reach > 0:
				parts.append("heals itself %d HP" % c.reach)
			return " · ".join(parts)
		&"wind":
			parts.append("ends the turn · its Tempo is full again")
			if c.damage > 0:
				parts.append("%d AP more in its next turn" % c.damage)
			if c.reach > 0:
				parts.append("heals itself %d HP" % c.reach)
			return " · ".join(parts)
		&"overdrive":
			parts.append("ends the turn · two turns in the next round, the second after every monster has had one")
			if c.damage > 0:
				parts.append("%d AP more in the first of them" % c.damage)
			return " · ".join(parts)
	if c.damage > 0:
		parts.append("%d damage" % c.damage)
	if c.push > 0:
		parts.append("pushes %d" % c.push)
	elif c.push < 0:
		parts.append("pulls %d" % -c.push)
	if c.kind != &"dash" and c.kind != &"leap":
		parts.append(shape)
	return " · ".join(parts)


## What kind of thing a node of a monster's tree is, as its button says first.
static func node_kind(n: Dictionary) -> String:
	if n.get("mastery", false):
		return "MASTERY"
	match n.effect:
		"learn": return "NEW SKILL"
		"trait": return "PASSIVE"
		"hp", "ap", "tempo": return "STAT"
		"slot": return "SKILL SLOT"
		"aura_wide", "aura_strong": return "AURA"
		"all_instant", "all_announced": return "ALL SKILLS"
	return "SKILL CHANGE"


## What a node does. `aura`: the aura of the monster that reads it, for what its stronger aura does.
static func node_text(n: Dictionary, aura: StringName = &"") -> String:
	var sk := skill(StringName(n.target)) if String(n.target) != "" else null
	var target := sk.display_name if sk != null else ""
	var kind: StringName = sk.kind if sk != null else &""
	match n.effect:
		"hp": return "+%d HP" % n.value
		"ap": return "+%d AP" % n.value
		"tempo": return "+%d Tempo" % n.value
		"slot": return "carries one more skill into a battle"
		"lasts": return "%s: the Sprite stands %d rounds longer" % [target, n.value]
		"learn": return card_text(card(StringName(n.target)))
		"damage":
			match kind:
				&"gather": return "%s: %d AP more" % [target, n.value]
				&"wind": return "%s: %d AP more in its next turn" % [target, n.value]
				&"overdrive": return "%s: %d AP more in the first of the two turns" % [target, n.value]
				&"terrain": return "%s: %d damage to an enemy standing on what it lays" % [target, n.value]
				&"marker": return "%s: %d damage to the enemies it pushes on arrival" % [target, n.value]
				&"swap": return "%s: %d damage to an enemy it changes with" % [target, n.value]
			return "%s: +%d damage" % [target, n.value]
		"push":
			match kind:
				&"marker": return "%s: pushes %d all around on arrival" % [target, n.value]
				&"swap": return "%s: then pushes the monster it changed with %d" % [target, n.value]
				&"jump": return "%s: pushes %d all around where it lands" % [target, n.value]
			return "%s: moves %d further" % [target, n.value]
		"cost": return "%s: costs %d AP less" % [target, n.value]
		"reach":
			match kind:
				&"summon": return "%s: the Sprite has %d more HP" % [target, n.value]
				&"gather", &"wind": return "%s: also heals itself %d HP" % [target, n.value]
			return "%s: +%d squares" % [target, n.value]
		"all_instant": return "Skills that act at once: +%d damage" % n.value
		"all_announced": return "Announced skills: +%d damage" % n.value
		"shape": return ("%s: on %s" if kind == &"terrain" or kind == &"summon" or kind == &"swap" else "%s: hits %s") % [target, SHAPE_NAMES.get(StringName(n.value), n.value)]
		"aura_wide": return "The aura covers all 8 squares around"
		"aura_strong": return "The aura grows stronger%s" % ((": " + AURAS[aura][2]) if AURAS.has(aura) else " (2 where it counted 1)")
		"trait": return TRAITS[StringName(n.target)][1]
	return String(n.effect)


## Whether a skill is the one only its species learns.
static func is_signature(species_id: StringName, skill_id: StringName) -> bool:
	var sp := species(species_id)
	return sp != null and sp.signature != &"" and sp.signature == skill_id


## The trees a species shares with others, by name: its Kin among them.
static func tree_name(id: StringName) -> String:
	_ensure()
	return _trees[id].display_name if _trees.has(id) else String(id)


# ---------------------------------------------------------------- the tamer

static func tamer_skill(id: StringName) -> NxSkill:
	_ensure()
	return _tamer_skills.get(id)


static func tamer_nodes() -> Array[Dictionary]:
	return tree_nodes(TAMER_TREE)


## Every tamer skill that can be learned: all but the Seal.
static func tamer_skill_ids() -> Array[StringName]:
	_ensure()
	var out: Array[StringName] = []
	for id: StringName in _tamer_skills:
		if id != SEAL:
			out.append(id)
	out.sort()
	return out


## The nodes of one tamer skill: its own branch.
static func tamer_branch(id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in tamer_nodes():
		if StringName(n.target) == id:
			out.append(n)
	return out


static func tamer_card(id: StringName) -> Dictionary:
	var s := tamer_skill(id)
	return {id = s.id, name = s.display_name, kind = s.kind, cost = 0, damage = s.damage, push = s.push,
		shape = s.shape, reach = s.reach, lays = s.lays, uses = 1, flags = []}


static func tamer_card_text(c: Dictionary) -> String:
	var where: String = TAMER_WHERE.get(c.shape, "a square")
	var flags: Array = c.get("flags", [])
	var text := String(c.kind)
	match c.kind:
		&"terrain":
			if c.lays == &"seal":
				text = "Lays Seal Ground on %s for %d rounds: a wild monster that falls on it is caught." % [where, c.reach]
			else:
				text = "Lays %s on %s." % [{&"block": "a Block", &"spring": "a Spring", &"harm": "Harm Ground"}.get(c.lays, "?"), where]
				if c.lays == &"spring" and c.damage > 0:
					text += " Heals who stands on it %d HP at once." % c.damage
				if c.lays == &"harm" and c.damage > 0:
					text += " %d damage to who stands on them." % c.damage
				if c.lays == &"block" and c.damage > 0:
					text += " %d damage to every monster next to it." % c.damage
		&"nudge":
			text = "Moves any monster %d square%s the way you choose; a blocked way is a collision%s." % [c.push, "" if c.push == 1 else "s", (" with %d more damage" % c.damage) if c.damage > 0 else ""]
		&"mend":
			var whom := "an own monster" if c.shape == &"single" else "an own monster and the own ones around it"
			text = ("Heals %s fully." % whom) if c.damage >= 50 else ("Heals %s %d HP." % [whom, c.damage])
		&"rally": text = "The monster whose turn it is gets %d AP." % c.damage
		&"now": text = "%s at once%s." % ["Every announced attack of your monsters acts" if flags.has(&"all") else "The announced attack of an own monster acts", (", with %d more damage" % c.damage) if c.damage > 0 else ""]
		&"break": text = "Breaks off %s%s." % ["every announced attack of the enemies" if flags.has(&"all") else "the announced attack of an enemy", (" and deals %d damage to its monster" % c.damage) if c.damage > 0 else ""]
		&"bolt": text = "Announced: %d damage to everyone on %s, at the start of the next turn of the monster in whose turn it is called." % [c.damage, where]
		&"guard": text = "%s no damage until its next turn begins." % ("An own monster takes" if c.shape == &"single" else "An own monster and the own ones around it take")
		&"trade": text = "Two of your monsters change places; both enter their new squares."
		&"still": text = "An enemy monster sits out its next turn."
		&"revive": text = "Your monster that fell last returns with %d HP on a free square you choose; it acts from the next round on. Each monster once." % c.damage
	for f in flags:
		if TAMER_FLAGS.has(f) and f != &"all":
			text += " " + TAMER_FLAGS[f]
	if int(c.get("uses", 1)) > 1:
		text += " %d times per battle." % c.uses
	return text


static func tamer_node_text(n: Dictionary) -> String:
	if n.effect == "passive":
		return TAMER_PASSIVES[StringName(n.value)][1]
	var kind: StringName = tamer_skill(StringName(n.target)).kind
	match n.effect:
		"shape": return "takes %s" % TAMER_WHERE.get(StringName(n.value), "?")
		"reach": return "lies %d rounds longer" % n.value
		"push": return "moves 1 square further"
		"uses": return "one more use per battle"
		"flag": return TAMER_FLAGS.get(StringName(n.value), String(n.value))
		"damage":
			if int(n.value) >= 50:
				return "heals fully"
			match kind:
				&"mend": return "heals %d more" % n.value
				&"rally": return "%d AP more" % n.value
				&"nudge": return "a collision of the nudged monster deals %d more damage, to both" % n.value
				&"revive": return "returns with %d HP more" % n.value
				&"terrain": return {"springwater": "heals who stands on it %d HP at once", "thorn_field": "%d damage to who stands on the new Harm Ground"}.get(n.target, "%d damage to every monster next to the new Block") % n.value
				&"now": return "the attack deals %d more damage" % n.value
				&"break": return "%d damage to the monster whose attack is broken" % n.value
			return "%d more damage" % n.value
	return String(n.effect)
