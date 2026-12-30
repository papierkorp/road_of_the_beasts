extends GdUnitTestSuite
## The attacks of a monster in its growth (docs/battle/monsters.md §1, §6): what it knows from the start, that it carries
## one at least, the upgrades of its Strike, the ways written down for it.

const LAST := 15
## What a species may know from the start.
const STARTS := [[&"strike", &"announced"], [&"strike"], [&"announced"]]


func after_test() -> void:
	NxContent._loaded = false                                      # the species as their files have them


func _who(species: StringName, ids: Array = [], rank := LAST) -> Dictionary:
	var g := {species = species, talent = 3, specials = [], rank = rank, nodes = {}, bonds = {}, carried = []}
	var wrong: Array[String] = []
	for id: String in ids:
		Growth._take(g, id, wrong)
	assert_array(wrong).is_empty()
	return g


func _starts(species: StringName, attacks: Array) -> NxMonster:
	var sp: NxMonster = NxContent.species(species).duplicate()
	sp.attacks.assign(attacks)
	NxContent._species[species] = sp
	return sp


func _ids(g: Dictionary, all := false) -> Array:
	return NxBuild.monster(g, all).skills.map(func(c: Dictionary) -> StringName: return c.id)


func _card(g: Dictionary, id: StringName) -> Dictionary:
	return NxBuild.monster(g, true).skills.filter(func(c: Dictionary) -> bool: return c.id == id)[0]


func _attacks(g: Dictionary) -> int:
	return _ids(g).filter(func(id: StringName) -> bool: return NxContent.attacks(NxContent.species(g.species)).has(id)).size()


func test_the_content_is_sound() -> void:
	assert_array(NxContent.problems()).is_empty()
	_starts(&"emberfang", [])
	assert_int(NxContent.problems().size()).is_greater(0)


func test_what_a_species_knows_from_the_start_and_what_it_can_learn() -> void:
	for start: Array in STARTS:
		_starts(&"emberfang", start)
		var g := _who(&"emberfang", [], 0)
		var want: Array = [&"roar"]
		if start.has(&"announced"):
			want.append(&"blaze")
		if start.has(&"strike"):
			want.append(&"teardown")
		assert_array(_ids(g)).is_equal(want)
		for x: Array in [["learn_teardown", &"strike", "kin", "strike_up1"], ["learn_blaze", &"announced", "element", "elem_up1"]]:
			var nodes := Growth.nodes(g, x[2])
			assert_bool(nodes.any(func(n: Dictionary) -> bool: return n.id == x[0])).is_equal(not start.has(x[1]))
			assert_bool(Growth.major(x[0])).is_false()
			var up: Dictionary = nodes.filter(func(n: Dictionary) -> bool: return n.id == x[3])[0]
			var able := Growth.cards_for(g, up).has(String(x[0]).trim_prefix("learn_"))
			assert_bool(able).is_equal(start.has(x[1]))            # an upgrade needs the skill it goes on
		if start.size() == 1:
			var other := "learn_blaze" if start.has(&"strike") else "learn_teardown"
			var seen := false
			for draw in 60:
				g.draw_seed = draw
				seen = seen or Growth.offers(g, "Minor").any(func(o: Array) -> bool: return o[1].id == other)
			assert_bool(seen).is_true()
			g = _who(&"emberfang", [other], 0)
			assert_array(_ids(g)).contains_exactly_in_any_order([&"roar", &"teardown", &"blaze"])
			assert_bool(_card(g, &"teardown").strike and _card(g, &"blaze").elem).is_true()
			g.carried = [StringName(other.trim_prefix("learn_"))]
			Growth.forget(g, "kin" if other == "learn_teardown" else "element", other)
			assert_int(_attacks(g)).is_equal(1)                    # what it knew from the start is there again


