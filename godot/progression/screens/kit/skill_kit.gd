class_name SkillKit
extends RefCounted
## The draft kit for skills (a prototype, `skill_kit.tscn`; docs/analyses/2026-12-31-skill-kit.md, T130): the parts a card
## is put together from, what each may be, its text, its squares and its price. Nothing in the battle or the data uses it.
##
## A card is a Dictionary with one value for every part of `PARTS`, after `owner` (kin, element, monster) and `who` (the
## pool of the Kin or the Element, empty for a monster). `options` says what a part may be on this card, `fit` puts right
## what a choice has made impossible. The parts are asked in their order: each looks only at those before it.

const PARTS: Array[StringName] = [&"kind", &"effect", &"whom", &"amount", &"when", &"lasts", &"ap", &"limit", &"damage",
	&"power", &"shape", &"from"]
const KINDS := {&"strike": "Strike", &"surge": "Surge", &"technique": "Technique", &"nature": "Nature"}
const MARKS := {&"strike": "▲", &"surge": "◆", &"technique": "●", &"nature": "○"}
const NONE := &"none"

## Every effect: its name, how much of it ([id, words, points]), and whom it can meet, the usual one first.
const EFFECTS := {
	&"push": {name = "Push/Pull", whom = [&"struck"], much = [[&"push1", "Push 1", 1], [&"push2", "Push 2", 2], [&"push3", "Push 3", 3],
		[&"follow1", "Push 1, follow", 2], [&"follow2", "Push 2, follow", 3], [&"pull1", "Pull 1", 1], [&"pull2", "Pull 2", 2], [&"pull3", "Pull 3", 3]]},
	&"swap": {name = "Swap", whom = [&"struck", &"own", &"statue"], much = [[&"swap", "Change places", 1]]},
	&"step": {name = "Step", whom = [&"self", &"own"], much = [[&"step1", "1 step", 1], [&"step2", "2 steps", 2]]},
	&"root": {name = "Root", whom = [&"self", &"own"], much = [[&"root", "Nothing moves it", 1]]},
	&"hold": {name = "Hold", whom = [&"struck"], much = [[&"hold", "No step", 2], [&"hold_slow", "No step, 10 Speed less", 3]]},
	&"speed": {name = "Speed", whom = [&"self", &"own", &"struck"], much = [[&"speed10", "10 Speed", 1], [&"speed20", "20 Speed", 2]]},
	&"ap": {name = "AP", whom = [&"self", &"own", &"struck"], much = [[&"ap1", "1 AP", 1], [&"ap2", "2 AP", 2]]},
	&"turn": {name = "Turn", whom = [&"struck"], much = [[&"turn", "To the right", 1], [&"turn_any", "The way you choose", 2]]},
	&"block": {name = "Block", whom = [&"beside", &"squares", &"behind"], much = [[&"block1", "1 Block", 1], [&"block2", "2 Blocks", 2]]},
	&"flow": {name = "Flow", whom = [&"squares"], much = [[&"flow_on", "The way it faces", 1], [&"flow_to", "Toward its Copy", 1],
		[&"flow_on2", "The way it faces, 1 further", 2], [&"flow_to2", "Toward its Copy, 1 further", 2]]},
	&"light": {name = "Light mark", whom = [&"marked"], much = [[&"light_next", "Its next size", 1], [&"light_pick", "A square you choose", 1], [&"light_here", "Its own squares", 1]]},
	&"thorns": {name = "Thorns", whom = [&"enters"], much = [[&"thorns1", "1 damage", 1], [&"thorns2", "2 damage", 2]]},
	&"cover": {name = "Cover", whom = [&"self", &"own", &"statue"], much = [[&"cover1", "The next skill", 1], [&"cover2", "The next 2 skills", 2]]},
	&"hp": {name = "HP", whom = [&"self", &"own"], much = [[&"hp1", "1 HP", 1], [&"hp2", "2 HP", 2]]},
	&"rise": {name = "Rise", whom = [&"next", &"own_next", &"this"], much = [[&"larger", "One size larger", 1], [&"harder", "1 more damage", 1], [&"larger_harder", "Both", 2]]},
	&"call": {name = "Call", whom = [&"statue"], much = [[&"call", "A missing Copy", 1], [&"call_ap", "And it has 1 AP more", 2]]},
}
const WHOM := {&"self": "Itself", &"struck": "Who is struck", &"own": "Another own Copy", &"statue": "Its Statue",
	&"beside": "Ground beside its Copy", &"squares": "Ground of its squares", &"behind": "Ground behind who is struck",
	&"marked": "Copies on the light mark", &"enters": "An enemy who enters", &"next": "Its next Surge",
	&"own_next": "The next Surge of an own Copy", &"this": "This card, on a condition"}

