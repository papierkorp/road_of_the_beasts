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
## The ids of the masteries of its own.
const MASTERY_IDS: Array[String] = ["own_mastery", "own_mastery2"]
const SHAPE_NEXT := BattleTerms.SHAPE_NEXT
## The families of shapes as they are shown: [name, its ladder from the smallest on]. The last one holds the
## special shapes, which stand on no ladder; the cup is for terrain alone. A basic skill goes by `BattleTerms.GROWS`.
const SHAPE_LADDERS := [
	["Ahead", [&"front", &"line2", &"line3"]],
	["Broad", [&"arc", &"wide", &"block"]],
	["Far", [&"far", &"reach23", &"cross"]],
	["Around", [&"ring", &"ring2", &"burst"]],
	["Special (no ladder; the Cup for terrain only)", [&"reach234", &"circle", &"hammer", &"claws", &"bend", &"cup", &"row", &"rows", &"legs", &"alllegs", &"ray", &"wings", &"span", &"halo", &"moon", &"zigzag", &"longzigzag", &"spot", &"plus", &"broadside", &"longbroadside"]],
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


## The effects of a node that raise what a monster gives its Statue.
const STATUE_EFFECTS: Array[String] = ["copies", "copy_rounds", "power", "statue_moves"]
const TALENT_NAMES: Array[String] = ["Common", "Gifted", "Blessed"]
## Of 100 monsters that spawn, how many have talent 1, 2 and 3.
const TALENT_ODDS: Array[int] = [60, 30, 10]
## The kinds of skills that go further by their `reach`.
const REACH_KINDS: Array[StringName] = [&"dash", &"leap", &"jump", &"flight"]

## The kinds of skills at once whose `damage` is damage to a Copy (`hits_at_once`).
const BLOW_KINDS: Array[StringName] = [&"strike", &"dash", &"shot", &"jump", &"cord", &"flood", &"rockburst", &"blast", &"terrain"]

static var _skills := {}
static var _species := {}
static var _trees := {}
static var _tamer_skills := {}
## The basic Strike and the own attacks at once: `NxBattle.BLOW` is their damage.
static var _blows := {}
static var _loaded := false


static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	_skills = _load_dir(SKILL_DIR)
	_species = _load_dir(MONSTERS_DIR)
	_trees = _load_dir(TREE_DIR)
	_tamer_skills = _load_dir(TAMER_SKILL_DIR)
	_blows.clear()
	for id: StringName in [&"strike"] + _species.values().map(func(sp: NxMonster) -> StringName: return sp.signature):
		if _skills.has(id) and _skills[id].kind in BLOW_KINDS and _skills[id].damage > 0 and _skills[id].also != &"halve":
			_blows[id] = true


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


## The Kin pools (one of `TREE_DIR` each, named `kin_*`), that of the Void too.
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


## Every node the tree of a monster can be drawn from: its own, its Kin and its Element.
static func nodes(sp: NxMonster) -> Array[Dictionary]:
	var out := own_nodes(sp)
	for id in sp.trees:
		out.append_array(NxBasics.nodes(id))
	return out


## The own skill of a monster as it has it.
static func own_card(sp: NxMonster) -> Dictionary:
	var c := card(sp.signature)
	c.own = true
	return NxBasics.own_surge(c) if skill(sp.signature).own_surge else c


## The node that teaches a skill.
static func learn_node(id: StringName) -> Dictionary:
	return {id = "learn_%s" % id, name = skill(id).display_name, effect = "learn", target = String(id), value = 0, tier = 1}


static func trait_node(id: StringName) -> Dictionary:
	return {id = "trait_%s" % id, name = BattleTerms.TRAITS[id][0], effect = "trait", target = String(id), value = 0}


## The small pool of a monster itself: the upgrades of its own skill and its masteries (a passive, a change to its own skill or something
## for its Statue).
static func own_nodes(sp: NxMonster) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ups := skill(sp.signature).upgrades
	for k in ups.size():
		var up: Dictionary = ups[k]
		var given: bool = up.effect == "trait"
		out.append({id = "own_up%d" % (k + 1), name = up.name, effect = up.effect, target = String(up.value) if given else String(sp.signature), value = 0 if given else up.value})
		if skill(sp.signature).kind != &"passive":
			out[-1].on = String(sp.signature)
			if up.has("speed"):
				out[-1].speed = up.speed
		if up.has("category"):
			out[-1].category = up.category
	for k in sp.masteries.size():
		var m: Dictionary = sp.masteries[k]
		out.append({id = MASTERY_IDS[k], name = m.name, mastery = true}.merged(own_change(sp, m)))
		if m.has("more"):
			out[-1].more = m.more.map(func(x: Dictionary) -> Dictionary: return own_change(sp, x))
	return out


## What {effect, value} of an own mastery changes: a skill or a passive of its own, its Statue, a stat, else its own skill.
static func own_change(sp: NxMonster, m: Dictionary) -> Dictionary:
	if m.effect in ["learn", "trait"]:
		return {effect = m.effect, target = String(m.value), value = 0}
	return {effect = m.effect, target = "" if BODY_STATS.has(m.effect) or m.effect in STATUE_EFFECTS else String(sp.signature), value = m.value}


## The nodes of the tamer's tree.
static func tree_nodes(id: StringName) -> Array[Dictionary]:
	_ensure()
	return _trees[id].nodes if _trees.has(id) else [] as Array[Dictionary]


## The Element pools (one of `TREE_DIR` each, named `elem_*`).
static func element_ids() -> Array[StringName]:
	_ensure()
	var ids: Array[StringName] = []
	for id: StringName in _trees:
		if String(id).begins_with("elem_"):
			ids.append(id)
	ids.sort_custom(func(a, b): return String(a) < String(b))
	return ids


## What a species has before it has learned anything, in words.
static func body_text(sp: NxMonster) -> String:
	return "%d HP · a Statue with %d Power · %d AP · %d Movement · %d Speed" % [NxStats.LEAST[0], NxStats.LEAST[3], NxStats.LEAST[2], NxStats.LEAST[1], sp.speed]


## Stat bonuses from an innate body start at Foundation. Its other traits work from birth.
static func body_bonus(sp: NxMonster) -> String:
	var words := PackedStringArray()
	var gives := skill(sp.signature).gives
	for key: String in BODY_STATS:
		if gives.has(key):
			words.append("%+d %s" % [gives[key], BODY_STATS[key]])
	return ", ".join(words)


## The species the random battles draw: every Kin and every Element (the Void apart) twice, no pair of them twice.
const TEST_SET: Array[StringName] = [&"emberfang", &"raincrane", &"duskviper", &"sparkflies", &"rootcrag", &"bellwarden", &"reedtoad", &"bladesoul",
		&"galehound", &"dustvulture", &"kilnguard", &"razorgrass", &"thornback", &"leechtide", &"hollowmask", &"thundereel"]


## The species every random draw for a battle takes: the test set, until the battle stands.
static func drawn_ids() -> Array[StringName]:
	return TEST_SET.duplicate()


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
			if absi(int(up.get("speed", 0))) > 3:
				out.append("skill %s: the upgrade %s changes Speed by more than 3" % [id, up.name])
			if up.effect in ["also", "twist"] and not BattleTerms.ALSO.has(StringName(up.value)):
				out.append("skill %s: the upgrade %s does the unknown %s" % [id, up.name, up.value])
		if s.own_surge and (s.kind != &"surge" or s.also == &"" and SHAPE_NEXT.has(s.shape)):
			out.append("skill %s: is a Surge and brings nothing of its own" % id)
		for word in s.twists:
			if not BattleTerms.ALSO.has(word):
				out.append("skill %s: %s on top is unknown" % [id, word])
		if s.also != &"" and not BattleTerms.ALSO.has(s.also):
			out.append("skill %s: %s besides is unknown" % [id, s.also])
		for given: Dictionary in [s.gives]:
			for key: String in given:
				if not (key == "trait" and BattleTerms.TRAITS.has(StringName(given[key]))) and not key in ["hp", "ap", "movement", "speed", "copies", "copy_rounds", "power"]:
					out.append("skill %s: gives the unknown %s" % [id, key])
		if not s.kind in [&"surge", &"leap", &"passive"] + BattleTerms.SELF_KINDS + BattleTerms.TRICK_KINDS and (s.damage > 1 or s.damage > 0 and not _blows.has(id) and s.upgrades.any(func(up: Dictionary) -> bool: return up.effect == "damage")):
			out.append("skill %s: more than 1 as damage at once (`BLOW` sets what that is)" % id)
		if s.kind == &"passive" and s.gives.is_empty():
			out.append("skill %s: is no card and gives nothing" % id)
		if not s.kind in [&"strike", &"surge", &"dash", &"leap", &"terrain", &"turn", &"hold", &"jump", &"tide", &"delay", &"usurp", &"shot", &"exchange", &"breakoff", &"blast", &"passive", &"move"] + BattleTerms.SELF_KINDS + BattleTerms.BOARD_KINDS + BattleTerms.TRICK_KINDS:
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
		if id == TAMER_TREE:
			continue
		var ups: Array = NxBasics.upgrades_of(id)
		for up: Dictionary in ups + t.masteries:
			for basic: String in up.get("on", {}):
				if not NxMarks.BASIC.has(StringName(basic)):
					out.append("pool %s: %s is for the unknown %s" % [id, up.name, basic])
				for key: String in up.on[basic]:
					if not BattleTerms.MARKS.has(key) and not NxBasics.CATEGORY.has(key) and not key in ["hp_uses", "gain_uses"] and not key.begins_with("more_") and not key.begins_with("least_") and key != "if_hp_hpshare":
						out.append("pool %s: %s does the unknown %s" % [id, up.name, key])
		for up: Dictionary in ups + t.masteries:
			if (ups + t.masteries).filter(func(o: Dictionary) -> bool: return o.name == up.name).size() > 1:
				out.append("pool %s: two things are called %s" % [id, up.name])
		for up: Dictionary in ups:
			if absi(NxBasics.speed(up)) > 3:
				out.append("pool %s: the upgrade %s changes Speed by more than 3" % [id, up.name])
		for m in t.masteries:
			if m.has("speed"):
				out.append("pool %s: the mastery %s brings Speed" % [id, m.name])
			if m.get("effect", "") == "learn" and not _skills.has(StringName(m.value)) or m.get("effect", "") == "trait" and not BattleTerms.TRAITS.has(StringName(m.value)):
				out.append("pool %s: its mastery %s gives the unknown %s" % [id, m.name, m.value])
		for sk in t.cards:
			if not _skills.has(sk):
				out.append("pool %s: unknown skill %s" % [id, sk])
		for word in t.passives:
			if not BattleTerms.TRAITS.has(word):
				out.append("pool %s: unknown passive %s" % [id, word])
		if t.masteries.size() != (0 if t.apart else 2):
			out.append("pool %s: %d masteries" % [id, t.masteries.size()])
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
		if not sp.first in [&"strike", &"surge"] or not sp.first_mark in [&"kin", &"elem"]:
			out.append("monster %s: no first attack" % id)
		if sp.speed < 1 or sp.speed > 100:
			out.append("monster %s: Speed %d" % [id, sp.speed])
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
		var all := nodes(sp)
		var ids := {}
		for n in all:
			if ids.has(n.id):
				out.append("monster %s: node %s twice" % [id, n.id])
			ids[n.id] = true
		for n in all:
			if n.effect in ["learn", "damage", "push", "shape", "cost", "reach", "hits", "also", "twist", "uses", "larger"] and not _skills.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown skill %s" % [id, n.id, n.target])
			if n.effect == "trait" and not BattleTerms.TRAITS.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown trait %s" % [id, n.id, n.target])
			if n.effect == "shape" and not BattleTerms.SHAPES.has(StringName(n.value)):
				out.append("monster %s: node %s names the unknown shape %s" % [id, n.id, n.value])
	return out


## Whether a card is an attack at once with damage of its own.
static func hits_at_once(c: Dictionary) -> bool:
	return c.kind in BLOW_KINDS and int(c.damage) > 0


## A skill as a monster carries it: a plain copy the tree may change.
static func card(id: StringName) -> Dictionary:
	var s := skill(id)
	return {id = s.id, name = s.display_name, kind = s.kind, cost = s.cost, damage = NxBattle.BLOW if _blows.has(id) else s.damage, push = s.push,
		category = s.category, shape = s.shape, reach = s.reach, lays = s.lays, hits = s.hits, also = s.also, uses = s.uses, gives = s.gives, twists = s.twists.duplicate()}


## Whether everything a node names still exists: a monster keeps its tree, also when a skill or a word is gone since.
static func known(n: Dictionary) -> bool:
	if n.has("pool"):
		return NxBasics.known(n)
	for part: Dictionary in [n] + n.get("more", []):
		match part.get("effect", ""):
			"learn":
				if skill(StringName(part.target)) == null:
					return false
			"trait":
				if not BattleTerms.TRAITS.has(StringName(part.target)):
					return false
			"also", "twist":
				if not BattleTerms.ALSO.has(StringName(part.value)):
					return false
	return true


## What kind of thing a node of a monster's pools is, as its button says first.
static func node_kind(n: Dictionary) -> String:
	if n.get("mastery", false):
		return "MASTERY"
	if n.effect in STATUE_EFFECTS and n.effect != "power":
		return "STATUE NODE"
	match n.effect:
		"learn", "card": return "SKILL"
		"trait": return "PASSIVE"
		"hp", "ap", "movement", "speed", "power": return "STAT"
	return "UPGRADE"


## What a node does; a node with a second thing says both.
static func node_text(n: Dictionary) -> String:
	if not known(n):
		return "This is no longer in the game: it gives nothing"
	var text := _node_text(n)
	for more: Dictionary in n.get("more", []):      # a skill named before is not named again
		text += " · " + _node_text(more)
	return text + (" · " + BattleTerms.speed_text(n.speed) if n.has("speed") else "")


## What a mastery does, in the short words of the cards.
static func mastery_text(n: Dictionary) -> String:
	if n.has("pool"):
		return NxBasics.text(n)
	return " · ".join(([n] + n.get("more", [])).map(func(part: Dictionary) -> String:
		match part.effect:
			"trait": return CardLines.trait_text(StringName(part.target))
			"learn": return "teaches %s" % skill(StringName(part.target)).display_name
		return _node_text(part)))


## The passives a monster has by a mastery.
static func mastery_traits(n: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	if n.has("pool"):
		var m := NxBasics.named(tree(StringName(n.pool)).masteries, n.name)
		if m.get("effect", "") == "trait":
			out.append(StringName(m.value))
	else:
		for part: Dictionary in [n] + n.get("more", []):
			if part.effect == "trait":
				out.append(StringName(part.target))
	return out


## The Speed a node brings besides what it does; only upgrades of skills do.
static func node_speed(n: Dictionary) -> int:
	if n.get("effect", "") == "fx" and known(n):
		return NxBasics.speed(NxBasics.named(NxBasics.upgrades_of(StringName(n.pool)), n.name))
	return int(n.get("speed", 0))


static func _node_text(n: Dictionary) -> String:
	if n.has("pool"):
		return NxBasics.text(n)
	var sk := skill(StringName(n.get("target", ""))) if String(n.get("target", "")) != "" else null
	var target := sk.display_name if sk != null else ""
	var kind: StringName = sk.kind if sk != null else &""
	match n.effect:
		"hp": return "+%d HP" % n.value
		"ap": return "+%d AP" % n.value
		"movement": return "+%d Movement" % n.value
		"speed": return "+%d Speed" % n.value
		"copies": return "its Statue has %d more Copy at one time; its Copies have at most %d HP and %d AP less" % [n.value, NxStats.COPY_HP, -NxStats.COPY_AP]
		"copy_rounds": return "a missing Copy comes %d round sooner" % n.value
		"power": return "+%d Power for its Statue" % n.value
		"statue_moves": return "its own side can push and pull its Statue, 1 square per action"
		"learn": return BattleTerms.card_text(card(StringName(n.target)))
		"uses": return "%s: %d more use a battle" % [target, n.value]
		"damage":
			match kind:
				&"terrain" when sk.damage == 0: return "%s: %d damage to an enemy standing on what it lays" % [target, n.value]
				&"grow": return "%s: %d HP more" % [target, n.value]
				&"stand": return "%s: 1 less damage until its next turn" % target
				&"split": return "%s: the new Copies have %d HP more" % [target, n.value]
				&"nourish": return "%s: %d HP more" % [target, n.value]
				&"tailwind": return "%s: %d Movement more" % [target, n.value]
				&"gnaw": return "%s: %d HP more" % [target, n.value]
				&"swallow": return "%s: a Copy with %d HP more" % [target, n.value]
			return "%s: +%d damage" % [target, n.value]
		"push":
			match kind:
				&"rockburst": return "%s: pushes who stands beside the Block %d away from it" % [target, n.value]
				&"jump": return "%s: pushes %d all around where it lands" % [target, n.value]
				&"burrow", &"walk": return "%s: pushes %d all around where it arrives" % [target, n.value]
			return ("%s: pushes %d" if sk.push == 0 else "%s: moves %d further") % [target, n.value]
		"cost": return "%s: costs %d AP less" % [target, n.value]
		"larger": return "%s: 1 size larger" % target
		"hits": return "%s: takes %d more Power from a Statue" % [target, n.value]
		"also", "twist": return "%s: %s" % [target, BattleTerms.also_text(StringName(n.value), sk.reach)]
		"reach":
			if kind == &"tide":
				return "%s: first lays a Flow on the square ahead" % target
			if kind == &"split":
				return "%s: the new Copies have %d Movement" % [target, n.value]
			return "%s: +%d squares" % [target, n.value]
		"shape": return ("%s: on %s" if kind in [&"terrain", &"whirl", &"gate", &"swallow", &"gnaw", &"snuff"] else "%s: hits %s") % [target, BattleTerms.shape_text(StringName(n.value))]
		"trait": return BattleTerms.TRAITS[StringName(n.target)][1]
	return String(n.effect)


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
