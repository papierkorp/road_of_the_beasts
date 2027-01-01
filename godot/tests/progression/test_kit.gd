extends GdUnitTestSuite
## The guard of the kit (docs/battle/monsters.md §4): growth is made of what the battle knows, without exceptions.


## A new word that fits no line of `NxKit` is a new rule of the battle and is the user's to decide.
func test_every_word_of_the_data_is_sorted() -> void:
	var used := NxKit.used()
	for table: String in used:
		for word: StringName in used[table]:
			assert_bool(NxKit.TABLES[table].has(word)).override_failure_message("%s “%s” of %s is in no line of the kit" % [table, word, ", ".join(used[table][word])]).is_true()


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


## Nothing dead: every word that is sorted, and every passive and every word of a mark the battle knows, is used by the data.
func test_every_word_is_used() -> void:
	var used := NxKit.used()
	var dead: Array[String] = []
	for table: String in NxKit.TABLES:
		for word: StringName in NxKit.TABLES[table]:
			if not used[table].has(word):
				dead.append("%s %s" % [table, word])
	for word: StringName in BattleTerms.TRAITS:
		if not used.TRAITS.has(word):
			dead.append("passive %s" % word)
	for word: String in BattleTerms.MARKS:
		if not used.MARKS.has(StringName(word)):
			dead.append("mark %s" % word)
	assert_array(dead).is_empty()


## An effect belongs to a pool by its row of the kit (`NxKit.OWNER`): a Kin or an Element uses no row of another pool and none reserved for
## single species; the own pool of a species only those of its Kin, its Element, general, free and reserved ones. The Void is left out.
func test_every_row_is_used_by_its_owner() -> void:
	var used := NxKit.used()
	var ids := {}                                  # the name a pool goes by in `NxKit.used` → its id
	for id in NxContent.pool_ids():
		ids[NxBasics.pool_name(id)] = id
	for id in NxContent.species_ids():
		ids[NxContent.species(id).display_name] = id
	var wrong: Array[String] = []
	for table: String in used:
		for word: StringName in used[table]:
			for line: PackedStringArray in NxKit.lines(table, word):
				var owner := NxKit.owner_of(line)
				for whose: String in used[table][word]:
					if not ids.has(whose):             # the basic skills, the body
						continue
					var id: StringName = ids[whose]
					var may := _may_use(id)
					if may.is_empty():
						continue
					if not (owner != &"" and owner in may or NxKit.sharing(line).has(id)):
						wrong.append("%s: %s %s (%s) is %s's" % [whose, table, word, " ".join(line), owner if owner != &"" else "nobody"])
	assert_array(wrong).is_empty()


## Whose rows a pool may use; [] for what is not checked (the Void).
func _may_use(id: StringName) -> Array[StringName]:
	var out: Array[StringName] = [&"general", &"free"]
	var sp := NxContent.species(id)
	if id == &"kin_void" or sp != null and sp.kin == &"kin_void":
		out.clear()
	elif sp == null:
		out.append(id)
	else:
		out.append_array([sp.kin, sp.element, &"reserved"])
	return out


func test_every_owner_is_a_row_of_the_building_blocks_and_a_pool() -> void:
	for row: String in NxKit.OWNER.keys() + NxKit.SHARED.keys():
		var parts := row.split(" ")
		assert_int(parts.size()).override_failure_message(row).is_between(3, 4)
		assert_bool(NxKit.WHAT.has(StringName(parts[0])) and NxKit.WHOM.has(StringName(parts[1])) and NxKit.LAST.has(StringName(parts[-1]))
				and (parts.size() == 3 or NxKit.WHEN.has(StringName(parts[2])))).override_failure_message(row).is_true()
	for owner: StringName in NxKit.OWNER.values():
		assert_bool(owner in [&"general", &"free", &"reserved"] or NxContent.tree(owner) != null).override_failure_message(owner).is_true()
	for row: String in NxKit.SHARED:
		for id: StringName in NxKit.SHARED[row]:
			assert_bool(id == &"general" or NxContent.tree(id) != null or NxContent.species(id) != null).override_failure_message(id).is_true()


# ---------------------------------------------------------------- rationing (a working value)

## At most one species in so many holds.
const HOLD_SHARE := 8
## What an attack does as it is announced, of the words of `NxKit.ANNOUNCES`; far and statue only say where.
const ANNOUNCED: Array[String] = ["pull", "push", "hold", "slow", "turn"]
## Own pools built before the rule that have more than one effect on announcing or begin with one: to be rebuilt, none to be added.
const BEFORE_THE_RULE: Array[StringName] = [&"abysskraken", &"emberfang", &"hollowmask", &"nightcoil", &"thunderdrum"]


func test_hold_is_rare() -> void:
	var holding := NxContent.species_ids().filter(func(id: StringName) -> bool:
		var sp := NxContent.species(id)
		return (sp.marks + [sp.mastery]).any(func(m: Dictionary) -> bool: return _words_of(m).any(func(w: String) -> bool: return w in ["hold", "holdround"])))
	assert_int(holding.size() * HOLD_SHARE).override_failure_message(", ".join(holding)).is_less_equal(NxContent.species_ids().size())


func test_an_own_pool_has_one_effect_on_announcing_at_most_and_never_first() -> void:
	var over: Array[StringName] = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var first := NxBasics.marks_of(id)
		var with := (sp.marks + [sp.mastery]).filter(func(m: Dictionary) -> bool: return _announces(m))
		if with.size() > 1 or not first.is_empty() and _announces(first[0]):
			over.append(id)
	assert_array(over).contains_exactly_in_any_order(BEFORE_THE_RULE)


func _announces(m: Dictionary) -> bool:
	var words: Array = []
	for fx: Dictionary in m.get("on", {}).values():
		words.append_array(fx.get("announces", {}).keys())
	for part: Dictionary in NxBasics.parts(m):
		if part.effect == "announce":
			words.append_array(part.value.keys())
	return words.any(func(w: String) -> bool: return w in ANNOUNCED)


## Every word a mark or mastery uses, with those it does on announcing.
func _words_of(m: Dictionary) -> Array:
	var out: Array = []
	for fx: Dictionary in m.get("on", {}).values():
		out.append_array(fx.keys())
		out.append_array(fx.get("announces", {}).keys())
	for part: Dictionary in NxBasics.parts(m):
		if part.value is Dictionary:
			out.append_array(part.value.keys())
	return out
