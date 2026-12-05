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
	&"swift": {name = "Swift", growth = [[0, 0, 1], [1, 0, 1], [0, 0, 1]], lean = [&"kin_winged", &"kin_swarm"]},
	&"tireless": {name = "Tireless", growth = [[1, 0, 0], [0, 1, 0], [1, 0, 0]], lean = [&"kin_spirit"]},
	&"even": {name = "Even", growth = [[1, 0, 1], [1, 0, 0], [1, 0, 1]], lean = [&"kin_flora"]},
}
## The stages of the tamer and of a monster, and the steps of each. A stage gives a skill, a slot and the next tier of upgrades; a
## step between two stages gives a point for one upgrade.
const TAMER_STAGES: Array[String] = ["Qi Gathering", "Foundation", "Core", "Immortal"]
const TAMER_STEPS := 4
const TAMER_WHERE := {&"single": "a square", &"plus": "a square and the 4 around it", &"square": "a square and the 8 around it"}
## What an upgrade of a tamer skill adds that is no number.
const TAMER_FLAGS := {
	&"pull": "When it is laid, every monster up to 2 squares away in a straight line is pulled 1 square toward its centre.",
	&"walls": "Rocks rise on the free Plain squares around it and go when it goes.",
	&"bind": "An enemy pays 1 AP more for a step that starts on Seal Ground.",
	&"over_thorns": "Thorns in its squares become Springs too.",
	&"fresh": "The monster may use its skills again in this turn.",
	&"again": "When its turn ends, the monster takes another turn at once.",
	&"all": "Acts on every announced attack it could be aimed at.",
	&"scorch": "The Plain squares it strikes become Thorns.",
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
	&"reserve": ["Reserve", "A fourth monster waits outside: once per battle, in the turn of an own monster, it takes that monster's place and turn."],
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
	&"blast": [Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1), Vector2i(3, -1), Vector2i(3, 0), Vector2i(3, 1),
		Vector2i(4, -1), Vector2i(4, 0), Vector2i(4, 1)],
	&"ring": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)],
	&"ring2": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)],
}
const SHAPE_NAMES := {
	&"front": "the square ahead", &"line2": "a line of 2", &"line3": "a line of 3", &"far": "the second square ahead",
	&"reach23": "the second and third square ahead", &"arc": "the 3 squares ahead", &"wide": "a block of 3 × 2 ahead",
	&"cross": "a cross, two squares ahead", &"blast": "a block of 3 × 3, from two squares ahead",
	&"ring": "the 4 squares around", &"ring2": "2 squares in all 4 directions",
}
## Shapes that push away from the user in every direction; all others push the way the skill faces.
const OUTWARD: Array[StringName] = [&"ring", &"ring2"]

const AURAS := {
	&"thorns": ["Thorn Hide", "An enemy that enters the aura takes 1 damage."],
	&"mire": ["Mire", "An enemy pays 1 AP more for a step that starts in the aura."],
	&"ward": ["Ward", "Allies in the aura take 1 less damage."],
	&"gale": ["Tailwind", "An ally that starts its turn in the aura has 1 AP more in that turn."],
	&"dread": ["Dread", "Enemies in the aura deal 1 less damage with their skills."],
	&"anchor": ["Deep Roots", "It and the allies in the aura are not pushed or pulled."],
	&"chill": ["Chill", "An enemy that starts its turn in the aura has 1 AP less in that turn."],
	&"frenzy": ["Frenzy", "Allies in the aura deal 1 more damage with skills that act at once."],
}

