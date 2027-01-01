extends GdUnitTestSuite
## The pools (docs/battle/monsters.md §2 to §4): the content, what every Kin and every Element holds, and what no one of them does
## because it belongs to the own things.


func after_test() -> void:
	NxContent._loaded = false                                      # the species as their files have them


func test_the_content_is_sound() -> void:
	assert_array(NxContent.problems()).is_empty()
	var sp: NxMonster = NxContent.species(&"emberfang").duplicate()
	sp.first = &"push"
	sp.speed = 0
	NxContent._species[&"emberfang"] = sp
	assert_int(NxContent.problems().size()).is_equal(2)


func test_every_pool_has_a_mark_its_second_step_upgrades_passives_and_two_masteries() -> void:
	var names := {}
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var t := NxContent.tree(id)
		assert_str(t.special).is_not_empty()
		assert_bool(names.has(t.mark.name)).override_failure_message(t.mark.name).is_false()
		names[t.mark.name] = true
		var none: Array = NxMarks.BASIC.filter(func(b: StringName) -> bool: return not NxBasics.offered(id).has(b))
		assert_array(none).override_failure_message(id).is_equal({&"kin_aquatic": [&"push"], &"kin_stone": [&"surge", &"pull"], &"kin_spirit": [&"surge"]}.get(id, []))
		for b in NxBasics.offered(id):
			assert_bool(t.second.on.has(String(b))).override_failure_message("%s %s" % [id, b]).is_equal(not [id, b] in [[&"kin_beast", &"push"], [&"kin_flora", &"surge"]])
		assert_int(t.passives.size()).override_failure_message(id).is_greater(0)
	assert_int(names.size()).is_equal(17)


## The first attack is a Strike or a Surge with the mark of its own Kin or Element, and every pair of the two is there often.
func test_every_species_has_its_first_attack() -> void:
	var count := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var start := NxBasics.start(sp)
		assert_array([start[0].basic, start[0].pool]).override_failure_message(id).is_equal([sp.first, sp.kin if sp.first_mark == &"kin" else sp.element])
		assert_array(sp.trees).override_failure_message(id).contains([start[1].pool])
		assert_bool(start[1].basic == start[0].basic).override_failure_message(id).is_false()
		var both := "%s, %s" % [sp.first, sp.first_mark]
		count[both] = count.get(both, 0) + 1
	for both in ["strike, kin", "strike, elem", "surge, kin", "surge, elem"]:      # neither attack belongs to Kins or to Elements
		assert_int(count.get(both, 0)).override_failure_message(both).is_greater(20)


## Turn, Hold, stolen AP and Call belong to the own things: no Kin and no Element does them.
func test_what_belongs_to_the_own_things_is_in_no_pool() -> void:
	const NOT_THEIRS: Array[String] = ["hindering/hold", "hindering/steal", "statue/sooner"]
	for id in NxContent.kin_ids() + NxContent.element_ids():
		if NxContent.tree(id).apart:
			continue
		for n in NxBasics.nodes(id).filter(func(x: Dictionary) -> bool: return x.effect in ["card", "fx"]):
			for c in NxCategory.of(n):
				assert_bool(String(c) in NOT_THEIRS).override_failure_message("%s: %s" % [n.name, c]).is_false()


func test_own_attacks_begin_like_the_basic_ones() -> void:
	for id in NxContent.species_ids():
		var c := NxContent.own_card(NxContent.species(id))
		if NxContent.hits_at_once(c) and not NxBattle.past_cap(c):
			assert_int(c.damage).override_failure_message(id).is_equal(1)
		elif c.kind in [&"surge", &"leap"]:
			assert_int(c.damage).override_failure_message(id).is_between(1, 2)
