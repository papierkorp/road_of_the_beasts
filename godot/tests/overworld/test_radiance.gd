extends GdUnitTestSuite
## The rules of radiance, a trial puzzle (`RadianceRules`).

const FIRE := 0
const WATER := 1
const WOOD := 2
## The one solution of each set puzzle.
const SOLUTIONS: Array[Dictionary] = [
	{Vector2i(5, 4): 0},
	{Vector2i(1, 4): 0, Vector2i(2, 0): 1},
	{Vector2i(2, 2): 4, Vector2i(6, 1): 5},
	{Vector2i(4, 5): 2, Vector2i(8, 5): 2, Vector2i(7, 5): 3},
	{Vector2i(8, 3): 6, Vector2i(5, 5): 7, Vector2i(7, 2): 0, Vector2i(10, 0): 1},
	{Vector2i(6, 3): 5, Vector2i(5, 4): 5, Vector2i(8, 3): 4, Vector2i(7, 7): 4, Vector2i(8, 5): 2, Vector2i(10, 7): 3},
]


func test_a_thing_reaches_two_steps_and_stays_on_the_board() -> void:
	assert_int(RadianceRules.squares(Vector2i(5, 4)).size()).is_equal(13)
	assert_int(RadianceRules.squares(Vector2i(0, 0)).size()).is_equal(6)
	assert_bool(RadianceRules.reaches(Vector2i(5, 4), Vector2i(6, 5))).is_true()
	assert_bool(RadianceRules.reaches(Vector2i(5, 4), Vector2i(7, 5))).is_false()


func test_a_home_adds_up_its_own_element_and_the_opposite() -> void:
	var home := {at = Vector2i(5, 4), element = FIRE}
	var things := {Vector2i(5, 3): FIRE, Vector2i(5, 6): WATER, Vector2i(4, 4): WOOD, Vector2i(9, 4): WATER}
	assert_int(RadianceRules.total(home, things)).is_equal(0)
	assert_int(RadianceRules.reasons(home, things).size()).is_equal(2)
	things[Vector2i(6, 4)] = FIRE
	assert_int(RadianceRules.total(home, things)).is_equal(1)
	var board := {rocks = [], homes = [home, {at = Vector2i(7, 4), element = WATER}, {at = Vector2i(0, 0), element = WOOD}]}
	assert_array(RadianceRules.count(board, things)).is_equal([1, 2, 0])


func test_every_set_puzzle_is_solved_by_its_solution_with_its_stock() -> void:
	for i in RadianceRules.PUZZLES.size():
		var board: Dictionary = RadianceRules.PUZZLES[i]
		var things: Dictionary = SOLUTIONS[i]
		for at: Vector2i in things:
			assert_bool(RadianceRules.is_free(board, {}, at)).is_true()
		for element: int in board.stock:
			assert_int(things.values().count(element)).is_equal(board.stock[element])
		assert_array(RadianceRules.count(board, things)).is_equal([board.homes.size(), 0, 0])


func test_homes_of_the_free_board_have_to_share_things() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var board := RadianceRules.free_board(rng)
	for i in 9:
		RadianceRules.add_home(board, {}, rng)
	assert_int(board.homes.size()).is_equal(10)
	for element: int in board.stock:
		var alike: int = board.homes.filter(func(h: Dictionary) -> bool: return h.element == element).size()
		assert_int(board.stock[element]).is_equal(ceili(alike / 3.0))
