class_name NxContent
extends RefCounted
## The content of the battle: skills, species and shared trees from res://progression/data, and the vocabularies the rules
## name (shapes, passives). Docs: docs/battle/battle.md, docs/battle/monsters.md.

const SKILL_DIR := "res://progression/data/skills"
const MONSTERS_DIR := "res://progression/data/monsters"
const TREE_DIR := "res://progression/data/trees"
const TAMER_SKILL_DIR := "res://progression/data/tamer_skills"
## The tree of the tamer (one of `TREE_DIR`).
const TAMER_TREE := &"tamer"
## The stat blueprint of a single monster, drawn when it spawns: the one stat point each stage after the first
## adds, as [HP, AP, Tempo] for Foundation, Core and Immortal. `lean`: the Kin branches that draw it more often.
const BLUEPRINTS := {
	&"sturdy": {name = "Sturdy", growth = [[2, 0, 0], [2, 0, 0], [2, 0, 0]], lean = [&"kin_scaled", &"kin_stone"]},
	&"swift": {name = "Swift", growth = [[0, 0, 1], [2, 0, 0], [0, 0, 1]], lean = [&"kin_winged", &"kin_swarm", &"kin_beast"]},
	&"tireless": {name = "Tireless", growth = [[2, 0, 0], [0, 1, 0], [2, 0, 0]], lean = [&"kin_spirit"]},
	&"even": {name = "Even", growth = [[2, 0, 0], [0, 0, 1], [2, 0, 0]], lean = [&"kin_flora", &"kin_aquatic"]},
}
## The stages of the tamer and of a monster, and the steps of each. A stage gives a skill, a slot and the next tier of upgrades; a
## step between two stages gives a point for one upgrade.
const TAMER_STAGES: Array[String] = ["Qi Gathering", "Foundation", "Core", "Immortal"]
const TAMER_STEPS := 4
const TAMER_WHERE := {&"single": "a square", &"plus": "a square and the 4 around it", &"square": "a square and the 8 around it"}
## What an upgrade of a tamer skill adds that is no number.
const TAMER_FLAGS := {
	&"fresh": "The Copy may use its skills again in this turn.",
	&"again": "When its turn ends, the Copy takes another turn at once; not when it ends by announcing.",
	&"all": "Acts on every announced attack it could be aimed at.",
	&"firm": "The guarded Copy is not pushed or pulled either.",
	&"any": "The second Copy may be an enemy.",
	&"hush": "Its announced attack lapses with the turn.",
}
## What the tamer has beside its skills, bought with the same points: name → [shown name, what it does].
const TAMER_PASSIVES := {
	&"first": ["First Move", "On a tie in Tempo your side always goes first; when both sides have it, side one does."],
	&"head": ["Head Start", "Your Copies have 1 AP more in round 1."],
	&"slot": ["Extra Slot", "You carry one more skill into a battle."],
	&"bond": ["Bond", "Every hit an announced attack deals an own Statue gives one more use of a tamer skill in this battle."],
	&"quick": ["Quick Hand", "Once per battle you may use a tamer skill in an enemy's turn, after its start and before its first action; it counts as a use."],
	&"seal_wide": ["Wide Seal", "Against a wild monster: the Seal takes 5 squares, one and the 4 around it, instead of 1."],
	&"seal_long": ["Lasting Seal", "Against a wild monster: the Seal lies a turn longer, until its Copy has had two more turns."],
	&"seal_twice": ["Second Seal", "Against a wild monster: the Seal may be laid twice a battle."],
}

