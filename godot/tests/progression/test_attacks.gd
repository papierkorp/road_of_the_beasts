extends GdUnitTestSuite
## The attacks of a monster (docs/battle/monsters.md §1, §4): the content, the upgrades of its Strike and of its announced
## attack, and what its signature skill begins with.


func after_test() -> void:
	NxContent._loaded = false                                      # the species as their files have them


func test_the_content_is_sound() -> void:
	assert_array(NxContent.problems()).is_empty()
	var sp: NxMonster = NxContent.species(&"emberfang").duplicate()
	sp.ways.assign([{name = "Wrong", text = "", stats = ["luck"], wants = ["learn_nothing"]}])
	NxContent._species[&"emberfang"] = sp
	assert_int(NxContent.problems().size()).is_equal(2)


func test_strike_and_announced_attack_grow_alike_by_upgrades_alone() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var pool := NxDrawnTree._pools(sp)
		for x: Array in [[NxContent.strike(sp), "kin", 1], [NxContent.attack(sp), "elem", 2]]:
			if x[0] == &"":
				continue
			var card := func(choices: Array, stage: int) -> Dictionary:
				return NxBuild.unit(sp, stage, choices).skills.filter(func(c: Dictionary) -> bool: return c.id == x[0])[0]
			for stage in range(1, 5):                                  # no stage gives any
				assert_int(card.call([], stage).damage).override_failure_message("%s %s" % [id, x[0]]).is_equal(x[2] if x[0] != &"wail" else 1)      # Wail turns attacks besides
			var its: Array = (pool.up + pool.strong).filter(func(e: Dictionary) -> bool: return e.side == x[1])
			var damage := its.filter(func(e: Dictionary) -> bool: return e.node.effect == "damage")
			assert_int(damage.size()).override_failure_message(id).is_equal(2)
			assert_int(card.call(damage, 4).damage).is_equal(card.call([], 4).damage + 2)
			for e: Dictionary in its:                                  # every upgrade changes the attack it names, and no other
				assert_that(e.on).is_equal(x[0])
				assert_bool(card.call([e], 4) == card.call([], 4)).override_failure_message("%s: %s" % [id, e.name]).is_false()


func test_own_attacks_begin_like_the_strike_or_the_attack_of_an_element() -> void:
	for id in NxContent.species_ids():
		for c in NxBuild.unit(NxContent.species(id)).skills:
			if c.has("own") and NxContent.hits_at_once(c) and not NxBattle.past_cap(c):
				assert_int(c.damage).override_failure_message(id).is_equal(1)
			elif c.has("own") and c.kind in [&"surge", &"leap"]:
				assert_int(c.damage).override_failure_message(id).is_equal(2 if c.cost > 1 else 1)      # a cheap one less
	assert_int(NxContent.foreign_card(&"grassblades").damage).is_equal(1)


func test_the_two_arts_that_made_room() -> void:
	for id in NxContent.species_ids():
		var arts := NxContent.own_nodes(NxContent.species(id)).filter(func(n: Dictionary) -> bool: return String(n.id).begins_with("art_"))
		assert_bool(arts.any(func(n: Dictionary) -> bool: return n.id in ["art_sure", "art_stubborn"])).is_false()
