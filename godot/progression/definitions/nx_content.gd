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
## The ids of the two masteries of its own; a monster takes one of them.
const MASTERY_IDS: Array[String] = ["own_mastery", "own_mastery2"]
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


## The pool the foreign entries of a monster are drawn from (one of `TREE_DIR`): own skills of other monsters, weaker: no
## upgrades, no mastery. Its talent (1 to 3) says how many stand at each skill knot (`NxDrawnTree`).
const SPECIAL_POOL := &"special_pool"
## The effects of a node that raise what a monster gives its Statue.
const STATUE_EFFECTS: Array[String] = ["copies", "copy_rounds", "power", "statue_moves"]
const TALENT_NAMES: Array[String] = ["Common", "Gifted", "Blessed"]
## Of 100 monsters that spawn, how many have talent 1, 2 and 3.
const TALENT_ODDS: Array[int] = [60, 30, 10]
## The kinds of skills that go further by their `reach`.
const REACH_KINDS: Array[StringName] = [&"dash", &"leap", &"jump", &"drive", &"shed", &"wake", &"flight"]

## The kinds of skills at once whose `damage` is damage to a Copy (`hits_at_once`).
const BLOW_KINDS: Array[StringName] = [&"strike", &"dash", &"shot", &"jump", &"cord", &"flood", &"rockburst", &"blast", &"terrain"]

static var _skills := {}
static var _species := {}
static var _trees := {}
static var _tamer_skills := {}
## The Strikes and the own attacks at once: `NxBattle.BLOW` is their damage.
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
	for id: StringName in _trees.values().map(func(t: NxTree) -> StringName: return t.strike) + _species.values().map(func(sp: NxMonster) -> StringName: return sp.signature):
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


## Every node the tree of a monster can be drawn from: its own, its Kin, its Element and the foreign entries.
static func nodes(sp: NxMonster) -> Array[Dictionary]:
	return own_nodes(sp) + tree_nodes(sp.kin) + tree_nodes(sp.element) + special_pool(sp)


## The attacks of a monster: the announced one of its Element (the Void has none) and the Strike of its Kin.
static func attacks(sp: NxMonster) -> Array[StringName]:
	var out: Array[StringName] = [strike(sp)]
	if attack(sp) != &"":
		out.push_front(attack(sp))
	return out


## What it knows from the start beside its own skill: its attacks, the Void Stasis too.
static func innate(sp: NxMonster) -> Array[StringName]:
	var out := attacks(sp)
	if sp.element == &"":
		out.append(tree(sp.kin).skills[0])
	return out


## The attack at once of its Kin.
static func strike(sp: NxMonster) -> StringName:
	return tree(sp.kin).strike


## The announced attack of its Element, or its own that takes the place of it; empty for the Void.
static func attack(sp: NxMonster) -> StringName:
	if sp.element == &"":
		return &""
	return sp.signature if skill(sp.signature).own_surge else tree(sp.element).skills[0]


## The own skill of a monster as it has it: one that is its Surge does what the attack of its Element does besides, and
## what is its own on top.
static func own_card(sp: NxMonster) -> Dictionary:
	var c := card(sp.signature)
	c.own = true
	if attack(sp) == sp.signature:
		c.elem = true
		c.twists.push_front(c.also)
		c.also = skill(tree(sp.element).skills[0]).also
	return c


## The node that teaches a skill.
static func learn_node(id: StringName) -> Dictionary:
	return {id = "learn_%s" % id, name = skill(id).display_name, effect = "learn", target = String(id), value = 0, tier = 1}


