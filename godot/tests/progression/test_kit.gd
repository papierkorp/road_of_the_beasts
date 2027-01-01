extends GdUnitTestSuite
## The guard of the kit (docs/battle/monsters.md §4): growth is made of what the battle knows.

## So many words of the data are no building block. This number may only ever be lowered: a new word that fits no line of `NxKit` is a new
## rule of the battle and is the user's to decide.
const EXCEPTIONS := 31


func test_every_word_of_the_data_is_sorted() -> void:
	var used := NxKit.used()
	for table: String in used:
		for word: StringName in used[table]:
			var known: bool = NxKit.TABLES[table].has(word) or NxKit.EXCEPTIONS.get(table, {}).has(word)
			assert_bool(known).override_failure_message("%s “%s” of %s is in no line of the kit" % [table, word, ", ".join(used[table][word])]).is_true()


func test_every_line_is_made_of_the_building_blocks_and_every_one_is_used() -> void:
	var parts: Array = [NxKit.WHAT, NxKit.WHOM, NxKit.WHEN, NxKit.LAST]
	var seen := [{}, {}, {}, {}]
	for table: String in NxKit.TABLES:
		for word: StringName in NxKit.TABLES[table]:
			assert_int(NxKit.lines(table, word).size()).override_failure_message(word).is_between(1, 2)
			for line: PackedStringArray in NxKit.lines(table, word):
				assert_int(line.size()).override_failure_message("%s: %s" % [word, line]).is_equal(4)
				for k in 4:
					assert_bool(parts[k].has(StringName(line[k]))).override_failure_message("%s: no building block %s" % [word, line[k]]).is_true()
					seen[k][StringName(line[k])] = true
	for k in 4:
		assert_array(parts[k].keys().filter(func(block: StringName) -> bool: return not seen[k].has(block))).is_empty()


func test_the_exceptions_only_get_fewer() -> void:
	var count := 0
	for table: String in NxKit.EXCEPTIONS:
		for word: StringName in NxKit.EXCEPTIONS[table]:
			count += 1
			assert_bool(NxKit.TABLES[table].has(word)).override_failure_message(word).is_false()
			assert_array(NxKit.used()[table].get(word, [])).override_failure_message("%s: nobody has it any more, take it off the list" % word).is_not_empty()
	assert_int(count).is_equal(EXCEPTIONS)


## Nothing dead: every word that is sorted, and every passive and every word of a mark the battle knows, is used by the data.
func test_every_word_is_used() -> void:
	var used := NxKit.used()
	var dead: Array[String] = []
	for table: String in NxKit.TABLES:
		for word: StringName in NxKit.TABLES[table]:
			if not used[table].has(word) and not (word == &"home" and used.ALSO.has(&"homeward")):
				dead.append("%s %s" % [table, word])
	for word: StringName in BattleTerms.TRAITS:
		if not used.TRAITS.has(word):
			dead.append("passive %s" % word)
	for word: String in BattleTerms.MARKS:
		if not used.MARKS.has(StringName(word)) and word != "rooted2":      # the text of two steps of `rooted`
			dead.append("mark %s" % word)
	assert_array(dead).is_empty()