## Squares of a shape as (forward, sideways) from the user.
const SHAPES := {
	&"front": [Vector2i(1, 0)],
	&"line2": [Vector2i(1, 0), Vector2i(2, 0)],
	&"line3": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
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
	&"burst": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"circle": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"hammer": [Vector2i(1, 0), Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1)],
	&"claws": [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"cup": [Vector2i(3, 0), Vector2i(2, -1), Vector2i(2, 1)],
}
## The square a cup stands around: a Flow laid in a cup carries toward it.
const CUP_CENTRE := Vector2i(2, 0)
## What a shape takes, in words.
const SHAPE_NAMES := {
	&"front": "the square ahead", &"line2": "a line of 2", &"line3": "a line of 3", &"far": "the second square ahead",
	&"reach23": "the second and third square ahead", &"arc": "the 3 squares ahead", &"wide": "a block of 3 × 2 ahead",
	&"cross": "a cross, two squares ahead", &"block": "a block of 3 × 3 ahead",
	&"ring": "the 4 squares around", &"ring2": "2 squares in all 4 directions", &"burst": "every square within 2 steps",
	&"circle": "the 8 squares around", &"hammer": "the square ahead and the 3 behind it", &"claws": "the 4 squares on the diagonals",
	&"cup": "3 sides of the second square ahead, open toward the user",
}
## The short name of a shape, shown with its picture.
const SHAPE_TITLES := {
	&"front": "Jab", &"line2": "Lance", &"line3": "Pike", &"arc": "Sweep", &"wide": "Swath", &"block": "Flood",
	&"far": "Shot", &"reach23": "Volley", &"cross": "Cross", &"ring": "Ring", &"ring2": "Star", &"burst": "Burst",
	&"circle": "Circle", &"hammer": "Hammer", &"claws": "Claws", &"cup": "Cup",
}
## The ladder of the shapes: the next wider shape of each, the same for every skill; a shape upgrade of a skill is
## one step on it. Every step holds the squares of the one before. Shapes without an entry are the widest.
const SHAPE_NEXT := {
	&"front": &"line2", &"line2": &"line3", &"arc": &"wide", &"wide": &"block",
	&"far": &"reach23", &"reach23": &"cross", &"ring": &"ring2", &"ring2": &"burst",
}
## The families of shapes as they are shown: [name, its ladder from the smallest on]. The last one holds the
## special shapes, which stand on no ladder; the cup is for terrain alone.
const SHAPE_LADDERS := [
	["Ahead", [&"front", &"line2", &"line3"]],
	["Broad", [&"arc", &"wide", &"block"]],
	["Far", [&"far", &"reach23", &"cross"]],
	["Around", [&"ring", &"ring2", &"burst"]],
	["Special (no ladder; the Cup for terrain only)", [&"circle", &"hammer", &"claws", &"cup"]],
]


## A shape by its name and what it takes: “Sweep (the 3 squares ahead)”.
static func shape_text(shape: StringName) -> String:
	if not SHAPE_TITLES.has(shape):
		return String(shape)
	return "%s (%s)" % [SHAPE_TITLES[shape], SHAPE_NAMES[shape]]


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


## Shapes that push away from the user in every direction; all others push the way the skill faces. A square on
## a diagonal has no such direction: who stands there is struck and not moved.
const OUTWARD: Array[StringName] = [&"ring", &"ring2", &"burst", &"circle", &"claws"]

## What an announced attack may do besides, once it has struck: name → what the card says.
const ALSO := {
	&"hold": "an enemy Copy it strikes cannot step in its next turn",
	&"block": "leaves a Block on every free square it took",
	&"flow": "leaves a Flow toward its Copy on the squares it took",
	&"gather": "its Copy has 1 AP more in the turn it acts",
}

