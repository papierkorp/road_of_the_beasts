class_name RadianceRules
extends RefCounted
## Radiance, a trial of a feng shui puzzle beside the qi vein: things radiate their Element over the squares around
## them, and a home adds up what reaches it: its own Element does it good, the opposite harm. Every number and name is
## a draft.
##
## A board is {rocks, homes: [{at, element}], stock: Element → how many things}; the things laid are a Dictionary,
## square → Element.

const SIZE := Vector2i(11, 8)
## How many steps (across and down added up) a thing reaches.
const REACH := 2
## Opposites stand side by side, so that the opposite of an Element is `e ^ 1`.
const ELEMENTS: Array[String] = ["Fire", "Water", "Wood", "Metal", "Earth", "Wind", "Thunder", "Shadow"]
## The thing that radiates each Element.
const THINGS: Array[String] = ["Lantern", "Pond", "Old Tree", "Bronze Bell", "Standing Stone", "Wind Chime",
		"Lightning Rod", "Veiled Shrine"]
## On the free board the first home of an Element brings its thing, and then every so-manieth one another.
const HOMES_PER_THING := 3

## The set puzzles. A search of every arrangement (outside the game) found that each has exactly one solution and that
## none can be solved with fewer things.
const PUZZLES: Array[Dictionary] = [
	{name = "One Lantern", hint = "One Lantern has to warm all three homes.",
			rocks = [Vector2i(4, 5), Vector2i(7, 2), Vector2i(8, 4)],
			homes = [{at = Vector2i(3, 4), element = 0}, {at = Vector2i(4, 3), element = 0}, {at = Vector2i(5, 6), element = 0}],
			stock = {0: 1}},
	{name = "Fire and Water", hint = "The Pond must not cool the homes of Fire, nor the Lantern warm those of Water.",
			rocks = [Vector2i(3, 1), Vector2i(2, 6), Vector2i(5, 6)],
			homes = [{at = Vector2i(1, 3), element = 0}, {at = Vector2i(3, 4), element = 0},
					{at = Vector2i(2, 1), element = 1}, {at = Vector2i(2, 2), element = 1}],
			stock = {0: 1, 1: 1}},
	{name = "Close Quarters", hint = "Earth and Wind live side by side. Look for the squares that reach only the one.",
			rocks = [Vector2i(4, 4), Vector2i(3, 6), Vector2i(5, 6), Vector2i(7, 6)],
			homes = [{at = Vector2i(2, 1), element = 4}, {at = Vector2i(3, 3), element = 4}, {at = Vector2i(4, 2), element = 4},
					{at = Vector2i(5, 0), element = 5}, {at = Vector2i(4, 1), element = 5}],
			stock = {4: 1, 5: 1}},
	{name = "Outweighed", hint = "The harm cannot be kept from every home, but two things outweigh one.",
			rocks = [Vector2i(6, 2), Vector2i(2, 4), Vector2i(8, 6), Vector2i(8, 7)],
			homes = [{at = Vector2i(6, 5), element = 2}, {at = Vector2i(8, 3), element = 2}, {at = Vector2i(4, 3), element = 2},
					{at = Vector2i(6, 4), element = 3}, {at = Vector2i(7, 3), element = 3}],
			stock = {2: 2, 3: 1}},
	{name = "Four Voices", hint = "Two pairs of opposites that do not mind each other, but want the same squares.",
			rocks = [Vector2i(5, 1), Vector2i(6, 2), Vector2i(7, 3), Vector2i(9, 3), Vector2i(10, 3)],
			homes = [{at = Vector2i(8, 5), element = 6}, {at = Vector2i(6, 3), element = 6}, {at = Vector2i(4, 4), element = 7},
					{at = Vector2i(6, 4), element = 7}, {at = Vector2i(8, 1), element = 0}, {at = Vector2i(8, 2), element = 0},
					{at = Vector2i(9, 1), element = 1}],
			stock = {6: 1, 7: 1, 0: 1, 1: 1}},
	{name = "The Full Garden", hint = "Everything at once: share, keep apart, outweigh.",
			rocks = [Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 3), Vector2i(4, 4), Vector2i(2, 5), Vector2i(4, 6)],
			homes = [{at = Vector2i(7, 4), element = 5}, {at = Vector2i(6, 2), element = 5}, {at = Vector2i(5, 6), element = 5},
					{at = Vector2i(8, 1), element = 4}, {at = Vector2i(8, 4), element = 4}, {at = Vector2i(7, 5), element = 4},
					{at = Vector2i(9, 5), element = 2}, {at = Vector2i(8, 6), element = 2}, {at = Vector2i(9, 7), element = 3}],
			stock = {5: 2, 4: 2, 2: 1, 3: 1}},
]


