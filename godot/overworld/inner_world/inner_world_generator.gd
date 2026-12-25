class_name InnerWorldGenerator
extends RefCounted
## A random inner world to look at (a debug aid, not kept): the start land grown by pieces, patches of grounds, a few
## buildings, arrays, homes with monsters and landmarks, by rules that are drafts, not decided. The same seed makes
## the same world.
##   Land: 8 to 14 pieces, each laid where it touches the land.
##   Grounds: a path from the start, then 7 to 12 patches of a ground, Kin grounds likelier than plain ones.
##   Buildings: the heart and, each at a chance of 0.6, every other one.
##   Arrays: 3 to 6 with a zone each, 3 to 6 squares a side.
##   Homes: from the patches of a Kin ground or a zone found at random squares, up to 10, each with a monster for
##   every 8 squares, mostly of the Kin of its ground; a landmark on half of them.

const PIECES := Vector2i(8, 14)
const PATCHES := Vector2i(7, 12)
const ARRAYS := Vector2i(3, 6)
const HOMES := 10
const BUILDING_CHANCE := 0.6
const TRIES := 60
## The seed that asks for `showcase` instead of a random world (above any drawn seed).
const SHOWCASE := 1000000


static func fill(w: InnerWorld, seed_value: int) -> void:
	var rng := w._rng
	rng.seed = seed_value
	_land(w, rng)
	_grounds(w, rng)
	_buildings(w, rng)
	_arrays(w, rng)
	_homes(w, rng)
	w._offer = -1
	w._offers = []
	w._turns = 0


## A world with everything once, no monsters, to see at a glance: an array of each zone, a patch of each ground with a
## home and its landmark on each Kin's one, every building and every decoration, in rows on one rectangle of land.
static func showcase(w: InnerWorld) -> void:
	var o: Vector2i = w._ground_layer.get_used_rect().position
	for y in 37:
		for x in 36:
			w._ground_layer.set_cell(o + Vector2i(x, y), 0, Vector2i(0, 0))
	for i in InnerWorld.ZONES.size():
		var at := o + Vector2i(1 + (i % 5) * 7, 1 + (i / 5) * 6)
		w._lay_array(InnerWorld.ZONES[i].id, Rect2i(at, Vector2i(5, 5)), true)
	for i in InnerWorld.GROUNDS.size():
		var at := o + Vector2i(1 + (i % 6) * 6, 14 + (i / 6) * 5)
		for y in 4:
			for x in 4:
				_paint(w, at + Vector2i(x, y), InnerWorld.GROUNDS[i].id)
		var kin: StringName = InnerWorld.GROUNDS[i].kin
		if kin != &"":
			w._lay_home(at, true)
			w._lay_landmark(String(kin), at + Vector2i(1, 1), true)
	for i in InnerWorld.DECO.size():
		var at := o + Vector2i(1 + i * 3, 34)
		if InnerWorld.DECO[i].has("edge"):
			for k in 2:
				w._lay_fence(at + Vector2i(k, 1), true, true)
				w._lay_fence(at + Vector2i(0, k - 1), false, true)
		else:
			w._place_building(InnerWorld.DECO[i].id, at, true)
	for i in InnerWorld.BUILDINGS.size():
		var at := o + Vector2i(1 + (i % 7) * 5, 25 + (i / 7) * 5)
		w._place_building(InnerWorld.BUILDINGS[i].id, at, true)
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
	var kin_grounds: Array[String] = []
	var plain: Array[String] = []
	for g in InnerWorld.GROUNDS:
		if g.id in ["garden", "path"]:
			continue
		(kin_grounds if g.kin != &"" else plain).append(g.id)
	for i in rng.randi_range(PATCHES.x, PATCHES.y):
		var pool: Array[String] = kin_grounds if rng.randf() < 0.8 else plain
		var ground: String = pool[rng.randi() % pool.size()]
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
		if b.id != "heart" and rng.randf() > BUILDING_CHANCE:
			continue
		for i in TRIES:
			var land := _land_squares(w)
			var at: Vector2i = land[rng.randi() % land.size()]
			if w._fits_building(b.id, at):
				w._place_building(b.id, at, true)
				break


static func _arrays(w: InnerWorld, rng: RandomNumberGenerator) -> void:
	var made := 0
	var want := rng.randi_range(ARRAYS.x, ARRAYS.y)
	for i in want * TRIES:
		if made >= want:
			break
		var land := _land_squares(w)
		var at: Vector2i = land[rng.randi() % land.size()]
		var r := Rect2i(at, Vector2i(rng.randi_range(InnerWorld.ARRAY_MIN, 6), rng.randi_range(InnerWorld.ARRAY_MIN, 6)))
		if w._array_fault(r) == "":
			w._lay_array(InnerWorld.ZONES[rng.randi() % InnerWorld.ZONES.size()].id, r, true)
			made += 1


static func _homes(w: InnerWorld, rng: RandomNumberGenerator) -> void:
	var species := NxContent.species_ids()
	for i in HOMES * TRIES:
		if w._homes.size() >= HOMES:
			break
		var land := _land_squares(w)
		var squares: Array[Vector2i] = w._home_from(land[rng.randi() % land.size()])
		if squares.is_empty():
			continue
		var h := {squares = squares, monsters = []}
		w._homes.append(h)
		var kin := w._home_kin(h)
		for k in w._room_of(h):
			var fitting := species.filter(func(id: StringName) -> bool: return NxContent.species(id).kin == kin)
			var pool: Array = fitting if not fitting.is_empty() and rng.randf() < 0.7 else species
			w._add_monster(h, InnerGrowth.fresh(pool[rng.randi() % pool.size()], rng, rng.randi_range(0, NxBuild.tamer_max_rank())))
		if rng.randf() < 0.5:
			var kin_id: String = String(kin) if kin != &"" else InnerWorld.LANDMARKS[rng.randi() % InnerWorld.LANDMARKS.size()].id
			for s in squares:
				if w._landmark_ok(s):
					w._lay_landmark(kin_id, s, true)
					break