## The small pool of a monster itself: the first two upgrades of its own skill (three of a passive, whose tree has an upgrade
## knot more), its two masteries (a passive, a change to its own skill or something for its Statue) and the passives anybody can have.
static func own_nodes(sp: NxMonster) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ups := skill(sp.signature).upgrades
	for k in mini(3 if skill(sp.signature).kind == &"passive" else 2, ups.size()):
		var up: Dictionary = ups[k]
		var given: bool = up.effect == "trait"
		out.append({id = "own_up%d" % (k + 1), name = up.name, effect = up.effect, target = String(up.value) if given else String(sp.signature), value = 0 if given else up.value})
		if skill(sp.signature).kind != &"passive":
			out[-1].on = String(sp.signature)
			if up.has("speed"):
				out[-1].speed = up.speed
		if up.has("category"):
			out[-1].category = up.category
	for k in sp.masteries.size():                 # its masteries, of which it takes one
		var m: Dictionary = sp.masteries[k]
		out.append({id = MASTERY_IDS[k], name = m.name, mastery = true}.merged(own_change(sp, m)))
		if sp.masteries.size() == 2:
			out[-1].either = MASTERY_IDS[1 - k]
		if m.has("speed"):
			out[-1].speed = m.speed
		if m.has("more"):
			out[-1].more = m.more.map(func(x: Dictionary) -> Dictionary: return own_change(sp, x))
	for word in [&"eager", &"reserve", &"stride", &"flowstep"]:
		if not out.any(func(n: Dictionary) -> bool: return n.effect == "trait" and n.target == word):
			out.append({id = "art_" + String(word), name = BattleTerms.TRAITS[word][0], effect = "trait", target = String(word), value = 0})
	return out


## What {effect, value} of an own mastery changes: a skill or a passive of its own, its Statue, a stat, else its own skill.
static func own_change(sp: NxMonster, m: Dictionary) -> Dictionary:
	if m.effect in ["learn", "trait"]:
		return {effect = m.effect, target = String(m.value), value = 0}
	return {effect = m.effect, target = "" if BODY_STATS.has(m.effect) or m.effect in STATUE_EFFECTS else String(sp.signature), value = m.value}