## Whose an effect is: `effect` of `EFFECTS` (none: the Rush of the Scaled, which is a way to run and so a shape), and only
## these amounts and these it meets, where that is less than all. `when`: on its basic card, if not the first there is.
## `short`: for the table.
const POOLS := {
	&"kin_beast": {effect = &"push", much = [&"follow1", &"follow2"], short = "Push and follow"},
	&"kin_winged": {effect = &"step", whom = [&"self"], when = &"hits", short = "Step"},
	&"kin_scaled": {effect = NONE, short = "Rush: it runs"},
	&"kin_swarm": {effect = &"step", whom = [&"own"], short = "Step of an own Copy"},
	&"kin_flora": {effect = &"root", short = "Root"},
	&"kin_stone": {effect = &"push", much = [&"push1", &"push2", &"push3"], short = "Push"},
	&"kin_aquatic": {effect = &"push", much = [&"pull1", &"pull2", &"pull3"], short = "Pull"},
	&"kin_spirit": {effect = &"swap", short = "Swap"},
	&"elem_fire": {effect = &"rise", whom = [&"next", &"own_next"], much = [&"larger"], short = "Rise: its next Surge larger"},
	&"elem_water": {effect = &"flow", when = &"acts", short = "Flow"},
	&"elem_wood": {effect = &"hp", much = [&"hp1"], short = "HP: 1, 2 at most"},
	&"elem_earth": {effect = &"block", short = "Block"},
	&"elem_metal": {effect = &"thorns", short = "Thorns"},
	&"elem_wind": {effect = &"step", whom = [&"self"], short = "Step after announcing"},
	&"elem_thunder": {effect = &"speed", whom = [&"self", &"own"], short = "Speed: its own, 10 more"},
	&"elem_shadow": {effect = &"cover", short = "Cover"},
}
## What a monster alone may have, each with a card that shows it.
const MONSTER_ONLY: Array[Dictionary] = [
	{name = "Turn", short = "a waiting attack", card = {kind = &"technique", effect = &"turn", ap = 1, shape = &"line2"}},
	{name = "Hold", short = "no step", card = {kind = &"technique", effect = &"hold", ap = 2, shape = &"line2"}},
	{name = "AP", short = "more, or less", card = {kind = &"technique", effect = &"ap", amount = &"ap2", lasts = &"next_turn", ap = 1}},
	{name = "Call", short = "a missing Copy", card = {kind = &"nature", effect = &"call", when = &"t_acted"}},
	{name = "Light mark", short = "a few more squares", card = {kind = &"nature", effect = &"light", when = &"t_acted", shape = &"ring", from = &"statue"}},
	{name = "Own shape", short = "for its Surge", card = {kind = &"surge", effect = NONE, ap = 2, damage = 2, shape = &"claws"}},
]

const WHEN := {&"card": "With the card", &"hits": "If it strikes someone",
	&"announces": "As it announces", &"waits": "While it waits", &"acts": "As it acts", &"acted": "After it has acted",
	&"if_held": "If the target is held", &"if_moved": "If the target was moved", &"if_waits": "If the target has an attack waiting",
	&"if_friend": "If another own Copy is beside the target", &"if_still": "If it has not stepped", &"if_ran": "If it ran before",
	&"t_announces": "When it announces", &"t_acted": "When its Surge has acted", &"t_still": "After a turn without a step",
	&"t_ran": "When it ran 2 squares or more", &"t_moves": "When it moves someone", &"t_moved": "When it is moved",
	&"t_struck": "When it is struck", &"t_own_falls": "When an own Copy falls", &"t_enemy_falls": "When an enemy Copy falls",
	&"t_enemy": "When it begins its turn beside an enemy", &"t_friend": "When it begins its turn beside an own Copy",
	&"t_statue": "When it begins its turn beside its Statue", &"t_block": "When it begins its turn beside a Block",
	&"t_flow": "When it begins its turn beside a Flow", &"t_first": "When it acts first in the round",
	&"t_new": "In the first turn of a new Copy", &"t_round": "Each round"}
## The one a trigger brings with it, so that the effect can meet him without a shape.
const OTHER := {&"t_moves": "whoever it moved", &"t_struck": "whoever struck it", &"t_enemy": "that enemy"}
## The triggers that lie in its own turn, before its end: AP can be used at once.
const IN_ITS_TURN: Array[StringName] = [&"t_acted", &"t_ran", &"t_moves", &"t_enemy", &"t_friend", &"t_statue", &"t_block", &"t_flow", &"t_first", &"t_new"]

