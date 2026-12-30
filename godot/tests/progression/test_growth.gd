extends GdUnitTestSuite
## How a monster and the tamer grow (docs/battle/monsters.md, docs/battle/tamer.md §2): points and slots, the pools and
## their upgrades that go on a skill of one's choice, the one foreign entry, the bond to the home, what a lower rank takes
## back, the ways written down, and the fighter that comes of it.

const LAST := 15


## A monster of `rank` that has learned nothing; `ids`: "node" or "node@skill" each, learned as far as they can be.
func _who(species: StringName, ids: Array = [], rank := LAST) -> Dictionary:
	var g := {species = species, talent = 1, specials = [], rank = rank, nodes = {}, bonds = {}, carried = []}
	var wrong: Array[String] = []
	for id: String in ids:
		Growth._take(g, id, wrong)
	assert_array(wrong).is_empty()
	return g


func _node(g: Dictionary, id: String) -> Array:
	for branch in Growth.branches(g):
		for n in Growth.nodes(g, branch):
			if n.id == id:
				return [branch, n]
	return []


func _why(g: Dictionary, id: String, fits := {}) -> String:
	return Growth.why_not(g, _node(g, id)[0], _node(g, id)[1], fits)


func _learn(g: Dictionary, id: String, fits := {}, card := "") -> void:
	Growth.learn(g, _node(g, id)[0], _node(g, id)[1], fits, card)


func _skill(g: Dictionary, id: StringName) -> Dictionary:
	return NxBuild.monster(g, true).skills.filter(func(c: Dictionary) -> bool: return c.id == id)[0]


func test_sixteen_rewards_and_three_breakthroughs() -> void:
	assert_int(Growth.max_rank()).is_equal(15)
	var minor := 0
	var big := 0
	var stats := 0
	for rank in 16:
		var g := _who(&"emberfang", [], rank)
		match rank % 4:
			0, 2: minor += 1
			1: stats += 1
			3: big += 1
		assert_array([Growth.remaining(g, false), Growth.remaining(g, true), Growth.points(g)]).is_equal([minor, big, stats])
		assert_int(Growth.total(g)).is_equal(minor + big)
		assert_int(NxBuild.monster(g).max_ap).is_equal(2 if rank < 7 else 3)
		assert_int(Growth.active_limit(g) + Growth.passive_limit(g)).is_equal(4 + mini(3, big))
	assert_str(Growth.rank_name(3)).is_equal("Foundation Breakthrough")
	assert_str(Growth.rank_name(15)).is_equal("Immortal Peak")
	assert_str(_why(_who(&"emberfang", [], 2), "kin_passive")).is_equal("no Major left")


func test_training_draw_is_stable_and_uses_talent_and_home() -> void:
	var g := _who(&"emberfang", [], 1)
	assert_int(Growth.offers(g, "Training").size()).is_equal(2)
	g.talent = 3
	var first := Growth.offers(g, "Training")
	assert_int(first.size()).is_equal(4)
	assert_array(Growth.offers(g, "Training")).is_equal(first)
	assert_int(Growth.offers(g, "Training", {training_bonus = true}).size()).is_equal(5)
	_learn(g, "stat_conditioning_1")
	assert_int(Growth.points_left(g)).is_equal(0)
	assert_int(NxBuild.monster(g).max_hp).is_equal(6)
	g.rank = LAST
	g.extra_training = 9
	assert_int(Growth.points(g)).is_equal(6)
	assert_str(_why(g, "stat_conditioning_2")).is_empty()
	assert_str(_why(g, "stat_conditioning_3")).starts_with("needs")
	_learn(g, "stat_discipline_1")
	assert_int(NxBuild.monster(g).max_ap).is_equal(4)


func test_profile_is_permanent_and_hatching_can_target_it() -> void:
	var rng := RandomNumberGenerator.new()
	assert_array(Training.weights(NxContent.species(&"cragboar"))).is_equal([50, 20, 10, 20])
	assert_array(Training.weights(NxContent.species(&"dustvulture"))).is_equal([15, 50, 20, 15])
	for i in 4:
		var g := Growth.fresh(&"cragboar", rng, LAST, i, 100)
		Growth.change_build(g)
		Growth.loose(g)
		assert_int(g.profile).is_equal(i)
		assert_int(Growth.total(g)).is_equal(12)


