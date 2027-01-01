extends GdUnitTestSuite
## The short form of the cards (`CardLines`): every word has its line, and no line is long.


func _fits(what: String, line: String) -> void:
	assert_int(line.length()).override_failure_message("%s: %d characters: %s" % [what, line.length(), line]).is_less_equal(CardLines.MOST)


func test_every_word_has_a_short_line_and_no_line_is_without_a_word() -> void:
	for word: StringName in BattleTerms.ALSO:
		assert_bool(CardLines.ALSO.has(word)).override_failure_message(word).is_true()
	for word: StringName in CardLines.ALSO:
		assert_bool(BattleTerms.ALSO.has(word)).override_failure_message(word).is_true()
		_fits(word, CardLines.ALSO[word])
	assert_array(CardLines.AIDS.keys()).is_equal(BattleTerms.AIDS.keys())
	for shape: StringName in BattleTerms.SHAPES:
		assert_bool(CardLines.SHAPES.has(shape)).override_failure_message(shape).is_true()
	for id: StringName in CardLines.TRAITS:
		assert_bool(BattleTerms.TRAITS.has(id)).override_failure_message(id).is_true()
	for id: StringName in BattleTerms.TRAITS:
		_fits(id, CardLines.trait_text(id))
		assert_bool(CardLines.trait_text(id).begins_with("its Statue: ")).override_failure_message(id).is_equal(String(BattleTerms.TRAITS[id][1]).begins_with("its Statue: "))


func test_every_skill_of_the_game_has_facts_and_short_lines() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for id in NxContent.species_ids():
		var cards := NxBuild.monster(Growth.random_monster(id, 12, rng)).skills
		for c: Dictionary in cards + ([NxContent.card(NxContent.species(id).signature)] as Array[Dictionary]):
			_fits(c.name, CardLines.facts(c))
			for line in CardLines.extras(c):
				_fits(c.name, line)
				assert_bool(line.contains("{") or line.contains("%")).override_failure_message(line).is_false()
			if c.kind == &"aid":
				assert_bool(CardLines.AIDS.has(c.also)).override_failure_message(c.also).is_true()
			elif not c.kind in [&"strike", &"surge", &"dash", &"leap", &"jump", &"terrain", &"tide", &"passive", &"move"]:
				assert_bool(CardLines.KINDS.has(c.kind)).override_failure_message(c.kind).is_true()


func test_the_facts_stand_in_one_order() -> void:
	var c := {kind = &"surge", cost = 2, damage = 3, push = 1, shape = &"wide", reach = 0, hits = 2, also = &"flowon", speed = -2}
	assert_str(CardLines.text(c)).is_equal("2 AP · announced · 3 dmg · 2 Power · push 1 · 3×2 ahead\n   + leaves Flows the way it faces\n   + −2 Speed")
	assert_str(CardLines.text(NxContent.card(&"tremor"))).is_equal("1 AP · push 1 · 4 around")
	assert_str(CardLines.text(NxContent.card(&"graft"))).is_equal("1 AP · 2× a battle · square ahead\n   + an own Copy there: +1 HP, for good")
