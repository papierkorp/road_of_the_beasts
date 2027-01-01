extends GdUnitTestSuite
## The look of the board: every figure has room in its own square, standing and with an attack waiting.


func test_every_species_is_measured() -> void:
	for id in NxContent.species_ids():
		assert_bool(FigureRoom.ROOM.has(id)).override_failure_message("%s: run tools/measure_figures.gd" % id).is_true()


func test_no_figure_reaches_out_of_its_square() -> void:
	for id in NxContent.species_ids():
		for waits: bool in [false, true]:
			var r := FigureRoom.of(id, waits)
			for space: Rect2 in [NxBoard2D.COPY_ROOM, NxBoard2D.FLOAT_ROOM, NxBoard2D.STATUE_ROOM]:
				var fit := FigureRoom.fit(id, space, NxBoard2D.FEET, waits)
				var size := minf(fit.size, NxBoard2D.BODY)
				assert_float(size).override_failure_message(id).is_greater(0.3)
				assert_float(0.5 - r[0] * size).override_failure_message(id).is_greater_equal(space.position.x - 0.001)
				assert_float(fit.feet - r[1] * size).override_failure_message(id).is_greater_equal(space.position.y - 0.001)
				assert_float(fit.feet + r[2] * size).override_failure_message(id).is_less_equal(space.end.y + 0.001)


## HP, plinth and Power stand in the square too, and the HP of a Copy on a Statue leaves its Power free.
func test_hp_and_power_have_their_own_places() -> void:
	assert_float(NxBoard2D.BAR + 0.1).is_less(1.0)
	assert_float(NxBoard2D.FRONT.y).is_less(1.0)
	assert_float(NxBoard2D.BAR_RAISED + 0.1).is_less(NxBoard2D.FRONT.x)


# ---------------------------------------------------------------- aiming what goes out from elsewhere

## A battle on the screen, played by two people, every monster with Rooted cards; the one to act stands at (2, 3), its Statue at (4, 4),
## everybody else at the top, no ground but the plain.
func _screen() -> Control:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var s := BattleSetup.new()
	for side in 2:
		for i in 3:
			var m := NxBuild.monster(Growth.random_monster(NxContent.drawn_ids()[i + 3 * side], 12, rng))
			m.skills = [NxBasics.card(&"move", &"kin_flora"), NxBasics.card(&"strike", &"kin_flora")]
			m.traits = []
			s.teams[side].append(m)
	s.human.assign([true, true])
	BattleSetup.next = s
	var screen: Control = auto_free(load(BattleSetup.SCENE).instantiate())
	add_child(screen)
	BattleSetup.next = null
	var b: NxBattle = screen.b
	while not b.placing.is_empty():
		b.place(NxAi.place(b))
	screen._show_board()
	screen._set_next()
	b.terrain.fill(NxBattle.PLAIN)
	var u := b.active()
	for o in b.units:
		o.pos = Vector2i(o.index % NxBattle.SIZE, 0)
	u.pos = Vector2i(2, 3)
	b.units[u.copy_of].pos = Vector2i(4, 4)
	u.ap = 9
	screen._show_board()
	return screen


func test_a_rooted_move_shows_every_end_once_and_a_tap_takes_it() -> void:
	var screen := _screen()
	var b: NxBattle = screen.b
	var u := b.active()
	screen._pick_skill(0)
	var ends: Array = screen._view.aim.ends
	assert_array(ends).contains_exactly_in_any_order([Vector2i(2, 1), Vector2i(4, 3), Vector2i(2, 5), Vector2i(0, 3), Vector2i(4, 2), Vector2i(6, 4), Vector2i(4, 6), Vector2i(2, 4)])
	screen._on_cell(Vector2i(4, 2))
	assert_that(screen._aim_at).is_equal(Vector2i(4, 4))
	assert_int(screen._aim_dir).is_equal(0)
	screen._confirm_aim()
	assert_that(u.pos).is_equal(Vector2i(4, 2))


func test_the_same_end_is_reached_from_the_copy() -> void:
	var screen := _screen()
	var b: NxBattle = screen.b
	b.units[b.active().copy_of].pos = Vector2i(2, 5)
	screen._pick_skill(0)
	var two: Array = screen._ways.filter(func(w: Dictionary) -> bool: return w.end == Vector2i(2, 5))
	assert_int(two.size()).is_equal(1)
	assert_that(two[0].start).is_equal(Vector2i(2, 3))


func test_a_tap_beside_the_statue_aims_a_rooted_strike() -> void:
	var screen := _screen()
	var b: NxBattle = screen.b
	var foe: NxUnit = b.units.filter(func(o: NxUnit) -> bool: return not o.statue and o.side != b.active().side)[0]
	foe.pos = Vector2i(4, 5)
	screen._pick_skill(1)
	assert_int(screen._dir_for(Vector2i(4, 5))).is_equal(2)
	assert_int(screen._dir_for(Vector2i(1, 3))).is_equal(3)
	screen._on_cell(Vector2i(4, 5))
	assert_array(screen._view.aim.cells).contains([Vector2i(4, 5)])
	assert_that(screen._view.aim.ways[0][1]).is_equal(Vector2i(4, 4))


func test_what_has_fallen_is_no_square_any_more() -> void:
	var screen := _screen()
	var b: NxBattle = screen.b
	var view: NxBoard2D = screen._view
	b.rings = 1
	assert_that(view.cell_at_screen(view.global_position + view._centre(Vector2i(0, 3)))).is_equal(Vector2i(-1, -1))
	assert_that(view.cell_at_screen(view.global_position + view._centre(Vector2i(1, 3)))).is_equal(Vector2i(1, 3))
	screen._pick_skill(0)
	for c: Vector2i in screen._view.aim.ends:
		assert_bool(b.inside(c)).is_true()
