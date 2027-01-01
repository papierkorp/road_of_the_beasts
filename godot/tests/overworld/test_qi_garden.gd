extends GdUnitTestSuite
## The wishes of homes and buildings (`QiGardenRules`).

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
	var board := _board([_home(Vector2i(5, 3), WATER, "thing", "gentle", "kin_stone")], {Vector2i(5, 4): "kin_stone"})
	assert_int(QiGardenRules.flow(board, {}).cells.size()).is_equal(4)
	assert_bool(_state(board, {}).met[1]).is_true()


func test_wishes_never_contradict_each_other() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for i in 200:
		var wishes := QiGardenRules.draw_wishes(rng)
		assert_array(wishes.map(func(w: Dictionary) -> bool: return w.good)).is_equal([true, true, false])
		assert_str(wishes[1].kind + wishes[1].id).is_not_equal(wishes[2].kind + wishes[2].id)
		assert_bool(wishes[1].kind in ["strong", "gentle"] and wishes[2].kind in ["strong", "gentle"]).is_false()


func test_the_element_of_the_array_counts_as_a_vein_beside_the_home() -> void:
	for row: Array in [[FIRE, FIRE, [true, false], 1], [WATER, FIRE, [false, true], 0], [FIRE, QiVeinRules.NONE, [false, false], 0],
			[2, FIRE, [false, true], 1]]:
		var home := _home(Vector2i(8, 0), row[0], "foreign", "piece")
		home.under = row[1]
		var state := _state(_board([home]), {})
		assert_array([state.met.slice(0, 2), state.harmony]).is_equal([row[2], row[3]])
