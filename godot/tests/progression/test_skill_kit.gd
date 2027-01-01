extends GdUnitTestSuite
## The Skill Kit (`SkillKit`): it makes the cards of the game, and whatever is put together has a whole text.


func _sound(c: Dictionary) -> String:
	for text: String in [CardLines.text(c), BattleTerms.card_text(c)]:
		for bad: String in ["%", "<null>", "{", ".."]:
			if text.contains(bad):
				return "“%s” in: %s" % [bad, text]
	return ""


## The same card as a monster has that learned it: with each mark, and with each upgrade that goes on it.
func test_it_makes_the_cards_of_the_game() -> void:
	for pool: StringName in NxContent.kin_ids() + NxContent.element_ids():
		for b in NxBasics.offered(pool):
			var s := SkillKit.turn(SkillKit.start(b), pool, NxContent.tree(pool).mark.name)
			assert_dict(SkillKit.card(s)).is_equal(NxBasics.card(b, pool))
			for row in SkillKit.offers(s):
				for up: Dictionary in row.ups:
					var its := NxBasics.card(b, pool)
					var full := NxBasics.named(NxBasics.upgrades_of(row.pool), up.name)
					assert_bool(up.on or up.why == "").override_failure_message("%s %s: %s" % [pool, b, up.name]).is_equal(up.on or NxBasics.fits(its, row.pool, full))
					if up.on or up.why != "":
						continue
					NxBasics.take(its, row.pool, full)
					var c := SkillKit.card(SkillKit.turn(s, row.pool, up.name))
					assert_dict(c).is_equal(its)
					assert_str(_sound(c)).is_empty()
					assert_str(up.text).is_not_empty()


func test_what_is_taken_off_takes_along_what_does_not_go_without_it() -> void:
	var s := SkillKit.start(&"strike")
	for name: String in ["Charging", "Charging II", "Tear"]:
		s = SkillKit.turn(s, &"kin_beast", name)
	assert_int(s.ups.size()).is_equal(3)
	s = SkillKit.turn(s, &"kin_beast", "Charging")
	assert_array(s.ups).is_equal([[&"kin_beast", "Tear"]])
	assert_str(SkillKit.card(s).name).is_equal("Strike")


func test_random_cards_are_whole() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 200:
		var s := SkillKit.random(rng)
		assert_int(s.ups.size()).is_greater(1)
		assert_str(_sound(SkillKit.card(s))).is_empty()
		assert_dict(SkillKit.fit(s)).is_equal(s)


func test_every_own_thing_can_be_taken_and_changed() -> void:
	for id: StringName in [&""] + NxContent.species_ids():
		var s := SkillKit.start(SkillKit.OWN)
		s.species = id
		if id != &"":
			assert_that(SkillKit.card(s).id).is_equal(NxContent.species(id).signature)
		s.own = SkillKit.own_nodes(s).map(func(n: Dictionary) -> String: return n.id)
		var c := SkillKit.card(s)
		assert_str(_sound(c)).override_failure_message("%s: %s" % [id, _sound(c)]).is_empty()
		for part: Array in SkillKit.parts(c):
			for v: Variant in part[2]:
				var changed := SkillKit.card(s.merged({parts = {part[0]: v}}, true))
				assert_that(changed[part[0]]).is_equal(v)
				assert_str(_sound(changed)).is_empty()
	for kind: StringName in SkillKit.KINDS:
		assert_int(SkillKit.effects(kind).size()).is_greater(3)


func test_the_screen_opens_and_takes_a_choice() -> void:
	var screen: Control = auto_free(load("res://progression/screens/kit/skill_kit.tscn").instantiate())
	add_child(screen)
	assert_str(screen._name.text).is_equal("▲ Charging Strike")
	var b: Button = screen.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text.begins_with("Tear"))[0]
	b.pressed.emit()
	assert_str(screen._text.text).contains("2 dmg")
	for s: Dictionary in [SkillKit.start(&"move"), SkillKit.start(SkillKit.OWN), SkillKit.start(SkillKit.OWN).merged({species = &"kilnguard"}, true)]:
		screen.show_state(s)
		assert_str(screen._name.text).is_not_empty()
