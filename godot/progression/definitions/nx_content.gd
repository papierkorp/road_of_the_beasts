class_name NxContent
extends RefCounted
## What there is to have: skills, species, branches and tamer skills from res://progression/data, and the nodes they
## make. The words a card is written in are those of the battle (`BattleTerms`). Docs: docs/battle/monsters.md.

const SKILL_DIR := "res://progression/data/skills"
const MONSTERS_DIR := "res://progression/data/monsters"
const TREE_DIR := "res://progression/data/trees"
const TAMER_SKILL_DIR := "res://progression/data/tamer_skills"
## The tree of the tamer (one of `TREE_DIR`).
const TAMER_TREE := &"tamer"
## The four stats, the same for every monster; there are no stats by species. Everyone starts at `start`, and every stat
## can be trained from the first stage on, again and again: a training adds 1, up to `most`: [as a strength of the stat
## branch, as another stat]. `strong` and `weak`: the SP of the first training, how many more later ones cost, and after how
## many trainings that is added each time. `row`: so many trainings can be bought at once. `given`: what a
## monster of talent 2 has on top in its first strength, one of talent 3 in both; it
## ends at the same `most`.
const STATS := {
	&"hp": {name = "Vitality", word = "HP", start = 1, most = [13, 13], strong = [5, 1, 1], weak = [8, 2, 1], row = 1, given = 1},
	&"ap": {name = "Drive", word = "AP", start = 2, most = [5, 4], strong = [30, 15, 1], weak = [45, 20, 1], row = 1, given = 1},
	&"movement": {name = "Swiftness", word = "Movement", start = 0, most = [8, 8], strong = [12, 4, 1], weak = [18, 6, 1], row = 1, given = 1},
	&"speed": {name = "Quickness", word = "Speed", start = 1, most = [100, 100], strong = [1, 1, 20], weak = [2, 1, 10], row = 10, given = 10},
}
## The stages of the tamer and of a monster, and the steps of each. A stage gives a skill, a slot and the next tier of upgrades; a
## step between two stages gives a point for one upgrade.
const STAGES: Array[String] = ["Qi Gathering", "Foundation", "Core", "Immortal"]
const STEPS := 4
const SHAPE_NEXT := BattleTerms.SHAPE_NEXT
## The families of shapes as they are shown: [name, its ladder from the smallest on]. The last one holds the
## special shapes, which stand on no ladder; the cup is for terrain alone.
const SHAPE_LADDERS := [
	["Ahead", [&"front", &"line2", &"line3"]],
	["Broad", [&"arc", &"wide", &"block"]],
	["Far", [&"far", &"reach23", &"cross"]],
	["Around", [&"ring", &"ring2", &"burst"]],
	["Special (no ladder; the Cup for terrain only)", [&"circle", &"hammer", &"claws", &"bend", &"cup", &"row", &"rows", &"legs", &"alllegs", &"ray", &"wings", &"span", &"halo", &"moon", &"zigzag", &"longzigzag", &"spot", &"plus", &"broadside", &"longbroadside"]],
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


## The pool the special branch of a monster is drawn from (one of `TREE_DIR`): own skills of other monsters, weaker: no
## upgrades, no mastery, a smaller leap in a stat. It opens at Core; how many nodes a
## monster draws and how many SP it gets on top when the branch opens follow its talent (1 to 3).
const SPECIAL_POOL := &"special_pool"
## Every node of a Statue (one of `TREE_DIR`), in four paths: an Element branch names the two its monsters can walk;
## a path ends in a mastery, and a Statue takes one mastery.
const STATUE_TREE := &"statue"
## The effects of a node that raise what a monster gives its Statue.
const STATUE_EFFECTS: Array[String] = ["copies", "copies_start", "copy_rounds", "statue_hits", "statue_moves", "statue_strides", "copy_hp"]
const SPECIAL_STAGE := 3
## The one or two nodes for its Copies a monster has in its own branch, by its body (`NxMonster.company`). Before them every
## monster starts alike: 1 Copy at the start and at one time, a fallen one is back after 2 rounds (`NxUnit`).
const COMPANIES := {
	&"loner": [
		{id = "own_copies_1", name = "Swift Return", needs = "", effect = "copy_rounds", target = "", value = 1, tier = 1},
		{id = "own_copies_2", name = "Hard Statue", needs = "", effect = "statue_hits", target = "", value = 1, tier = 3, price = 40}],
	&"pair": [
		{id = "own_copies_1", name = "Second Copy", needs = "", effect = "copies", target = "", value = 1, tier = 1, more = [{effect = "copy_hp", target = "", value = -2}]}],
	&"flock": [
		{id = "own_copies_1", name = "Second Copy", needs = "", effect = "copies", target = "", value = 1, tier = 1, more = [{effect = "copy_hp", target = "", value = -2}]},
		{id = "own_copies_2", name = "Third Copy", needs = "own_copies_1", effect = "copies", target = "", value = 1, tier = 3, price = 40, more = [{effect = "copy_hp", target = "", value = -2}]}],
}
## What a Loner has in place of Quick Call, which would give it nothing after Swift Return: the other keys of the node stay.
const LONER_CALL := {name = "Sturdy Copies", effect = "copy_hp", value = 3, price = 20}
## The stages at which an Element opens its three skills: its attack is known, the second can be learned at once.
const ELEMENT_TIERS: Array[int] = [1, 1, 3]
const TALENT_NODES: Array[int] = [3, 4, 6]
const TALENT_SP: Array[int] = [0, 15, 30]
const TALENT_NAMES: Array[String] = ["Common", "Gifted", "Blessed"]
## Of 100 monsters that spawn, how many have talent 1, 2 and 3.
const TALENT_ODDS: Array[int] = [60, 30, 10]

static var _skills := {}
static var _species := {}
static var _trees := {}
static var _tamer_skills := {}
static var _stat_nodes := {}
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


static func skill_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	ids.assign(_skills.keys())
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## The Kin branches (one of `TREE_DIR` each, named `kin_*`), that of the Void too.
static func kin_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	for id: StringName in _trees:
		if String(id).begins_with("kin_"):
			ids.append(id)
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## How a species looks (`MonsterBody.of_look`): {id, kin, body, color, mark}; {} for one that is not known.
static func look(id: StringName) -> Dictionary:
	var sp := species(id)
	return {} if sp == null else {id = id, kin = sp.look_kin, body = sp.look_body, color = sp.look_color, mark = sp.element}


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
	out.append_array(kin_nodes(sp))
	out.append_array(element_nodes(sp))
	out.append_array(stat_nodes(nature))
	out.append_array(special_nodes(specials))
	return out


## The branches of its Kin and its Element as this monster has them.
static func kin_nodes(sp: NxMonster) -> Array[Dictionary]:
	return _for_its_copies(sp, tree_nodes(sp.kin, known(sp)))


static func element_nodes(sp: NxMonster) -> Array[Dictionary]:
	return _for_its_copies(sp, tree_nodes(sp.element, known(sp)))


static func _for_its_copies(sp: NxMonster, out: Array[Dictionary]) -> Array[Dictionary]:
	if sp.company == &"loner":
		for k in out.size():
			if out[k].effect == "copy_rounds":
				out[k] = out[k].merged(LONER_CALL, true)
	return out


## The skills a monster knows from the start: its own, the attack of its Element and the first of its Kin.
static func known(sp: NxMonster) -> Array[StringName]:
	return fixed(sp) + ([first_skill(sp)] as Array[StringName])


## The skills it always carries, which take no place: its own and the announced attack of its Element (the Void has none).
static func fixed(sp: NxMonster) -> Array[StringName]:
	var out: Array[StringName] = [sp.signature]
	if attack(sp) != &"":
		out.append(attack(sp))
	return out


## The announced attack of its Element; empty for the Void.
static func attack(sp: NxMonster) -> StringName:
	return tree(sp.element).skills[0] if sp.element != &"" else &""


## The first skill of its Kin: known from the start, but carried like a learned one.
static func first_skill(sp: NxMonster) -> StringName:
	return tree(sp.kin).skills[0]


## A skill as nodes: the node that teaches it at `tier` (none when the monster knows it from the start) and its
## upgrades, each a stage later than the one before; a second larger shape needs the first.
static func skill_nodes(id: StringName, tier: int, known: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var sk := skill(id)
	if sk == null:
		return out
	var learn := "learn_%s" % id
	if not known:
		out.append({id = learn, name = sk.display_name, needs = "", effect = "learn", target = String(id), value = 0, tier = tier})
	var shape := ""                           # the node of the larger shape before
	for k in sk.upgrades.size():
		var up: Dictionary = sk.upgrades[k]
		var given: bool = up.effect == "trait"
		var needs := shape if up.effect == "shape" and shape != "" else ("" if known else learn)
		out.append({id = "%s_up%d" % [id, k + 1], name = up.name, needs = needs, effect = up.effect, target = String(up.value) if given else String(id), value = 0 if given else up.value, tier = mini(4, tier + k)})
		if up.has("category"):
			out[-1].category = up.category
		if up.effect == "shape":
			shape = out[-1].id
	return out


## The small branch of a monster itself: the three upgrades of its own skill, the nodes for its Copies and, at Immortal, its two masteries: a
## passive, a change to its own skill or something for its Statue.
static func own_nodes(sp: NxMonster) -> Array[Dictionary]:
	var out := skill_nodes(sp.signature, 1, true)
	for n: Dictionary in COMPANIES[sp.company]:
		out.append(n.duplicate())
	for k in sp.masteries.size():
		var m: Dictionary = sp.masteries[k]
		var n := {id = "own_mastery_%d" % (k + 1), name = m.name, needs = "", tier = 4, mastery = true}
		n.merge(_own_change(sp, m))
		if m.has("more"):
			n.more = m.more.map(func(x: Dictionary) -> Dictionary: return _own_change(sp, x))
		out.append(n)
	return out


## What {effect, value} of an own mastery changes: a skill or a passive of its own, its Statue, a stat, else its own skill.
static func _own_change(sp: NxMonster, m: Dictionary) -> Dictionary:
	if m.effect in ["learn", "trait"]:
		return {effect = m.effect, target = String(m.value), value = 0}
	return {effect = m.effect, target = "" if m.effect in STATUE_EFFECTS or STATS.has(StringName(m.effect)) else String(sp.signature), value = m.value}


static func is_mastery(id: String) -> bool:
	return id.contains("mastery")


## The nodes of a branch. A Kin: its passive, its skills (Qi Gathering, Foundation, Core) with their upgrades, a
## skill slot and its masteries. An Element: its skills (its announced attack, known; one at
## Qi Gathering; one at Core) with their upgrades, and its Statue: a trait and two paths, each ending in a
## mastery. The special pool: the skills it holds, weaker (`gift`: what is no card). `known`: skills the monster has from the start.
static func tree_nodes(id: StringName, known: Array = []) -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	if not _trees.has(id):
		return out
	var t: NxTree = _trees[id]
	if String(id).begins_with("kin_"):
		if t.passive != &"":
			out.append({id = "kin_passive", name = BattleTerms.TRAITS[t.passive][0], needs = "", effect = "trait", target = String(t.passive), value = 0, tier = 1})
		for k in t.skills.size():
			out.append_array(skill_nodes(t.skills[k], 1 + k, known.has(t.skills[k])))
		out.append_array(_statue_nodes(t))
		out.append({id = "repertoire", name = "Repertoire", needs = "", effect = "slot", target = "", value = 1, tier = 4})
		for m in t.masteries:
			out.append({id = "mastery_%s" % m, name = BattleTerms.TRAITS[m][0], needs = "", effect = "trait", target = String(m), value = 0, tier = 4, mastery = true})
	elif String(id).begins_with("elem_"):
		for k in t.skills.size():
			out.append_array(skill_nodes(t.skills[k], ELEMENT_TIERS[k], known.has(t.skills[k])))
		out.append_array(_statue_nodes(t))
	elif String(id).begins_with("nature_"):
		out = stat_nodes(id)
	else:
		out.append_array(t.nodes)
		if id == SPECIAL_POOL:
			for sk in t.skills:
				out.append({id = "sp_%s" % sk, name = skill(sk).display_name, needs = "", effect = "gift" if skill(sk).kind == &"passive" else "learn", target = String(sk), value = 0, tier = SPECIAL_STAGE})
	return out


## What a branch gives the Statue: its trait and the two paths it walks. An Element does so, and the Void, which has none.
static func _statue_nodes(t: NxTree) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if t.statue_trait != &"":
		out.append({id = "elem_statue", name = BattleTerms.TRAITS[t.statue_trait][0], needs = "", effect = "trait", target = String(t.statue_trait), value = 0, tier = 2, statue = true})
	if _trees.has(STATUE_TREE):
		for n: Dictionary in (_trees[STATUE_TREE] as NxTree).nodes:
			if t.statue_paths.has(StringName(n.get("path", ""))):
				out.append(n)
	return out


## The nodes of a special branch: those of the pool a monster drew.
static func special_nodes(specials: Array) -> Array[Dictionary]:
	return tree_nodes(SPECIAL_POOL).filter(func(n: Dictionary) -> bool: return specials.has(n.id))


## What of the pool a monster can draw: everything but its own skill.
static func special_pool(sp: NxMonster) -> Array[Dictionary]:
	return tree_nodes(SPECIAL_POOL).filter(func(n: Dictionary) -> bool: return StringName(n.target) != sp.signature)


## What a skill that is no card gives another monster from the special branch.
static func gift(id: StringName) -> Dictionary:
	var s := skill(id)
	return s.gives if s.lesser.is_empty() else s.lesser


## The Element branches (one of `TREE_DIR` each, named `elem_*`).
static func element_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	for id: StringName in _trees:
		if String(id).begins_with("elem_"):
			ids.append(id)
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## The nodes of a stat branch: every training of the four stats, its strengths first, and its masteries. Always the same list; nobody changes it.
static func stat_nodes(id: StringName, talent := 1) -> Array[Dictionary]:
	var key := "%s %d" % [id, talent]
	if _stat_nodes.has(key):
		return _stat_nodes[key]
	var out: Array[Dictionary] = []
	var t := tree(id)
	if t == null:
		return out
	for stat: StringName in t.strengths + STATS.keys().filter(func(s: StringName) -> bool: return not t.strengths.has(s)):
		var s: Dictionary = STATS[stat]
		var cost := stat_cost(id, stat)
		var before := ""
		var sum := 0
		for k: int in s.most[0 if t.strengths.has(stat) else 1] - stat_start(id, stat, talent):
			var n := {id = "stat_%s_%d" % [stat, k + 1], name = "%s %d" % [s.name, k + 1], needs = before, effect = String(stat), target = "", value = 1,
				tier = 1, price = cost[0] + cost[1] * (k / cost[2]), training = true, row = s.row}
			if s.row > 1:                         # a help takes its part off the sum: off 1 or 2 SP it cannot be taken
				n.before = sum
			sum += n.price
			out.append(n)
			before = n.id
	for m in t.masteries:
		out.append({id = "stat_mastery_%s" % m, name = BattleTerms.TRAITS[m][0], needs = "", effect = "trait", target = String(m), value = 0, tier = 4, mastery = true})
	_stat_nodes[key] = out
	return out


## What a stat is worth in a stat branch with nothing trained: a higher talent gives a first step in its strengths.
static func stat_start(id: StringName, stat: StringName, talent := 1) -> int:
	var t := tree(id)
	var at := t.strengths.find(stat) if t != null else -1
	return STATS[stat].start + (STATS[stat].given if at >= 0 and talent >= 2 + at else 0)


## What the trainings of a stat cost in a stat branch: the first, and how much more every further one.
static func stat_cost(id: StringName, stat: StringName) -> Array:
	return STATS[stat].strong if tree(id).strengths.has(stat) else STATS[stat].weak


## A stat branch in words: its strengths, and what a training of each stat costs.
static func growth_text(id: StringName) -> String:
	var costs: Array[String] = []
	for stat: StringName in STATS:
		costs.append("+1 %s %d SP" % [STATS[stat].word, stat_cost(id, stat)[0]])
	return "Trains %s cheaply · the first training: %s; later ones cost more" % [" and ".join(tree(id).strengths.map(func(s: StringName) -> String: return STATS[s].word)), ", ".join(costs)]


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
		if not BattleTerms.SHAPES.has(s.shape) and not s.kind in BattleTerms.NO_SHAPE:
			out.append("skill %s: unknown shape %s" % [id, s.shape])
		var at: StringName = s.shape          # a shape upgrade is the next step of the ladder (a cup is a shape of its own; ahead to around is a step for skills that hold or push)
		for up: Dictionary in s.upgrades:
			if up.effect == "shape" and StringName(up.value) != &"cup":
				if SHAPE_NEXT.get(at, BattleTerms.SPECIAL_NEXT.get(at, &"")) != StringName(up.value) and not (at in [&"front", &"line2"] and String(up.value).begins_with("ring")) and not (at == &"claws" and StringName(up.value) == &"circle"):
					out.append("skill %s: %s is no step of the ladder from %s" % [id, up.value, at])
				at = StringName(up.value)
			if up.effect in ["also", "twist"] and not BattleTerms.ALSO.has(StringName(up.value)):
				out.append("skill %s: the upgrade %s does the unknown %s" % [id, up.name, up.value])
		if s.also != &"" and not BattleTerms.ALSO.has(s.also):
			out.append("skill %s: %s besides is unknown" % [id, s.also])
		for given: Dictionary in [s.gives, s.lesser]:
			for key: String in given:
				if not (key == "trait" and BattleTerms.TRAITS.has(StringName(given[key]))) and not key in ["hp", "ap", "movement", "speed"] + STATUE_EFFECTS:
					out.append("skill %s: gives the unknown %s" % [id, key])
		if s.kind == &"passive" and s.gives.is_empty():
			out.append("skill %s: is no card and gives nothing" % id)
		if not s.kind in [&"strike", &"surge", &"dash", &"leap", &"terrain", &"swap", &"turn", &"hold", &"jump", &"tide", &"delay", &"usurp", &"shot", &"throw", &"drive", &"shed", &"grip", &"castle", &"join", &"runner", &"breakoff", &"blast", &"passive"] + BattleTerms.SELF_KINDS + BattleTerms.BOARD_KINDS + BattleTerms.TRICK_KINDS:
			out.append("skill %s: unknown kind %s" % [id, s.kind])
	for n in tamer_nodes():
		if n.effect == "passive" and not BattleTerms.TAMER_PASSIVES.has(StringName(n.value)):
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
		if not kin and String(id).begins_with("elem_") and _skills.has(t.skills[0]) and (_skills[t.skills[0]] as NxSkill).kind != &"surge":
			out.append("Element %s: its first skill %s is no announced attack" % [id, t.skills[0]])
		if (kin and not t.apart) or String(id).begins_with("elem_"):
			for sk in t.skills:                   # damage at once belongs to the own skills
				if _skills.has(sk) and not (_skills[sk] as NxSkill).kind in [&"surge"] + BattleTerms.SELF_KINDS and ((_skills[sk] as NxSkill).damage > 0 or (_skills[sk] as NxSkill).upgrades.any(func(up: Dictionary) -> bool: return up.effect == "damage")):
					out.append("branch %s: its skill %s deals damage at once" % [id, sk])
		if id == SPECIAL_POOL:
			for sk in t.skills:
				if not _skills.has(sk):
					out.append("special pool: unknown skill %s" % sk)
		if kin and ((t.passive != &"" and not BattleTerms.TRAITS.has(t.passive)) or t.masteries.any(func(m: StringName) -> bool: return not BattleTerms.TRAITS.has(m))):
			out.append("Kin %s: its passive or one of its masteries is not known" % id)
		if not kin and String(id).begins_with("elem_"):
			if not BattleTerms.TRAITS.has(t.statue_trait):
				out.append("Element %s: the trait of its Statue is not known" % id)
			if t.statue_paths.size() != 2:
				out.append("Element %s: %d Statue paths instead of two" % [id, t.statue_paths.size()])
			for n in t.statue_paths:
				if not _trees.has(STATUE_TREE) or not (_trees[STATUE_TREE] as NxTree).nodes.any(func(o: Dictionary) -> bool: return StringName(o.get("path", "")) == n and o.get("mastery", false)):
					out.append("Element %s: the Statue path %s is unknown or ends in no mastery" % [id, n])
	for id in natures():
		var t := tree(id)
		if not t.strengths.size() in [1, 2] or not t.strengths.all(func(s: StringName) -> bool: return STATS.has(s)):
			out.append("stat branch %s: not one or two known strengths" % id)
		if not t.masteries.all(func(m: StringName) -> bool: return BattleTerms.TRAITS.has(m)):
			out.append("stat branch %s: one of its masteries is not known" % id)
	var owners := {}
	for id in _species:
		var sp: NxMonster = _species[id]
		if not _trees.has(sp.kin) or not String(sp.kin).begins_with("kin_"):
			out.append("monster %s: unknown Kin %s" % [id, sp.kin])
			continue
		if sp.element == &"" and tree(sp.kin).apart:      # the Void has no Element
			pass
		elif not _trees.has(sp.element) or not String(sp.element).begins_with("elem_"):
			out.append("monster %s: unknown Element %s" % [id, sp.element])
			continue
		if not _skills.has(sp.signature):
			out.append("monster %s: unknown own skill %s" % [id, sp.signature])
		if not COMPANIES.has(sp.company):
			out.append("monster %s: its Copies come as the unknown %s" % [id, sp.company])
		if sp.masteries.size() != 2:
			out.append("monster %s: %d masteries of its own instead of two" % [id, sp.masteries.size()])
		for m: Dictionary in sp.masteries:
			for more: Dictionary in m.get("more", []):
				if more.effect == "trait" and not BattleTerms.TRAITS.has(StringName(more.value)):
					out.append("monster %s: its mastery gives an unknown passive %s" % [id, more.value])
				if more.effect in ["also", "twist"] and not BattleTerms.ALSO.has(StringName(more.value)):
					out.append("monster %s: its mastery does the unknown %s" % [id, more.value])
			if m.get("effect", "") == "learn" and not _skills.has(StringName(m.value)):
				out.append("monster %s: its mastery teaches an unknown skill %s" % [id, m.value])
			if m.get("effect", "") == "trait" and not BattleTerms.TRAITS.has(StringName(m.value)):
				out.append("monster %s: its mastery gives an unknown passive %s" % [id, m.value])
		if owners.has(sp.signature):
			out.append("monster %s: its own skill %s is that of %s too" % [id, sp.signature, owners[sp.signature]])
		owners[sp.signature] = id
		var all := nodes(sp, &"", special_pool(sp).map(func(n: Dictionary) -> String: return n.id))
		all.append_array(stat_nodes(natures()[0]))
		var ids := {}
		for n in all:
			if ids.has(n.id):
				out.append("monster %s: node %s twice" % [id, n.id])
			ids[n.id] = true
		for n in all:
			if String(n.needs) != "" and not ids.has(n.needs):
				out.append("monster %s: node %s needs the unknown %s" % [id, n.id, n.needs])
			if n.effect in ["learn", "damage", "push", "shape", "cost", "reach", "hits", "also", "twist", "uses", "larger", "gift"] and not _skills.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown skill %s" % [id, n.id, n.target])
			if n.effect == "trait" and not BattleTerms.TRAITS.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown trait %s" % [id, n.id, n.target])
			if n.effect == "shape" and not BattleTerms.SHAPES.has(StringName(n.value)):
				out.append("monster %s: node %s names the unknown shape %s" % [id, n.id, n.value])
	return out


## A skill as a monster carries it: a plain copy the tree may change.
static func card(id: StringName) -> Dictionary:
	var s := skill(id)
	return {id = s.id, name = s.display_name, kind = s.kind, cost = s.cost, damage = s.damage, push = s.push,
		category = s.category, shape = s.shape, reach = s.reach, lays = s.lays, hits = s.hits, also = s.also, uses = s.uses, gives = s.gives, twists = [] as Array[StringName]}


## What kind of thing a node of a monster's tree is, as its button says first.
static func node_kind(n: Dictionary) -> String:
	if n.get("mastery", false):
		return "MASTERY"
	if n.get("statue", false) or n.effect in STATUE_EFFECTS:
		return "STATUE NODE"
	match n.effect:
		"learn": return "NEW SKILL"
		"trait", "gift": return "PASSIVE"
		"hp", "ap", "movement", "speed": return "STAT"
		"slot": return "SKILL SLOT"
	return "SKILL CHANGE"


## What a node does; a node with a second thing says both.
static func node_text(n: Dictionary) -> String:
	var text := _node_text(n)
	for more: Dictionary in n.get("more", []):      # a skill named before is not named again
		text += " · " + _node_text(more)
	return text


static func _node_text(n: Dictionary) -> String:
	var sk := skill(StringName(n.get("target", ""))) if String(n.get("target", "")) != "" else null
	var target := sk.display_name if sk != null else ""
	var kind: StringName = sk.kind if sk != null else &""
	match n.effect:
		"hp": return "+%d HP" % n.value
		"ap": return "+%d AP" % n.value
		"movement": return "+%d Movement" % n.value
		"speed": return "+%d Speed" % n.value
		"slot": return "carries one more skill into a battle"
		"copies": return "its Statue may have %d more Copy at one time" % n.value
		"copies_start": return "1 more Copy stands at the start" if int(n.value) == 1 else "%d more Copies stand at the start" % n.value
		"copy_rounds": return "a missing Copy comes %d round sooner" % n.value
		"statue_hits": return "its Statue stands %d more announced attack" % n.value
		"statue_moves": return "its own side can push and pull its Statue, 1 square per action"
		"statue_strides": return "its Statue goes as far as the skill pushes or pulls"
		"copy_hp": return "its Copies have %d HP more" % n.value if n.value > 0 else "its Copies have %d HP less, at least 1" % -n.value
		"learn": return BattleTerms.card_text(card(StringName(n.target)))
		"gift": return BattleTerms.gives_text({gives = gift(StringName(n.target))})
		"uses": return "%s: %d more use a battle" % [target, n.value]
		"damage":
			match kind:
				&"gather": return "%s: %d AP more" % [target, n.value]
				&"terrain" when sk.damage == 0: return "%s: %d damage to an enemy standing on what it lays" % [target, n.value]
				&"swap": return "%s: %d damage to an enemy it changes with" % [target, n.value]
				&"ward": return "%s: %d AP more in its next turn" % [target, n.value]
				&"burnout": return "%s: %d AP more" % [target, n.value]
				&"bloom", &"stoke": return "%s: one more step larger" % target
				&"barb": return "%s: %d more damage to who runs into it" % [target, n.value]
				&"temper": return "%s: %d AP more in its next turn" % [target, n.value]
				&"ebb": return "%s: %d more free step" % [target, n.value]
				&"farther": return "%s: %d square further" % [target, n.value]
				&"stand": return "%s: 1 less damage until its next turn" % target
				&"split": return "%s: the new Copies have %d HP more" % [target, n.value]
				&"nourish": return "%s: %d HP more" % [target, n.value]
				&"tailwind": return "%s: %d Movement more" % [target, n.value]
				&"quicken": return "%s: %d Speed more" % [target, n.value]
				&"gnaw": return "%s: %d HP more" % [target, n.value]
				&"swallow": return "%s: a Copy with %d HP more" % [target, n.value]
			return "%s: +%d damage" % [target, n.value]
		"push":
			match kind:
				&"swap": return "%s: then pushes the monster it changed with %d" % [target, n.value]
				&"throw": return "%s: then pushes it on %d" % [target, n.value]
				&"rockburst": return "%s: pushes who stands beside the Block %d away from it" % [target, n.value]
				&"join": return "%s: pushes %d all around where it arrives" % [target, n.value]
				&"jump": return "%s: pushes %d all around where it lands" % [target, n.value]
				&"burrow", &"walk": return "%s: pushes %d all around where it arrives" % [target, n.value]
				&"wake": return "%s: then pushes who stands ahead %d" % [target, n.value]
			return ("%s: pushes %d" if sk.push == 0 else "%s: moves %d further") % [target, n.value]
		"cost": return "%s: costs %d AP less" % [target, n.value]
		"larger": return "%s: a step larger" % target
		"hits": return "%s: %d more hit to a Statue" % [target, n.value]
		"also", "twist": return "%s: %s" % [target, BattleTerms.also_text(StringName(n.value), sk.reach)]
		"reach":
			if kind == &"grip":
				return "%s: %d Movement more in this turn" % [target, n.value]
			if kind == &"runner":
				return "%s: its Copy has %d Movement more" % [target, n.value]
			if kind == &"tide":
				return "%s: first lays a Flow on the square ahead" % target
			if kind == &"split":
				return "%s: the new Copies have %d Movement" % [target, n.value]
			return "%s: +%d squares" % [target, n.value]
		"shape": return ("%s: on %s" if kind in [&"terrain", &"swap", &"whirl", &"gate", &"swallow", &"gnaw", &"snuff"] else "%s: hits %s") % [target, BattleTerms.shape_text(StringName(n.value))]
		"trait": return BattleTerms.TRAITS[StringName(n.target)][1]
	return String(n.effect)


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
		category = s.category, shape = s.shape, reach = s.reach, lays = s.lays, uses = 1, flags = []}


static func tamer_node_text(n: Dictionary) -> String:
	if n.effect == "passive":
		return BattleTerms.TAMER_PASSIVES[StringName(n.value)][1]
	var kind: StringName = tamer_skill(StringName(n.target)).kind
	match n.effect:
		"shape": return "takes %s" % BattleTerms.TAMER_WHERE.get(StringName(n.value), "?")
		"push": return "moves 1 square further"
		"uses": return "one more use per battle"
		"flag": return BattleTerms.TAMER_FLAGS.get(StringName(n.value), String(n.value))
		"damage":
			match kind:
				&"rally": return "%d AP more" % n.value
				&"terrain": return "%d damage to every Copy next to the new Block" % n.value
				&"now": return "the attack deals %d more damage" % n.value
				&"break": return "%d damage to the Copy whose attack is broken" % n.value
			return "%d more damage" % n.value
	return String(n.effect)
