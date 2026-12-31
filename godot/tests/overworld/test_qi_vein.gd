extends GdUnitTestSuite
## The rules of the qi vein, a trial puzzle (`QiVeinRules`).

const FIRE := 0
const WATER := 1


func _board(homes: Array = [], strength := 8) -> Dictionary:
	return {heart = Vector2i(0, 4), turn = 0, strength = strength, rocks = [], homes = homes}


func _piece(kind: int, turn := 0) -> Dictionary:
	return {kind = kind, turn = turn}


func test_the_vein_runs_straight_until_its_strength_is_used_up() -> void:
	var cells: Dictionary = QiVeinRules.flow(_board(), {}).cells
	assert_int(cells.size()).is_equal(8)
	assert_int(cells[Vector2i(1, 4)].strength).is_equal(8)
	assert_int(cells[Vector2i(8, 4)].strength).is_equal(1)


func test_a_fork_halves_and_a_bend_turns() -> void:
	var cells: Dictionary = QiVeinRules.flow(_board(), {Vector2i(2, 4): _piece(QiVeinRules.FORK, 3),
			Vector2i(2, 3): _piece(QiVeinRules.BEND, 0)}).cells
	assert_int(cells[Vector2i(3, 4)].strength).is_equal(3)
	assert_int(cells[Vector2i(2, 3)].strength).is_equal(3)
	assert_int(cells[Vector2i(3, 3)].strength).is_equal(2)
	assert_bool(cells.has(Vector2i(2, 2))).is_false()


func test_a_home_likes_its_element_beside_it_and_suffers_a_vein_head_on() -> void:
	var beside := {at = Vector2i(4, 3), element = FIRE}
	var ahead := {at = Vector2i(5, 4), element = FIRE}
	var opposite := {at = Vector2i(3, 5), element = WATER}
	var far := {at = Vector2i(9, 0), element = FIRE}
	var board := _board([beside, ahead, opposite, far])
	var vein := QiVeinRules.flow(board, {Vector2i(2, 4): _piece(QiVeinRules.LANTERN + FIRE)})
	assert_int(QiVeinRules.home_state(beside, vein).mood).is_equal(1)
	assert_int(QiVeinRules.home_state(ahead, vein).mood).is_equal(0)            # its own Element, but head-on
	assert_int(QiVeinRules.home_state(opposite, vein).mood).is_equal(-1)
	assert_int(QiVeinRules.home_state(far, vein).mood).is_equal(0)
	assert_array(QiVeinRules.count(board, vein)).is_equal([1, 2, 1])


## The arm that goes up and round (longer) comes down into the one that ran straight on.
func _round(more: Dictionary) -> Dictionary:
	var pieces := {Vector2i(2, 4): _piece(QiVeinRules.FORK, 3), Vector2i(2, 3): _piece(QiVeinRules.BEND, 0),
			Vector2i(4, 3): _piece(QiVeinRules.BEND, 1)}
	pieces.merge(more)
	return QiVeinRules.flow(_board([], 12), pieces).cells


func test_veins_that_meet_join_and_opposites_put_each_other_out() -> void:
	var joined: Dictionary = _round({Vector2i(3, 3): _piece(QiVeinRules.LANTERN + FIRE)})[Vector2i(4, 4)]
	assert_int(joined.strength).is_equal(4 + 2)
	assert_int(joined.element).is_equal(FIRE)
	assert_array(joined.outs).is_equal([Vector2i.RIGHT])
	var out := _round({Vector2i(3, 3): _piece(QiVeinRules.LANTERN + FIRE), Vector2i(3, 4): _piece(QiVeinRules.LANTERN + WATER)})
	assert_bool(out[Vector2i(4, 4)].quenched).is_true()
	assert_bool(out.has(Vector2i(5, 4))).is_false()


func test_a_vein_cannot_feed_itself() -> void:
	var ring := {Vector2i(3, 4): _piece(QiVeinRules.BEND, 3), Vector2i(3, 3): _piece(QiVeinRules.BEND, 2),
			Vector2i(2, 3): _piece(QiVeinRules.BEND, 1)}
	var cells: Dictionary = QiVeinRules.flow(_board([], 12), ring).cells
	assert_int(cells[Vector2i(2, 4)].strength).is_equal(11)
	assert_int(cells.size()).is_equal(5)


func test_one_solution_of_the_last_puzzle_holds() -> void:
	var board: Dictionary = QiVeinRules.PUZZLES[-1]
	assert_array(QiVeinRules.count(board, QiVeinRules.flow(board, {}))).is_not_equal([4, 0, 0])
	var pieces := {Vector2i(5, 6): _piece(QiVeinRules.FORK, 1), Vector2i(5, 7): _piece(QiVeinRules.BEND, 2),
			Vector2i(4, 7): _piece(QiVeinRules.LANTERN + 2), Vector2i(3, 7): _piece(QiVeinRules.BEND, 3),
			Vector2i(6, 6): _piece(QiVeinRules.LANTERN + WATER)}
	assert_array(QiVeinRules.count(board, QiVeinRules.flow(board, pieces))).is_equal([4, 0, 0])