## Passives of a monster: name → [shown name, what it does]. The first of a Kin, its masteries, and some of the pool.
const TRAITS := {
	&"heavy": ["Heavy", "is never moved more than 1 square and takes 1 less damage from skills that act at once"],
	&"braced": ["Braced", "while its own announced attack waits: takes 1 less damage from skills and is not moved more than 1 square"],
	&"aloft": ["Aloft", "cannot be held, a Flow does not carry it, and a step it pays for carries one square further, if it wants"],
	&"thorned": ["Thorned Grasp", "an enemy Copy it holds takes 1 damage"],
	&"retaliation": ["Retaliation", "its Statue: an enemy Copy that announces an attack on it takes 1 damage"],
	&"bodyguard": ["Bodyguard", "its Statue: an own Copy beside it falls in place of a hit"],
	&"splinter": ["Splinter", "its Statue: when an enemy announces an attack on it, everything on the 4 squares around it is pushed 1 outward"],
	&"farcall": ["Far Call", "its Statue: a Copy comes on the free square within 2 steps that lies nearest to an enemy Statue"],
	&"kindle": ["Kindle", "its Statue: when an enemy announces an attack on it, each of its Copies has 1 AP more in its next turn"],
	&"lastcall": ["Last Call", "its Statue: when an enemy announces an attack on it, it calls a Copy it misses at once, and that Copy takes a turn at the end of the round, in which it announces nothing"],
	&"freshcall": ["Fresh Call", "its Statue: a new Copy has 1 AP more in its first turn"],
	&"wrath": ["Wrath", "its Statue: while an enemy's announced attack holds it, its Copies deal 2 more damage"],
	&"bodiless": ["Bodiless", "takes no damage from the skills of the Copies of its own side"],
	&"skitter": ["Skitter", "its first two steps of a turn cost nothing"],
	&"bloodscent": ["Blood Scent", "its skills deal 1 more damage to a Copy that has already lost HP"],
	&"grip": ["Barbed Grip", "an enemy Copy it pulls with a skill takes 1 damage"],
	&"packleader": ["Pack Leader", "allies on the 4 squares around it deal 1 more damage with skills that act at once"],
	&"juggernaut": ["Juggernaut", "its skills push and pull 1 square further"],
	&"stubborn": ["Stubborn", "after it was pushed, pulled or carried, it has 1 AP more in its next turn"],
	&"raptor": ["Raptor", "its rushes deal 2 more damage"],
	&"evasive": ["Evasive", "takes 1 less damage from skills that act at once"],
	&"steadfast": ["Steadfast", "takes 1 less damage from announced attacks"],
	&"fierce": ["Fierce", "deals 1 more damage with skills that act at once"],
	&"relentless": ["Relentless", "may use each of its skills twice in a turn"],
	&"stride": ["Long Stride", "a step it pays for carries one square further, if it wants"],
	&"sure": ["Surefooted", "a Flow does not carry it"],
	&"eager": ["Eager", "has 1 AP more in round 1"],
}
## The pool the special branch of a monster is drawn from (one of `TREE_DIR`). It opens at Core; how many nodes a
## monster draws and how many rises it gets on top when the branch opens follow its talent (1 to 3).
const SPECIAL_POOL := &"special_pool"
## Every node of a Statue (one of `TREE_DIR`), in four paths: an Element branch names the two its monsters can walk;
## a path ends in a mastery, and a Statue takes one mastery.
const STATUE_TREE := &"statue"
## The effects of a node that raise what a monster gives its Statue.
const STATUE_EFFECTS: Array[String] = ["copies", "copies_start", "copy_rounds", "statue_hits", "statue_moves", "statue_strides", "copy_hp"]
const SPECIAL_STAGE := 3
const TALENT_NODES: Array[int] = [3, 4, 6]
const TALENT_RISES: Array[int] = [0, 1, 2]
## Masteries a monster draws from the special pool on top, by talent; it takes one of them.
const TALENT_MASTERIES: Array[int] = [2, 2, 3]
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
	_species = _load_dir(MONSTERS_DIR)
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


static func species(id: StringName) -> NxMonster:
	_ensure()
	return _species.get(id)


## What a skill is, for reading and for filtering: when it acts (AT ONCE, ANNOUNCED), what it does (DAMAGE, PUSH,
## PULL, MOVE, TERRAIN, SELF, TURN, HOLD; several may hold) and where (NEAR: the squares next to it, FAR,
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
	match c.get("also", &""):
		&"hold": what.append("HOLD")
		&"block", &"flow": what.append("TERRAIN")
		&"gather": what.append("SELF")
	return {when = "ANNOUNCED" if c.kind in [&"surge", &"leap"] else "AT ONCE", what = what, where = where}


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