func test_an_upgrade_of_a_pool_goes_on_a_skill_of_ones_choice_two_on_one_at_most() -> void:
	var g := _who(&"emberfang", ["learn_maul"])
	assert_array(Growth.cards_for(g, _node(g, "elem_up3")[1])).is_equal(["roar", "blaze"])      # both announced attacks
	assert_array(Growth.cards_for(g, _node(g, "kin_up1")[1])).is_equal(["maul"])
	_learn(g, "learn_pounce")
	assert_array(Growth.cards_for(g, _node(g, "kin_up1")[1])).is_equal(["maul", "pounce"])
	_learn(g, "elem_up3", {}, "roar")
	assert_array([_skill(g, &"roar").damage, _skill(g, &"blaze").damage]).is_equal([4, 3])
	_learn(g, "elem_up2", {}, "roar")
	assert_that(_skill(g, &"roar").shape).is_equal(&"line2")
	assert_array(Growth.cards_for(g, _node(g, "elem_up1")[1])).is_equal(["blaze"])      # the roar has its two
	assert_str(_why(g, "own_up1")).is_equal("this skill has its 2 upgrades")


func test_every_upgrade_fits_a_skill_of_nearly_every_monster_and_changes_it() -> void:
	var none := 0
	var all := 0
	for id in NxContent.species_ids():
		for branch in ["kin", "element"]:
			for n in Growth.nodes(_who(id), branch):
				if not n.has("pool"):
					continue
				all += 1
				var g := _who(id)
				if branch == "kin" and id != &"voidgazer":
					_learn(g, "learn_" + String(NxContent.first_skill(NxContent.species(id))))
				var on := Growth.cards_for(g, n)
				none += int(on.is_empty())
				for card in on:
					var before := _skill(g, StringName(card))
					var h: Dictionary = g.duplicate(true)
					Growth.learn(h, branch, n, {}, card)
					assert_bool(_skill(h, StringName(card)) == before).override_failure_message("%s: %s on %s" % [id, n.name, card]).is_false()
	assert_int(none * 20).is_less(all)


func test_a_monster_has_one_foreign_entry_by_its_talent_or_a_lotus_pool() -> void:
	var g := _who(&"emberfang")
	g.specials = ["sp_veil", "sp_hush"]
	_learn(g, "sp_hush")
	assert_bool(_skill(g, &"hush").has("own")).is_false()
	assert_str(_why(g, "sp_veil")).is_equal("it has its foreign entry")
	Growth.forget(g, "special", "sp_hush")
	_learn(g, "sp_veil")
	assert_bool(NxBuild.monster(g).traits.has(&"veil")).is_true()
	Growth.forget(g, "special", "sp_veil")
	var fits := {special = [&"elem_water"]}                        # the pool stands in the zone of Water
	Growth.at_home(g, fits)
	_learn(g, "lotus_elem_water_ebb", fits)
	assert_str(_why(g, "sp_veil", fits)).is_equal("it has its foreign entry")
	assert_bool(NxBuild.monster(g, true).skills.any(func(c: Dictionary) -> bool: return c.id == &"ebb")).is_true()
	assert_array(Growth.broken(g, fits)).is_empty()
	assert_array(Growth.broken(g, {special = []})).is_equal(["special"])
	Growth.empty(g, "special")
	assert_int(Growth.spent(g)).is_equal(0)
	Growth.at_home(g, {special = [&"elem_fire"]})                  # its own Element: nothing foreign
	assert_int(Growth.nodes(g, "special").size()).is_equal(2)
	for talent in [1, 2, 3]:
		assert_int(Growth.random_specials(NxContent.species(&"emberfang"), RandomNumberGenerator.new(), talent).size()).is_equal(talent)