## Passives a Kin branch of the tree offers.
const TRAITS := {
	&"armoured": ["Armoured", "takes no collision damage when it is the one moved"],
	&"aloft": ["Aloft", "Thorns on the ground do not hurt it"],
	&"heavy": ["Heavy", "is never moved more than 1 square"],
	&"barbed": ["Barbed", "a monster pushed into it takes 1 more damage"],
	&"bodiless": ["Bodiless", "takes no damage when a monster is pushed into it"],
	&"skitter": ["Skitter", "its first step of a turn costs nothing"],
	&"stride": ["Long Stride", "a step it pays for carries one square further, if it wants"],
	&"sure": ["Surefooted", "a Current does not carry it"],
	&"eager": ["Eager", "has 1 AP more in round 1"],
	&"regrowth": ["Regrowth", "heals 1 HP at the start of its turn while it is below half its HP"],
}
## The pool the special branch of a monster is drawn from (one of `TREE_DIR`), and how many nodes it draws.
const SPECIAL_POOL := &"special_pool"
const SPECIAL_COUNT := 6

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


static func species(id: StringName) -> NxSpecies:
	_ensure()
	return _species.get(id)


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
static func nodes(sp: NxSpecies, nature: StringName = &"", specials: Array = []) -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	out.append_array(sp.nodes)
	for t in sp.trees:
		if _trees.has(t):
			out.append_array(_trees[t].nodes)
	if _trees.has(nature):
		out.append_array(_trees[nature].nodes)
	out.append_array(special_nodes(specials))
	return out


