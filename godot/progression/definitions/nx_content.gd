class_name NxContent
extends RefCounted
## What there is to have: skills, species, pools and tamer skills from res://progression/data, and the nodes they
## make. The words a card is written in are those of the battle (`BattleTerms`). Docs: docs/battle/monsters.md.

const SKILL_DIR := "res://progression/data/skills"
const MONSTERS_DIR := "res://progression/data/monsters"
const TREE_DIR := "res://progression/data/trees"
const TAMER_SKILL_DIR := "res://progression/data/tamer_skills"
## The tree of the tamer (one of `TREE_DIR`).
const TAMER_TREE := &"tamer"
const BODY_STATS := {"hp": "HP", "movement": "Movement", "ap": "AP", "power": "Power", "speed": "Speed"}
const STAGES: Array[String] = ["Qi Gathering", "Foundation", "Core", "Immortal"]
## The steps of a stage: of a monster, whose steps are its choices, and of the tamer.
const STEPS := 3
const TAMER_STEPS := 4
## The families of shapes as they are shown: [name, its steps from the smallest on] (`BattleTerms.GROWS`).
const SHAPE_LADDERS := [
	["Ahead", [&"front", &"line2", &"line3"]],
	["Broad", [&"arc", &"wide", &"block"]],
	["Around", [&"ring", &"ring2", &"burst"]],
	["Far", [&"far", &"reach23", &"reach234"]],
	["Far and broad", [&"row", &"rows"]],
	["Far and around", [&"halo"]],
]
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


## A pool of `data/trees`, or null.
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


## The pools whose id begins with `prefix`, by name.
static func _pools(prefix: String) -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	ids.assign(_trees.keys().filter(func(id: StringName) -> bool: return String(id).begins_with(prefix)))
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## The Kin pools, that of the Void too.
static func kin_ids() -> Array[StringName]:
	return _pools("kin_")


static func element_ids() -> Array[StringName]:
	return _pools("elem_")


## Every pool but those of single species, that of everybody first.
static func pool_ids() -> Array[StringName]:
	return ([NxBasics.GENERAL] as Array[StringName]) + kin_ids() + element_ids()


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


