extends GdUnitTestSuite
## Rules of the drawn tree for the test set. Fixed examples only, no battle or measurement.


func _tree(sp: NxMonster, talent := 3) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 127
	return NxDrawnTree.draw(sp, rng, talent)


func test_fixed_order_two_from_each_pool_and_starters_only() -> void:
	for id in NxContent.TEST_SET:
		var sp := NxContent.species(id)
		var knots := _tree(sp)
		var body := NxContent.skill(sp.signature).kind == &"passive"
		var order := ["skill", "stat", "up" if body else "passive", "skill", "stat", "strong",
				"up", "stat", "passive", "up", "stat", "mastery"]
		assert_array(knots.map(func(k: Dictionary) -> String: return k.kind)).is_equal(order)
		var sides := []
		var seen := []
		for i in knots.size():
			var knot: Dictionary = knots[i]
			assert_int(knot.stage).is_equal(floori(i / 3.0))
			assert_int(knot.entries.size()).is_equal(2)
			assert_str(knot.entries[0].id).is_not_equal(knot.entries[1].id)
			if knot.kind == "skill":
				for e: Dictionary in knot.entries:
					sides.append(e.side)
			if knot.kind == "stat":
				continue
			for e: Dictionary in knot.entries + knot.extra:
				assert_bool(e.id in seen).is_false()
				seen.append(e.id)
				if e.node.has("pool"):
					assert_bool(e.on in [NxContent.strike(sp), NxContent.attack(sp)]).is_true()
				if knot.kind == "strong":
					assert_str(e.node.effect).is_equal("damage")
				if knot.kind == "mastery":
					assert_bool(e.node.mastery).is_true()
				if e.kind == "passive":
					assert_bool(knot.kind in ["passive", "mastery"]).is_true()
		assert_int(sides.count("kin")).is_equal(2)
		assert_int(sides.count("elem")).is_equal(2)


func test_passive_signature_upgrades_and_mastery_with_secondary_trait() -> void:
	for id in [&"raincrane", &"rootcrag", &"bellwarden"]:
		var pool := NxDrawnTree._pools(NxContent.species(id))
		var own_passive := func(e: Dictionary) -> bool: return e.id.begins_with("own_up") and e.node.effect == "trait"
		assert_bool(pool.passive.any(own_passive)).is_true()
		assert_bool(pool.up.any(own_passive)).is_false()
	var rain := NxDrawnTree._pools(NxContent.species(&"raincrane"))
	assert_str(rain.mastery[0].kind).is_equal("passive")
	var toad := NxDrawnTree._pools(NxContent.species(&"reedtoad"))
	assert_bool(toad.passive.any(func(e: Dictionary) -> bool: return e.node.target == "eager")).is_false()


func test_home_in_each_stage_and_foreign_choices_fit_the_knot() -> void:
	for id in NxContent.TEST_SET:
		var sp := NxContent.species(id)
		var talent := 3 if id == &"rootcrag" else 1 + NxContent.TEST_SET.find(id) % 3
		var tree := _tree(sp, talent)
		assert_bool(tree == _tree(sp, talent)).is_true()
		var keys := []
		var stars := 0
		var stages := []
		for knot: Dictionary in tree:
			for e: Dictionary in knot.extra:
				if e.mark == "⌂":
					keys.append(e.home)
					stages.append(knot.stage)
				else:
					assert_str(e.mark).is_equal("★")
					assert_str(e.side).is_equal("foreign")
					assert_str(e.node.target).is_not_equal(String(sp.signature))
					assert_str(knot.kind).is_equal("passive" if e.kind == "passive" else "skill")
					stars += 1
		assert_int(stars).is_equal(talent)
		assert_int(keys.count("kin")).is_equal(2)
		assert_int(keys.count("elem")).is_equal(2)
		assert_array(stages).is_equal([0, 1, 2, 3])


## Even when Qi Gathering takes the last spare skill or upgrade, Core has a
## passive left. Foundation and Immortal get their alternatives first.
func test_pool_reserves_cover_home_even_with_a_passive_body() -> void:
	for id in NxContent.TEST_SET:
		var sp := NxContent.species(id)
		var pool := NxDrawnTree._pools(sp)
		var body := NxContent.skill(sp.signature).kind == &"passive"
		assert_int(pool.kin.size()).is_greater_equal(2)
		assert_int(pool.elem.size()).is_greater_equal(2)
		assert_int(pool.kin.size() + pool.elem.size()).is_greater_equal(5)
		assert_int(pool.up.size()).override_failure_message(String(id)).is_greater_equal(8 if body else 6)
		assert_int(pool.passive.size()).override_failure_message(String(id)).is_greater_equal(3 if body else 5)
		assert_int(pool.strong.size()).is_greater_equal(2)
		assert_int(pool.mastery.size()).is_equal(2)