## [words, points] of how long it lasts.
const LASTS := {&"once": ["At once", 0], &"turn": ["Until its next turn", 0], &"turn2": ["A turn longer", 1], &"waits": ["While the Surge waits", 0],
	&"their_turn": ["Its next turn", 0], &"their_turn2": ["Its next 2 turns", 1], &"round": ["The next round", 0], &"round2": ["The next 2 rounds", 1],
	&"this_turn": ["This turn", 0], &"next_turn": ["Its next turn", 0], &"battle": ["For the battle", 0], &"used": ["Until it is used", 0],
	&"grown": ["For the battle", 1]}
const LIMITS := {NONE: "As often as you want", &"once": "Once a battle", &"falls": "Its Copy falls"}

## The shapes only a monster of its own can have: [size in points]. All others stand on the ladders of `NxContent`.
const OWN_SHAPES := {&"claws": 0, &"circle": 1, &"row": 0, &"rows": 1, &"legs": 0, &"alllegs": 1, &"wings": 0, &"span": 1, &"halo": 0, &"moon": 1,
	&"spot": 0, &"plus": 1, &"zigzag": 1, &"longzigzag": 2, &"broadside": 1, &"longbroadside": 2, &"bend": 1, &"ray": 2, &"both": 1}
## What the battle knows as a kind of skill and the kit as a shape: [name, points, what it does, the next size].
const WAYS := {
	&"first2": ["First on a Lance", 1, "a line of 2, one target alone", &"first3"],
	&"first3": ["First on a Pike", 2, "a line of 3, one target alone", NONE],
	&"rush2": ["Rush 2", 1, "runs straight, stops at the first", &"rush3"],
	&"rush3": ["Rush 3", 1, "runs straight, stops at the first", &"rush4"],
	&"rush4": ["Rush 4", 2, "runs straight, stops at the first", NONE],
	&"through2": ["Through 2", 1, "runs straight through everyone", &"through3"],
	&"through3": ["Through 3", 1, "runs straight through everyone", NONE],
	&"leap2": ["Leap 2", 1, "over everything, the Ring where it lands", NONE],
}
const FROM := {&"copy": "Its Copy", &"statue": "Its Statue", &"two": "Its Copy and its Statue", &"every": "Every own Copy",
	&"square2": "A chosen square 2 away", &"square3": "A chosen square 3 away"}


# --- what each part may be -------------------------------------------------------------------------------------------