func test_every_way_to_get_a_monster_holds_with_any_start() -> void:
	var rng := RandomNumberGenerator.new()
	for start: Array in STARTS:
		for id: StringName in NxContent.tried_ids() + ([&"voidgazer"] as Array[StringName]):
			if NxContent.species(id).element == &"" and start != STARTS[1]:
				continue                                           # the Void has no announced attack to know
			var sp := _starts(id, start)
			for rank in [0, 2, 11]:
				var wild := Growth.random_monster(id, rank, rng)
				var hatched := Growth.fresh(id, rng, rank)
				for g: Dictionary in [wild, hatched]:
					assert_int(_attacks(g)).override_failure_message("%s %s %d" % [id, start, rank]).is_greater_equal(1)
					assert_int(_ids(g).size()).is_less_equal(Growth.active_limit(g))
				assert_int(Growth.points_left(wild)).is_equal(0)
				assert_bool(Growth.left(wild) == 0 or Growth.open(wild).is_empty()).is_true()      # a choice waits while nothing could work
				wild.rank = 0
				Growth.trim(wild)
				assert_int(_attacks(wild)).is_greater_equal(1)
				Growth.change_build(hatched)
				Growth.loose(hatched)
				assert_int(_attacks(hatched)).is_greater_equal(1)
			for k in sp.ways.size():
				for rank in [0, 1, 4]:
					var g := _who(id, [], rank)
					Growth.follow(g, k)
					var its: StringName = NxContent.strike(sp) if k == 0 else NxContent.attack(sp)
					assert_bool(_ids(g).has(its)).override_failure_message("%s way %d %s %d" % [id, k, start, rank]).is_true()
	assert_array(NxContent.problems()).is_empty()


func test_the_first_way_is_a_hunter_with_a_grown_strike_the_second_strikes_statues() -> void:
	for id in NxContent.tried_ids():
		var sp := NxContent.species(id)
		for k in 2:
			var g := _who(id)
			Growth.follow(g, k)
			var its := NxContent.strike(sp) if k == 0 else NxContent.attack(sp)
			assert_that(StringName(sp.ways[k].carried[0])).is_equal(its)
			assert_int(g.nodes.values().count(String(its))).override_failure_message("%s %d" % [id, k]).is_greater_equal(2 if k == 0 else 1)
			for sk: String in sp.ways[k].carried:
				assert_bool(_ids(g).has(StringName(sk))).override_failure_message("%s %d carries %s" % [id, k, sk]).is_true()
			if k == 0:
				assert_int(_card(g, its).damage).is_equal(3)


func test_it_carries_a_strike_an_announced_attack_or_both() -> void:
	var g := _who(&"emberfang", ["learn_maul", "learn_pounce", "learn_blaze"])
	for pair: Array in [[[&"teardown"], [&"roar", &"teardown"]], [[&"blaze", &"maul"], [&"roar", &"blaze", &"maul"]], [[&"blaze", &"teardown"], [&"roar", &"blaze", &"teardown"]]]:
		g.carried = pair[0]
		Growth.trim(g)
		assert_array(_ids(g)).contains_exactly_in_any_order(pair[1])
	assert_bool(Growth.last_attack(g, [&"teardown", &"maul"], &"teardown")).is_true()
	assert_bool(Growth.last_attack(g, [&"teardown", &"maul"], &"maul")).is_false()
	assert_bool(Growth.last_attack(g, [&"teardown", &"blaze"], &"teardown")).is_false()
	g.carried = [&"maul", &"pounce"]                               # a save from before an attack was a choice
	Growth.trim(g)
	assert_array(g.carried).is_equal([&"blaze", &"maul", &"pounce"])
	g = _who(&"emberfang", ["learn_maul", "learn_pounce"], 2)      # no room: the last one goes
	g.carried = [&"maul", &"pounce"]
	Growth.trim(g)
	assert_array(g.carried).is_equal([&"teardown", &"maul"])


