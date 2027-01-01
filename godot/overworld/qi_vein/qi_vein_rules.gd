class_name QiVeinRules
extends RefCounted
## The qi vein, a trial of a feng shui puzzle: a vein leaves the Heart in one direction and runs straight, one strength
## less on every square, until it is used up or stopped. Bends turn it, Forks halve it, Lanterns colour it; a home is
## content when its Element passes beside it and suffers when a vein rushes into it. Every number and name is a draft.
##
## A board is {heart, turn, strength, rocks, homes: [{at, element}]}; the pieces laid are a Dictionary, square →
## {kind, turn}. A kind is BEND, FORK or LANTERN + an Element; a turn is an index of DIRS.
## The inner world (`InnerFengShui`) plays by the same rules on a board of its own shape: it names instead of heart and
## rocks `sources`, square → {turn, strength, element}, and `open`, the squares the vein may run on (a Dictionary used as
## a set), and its homes have a `size`.

const SIZE := Vector2i(11, 8)
const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const STRENGTHS: Array[int] = [8, 10, 12]
const NONE := -1
## The Element of a home nobody lives in.
const NOBODY := -3
## Opposites stand side by side, so that the opposite of an Element is `e ^ 1`.
const ELEMENTS: Array[String] = ["Fire", "Water", "Wood", "Metal", "Earth", "Wind", "Thunder", "Shadow"]
enum {BEND, FORK, LANTERN}
## Changes of the course are followed this often at most; no board of the trial needs near as many.
const ROUNDS := 200
const MOODS: Array[String] = ["negative", "neutral", "positive"]

