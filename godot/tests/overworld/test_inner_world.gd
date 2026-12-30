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
	var g := {species = &"emberfang", talent = 1, specials = ["sp_bedrock"], rank = 19, nodes = {}, bonds = {}, carried = []}
	_w._add_monster(_w._homes[i], g)
	return g


func _learn(g: Dictionary, branch: String) -> void:
	_w._broken()                                                         # what a pool gives is there once the world is looked at
	var n: Dictionary = Growth.nodes(g, branch).filter(func(x: Dictionary) -> bool: return not g.nodes.has(x.id) and String(x.needs) == "")[-1 if branch == "special" else 0]
	Growth.learn(g, branch, n, _w._fits_for(g))
	assert_bool(g.nodes.has(n.id)).is_true()
	_w._save()


## A zone of Water over `r`, its corners outside the land, where no anchor stands in the way.
func _water(r: Rect2i) -> void:
	var sky := Node2D.new()
	_w.add_child(sky)
	_w._arrays.append({zone = "water", grade = 1, rect = r, nodes = [], sky = sky})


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


func test_a_training_ground_moves_without_breaking_a_bond() -> void:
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
	assert_array(_questions()).is_empty()                                # the stats need a home and no more
	assert_int(g.nodes.size()).is_equal(1)


func test_a_landmark_moves_within_its_home() -> void:
	_w._lay_landmark("kin_beast", Vector2i(0, 0), true)
	var g := _live(0)
	_learn(g, "kin")
	assert_array(g.bonds.kin).is_equal(["ground"])
	assert_array(_w._fits_for(g).kin).is_equal(["ground", "landmark"])      # the landmark is for a second build
	_move(_w._landmarks[0], Vector2i(1, 0))
	assert_array([_w._landmarks.size(), _w._landmarks[0].at, _questions().size()]).is_equal([1, Vector2i(1, 0), 0])


func test_a_home_is_made_larger_with_its_monster_in_it() -> void:
	var g := _live(0)
	_learn(g, "kin")
	assert_int(_w._larger(_w._homes[0]).size()).is_equal(8)
	for x in 4:
		_w._ground_layer.set_cell(Vector2i(x, 2), 0, _w._ground_layer.get_cell_atlas_coords(Vector2i(0, 0)))
	_w._choosing = 0
	_w._species_chosen(InnerWorld.LARGER)
	assert_int(_w._homes[0].squares.size()).is_equal(12)
	assert_array(_questions()).is_empty()


func test_a_lotus_pool_serves_one_monster_and_goes_on_serving_it_when_moved() -> void:
	_water(Rect2i(-1, -1, 10, 8))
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
	_water(Rect2i(-1, -1, 10, 8))
	_w._place_building("lotus_pool", Vector2i(0, 4), true)
	var g := _live(1)
	_learn(g, "special")
	_w._homes[1].squares.append_array([Vector2i(4, 6), Vector2i(5, 6), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 6), Vector2i(6, 7), Vector2i(7, 6), Vector2i(7, 7)])
	var other := _live(1)
	assert_array([_w._fits_for(g).special, _w._fits_for(other).special]).is_equal([[&"elem_water"], []])


func test_a_world_laid_anew_keeps_homes_monsters_and_their_bonds() -> void:
	var g := _live(0)
	Growth.learn(g, "kin", Growth.nodes(g, "kin")[-1], _w._fits_for(g))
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
		assert_bool(Growth.closed(branch, _w._fits_for(g))).is_false()
	assert_int(_w._fits_for(g).harmony).is_equal(Growth.HARMONY_MOST)


## The buildings wish for the ground of the home here, so that both have good feng shui beside it.
func test_two_harmonious_buildings_give_a_flex_slot_and_training_bonus() -> void:
	_w._place_building("training_ground", Vector2i(4, 0), true)
	_w._place_building("lotus_pool", Vector2i(0, 2), true)
	var g := _live(0)
	for b: Dictionary in [_building("training_ground"), _building("lotus_pool")]:
		b.wishes = [{good = true, kind = "ground", id = "forest"}]
	assert_array([_w._harmonic(_building("training_ground")), _w._fits_for(g).harmony]).is_equal([true, 1])
	assert_int(_w._fits_for(_live(1)).harmony).is_equal(0)               # it touches neither
	g.rank = 2
	_w._broken()
	assert_bool(_w._fits_for(g).training_bonus).is_true()
	assert_int(Growth.active_limit(g)).is_equal(4)
	_learn(g, "own")
	_learn(g, "kin")                                                     # two Minor choices
	assert_int(Growth.left(g, _w._fits_for(g))).is_equal(0)
	_move(_building("lotus_pool"), Vector2i(9, 4))
	assert_array(_questions()).is_empty()
	assert_array([g.nodes.size(), Growth.active(g).size()]).is_equal([2, 2])
	assert_int(Growth.active_limit(g)).is_equal(3)
	_move(_building("lotus_pool"), Vector2i(0, 2))
	assert_int(Growth.active(g).size()).is_equal(2)


func test_pagoda_hatch_uses_neighbour_and_keeps_parents() -> void:
	var h: Dictionary = _w._homes[0]
	h.squares.append_array([Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3)])
	_live(0)
	_live(0)
	assert_bool(_w._hatch_options(h).is_empty()).is_true()
	_w._place_building("pagoda", Vector2i(4, 0), true)
	_w._place_building("dummy", Vector2i(6, 0), true)
	_building("pagoda").wishes = [{good = true, kind = "ground", id = "forest"}]
	assert_int(_w._hatch_options(h)[1]).is_equal(75)
	_w._hatch(h, 1)
	assert_int(_w._pasture.size()).is_equal(1)
	assert_int(_w._pasture[0].rank).is_equal(0)
	assert_int(h.monsters.size()).is_equal(2)
	var profile: int = _w._pasture[0].profile
	_w._lay_state(_w._state())
	assert_int(_w._pasture[0].profile).is_equal(profile)


## A world kept when a stage had four steps: the ranks move on, what no longer holds is given back, the tamer stays.
func test_an_older_world_keeps_its_monsters_and_gives_back_what_no_longer_holds() -> void:
	var old := {version = 4, tamer = {tamer = true, skills = [], rank = 7, nodes = {}, bonds = {}, carried = []}, pasture = [],
			monsters = [[{species = &"emberfang", profile = 1, draw_seed = 5, talent = 1, specials = [], rank = 7, bonds = {}, carried = [&"blaze"],
			nodes = {"stat_conditioning_1": "", "stat_reflexes_1": "", "learn_maul": "", "elem_up3": "blaze"}}]]}
	var again := old.duplicate(true)
	InnerWorld.renew(old, false, RandomNumberGenerator.new())
	var g: Dictionary = old.monsters[0][0]
	assert_array([g.rank, g.profile, g.draw_seed, old.tamer.rank]).is_equal([9, 1, 5, 7])
	Growth.trim(g)
	assert_array(g.nodes.keys()).is_equal(["stat_conditioning_1", "learn_maul"])
	assert_array([Growth.points_left(g), Growth.left(g)]).is_equal([3, 5])
	assert_int(NxBuild.monster(g).skills.size()).is_greater_equal(2)
	again.version = 2                                                    # by slots, from before the aptitudes
	InnerWorld.renew(again, true, RandomNumberGenerator.new())
	assert_array([again.monsters[0][0].rank, again.tamer.rank]).is_equal([19, 15])
	var now := {version = 5, monsters = [[{species = &"emberfang", rank = 7}]]}
	InnerWorld.renew(now, false, RandomNumberGenerator.new())
	assert_int(now.monsters[0][0].rank).is_equal(7)