## Every node a monster can take: its own skill, its Kin, its Element, its stat branch (`nature`) and the nodes it
## drew from the special pool (`specials`).
static func nodes(sp: NxMonster, nature: StringName = &"", specials: Array = []) -> Array[Dictionary]:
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


## The small branch of a monster itself: the three upgrades of its own skill and, at Immortal, its two masteries, of
## which it takes one: a strong skill of its own, a passive or a change to its own skill.
static func own_nodes(sp: NxMonster) -> Array[Dictionary]:
	var out := skill_nodes(sp.signature, 1, true)
	for k in sp.masteries.size():              # of its own masteries it takes one
		var m: Dictionary = sp.masteries[k]
		var given: bool = m.effect in ["learn", "trait"]          # a skill or a passive of its own
		var statue: bool = m.effect in STATUE_EFFECTS             # something for its Statue; else a change to its own skill
		out.append({id = "own_mastery_%d" % (k + 1), name = m.name, needs = "", effect = m.effect, target = String(m.value) if given else ("" if statue else String(sp.signature)),
			value = 0 if given else m.value, tier = 4, group = "own_mastery", mastery = true, rises = int(m.get("rises", 0))})
	return out


## The nodes of a branch. A Kin: its passive, its skills (Qi Gathering, Foundation, Core) with their upgrades, a
## skill slot and its masteries, of which one is taken. An Element: its skills (Qi Gathering: its announced attack;
## Foundation; Core) with their upgrades, and its Statue: a trait and two paths, each ending in a mastery, of which one is taken. `known`: skills the monster has from the start.
static func tree_nodes(id: StringName, known: Array = []) -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	if not _trees.has(id):
		return out
	var t: NxTree = _trees[id]
	if String(id).begins_with("kin_"):
		if t.passive != &"":
			out.append({id = "kin_passive", name = TRAITS[t.passive][0], needs = "", effect = "trait", target = String(t.passive), value = 0, tier = 1})
		for k in t.skills.size():
			out.append_array(skill_nodes(t.skills[k], 1 + k, known.has(t.skills[k])))
		out.append({id = "repertoire", name = "Repertoire", needs = "", effect = "slot", target = "", value = 1, tier = 2})
		for m in t.masteries:
			out.append({id = "mastery_%s" % m, name = TRAITS[m][0], needs = "", effect = "trait", target = String(m), value = 0, tier = 4, group = "kin_mastery", mastery = true})
	elif String(id).begins_with("elem_"):
		for k in t.skills.size():
			out.append_array(skill_nodes(t.skills[k], 1 + k, known.has(t.skills[k])))
		if t.statue_trait != &"":
			out.append({id = "elem_statue", name = TRAITS[t.statue_trait][0], needs = "", effect = "trait", target = String(t.statue_trait), value = 0, tier = 2, statue = true})
		if _trees.has(STATUE_TREE):
			for n: Dictionary in (_trees[STATUE_TREE] as NxTree).nodes:      # the two paths this Element walks
				if t.statue_paths.has(StringName(n.get("path", ""))):
					out.append(n)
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
			for key: String in ["group", "mastery"]:
				if n.has(key):
					made[0][key] = n[key]
			for k in range(1, made.size()):
				made[k]["needs"] = n.id
			out.append_array(made)
		else:
			out.append(n)
	return out


