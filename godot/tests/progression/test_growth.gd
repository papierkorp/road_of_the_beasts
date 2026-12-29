extends GdUnitTestSuite
## How a monster and the tamer grow (docs/battle/monsters.md §3 to §7, docs/battle/tamer.md §2): the nodes of every
## branch, the price of a node by the home, masteries, the bond, what a lower rank takes back, and the fighter that comes
## of it.


func _grown(rank: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var g := Growth.fresh(&"emberfang", rng, rank)
	g.talent = 1
	return g


## A monster that has learned `ids`, whatever they cost.
func _who(species: StringName, ids: Array = [], rank := 15, nature: StringName = &"nature_brawler") -> Dictionary:
	var g := {species = species, talent = 1, nature = nature, specials = [], rank = rank, nodes = {}, bonds = {}, carried = []}
	for id: String in ids:
		g.nodes[id] = 0
	return g


func _open(g: Dictionary) -> Array:
	return Growth.open(g).map(func(x: Array) -> String: return x[1].id)


func _price(g: Dictionary, id: String) -> int:
	return Growth.price(Growth.all_nodes(g).filter(func(n: Dictionary) -> bool: return n.id == id)[0])


func _learn_all(g: Dictionary, branch: String, fits: Dictionary, most := 99) -> int:
	var done := 0
	for n in Growth.nodes(g, branch):
		if done < most and not n.get("mastery", false) and Growth.why_not(g, branch, n, fits) == "":
			Growth.learn(g, branch, n, fits)
			done += 1
	return done


func test_a_node_costs_by_what_it_does_and_in_a_cheaper_branch_a_step_pays_for_it() -> void:
	var g := _grown(15)
	assert_int(Growth.total(g)).is_equal(290)
	var n: Dictionary = Growth.nodes(g, "kin")[0]
	for helps: int in [1, 2]:
		Growth.empty(g, "kin")
		Growth.learn(g, "kin", n, {kin = ["ground", "landmark"].slice(0, helps)})
		assert_int(Growth.spent(g)).is_equal([0, 20, 15][helps])
	var who := _who(&"stoneward", [], 15, &"nature_drive")
	for want: Array in [["bedrock_up1", 20], ["upheaval_up1", 20], ["upheaval_up3", 20], ["shove_up1", 20], ["stat_hp_1", 8], ["stat_hp_2", 10], ["stat_ap_2", 45], ["stat_ap_3", 60], ["stat_movement_1", 18], ["stat_speed_10", 2], ["stat_speed_11", 3], ["stat_speed_99", 11], ["repertoire", 40], ["st_copies", 40], ["st_hits", 60], ["statue_mastery_stone", 0]]:
		assert_int(_price(who, want[0])).is_equal(want[1])
	for x in Growth.all_nodes(who):
		assert_bool(x.get("training", false) or Growth.price(x) == 0 or Growth.PRICES.has(Growth.price(x))).is_true()


func test_a_monster_has_one_mastery_of_all_its_branches_from_immortal_on() -> void:
	var masteries := func(g: Dictionary) -> Array: return _open(g).filter(NxContent.is_mastery)
	assert_array(masteries.call(_grown(11))).is_empty()
	var g := _grown(12)
	assert_int(masteries.call(g).size()).is_equal(8)                    # 2 of its own, 3 of its Kin, 3 of its stat branch
	var left := Growth.left(g)
	Growth.learn(g, "kin", Growth.nodes(g, "kin")[-1])
	assert_int(Growth.left(g)).is_equal(left)                           # it is free
	assert_array(masteries.call(g)).is_empty()
	Growth.empty(g, "kin")
	assert_int(masteries.call(g).size()).is_equal(8)
	g = _who(&"emberfang", ["own_mastery_1", "stat_mastery_hunt", "mastery_overrun"])      # a save with more keeps one
	Growth.trim(g)
	assert_int(Growth.masteries_of(g)).is_equal(1)


func test_what_is_gone_breaks_the_bond_and_every_point_comes_back() -> void:
	var g := _grown(15)
	var fits := {kin = ["ground"], element = ["zone"]}
	_learn_all(g, "element", {}, 1)                                     # learned in the wild: bound to nothing
	_learn_all(g, "kin", fits, 3)
	assert_array(Growth.broken(g, fits)).is_empty()
	assert_array(Growth.broken(g, {kin = ["ground", "landmark"], element = []})).is_empty()
	assert_array(Growth.broken(g, {kin = [], element = []})).is_equal(["kin"])
	Growth.empty(g, "kin")
	assert_int(Growth.spent(g)).is_equal(Growth.price(Growth.nodes(g, "element")[0]))
	assert_array(Growth.broken(g, {kin = [], element = []})).is_empty()


func test_a_free_mastery_stays_bound_when_the_world_is_loaded_or_the_build_changed() -> void:
	var g := _grown(15)
	Growth.learn(g, "kin", Growth.nodes(g, "kin")[-1], {kin = ["ground"]})
	Growth.trim(g)
	assert_array(Growth.broken(g, {kin = []})).is_equal(["kin"])
	Growth.change_build(g)
	Growth.change_build(g)
	assert_array(Growth.broken(g, {kin = []})).is_equal(["kin"])


func test_the_first_help_opens_a_branch_at_home_and_the_second_makes_it_cheaper() -> void:
	for branch in Growth.BRANCHES:
		var g := _grown(15)
		var keys: Array = Growth.HELP[branch].map(func(help: Array) -> String: return help[0])
		var n: Dictionary = Growth.nodes(g, branch).filter(func(x: Dictionary) -> bool: return not x.get("mastery", false) and String(x.needs) == "")[0]
		for shut: Array in [[], [keys[1]]]:                               # the second alone opens nothing
			assert_str(Growth.why_not(g, branch, n, {branch: shut})).starts_with("closed")
			assert_bool(Growth.helped(branch, {branch: shut})).is_false()
		assert_str(Growth.why_not(g, branch, n, {})).is_empty()           # a wild one has it open
		for has: int in [1, 2]:
			Growth.empty(g, branch)
			Growth.learn(g, branch, n, {branch: keys.slice(0, has)})
			assert_int(Growth.spent(g)).is_equal(Growth.price(n, has == 2))
			assert_array(Growth.broken(g, {branch: keys.slice(0, has)})).is_empty()
			assert_array(Growth.broken(g, {branch: []})).is_equal([branch])


func test_the_heart_opens_and_cheapens_every_branch_and_loosed_from_it_a_monster_forgets_everything() -> void:
	var g := _grown(15)
	var fits := Growth.all_helps()
	for branch in Growth.BRANCHES:
		assert_bool(not Growth.closed(branch, fits) and Growth.helped(branch, fits)).is_true()
	assert_str(Growth.why_one_build(g, fits)).is_empty()
	g.heart = true
	_learn_all(g, "element", {}, 1)
	_learn_all(g, "kin", fits, 2)
	Growth.change_build(g)
	_learn_all(g, "own", fits, 1)
	Growth.loose(g)
	assert_int(Growth.left(g)).is_equal(Growth.total(g))
	assert_bool(g.has("heart") or g.has("other") or not g.bonds.is_empty()).is_false()


func test_the_tamer_grows_by_the_same_points() -> void:
	var t := Growth.fresh_tamer()
	t.rank = 3
	assert_int(Growth.total(t)).is_equal(45)
	var n: Dictionary = Growth.nodes(t, "tamer").filter(func(x: Dictionary) -> bool: return x.effect != "passive" and int(x.tier) == 1 and String(x.needs) == "")[0]
	assert_str(Growth.why_not(t, "tamer", n, {})).is_equal("learn the skill first")
	t.skills.append(StringName(n.target))
	Growth.learn(t, "tamer", n, {tamer = ["stands"]})
	assert_int(Growth.left(t)).is_equal(30)


func test_a_lower_rank_takes_back_what_was_learned_last() -> void:
	var rng := RandomNumberGenerator.new()
	for seed_no in 3:
		rng.seed = seed_no
		for id in NxContent.species_ids():
			var g := Growth.random_monster(id, 15, rng)
			assert_int(Growth.left(g)).is_greater_equal(0)                  # drawn at random it never goes over
			assert_int(g.carried.size()).is_less_equal(Growth.slots(g))
			for rank: int in [9, 5, 0]:
				g.rank = rank
				Growth.trim(g)
				assert_int(Growth.left(g)).is_greater_equal(0)
				for n in Growth.all_nodes(g):
					assert_bool(g.nodes.has(n.id) and (int(n.get("tier", 1)) > Growth.stage(rank) or (String(n.needs) != "" and not g.nodes.has(n.needs)))).is_false()
		var t := Growth.random_tamer(15, rng, true)
		assert_int(Growth.left(t)).is_greater_equal(0)
		t.rank = 1
		Growth.trim(t)
		assert_int(t.skills.size()).is_less_equal(2)
		assert_int(t.carried.size()).is_less_equal(1)
		assert_int(Growth.left(t)).is_greater_equal(0)


func test_a_monster_starts_with_its_own_skill_the_attack_of_its_element_and_the_first_skill_of_its_kin() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var u := NxBuild.monster(_who(id, [], 0))
		var want: Array = [sp.signature, NxContent.attack(sp), NxContent.tree(sp.kin).skills[0]]
		if sp.element == &"":                                          # the Void has none
			want.remove_at(1)
		if NxContent.skill(sp.signature).kind == &"passive":           # what it is by itself is no card
			want.remove_at(0)
		assert_array(u.skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal(want)
		if sp.element != &"":
			var attack: Dictionary = u.skills.filter(func(c: Dictionary) -> bool: return c.has("elem"))[0]
			assert_that(attack.kind).is_equal(&"surge")
		var first: Array = _open(_who(id, [], 0)).filter(func(node: String) -> bool: return node.begins_with("learn_"))
		assert_array(first).is_equal([] if sp.element == &"" else ["learn_%s" % NxContent.tree(sp.element).skills[1]])      # the second skill of its Element, at once
		assert_bool(_open(_who(id, [], 0)).has("elem_statue")).is_false()      # every Element gives its Statue something, at Foundation
		assert_bool(_open(_who(id, [], 4)).has("elem_statue")).is_true()


func test_what_a_monster_is_by_itself_and_what_another_gets_of_it() -> void:
	var plain := NxBuild.monster(_who(&"emberfang"))
	var stone := NxBuild.monster(_who(&"stoneward", ["bedrock_up1", "bedrock_up2", "bedrock_up3"]))
	assert_int(stone.max_hp).is_equal(plain.max_hp + 11)
	assert_int(NxBuild.monster(_who(&"stormhorn")).speed).is_equal(plain.speed + 30)
	assert_int(NxBuild.monster(_who(&"magmascale")).max_ap).is_equal(plain.max_ap + 1)
	assert_int(NxBuild.monster(_who(&"mistray")).movement).is_equal(plain.movement + 3)
	assert_bool(NxBuild.monster(_who(&"windwraith", ["veil_up3"])).traits == ([&"veil", &"veilcall"] as Array[StringName])).is_true()
	var g := _who(&"emberfang", ["sp_bedrock", "sp_veil", "sp_hush"])
	g.specials = ["sp_bedrock", "sp_veil", "sp_hush"]
	var other := NxBuild.monster(g, true)
	assert_int(other.max_hp).is_equal(plain.max_hp + 3)                # weaker than its own
	assert_bool(other.traits.has(&"veil")).is_true()
	assert_bool(other.skills[-1].id == &"hush" and not other.skills[-1].has("own")).is_true()


func test_every_monster_starts_alike_and_its_own_branch_holds_the_nodes_for_its_copies() -> void:
	var its := func(id: StringName, nodes: Array) -> Array:
		var u := NxBuild.monster(_who(id, nodes))
		return [u.copies_start, u.copies, u.copy_rounds, u.max_hp, u.max_ap]
	for id: StringName in [&"cragboar", &"lancefin", &"razorcrow"]:
		assert_array(its.call(id, [])).is_equal([1, 1, 2, 1, 2])
	assert_array(its.call(&"lancefin", ["own_copies_1"]).slice(0, 3)).is_equal([1, 2, 2])
	assert_array(its.call(&"razorcrow", ["own_copies_1", "own_copies_2"]).slice(0, 3)).is_equal([1, 3, 2])
	assert_array(its.call(&"cragboar", ["own_copies_1", "own_copies_2"])).is_equal([1, 1, 1, 1, 2])
	assert_int(NxBuild.monster(_who(&"cragboar", ["own_copies_2", "st_hits", "statue_mastery_stone"])).statue_hits).is_equal(4)      # no limit
	assert_array(its.call(&"cragboar", ["st_copies"]).slice(0, 2)).is_equal([1, 2])      # Further Copy adds to it
	var rng := RandomNumberGenerator.new()
	for id in NxContent.species_ids():
		assert_bool(NxContent.species(id).kin != &"kin_swarm" or NxContent.species(id).company == &"flock").is_true()
		assert_bool(Growth.random_monster(id, 0, rng).nodes.has("own_copies_1")).is_true()      # a wild one shows what it is


func test_a_further_copy_costs_all_copies_hp_but_never_the_last() -> void:
	var hp := func(id: StringName, nodes: Array, trained: int) -> int:
		var u := NxBuild.monster(_who(id, nodes))
		u.max_hp = trained
		return NxBattle.copy_hp(u)
	assert_array([1, 2, 3, 6].map(func(n: int) -> int: return hp.call(&"lancefin", ["own_copies_1"], n))).is_equal([1, 1, 1, 4])
	assert_array([1, 5, 6].map(func(n: int) -> int: return hp.call(&"razorcrow", ["own_copies_1", "own_copies_2"], n))).is_equal([1, 1, 2])
	var second: Dictionary = NxContent.COMPANIES[&"pair"][0]
	assert_str(NxContent.node_text(second)).contains("2 HP less, at least 1")
	assert_array(NxCategory.of(second)).is_equal([&"statue/copies"])      # the price is no category


func test_a_loner_has_hp_for_its_copies_in_place_of_quick_call() -> void:
	var with: Array[StringName] = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for n in NxContent.nodes(sp).filter(func(o: Dictionary) -> bool: return o.id == "st_rounds"):
			assert_str(n.effect).is_equal("copy_hp" if sp.company == &"loner" else "copy_rounds")
			if sp.company == &"loner":
				with.append(id)
	assert_array(with).is_equal([&"abysskraken", &"cinderdrake", &"lavagolem", &"stormjiao", &"thunderroc", &"voidgazer"])
	assert_int(_price(_who(&"lavagolem"), "st_rounds")).is_equal(20)
	var plain := NxBuild.monster(_who(&"lavagolem"))
	assert_int(NxBattle.copy_hp(NxBuild.monster(_who(&"lavagolem", ["st_rounds", "statue_mastery_call"])))).is_equal(NxBattle.copy_hp(plain) + 8)


func test_every_node_has_a_category() -> void:
	var wrong: Array[String] = []
	var count := {}
	for row in NxCategory.everything():
		var its := NxCategory.of(row[0])
		if its.is_empty() or its.size() > 2:
			wrong.append("%s (%s): %s" % [row[0].name, row[1], its])
		for c in its:
			var part := StringName(String(c).get_slice("/", 1))
			if not BattleTerms.CATEGORIES.has(NxCategory.group(c)) or not BattleTerms.CATEGORIES[NxCategory.group(c)].parts.has(part):
				wrong.append("%s: no category %s" % [row[0].name, c])
		if not its.is_empty() and not row[2]:        # a part has to stand by the nodes of the monsters alone
			count[its[0]] = count.get(its[0], 0) + 1
	for group: StringName in BattleTerms.CATEGORIES:
		for part: StringName in BattleTerms.CATEGORIES[group].parts:
			if count.get(StringName("%s/%s" % [group, part]), 0) < 5:
				wrong.append("%s/%s holds fewer than 5 nodes" % [group, part])
	for id in NxContent.species_ids():               # what a monster can take is all sorted
		var sp := NxContent.species(id)
		for n in NxContent.nodes(sp, NxContent.natures()[0], NxContent.special_pool(sp).map(func(o: Dictionary) -> String: return o.id)):
			if NxCategory.of(n).is_empty():
				wrong.append("%s: %s" % [id, n.id])
	assert_array(wrong).is_empty()


func test_the_category_says_what_a_node_adds() -> void:
	var of := func(sp: StringName, id: String) -> Array:
		return NxCategory.of(NxContent.nodes(NxContent.species(sp)).filter(func(n: Dictionary) -> bool: return n.id == id)[0])
	assert_array(of.call(&"cragboar", "tuskcharge_up1")).is_equal([&"attack/damage"])
	assert_array(of.call(&"cragboar", "tuskcharge_up2")).is_equal([&"others/push"])
	assert_array(NxCategory.of(NxContent.skill_nodes(&"pounce", 1, true)[1])).is_equal([&"tempo/cheaper"])      # not Movement
	assert_array(NxCategory.of(NxContent.skill_nodes(&"stoneskin", 1, true)[0])).is_equal([&"tempo/ap"])         # its own word
	assert_array(of.call(&"sparkflies", "own_mastery_1")).is_equal([&"statue/copies", &"tempo/ap"])
	assert_array(NxContent.card(&"tuskcharge").category).is_equal([&"attack/announced", &"movement/runs"])


func test_a_second_larger_shape_needs_the_first() -> void:
	assert_bool(_open(_who(&"drownlily")).has("lilymoat_up2")).is_false()
	assert_bool(_open(_who(&"drownlily", ["lilymoat_up1"])).has("lilymoat_up2")).is_true()


func test_the_element_raises_what_a_monster_gives_its_statue_and_a_path_node_costs_more() -> void:
	var earth := _who(&"stoneward")                                # Earth: hits and a third Copy
	var plain := NxBuild.monster(earth)
	assert_array([plain.copies, plain.copies_start, plain.copy_rounds, plain.statue_hits]).is_equal([1, 1, 2, 1])
	var grown := NxBuild.monster(_who(&"stoneward", ["st_copies", "st_hits", "statue_mastery_stone"]))
	assert_array([grown.copies, grown.copies_start, grown.copy_rounds, grown.statue_hits]).is_equal([2, 1, 2, 3])
	assert_array(["st_copies", "st_hits"].map(func(id: String) -> int: return _price(earth, id))).is_equal([40, 60])
	var fire := _who(&"emberfang")                                 # Fire: more Copies, the next sooner
	assert_bool(_open(_who(&"emberfang", [], 0)).any(func(id: String) -> bool: return id.begins_with("st_"))).is_false()
	var quick := NxBuild.monster(_who(&"emberfang", ["own_copies_1", "st_copies", "statue_mastery_host", "st_rounds"]))
	assert_array([quick.copies, quick.copies_start, quick.copy_rounds, quick.statue_hits]).is_equal([3, 3, 1, 1])
	assert_int(NxBattle.copy_hp(NxBuild.monster(_who(&"emberfang", ["st_rounds", "statue_mastery_call"])))).is_equal(NxBattle.copy_hp(NxBuild.monster(fire)) + 5)      # Hale Call
	var all := Growth.all_nodes(fire).map(func(n: Dictionary) -> String: return n.id)
	assert_bool(all.has("st_hits") or all.has("st_moves")).is_false()           # two of the four paths, no more
	var open := _open(_who(&"stoneward", ["st_copies", "st_hits"]))
	assert_bool(open.has("statue_mastery_host") and open.has("statue_mastery_stone")).is_true()        # both paths walked
	assert_bool(_open(_who(&"stoneward", ["st_copies"])).has("statue_mastery_stone")).is_false()                 # it ends its path
	for el in NxContent.element_ids():                                          # every path starts below Immortal
		assert_int(NxContent.tree_nodes(el).filter(func(n: Dictionary) -> bool: return n.get("mastery", false)).size()).is_equal(2)


func test_every_branch_ends_in_a_choice_and_a_kin_and_an_element_teach_three_skills() -> void:
	for id in NxContent.kin_ids() + NxContent.element_ids():
		assert_int(NxContent.tree(id).skills.size()).is_equal(3)
	for id in NxContent.natures():
		assert_int(NxContent.stat_nodes(id).filter(func(n: Dictionary) -> bool: return n.get("mastery", false)).size()).is_equal(3)
	for id in NxContent.species_ids():
		var open := _open(_who(id))
		assert_bool(open.has("own_mastery_1") and open.has("own_mastery_2")).is_true()
		for n in NxContent.own_nodes(NxContent.species(id)):
			assert_str(NxContent.node_text(n)).is_not_empty()
	var hive := NxBuild.monster(_who(&"hivemite", ["own_mastery_2"]))      # an own mastery may raise the Statue, and do two things
	assert_array([hive.copies, hive.copy_rounds]).is_equal([2, 2])
	assert_bool(hive.skills.any(func(c: Dictionary) -> bool: return c.id == &"mitebite" and c.twists.has(&"splash"))).is_true()


## An own mastery with a hit for the Statue would leave Unbroken Stone, the mastery of the path of Stone, without a use.
func test_no_own_mastery_takes_the_place_of_unbroken_stone() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		if not NxContent.nodes(sp).any(func(n: Dictionary) -> bool: return n.id == "statue_mastery_stone"):
			continue
		for m: Dictionary in sp.masteries:
			for part: Dictionary in [m] + m.get("more", []):
				assert_str(part.effect).override_failure_message("%s: %s" % [id, m.name]).is_not_equal("statue_hits")


func test_a_monster_fights_with_what_it_carries_and_the_tamer_with_its_upgrades() -> void:
	var sp := NxContent.species(&"emberfang")
	var taught: Array = NxContent.tree(sp.kin).skills
	var g := _who(&"emberfang", taught.slice(1).map(func(id: StringName) -> String: return "learn_%s" % id), 5)
	assert_int(NxBuild.monster(g, true).skills.size()).is_equal(5)
	g.carried = [taught[2]]
	assert_array(NxBuild.monster(g).skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal([sp.signature, NxContent.attack(sp), taught[2]])
	var t := Growth.fresh_tamer(4)
	for n in NxContent.tamer_nodes():
		if n.effect == "uses" and t.skills.is_empty():
			Growth.learn_skill(t, StringName(n.target))
			t.nodes[n.id] = 20
			assert_int(NxBuild.tamer(t).skills[0].uses).is_equal(1 + int(n.value))
	assert_int(NxBuild.tamer(t).actions).is_equal(1)


func test_every_monster_starts_alike_and_trains_every_stat_as_often_as_its_points_allow() -> void:
	var stats := func(u: NxUnit) -> Array: return [u.max_hp, u.max_ap, u.movement, u.speed]
	assert_int(NxContent.natures().size()).is_equal(4)
	for id in NxContent.natures():
		var g := _who(&"emberfang", [], 0, id)
		assert_array(stats.call(NxBuild.monster(g))).is_equal([1, 2, 0, 1])
		for stat: StringName in NxContent.STATS:                       # all of them from the first stage on
			assert_bool(_open(g).has("stat_%s_1" % stat)).is_true()
			assert_bool(_open(g).has("stat_%s_2" % stat)).is_false()
			var cost := NxContent.stat_cost(id, stat)
			assert_array([_price(g, "stat_%s_1" % stat), _price(g, "stat_%s_2" % stat)]).is_equal([cost[0], cost[0] + cost[1] / cost[2]])
		for n in Growth.nodes(g, "stats"):
			if n.get("training", false):
				g.nodes[n.id] = 0
		assert_array(stats.call(NxBuild.monster(g))).is_equal([13, 5 if NxContent.tree(id).strengths.has(&"ap") else 4, 8, 100])
	var runner := _who(&"emberfang", [], 0, &"nature_runner")          # Movement and Speed: a talent gives a first step
	runner.talent = 2
	assert_array(stats.call(NxBuild.monster(runner))).is_equal([1, 2, 1, 1])
	runner.talent = 3
	assert_array(stats.call(NxBuild.monster(runner))).is_equal([1, 2, 1, 11])
	for n in Growth.nodes(runner, "stats"):                         # and it ends where the others end
		if n.get("training", false):
			runner.nodes[n.id] = 0
	assert_array(stats.call(NxBuild.monster(runner))).is_equal([13, 4, 8, 100])


func test_speed_is_trained_point_by_point() -> void:
	var g := _who(&"emberfang", [], 15, &"nature_runner")
	assert_int(Growth.price_of(Growth.next_trainings(g, &"speed", 40))).is_equal(60)
	assert_int(Growth.price_of(Growth.next_trainings(g, &"speed", 40), true)).is_equal(45)      # taken off the sum
	for n in Growth.next_trainings(g, &"speed", 29):
		Growth.learn(g, "stats", n)
	assert_int(NxBuild.monster(g).speed).is_equal(30)
	assert_int(Growth.spent(g)).is_equal(38)


func test_two_builds_spend_the_same_points_and_need_a_home_that_fits() -> void:
	var fits := {kin = ["ground", "landmark"], element = ["zone", "grade"]}
	var g := _grown(5)
	assert_str(Growth.why_one_build(g, fits)).is_empty()
	assert_str(Growth.why_one_build(g, {})).is_empty()                 # the setup has no home to ask
	assert_str(Growth.why_one_build(g, {kin = ["ground", "landmark"], element = ["zone"]})).is_equal("needs a zone of grade 2 or more")
	assert_str(Growth.why_one_build(g, {special = []})).is_not_empty()
	assert_str(Growth.why_one_build(Growth.fresh_tamer(), {})).is_not_empty()
	_learn_all(g, "kin", fits, 2)
	var first: Dictionary = g.nodes.duplicate()
	Growth.change_build(g)
	assert_array([g.build, g.nodes.size(), Growth.left(g)]).is_equal([1, 0, Growth.total(g)])
	_learn_all(g, "element", fits, 1)
	Growth.change_build(g)
	assert_that(g.nodes).is_equal(first)
	assert_bool(g.bonds.has("kin") and not g.bonds.has("element")).is_true()
	Growth.change_build(g)
	assert_int(g.nodes.size()).is_equal(1)


func test_the_special_branch_holds_own_skills_of_others_without_upgrades() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var pool := NxContent.special_pool(sp)
		assert_bool(pool.any(func(n: Dictionary) -> bool: return StringName(n.target) == sp.signature)).is_false()
		assert_bool(pool.all(func(n: Dictionary) -> bool: return n.effect in ["learn", "gift"] and int(n.tier) == NxContent.SPECIAL_STAGE)).is_true()
	assert_bool(NxBuild.monster(_who(&"cinderwasps", ["kin_passive"])).traits.has(&"brood")).is_true()
	var beast := NxBuild.monster(_who(&"emberfang", ["learn_stoke", "learn_drive"]), true)
	assert_array(beast.skills.map(func(c: Dictionary) -> bool: return c.kin)).is_equal([false, false, true, true, false])
	assert_array(beast.skills.map(func(c: Dictionary) -> bool: return c.first or c.special)).is_equal([false, false, true, true, false])


func test_a_save_from_before_the_pool_changed_draws_its_special_branch_anew() -> void:
	var g := _who(&"emberfang", ["sp_spark"])
	g.specials = ["sp_spark", "sp_edge", "spm_drive"]
	g.carried = [&"spark", &"maul"]
	Growth.trim(g)
	assert_int(NxContent.special_nodes(g.specials).size()).is_equal(3)
	assert_bool(g.nodes.is_empty()).is_true()
	assert_array(g.carried).is_equal([&"maul"])


func test_a_save_from_before_the_stat_branches_changed_gets_one_of_them() -> void:
	var g := _who(&"emberfang", ["hale"], 3, &"nature_balanced")
	Growth.trim(g)
	assert_bool(NxContent.natures().has(g.nature) and g.nodes.is_empty()).is_true()


func test_a_training_without_the_one_before_it_is_given_back() -> void:
	var g := _who(&"emberfang", [], 15)
	g.nodes = {"stat_hp_2" = 13, "stat_hp_3" = 16, "stat_speed_1" = 1, "stat_speed_2" = 6}      # the last was paid when it gave 5
	Growth.trim(g)
	assert_array(g.nodes.keys()).is_equal(["stat_speed_1"])


func test_every_mastery_and_the_skill_slot_open_at_immortal() -> void:
	for branch in Growth.BRANCHES:
		for n in Growth.nodes(_who(&"emberfang"), branch):
			if n.get("mastery", false) or n.effect == "slot":
				assert_int(int(n.tier)).is_equal(4)


func test_the_branch_of_ap_makes_nothing_else_cheap_and_the_others_two_stats() -> void:
	for id in NxContent.natures():
		var strengths := NxContent.tree(id).strengths
		assert_bool(strengths == ([&"ap"] as Array[StringName]) or (strengths.size() == 2 and not strengths.has(&"ap"))).is_true()
	var drive := _who(&"emberfang", [], 0, &"nature_drive")            # one strength: a talent gives one step, no more
	for talent: int in [2, 3]:
		drive.talent = talent
		assert_int(NxBuild.monster(drive).max_ap).is_equal(3)
