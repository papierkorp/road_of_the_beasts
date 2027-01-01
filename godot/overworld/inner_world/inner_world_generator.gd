class_name InnerWorldGenerator
extends RefCounted
## A random inner world to look at (a debug aid, not kept): the start land grown by pieces, patches of grounds, a few
## buildings, springs, homes with monsters and pieces of the vein, by rules that are drafts, not decided. The same seed
## makes the same world.
##   Land: 8 to 14 pieces, each laid where it touches the land.
##   Grounds: a path from the start, then 7 to 12 patches of a ground.
##   Buildings: the Heart and, each at a chance of 0.4, every other one; two springs; one of each Qi Relic.
##   Homes: up to 7, each with another species of those Random Battle draws, and some pieces on the vein; each thing takes
##   the best of a few places. The first three have one talent each, an Element that flows if there is one, a place beside
##   its vein, and wishes drawn until the home is positive, if it can be.

const PIECES := Vector2i(8, 14)
const PATCHES := Vector2i(7, 12)
const HOMES := 7
const LAID := 6
const BUILDING_CHANCE := 0.4
## Places tried for a home or a piece.
const CHOICE := 30
const TRIES := 60
## The seed that asks for `showcase` instead of a random world (above any drawn seed).
const SHOWCASE := 1000000


static func fill(w: InnerWorld, seed_value: int) -> void:
	var rng := w._rng
	rng.seed = seed_value
	_land(w, rng)
	_grounds(w, rng)
	_buildings(w, rng)
	for element: int in [rng.randi() % 4, 4 + rng.randi() % 4]:
		_best(w, rng, w._new_spring(element, rng.randi() % 4), 1)
	_homes(w, rng)
	_wishes(w, rng)
	w._owned = {QiVeinRules.BEND: 1}
	w._offer = -1
	w._offers = []
	w._turns = 0


## A world with everything once, to see at a glance: a home of each Kin, a spring of each Element with a piece on its
## vein, a patch of each ground, every building and every decoration, in rows on one rectangle of land.
static func showcase(w: InnerWorld) -> void:
	var o: Vector2i = w._ground_layer.get_used_rect().position
	for y in 37:
		for x in 36:
			w._ground_layer.set_cell(o + Vector2i(x, y), 0, Vector2i(0, 0))
	for i in InnerWorld.LANDMARKS.size():
		var species := NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).kin == StringName(InnerWorld.LANDMARKS[i].id))
		w._settle(w._put({id = "home"}, o + Vector2i(1 + i * 4, 2)), Growth.fresh(species[i], w._rng))
	for i in QiVeinRules.ELEMENTS.size():
		var at := o + Vector2i(1 + (i % 2) * 17, 6 + i)
		w._put(w._new_spring(i), at)
		w._put({id = "piece", kind = [QiVeinRules.LANTERN + i, QiVeinRules.FORK, QiVeinRules.BEND][i % 3], turn = 1}, at + Vector2i(6, 0))
	for i in InnerWorld.GROUNDS.size():
		var at := o + Vector2i(1 + (i % 6) * 6, 15 + (i / 6) * 5)
		for y in 4:
			for x in 4:
				_paint(w, at + Vector2i(x, y), InnerWorld.GROUNDS[i].id)
	for i in InnerWorld.DECO.size():
		var at := o + Vector2i(1 + i * 2 + i / 2, 34)
		if InnerWorld.DECO[i].has("edge"):
			for k in 2:
				w._lay_fence(at + Vector2i(k, 1), true, true)
				w._lay_fence(at + Vector2i(0, k - 1), false, true)
		elif w._finds_room(InnerWorld.DECO[i].id, at):
			w._put({id = InnerWorld.DECO[i].id}, at)
	for i in InnerWorld.BUILDINGS.size():
		w._put({id = InnerWorld.BUILDINGS[i].id}, o + Vector2i(1 + (i % 7) * 5, 25 + (i / 7) * 5))
	w._offer = -1
	w._offers = []
	w._turns = 0


static func _land(w: InnerWorld, rng: RandomNumberGenerator) -> void:
	var laid := 0
	var tries := 0
	var want := rng.randi_range(PIECES.x, PIECES.y)
	while laid < want and tries < want * TRIES:
		tries += 1
		w._offers = [w._new_piece()]
		w._offer = 0
		w._turns = rng.randi() % 4
		var used: Rect2i = w._ground_layer.get_used_rect()
		var c := Vector2i(rng.randi_range(used.position.x - 6, used.end.x + 6), rng.randi_range(used.position.y - 6, used.end.y + 6))
		var squares: Array[Vector2i] = w._piece_squares(c)
		if w._piece_fits(squares):
			for s in squares:
				w._ground_layer.set_cell(s, 0, Vector2i(0, 0))
			laid += 1


static func _land_squares(w: InnerWorld) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	out.assign(w._ground_layer.get_used_cells())
	return out


static func _paint(w: InnerWorld, c: Vector2i, ground: String) -> void:
	w._ground_layer.set_cell(c, 0, Vector2i(InnerWorld.GROUNDS.find(w._ground_def(ground)), 0))