## What of the pool a monster can draw: a node may shut out a Kin or an Element.
static func special_pool(sp: NxMonster) -> Array[Dictionary]:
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
			if up.effect == "shape" and StringName(up.value) != &"cup":
				if SHAPE_NEXT.get(at, &"") != StringName(up.value):
					out.append("skill %s: %s is no step of the ladder from %s" % [id, up.value, at])
				at = StringName(up.value)
		if s.also != &"" and (not ALSO.has(s.also) or s.kind != &"surge"):
			out.append("skill %s: %s besides is unknown or it is no announced attack" % [id, s.also])
		if not s.kind in [&"strike", &"surge", &"dash", &"leap", &"terrain", &"marker", &"swap", &"gather", &"overdrive", &"wind", &"turn", &"hold", &"jump"]:
			out.append("skill %s: unknown kind %s" % [id, s.kind])
	for n in tamer_nodes():
		if n.effect == "passive" and not TAMER_PASSIVES.has(StringName(n.value)):
			out.append("tamer node %s: unknown passive %s" % [n.id, n.value])
		if n.effect != "passive" and not _tamer_skills.has(StringName(n.target)):
			out.append("tamer node %s: unknown skill %s" % [n.id, n.target])
		if not n.has("tier") or not n.effect in ["shape", "push", "damage", "uses", "flag", "passive"]:
			out.append("tamer node %s: no tier or unknown effect %s" % [n.id, n.effect])
	for id in _skills:
		if (_skills[id] as NxSkill).upgrades.size() > 3:
			out.append("skill %s: %d upgrades, more than three" % [id, (_skills[id] as NxSkill).upgrades.size()])
		if (_skills[id] as NxSkill).kind == &"terrain" and not (_skills[id] as NxSkill).lays in [&"block", &"flow"]:
			out.append("skill %s: lays the unknown %s" % [id, (_skills[id] as NxSkill).lays])
	for id: StringName in _trees:
		var t: NxTree = _trees[id]
		var kin := String(id).begins_with("kin_")
		if kin or String(id).begins_with("elem_"):
			if t.skills.is_empty() or t.skills.size() > 3:
				out.append("branch %s: %d skills instead of one to three" % [id, t.skills.size()])
			for sk in t.skills:
				if not _skills.has(sk):
					out.append("branch %s: unknown skill %s" % [id, sk])
		if not kin and String(id).begins_with("elem_") and not t.skills.is_empty() and _skills.has(t.skills[0]) and (_skills[t.skills[0]] as NxSkill).kind != &"surge":
			out.append("Element %s: its first skill %s is no announced attack" % [id, t.skills[0]])
		if kin and ((t.passive != &"" and not TRAITS.has(t.passive)) or t.masteries.any(func(m: StringName) -> bool: return not TRAITS.has(m))):
			out.append("Kin %s: its passive or one of its masteries is not known" % id)
		if not kin and String(id).begins_with("elem_"):
			if not TRAITS.has(t.statue_trait):
				out.append("Element %s: the trait of its Statue is not known" % id)
			if t.statue_paths.size() != 2:
				out.append("Element %s: %d Statue paths instead of two" % [id, t.statue_paths.size()])
			for n in t.statue_paths:
				if not _trees.has(STATUE_TREE) or not (_trees[STATUE_TREE] as NxTree).nodes.any(func(o: Dictionary) -> bool: return StringName(o.get("path", "")) == n and o.get("mastery", false)):
					out.append("Element %s: the Statue path %s is unknown or ends in no mastery" % [id, n])
	var owners := {}
	for id in _species:
		var sp: NxMonster = _species[id]
		if not _trees.has(sp.kin) or not String(sp.kin).begins_with("kin_"):
			out.append("monster %s: unknown Kin %s" % [id, sp.kin])
			continue
		if not _trees.has(sp.element) or not String(sp.element).begins_with("elem_"):
			out.append("monster %s: unknown Element %s" % [id, sp.element])
			continue
		if not _skills.has(sp.signature):
			out.append("monster %s: unknown own skill %s" % [id, sp.signature])
		elif not (_skills[sp.signature] as NxSkill).kind in [&"surge", &"leap"]:
			out.append("monster %s: its own skill %s is no announced attack" % [id, sp.signature])
		elif (_skills[sp.signature] as NxSkill).damage < 1:
			out.append("monster %s: its own skill %s deals no damage" % [id, sp.signature])
		if sp.masteries.size() != 2:
			out.append("monster %s: %d masteries of its own instead of two" % [id, sp.masteries.size()])
		for m: Dictionary in sp.masteries:
			if m.get("effect", "") == "learn" and not _skills.has(StringName(m.value)):
				out.append("monster %s: its mastery teaches an unknown skill %s" % [id, m.value])
			if m.get("effect", "") == "trait" and not TRAITS.has(StringName(m.value)):
				out.append("monster %s: its mastery gives an unknown passive %s" % [id, m.value])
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
			if n.effect in ["learn", "damage", "push", "shape", "cost", "reach", "hits", "also"] and not _skills.has(StringName(n.target)):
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
		shape = s.shape, reach = s.reach, lays = s.lays, hits = s.hits, also = s.also}


