extends GdUnitTestSuite
## The maps of the overworld as they are laid out, the village (`world_demo.tscn`) and the city (`city.tscn`): what stands
## has its picture, the tamer reaches the places on foot, and the way out of one map comes out in the other.

const STEP := 0.25
const VILLAGE := "res://overworld/world/world_demo.tscn"
const CITY := "res://overworld/world/city.tscn"


func test_the_village_can_be_walked() -> void:
	# the door of the smithy and the way to the city; not the water, not through the trees
	_check(VILLAGE, Vector2(8.5, 9.5), [Vector2(21, 8.25), Vector2(25.5, 9.5)], [Vector2(11, 6.5), Vector2(21, 6.5)])


func test_the_city_can_be_walked() -> void:
	_check(CITY, Vector2(2.5, 82.5), [
			Vector2(44, 78), Vector2(44, 61), Vector2(44, 57.25), Vector2(41.75, 55),       # the gate, the market, the stairs and the top of the terrace
			Vector2(44, 43), Vector2(20, 43), Vector2(68, 43), Vector2(44, 35.5),           # the three bridges, the street behind them
			Vector2(44, 21.5), Vector2(34, 18.5), Vector2(54.25, 18.5), Vector2(44, 19.5),  # the yard of the sect, the steps of its halls
			Vector2(16, 19), Vector2(72, 22), Vector2(76.5, 34.25),                         # the ring of the arena, the pagoda, the door of the guild smithy
			Vector2(41.5, 21.5), Vector2(46.5, 21.5), Vector2(70.25, 22.5),                 # beside the gate of the yard, the front corner of the pagoda
			Vector2(35, 72.5), Vector2(53, 72.25), Vector2(10, 56), Vector2(76, 74.5)],     # trading house, training hall, two streets of houses
			[Vector2(30, 43), Vector2(30, 78), Vector2(44, 56), Vector2(42, 58.5), Vector2(10, 54), Vector2(33, 57)])


func test_the_ways_out_lead_to_a_free_square() -> void:
	for path: String in [VILLAGE, CITY]:
		var world: Control = _world(path)
		var ways: Array[WorldExit] = world._map.exits()
		assert_array(ways).is_not_empty()
		for way in ways:
			var there: Control = _world(way.leads_to)
			assert_bool(there._free(way.arrive)).override_failure_message("%s arrives on a taken square" % way.name).is_true()
			for back: WorldExit in there._map.exits():
				assert_bool(back.area().has_point(Walker.feet_of(way.arrive))).is_false()


func _world(path: String) -> Control:
	var world: Control = auto_free(load(path).instantiate())
	add_child(world)
	return world


func _check(path: String, from: Vector2, open: Array[Vector2], closed: Array[Vector2]) -> void:
	var world := _world(path)
	for thing: WorldThing in world._map.things():
		assert_object(thing.texture).override_failure_message("%s has no picture" % thing.name).is_not_null()
	var seen := _reached(world, from)
	for goal in open:
		assert_bool(seen.has(Vector2i((goal / STEP).round()))).override_failure_message("no way to %s" % goal).is_true()
	for goal in closed:
		assert_bool(seen.has(Vector2i((goal / STEP).round()))).override_failure_message("%s is open" % goal).is_false()


## Where the tamer's feet get from `from` in steps of `STEP`.
func _reached(world: Control, from: Vector2) -> Dictionary:
	var seen := {Vector2i((from / STEP).round()): true}
	var open: Array[Vector2i] = [Vector2i((from / STEP).round())]
	while not open.is_empty():
		var at: Vector2i = open.pop_back()
		world._walker.pos = Vector2(at) * STEP
		for way: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := at + way
			if not seen.has(next) and world._fits(Vector2(next) * STEP):
				seen[next] = true
				open.append(next)
	return seen