## The set puzzles; `stock` is kind → how many. A search of every arrangement (outside the game) found for each how many
## there are that need all they use, and that none does with fewer pieces than given: 6, 2, 1, 1, 3, 1.
const PUZZLES: Array[Dictionary] = [
	{name = "First Turn", hint = "Colour the vein, then turn it past the home while it is still strong enough.",
			heart = Vector2i(1, 5), turn = 0, strength = 8, rocks = [Vector2i(8, 5), Vector2i(3, 2)],
			homes = [{at = Vector2i(5, 1), element = 0}], stock = {BEND: 1, LANTERN: 1}},
	{name = "Two Arms", hint = "A Fork halves the strength: split late, but not too late.",
			heart = Vector2i(1, 4), turn = 0, strength = 8, rocks = [Vector2i(3, 2), Vector2i(8, 5)],
			homes = [{at = Vector2i(5, 2), element = 1}, {at = Vector2i(6, 3), element = 1}],
			stock = {FORK: 1, LANTERN + 1: 1}},
	{name = "Three of a Kind", hint = "One Lantern has to serve all three.",
			heart = Vector2i(2, 2), turn = 0, strength = 8, rocks = [Vector2i(6, 6)],
			homes = [{at = Vector2i(5, 3), element = 4}, {at = Vector2i(6, 2), element = 4}, {at = Vector2i(4, 4), element = 4}],
			stock = {BEND: 2, FORK: 1, LANTERN + 4: 1}},
	{name = "Bad Neighbours", hint = "Wood and Metal are opposites, and here they live side by side.",
			heart = Vector2i(3, 2), turn = 0, strength = 8, rocks = [Vector2i(6, 2), Vector2i(8, 4), Vector2i(10, 1)],
			homes = [{at = Vector2i(3, 4), element = 2}, {at = Vector2i(3, 5), element = 3}, {at = Vector2i(6, 3), element = 2}],
			stock = {BEND: 1, FORK: 1, LANTERN + 2: 1, LANTERN + 3: 1}},
	{name = "The Long Way Back", hint = "The nearest home need not be the first.",
			heart = Vector2i(2, 2), turn = 0, strength = 8,
			rocks = [Vector2i(8, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(3, 4)],
			homes = [{at = Vector2i(4, 5), element = 6}, {at = Vector2i(6, 4), element = 3}, {at = Vector2i(2, 3), element = 6}],
			stock = {BEND: 2, FORK: 1, LANTERN + 3: 1, LANTERN + 6: 1}},
	{name = "Four Corners", hint = "Two homes on the left, two on the right, the Heart in the middle.",
			heart = Vector2i(4, 6), turn = 0, strength = 10, rocks = [Vector2i(7, 6), Vector2i(9, 6)],
			homes = [{at = Vector2i(2, 7), element = 2}, {at = Vector2i(6, 7), element = 1}, {at = Vector2i(4, 5), element = 2},
					{at = Vector2i(6, 5), element = 1}],
			stock = {BEND: 2, FORK: 1, LANTERN + 1: 1, LANTERN + 2: 1}},
]


static func kind_name(kind: int) -> String:
	return "Bend" if kind == BEND else "Fork" if kind == FORK else ELEMENTS[kind - LANTERN] + " Lantern"


static func element_name(element: int) -> String:
	return "Plain" if element == NONE else "Empty" if element == NOBODY else ELEMENTS[element]


static func inside(at: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, SIZE).has_point(at)


## The home on a square, or an empty Dictionary.
static func home_at(board: Dictionary, at: Vector2i) -> Dictionary:
	for h: Dictionary in board.homes:
		if rect_of(h).has_point(at):
			return h
	return {}


static func rect_of(home: Dictionary) -> Rect2i:
	return Rect2i(home.at, home.get("size", Vector2i.ONE))


## The squares that touch a home by an edge.
static func ring(home: Dictionary) -> Array[Vector2i]:
	var r := rect_of(home)
	var out: Array[Vector2i] = []
	for x in range(r.position.x, r.end.x):
		out.append(Vector2i(x, r.position.y - 1))
		out.append(Vector2i(x, r.end.y))
	for y in range(r.position.y, r.end.y):
		out.append(Vector2i(r.position.x - 1, y))
		out.append(Vector2i(r.end.x, y))
	return out


## Where veins leave from, square → {turn, strength, element}: the Heart alone, unless the board names its `sources`.
static func sources(board: Dictionary) -> Dictionary:
	return board.sources if board.has("sources") else {board.heart: {turn = board.turn, strength = board.strength, element = NONE}}


## Whether a piece or a home may be put on a square.
static func is_free(board: Dictionary, pieces: Dictionary, at: Vector2i) -> bool:
	return inside(at) and at != board.heart and not (board.rocks as Array).has(at) and not pieces.has(at) \
			and home_at(board, at).is_empty()


## Where the vein runs: {cells: square → {strength, element, ins, outs, arm, still, quenched}, hits: home → directions}.
## `ins` and `outs` are directions, `arm` is the strength that goes out by each; `still` is a square where equal veins
## met at once and stopped, `quenched` one where opposites put each other out.
## The vein grows by one square a round. The first vein on a square keeps its course, a later one flows into it.
static func flow(board: Dictionary, pieces: Dictionary) -> Dictionary:
	var from := sources(board)
	var links := {}                                      # square → directions, in order of arrival
	var still := {}
	var cells := {}
	var hits := {}
	for i in ROUNDS:
		cells = {}
		for at: Vector2i in links:
			_fill(board, pieces, links, still, cells, at)
		for at: Vector2i in links.keys():                 # beds that fell dry
			if cells[at].is_empty():
				links.erase(at)
				still.erase(at)
				cells.erase(at)
			else:
				links[at] = cells[at].ins.duplicate()
		var fresh: Array[Dictionary] = []
		for at: Vector2i in from:
			var dir := DIRS[from[at].turn]
			if _open(board, at + dir) and not (links.get(at + dir, []) as Array).has(dir):
				fresh.append({to = at + dir, dir = dir, from = at, strength = from[at].strength})
		for at: Vector2i in cells:
			for dir: Vector2i in cells[at].outs:
				var to := at + dir
				if _open(board, to) and not (links.has(to) and (links[to] as Array).has(dir)) \
						and not (cells.has(to) and (cells[to].outs as Array).has(-dir)):
					fresh.append({to = to, dir = dir, from = at, strength = cells[at].arm})
		fresh.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.strength > b.strength)
		var grown := false
		var came := {}                                    # square first reached in this round → strength
		for f in fresh:
			if _is_upstream(links, f.to, f.from):         # a vein cannot feed itself
				continue
			if not links.has(f.to):
				links[f.to] = []
				came[f.to] = f.strength
			elif came.get(f.to, 0) == f.strength and not (pieces.has(f.to) and pieces[f.to].kind == BEND):
				still[f.to] = true
			links[f.to].append(f.dir)
			grown = true
		if not grown:
			break
	for at: Vector2i in cells.keys() + from.keys():
		for dir: Vector2i in cells[at].outs if cells.has(at) else [DIRS[from[at].turn]]:
			if not home_at(board, at + dir).is_empty():
				hits.get_or_add(at + dir, []).append(dir)
	return {cells = cells, hits = hits}


static func _open(board: Dictionary, at: Vector2i) -> bool:
	return board.open.has(at) if board.has("open") else is_free(board, {}, at)


static func _is_upstream(links: Dictionary, at: Vector2i, of: Vector2i) -> bool:
	if at == of:
		return true
	for dir: Vector2i in links.get(of, []):
		if _is_upstream(links, at, of - dir):
			return true
	return false


