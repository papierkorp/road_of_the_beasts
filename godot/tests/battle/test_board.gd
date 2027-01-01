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
