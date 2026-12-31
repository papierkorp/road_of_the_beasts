extends GdUnitTestSuite
## The draft kit for skills (`SkillKit`): every card it can make has a text without gaps, squares and a price.


func _sound(c: Dictionary) -> String:
	var text := SkillKit.text(c)
	for bad: String in ["%", "  ", "<null>", "{", "none", "..", " ,", " ."]:
		if text.contains(bad):
			return "“%s” in: %s  %s" % [bad, text, c]
	if text.length() < 20 or not text.ends_with("."):
		return "no whole text: %s  %s" % [text, c]
	if c.shape != SkillKit.NONE and SkillKit.squares(c.shape).is_empty():
		return "no squares: %s" % c
	if SkillKit.needs_shape(c) != (c.shape != SkillKit.NONE):
		return "shape: %s" % c
	if SkillKit.budget(c) < 2 or SkillKit.points(c) < 1:
		if not (c.effect == SkillKit.NONE and c.damage == 0):
			return "price: %s" % c
	for part in SkillKit.PARTS:
		if not SkillKit.allowed(part, c).has(c[part]):
			return "%s may not be %s: %s" % [part, c[part], c]
	return ""


func test_every_kin_and_element_has_a_basic_card() -> void:
	var want := {&"kin_beast": [4, 4], &"kin_winged": [3, 4], &"kin_scaled": [3, 4], &"kin_swarm": [3, 4], &"kin_flora": [4, 4],
		&"kin_stone": [3, 4], &"kin_aquatic": [4, 4], &"kin_spirit": [3, 4], &"elem_fire": [5, 5], &"elem_water": [6, 5], &"elem_wood": [5, 5],
		&"elem_earth": [5, 5], &"elem_metal": [5, 5], &"elem_wind": [5, 5], &"elem_thunder": [5, 5], &"elem_shadow": [4, 5]}
	assert_array(SkillKit.pools(&"kin") + SkillKit.pools(&"element")).contains_exactly_in_any_order(want.keys())
	for id: StringName in want:
		var c := SkillKit.basic(id)
		assert_str(_sound(c)).is_empty()
		assert_str(String(c.effect)).is_equal(String(SkillKit.POOLS[id].effect))
		assert_array([SkillKit.points(c), SkillKit.budget(c)]).override_failure_message("%s costs %d of %d" % [id, SkillKit.points(c), SkillKit.budget(c)]).is_equal(want[id])


func test_what_is_for_monsters_alone_has_a_card() -> void:
	for i in SkillKit.MONSTER_ONLY.size():
		var c := SkillKit.monster_card(i)
		assert_str(_sound(c)).is_empty()
		for part: StringName in SkillKit.MONSTER_ONLY[i].card:
			assert_str(str(c[part])).is_equal(str(SkillKit.MONSTER_ONLY[i].card[part]))


## Every choice a player can make from every basic card, and every choice after that one.
func test_two_choices_from_every_card_leave_it_whole() -> void:
	var wrong: Array[String] = []
	var starts: Array[Dictionary] = []
	for id in SkillKit.pools(&"kin") + SkillKit.pools(&"element"):
		starts.append(SkillKit.basic(id))
	for i in SkillKit.MONSTER_ONLY.size():
		starts.append(SkillKit.monster_card(i))
	for start in starts:
		for first in SkillKit.PARTS:
			for a: Variant in SkillKit.allowed(first, start):
				var one := start.duplicate()
				one[first] = a
				one = SkillKit.fit(one)
				for second: StringName in [&"kind", &"effect", &"whom", &"shape"]:
					for b: Variant in SkillKit.allowed(second, one):
						var two := one.duplicate()
						two[second] = b
						var bad := _sound(SkillKit.fit(two))
						if bad != "" and wrong.size() < 5:
							wrong.append(bad)
	assert_array(wrong).is_empty()


func test_random_cards_are_valid_and_near_their_budget() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := {}
	for k in 400:
		var c := SkillKit.random(rng)
		assert_str(_sound(c)).is_empty()
		assert_int(SkillKit.points(c) - SkillKit.budget(c)).is_between(-1, 0)
		seen[c.effect] = true
	assert_int(seen.size()).is_equal(SkillKit.EFFECTS.size() + 1)


func test_kins_and_elements_use_only_their_own() -> void:
	for id in SkillKit.pools(&"kin") + SkillKit.pools(&"element"):
		var c := SkillKit.basic(id)
		for o in SkillKit.options(&"effect", c):
			var may: bool = o.value == SkillKit.NONE or o.value == SkillKit.POOLS[id].effect
			assert_bool(o.why == "").is_equal(may)
	for o in SkillKit.options(&"effect", SkillKit.fit({owner = &"monster", who = &"", kind = &"technique"})):
		assert_str(o.why).is_empty()


func test_the_screen_opens_and_takes_a_choice() -> void:
	var screen: Control = auto_free(load("res://progression/screens/kit/skill_kit.tscn").instantiate())
	add_child(screen)
	screen.show_card(SkillKit.basic(&"elem_fire"))
	assert_str(screen._name.text).is_equal("Blaze")
	screen._take(&"technique", &"kind")
	assert_str(String(screen.card.kind)).is_equal("technique")
	assert_int(screen.card.power).is_equal(0)
