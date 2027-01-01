class_name InnerFengShui
extends RefCounted
## The feng shui of the inner world (docs/inner_world/inner_world.md §3): makes of the things that stand in it a board of
## the qi garden (`QiGardenRules`, `QiVeinRules`), where veins run and every home and building has three wishes: the vein
## of its Element, one thing more it likes and one it does not. Every number is a draft.
## The squares are half as large as those of the prototype, where a home is one square, so strengths are twice as high.

const HEART := 12
const SPRING := 10
## What a find adds to the strength of a source.
const MORE := 2
const STRONG := 8
const GENTLE := 4
## How often a find is of a kind, against the others.
const FINDS := {"spring": 1, "strength": 2, "piece": 4, "relic": 3}


## The wishes of a new home or building `def`; those of a building name its Element. The first home is alone.
static func roll(def: Dictionary, rng: RandomNumberGenerator, first := false) -> Array:
	var wishes := QiGardenRules.draw_wishes(rng)
	while first and wishes[1].kind in ["home", "foreign"]:
		wishes = QiGardenRules.draw_wishes(rng)
	if def.id != "home":
		wishes[0].id = def.get("element", QiVeinRules.ELEMENTS[rng.randi() % QiVeinRules.ELEMENTS.size()].to_lower())
	return wishes


## The Element a thing wants beside it, as an index of `QiVeinRules.ELEMENTS`: that of a building, or of who lives in a
## home; for one of the Void the plain vein (NONE), NOBODY for an empty home.
static func element_of(thing: Dictionary) -> int:
	if thing.id != "home":
		return element_index(thing.wishes[0].id)
	if thing.own.is_empty():
		return QiVeinRules.NOBODY
	return element_index(String(NxContent.species(thing.own.species).element).trim_prefix("elem_"))


static func element_index(id: String) -> int:
	return QiVeinRules.ELEMENTS.find(id.capitalize())


## The square a vein leaves from: that of a spring, of the Heart the middle of the side it is turned to.
static func mouth(thing: Dictionary) -> Vector2i:
	return thing.at if thing.id == "spring" else thing.at + Vector2i.ONE + QiVeinRules.DIRS[thing.turn]


## How everything stands with these `things` of `InnerWorld` on the squares `land`: {board, pieces, vein, stand: for each
## that has wishes {thing, home (on the board), state (`QiGardenRules.home_state`)}}.
static func look(things: Array, land: Array) -> Dictionary:
	var board := {sources = {}, open = {}, homes = [], things = {}, strong = STRONG, gentle = GENTLE}
	var pieces := {}
	var stand: Array[Dictionary] = []
	for c: Vector2i in land:
		board.open[c] = true
	for t: Dictionary in things:
		if t.id == "piece":
			pieces[t.at] = {kind = t.kind, turn = t.turn}
			continue
		var size: Vector2i = InnerWorld.def_of(t.id).size
		for y in size.y:
			for x in size.x:
				board.open.erase(t.at + Vector2i(x, y))
		if t.has("turn"):
			board.sources[mouth(t)] = {turn = t.turn, strength = t.strength, element = t.get("element", QiVeinRules.NONE)}
		elif QiGardenRules.THINGS.has(t.id):
			board.things[t.at] = t.id
		elif not t.wishes.is_empty():
			var home := {at = t.at, size = size, element = element_of(t), wishes = t.wishes}
			if t.id != "home":
				home.building = true
			board.homes.append(home)
			stand.append({thing = t, home = home})
	var vein := QiVeinRules.flow(board, pieces)
	for s in stand:
		s.state = QiGardenRules.home_state(board, pieces, vein, s.home)
		if s.home.element == QiVeinRules.NOBODY:
			s.state.mood = 0
	return {board = board, pieces = pieces, vein = vein, stand = stand}


## The wishes of a thing not laid yet, a line each.
static func wishes_text(thing: Dictionary) -> String:
	var home := {element = element_of(thing)}
	if thing.id != "home":
		home.building = true
	return "\n".join(thing.wishes.map(func(w: Dictionary) -> String:
		return ("+ " if w.good else "− ") + QiGardenRules.wish_words({strong = STRONG, gentle = GENTLE}, home, w)))


## Three different things the overworld might give, one of which is taken: {kind, n} or {kind, id}.
static func finds(rng: RandomNumberGenerator) -> Array:
	var out := []
	while out.size() < 3:
		var kind: String = FINDS.keys()[rng.rand_weighted(FINDS.values())]
		var find := {kind = kind}
		match kind:
			"spring": find.n = rng.randi() % QiVeinRules.ELEMENTS.size()
			"piece": find.n = [QiVeinRules.BEND, QiVeinRules.FORK, QiVeinRules.LANTERN + rng.randi() % 8, QiVeinRules.LANTERN + rng.randi() % 8][rng.randi() % 4]
			"relic": find.id = QiGardenRules.THINGS.keys()[rng.randi() % QiGardenRules.THINGS.size()]
		if not out.has(find):
			out.append(find)
	return out


static func find_text(find: Dictionary) -> String:
	match find.kind:
		"spring": return "A spring of %s\nstrength %d" % [QiVeinRules.ELEMENTS[find.n], SPRING]
		"strength": return "+%d strength\nfor the Heart or a spring" % MORE
		"piece": return "%s\nfor the vein" % QiVeinRules.kind_name(find.n)
	return "%s\n%s" % [QiGardenRules.THINGS[find.id], QiGardenRules.THING_WORD]
