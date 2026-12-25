extends GdUnitTestSuite
## The wishes of a blueprint in the inner world (docs/inner_world/inner_world.md §3).


func test_every_blueprint_likes_two_things_and_dislikes_another() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var zones := {}
	for i in 40:
		for def in InnerWorld.BUILDINGS:
			var wishes := InnerFengShui.roll(def, rng)
			assert_array(wishes.map(func(w: Dictionary) -> bool: return w.good)).is_equal([true, true, false])
			assert_str(wishes[1].id).is_not_equal(wishes[2].id)
			if def.has("zone"):
				assert_str(wishes[0].id).is_equal(def.zone)
			elif def.id == "training_ground":
				zones[wishes[0].id] = true
	assert_int(zones.size()).is_greater(4)