## One line that says everything a skill does.
static func card_text(c: Dictionary, brief := false) -> String:
	var parts: Array[String] = ["%d AP" % c.cost]
	var shape: String = shape_text(c.shape)
	match c.kind:
		&"strike":
			parts.append("at once")
		&"surge":
			parts.append("announced" if brief else "announced: acts at the start of its next turn, ends the turn")
			if int(c.get("hits", 1)) > 1:
				parts.append("%d hits to a Statue" % c.hits)
		&"dash":
			parts.append(("rush %d" % c.reach) if brief else "rushes up to %d squares straight; the first monster in the way is struck" % c.reach)
		&"leap":
			parts.append(("announced rush %d" % c.reach) if brief else "announced: at the start of its next turn it rushes up to %d squares straight and strikes the first monster in the way; ends the turn" % c.reach)
		&"terrain":
			var what: String = "a Block" if c.get("lays", &"block") == &"block" else "a Flow the way it faces"
			parts.append("lays %s on %s" % [what, shape])
			if c.damage > 0:
				parts.append("%d damage to an enemy standing on it" % c.damage)
			return " · ".join(parts)
		&"marker":
			var around := (" and pushes %d all around" % c.push) if c.push > 0 else ""
			if c.damage > 0:
				around += " and deals %d damage to the enemies around it" % c.damage
			parts.append("marks its square; used again it returns there%s" % around if brief else "the first use marks the square it stands on; the next one brings it back there, once%s" % around)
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
			if c.push > 0:
				parts.append("pushes %d" % c.push)
			return " · ".join(parts)
		&"gather":
			parts.append("at once · %d AP more in its next turn" % c.damage)
			return " · ".join(parts)
		&"wind":
			parts.append("ends the turn · its Tempo is full again")
			if c.damage > 0:
				parts.append("%d AP more in its next turn" % c.damage)
			return " · ".join(parts)
		&"overdrive":
			parts.append("ends the turn · two turns in the next round, the second after every monster has had one; nothing is announced in the second")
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
	if ALSO.has(c.get("also", &"")):
		parts.append(ALSO[c.also])
	return " · ".join(parts)


## What kind of thing a node of a monster's tree is, as its button says first.
static func node_kind(n: Dictionary) -> String:
	if n.get("mastery", false):
		return "MASTERY"
	if n.get("statue", false) or n.effect in STATUE_EFFECTS:
		return "STATUE"
	match n.effect:
		"learn": return "NEW SKILL"
		"trait": return "PASSIVE"
		"hp", "ap", "tempo": return "STAT"
		"slot": return "SKILL SLOT"
		"all_instant", "all_announced": return "ALL SKILLS"
	return "SKILL CHANGE"


## What a node does; a node with a second thing says both.
static func node_text(n: Dictionary) -> String:
	var text := _node_text(n)
	for more: Dictionary in n.get("more", []):
		text += " · " + _node_text(more)
	return text


