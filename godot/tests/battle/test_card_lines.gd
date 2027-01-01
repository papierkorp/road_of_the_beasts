extends GdUnitTestSuite
## The short form of the cards (`CardLines`): every word has its line, and no line is long.


func _fits(what: String, line: String) -> void:
	assert_int(line.length()).override_failure_message("%s: %d characters: %s" % [what, line.length(), line]).is_less_equal(CardLines.MOST)


func test_every_word_has_a_short_line_and_no_line_is_without_a_word() -> void:
	for word: String in NxKit.MARKS:
		if not word in ["damage", "push", "pull", "reach", "cost", "uses", "hits", "shape", "bigger", "further", "kind", "announces", "along", "over", "coverfree"]:
			assert_bool(BattleTerms.MARKS.has(word)).override_failure_message(word).is_true()
	for word: String in BattleTerms.MARKS:
		assert_bool(NxKit.MARKS.has(StringName(word))).override_failure_message(word).is_true()
	for shape: StringName in BattleTerms.SHAPES:
		assert_bool(CardLines.SHAPES.has(shape)).override_failure_message(shape).is_true()
	for id: StringName in CardLines.TRAITS:
		assert_bool(BattleTerms.TRAITS.has(id)).override_failure_message(id).is_true()
	for id: StringName in BattleTerms.TRAITS:
		_fits(id, CardLines.trait_text(id))
		assert_bool(CardLines.trait_text(id).begins_with("its Statue: ")).override_failure_message(id).is_equal(String(BattleTerms.TRAITS[id][1]).begins_with("its Statue: "))


## The lines of the cards of drawn monsters. A mark of an own pool may say more than a line holds (the card wraps it); the others may not.
func test_every_skill_of_the_game_has_facts_and_short_lines() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for id in NxContent.species_ids():
		for c: Dictionary in NxBuild.monster(Growth.random_monster(id, 12, rng)).skills:
			_fits(c.name, CardLines.facts(c))
			for line in CardLines.base(c):
				_fits(c.name, line)
			for its: Dictionary in c.get("marked", []):
				var line := CardLines.mark_line(its)
				if NxContent.species(its.pool) == null:
					_fits(c.name, line)
				assert_bool(line.contains("{") or line.contains("%")).override_failure_message(line).is_false()
			if not c.kind in [&"strike", &"surge", &"dash", &"terrain", &"passive", &"move", &"line", &"flood", &"toll", &"flight"]:
				assert_bool(CardLines.KINDS.has(c.kind)).override_failure_message(c.kind).is_true()


func test_the_facts_stand_in_one_order() -> void:
	var c := {kind = &"surge", cost = 2, damage = 3, push = 1, shape = &"wide", reach = 0, hits = 2, speed = -2, basic = &"surge", marks = {}, marked = [{name = "Fierce", text = "+1 dmg"}]}
	assert_str(CardLines.text(c)).is_equal("2 AP · announced · 3 dmg · 2 Power · push 1 · 3×2 ahead\n   + Fierce: +1 dmg\n   + −2 Speed")
	c.marks = {"wait": 1}
	assert_str(CardLines.facts(c)).is_equal("2 AP · announced for 2 turns · 3 dmg · 2 Power · push 1 · 3×2 ahead")
	assert_str(CardLines.text(NxContent.card(&"strengthen_hp"))).starts_with("1 AP")


## Parts of a mark that begin alike are said once.
func test_alike_parts_of_a_mark_are_joined() -> void:
	var c := NxContent.card(&"strike")
	NxBasics.take(c, &"general", {name = "Firm", on = {"strike": {"root": 1, "brace": 1}}})
	assert_str(CardLines.mark_line(c.marked[0])).is_equal("Firm: until its next turn: nothing moves it, −1 dmg taken")
