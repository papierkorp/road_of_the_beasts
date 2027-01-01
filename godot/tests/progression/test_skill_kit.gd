extends GdUnitTestSuite
## The Skill Kit (`SkillKit`): it makes the cards of the game, and whatever is put together has a whole text.


func _sound(c: Dictionary) -> String:
	for text: String in [CardLines.text(c), BattleTerms.card_text(c)]:
		for bad: String in ["%", "<null>", "{", ".."]:
			if text.contains(bad):
				return "“%s” in: %s" % [bad, text]
	return ""


## The same card as a monster has that learned it: with its first mark, and with each mark that goes on it besides.
func test_it_makes_the_cards_of_the_game() -> void:
	for pool: StringName in NxContent.pool_ids() + SkillKit.owners():
		for m in NxBasics.marks_of(pool):
			for b in NxBasics.all_basics().filter(func(x: StringName) -> bool: return NxBasics.begins(m, x)):
				var s := SkillKit.turn(SkillKit.start(b), pool, m.name)
				var c := SkillKit.card(s)
				var learned := NxBasics.card(b, pool, m.name)
				learned.id = c.id
				assert_dict(c).is_equal(learned)
				for row in SkillKit.offers(s):
					for its: Dictionary in row.marks:
						assert_bool(its.on).is_equal(row.pool == pool and its.name == m.name)
						if its.on or its.why != "":
							continue
						var more := NxBasics.card(b, pool, m.name)
						more.id = c.id
						NxBasics.take(more, row.pool, NxBasics.mark(row.pool, its.name))
						var both := SkillKit.card(SkillKit.turn(s, row.pool, its.name))
						assert_dict(both).override_failure_message("%s %s + %s" % [m.name, b, its.name]).is_equal(more)
						assert_str(_sound(both)).is_empty()
						assert_str(its.text).is_not_empty()


func test_what_does_not_go_together_is_dropped() -> void:
	var s := SkillKit.start(&"strike")
	var names: Array = NxBasics.marks_of(&"kin_flora").filter(func(m: Dictionary) -> bool: return not NxBasics.words(m, &"strike").is_empty()).map(func(m: Dictionary) -> String: return m.name)
	for name: String in names:
		s = SkillKit.turn(s, &"kin_flora", name)
	var had: int = s.marks.size()
	assert_int(had).is_between(2, NxBasics.MAX_MARKS)                # what does not go with the others stays off
	s = SkillKit.turn(s, &"kin_flora", s.marks[0][1])                 # taken off
	assert_int(s.marks.size()).is_equal(had - 1)
	s = SkillKit.on_basic(s, &"move")                             # on another skill only what goes on it stays
	assert_bool(s.marks.all(func(its: Array) -> bool: return not NxBasics.words(NxBasics.mark(its[0], its[1]), &"move").is_empty())).is_true()
	assert_str(SkillKit.card(SkillKit.start(&"move")).name).is_equal("Move")


func test_random_cards_are_whole() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 200:
		var s := SkillKit.random(rng)
		assert_int(s.marks.size()).is_greater(0)
		assert_str(_sound(SkillKit.card(s))).is_empty()
		assert_dict(SkillKit.fit(s)).is_equal(s)
		assert_bool(SkillKit.who(s).is_empty()).is_false()


func test_the_pools_of_one_monster_alone() -> void:
	for id in SkillKit.owners():
		var sp := NxContent.species(id)
		var s := SkillKit.of_monster(SkillKit.start(), id)
		assert_array(SkillKit.pools(s)).contains_exactly_in_any_order(NxBasics.pools_of(sp))
	assert_int(SkillKit.owners().size()).is_equal(27)


func test_the_screen_opens_and_takes_a_choice() -> void:
	var screen: Control = auto_free(load("res://progression/screens/kit/skill_kit.tscn").instantiate())
	add_child(screen)
	assert_str(screen._name.text).contains("Charging Strike")
	var b: Button = screen.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text.begins_with("Fierce"))[0]
	b.pressed.emit()
	assert_str(screen._name.text).contains("Fierce")
	for s: Dictionary in [SkillKit.start(&"move"), SkillKit.of_monster(SkillKit.start(&"surge"), &"kilnguard")]:
		screen.show_state(s)
		assert_str(screen._name.text).is_not_empty()