## The upgrade the tree of a monster offers for a Technique of its Kin or its Element, in an array: the first in the file of
## the skill; empty where it has none.
static func technique_upgrade(id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for up: Dictionary in skill(id).upgrades.slice(0, 1):
		out.append({id = "%s_up" % id, target = String(id), needs = "learn_%s" % id}.merged(up))
	return out


## The nodes of a pool. A Kin: its skills with their upgrades (of Stasis, which the Void knows from the start, the upgrades alone), its upgrades, those of its Strike, its passive. An Element: its two skills, its upgrades and what
## it does for the Statue. The special pool: the skills it holds, weaker (`gift`: what is no card).
static func tree_nodes(id: StringName) -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	if not _trees.has(id):
		return out
	var t: NxTree = _trees[id]
	if String(id).begins_with("kin_") or String(id).begins_with("elem_"):
		var part := String(id).get_slice("_", 0)
		if t.apart:
			for k in skill(t.skills[0]).upgrades.size():
				out.append({id = "%s_up%d" % [t.skills[0], k + 1], target = String(t.skills[0])}.merged(skill(t.skills[0]).upgrades[k]))
		for k in range(0 if part == "kin" and not t.apart else 1, t.skills.size()):
			out.append(learn_node(t.skills[k]))
			out.append_array(technique_upgrade(t.skills[k]))
		for k in t.upgrades.size():
			out.append({id = "%s_up%d" % [part, k + 1], target = "", pool = part}.merged(t.upgrades[k], true))
		for k in t.strike_upgrades.size():
			out.append({id = "strike_up%d" % (k + 1), target = "", pool = "strike"}.merged(t.strike_upgrades[k], true))
		if t.passive != &"":
			out.append({id = "kin_passive", name = BattleTerms.TRAITS[t.passive][0], effect = "trait", target = String(t.passive), value = 0})
		if t.statue_trait != &"":
			out.append({id = "elem_statue", name = BattleTerms.TRAITS[t.statue_trait][0], effect = "trait", target = String(t.statue_trait), value = 0, statue = true})
	elif id == SPECIAL_POOL:
		for sk in t.skills:
			out.append({id = "sp_%s" % sk, name = skill(sk).display_name, effect = "gift" if skill(sk).kind == &"passive" else "learn", target = String(sk), value = 0})
	else:
		out.append_array(t.nodes)
	return out


## Whether an upgrade of a pool changes something on `card`: a Kin's goes on its Strike, an Element's on its announced attack.
static func fits(n: Dictionary, card: Dictionary) -> bool:
	match n.effect:
		"wider": return card.kind in REACH_KINDS or SHAPE_NEXT.has(card.shape) or BattleTerms.SPECIAL_NEXT.has(card.shape)
		"twist": return card.also != StringName(n.value) and not card.twists.has(StringName(n.value))
	return true


## What of the pool a monster can draw: everything but its own skill.
static func special_pool(sp: NxMonster) -> Array[Dictionary]:
	return tree_nodes(SPECIAL_POOL).filter(func(n: Dictionary) -> bool: return StringName(n.target) != sp.signature and not (_marks_a_square(StringName(n.target)) and sp.element in [&"", &"elem_earth"]))


## What of it the tree of a monster can offer: the skills with a card, which stand at skill knots.
static func foreign_skills(sp: NxMonster) -> Array[Dictionary]:
	return special_pool(sp).filter(func(n: Dictionary) -> bool: return n.effect == "learn")


## A signature skill that gives the Surge a light mark on a square of choice: nothing for who has no Surge, and that of
## Earth asks for a square already.
static func _marks_a_square(id: StringName) -> bool:
	return String(gift(id).get("trait", "")) in ["blind", "ball"]


## What a skill that is no card gives another monster as a foreign entry.
static func gift(id: StringName) -> Dictionary:
	var s := skill(id)
	return s.gives if s.lesser.is_empty() else s.lesser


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


## The species that have ways to play them written down, the ones to try first.
static func tried_ids() -> Array[StringName]:
	return species_ids().filter(func(id: StringName) -> bool: return not species(id).ways.is_empty())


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
		if s.also != &"" and not (BattleTerms.AIDS if s.kind == &"aid" else BattleTerms.ALSO).has(s.also):
			out.append("skill %s: %s besides is unknown" % [id, s.also])
		for given: Dictionary in [s.gives, s.lesser]:
			for key: String in given:
				if not (key == "trait" and BattleTerms.TRAITS.has(StringName(given[key]))) and not key in ["hp", "ap", "movement", "speed", "copies", "copy_rounds", "power"]:
					out.append("skill %s: gives the unknown %s" % [id, key])
		if not s.kind in [&"surge", &"leap", &"passive"] + BattleTerms.SELF_KINDS + BattleTerms.TRICK_KINDS + ([&"aid"] as Array[StringName]) and (s.damage > 1 or s.damage > 0 and s.upgrades.any(func(up: Dictionary) -> bool: return up.effect == "damage")):
			out.append("skill %s: more than 1 as damage at once (`BLOW` sets what that is)" % id)
		if s.kind == &"passive" and s.gives.is_empty():
			out.append("skill %s: is no card and gives nothing" % id)
		if not s.kind in [&"strike", &"surge", &"dash", &"leap", &"terrain", &"swap", &"turn", &"hold", &"jump", &"tide", &"delay", &"usurp", &"shot", &"throw", &"drive", &"shed", &"grip", &"castle", &"join", &"runner", &"exchange", &"usher", &"aid", &"breakoff", &"blast", &"passive"] + BattleTerms.SELF_KINDS + BattleTerms.BOARD_KINDS + BattleTerms.TRICK_KINDS:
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
				if _skills.has(sk) and not (_skills[sk] as NxSkill).kind in [&"surge", &"aid"] + BattleTerms.SELF_KINDS and ((_skills[sk] as NxSkill).damage > 0 or (_skills[sk] as NxSkill).upgrades.any(func(up: Dictionary) -> bool: return up.effect == "damage")):
					out.append("branch %s: its skill %s deals damage at once" % [id, sk])
		if kin:
			if not _skills.has(t.strike) or not hits_at_once(card(t.strike)) or card(t.strike).cost != 2:
				out.append("Kin %s: its Strike %s is no attack at once for 2 AP" % [id, t.strike])
			if t.strike_upgrades.map(func(up: Dictionary) -> String: return up.effect) != ["wider", "damage", "damage"]:
				out.append("Kin %s: the upgrades of its Strike are not one wider and two damage" % id)
		if id == SPECIAL_POOL:
			for sk in t.skills:
				if not _skills.has(sk):
					out.append("special pool: unknown skill %s" % sk)
		if (kin or String(id).begins_with("elem_")) and t.upgrades.size() != (2 if kin else 4):
			out.append("pool %s: %d upgrades" % [id, t.upgrades.size()])
		for up: Dictionary in t.upgrades:
			if not up.effect in ["damage", "push", "wider", "twist", "heavy"] or up.effect == "twist" and not BattleTerms.ALSO.has(StringName(up.value)):
				out.append("pool %s: the upgrade %s does the unknown %s %s" % [id, up.name, up.effect, up.value])
		if kin and t.passive != &"" and not BattleTerms.TRAITS.has(t.passive):
			out.append("Kin %s: its passive is not known" % id)
		if not kin and String(id).begins_with("elem_") and not BattleTerms.TRAITS.has(t.statue_trait):
			out.append("Element %s: the trait of its Statue is not known" % id)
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
			if n.effect in ["learn", "damage", "push", "shape", "cost", "reach", "hits", "also", "twist", "uses", "larger", "gift"] and not n.has("pool") and not _skills.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown skill %s" % [id, n.id, n.target])
			if n.effect == "trait" and not BattleTerms.TRAITS.has(StringName(n.target)):
				out.append("monster %s: node %s names the unknown trait %s" % [id, n.id, n.target])
			if n.effect == "shape" and not BattleTerms.SHAPES.has(StringName(n.value)):
				out.append("monster %s: node %s names the unknown shape %s" % [id, n.id, n.value])
		for way in sp.ways:
			for want: String in way.wants:
				if not ids.has(want):
					out.append("monster %s, way %s: wants the unknown %s" % [id, way.name, want])
			for stat: String in way.stats:
				if not NxStats.FIELDS.has(stat):
					out.append("monster %s, way %s: wants the unknown stat %s" % [id, way.name, stat])
	return out


## Whether a card is an attack at once with damage of its own.
static func hits_at_once(c: Dictionary) -> bool:
	return c.kind in BLOW_KINDS and int(c.damage) > 0


## An own skill as a foreign entry gives it to another monster: its damage at once is that of any other skill.
static func foreign_card(id: StringName) -> Dictionary:
	var c := card(id)
	if hits_at_once(c):
		c.damage = mini(c.damage, NxBattle.AT_ONCE_MOST)
	return c


## A skill as a monster carries it: a plain copy the tree may change.
static func card(id: StringName) -> Dictionary:
	var s := skill(id)
	return {id = s.id, name = s.display_name, kind = s.kind, cost = s.cost, damage = NxBattle.BLOW if _blows.has(id) else s.damage, push = s.push,
		category = s.category, shape = s.shape, reach = s.reach, lays = s.lays, hits = s.hits, also = s.also, uses = s.uses, gives = s.gives, twists = s.twists.duplicate()}


## Whether everything a node names still exists: a monster keeps its tree, also when a skill or a word is gone since.
static func known(n: Dictionary) -> bool:
	for part: Dictionary in [n] + n.get("more", []):
		match part.get("effect", ""):
			"learn", "gift":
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
	if n.get("statue", false) or n.effect in STATUE_EFFECTS and n.effect != "power":
		return "STATUE NODE"
	if n.has("pool"):
		return "UPGRADE"
	match n.effect:
		"learn": return "TECHNIQUE"
		"trait", "gift": return "PASSIVE"
		"hp", "ap", "movement", "speed", "power": return "STAT"
	return "UPGRADE"


## What a node does; a node with a second thing says both.
static func node_text(n: Dictionary) -> String:
	if not known(n):
		return "This is no longer in the game: it gives nothing"
	var text := _node_text(n)
	for more: Dictionary in n.get("more", []):      # a skill named before is not named again
		text += " · " + _node_text(more)
	return text + (" · %+d Speed" % n.speed if n.has("speed") else "")


## What an upgrade of a pool does.
static func _upgrade_text(n: Dictionary) -> String:
	var on: String = "its Surge" if n.pool == "elem" else "its Strike"
	match n.effect:
		"damage": return "%s: +%d damage to a Copy" % [on, n.value]
		"heavy": return "%s: costs %d AP more, +%d damage to a Copy, takes %d Power more from a Statue" % [on, n.value, n.value, n.value]
		"push": return "%s: moves who it strikes %d further" % [on, n.value]
		"wider": return "%s: 1 size larger, or 1 square further" % on
	return "%s: %s" % [on, BattleTerms.also_text(StringName(n.value))]


static func _node_text(n: Dictionary) -> String:
	if n.has("pool"):
		return _upgrade_text(n)
	var sk := skill(StringName(n.get("target", ""))) if String(n.get("target", "")) != "" else null
	var target := sk.display_name if sk != null else ""
	var kind: StringName = sk.kind if sk != null else &""
	match n.effect:
		"hp": return "+%d HP" % n.value
		"ap": return "+%d AP" % n.value
		"movement": return "+%d Movement" % n.value
		"speed": return "+%d Speed" % n.value
		"copies": return "its Statue has %d more Copy at one time" % n.value
		"copy_rounds": return "a missing Copy comes %d round sooner" % n.value
		"power": return "+%d Power for its Statue" % n.value
		"statue_moves": return "its own side can push and pull its Statue, 1 square per action"
		"learn": return BattleTerms.card_text(foreign_card(StringName(n.target)) if String(n.id).begins_with("sp_") else card(StringName(n.target)))
		"gift": return BattleTerms.gives_text({gives = gift(StringName(n.target))})
		"uses": return "%s: %d more use a battle" % [target, n.value]
		"damage":
			match kind:
				&"gather": return "%s: %d AP more" % [target, n.value]
				&"terrain" when sk.damage == 0: return "%s: %d damage to an enemy standing on what it lays" % [target, n.value]
				&"swap": return "%s: %d damage to an enemy it changes with" % [target, n.value]
				&"ward": return "%s: %d AP more in its next turn" % [target, n.value]
				&"stoke": return "%s: 1 more size larger" % target
				&"grow": return "%s: %d HP more" % [target, n.value]
				&"barb": return "%s: %d more damage to who runs into it" % [target, n.value]
				&"ebb": return "%s: %d more free step" % [target, n.value]
				&"stand": return "%s: 1 less damage until its next turn" % target
				&"split": return "%s: the new Copies have %d HP more" % [target, n.value]
				&"nourish": return "%s: %d HP more" % [target, n.value]
				&"tailwind": return "%s: %d Movement more" % [target, n.value]
				&"quicken": return "%s: %d Speed more" % [target, n.value]
				&"gnaw": return "%s: %d HP more" % [target, n.value]
				&"swallow": return "%s: a Copy with %d HP more" % [target, n.value]
				&"aid": return "%s: %s" % [target, BattleTerms.aid_text(card(sk.id).merged({damage = sk.damage + int(n.value)}, true))]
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
		"larger": return "%s: 1 size larger" % target
		"hits": return "%s: takes %d more Power from a Statue" % [target, n.value]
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
		"shape": return ("%s: on %s" if kind in [&"aid", &"terrain", &"swap", &"whirl", &"gate", &"swallow", &"gnaw", &"snuff"] else "%s: hits %s") % [target, BattleTerms.shape_text(StringName(n.value))]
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