static func inside(at: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, SIZE).has_point(at)


static func reaches(from: Vector2i, to: Vector2i) -> bool:
	return absi(from.x - to.x) + absi(from.y - to.y) <= REACH


## The squares of the board a thing on `from` reaches, its own among them.
static func squares(from: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(-REACH, REACH + 1):
		for x in range(-REACH, REACH + 1):
			var at := from + Vector2i(x, y)
			if inside(at) and reaches(from, at):
				out.append(at)
	return out


## The home on a square, or an empty Dictionary.
static func home_at(board: Dictionary, at: Vector2i) -> Dictionary:
	for h: Dictionary in board.homes:
		if h.at == at:
			return h
	return {}


## Whether a thing or a home may be put on a square.
static func is_free(board: Dictionary, things: Dictionary, at: Vector2i) -> bool:
	return inside(at) and not (board.rocks as Array).has(at) and not things.has(at) and home_at(board, at).is_empty()


## What an Element that reaches a home of `home_element` is worth to it: 1, -1 or 0.
static func worth(home_element: int, element: int) -> int:
	return 1 if element == home_element else -1 if element == home_element ^ 1 else 0


## The things that count for a home, those that do it good first: [{at, element, worth}].
static func reasons(home: Dictionary, things: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for wanted: int in [1, -1]:
		for at: Vector2i in things:
			if reaches(at, home.at) and worth(home.element, things[at]) == wanted:
				out.append({at = at, element = things[at], worth = wanted})
	return out


## What reaches a home, added up: above 0 it is positive, at 0 neutral, below 0 negative.
static func total(home: Dictionary, things: Dictionary) -> int:
	var sum := 0
	for r in reasons(home, things):
		sum += r.worth
	return sum


## [positive, neutral, negative] homes.
static func count(board: Dictionary, things: Dictionary) -> Array[int]:
	var out: Array[int] = [0, 0, 0]
	for h: Dictionary in board.homes:
		out[1 - signi(total(h, things))] += 1
	return out


## A free board with a few rocks, one home and its thing; its homes are of two pairs of opposites.
static func free_board(rng: RandomNumberGenerator) -> Dictionary:
	var first := rng.randi_range(0, 3)
	var second := (first + rng.randi_range(1, 3)) % 4
	var board := {rocks = [], homes = [], stock = {},
			elements = [first * 2, first * 2 + 1, second * 2, second * 2 + 1]}
	for i in 7:
		board.rocks.append(_random_square(board, {}, rng))
	add_home(board, {}, rng)
	return board


## Puts one more home on the free board, and its thing into the stock if it brings one.
static func add_home(board: Dictionary, things: Dictionary, rng: RandomNumberGenerator) -> void:
	var at := _random_square(board, things, rng)
	if at == Vector2i(-1, -1):
		return
	var element: int = board.elements[rng.randi_range(0, 3)]
	var alike: int = board.homes.filter(func(h: Dictionary) -> bool: return h.element == element).size()
	board.homes.append({at = at, element = element})
	if alike % HOMES_PER_THING == 0:
		board.stock[element] = board.stock.get(element, 0) + 1


static func _random_square(board: Dictionary, things: Dictionary, rng: RandomNumberGenerator) -> Vector2i:
	for i in 200:
		var at := Vector2i(rng.randi_range(0, SIZE.x - 1), rng.randi_range(0, SIZE.y - 1))
		if is_free(board, things, at):
			return at
	return Vector2i(-1, -1)
