extends GdUnitTestSuite
## Homes, moving, the Lotus Pool and the question before a bond breaks (docs/inner_world/inner_world.md §5), in the scene
## itself, on a bare land. A seed is set, so that the player's own world is neither read nor kept.

const A := Rect2i(0, 0, 4, 2)
const B := Rect2i(0, 6, 4, 2)

var _w: InnerWorld


func before_test() -> void:
	InnerWorld.random_seed = InnerWorldGenerator.SHOWCASE
	_w = load("res://overworld/inner_world/inner_world.tscn").instantiate()
	add_child(_w)
	var grounds := {}
	for y in 12:
		for x in 16:
			var c := Vector2i(x, y)
			grounds[c] = "forest" if A.has_point(c) or B.has_point(c) else "garden"
	_w._lay_state({grounds = grounds, buildings = [{id = "heart", at = Vector2i(12, 8)}]})
	_w._walker.pos = Walker.feet_of(Vector2i(15, 0))
	for home: Rect2i in [A, B]:
		_w._lay_home(home.position, true)
	_w._kept = _w._state()


func after_test() -> void:
	remove_child(_w)
	_w.free()
	InnerWorld.random_seed = 0


## An Immortal of Kin Beast in home `i`.
func _live(i: int) -> Dictionary:
	var g := {species = &"emberfang", talent = 1, nature = &"nature_brawler", specials = ["sp_bedrock"], rank = 15, nodes = {}, bonds = {}, carried = []}
	_w._add_monster(_w._homes[i], g)
	return g


func _learn(g: Dictionary, branch: String) -> void:
	var n: Dictionary = Growth.nodes(g, branch).filter(func(x: Dictionary) -> bool: return not g.nodes.has(x.id) and String(x.needs) == "")[0]
	Growth.learn(g, branch, n, _w._fits_for(g))
	assert_bool(g.nodes.has(n.id)).is_true()
	_w._save()


func _questions() -> Array:
	return _w.get_children().filter(func(c: Node) -> bool: return c is ConfirmationDialog and not c.is_queued_for_deletion())


func _building(id: String) -> Dictionary:
	return _w._buildings.filter(func(b: Dictionary) -> bool: return b.id == id)[0]


func _move(thing: Dictionary, to: Vector2i) -> void:
	_w._take_up(thing)
	_w._set_down(to)


func test_a_monster_moves_to_a_home_that_fits_as_well_and_keeps_what_it_learned() -> void:
	var g := _live(0)
	_learn(g, "kin")
	_w._choosing = 1
	_w._species_chosen(InnerWorld.FROM_HOME)
	assert_int(_w._home_of(g)).is_equal(1)
	assert_array(_questions()).is_empty()
	assert_int(g.nodes.size()).is_equal(1)
	var other := _live(0)                                                # a home for one: the two change places
	_w._choosing = 0
	_w._species_chosen(InnerWorld.FROM_HOME)
	assert_array([_w._home_of(g), _w._home_of(other), _w._pasture.size()]).is_equal([0, 1, 0])


func test_a_move_to_where_it_does_not_fit_is_asked_about_and_can_be_undone() -> void:
	var g := _live(0)
	_learn(g, "kin")
	_w._send_away(_w._homes[0], 0)
	_w._save()
	assert_int(_questions().size()).is_equal(1)
	_w._card.open(g)
	_questions()[0].canceled.emit()
	assert_bool(_w._card.visible).is_false()                             # it showed one who is no more
	var back: Dictionary = _w._homes[0].monsters[0].own
	assert_int(back.nodes.size()).is_equal(1)
	_w._send_away(_w._homes[0], 0)
	_w._save()
	_questions()[-1].confirmed.emit()
	assert_bool(back.nodes.is_empty()).is_true()