## What `part` may be on this card: [{value, text, why}]; `why` says why it is greyed and is empty where it may be taken.
static func options(part: StringName, c: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match part:
		&"kind":
			for k: StringName in KINDS:
				out.append(_option(k, KINDS[k], _why_kind(k, c)))
		&"effect":
			for e: StringName in [NONE] + EFFECTS.keys():
				out.append(_option(e, effect_name(e), _why_effect(e, c)))
		&"whom":
			if c.effect == NONE:
				return [_option(NONE, "Nobody", "")]
			for w: StringName in EFFECTS[c.effect].whom:
				out.append(_option(w, WHOM[w], _why_whom(w, c)))
		&"amount":
			if c.effect == NONE:
				return [_option(NONE, "Nothing", "")]
			for m: Array in EFFECTS[c.effect].much:
				out.append(_option(m[0], m[1], _why_amount(m[0], c)))
		&"when":
			for w in _times(c):
				out.append(_option(w, WHEN.get(w, "Never"), ""))
		&"lasts":
			for l in _lengths(c):
				out.append(_option(l, LASTS[l][0], ""))
		&"ap":
			if c.kind == &"nature":
				return [_option(0, "None: it is no card", "")]
			for n in [1, 2, 3]:
				out.append(_option(n, str(n), ""))
		&"limit":
			if c.kind == &"nature":
				return [_option(NONE, "None", "")]
			for l: StringName in LIMITS:
				out.append(_option(l, LIMITS[l], _why_limit(l, c)))
		&"damage":
			for n in 3:
				out.append(_option(n, str(n), _why_damage(n, c)))
		&"power":
			if c.kind != &"surge":
				return [_option(0, "1, if no Copy stands there" if c.kind == &"strike" else "None", "")]
			for n in [1, 2]:
				out.append(_option(n, str(n), ""))
		&"shape":
			if not needs_shape(c):
				return [_option(NONE, "None: it meets no square", "")]
			for s in shapes():
				out.append(_option(s, "%s  (%s)" % [shape_name(s), shape_words(s)], _why_shape(s, c)))
		&"from":
			for f: StringName in FROM:
				out.append(_option(f, FROM[f], _why_from(f, c)))
	return out


static func _option(value: Variant, text: String, why: String) -> Dictionary:
	return {value = value, text = text, why = why}


## The values of a part that may be taken.
static func allowed(part: StringName, c: Dictionary) -> Array:
	return options(part, c).filter(func(o: Dictionary) -> bool: return o.why == "").map(func(o: Dictionary) -> Variant: return o.value)


## The card with every part put right: what may not be, or is missing, becomes the first that may.
static func fit(card: Dictionary) -> Dictionary:
	var c := card.duplicate()
	for part in PARTS:
		var may := allowed(part, c)
		if not c.has(part) or not may.has(c[part]):
			c[part] = may[0]
	return c


## The pools of an owner as [id, name]; a monster has none.
static func pools(owner: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in POOLS:
		if String(id).begins_with({&"kin": "kin_", &"element": "elem_"}.get(owner, "-")):
			out.append(id)
	return out


## Whose an effect is, in words.
static func owners_of(effect: StringName) -> Array[String]:
	var out: Array[String] = []
	for id: StringName in POOLS:
		if POOLS[id].effect == effect:
			out.append(NxContent.tree_name(id))
	if out.is_empty():
		out.append("monsters alone")
	return out


static func effect_name(effect: StringName) -> String:
	return "None" if effect == NONE else String(EFFECTS[effect].name)


static func _pool(c: Dictionary) -> Dictionary:
	return POOLS.get(c.who, {})


static func _why_kind(kind: StringName, c: Dictionary) -> String:
	if kind == &"strike" and c.owner != &"kin":
		return "the Strike comes from the Kin"
	if kind == &"surge" and c.owner == &"kin":
		return "the Surge comes from the Element"
	if kind == &"nature" and c.who == &"kin_scaled":
		return "a Rush is no passive"
	return ""


static func _why_effect(effect: StringName, c: Dictionary) -> String:
	if effect == NONE:
		if c.kind == &"nature":
			return "a Nature is its effect"
		return ""
	if c.owner == &"monster" or _pool(c).effect == effect:
		return ""
	return ", ".join(owners_of(effect))


static func _why_whom(whom: StringName, c: Dictionary) -> String:
	if _pool(c).has("whom") and not _pool(c).whom.has(whom):
		if whom == &"struck":
			return "an Element takes no move from an enemy"
		return "only a monster's own" if whom == &"this" else "not of the " + NxContent.tree_name(c.who)
	if whom == &"this" and c.kind == &"nature":
		return "a Nature is no card"
	return ""


static func _why_amount(amount: StringName, c: Dictionary) -> String:
	if _pool(c).has("much") and not _pool(c).much.has(amount):
		return "not of the " + NxContent.tree_name(c.who)
	if c.effect == &"light":
		var alone: bool = c.kind in [&"technique", &"nature"]
		if amount == &"light_here" and not alone:
			return "they are struck already"
		if amount != &"light_here" and c.kind == &"nature":
			return "a Nature has no attack to add to"
	if amount == &"larger_harder" and c.whom == &"this" and c.kind != &"surge":
		return "at once 1 damage is the most"
	return ""


static func _times(c: Dictionary) -> Array[StringName]:
	if c.effect == NONE:
		return [NONE]
	if c.kind == &"nature":
		var out: Array[StringName] = []
		for w: StringName in WHEN:
			if String(w).begins_with("t_"):
				out.append(w)
		return out
	if c.whom == &"this":
		return [&"if_held", &"if_moved", &"if_waits", &"if_friend", &"if_still", &"if_ran"]
	if c.kind == &"surge":
		match c.effect:
			&"thorns":
				return [&"waits"]
			&"light":
				return [&"acts"]
			&"rise":
				return [&"acted"]
		return [&"announces", &"acts" if c.whom in [&"struck", &"squares", &"behind"] else &"acted"]
	if c.whom in [&"self", &"own", &"statue", &"beside", &"next", &"own_next"]:
		return [&"card", &"hits"]
	return [&"card"]


static func _lengths(c: Dictionary) -> Array[StringName]:
	match c.effect:
		&"root":
			return [&"turn", &"turn2"]
		&"hold":
			return [&"their_turn", &"their_turn2"]
		&"speed":
			return [&"round", &"round2"]
		&"ap":
			if c.whom != &"self" or c.when in [&"announces"] or (c.kind == &"nature" and not IN_ITS_TURN.has(c.when)):
				return [&"next_turn"]
			return [&"this_turn", &"next_turn"]
		&"block", &"flow":
			return [&"battle", &"turn"]
		&"thorns":
			if c.kind == &"surge":
				return [&"waits"]
			return [&"turn", &"turn2"]
		&"cover":
			return [&"used", &"turn"]
		&"hp":
			return [&"battle"]
		&"rise":
			if c.whom == &"this":
				return [&"once", &"grown"]
			return [&"used"]
	return [&"once"]


static func _why_limit(limit: StringName, c: Dictionary) -> String:
	if limit == NONE:
		return ""
	if c.kind == &"strike":
		return "a Strike is for every turn"
	if limit == &"falls":
		if c.kind == &"surge":
			return "it would fall before it acts"
		if c.whom in [&"self", &"next", &"beside", &"this"]:
			return "it would have nothing of the effect"
	return ""


static func _why_damage(n: int, c: Dictionary) -> String:
	match c.kind:
		&"nature":
			return "" if n == 0 else "a Nature deals none by itself"
		&"surge":
			return "" if n > 0 else "a Surge deals 1 or 2"
		&"strike":
			return "" if n == 1 else "a Strike deals 1"
	if n > 1:
		return "at once 1 is the most"
	if n == 0 and c.when == &"hits":
		return "it has to strike someone"
	if n == 0 and c.effect == NONE:
		return "" if c.who == &"kin_scaled" else "it would do nothing"
	if n == 0 and c.whom == &"this" and c.amount == &"larger":
		return "a larger shape needs damage"
	if n == 1 and c.whom == &"this" and c.amount == &"harder":
		return "with the Rise it would be 2, at once 1 is the most"
	if n == 1 and c.amount == &"light_here":
		return "the light mark is its damage"
	return ""


## Whether the card takes squares: it deals damage, or its effect meets who or what is on them.
static func needs_shape(c: Dictionary) -> bool:
	if c.kind in [&"strike", &"surge"] or c.damage > 0 or c.whom in [&"squares", &"behind", &"marked", &"enters", &"this"] or c.effect == NONE:
		return true
	return c.whom == &"struck" and not (c.kind == &"nature" and OTHER.has(c.when))


static func _why_shape(shape: StringName, c: Dictionary) -> String:
	if runs(shape):
		if c.kind == &"nature":
			return "a Nature does not run"
		if c.owner == &"monster" or (c.who == &"kin_scaled" and String(shape).begins_with("rush")):
			return ""
		return "of the Scaled" if String(shape).begins_with("rush") else "a monster's own"
	if OWN_SHAPES.has(shape) and c.owner != &"monster":
		return "a monster's own"
	if c.who == &"kin_scaled" and c.kind == &"technique" and c.damage == 0:
		return "it would do nothing without a Rush"
	return ""


static func _why_from(from: StringName, c: Dictionary) -> String:
	var chosen := String(from).begins_with("square")
	if c.shape == &"spot":
		return "" if chosen else "a Spot is a chosen square"
	if from == &"copy":
		return ""
	if c.shape == NONE:
		return "it has no shape"
	if runs(c.shape):
		return "its Copy runs"
	if chosen and c.shape != &"plus" and not BattleTerms.OUTWARD.has(c.shape):
		return "a chosen square faces nowhere"
	return ""


# --- shapes ----------------------------------------------------------------------------------------------------------

## Every shape of the kit: the four ladders, the ways to strike or run, the own shapes.
static func shapes() -> Array[StringName]:
	var out: Array[StringName] = []
	for ladder in _ladders():
		out.append_array(ladder)
	out.append_array(WAYS.keys())
	out.append_array(OWN_SHAPES.keys())
	return out


static func _ladders() -> Array:
	return NxContent.SHAPE_LADDERS.slice(0, 4).map(func(l: Array) -> Array: return l[1])


## Whether its Copy leaves its square.
static func runs(shape: StringName) -> bool:
	return WAYS.has(shape) and not String(shape).begins_with("first")


static func shape_name(shape: StringName) -> String:
	if shape == &"both":
		return "Lance both ways"
	return WAYS[shape][0] if WAYS.has(shape) else BattleTerms.SHAPE_TITLES[shape]


static func shape_words(shape: StringName) -> String:
	if shape == &"both":
		return "a line of 2 ahead and one behind"
	return WAYS[shape][2] if WAYS.has(shape) else BattleTerms.SHAPE_NAMES[shape]


## S 0, M 1, L 2.
static func size_of(shape: StringName) -> int:
	if WAYS.has(shape):
		return WAYS[shape][1]
	if OWN_SHAPES.has(shape):
		return OWN_SHAPES[shape]
	for ladder: Array in _ladders():
		if ladder.has(shape):
			return ladder.find(shape)
	return 0


## The next size; NONE at the largest.
static func larger(shape: StringName) -> StringName:
	if WAYS.has(shape):
		return WAYS[shape][3]
	return BattleTerms.SHAPE_NEXT.get(shape, BattleTerms.SPECIAL_NEXT.get(shape, NONE))


## The squares of a shape as (forward, sideways), out of the shapes of the battle.
static func squares(shape: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if shape == NONE:
		return out
	if shape == &"both":
		for o in squares(&"line2"):
			out.append_array([o, -o] as Array[Vector2i])
	elif shape == &"leap2":
		for o in squares(&"ring"):
			out.append(o + landing(shape))
	elif WAYS.has(shape):
		out.assign(BattleTerms.SHAPES[&"ray"].slice(0, String(shape).right(1).to_int()))
	else:
		out.assign(BattleTerms.SHAPES[shape])
	return out


## Where a leap comes down.
static func landing(shape: StringName) -> Vector2i:
	return Vector2i(2, 0) if shape == &"leap2" else Vector2i.ZERO


## The squares beside those of the shape: of a light mark, or what a Rise of this card adds.
static func more_squares(c: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var light: bool = c.amount == &"light_next"
	if not light and not (c.whom == &"this" and c.amount in [&"larger", &"larger_harder"]):
		return out
	var have := squares(c.shape)
	var next: Array[Vector2i] = []
	if larger(c.shape) != NONE:
		next = squares(larger(c.shape))
	elif light:                                            # the largest size: the squares around it
		for o in have:
			for d in squares(&"ring"):
				next.append(o + d)
	for o in next:
		if not have.has(o) and not out.has(o) and (o != Vector2i.ZERO or c.shape == &"spot"):
			out.append(o)
	return out


# --- price -----------------------------------------------------------------------------------------------------------

static func budget(c: Dictionary) -> int:
	if c.kind == &"nature":
		return 2
	return 2 * int(c.ap) + (1 if c.kind == &"surge" else 0) + (2 if c.limit != NONE else 0)


## What the card is made of as [words, points].
static func costs(c: Dictionary) -> Array[Array]:
	var out: Array[Array] = []
	if c.damage > 0:
		out.append(["%d damage" % c.damage, c.damage * (1 if c.kind == &"surge" else 2)])
	if c.power > 0:
		out.append(["%d Power" % c.power, c.power])
	if c.shape != NONE:
		out.append([shape_name(c.shape), size_of(c.shape)])
	if c.from != &"copy":
		out.append(["From " + String(FROM[c.from]).left(1).to_lower() + String(FROM[c.from]).substr(1), 1])
	if c.effect != NONE:
		for m: Array in EFFECTS[c.effect].much:
			if m[0] == c.amount:
				out.append([EFFECTS[c.effect].name, m[2]])
	if LASTS[c.lasts][1] > 0:
		out.append(["Lasts longer", LASTS[c.lasts][1]])
	return out


static func points(c: Dictionary) -> int:
	var sum := 0
	for part in costs(c):
		sum += int(part[1])
	return sum


static func verdict(c: Dictionary) -> String:
	var over := points(c) - budget(c)
	return "on budget" if over == 0 else "%d %s" % [absi(over), "above" if over > 0 else "below"]


# --- the card in words -----------------------------------------------------------------------------------------------

## The card in plain sentences.
static func text(c: Dictionary) -> String:
	var lines: Array[String] = []
	if c.damage > 0:
		lines.append(_blow(c))
	elif c.effect == NONE:
		lines.append("Its Copy runs up to %d squares straight ahead." % squares(c.shape).size())
	if c.effect != NONE:
		lines.append(_upper(_moment(c) + _effect(c)) + ".")
	if c.limit != NONE:
		lines.append(LIMITS[c.limit] + ".")
	return " ".join(lines)


static func _upper(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)


static func _place(c: Dictionary) -> String:
	return {&"copy": "", &"statue": " from its Statue", &"two": " from its Copy and from its Statue", &"every": " from every own Copy",
		&"square2": " around a chosen square 2 away", &"square3": " around a chosen square 3 away"}[c.from] if c.shape != &"spot" \
		else (" that you choose %s away" % String(c.from).right(1))


## Whom the shape takes: “every Copy in a Lance (a line of 2)”.
static func _taken(c: Dictionary, everyone: String, one: String) -> String:
	var n := squares(c.shape).size()
	if n == 1 and c.from != &"every" and c.from != &"two":
		everyone = "the " + one
	match String(c.shape).rstrip("0123456789"):
		"first":
			return "the first %s on a %s (a line of %d)%s" % [one, "Lance" if n == 2 else "Pike", n, _place(c)]
		"rush":
			return "the first %s it meets, running up to %d squares straight" % [one, n]
		"through":
			return "%s it runs through, up to %d squares straight" % [everyone, n]
		"leap":
			return "%s in the Ring where it lands, leaping up to 2 squares over everything" % everyone
	return "%s in %s%s" % [everyone, _area(c), _place(c)]


static func _area(c: Dictionary) -> String:
	return "a %s (%s)" % [shape_name(c.shape), shape_words(c.shape)]


static func _blow(c: Dictionary) -> String:
	var t := "deals %d damage to %s" % [c.damage, _taken(c, "every Copy", "Copy")]
	if c.kind == &"surge":
		return "Announced: at the start of its next turn it %s, and takes %d Power from a Statue there." % [t, c.power]
	return _upper(t) + (", or takes 1 Power from a Statue without a Copy." if c.kind == &"strike" else ".")


static func _moment(c: Dictionary) -> String:
	if c.when == &"card":
		return "Then " if c.damage > 0 and c.whom in [&"self", &"own", &"statue"] else ""
	if c.when == &"announces" and c.effect == &"step":
		return "After announcing, "
	return String(WHEN[c.when]) + ", "


static func _effect(c: Dictionary) -> String:
	var n := maxi(String(c.amount).right(1).to_int(), 1)
	var struck := _struck(c)
	var it: String = {&"own": "another own Copy", &"statue": "its Statue", &"struck": struck}.get(c.whom, "its Copy")
	var ground := _ground(c)
	var short := " until its next turn" if c.lasts == &"turn" else ""
	match c.effect:
		&"push":
			if String(c.amount).begins_with("pull"):
				return "it pulls %s %s closer" % [struck, _count(n, "square")]
			return "it pushes %s %s away" % [struck, _count(n, "square")] + (" and follows" if String(c.amount).begins_with("follow") else "")
		&"swap":
			return "its Copy changes places with " + it
		&"step":
			return "%s may take %s" % [it, _count(n, "free step")]
		&"root":
			return "nothing moves %s %s" % [it, "until its next turn" if c.lasts == &"turn" else "until its second next turn"]
		&"hold":
			return "%s cannot step%s in %s" % [struck, " and has 10 Speed less" if c.amount == &"hold_slow" else "", _their(c)]
		&"speed":
			return "%s has %s Speed %s in the next %s" % [it, String(c.amount).right(2), "less" if c.whom == &"struck" else "more", "round" if c.lasts == &"round" else "2 rounds"]
		&"ap":
			return "%s has %d AP %s in %s" % [it, n, "less" if c.whom == &"struck" else "more", "this turn" if c.lasts == &"this_turn" else "its next turn"]
		&"turn":
			return "the waiting attack of %s makes a quarter turn %s" % [struck, "to the right" if c.amount == &"turn" else "the way you choose"]
		&"block":
			var where: String = {&"beside": "beside its Copy", &"squares": "on %s of %s" % ["free squares" if n > 1 else "a free square", ground], &"behind": "behind " + struck}[c.whom]
			return "it lays %s %s%s" % [_count(n, "Block"), where, short]
		&"flow":
			var way := "toward its Copy" if String(c.amount).begins_with("flow_to") else ("outward" if BattleTerms.OUTWARD.has(c.shape) or c.shape == &"plus" else "the way it faces")
			return "it leaves a Flow on %s%s, %s%s" % [ground, " and 1 square further" if String(c.amount).ends_with("2") else "", way, short]
		&"light":
			if c.amount == &"light_here":
				return "a light mark deals 1 damage to " + _taken(c, "every Copy", "Copy")
			if c.amount == &"light_pick":
				return "a light mark deals 1 damage to a Copy on one more square you choose"
			return "a light mark deals 1 damage to Copies on " + ("the squares its next size adds" if larger(c.shape) != NONE else "the squares around it")
		&"thorns":
			return "an enemy who enters %s takes %d damage%s" % [ground, n, {&"waits": "", &"turn": ", until its next turn", &"turn2": ", until its second next turn"}[c.lasts]]
		&"cover":
			return ("the next skill that strikes %s deals nothing" % it if n == 1 else "the next 2 skills that strike %s deal nothing" % it) \
				+ (", until its next turn at the latest" if c.lasts == &"turn" else "")
		&"hp":
			return "%s gets %d HP, %d at most in a battle" % [it, n, NxBattle.SAP_MOST]
		&"rise":
			return _rise(c)
		&"call":
			return "its Statue calls a missing Copy at once" + (", which has 1 AP more in its first turn" if c.amount == &"call_ap" else "")
	return ""


## The squares of the card as a place on the ground.
static func _ground(c: Dictionary) -> String:
	if c.damage > 0 or c.shape == NONE:
		return "its squares"
	if c.shape == &"leap2":
		return "the Ring where it lands, leaping up to 2 squares over everything"
	if runs(c.shape):
		return "the squares it runs over, up to %d straight ahead" % squares(c.shape).size()
	return _area(c) + _place(c)


static func _rise(c: Dictionary) -> String:
	var grown: Array[String] = []
	if c.amount != &"harder":
		grown.append("is one size larger")
	if c.amount != &"larger":
		grown.append("deals 1 more damage" if c.damage > 0 or c.whom != &"this" else "deals 1 damage to " + _taken(c, "every Copy", "Copy"))
	var whose: String = {&"next": "its next Surge ", &"own_next": "the next Surge of another own Copy "}.get(c.whom, "it ")
	return whose + " and ".join(grown) + (", from then on for the battle" if c.lasts == &"grown" else "")


static func _their(c: Dictionary) -> String:
	return "its next turn" if c.lasts == &"their_turn" else "its next 2 turns"


static func _count(n: int, thing: String) -> String:
	return "%d %s%s" % [n, thing, "" if n == 1 else "s"]


## Who is struck, as the effect names him.
static func _struck(c: Dictionary) -> String:
	if c.kind == &"nature" and OTHER.has(c.when) and c.shape == NONE:
		return OTHER[c.when]
	if c.kind == &"surge" and c.when == &"announces":
		return "the first enemy in its squares" if c.effect == &"swap" else "every enemy in its squares"
	if c.damage > 0:
		return "the first it strikes" if c.effect == &"swap" else "whoever it strikes"
	if c.shape == NONE:
		return "whoever it strikes"
	var who := "enemy" if c.kind == &"nature" else "Copy"
	return _taken(c, "the first " + who if c.effect == &"swap" and squares(c.shape).size() > 1 else "every " + who, who)


# --- what to know about a card -----------------------------------------------------------------------------------------

## What the kit already says against this card, or leaves open; hints, no bans.
static func hints(c: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if c.kind == &"technique" and c.effect == NONE:
		out.append("A Rush alone is only a way to move." if c.damage == 0 else "Only damage: a second Strike. A Technique should always do something besides.")
	if c.kind == &"surge" and c.whom == &"struck":
		out.append("Very strong as it announces: it meets whoever stands there now (S090)." if c.when == &"announces" else "Next to no use on who is struck: the enemy has mostly left (S090).")
	if c.whom == &"struck" and c.effect == &"push" and BattleTerms.OUTWARD.has(c.shape):
		if String(c.amount).begins_with("pull") and c.shape == &"ring":
			out.append("In a Ring everyone is beside it already: nobody can be pulled closer.")
		elif squares(c.shape).any(func(o: Vector2i) -> bool: return o.x != 0 and o.y != 0):
			out.append("Who stands on a diagonal is struck, but not moved.")
	if c.whom == &"this" and c.amount != &"harder" and larger(c.shape) == NONE:
		out.append("This shape has no larger size: the Rise in size does nothing.")
	if c.amount == &"light_next" and larger(c.shape) == NONE:
		out.append("This shape has no larger size: the mark takes the squares around it.")
	if c.who == &"elem_fire" and c.kind == &"surge":
		out.append("Open: whether every Surge after the first is then larger. As written, yes.")
	if c.effect == &"ap" and c.lasts == &"this_turn" and c.kind == &"technique" and String(c.amount).right(1).to_int() >= c.ap:
		out.append("It gives back all it costs: without a limit it can be used again and again.")
	if c.kind == &"nature":
		out.append("Triggers have no price yet: “each round” costs as much as a rare one.")
	return out


# --- ready cards -----------------------------------------------------------------------------------------------------

## The basic card of a Kin (its Strike) or an Element (its Surge): name and shape of today, the effect of the draft.
static func basic(who: StringName) -> Dictionary:
	var kin := String(who).begins_with("kin_")
	var skill := basic_skill(who)
	var shape := skill.shape
	if skill.kind == &"dash" and skill.reach > 1:
		shape = StringName("rush%d" % skill.reach)
	elif skill.kind == &"shot":
		shape = &"first%d" % BattleTerms.SHAPES[skill.shape].size()
	var card := {owner = &"kin" if kin else &"element", who = who, kind = &"strike" if kin else &"surge", effect = POOLS[who].effect,
		ap = skill.cost, damage = 1 if kin else 2, shape = shape}
	if POOLS[who].has("when"):
		card.when = POOLS[who].when
	return fit(card)


static func basic_skill(who: StringName) -> NxSkill:
	var tree := NxContent.tree(who)
	return NxContent.skill(tree.strike if String(who).begins_with("kin_") else tree.skills[0])


## The card that shows what a monster alone may have.
static func monster_card(i: int) -> Dictionary:
	var card: Dictionary = MONSTER_ONLY[i].card.duplicate()
	card.merge({owner = &"monster", who = &""})
	return fit(card)


## A card drawn part by part out of what may be; drawn anew until it lies on its budget or 1 below and says more than damage.
static func random(rng: RandomNumberGenerator) -> Dictionary:
	var c := {}
	for tries in 200:
		c = {owner = [&"kin", &"element", &"monster"][rng.randi_range(0, 2)], who = &""}
		var from := pools(c.owner)
		if not from.is_empty():
			c.who = from[rng.randi_range(0, from.size() - 1)]
		for part in PARTS:
			var may := allowed(part, c)
			c[part] = may[rng.randi_range(0, may.size() - 1)]
		var over := points(c) - budget(c)
		if over in [-1, 0] and (c.effect != NONE or c.who == &"kin_scaled" or c.kind == &"surge"):
			break
	return c