static func _grounds(w: InnerWorld, rng: RandomNumberGenerator) -> void:
	var land := _land_squares(w)
	# a path of plain earth from the start across the land
	var start: Node2D = w._world.get_node_or_null("Map/Start")
	var at := Vector2i((start.position / InnerWorld.TILE).floor()) if start != null else land[0]
	var dir := Walker.DIRS[rng.randi() % 4]
	for i in rng.randi_range(14, 30):
		if w._is_land(at):
			_paint(w, at, "path")
		if rng.randf() < 0.25:
			dir = Walker.DIRS[rng.randi() % 4]
		at += dir
	var grounds := InnerWorld.GROUNDS.map(func(g: Dictionary) -> String: return g.id).filter(func(id: String) -> bool: return id not in ["garden", "path"])
	for i in rng.randi_range(PATCHES.x, PATCHES.y):
		var ground: String = grounds[rng.randi() % grounds.size()]
		var squares: Array[Vector2i] = [land[rng.randi() % land.size()]]
		var size := rng.randi_range(9, 36)
		var tries := 0
		while squares.size() < size and tries < size * 8:
			tries += 1
			var from: Vector2i = squares[rng.randi() % squares.size()]
			var to: Vector2i = from + Walker.DIRS[rng.randi() % 4]
			if w._is_land(to) and not squares.has(to):
				squares.append(to)
		for s in squares:
			_paint(w, s, ground)


static func _buildings(w: InnerWorld, rng: RandomNumberGenerator) -> void:
	for b in InnerWorld.BUILDINGS:
		if (w._heart().is_empty() if b.id == "heart" else rng.randf() < BUILDING_CHANCE):
			_best(w, rng, {id = b.id}, 1)
	for id: String in QiGardenRules.THINGS:
		_best(w, rng, {id = id}, 1)


static func _homes(w: InnerWorld, rng: RandomNumberGenerator) -> void:
	var species := NxContent.drawn_ids()
	for i in HOMES:
		var fixed := i < NxContent.TALENT_NAMES.size()
		var vein: Dictionary = w._look().vein.cells
		var flowing: Array = vein.values().map(func(c: Dictionary) -> int: return c.element)
		var fitting := species.filter(func(id: StringName) -> bool: return flowing.has(InnerFengShui.element_of({id = "home", own = {species = id}})))
		var pool: Array = fitting if not fitting.is_empty() and (fixed or rng.randf() < 0.7) else species
		var who := Growth.fresh(pool[rng.randi() % pool.size()], rng, rng.randi_range(0, Growth.MAX_RANK), i + 1 if fixed else 0)
		species = species.filter(func(id: StringName) -> bool: return id != who.species)
		var home := {id = "home", wishes = InnerFengShui.roll(InnerWorld.def_of("home"), rng), own = who}
		var element := InnerFengShui.element_of(home)
		if fixed:
			var beside: Array[Vector2i] = []      # a home there touches the vein of its Element
			for c: Vector2i in vein:
				if vein[c].element == element:
					for by in [Vector2i(0, 1), Vector2i(-1, 1), Vector2i(0, -2), Vector2i(-1, -2), Vector2i(1, 0), Vector2i(1, -1), Vector2i(-2, 0), Vector2i(-2, -1)]:
						beside.append(c + by)
			_best(w, rng, home, CHOICE, beside)
		if w._homes().all(func(h: Dictionary) -> bool: return h.own != who):
			_best(w, rng, home, CHOICE)
		if i < LAID:
			var kind: int = [QiVeinRules.BEND, QiVeinRules.FORK, QiVeinRules.LANTERN + element][i % 3]
			_best(w, rng, {id = "piece", kind = maxi(kind, 0), turn = rng.randi() % 4}, CHOICE, w._look().vein.cells.keys())


## Draws the wishes of the first three homes anew until they are positive, as everything stands now.
static func _wishes(w: InnerWorld, rng: RandomNumberGenerator) -> void:
	var look := w._look()
	for s: Dictionary in look.stand.filter(func(o: Dictionary) -> bool: return o.thing.id == "home").slice(0, NxContent.TALENT_NAMES.size()):
		for i in TRIES:
			if QiGardenRules.home_state(look.board, look.pieces, look.vein, s.home).mood > 0:
				break
			s.home.wishes = InnerFengShui.roll(InnerWorld.def_of("home"), rng)
		s.thing.wishes = s.home.wishes
	w._looks.clear()


## Puts `thing` on the best for all homes and buildings of the first `choice` squares that have room for it, tried at
## random on the land or on `on`.
static func _best(w: InnerWorld, rng: RandomNumberGenerator, thing: Dictionary, choice: int, on: Array = _land_squares(w)) -> void:
	var best := Vector2i.ZERO
	var most := -INF
	for i in TRIES:
		if on.is_empty() or choice <= 0:
			break
		var at: Vector2i = on[rng.randi() % on.size()]
		if not w._finds_room(thing.id, at):
			continue
		choice -= 1
		var sum := 0.0
		for s: Dictionary in InnerFengShui.look(w._things + [w._at(thing, at)], w._ground_layer.get_used_cells()).stand if thing.id in ["home", "piece"] else []:
			sum += s.state.harmony
		if sum > most:
			most = sum
			best = at
	if most > -INF:
		w._put(thing, best)