func test_strike_and_announced_attack_grow_alike_by_upgrades_alone() -> void:
	assert_array(["strike_up1", "strike_up2", "strike_up3", "elem_up2", "elem_up3", "elem_up4"].map(Growth.major)).is_equal([false, true, false, false, true, false])
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		if not NxContent.tried_ids().has(id) and id != &"voidgazer":
			continue
		for x: Array in [[NxContent.strike(sp), "strike", &"strike_up1", "strike_up2", "strike_up3", 1], [NxContent.attack(sp), "announced", &"elem_up2", "elem_up3", "elem_up4", 2]]:
			if x[0] == &"":
				continue
			var first: Array = [] if sp.attacks.has(StringName(x[1])) else ["learn_" + x[0]]
			for rank: int in [0, 3, 7, 11, LAST]:                      # no stage gives any
				assert_int(_card(_who(id, first, rank), x[0]).damage).override_failure_message("%s %s" % [id, x[0]]).is_equal(NxContent.card(x[0]).damage)
			assert_int(NxContent.card(x[0]).damage).is_equal(x[5] if x[0] != &"wail" else 1)      # Wail turns attacks besides
			var its := _who(id, first)
			var start: int = _card(its, x[0]).damage
			for up: String in [x[2], x[3], x[4]]:
				Growth._take(its, "%s@%s" % [up, x[0]], [])
			assert_int(_card(its, x[0]).damage).is_equal(start + 2)
			assert_int(its.nodes.values().count(String(x[0]))).is_equal(3)
			for branch in ["kin", "element"]:
				for n in Growth.nodes(its, branch):
					if n.has("pool"):
						assert_bool(Growth.cards_for(its, n).has(String(x[0]))).is_false()      # three on one skill at most
	var g := _who(&"emberfang", [], 2)
	for n in Growth.nodes(g, "kin"):
		if n.id == "strike_up3":
			assert_str(Growth.why_not(g, "kin", n)).is_equal("from Foundation")
	for x: Array in [[&"razorgrass", ["learn_thornwhip"], ["grassblades", "thornwhip"]], [&"emberfang", [], ["teardown"]]]:
		g = _who(x[0], x[1])
		for n in Growth.nodes(g, "kin"):
			if n.id in ["strike_up2", "strike_up3"]:
				assert_array(Growth.cards_for(g, n)).is_equal(x[2])      # an own attack at once too, an announced one not


func test_own_attacks_begin_like_the_strike_or_the_attack_of_an_element() -> void:
	for id in NxContent.species_ids():
		for c in NxBuild.monster(_who(id)).skills:
			if c.has("own") and NxContent.hits_at_once(c) and not NxBattle.past_cap(c):
				assert_int(c.damage).override_failure_message(id).is_equal(1)
			elif c.has("own") and c.kind in [&"surge", &"leap"]:
				assert_int(c.damage).override_failure_message(id).is_equal(2 if c.cost > 1 else 1)      # a cheap one less
	var g := _who(&"emberfang", [])
	g.specials = ["sp_grassblades"]
	Growth._take(g, "sp_grassblades", [])
	assert_int(_card(g, &"grassblades").damage).is_equal(1)


func test_every_species_starts_with_one_attack_and_some_with_the_kind_they_have_already() -> void:
	var strikes := 0
	var same := {&"strike": 0, &"announced": 0}
	var own := 0
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		assert_int(sp.attacks.size()).is_equal(1)
		strikes += int(sp.attacks[0] == &"strike")
		var s := NxContent.skill(sp.signature)
		var kind: StringName = &"announced" if s.kind in [&"surge", &"leap"] else &"strike" if s.kind in NxContent.BLOW_KINDS and s.category.has(&"attack/at_once") else &""
		if kind != &"" and sp.element != &"":
			own += 1
			same[kind] += int(sp.attacks[0] == kind)
	assert_array([strikes, same[&"strike"], same[&"announced"]]).is_equal([72, 10, 10])
	assert_int(own).is_between(55, 66)


func test_the_two_arts_that_made_room() -> void:
	for id in NxContent.species_ids():
		var arts := NxContent.own_nodes(NxContent.species(id)).filter(func(n: Dictionary) -> bool: return String(n.id).begins_with("art_"))
		assert_bool(arts.any(func(n: Dictionary) -> bool: return n.id in ["art_sure", "art_stubborn"])).is_false()
