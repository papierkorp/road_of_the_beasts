extends GdUnitTestSuite
## The wishes of the qi garden, a trial puzzle (`QiGardenRules`).

const FIRE := 0
const WATER := 1


func _home(at: Vector2i, element: int, like: String, dislike: String, id := "") -> Dictionary:
	return {at = at, element = element, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = like, id = id},
			{good = false, kind = dislike, id = ""}]}


func _board(homes: Array, things := {}) -> Dictionary:
	return {heart = Vector2i(0, 4), turn = 0, strength = 8, rocks = [], homes = homes, things = things}


func _state(board: Dictionary, pieces: Dictionary, i := 0) -> Dictionary:
	return QiGardenRules.home_state(board, pieces, QiGardenRules.flow(board, pieces), board.homes[i])


func test_harmony_is_the_likes_met_less_the_dislikes_met() -> void:
	var pieces := {Vector2i(1, 4): {kind = QiVeinRules.LANTERN + FIRE, turn = 0}}
	var home := _home(Vector2i(3, 3), FIRE, "strong", "home")
	assert_int(_state(_board([home]), pieces).harmony).is_equal(2)
	assert_int(_state(_board([home]), {}).harmony).is_equal(1)
	assert_int(_state(_board([home, _home(Vector2i(3, 2), FIRE, "strong", "home")]), pieces).harmony).is_equal(1)
	assert_int(_state(_board([_home(Vector2i(7, 3), FIRE, "gentle", "strong")]), pieces).mood).is_equal(1)
	assert_int(_state(_board([_home(Vector2i(2, 3), FIRE, "foreign", "piece")]), pieces).mood).is_equal(0)


func test_a_vein_head_on_and_the_opposite_beside_it_do_harm() -> void:
	var pieces := {Vector2i(1, 4): {kind = QiVeinRules.LANTERN + FIRE, turn = 0}}
	assert_int(_state(_board([_home(Vector2i(4, 4), WATER, "home", "piece")]), pieces).harmony).is_equal(-2)


func test_a_thing_stops_the_vein_and_meets_a_wish() -> void:
	var board := _board([_home(Vector2i(5, 3), WATER, "thing", "gentle", "jar")], {Vector2i(5, 4): "jar"})
	assert_int(QiGardenRules.flow(board, {}).cells.size()).is_equal(4)
	assert_bool(_state(board, {}).met[1]).is_true()


func test_wishes_never_contradict_each_other() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for i in 200:
		var wishes := QiGardenRules.draw_wishes(rng)
		assert_array(wishes.map(func(w: Dictionary) -> bool: return w.good)).is_equal([true, true, false])
		assert_str(wishes[1].kind).is_not_equal(wishes[2].kind)
		assert_bool(wishes[1].kind in ["strong", "gentle"] and wishes[2].kind in ["strong", "gentle"]).is_false()


func test_a_solution_of_the_last_puzzle_holds() -> void:
	var board: Dictionary = QiGardenRules.PUZZLES[-1].duplicate(true)
	var places := [Vector2i(10, 6), Vector2i(8, 6), Vector2i(10, 4), Vector2i(9, 4), Vector2i(5, 4)]
	for i in places.size():
		board.homes[i].at = places[i]
	board.things = {Vector2i(9, 3): "incense", Vector2i(10, 3): "bamboo", Vector2i(9, 6): "jar"}
	var pieces := {Vector2i(5, 5): {kind = QiVeinRules.LANTERN + 3, turn = 0}, Vector2i(10, 5): {kind = QiVeinRules.LANTERN + 2, turn = 0},
			Vector2i(9, 5): {kind = QiVeinRules.LANTERN + 5, turn = 0}}
	assert_array(QiGardenRules.count(board, pieces, QiGardenRules.flow(board, pieces)).homes).is_equal([5, 0, 0])
