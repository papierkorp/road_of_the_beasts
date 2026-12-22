class_name SmithingRules
extends RefCounted
## The smithing puzzle, a prototype (task T88): pieces of material are laid into the grid of a blank until it is full.
## Where two elements touch, one feeds the other (a vein) or one overcomes the other (a crack), after the five phases;
## the longest veins decide what the piece does, the cracks how good it is. Every number and name here is a draft.

## The elements in the order they feed each other: each feeds the next, and overcomes the one after that.
enum {WOOD, FIRE, EARTH, METAL, WATER}
const ELEMENT_NAMES: Array[String] = ["Wood", "Fire", "Earth", "Metal", "Water"]
const ELEMENT_COLORS: Array[Color] = [Color(0.36, 0.58, 0.25), Color(0.84, 0.33, 0.17), Color(0.66, 0.50, 0.26),
		Color(0.62, 0.65, 0.72), Color(0.22, 0.45, 0.78)]
## The pieces of each material there are for one forging.
const STOCK := 2
const MATERIALS: Array[Dictionary] = [
	{name = "Spirit Wood", element = WOOD, cells = [Vector2i(0, 0)]},
	{name = "Old Root", element = WOOD, cells = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]},
	{name = "Firefeather", element = FIRE, cells = [Vector2i(0, 0)]},
	{name = "Ember Stone", element = FIRE, cells = [Vector2i(0, 0), Vector2i(1, 0)]},
	{name = "Jade Pebble", element = EARTH, cells = [Vector2i(0, 0)]},
	{name = "Yellow Clay", element = EARTH, cells = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]},
	{name = "Moon Silver", element = METAL, cells = [Vector2i(0, 0)]},
	{name = "Iron Ore", element = METAL, cells = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]},
	{name = "Frost Pearl", element = WATER, cells = [Vector2i(0, 0)]},
	{name = "Kraken Scale", element = WATER, cells = [Vector2i(0, 0), Vector2i(1, 0)]},
]
## The blanks, each a grid (`#` is a square to fill) and its patterns. A pattern is a vein that runs through `vein`
## in this order, or `clash`: at least two cracks between those two elements. The first that holds counts, so the
## longer veins stand first.
const BLANKS: Array[Dictionary] = [
	{name = "Boots", grid = ["##.", "##.", "###"], patterns = [
		{name = "Cloud Step", vein = [METAL, WATER, WOOD, FIRE], effect = "jump across gaps",
				hint = "a long vein that rises out of cold ore and ends in flame"},
		{name = "Steam Leap", clash = [WATER, FIRE], effect = "leap from geyser to geyser",
				hint = "sometimes a quarrel is what is wanted"},
		{name = "Water Walker", vein = [METAL, WATER, WOOD], effect = "walk on water",
				hint = "what condenses on metal, and what drinks it"},
		{name = "Ember Tread", vein = [WOOD, FIRE, EARTH], effect = "walk on hot ground",
				hint = "from the forest to the ashes"},
		{name = "Marsh Stride", vein = [EARTH, METAL, WATER], effect = "cross marshes",
				hint = "born in the ground, ending wet"},
	]},
	{name = "Lantern", grid = [".#.", "###", "###"], patterns = [
		{name = "Sun Lantern", vein = [WATER, WOOD, FIRE, EARTH], effect = "night beasts keep away",
				hint = "a long vein from the rain to the hearth stone"},
		{name = "Cold Flame", clash = [WATER, FIRE], effect = "shows the paths of spirits",
				hint = "a flame that was fought"},
		{name = "Deep Lamp", vein = [WATER, WOOD, FIRE], effect = "burns under water",
				hint = "it starts below the waves and still burns"},
		{name = "Ghost Light", vein = [WOOD, FIRE, EARTH], effect = "shows hidden things",
				hint = "kindling, flame and what remains"},
		{name = "Seal Light", vein = [FIRE, EARTH, METAL], effect = "reads old seals",
				hint = "the forging itself, from the fire on"},
	]},
	{name = "Climbing Claws", grid = ["###", "#.#", "#.#"], patterns = [
		{name = "Quake Claw", vein = [WOOD, FIRE, EARTH, METAL], effect = "break cracked walls",
				hint = "a long vein that starts green and ends sharp"},
		{name = "Thorn Cutter", clash = [METAL, WOOD], effect = "cut through thorn walls",
				hint = "the axe and the tree"},
		{name = "Stone Grip", vein = [FIRE, EARTH, METAL], effect = "climb bare rock",
				hint = "what a volcano leaves, and what lies in it"},
		{name = "Rain Grip", vein = [METAL, WATER, WOOD], effect = "climb wet cliffs",
				hint = "it ends in something that grows"},
	]},
]


