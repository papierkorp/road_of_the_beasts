class_name ArrayRules
extends RefCounted
## The array puzzle, a prototype (task T93): flags are planted on the points of a plate and the qi runs straight from
## each to the next until the circle closes. It has to pass every eye; lines never cross, and nothing runs through a
## stone. The fewer flags, the higher the quality. Every number and name here is a draft.

## The patterns: `size` points a side, the `eyes` the qi has to pass, the `stones`, and `least`, the fewest flags that
## close it (found by a search of every circle). A pattern with `talisman` makes talismans: a lot of as many as its
## quality gives (`lot`), and once made it is made again without the puzzle.
const PATTERNS: Array[Dictionary] = [
	{name = "Ember", effect = "the part of a Fire array", size = 5, least = 3,
			eyes = [Vector2i(4, 3), Vector2i(3, 4), Vector2i(2, 2)], stones = []},
	{name = "Soul Seal", effect = "talismans for the Seal", size = 5, least = 5, talisman = true,
			eyes = [Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 0), Vector2i(3, 3), Vector2i(4, 2),
					Vector2i(4, 3)],
			stones = [Vector2i(2, 3)]},
	{name = "Still Water", effect = "the part of a Water array", size = 5, least = 4,
			eyes = [Vector2i(1, 3), Vector2i(2, 2), Vector2i(3, 3), Vector2i(1, 2), Vector2i(2, 3)],
			stones = [Vector2i(2, 4)]},
	{name = "Slow Hours", effect = "the part of a Time array", size = 5, least = 4,
			eyes = [Vector2i(3, 4), Vector2i(4, 3), Vector2i(2, 4), Vector2i(2, 2), Vector2i(0, 3)],
			stones = [Vector2i(1, 0), Vector2i(4, 0), Vector2i(0, 1)]},
	{name = "Closed Door", effect = "the part of a Seclusion array", size = 5, least = 5,
			eyes = [Vector2i(3, 1), Vector2i(3, 3), Vector2i(4, 1), Vector2i(1, 3), Vector2i(1, 1), Vector2i(4, 2)],
			stones = [Vector2i(0, 4), Vector2i(2, 4), Vector2i(1, 2)]},
	{name = "Wide Bounds", effect = "lets an array span more ground", size = 5, least = 6,
			eyes = [Vector2i(1, 3), Vector2i(3, 0), Vector2i(2, 2), Vector2i(2, 0), Vector2i(1, 1), Vector2i(3, 4),
					Vector2i(1, 4)],
			stones = [Vector2i(2, 1), Vector2i(3, 1), Vector2i(0, 2)]},
	{name = "Turning Heaven", effect = "the part of a great Time array", size = 6, least = 6,
			eyes = [Vector2i(0, 3), Vector2i(2, 5), Vector2i(5, 4), Vector2i(2, 1), Vector2i(1, 1), Vector2i(1, 4),
					Vector2i(0, 2), Vector2i(5, 3)],
			stones = [Vector2i(1, 0), Vector2i(4, 0), Vector2i(1, 2), Vector2i(3, 0)]},
]


## The points the line from `a` to `b` takes, in half steps (so that two diagonals that cross share one); empty if it
## is not straight.
static func line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var d := b - a
	if d == Vector2i.ZERO or (d.x != 0 and d.y != 0 and absi(d.x) != absi(d.y)):
		return out
	for i in 2 * maxi(absi(d.x), absi(d.y)) + 1:
		out.append(a * 2 + d.sign() * i)
	return out


## The half-step points the qi takes through `flags`, as a set; a closed circle also runs from the last to the first.
static func flow(flags: Array[Vector2i], closed: bool) -> Dictionary:
	var out := {}
	if not flags.is_empty():
		out[flags[0] * 2] = true
	for i in flags.size() - (0 if closed else 1):
		for p in line(flags[i], flags[(i + 1) % flags.size()]):
			out[p] = true
	return out


## Whether the qi may run from `from` to `to` over `used` without meeting it anywhere but at `meets`.
static func _clear_way(pattern: Dictionary, from: Vector2i, to: Vector2i, used: Dictionary,
		meets: Array[Vector2i]) -> bool:
	var way := line(from, to)
	if way.is_empty():
		return false
	for p in way:
		if (used.has(p) and not meets.has(p)) or (p % 2 == Vector2i.ZERO and (pattern.stones as Array).has(p / 2)):
			return false
	return true


## Whether the next flag may stand at `at`: never on an eye or a stone.
static func can_plant(pattern: Dictionary, flags: Array[Vector2i], at: Vector2i) -> bool:
	if not Rect2i(0, 0, pattern.size, pattern.size).has_point(at):
		return false
	if (pattern.eyes as Array).has(at) or (pattern.stones as Array).has(at):
		return false
	if flags.is_empty():
		return true
	var last: Vector2i = flags.back()
	return _clear_way(pattern, last, at, flow(flags, false), [last * 2])


## Whether the circle may be closed from the last flag to the first.
static func can_close(pattern: Dictionary, flags: Array[Vector2i]) -> bool:
	if flags.size() < 3:
		return false
	var last: Vector2i = flags.back()
	return _clear_way(pattern, last, flags[0], flow(flags, false), [last * 2, flags[0] * 2])


## The eyes the qi does not pass.
static func dark_eyes(pattern: Dictionary, flags: Array[Vector2i], closed: bool) -> Array[Vector2i]:
	var used := flow(flags, closed)
	var out: Array[Vector2i] = []
	for e: Vector2i in pattern.eyes:
		if not used.has(e * 2):
			out.append(e)
	return out


## The quality of a part made with `flags` flags.
static func quality(pattern: Dictionary, flags: int) -> String:
	var over: int = flags - int(pattern.least)
	return "Heaven quality" if over <= 0 else "Earth quality" if over == 1 else "Mortal quality"


## How many talismans one lot of materials gives when the pattern was closed with `flags` flags.
static func lot(pattern: Dictionary, flags: int) -> int:
	return maxi(1, 3 - maxi(0, flags - int(pattern.least)))
