extends GdUnitTestSuite
## The map of the overworld (`world_demo.tscn`) as it is laid out: what stands has its picture, and the tamer reaches the
## places of the city on foot.

const STEP := 0.25


func test_the_city_can_be_walked() -> void:
	var world: Control = auto_free(load("res://overworld/world/world_demo.tscn").instantiate())
	add_child(world)
	var map: WorldMap = world._map
	for thing in map.things():
		assert_object(thing.texture).override_failure_message("%s has no picture" % thing.name).is_not_null()
	var from := Vector2(46.5, 10.5)
	# the way in from the meadow, the market, the steps of trading house, training hall and pagoda, the doors of both
	# smithies, the yard behind the compound's gate, the arch of the city gate, the road outside, the stairs
	# and the top of the statue's terrace
	for goal: Vector2 in [Vector2(28, 10), Vector2(47, 36.5), Vector2(41, 27.4), Vector2(52.5, 27.2), Vector2(64, 36.75),
			Vector2(35, 28.25), Vector2(60, 28.25), Vector2(77.5, 12.5), Vector2(47, 42.0), Vector2(47, 46.0),
			Vector2(47, 35.0), Vector2(47, 33.4), Vector2(44.75, 31.0)]:
		assert_bool(_reaches(world, from, goal)).override_failure_message("no way to %s" % goal).is_true()
	# nobody walks through the wall, the statue, the face of its terrace or a booth
	for closed: Vector2 in [Vector2(40, 42.0), Vector2(31, 25.0), Vector2(47, 32.0), Vector2(45, 34.5), Vector2(38, 32.5), Vector2(53, 32.5)]:
		assert_bool(_reaches(world, from, closed)).override_failure_message("%s is open" % closed).is_false()


## Whether the tamer's feet get from `from` to `goal` in steps of `STEP`.
func _reaches(world: Control, from: Vector2, goal: Vector2) -> bool:
	var seen := {Vector2i((from / STEP).round()): true}
	var open: Array[Vector2i] = [Vector2i((from / STEP).round())]
	var end := Vector2i((goal / STEP).round())
	while not open.is_empty():
		var at: Vector2i = open.pop_back()
		if at == end:
			return true
		world._walker.pos = Vector2(at) * STEP
		for way: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := at + way
			if not seen.has(next) and world._fits(Vector2(next) * STEP):
				seen[next] = true
				open.append(next)
	return false
