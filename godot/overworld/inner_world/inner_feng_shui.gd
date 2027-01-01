class_name InnerFengShui
extends RefCounted
## The feng shui of the inner world (docs/inner_world/inner_world.md §3): makes of the things that stand in it a board of
## the qi garden (`QiGardenRules`, `QiVeinRules`), where veins run, arrays take the Element of the vein in them and every
## home and building has three wishes. Every number is a draft.
## The squares are half as large as those of the prototype, where a home is one square, so strengths are twice as high.

const HEART := 12
const SPRING := 10
## What a find adds to the strength of a source.
const MORE := 2
const STRONG := 8
const GENTLE := 4
## How often a find is of a kind, against the others.
const FINDS := {"spring": 1, "strength": 2, "piece": 4, "relic": 3, "array": 1}


## The wishes of a new home or building `def`; those of a building name its Element.
static func roll(def: Dictionary, rng: RandomNumberGenerator) -> Array:
	if def.id == "home":
		return QiGardenRules.draw_home(rng)
	var wishes := QiGardenRules.draw_wishes(rng)
	wishes[0].id = def.get("element", QiVeinRules.ELEMENTS[rng.randi() % QiVeinRules.ELEMENTS.size()].to_lower())
	return wishes


## The wishes of a thing as they are now: a home likes the thing of the Kin that lives in it, one of the Void the thing
## drawn. Is that the one it was drawn to dislike, it dislikes the next one instead.
static func wishes_of(thing: Dictionary) -> Array:
	if thing.id != "home":
		return thing.wishes
	var out: Array = thing.wishes.duplicate(true)
	var all := QiGardenRules.THINGS.keys()
	if thing.own.is_empty():
		out[1].id = ""
	elif all.has(String(NxContent.species(thing.own.species).kin)):
		out[1].id = String(NxContent.species(thing.own.species).kin)
	if out[2].id != "" and out[2].id == out[1].id:
		out[2].id = all[(all.find(out[2].id) + 1) % all.size()]
	return out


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


## The Element of an array over `area`: that of the strongest vein with an Element in it; NONE where there is none, or
## where two Elements are just as strong.
static func array_element(area: Rect2i, vein: Dictionary) -> int:
	var most := {}                                       # Element → its greatest strength there
	for at: Vector2i in vein.cells:
		var cell: Dictionary = vein.cells[at]
		if area.has_point(at) and cell.element >= 0:
			most[cell.element] = maxi(most.get(cell.element, 0), cell.strength)
	var best: int = most.values().max() if not most.is_empty() else 0
	return most.find_key(best) if most.values().count(best) == 1 else QiVeinRules.NONE


## How everything stands with these `things` of `InnerWorld` on the squares `land`: {board, pieces, vein, relics: the
## things of the Kins [{id, at}], arrays: [{area, element}], stand: for each that has wishes {thing, home (on the board),
## state (`QiGardenRules.home_state`)}}.
static func look(things: Array, land: Array) -> Dictionary:
	var board := {sources = {}, open = {}, homes = [], things = {}, strong = STRONG, gentle = GENTLE}
	var pieces := {}
	var stand: Array[Dictionary] = []
	var relics: Array[Dictionary] = []
	var arrays: Array[Dictionary] = []
	for c: Vector2i in land:
		board.open[c] = true
	for t: Dictionary in things:
		if t.id == "piece":
			pieces[t.at] = {kind = t.kind, turn = t.turn}
			continue
		var size: Vector2i = InnerWorld.def_of(t.id).size
		if t.id == "array":
			arrays.append({area = Rect2i(t.at, size)})
			continue
		for y in size.y:
			for x in size.x:
				board.open.erase(t.at + Vector2i(x, y))
		if t.has("turn"):
			board.sources[mouth(t)] = {turn = t.turn, strength = t.strength, element = t.get("element", QiVeinRules.NONE)}
		elif QiGardenRules.THINGS.has(t.id):
			relics.append({id = t.id, at = t.at})
			for y in size.y:
				for x in size.x:
					board.things[t.at + Vector2i(x, y)] = t.id
		elif not t.wishes.is_empty():
			var home := {at = t.at, size = size, element = element_of(t), wishes = wishes_of(t), under = QiVeinRules.NONE}
			if t.id != "home":
				home.building = true
			board.homes.append(home)
			stand.append({thing = t, home = home})
	var vein := QiVeinRules.flow(board, pieces)
	for a in arrays:
		a.element = array_element(a.area, vein)
	for s in stand:
		for a in arrays:                                 # with all its squares; no two arrays overlap
			if a.area.encloses(QiVeinRules.rect_of(s.home)):
				s.home.under = a.element
		s.state = QiGardenRules.home_state(board, pieces, vein, s.home)
		if s.home.element == QiVeinRules.NOBODY:
			s.state.mood = 0
	return {board = board, pieces = pieces, vein = vein, relics = relics, arrays = arrays, stand = stand}


## The wishes of a thing not laid yet, a line each.
static func wishes_text(thing: Dictionary) -> String:
	var home := {element = element_of(thing)}
	if thing.id != "home":
		home.building = true
	return "\n".join(wishes_of(thing).map(func(w: Dictionary) -> String:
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
		"array": return "Array\n%d × %d squares" % [InnerWorld.def_of("array").size.x, InnerWorld.def_of("array").size.y]
	return "%s\n%s" % [QiGardenRules.THINGS[find.id], QiGardenRules.THING_WORD]