static func _node_text(n: Dictionary) -> String:
	var sk := skill(StringName(n.get("target", ""))) if String(n.get("target", "")) != "" else null
	var target := sk.display_name if sk != null else ""
	var kind: StringName = sk.kind if sk != null else &""
	match n.effect:
		"hp": return "+%d HP" % n.value
		"ap": return "+%d AP" % n.value
		"tempo": return "+%d Tempo" % n.value
		"slot": return "carries one more skill into a battle"
		"copies": return "its Statue may have %d more Copy at one time" % n.value
		"copies_start": return "%d more Copy stands at the start" % n.value
		"copy_rounds": return "a missing Copy comes %d round sooner" % n.value
		"statue_hits": return "its Statue stands %d more announced attack" % n.value
		"statue_moves": return "its own side can push and pull its Statue, 1 square per action"
		"statue_strides": return "its Statue goes as far as the skill pushes or pulls"
		"copy_hp": return "its Copies have %d HP more" % n.value
		"learn": return card_text(card(StringName(n.target)))
		"damage":
			match kind:
				&"gather": return "%s: %d AP more" % [target, n.value]
				&"wind": return "%s: %d AP more in its next turn" % [target, n.value]
				&"overdrive": return "%s: %d AP more in the first of the two turns" % [target, n.value]
				&"terrain": return "%s: %d damage to an enemy standing on what it lays" % [target, n.value]
				&"marker": return "%s: %d damage to the enemies around it on arrival" % [target, n.value]
				&"swap": return "%s: %d damage to an enemy it changes with" % [target, n.value]
			return "%s: +%d damage" % [target, n.value]
		"push":
			match kind:
				&"marker": return "%s: pushes %d all around on arrival" % [target, n.value]
				&"swap": return "%s: then pushes the monster it changed with %d" % [target, n.value]
				&"jump": return "%s: pushes %d all around where it lands" % [target, n.value]
			return "%s: moves %d further" % [target, n.value]
		"cost": return "%s: costs %d AP less" % [target, n.value]
		"hits": return "%s: %d more hit to a Statue" % [target, n.value]
		"also": return "%s: %s" % [target, ALSO.get(StringName(n.value), String(n.value))]
		"reach":
			return "%s: +%d squares" % [target, n.value]
		"all_instant": return "Skills that act at once: +%d damage" % n.value
		"all_announced": return "Announced skills: +%d damage" % n.value
		"shape": return ("%s: on %s" if kind == &"terrain" or kind == &"swap" else "%s: hits %s") % [target, shape_text(StringName(n.value))]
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


## Every tamer skill that can be learned.
static func tamer_skill_ids() -> Array[StringName]:
	_ensure()
	var out: Array[StringName] = []
	out.assign(_tamer_skills.keys())
	out.sort_custom(func(a, b): return String(a) < String(b))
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
			text = "Raises a Block on %s, where it is free." % where
			if c.damage > 0:
				text += " %d damage to every Copy next to it." % c.damage
		&"nudge":
			text = "Moves any Copy %d square%s the way you choose; what stands in its way is pushed on." % [c.push, "" if c.push == 1 else "s"]
		&"rally": text = "The Copy whose turn it is gets %d AP." % c.damage
		&"now": text = "%s at once%s, on Copies only: a Statue takes no hit." % ["Every announced attack of your Copies acts" if flags.has(&"all") else "The announced attack of an own Copy acts", (", with %d more damage" % c.damage) if c.damage > 0 else ""]
		&"break": text = "Breaks off %s%s." % ["every announced attack of the enemies" if flags.has(&"all") else "the announced attack of an enemy", (" and deals %d damage to its Copy" % c.damage) if c.damage > 0 else ""]
		&"bolt": text = "Announced: %d damage to every Copy on %s; a Statue takes no hit, at the start of the next turn of the Copy in whose turn it is called." % [c.damage, where]
		&"guard": text = "%s no damage until its next turn begins." % ("An own Copy takes" if c.shape == &"single" else "An own Copy and the own ones around it take")
		&"trade": text = "Two of your Copies change places."
		&"still": text = "An enemy Copy sits out its next turn."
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
		"push": return "moves 1 square further"
		"uses": return "one more use per battle"
		"flag": return TAMER_FLAGS.get(StringName(n.value), String(n.value))
		"damage":
			match kind:
				&"rally": return "%d AP more" % n.value
				&"terrain": return "%d damage to every Copy next to the new Block" % n.value
				&"now": return "the attack deals %d more damage" % n.value
				&"break": return "%d damage to the Copy whose attack is broken" % n.value
			return "%d more damage" % n.value
	return String(n.effect)
