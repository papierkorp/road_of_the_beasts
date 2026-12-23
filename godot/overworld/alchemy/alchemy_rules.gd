class_name AlchemyRules
extends RefCounted
## The cauldron, a prototype (task T87): ingredients go into the pot turn by turn; each turn all in it cook, and each is
## ripe only for some turns. Sealing makes a pill of the properties two ripe ingredients share. What opens with the
## level of the craft: the fire, a third ingredient, further properties, ingredients that change the fire. Every name
## and number here is a draft.

const TURNS := 10
## The act of a turn beside putting an ingredient in (its index, 0 and up).
const WAIT := -1
## The fire: by how much all in the pot cook in a turn.
const LOW := 1
const HIGH := 2
const BAD := ["Poison", "Clouded Mind"]
## By level (1 to 4): how many of the ingredients there are, how many a pot holds, how many properties each shows.
const LEVELS: Array[Dictionary] = [
	{ingredients = 5, pot = 2, props = 2, note = "two ingredients, every turn cooks by 1"},
	{ingredients = 7, pot = 2, props = 2, note = "the fire: high cooks by 2"},
	{ingredients = 10, pot = 3, props = 3, note = "a third ingredient and a third property"},
	{ingredients = 10, pot = 3, props = 4, note = "a fourth property; Fire and Wood raise the fire, Water lowers it"},
]
## `ripe` is the least and most cooking it is ripe at. The first property is seen at once, the others are found.
const INGREDIENTS: Array[Dictionary] = [
	{name = "Moongrass", element = "Water", ripe = Vector2i(2, 4), props = ["Gather Qi", "Calm Mind", "Cleanse Marrow", "Clouded Mind"]},
	{name = "Cloud Bamboo", element = "Wood", ripe = Vector2i(3, 5), props = ["Swiftness", "Calm Mind", "Strong Body", "Cleanse Marrow"]},
	{name = "Sunpetal", element = "Fire", ripe = Vector2i(1, 2), props = ["Breakthrough", "Swiftness", "Clouded Mind", "Gather Qi"]},
	{name = "Spirit Ginseng", element = "Earth", ripe = Vector2i(5, 7), props = ["Gather Qi", "Strong Body", "Calm Mind", "Breakthrough"]},
	{name = "Ember Bark", element = "Wood", ripe = Vector2i(4, 6), props = ["Strong Body", "Breakthrough", "Poison", "Swiftness"]},
	{name = "Dew Lotus", element = "Water", ripe = Vector2i(3, 4), props = ["Calm Mind", "Cleanse Marrow", "Gather Qi", "Strong Body"]},
	{name = "Kraken Ink", element = "Water", ripe = Vector2i(2, 3), props = ["Cleanse Marrow", "Poison", "Swiftness", "Calm Mind"]},
	{name = "Cinnabar Moss", element = "Fire", ripe = Vector2i(4, 5), props = ["Gather Qi", "Poison", "Breakthrough", "Strong Body"]},
	{name = "Beast Marrow", element = "Earth", ripe = Vector2i(7, 8), props = ["Cleanse Marrow", "Swiftness", "Breakthrough", "Clouded Mind"]},
	{name = "Iron Root", element = "Metal", ripe = Vector2i(6, 8), props = ["Strong Body", "Breakthrough", "Gather Qi", "Poison"]},
]


## A new brew at `level`: {level, turn, pot: [{id, cooked}]}.
static func start(level: int) -> Dictionary:
	return {level = level, turn = 0, pot = []}


static func rule(brew: Dictionary) -> Dictionary:
	return LEVELS[brew.level - 1]


## The properties ingredient `id` has at `level`.
static func props(id: int, level: int) -> Array:
	return (INGREDIENTS[id].props as Array).slice(0, LEVELS[level - 1].props)


static func can(brew: Dictionary, act: int) -> bool:
	if brew.turn >= TURNS:
		return false
	if act == WAIT:
		return not brew.pot.is_empty()
	return act < rule(brew).ingredients and brew.pot.size() < rule(brew).pot \
			and not brew.pot.any(func(p: Dictionary) -> bool: return p.id == act)


## The fire the act really cooks with: low before level 2; from level 4 an ingredient put in may set it.
static func fire_of(brew: Dictionary, act: int, fire: int) -> int:
	if brew.level < 2:
		return LOW
	if brew.level >= 4 and act >= 0:
		match INGREDIENTS[act].element:
			"Fire", "Wood":
				return HIGH
			"Water":
				return LOW
	return fire


## The brew after one turn: the act, then all in the pot cooks.
static func step(brew: Dictionary, act: int, fire: int) -> Dictionary:
	var out: Dictionary = brew.duplicate(true)
	if act >= 0:
		out.pot.append({id = act, cooked = 0})
	for p: Dictionary in out.pot:
		p.cooked += fire_of(brew, act, fire)
	out.turn += 1
	return out


## -1 raw, 0 ripe, 1 burnt, of ingredient `id` cooked that much.
static func state(id: int, cooked: int) -> int:
	var ripe: Vector2i = INGREDIENTS[id].ripe
	return -1 if cooked < ripe.x else 1 if cooked > ripe.y else 0


## The effects of the pill of a sealed brew; none is ash.
static func seal(brew: Dictionary) -> Array[String]:
	var count := {}
	for p: Dictionary in brew.pot:
		if state(p.id, p.cooked) == 0:
			for prop: String in props(p.id, brew.level):
				count[prop] = count.get(prop, 0) + 1
	var effects: Array[String] = []
	for prop: String in count:
		if count[prop] >= 2:
			effects.append(prop)
	return effects