static func feeds(a: int, b: int) -> bool:
	return b == (a + 1) % 5


static func overcomes(a: int, b: int) -> bool:
	return b == (a + 2) % 5


## The squares of a blank.
static func squares(blank: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var rows: Array = blank.grid
	for y in rows.size():
		for x in str(rows[y]).length():
			if str(rows[y])[x] == "#":
				out.append(Vector2i(x, y))
	return out


## The preparations, each once a forging: the three Elements that are no phase change a piece, not the grid. Wind bends
## a piece (`bent`), Thunder splits one into shards of a square each, Shadow mutes a laid square: it neither feeds nor
## cracks.
enum {BEND, SPLIT, MUTE}
const PREPARATIONS: Array[Dictionary] = [
	{name = "Bend", element = "Wind", effect = "three in a row become a corner and back, two a diagonal"},
	{name = "Split", element = "Thunder", effect = "the chosen piece falls into single squares"},
	{name = "Mute", element = "Shadow", effect = "click a laid square: no vein, no crack there"},
]


## The squares of material `m` as cut, or bent by Wind.
static func form(m: int, bent: bool) -> Array:
	var cells: Array = MATERIALS[m].cells
	if not bent or cells.size() < 2:
		return cells
	if cells.size() == 2:
		return [Vector2i(0, 0), Vector2i(1, 1)]
	var straight := cells.all(func(c: Vector2i) -> bool: return c.y == 0)
	return [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)] if straight else [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]


## The squares of `cells` turned `turns` quarter turns, the first of them in reading order at (0, 0).
static func shape(cells: Array, turns: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in cells:
		for k in turns % 4:
			c = Vector2i(-c.y, c.x)
		out.append(c)
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var first := out[0]
	for i in out.size():
		out[i] -= first
	return out


## Reads a filled grid, `cells` square -> element: {veins: [[a, b]], cracks: [[a, b]], chain: the longest vein as
## elements, chains: every vein from its start}. Squares of one element that touch count as one body.
static func read(cells: Dictionary) -> Dictionary:
	var veins: Array = []
	var cracks: Array = []
	var body := {}
	var elements: Array[int] = []
	for start: Vector2i in cells:
		if body.has(start):
			continue
		var todo: Array[Vector2i] = [start]
		body[start] = elements.size()
		while not todo.is_empty():
			var c: Vector2i = todo.pop_back()
			for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if cells.get(c + d, -1) == cells[start] and not body.has(c + d):
					body[c + d] = body[start]
					todo.append(c + d)
		elements.append(cells[start])
	var next := {}
	for c: Vector2i in cells:
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			if not cells.has(c + d) or cells[c] == cells[c + d]:
				continue
			var a := c
			var b := c + d
			if feeds(cells[b], cells[a]) or overcomes(cells[b], cells[a]):
				a = c + d
				b = c
			if feeds(cells[a], cells[b]):
				veins.append([a, b])
				if not next.has(body[a]):
					next[body[a]] = {}
				next[body[a]][body[b]] = true
			else:
				cracks.append([a, b])
	var chains: Array = []
	for i in elements.size():
		_walk(i, [i], next, elements, chains)
	var longest: Array = []
	for chain: Array in chains:
		if chain.size() > longest.size():
			longest = chain
	return {veins = veins, cracks = cracks, chain = longest, chains = chains}


static func _walk(at: int, path: Array, next: Dictionary, elements: Array[int], out: Array) -> void:
	var ended := true
	for n: int in next.get(at, {}):
		if not path.has(n):
			ended = false
			_walk(n, path + [n], next, elements, out)
	if ended:
		out.append(path.map(func(i: int) -> int: return elements[i]))


## The pattern of `blank` a read grid holds, or {}.
static func pattern(blank: Dictionary, result: Dictionary, cells: Dictionary) -> Dictionary:
	for p: Dictionary in blank.patterns:
		if p.has("vein"):
			for chain: Array in result.chains:
				for i in chain.size() - p.vein.size() + 1:
					if chain.slice(i, i + p.vein.size()) == p.vein:
						return p
		else:
			var found: int = result.cracks.filter(func(e: Array) -> bool:
					return p.clash.has(cells[e[0]]) and p.clash.has(cells[e[1]])).size()
			if found >= 2:
				return p
	return {}


static func grade(cracks: int) -> String:
	return "Flawless" if cracks == 0 else "Fine" if cracks <= 2 else "Plain" if cracks <= 4 else "Flawed"