func test_the_mastery_opens_at_immortal() -> void:
	assert_str(_why(_who(&"emberfang", [], 10), "own_mastery")).is_equal("from Immortal")
	assert_str(_why(_who(&"emberfang", [], 11), "own_mastery")).is_empty()


func test_what_is_taken_out_costs_nothing_and_takes_the_upgrades_of_its_skill_along() -> void:
	var g := _who(&"emberfang", ["learn_pounce", "kin_up1@pounce", "elem_up3@blaze"])
	g.carried = [&"pounce"]
	Growth.forget(g, "kin", "learn_pounce")
	assert_array(g.nodes.keys()).is_equal(["elem_up3"])
	assert_array(g.carried).is_empty()
	assert_int(Growth.left(g)).is_equal(11)


func test_flex_slot_can_change_without_erasing_skills() -> void:
	var g := _who(&"emberfang", ["kin_passive", "elem_statue", "art_eager"])
	Growth.at_home(g, {harmony = 1})
	assert_int(Growth.active_limit(g)).is_equal(6)
	g.flex_passive = true
	assert_int(Growth.passives(g).size()).is_equal(3)
	Growth.at_home(g, {harmony = 0})
	assert_int(Growth.passives(g).size()).is_equal(2)
	assert_int(g.nodes.size()).is_equal(3)


func test_what_is_gone_breaks_the_bond_and_the_slots_are_free_again() -> void:
	var g := _who(&"emberfang", ["elem_up3@blaze"])                # learned in the wild: bound to nothing
	var fits := {kin = ["ground"], element = ["zone"]}
	_learn(g, "learn_pounce", fits)
	_learn(g, "kin_passive", fits)
	assert_array(Growth.broken(g, fits)).is_empty()
	assert_array(Growth.broken(g, {kin = ["ground"], element = []})).is_empty()
	assert_array(Growth.broken(g, {kin = [], element = []})).is_equal(["kin"])
	Growth.trim(g)
	Growth.change_build(g)
	Growth.change_build(g)
	assert_array(Growth.broken(g, {kin = []})).is_equal(["kin"])
	Growth.empty(g, "kin")
	assert_int(Growth.spent(g)).is_equal(1)
	assert_array(Growth.broken(g, {kin = [], element = []})).is_empty()


func test_one_help_opens_a_pool_at_home_and_a_wild_one_has_every_pool_open() -> void:
	for branch: String in Growth.HELP:
		var g := _who(&"emberfang")
		var n := Growth.nodes(g, branch)[0]
		assert_str(Growth.why_not(g, branch, n, {branch: []})).is_equal("needs %s" % Growth.HELP[branch][1])
		assert_str(Growth.why_not(g, branch, n, {})).is_empty()
		var help := {branch: [Growth.HELP[branch][0]]}
		Growth.learn(g, branch, n, help)
		assert_array(Growth.broken(g, help)).is_empty()
		assert_array(Growth.broken(g, {branch: []})).is_equal([branch])


func test_the_heart_opens_everything_and_loosed_from_it_a_monster_forgets_everything() -> void:
	var g := _who(&"emberfang")
	var fits := Growth.all_helps()
	for branch in Growth.BRANCHES:
		assert_bool(Growth.closed(branch, fits)).is_false()
	assert_int(Growth.total(g, fits)).is_equal(12)
	assert_str(Growth.why_one_build(g, fits)).is_empty()
	g.heart = true
	_learn(g, "learn_stoke", fits)
	Growth.change_build(g)
	_learn(g, "kin_passive", fits)
	Growth.loose(g)
	assert_array([Growth.spent(g), Growth.total(g)]).is_equal([0, 12])
	assert_bool(g.has("heart") or g.has("other") or not g.bonds.is_empty()).is_false()