## Works out what flows on a square, and before it on all that feed it; an empty Dictionary where nothing does.
static func _fill(board: Dictionary, pieces: Dictionary, links: Dictionary, still: Dictionary, cells: Dictionary,
		at: Vector2i) -> Dictionary:
	if cells.has(at):
		return cells[at]
	var from := sources(board)
	var ins: Array[Vector2i] = []
	var strength := 0
	var element := NONE
	var strongest := 0
	var quenched := false
	for dir: Vector2i in links.get(at, []):
		var s := 0
		var e := NONE
		if from.has(at - dir):
			s = from[at - dir].strength
			e = from[at - dir].element
		else:
			var source := _fill(board, pieces, links, still, cells, at - dir)
			if source.is_empty() or not (source.outs as Array).has(dir):
				continue
			s = source.arm
			e = source.element
		ins.append(dir)
		strength += s
		if e != NONE and element != NONE and e == element ^ 1:
			quenched = true
		elif e != NONE and (element == NONE or s > strongest):
			element = e
			strongest = s
	if ins.is_empty():
		cells[at] = {}
		return {}
	var outs: Array[Vector2i] = [ins[0]]
	if pieces.has(at):
		var piece: Dictionary = pieces[at]
		var arrow := DIRS[piece.turn]
		if piece.kind == BEND:
			outs = [arrow]
		elif piece.kind == FORK:
			if arrow != ins[0] and arrow != -ins[0]:
				outs.append(arrow)
		else:
			element = piece.kind - LANTERN
	@warning_ignore("integer_division")
	var arm := strength - 1 if outs.size() == 1 else strength / 2
	if quenched or still.has(at) or arm <= 0:
		outs = []
	cells[at] = {strength = 0 if quenched else strength, element = NONE if quenched else element, ins = ins, outs = outs,
			arm = arm, still = still.has(at), quenched = quenched}
	return cells[at]


## How a home stands in the flow: {mood: 1 positive, 0 neutral, -1 negative, good, bad: the reasons in words}.
static func home_state(home: Dictionary, vein: Dictionary) -> Dictionary:
	var good: Array[String] = []
	var bad: Array[String] = []
	var r := rect_of(home)
	if vein.hits.keys().any(func(at: Vector2i) -> bool: return r.has_point(at)):
		bad.append("a vein rushes straight into it")
	var own := false
	var other := false
	for at in ring(home):
		var cell: Dictionary = vein.cells.get(at, {})
		if not cell.is_empty() and not cell.quenched:
			own = own or cell.element == home.element
			other = other or cell.element >= 0 and home.element >= 0 and cell.element == home.element ^ 1
	if own:
		good.append("%s passes beside it" % ELEMENTS[home.element])
	if other:
		bad.append("%s, its opposite, passes beside it" % ELEMENTS[home.element ^ 1])
	return {mood = int(not good.is_empty()) - int(not bad.is_empty()), good = good, bad = bad}


## What flows on a square, in words; "" where nothing does.
static func cell_words(vein: Dictionary, at: Vector2i) -> String:
	var cell: Dictionary = vein.cells.get(at, {})
	if cell.is_empty():
		return ""
	if cell.quenched:
		return "Two opposites meet and put each other out."
	if cell.still:
		return "Two veins just as strong meet at the same time and stop each other. A Bend here would lead them on."
	return "%s vein, strength %d." % [element_name(cell.element), cell.strength]


## [positive, neutral, negative] homes.
static func count(board: Dictionary, vein: Dictionary) -> Array[int]:
	var out: Array[int] = [0, 0, 0]
	for h: Dictionary in board.homes:
		out[1 - int(home_state(h, vein).mood)] += 1
	return out


## A free board with a few rocks, one home and the pieces to begin with; `stock` is kind → how many.
static func free_board(rng: RandomNumberGenerator) -> Dictionary:
	var board := {heart = Vector2i(rng.randi_range(1, 3), rng.randi_range(2, 5)), turn = 0, strength = 8, rocks = [],
			homes = [], stock = {BEND: 1, FORK: 0}}
	for i in 7:
		var at := _random_square(board, {}, rng)
		if at != board.heart + DIRS[0]:
			board.rocks.append(at)
	add_home(board, {}, rng)
	return board


## Puts one more home on the free board. It brings a Bend, every second one a Fork, and the Lantern of its Element if
## there is none yet: homes of one Element have to share it.
static func add_home(board: Dictionary, pieces: Dictionary, rng: RandomNumberGenerator) -> void:
	var at := _random_square(board, pieces, rng)
	if at == Vector2i(-1, -1):
		return
	var element := rng.randi_range(0, ELEMENTS.size() - 1)
	board.homes.append({at = at, element = element})
	board.stock[BEND] += 1
	if board.homes.size() % 2 == 0:
		board.stock[FORK] += 1
	board.stock[LANTERN + element] = 1


static func _random_square(board: Dictionary, pieces: Dictionary, rng: RandomNumberGenerator) -> Vector2i:
	for i in 200:
		var at := Vector2i(rng.randi_range(0, SIZE.x - 1), rng.randi_range(0, SIZE.y - 1))
		if is_free(board, pieces, at):
			return at
	return Vector2i(-1, -1)