## The nodes of a special branch: those of the pool a monster drew.
static func special_nodes(specials: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in tree_nodes(SPECIAL_POOL):
		if specials.has(n.id):
			out.append(n)
	return out


## What of the pool a species can draw: a node may shut out a Kin.
static func special_pool(sp: NxSpecies) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in tree_nodes(SPECIAL_POOL):
		if not sp.trees.any(func(t: StringName) -> bool: return n.get("not_for", []).has(String(t))):
			out.append(n)
	return out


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
		if not s.kind in [&"strike", &"surge", &"dash", &"leap", &"terrain", &"marker", &"summon", &"swap", &"gather", &"overdrive"]:
			out.append("skill %s: unknown kind %s" % [id, s.kind])
	for n in tamer_nodes():
		if n.effect == "passive" and not TAMER_PASSIVES.has(StringName(n.value)):
			out.append("tamer node %s: unknown passive %s" % [n.id, n.value])
		if n.effect != "passive" and not _tamer_skills.has(StringName(n.target)):
			out.append("tamer node %s: unknown skill %s" % [n.id, n.target])
		if not n.has("tier") or not n.effect in ["shape", "reach", "push", "damage", "uses", "flag", "passive"]:
			out.append("tamer node %s: no tier or unknown effect %s" % [n.id, n.effect])
	for id in _species:
		var sp: NxSpecies = _species[id]
		if not AURAS.has(sp.aura):
			out.append("species %s: unknown aura %s" % [id, sp.aura])
		if sp.signature != &"" and not _skills.has(sp.signature):
			out.append("species %s: unknown signature %s" % [id, sp.signature])
		for s in sp.skills:
			if not _skills.has(s):
				out.append("species %s: unknown skill %s" % [id, s])
		for t in sp.trees:
			if not _trees.has(t):
				out.append("species %s: unknown tree %s" % [id, t])
		var all := nodes(sp)
		for nature in natures():
			all.append_array(_trees[nature].nodes)
		var ids := {}
		for n in all:
			if ids.has(n.id):
				out.append("species %s: node %s twice" % [id, n.id])
			ids[n.id] = true
		for n in all:
			if String(n.needs) != "" and not ids.has(n.needs):
				out.append("species %s: node %s needs the unknown %s" % [id, n.id, n.needs])
			if n.effect in ["learn", "damage", "push", "shape", "cost", "reach"] and not _skills.has(StringName(n.target)):
				out.append("species %s: node %s names the unknown skill %s" % [id, n.id, n.target])
			if n.effect == "trait" and not TRAITS.has(StringName(n.target)):
				out.append("species %s: node %s names the unknown trait %s" % [id, n.id, n.target])
			if n.effect == "shape" and not SHAPES.has(StringName(n.value)):
				out.append("species %s: node %s names the unknown shape %s" % [id, n.id, n.value])
	return out


## A skill as a monster carries it: a plain copy the tree may change.
static func card(id: StringName) -> Dictionary:
	var s := skill(id)
	return {id = s.id, name = s.display_name, kind = s.kind, cost = s.cost, damage = s.damage, push = s.push,
		shape = s.shape, reach = s.reach, lays = s.lays, limit = 1}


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
			var what: String = {&"thorns": "Thorns", &"rock": "a Rock", &"spring": "a Spring"}.get(c.get("lays", &"thorns"), "a Current the way it faces")
			parts.append("lays %s on %s" % [what, shape])
			return " · ".join(parts)
		&"marker":
			var around := (" and pushes %d all around" % c.push) if c.push > 0 else ""
			parts.append("marks its square; used again it returns there%s" % around if brief else "the first use marks the square it stands on; the next one brings it back there, once%s" % around)
			return " · ".join(parts)
		&"summon":
			parts.append(("a Sprite with %d HP on %s" % [c.reach, shape]) if brief else "calls a Sprite with %d HP on %s: it has no turn, can be struck and moved, and an enemy that enters the squares around it takes 1 damage; %s at a time" % [c.reach, shape, ["one", "two", "three"][clampi(int(c.get("limit", 1)), 1, 3) - 1]])
			return " · ".join(parts)
		&"swap":
			parts.append("at once · changes places with the first monster on %s" % shape)
			return " · ".join(parts)
		&"gather":
			parts.append("at once · %d AP more in its next turn" % c.damage)
			return " · ".join(parts)
		&"overdrive":
			parts.append("ends the turn · two turns in the next round, the second after every monster has had one")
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
	match n.effect:
		"learn": return "NEW SKILL"
		"trait": return "PASSIVE"
		"hp", "ap", "tempo": return "STAT"
		"slot": return "SKILL SLOT"
		"aura_wide": return "AURA"
		"all_instant", "all_announced": return "ALL SKILLS"
	return "SKILL CHANGE"


static func node_text(n: Dictionary) -> String:
	var target := ""
	if String(n.target) != "" and skill(StringName(n.target)) != null:
		target = skill(StringName(n.target)).display_name
	match n.effect:
		"hp": return "+%d HP" % n.value
		"ap": return "+%d AP" % n.value
		"tempo": return "+%d Tempo" % n.value
		"slot": return "carries one more skill into a battle"
		"limit": return "%s: one more Sprite at a time; the oldest fades for a new one" % target
		"learn": return card_text(card(StringName(n.target)))
		"damage": return "%s: +%d damage" % [target, n.value]
		"push": return ("%s: pushes %d all around on arrival" if skill(StringName(n.target)).kind == &"marker" else "%s: moves %d further") % [target, n.value]
		"cost": return "%s: costs %d AP less" % [target, n.value]
		"reach": return ("%s: the Sprite has %d more HP" if skill(StringName(n.target)).kind == &"summon" else "%s: +%d squares") % [target, n.value]
		"all_instant": return "Skills that act at once: +%d damage" % n.value
		"all_announced": return "Announced skills: +%d damage" % n.value
		"shape": return "%s: hits %s" % [target, SHAPE_NAMES.get(StringName(n.value), n.value)]
		"aura_wide": return "The aura covers all 8 squares around"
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


static func tree_nodes(id: StringName) -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	if _trees.has(id):
		out.append_array(_trees[id].nodes)
	return out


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
				text = "Lays %s on %s." % [{&"rock": "a Rock", &"spring": "a Spring", &"thorns": "Thorns"}.get(c.lays, "?"), where]
				if c.lays == &"spring" and c.damage > 0:
					text += " Heals who stands on it %d HP at once." % c.damage
				if c.lays == &"thorns" and c.damage > 0:
					text += " %d damage to who stands on them." % c.damage
				if c.lays == &"rock" and c.damage > 0:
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
				&"terrain": return {"springwater": "heals who stands on it %d HP at once", "thorn_field": "%d damage to who stands on the new Thorns"}.get(n.target, "%d damage to every monster next to the new Rock") % n.value
				&"now": return "the attack deals %d more damage" % n.value
				&"break": return "%d damage to the monster whose attack is broken" % n.value
			return "%d more damage" % n.value
	return String(n.effect)