func test_the_tamer_grows_by_rises_and_a_skill_is_one() -> void:
	var t := Growth.fresh_tamer(3)
	assert_int(Growth.total(t)).is_equal(4)
	var n: Dictionary = Growth.nodes(t, "tamer").filter(func(x: Dictionary) -> bool: return x.effect != "passive" and int(x.tier) == 1 and String(x.needs) == "")[0]
	assert_str(Growth.why_not(t, "tamer", n, {})).is_equal("learn the skill first")
	Growth.learn_skill(t, StringName(n.target))
	assert_array(t.carried).is_equal([StringName(n.target)])
	Growth.learn(t, "tamer", n)
	assert_int(Growth.left(t)).is_equal(2)
	assert_str(Growth.why_no_skill(t, StringName(n.target))).is_equal("learned")
	assert_int(Growth.left(t, {harmony = 2})).is_equal(4)          # what the Pavilion gives


func test_a_lower_rank_takes_back_what_was_learned_last() -> void:
	var rng := RandomNumberGenerator.new()
	for id in NxContent.species_ids():
		var g := Growth.random_monster(id, LAST, rng)
		assert_array([Growth.left(g), Growth.points_left(g)]).override_failure_message(id).is_equal([0, 0])
		assert_int(NxBuild.monster(g).skills.size()).is_between(2, Growth.CARDS)
		for rank: int in [4, 1, 0]:
			g.rank = rank
			Growth.trim(g)
			assert_bool(Growth.left(g) >= 0 and Growth.points_left(g) >= 0).is_true()
			for card: String in g.nodes.values():
				assert_bool(card == "" or NxBuild.monster(g, true).skills.any(func(c: Dictionary) -> bool: return String(c.id) == card)).is_true()
	var t := Growth.random_tamer(LAST, rng, true)
	assert_int(Growth.left(t)).is_greater_equal(0)
	t.rank = 0
	Growth.trim(t)
	assert_int(t.carried.size()).is_less_equal(1)
	assert_int(Growth.left(t)).is_greater_equal(0)


func test_a_monster_stores_more_than_it_carries() -> void:
	var rng := RandomNumberGenerator.new()
	for id in NxContent.species_ids():
		var g := Growth.fresh(id, rng, LAST)
		Growth.spend(g, rng)
		assert_int(NxBuild.monster(g).skills.size()).is_less_equal(Growth.active_limit(g))
		for skill in Growth.used_skills(g):
			assert_bool(NxBuild.monster(g, true).skills.any(func(c: Dictionary) -> bool: return c.id == skill)).override_failure_message(id).is_true()