## Every node of a pool, or of the own one of a species: its marks with the first skill each goes on, its passives, its masteries.
static func pool_nodes(id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in NxBasics.marks_of(id):
		for base: String in m.on:
			for b in NxBasics.all_basics().filter(func(x: StringName) -> bool: return String(x) == base or String(NxBasics.basic_of(x)) == base):
				out.append(NxBasics.mark_node(b, b, id, m))
	out.append_array(own_changes(species(id)) if species(id) != null else [] as Array[Dictionary])
	for word in tree(id).passives if species(id) == null else [] as Array[StringName]:
		out.append(trait_node(word))
	for m in NxBasics.masteries_of(id):
		out.append(NxBasics.mastery_node(id, m))
	return out


## What an own pool has that changes no card but the monster: a node each, a passive.
static func own_changes(sp: NxMonster) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in sp.marks.filter(func(x: Dictionary) -> bool: return x.has("effect") and not x.has("on")):
		out.append({id = "%s/%s" % [sp.id, m.name], name = m.name}.merged(NxBasics.parts(m)[0]))
	return out


## The node that teaches a skill.
static func learn_node(id: StringName) -> Dictionary:
	return {id = "learn_%s" % id, name = skill(id).display_name, effect = "learn", target = String(id), value = 0, tier = 1}


static func trait_node(id: StringName) -> Dictionary:
	return {id = "trait_%s" % id, name = BattleTerms.TRAITS[id][0], effect = "trait", target = String(id), value = 0}


## The nodes of the tamer's tree.
static func tree_nodes(id: StringName) -> Array[Dictionary]:
	_ensure()
	return _trees[id].nodes if _trees.has(id) else [] as Array[Dictionary]


## What a species has before it has learned anything, in words.
static func body_text(sp: NxMonster) -> String:
	return "%d HP · a Statue with %d Power · %d AP · %d Movement · %d Speed" % (func(s: Array) -> Array: return [s[0], s[3], s[2], s[1], sp.speed]).call(NxStats.natural(1, sp))


## What its own passive adds to its stats, from Foundation on. Its trait works from birth.
static func body_bonus(sp: NxMonster) -> String:
	var words := PackedStringArray()
	var gives := gives_of(sp)
	for key: String in BODY_STATS:
		if gives.has(key):
			words.append("%+d %s" % [gives[key], BODY_STATS[key]])
	return ", ".join(words)


## What a species has by its own passive.
static func gives_of(sp: NxMonster) -> Dictionary:
	return skill(sp.passive).gives if sp.passive != &"" else {}


## The test set: every Kin and every Element (the Void apart) four times, no pair of them twice, each with a pool of its own.
const TEST_SET: Array[StringName] = [&"abysskraken", &"reedtoad", &"thundereel", &"brinemaw", &"emberfang", &"galehound", &"ironmane", &"mossback",
		&"ashbloom", &"razorgrass", &"rootcrag", &"stormwillow", &"dunecrawler", &"mirefang", &"nightcoil", &"thornback",
		&"bladesoul", &"hollowmask", &"kitespirit", &"wicklight", &"bellwarden", &"gatelion", &"kilnguard", &"thunderdrum",
		&"galelocusts", &"leechtide", &"sparkflies", &"gravecrawler", &"dustvulture", &"raincrane", &"razorcrow", &"bloomwing"]


## The species every random draw for a battle takes, until the battle stands: the test set.
static func drawn_ids() -> Array[StringName]:
	return TEST_SET.duplicate()


## Every species, those of the random battles first.
static func shown_ids() -> Array[StringName]:
	var out := drawn_ids()
	out.append_array(species_ids().filter(func(id: StringName) -> bool: return not id in out))
	return out


## What is wrong with the content, one line each; empty when it is sound.
static func problems() -> Array[String]:
	_ensure()
	var out: Array[String] = []
	for id: StringName in _skills:
		var s: NxSkill = _skills[id]
		if not BattleTerms.SHAPES.has(s.shape) and not s.kind in BattleTerms.NO_SHAPE:
			out.append("skill %s: unknown shape %s" % [id, s.shape])
		if not NxKit.KINDS.has(s.kind) and s.kind != &"passive":
			out.append("skill %s: unknown kind %s" % [id, s.kind])
		if s.category.is_empty():
			out.append("skill %s: no category" % id)
		if s.kind == &"passive" and s.gives.is_empty():
			out.append("skill %s: is no card and gives nothing" % id)
		if s.kind == &"terrain" and not s.lays in [&"block", &"flow"]:
			out.append("skill %s: lays the unknown %s" % [id, s.lays])
		for key: String in s.gives:
			if not (key == "trait" and BattleTerms.TRAITS.has(StringName(s.gives[key]))) and not NxKit.EFFECTS.has(StringName(key)):
				out.append("skill %s: gives the unknown %s" % [id, key])
	for n in tamer_nodes():
		if n.effect == "passive" and not BattleTerms.TAMER_PASSIVES.has(StringName(n.value)):
			out.append("tamer node %s: unknown passive %s" % [n.id, n.value])
		if n.effect != "passive" and not _tamer_skills.has(StringName(n.target)):
			out.append("tamer node %s: unknown skill %s" % [n.id, n.target])
		if not n.has("tier") or not n.effect in ["shape", "push", "damage", "uses", "flag", "passive"]:
			out.append("tamer node %s: no tier or unknown effect %s" % [n.id, n.effect])
	var names := {}                            # of a mark → its pool: each name stands for one thing
	for id in pool_ids():
		var t := tree(id)
		out.append_array(_wrong(id, t.marks, t.masteries, t.basics, names))
		for word in t.passives:
			if not BattleTerms.TRAITS.has(word):
				out.append("pool %s: unknown passive %s" % [id, word])
		if id != NxBasics.GENERAL and (t.masteries.size() != 2 or t.marks.size() < 4):
			out.append("pool %s: %d marks, %d masteries" % [id, t.marks.size(), t.masteries.size()])
	for id: StringName in _species:
		var sp: NxMonster = _species[id]
		if not _trees.has(sp.kin) or not String(sp.kin).begins_with("kin_"):
			out.append("monster %s: unknown Kin %s" % [id, sp.kin])
			continue
		if sp.element == &"" and tree(sp.kin).apart:      # the Void has no Element
			pass
		elif not _trees.has(sp.element) or not String(sp.element).begins_with("elem_"):
			out.append("monster %s: unknown Element %s" % [id, sp.element])
			continue
		if not sp.first in [&"strike", &"surge"]:
			out.append("monster %s: no first attack" % id)
		if sp.speed < 1 or sp.speed > 100:
			out.append("monster %s: Speed %d" % [id, sp.speed])
		if sp.passive != &"" and (skill(sp.passive) == null or skill(sp.passive).kind != &"passive"):
			out.append("monster %s: unknown passive %s" % [id, sp.passive])
		if sp.marks.is_empty() != sp.mastery.is_empty():
			out.append("monster %s: marks and no mastery, or the other way round" % id)
		for key: String in sp.start:
			if not key in NxStats.FIELDS:
				out.append("monster %s: begins with the unknown %s" % [id, key])
		out.append_array(_wrong(id, sp.marks, NxBasics.masteries_of(id), sp.basics, names))
		if sp.marks.is_empty() and (not sp.start_pool in sp.trees or not sp.second_pool in sp.trees or sp.trees.size() > 1 and sp.second_pool == sp.start_pool
				or not NxBasics.basics_of(sp).has(sp.second) or sp.second == sp.first or NxBasics._begins([sp.start_pool], [sp.first]).is_empty()
				or NxBasics._begins([sp.second_pool], [sp.second]).is_empty()):
			out.append("monster %s: how it begins (start_pool, second, second_pool) does not fit" % id)
	return out


## What is wrong with the marks and the masteries of a pool.
static func _wrong(id: StringName, marks: Array, masteries: Array, basics: Array, names: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for b: StringName in basics:
		if skill(b) == null or NxBasics.basic_of(b) == &"":
			out.append("pool %s: unknown basic skill %s" % [id, b])
	for m: Dictionary in marks + masteries:
		if names.has(m.name):
			out.append("pool %s: %s is a name of %s too" % [id, m.name, names[m.name]])
		names[m.name] = id
		for base: String in m.get("on", {}):
			if NxBasics.basic_of(StringName(base)) == &"" or base.contains("_") and skill(StringName(base)) == null:
				out.append("pool %s: %s is for the unknown %s" % [id, m.name, base])
			for key: String in m.on[base]:
				if not NxKit.MARKS.has(NxKit.mark_word(key)) and not key in ["kind", "announces"] or key == "kind" and not BattleTerms.KIND_MARKS.has(m.on[base].kind):
					out.append("pool %s: %s does the unknown %s" % [id, m.name, key])
			out.append_array(_unknown({effect = "announce", value = m.on[base].get("announces", {})}).map(func(key: String) -> String: return "pool %s: %s does the unknown %s" % [id, m.name, key]))
		for part: Dictionary in NxBasics.parts(m):
			if part.effect == "learn" and skill(StringName(part.target)) == null or part.effect == "trait" and not BattleTerms.TRAITS.has(StringName(part.target)) \
					or not part.effect in ["learn", "trait", "announce", "felled"] and not NxKit.EFFECTS.has(StringName(part.effect)):
				out.append("pool %s: %s gives the unknown %s %s" % [id, m.name, part.effect, part.value])
			out.append_array(_unknown(part).map(func(key: String) -> String: return "pool %s: %s does the unknown %s" % [id, m.name, key]))
	for m: Dictionary in marks:
		if absi(NxBasics.speed(m)) > 3:
			out.append("pool %s: %s changes Speed by more than 3" % [id, m.name])
	for m: Dictionary in masteries:
		if m.has("speed") or not m.has("text"):
			out.append("pool %s: the mastery %s brings Speed or has no text" % [id, m.name])
	return out


## The words of `announce` and `felled` the battle does not know.
static func _unknown(part: Dictionary) -> Array:
	var words: Dictionary = {"announce": NxKit.ANNOUNCES, "felled": NxKit.FELLED}.get(part.effect, {})
	return part.value.keys().filter(func(key: String) -> bool: return not words.has(StringName(key))) if not words.is_empty() else []


## A skill as a monster carries it, a basic one without any mark: a plain copy its marks may change.
static func card(id: StringName) -> Dictionary:
	var s := skill(id)
	var c := {id = s.id, name = s.display_name, kind = s.kind, basic = NxBasics.basic_of(id), base = s.id, cost = s.cost, damage = NxBattle.BLOW if id == &"strike" else s.damage, push = s.push,
		category = s.category, shape = s.shape, way = &"", reach = s.reach, lays = s.lays, hits = s.hits, uses = s.uses, gives = s.gives,
		marks = {}, marked = [], announces = {}, price = s.price, speed = 0}
	NxMarks.put(c, s.words)
	return c


## Whether everything a node names is in the game; a monster is kept with its tree.
static func known(n: Dictionary) -> bool:
	if n.has("pool"):
		return NxBasics.known(n)
	match n.get("effect", ""):
		"learn": return skill(StringName(n.target)) != null
		"trait": return BattleTerms.TRAITS.has(StringName(n.target))
	return true


## What kind of thing a node of a monster's pools is, as its button says first.
static func node_kind(n: Dictionary) -> String:
	match n.effect:
		"mastery": return "MASTERY"
		"learn", "card": return "SKILL"
		"trait": return "PASSIVE"
		"mark": return "MARK"
	return "STAT"


static func node_text(n: Dictionary) -> String:
	if n.has("pool"):
		return NxBasics.text(n)
	match n.effect:
		"learn": return BattleTerms.card_text(card(StringName(n.target)))
		"trait": return BattleTerms.TRAITS[StringName(n.target)][1]
		"felled": return BattleTerms.felled_text(n.value)
		"announce": return BattleTerms.announce_text(n.value, true)
		"copies": return "its Statue has %d more Copy at one time; its Copies have at most %d HP and %d AP less" % [n.value, NxStats.COPY_HP, -NxStats.COPY_AP]
		"copy_rounds": return "a missing Copy comes %d round sooner" % n.value
	return "%+d %s" % [n.value, BODY_STATS[n.effect]]


## The passives a monster has by a mastery.
static func mastery_traits(n: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	for part: Dictionary in NxBasics.parts(NxBasics.mastery_of(n)):
		if part.effect == "trait":
			out.append(StringName(part.target))
	return out


## The Speed a node brings besides what it does: only marks do.
static func node_speed(n: Dictionary) -> int:
	return NxBasics.speed(NxBasics.mark_of(n)) if n.get("effect", "") in ["mark", "card"] else 0


## The name of a pool.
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