func test_a_training_ground_moves_and_only_away_from_the_home_the_bond_breaks() -> void:
	_w._place_building("training_ground", Vector2i(4, 0), true)
	var wishes: Array = _building("training_ground").wishes
	var g := _live(0)
	_learn(g, "stats")
	_move(_building("training_ground"), Vector2i(0, 2))
	assert_that(_building("training_ground").at).is_equal(Vector2i(0, 2))
	assert_array(_building("training_ground").wishes).is_equal(wishes)
	assert_array(_questions()).is_empty()
	_move(_building("training_ground"), Vector2i(1, 2))                  # onto squares of its own
	assert_that(_building("training_ground").at).is_equal(Vector2i(1, 2))
	_move(_building("training_ground"), Vector2i(0, 0))                  # a home stands there
	assert_that(_building("training_ground").at).is_equal(Vector2i(1, 2))
	assert_array(_questions()).is_empty()
	_move(_building("training_ground"), Vector2i(8, 3))
	assert_int(_questions().size()).is_equal(1)


func test_a_landmark_moves_within_its_home() -> void:
	_w._lay_landmark("kin_beast", Vector2i(0, 0), true)
	var g := _live(0)
	_learn(g, "kin")
	assert_array(g.bonds.kin).is_equal(["ground", "landmark"])
	_move(_w._landmarks[0], Vector2i(1, 0))
	assert_array([_w._landmarks.size(), _w._landmarks[0].at, _questions().size()]).is_equal([1, Vector2i(1, 0), 0])


func test_a_home_is_made_larger_with_its_monster_in_it() -> void:
	var g := _live(0)
	_learn(g, "kin")
	assert_int(_w._larger(_w._homes[0]).size()).is_equal(8)
	for x in 4:
		_w._ground_layer.set_cell(Vector2i(x, 2), 0, _w._ground_layer.get_cell_atlas_coords(Vector2i(0, 0)))
	assert_array(_w._fits_for(g).own).is_equal(["home"])
	_w._choosing = 0
	_w._species_chosen(InnerWorld.LARGER)
	assert_int(_w._homes[0].squares.size()).is_equal(12)
	assert_array(_w._fits_for(g).own).is_equal(["home", "room"])
	assert_array(_questions()).is_empty()


func test_a_lotus_pool_serves_one_monster_and_goes_on_serving_it_when_moved() -> void:
	_w._place_building("lotus_pool", Vector2i(4, 0), true)
	var g := _live(0)
	_learn(g, "special")
	assert_that(g.pool).is_equal(Vector2i(4, 0))
	_move(_building("lotus_pool"), Vector2i(0, 2))
	assert_array(_questions()).is_empty()
	assert_that(g.pool).is_equal(Vector2i(0, 2))
	_move(_building("lotus_pool"), Vector2i(0, 4))                       # beside the other home, and no more beside this
	assert_int(_questions().size()).is_equal(1)


func test_a_pool_that_serves_somebody_opens_nothing_for_another() -> void:
	_w._place_building("lotus_pool", Vector2i(0, 4), true)
	var g := _live(1)
	_learn(g, "special")
	_w._homes[1].squares.append_array([Vector2i(4, 6), Vector2i(5, 6), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 6), Vector2i(6, 7), Vector2i(7, 6), Vector2i(7, 7)])
	var other := _live(1)
	assert_array([_w._fits_for(g).special.has("touch"), _w._fits_for(other).special]).is_equal([true, []])


func test_a_world_laid_anew_keeps_homes_monsters_and_their_bonds() -> void:
	var g := _live(0)
	Growth.learn(g, "kin", Growth.nodes(g, "kin")[-1], _w._fits_for(g))      # a mastery, free
	_w._save()
	_w._lay_state(_w._kept)
	var again: Dictionary = _w._homes[0].monsters[0].own
	assert_that(again.nodes).is_equal(g.nodes)
	assert_that(again.bonds).is_equal({kin = ["ground"]})
	assert_array(_w._broken()).is_empty()
	_w._send_away(_w._homes[0], 0)
	assert_int(_w._broken().size()).is_equal(1)


func test_the_heart_opens_everything_for_one_on_the_pasture() -> void:
	var g := _live(0)
	_w._send_away(_w._homes[0], 0)
	assert_bool(Growth.closed("own", _w._fits_for(g))).is_true()
	g.heart = true
	for branch in Growth.BRANCHES:
		assert_bool(Growth.helped(branch, _w._fits_for(g))).is_true()