func test_a_monster_starts_with_two_skills_including_an_attack() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var want: Array = [sp.signature, NxContent.attack(sp)]
		if sp.element == &"":                                          # the Void has none
			want[1] = NxContent.first_skill(sp)
		if NxContent.skill(sp.signature).kind == &"passive":           # what it is by itself is no card
			want.remove_at(0)
		var u := NxBuild.monster(_who(id, [], 0))
		assert_array(u.skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal(want)
		assert_int(u.copies).is_equal(1)
		assert_int(sp.hp).is_between(3, 5)


func test_every_species_has_base_speed_and_reflexes_can_raise_it() -> void:
	var seen := {}
	for id in NxContent.species_ids():
		assert_int(NxContent.species(id).speed).override_failure_message(id).is_between(1, 100)
		seen[NxContent.species(id).speed] = true
	assert_int(seen.size()).is_greater(10)
	var g := _who(&"cragboar", [], 1)
	_learn(g, "stat_reflexes_1")
	assert_int(NxBuild.monster(g).speed).is_equal(19)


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
			if count.get(StringName("%s/%s" % [group, part]), 0) < 1:
				wrong.append("%s/%s holds no node" % [group, part])
	for id in NxContent.species_ids():               # what a monster can take is all sorted
		for n in NxContent.nodes(NxContent.species(id), NxContent.special_pool(NxContent.species(id)).map(func(o: Dictionary) -> String: return o.id)):
			if NxCategory.of(n).is_empty() or NxContent.node_text(n) == "":
				wrong.append("%s: %s" % [id, n.id])
	assert_array(wrong).is_empty()


func test_the_presets_fill_their_rewards_and_differ() -> void:
	var kins := {}
	var elements := {}
	var ids := NxContent.tried_ids()
	assert_int(ids.size()).is_equal(15)
	for id in ids:
		var sp := NxContent.species(id)
		kins[sp.kin] = true
		elements[sp.element] = true
		assert_int(sp.ways.size()).is_equal(2)
		var both: Array = []
		for k in 2:
			var g := _who(id)
			assert_array(Growth.follow(g, k)).override_failure_message(id).is_empty()
			assert_array([Growth.left(g), Growth.points_left(g)]).is_equal([0, 0])
			both.append(g.nodes.keys().filter(func(n: String) -> bool: return not Growth.is_stat(n)))
			g = _who(id, [], 3)
			Growth.follow(g, k)                                        # as far as its rank goes
			assert_int(Growth.left(g)).is_equal(0)
		assert_bool(both[0] == both[1]).override_failure_message(id).is_false()
	assert_array([kins.size(), elements.size()]).is_equal([6, 7])


func test_a_monster_fights_with_four_skills_and_the_tamer_with_its_upgrades() -> void:
	var g := _who(&"emberfang", ["learn_pounce", "learn_drive", "learn_maul"])
	assert_int(NxBuild.monster(g, true).skills.size()).is_equal(5)
	assert_array(NxBuild.monster(g).skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal([&"roar", &"blaze", &"maul", &"pounce", &"drive"])
	g.carried = [&"maul"]
	assert_array(NxBuild.monster(g).skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal([&"roar", &"blaze", &"maul"])
	var t := Growth.fresh_tamer(2)
	for n in NxContent.tamer_nodes():
		if n.effect == "uses" and t.skills.is_empty():
			Growth.learn_skill(t, StringName(n.target))
			t.nodes[n.id] = 1
			assert_int(NxBuild.tamer(t).skills[0].uses).is_equal(1 + int(n.value))
	assert_int(NxBuild.tamer(t).actions).is_equal(1)


func test_two_builds_fill_the_same_slots_and_need_a_home_that_fits() -> void:
	var fits := {kin = ["ground", "landmark"], element = ["zone", "grade"]}
	var g := _who(&"emberfang")
	assert_str(Growth.why_one_build(g, fits)).is_empty()
	assert_str(Growth.why_one_build(g, {})).is_empty()             # the setup has no home to ask
	assert_str(Growth.why_one_build(g, {kin = ["ground", "landmark"], element = ["zone"]})).is_equal("needs a zone of grade 2 or more")
	assert_str(Growth.why_one_build(Growth.fresh_tamer(), {})).is_not_empty()
	_learn(g, "learn_pounce", fits)
	var first: Dictionary = g.nodes.duplicate()
	Growth.change_build(g)
	assert_array([g.build, g.nodes.size(), Growth.left(g)]).is_equal([1, 0, 12])
	_learn(g, "learn_stoke", fits)
	Growth.change_build(g)
	assert_that(g.nodes).is_equal(first)
	assert_bool(g.bonds.has("kin") and not g.bonds.has("element")).is_true()


func test_a_save_from_before_the_slots_loses_what_is_no_more() -> void:
	var g := {species = &"emberfang", talent = 2, nature = &"nature_brawler", specials = ["sp_veil", "sp_edge"], rank = LAST,
			nodes = {"stat_hp_1": 1, "roar_up1": 1, "learn_pounce": 1, "stat_ap_1": 1, "elem_up1": 1}, bonds = {}, carried = [&"pounce"]}
	Growth.trim(g)
	assert_that(g.nodes).is_equal({"learn_pounce": ""})
	assert_array(g.carried).is_equal([&"pounce"])


func test_random_battle_presets_get_immediate_damage_in_the_first_slot() -> void:
	for id: StringName in [&"duskviper", &"reedtoad", &"razorgrass"]:
		for k in 2:
			var g := _who(id, [], 1)
			assert_array(Growth.follow(g, k)).is_empty()
			var card := NxBuild.monster(g).skills[0]
			assert_array([card.damage, card.cost]).is_equal([1, 1])
			assert_bool(card.kind in [&"surge", &"leap"]).is_false()
