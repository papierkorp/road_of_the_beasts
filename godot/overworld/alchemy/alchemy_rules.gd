class_name AlchemyRules
extends RefCounted
## The cauldron, a prototype (task T87): ingredients go into the pot one after another over a fire, each turn one act;
## everything in the pot cooks by the fire's height at once, and each ingredient is ripe only for a while. Sealing
## makes a pill of the properties that two ripe ingredients share. Every number and name here is a draft.

## The turns of one brew, the ingredients a pot holds, and the fire's heights.
const TURNS := 10
const POT := 3
const FIRE_LOW := 1
const FIRE_HIGH := 3
## The acts of a turn beside putting an ingredient in (its index, 0 and up).
const STOKE := -1
const DAMP := -2
const WAIT := -3
const BAD := ["Poison"]
## `fire` is what putting it in does to the fire, `ripe` the least and most cooking it is fragrant at.
const INGREDIENTS: Array[Dictionary] = [
	{name = "Moongrass", element = "Water", fire = -1, ripe = Vector2i(2, 4), props = ["Gather Qi", "Calm Mind"]},
	{name = "Dew Lotus", element = "Water", fire = -1, ripe = Vector2i(4, 6), props = ["Calm Mind", "Cleanse Marrow"]},
	{name = "Kraken Ink", element = "Water", fire = -1, ripe = Vector2i(3, 5), props = ["Cleanse Marrow", "Poison"]},
	{name = "Sunpetal", element = "Fire", fire = 1, ripe = Vector2i(2, 4), props = ["Swiftness", "Breakthrough"]},
	{name = "Cinnabar Moss", element = "Fire", fire = 1, ripe = Vector2i(6, 9), props = ["Gather Qi", "Poison"]},
	{name = "Cloud Bamboo", element = "Wood", fire = 1, ripe = Vector2i(4, 7), props = ["Swiftness", "Calm Mind"]},
	{name = "Ember Bark", element = "Wood", fire = 1, ripe = Vector2i(9, 12), props = ["Breakthrough", "Strong Body"]},
	{name = "Spirit Ginseng", element = "Earth", fire = 0, ripe = Vector2i(10, 14), props = ["Gather Qi", "Strong Body"]},
	{name = "Beast Marrow", element = "Earth", fire = 0, ripe = Vector2i(14, 18), props = ["Cleanse Marrow", "Swiftness"]},
	{name = "Iron Root", element = "Metal", fire = 0, ripe = Vector2i(12, 16), props = ["Strong Body", "Breakthrough"]},
]


## A new brew: {turn, fire, pot: [{id, cooked}]}.
static func start() -> Dictionary:
	return {turn = 0, fire = FIRE_LOW, pot = []}


static func can(brew: Dictionary, act: int) -> bool:
	if brew.turn >= TURNS:
		return false
	if act == STOKE:
		return brew.fire < FIRE_HIGH
	if act == DAMP:
		return brew.fire > FIRE_LOW
	if act == WAIT:
		return not brew.pot.is_empty()
	return brew.pot.size() < POT and not brew.pot.any(func(p: Dictionary) -> bool: return p.id == act)


## The brew after one turn: the act, then all in the pot cooks by the fire.
static func step(brew: Dictionary, act: int) -> Dictionary:
	var out: Dictionary = brew.duplicate(true)
	if act == STOKE:
		out.fire += 1
	elif act == DAMP:
		out.fire -= 1
	elif act >= 0:
		out.pot.append({id = act, cooked = 0})
		out.fire = clampi(out.fire + INGREDIENTS[act].fire, FIRE_LOW, FIRE_HIGH)
	for p: Dictionary in out.pot:
		p.cooked += out.fire
	out.turn += 1
	return out


## -1 raw, 0 fragrant, 1 burnt.
static func state(p: Dictionary) -> int:
	var ripe: Vector2i = INGREDIENTS[p.id].ripe
	return -1 if p.cooked < ripe.x else 1 if p.cooked > ripe.y else 0


## What the eye sees of an ingredient in the pot.
static func sign_of(p: Dictionary) -> String:
	var ripe: Vector2i = INGREDIENTS[p.id].ripe
	match state(p):
		-1:
			return "raw" if p.cooked * 2 < ripe.x else "softening"
		1:
			return "burnt"
	return "fragrant" if p.cooked * 2 <= ripe.x + ripe.y else "deepening"


## The pill of a sealed brew: {effects, grade}; no effects is ash.
static func seal(brew: Dictionary) -> Dictionary:
	var count := {}
	var ripe := 0
	var peak := 0
	for p: Dictionary in brew.pot:
		if state(p) != 0:
			continue
		ripe += 1
		var window: Vector2i = INGREDIENTS[p.id].ripe
		if absi(2 * p.cooked - window.x - window.y) <= 2:
			peak += 1
		for prop: String in INGREDIENTS[p.id].props:
			count[prop] = count.get(prop, 0) + 1
	var effects: Array[String] = []
	for prop: String in count:
		if count[prop] >= 2:
			effects.append(prop)
	var grade := "Flawless" if peak == brew.pot.size() else "Fine" if ripe == brew.pot.size() else "Flawed"
	return {effects = effects, grade = grade}
