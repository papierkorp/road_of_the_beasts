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


func test_every_step_gives_what_it_should() -> void:
	assert_int(Growth.max_rank()).is_equal(LAST)
	var minor := 0
	var big := 0
	var stats := 0
	for rank in 16:
		var g := _who(&"emberfang", [], rank)
		match rank % 4:
			0, 2: minor += 1
			1: stats += 1
			3: big += 1
		assert_array([Growth.remaining(g, false), Growth.remaining(g, true)]).is_equal([minor, big])
		assert_int(Growth.points_left(g)).is_equal(stats)
		assert_int(Growth.total(g)).is_equal(minor + big)
		assert_int(Growth.active_limit(g) + Growth.passive_limit(g)).is_equal(4 + mini(3, big))
		var t := Growth.fresh_tamer(Growth.tamer_rank(rank))
		assert_int(Growth.stage_of(t)).is_equal(Growth.stage(rank))
		assert_int(Growth.total(t)).is_equal(rank + 1)
	assert_array([minor, stats, big]).is_equal([8, 4, 4])
	assert_array([0, 1, 2, 3, 4, 15].map(Growth.rank_name)).is_equal(["Qi Gathering Lower", "Qi Gathering Middle", "Qi Gathering High", "Foundation Breakthrough", "Foundation Lower", "Immortal Completion"])
	assert_str(_why(_who(&"emberfang", [], 2), "kin_passive")).is_equal("no Major left")
	assert_str(Growth.rank_of(Growth.fresh_tamer(3))).is_equal("Foundation Breakthrough")
	assert_str(Growth.rank_of(Growth.fresh_tamer(15))).is_equal("Immortal Peak")


func test_every_species_begins_alike_and_gets_body_stats_at_foundation() -> void:
	for id in NxContent.species_ids():
		var g := _who(id, [], 0)
		var u := NxBuild.monster(g)
		var sp := NxContent.species(id)
		assert_array([u.max_hp, u.movement, u.max_ap, u.power, u.speed]).override_failure_message(id).is_equal([2, 1, 2, 1, sp.speed])
		g.rank = 3
		u = NxBuild.monster(g)
		var body: Dictionary = NxContent.skill(sp.signature).gives
		assert_array([u.max_hp, u.movement, u.max_ap, u.power, u.speed]).override_failure_message(id).is_equal([
			mini(10, 5 + int(body.get("hp", 0))), mini(3, 1 + int(body.get("movement", 0))), mini(5, 2 + int(body.get("ap", 0))),
			mini(4, 1 + int(body.get("power", 0))), mini(100, sp.speed + int(body.get("speed", 0)))])


func test_natural_growth_is_alike_but_for_one_step_of_the_aptitude() -> void:
	var expected := [
		[[5, 1, 2, 1], [6, 1, 3, 1], [7, 1, 3, 1]],
		[[3, 2, 2, 1], [4, 2, 3, 1], [5, 2, 3, 1]],
		[[3, 1, 3, 1], [4, 1, 4, 1], [5, 1, 4, 1]],
		[[3, 1, 2, 2], [4, 1, 3, 2], [5, 1, 3, 2]]]
	for profile in 4:
		var g := _who(&"emberfang")
		g.profile = profile
		for i in 3:
			g.rank = [3, 7, 11][i]
			var u := NxBuild.monster(g)
			assert_array([u.max_hp, u.movement, u.max_ap, u.power]).is_equal(expected[profile][i])
		g.rank = 1
		for talent in [1, 2, 3]:
			g.talent = talent
			var offered := Growth.offers(g, "Training").map(func(o: Array) -> String: return o[1].name)
			assert_array(offered).is_equal(["Vitality", "Swiftness", "Focus", "Firm Stone"])      # no trade below the start
		_learn(g, "stat_hp_1")
		assert_int(Growth.points_left(g)).is_equal(0)
		assert_int(NxBuild.monster(g).max_hp).is_equal(4)


func test_the_choice_of_training_does_not_shrink() -> void:
	var g := _who(&"emberfang", [], 13)
	g.profile = 1
	for id in ["stat_power_1", "stat_hp_1", "stat_ap_for_hp_1"]:
		_learn(g, id)
	assert_int(Growth.points_left(g)).is_equal(1)
	assert_int(Growth.offers(g, "Training").size()).is_greater_equal(8)
	assert_array(Growth.auto_train(g, Growth.all_helps())).is_empty()


func test_a_trade_is_two_steps_for_one_and_nothing_passes_the_most() -> void:
	var g := _who(&"emberfang", [], 5)
	g.profile = 1                                                  # Hunter: 3 HP, 2 Movement, 2 AP, 1 Power
	assert_str(_why(g, "stat_power_for_hp_1")).is_equal("it has too little to give")      # 1 HP is below the start
	_learn(g, "stat_hp_1")
	_learn(g, "stat_ap_for_hp_1")
	assert_array([NxBuild.monster(g).max_hp, NxBuild.monster(g).max_ap]).is_equal([3, 4])
	assert_int(Growth.points_left(g)).is_equal(0)
	Growth.forget(g, "stats", "stat_hp_1")                         # the trade can no longer be paid
	assert_int(Growth.points_left(g)).is_equal(2)
	assert_array([NxBuild.monster(g).max_hp, NxBuild.monster(g).max_ap]).is_equal([3, 2])
	g.rank = 13
	_learn(g, "stat_movement_1")                                  # 3 Movement, the most
	assert_str(_why(g, "stat_movement_2")).is_equal("it has too little to give")
	assert_str(_why(g, "stat_ap_for_movement_1")).is_empty()                         # 5 AP at Immortal, the most
	assert_str(_why(g, "stat_power_for_movement_1")).is_empty()
	_learn(g, "stat_power_for_movement_1")
	assert_str(_why(g, "stat_power_for_hp_1")).is_equal("it has too little to give")         # 5 Power at Immortal
	var u := NxBuild.monster(g)
	assert_array([u.movement, u.power, u.max_ap]).is_equal([2, 3, 3])


func test_lost_training_capacity_rests_and_returns() -> void:
	var g := _who(&"emberfang")
	Growth.at_home(g, Growth.all_helps())
	var ids := ["stat_hp_1", "stat_movement_1", "stat_movement_2", "stat_ap_1", "stat_power_1", "stat_power_2"]
	for id in ids:
		_learn(g, id, Growth.all_helps())
	assert_int(Growth.points(g)).is_equal(6)
	assert_array(Growth.broken(g, {stats = ["home"]})).is_equal(["stats"])
	Growth.at_home(g, {stats = ["home"]})
	Growth.trim(g)
	assert_array(Growth.resting(g)).is_equal(ids.slice(4))
	assert_array([NxBuild.monster(g).max_hp, NxBuild.monster(g).power]).is_equal([9, 1])
	Growth.at_home(g, Growth.all_helps())
	assert_array(Growth.resting(g)).is_empty()
	assert_array([NxBuild.monster(g).max_hp, NxBuild.monster(g).power]).is_equal([9, 3])


func test_focused_draws_and_specialization() -> void:
	var g := _who(&"emberfang", [], 4)
	var fits := {focus = ["kin", "element"]}
	var first := Growth.offers(g, "Minor", fits)
	assert_array(Growth.offers(g, "Minor", fits)).is_equal(first)
	assert_array(first.slice(0, 2).map(func(pair: Array) -> String: return pair[0])).is_equal(["kin", "element"])
	var kin := ["learn_maul", "learn_pounce", "learn_drive"]       # the first Minor: every skill of its Kin beside the draw
	for id in kin:
		assert_bool(first.any(func(pair: Array) -> bool: return pair[1].id == id)).override_failure_message(id).is_true()
	assert_bool(first.slice(2).all(func(pair: Array) -> bool: return kin.has(pair[1].id))).is_true()
	_learn(g, "learn_pounce")
	_learn(g, "learn_maul")
	assert_bool(Growth.specializing(g)).is_true()
	var ids := Growth.offers(g, "Minor", fits).map(func(pair: Array) -> String: return pair[1].id)
	for attack in ["learn_blaze", "strike_up1", "strike_up3", "elem_up4"]:
		assert_bool(ids.has(attack)).is_true()
	_learn(g, "learn_blaze")
	assert_bool(Growth.specializing(g)).is_false()
	assert_array(Growth.offers(g, "Minor", fits)).is_empty()


func test_saves_preserve_stage_and_refund_unknown_nodes() -> void:
	assert_array(range(16).map(Growth.rank_from_four)).is_equal(range(16))
	assert_array(range(20).map(Growth.rank_from_five)).is_equal([0, 1, 2, 2, 3, 4, 5, 6, 6, 7, 8, 9, 10, 10, 11, 12, 13, 14, 14, 15])
	for rank in 20:
		assert_int(Growth.stage(Growth.rank_from_five(rank))).is_equal(Growth.stage(rank, 5))
	var g := _who(&"emberfang", ["learn_pounce", "elem_up3@roar"], 7)
	g.nodes.merge({"stat_poise_1": "", "stat_hp_1": "", "elem_up2": "blaze"})
	Growth.trim(g)
	assert_array(g.nodes.keys()).is_equal(["learn_pounce", "elem_up3", "stat_hp_1"])
	assert_int(Growth.points_left(g)).is_equal(1)


func test_an_upgrade_may_bring_speed_while_its_skill_is_with_the_monster() -> void:
	var g := _who(&"emberfang", ["learn_maul", "learn_pounce", "strike_up2@teardown"])
	var speed := NxContent.species(&"emberfang").speed
	assert_int(NxBuild.monster(g).speed).is_equal(speed - 2)
	assert_str(BattleTerms.card_text(_skill(g, &"teardown"))).contains("-2 Speed")
	assert_str(NxContent.node_text(_node(g, "strike_up2")[1])).contains("-2 Speed")
	_learn(g, "learn_blaze")
	g.carried = [&"blaze", &"maul"]                                    # the Strike stays at home, and what it brings
	assert_int(NxBuild.monster(g).speed).is_equal(speed)
	assert_bool(BattleTerms.card_text(_skill(g, &"maul")).contains("Speed")).is_false()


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


func test_an_upgrade_of_a_pool_goes_on_a_skill_of_ones_choice_three_on_one_at_most() -> void:
	var g := _who(&"emberfang", ["learn_maul", "learn_blaze"])
	assert_array(Growth.cards_for(g, _node(g, "elem_up3")[1])).is_equal(["roar", "blaze"])      # both announced attacks
	assert_array(Growth.cards_for(g, _node(g, "kin_up1")[1])).is_equal(["teardown", "maul"])      # its Strike and what moves others
	_learn(g, "learn_pounce")
	assert_array(Growth.cards_for(g, _node(g, "kin_up1")[1])).is_equal(["teardown", "maul", "pounce"])
	_learn(g, "elem_up3", {}, "roar")
	assert_array([_skill(g, &"roar").damage, _skill(g, &"blaze").damage]).is_equal([3, 2])
	_learn(g, "elem_up2", {}, "roar")
	assert_that(_skill(g, &"roar").shape).is_equal(&"line2")
	_learn(g, "elem_up4", {}, "roar")
	assert_int(_skill(g, &"roar").damage).is_equal(4)                  # 2, and both its damage upgrades
	assert_array(Growth.cards_for(g, _node(g, "elem_up1")[1])).is_equal(["blaze"])      # the roar has its three
	assert_str(_why(g, "own_up1")).is_equal("this skill has its 3 upgrades")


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
				for other: Dictionary in Growth.nodes(g, "kin").slice(0, 1) + Growth.nodes(g, "element").slice(0, 1):
					if StringName(String(other.id).trim_prefix("learn_")) in NxContent.attacks(NxContent.species(id)):
						_learn(g, other.id)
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
	var g := _who(&"emberfang", ["learn_pounce", "kin_up1@pounce", "elem_up3@roar"])
	g.carried = [&"pounce"]
	Growth.forget(g, "kin", "learn_pounce")
	assert_array(g.nodes.keys()).is_equal(["elem_up3"])
	assert_array(g.carried).is_empty()
	assert_int(Growth.left(g)).is_equal(11)


func test_flex_slot_can_change_without_erasing_skills() -> void:
	var g := _who(&"emberfang", ["kin_passive", "art_reserve", "elem_statue"])      # the trait of its Statue takes no place
	assert_str(_why(g, "art_stride")).is_equal("no passive place")      # only what can work is offered
	Growth.at_home(g, {harmony = 1})
	assert_int(Growth.active_limit(g)).is_equal(6)
	g.flex_passive = true
	_learn(g, "art_stride")
	assert_int(Growth.passives(g).size()).is_equal(3)
	Growth.at_home(g, {harmony = 0})
	assert_int(Growth.passives(g).size()).is_equal(2)
	assert_int(g.nodes.size()).is_equal(4)


func test_what_is_gone_breaks_the_bond_and_the_slots_are_free_again() -> void:
	var g := _who(&"emberfang", ["elem_up3@roar"])                # learned in the wild: bound to nothing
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


func test_the_heart_opens_everything_and_both_builds_rest_after_release() -> void:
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
	var pasture := {kin = [], element = [], own = [], stats = [], special = [], harmony = 0}
	assert_array(Growth.broken(g, pasture)).contains_exactly_in_any_order(["kin", "element"])
	Growth.at_home(g, pasture)
	assert_array(Growth.broken(g, pasture)).is_empty()
	assert_array([Growth.spent(g), Growth.total(g)]).is_equal([1, 12])
	assert_bool(g.has("heart")).is_false()
	assert_array(Growth.resting(g)).is_equal(["kin_passive"])
	assert_array(Growth.passives(g)).is_empty()
	Growth.change_build(g)
	assert_array(Growth.resting(g)).is_equal(["learn_stoke"])
	assert_bool(Growth.known_skills(g).has(&"stoke")).is_false()
	Growth.at_home(g, fits)
	assert_bool(Growth.known_skills(g).has(&"stoke")).is_true()
	Growth.change_build(g)
	assert_array(Growth.passives(g)).is_equal(["kin_passive"])


func test_lotus_can_be_replaced_after_a_move_and_a_build_change() -> void:
	var g := _who(&"emberfang")
	var water := {special = [&"elem_water"]}
	var wood := {special = [&"elem_wood"]}
	Growth.at_home(g, water)
	_learn(g, "lotus_elem_water_ebb", water)
	Growth.change_build(g)
	Growth.at_home(g, wood)
	Growth.change_build(g)
	assert_array(Growth.resting(g)).is_equal(["lotus_elem_water_ebb"])
	Growth.forget(g, "special", "lotus_elem_water_ebb")
	assert_that(Growth.lotus(g)).is_equal(&"elem_wood")
	var new_entry := Growth.nodes(g, "special")[0]
	Growth.learn(g, "special", new_entry, wood)
	Growth.at_home(g, wood)
	assert_array(Growth.resting(g)).is_empty()
	assert_bool(Growth.active(g).has(new_entry.id)).is_true()


func test_narrow_focus_rotates_through_home_branches() -> void:
	var g := _who(&"emberfang")
	var fits := {focus = ["kin", "element", "own", "special"]}
	g.specials = ["sp_veil"]
	for i in 3:
		var draw := Growth.offers(g, "Minor", fits)
		assert_str(draw[0][0]).is_equal(fits.focus[i])
		assert_str(draw[1][0]).is_equal(fits.focus[i + 1])
		Growth.learn(g, draw[0][0], draw[0][1], fits)


func test_a_kin_upgrade_rests_with_its_lotus_target_after_loading() -> void:
	var g := _who(&"emberfang")
	var home := {special = [&"elem_shadow"], kin = ["ground"]}
	Growth.at_home(g, home)
	_learn(g, "lotus_elem_shadow_pilfer", home)
	_learn(g, "kin_up1", home, "pilfer")
	assert_int(_skill(g, &"pilfer").push).is_equal(1)
	Growth.at_home(g, {special = [], kin = ["ground"]})
	Growth.trim(g)
	assert_array(Growth.resting(g)).is_equal(["lotus_elem_shadow_pilfer", "kin_up1"])
	assert_bool(Growth.known_skills(g).has(&"pilfer")).is_false()
	Growth.at_home(g, home)
	assert_int(_skill(g, &"pilfer").push).is_equal(1)


func test_the_pavilion_removes_rises_in_reverse_order_across_types() -> void:
	var t := Growth.fresh_tamer()
	var fits := {harmony = 2}
	Growth.learn_skill(t, &"nudge", fits)
	var n: Dictionary = NxContent.tamer_branch(&"nudge").filter(func(x: Dictionary) -> bool: return x.tier == 1 and x.needs == "")[0]
	Growth.learn(t, "tamer", n, fits)
	var second: StringName = NxContent.tamer_skill_ids().filter(func(id: StringName) -> bool: return id != &"nudge" and NxContent.tamer_skill(id).tier == 1)[0]
	Growth.learn_skill(t, second, fits)
	assert_int(Growth.spent(t)).is_equal(3)
	Growth.at_home(t, {harmony = 1})
	assert_array(t.skills).is_equal([&"nudge"])
	assert_bool(t.nodes.has(n.id)).is_true()
	Growth.at_home(t, {harmony = 0})
	assert_bool(t.nodes.is_empty()).is_true()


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
		assert_int(Growth.points_left(g)).override_failure_message(id).is_equal(0)
		assert_bool(Growth.left(g) == 0 or Growth.open(g).is_empty()).override_failure_message(id).is_true()      # a choice waits while nothing could work
		assert_int(NxBuild.monster(g).skills.size()).is_between(2, Growth.CARDS)
		for rank: int in [13, 6, 1, 0]:
			g.rank = rank
			Growth.trim(g)
			assert_bool(Growth.left(g) >= 0 and Growth.points_left(g) >= 0).is_true()
			for card: String in g.nodes.values():
				assert_bool(card == "" or NxBuild.monster(g, true).skills.any(func(c: Dictionary) -> bool: return String(c.id) == card)).is_true()
	var t := Growth.random_tamer(15, rng, true)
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
		for skill in Growth.known_skills(g):
			assert_bool(NxBuild.monster(g, true).skills.any(func(c: Dictionary) -> bool: return c.id == skill)).override_failure_message(id).is_true()


func test_a_monster_starts_with_its_own_skill_and_one_attack() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var want: Array = [sp.signature] + NxContent.attacks(sp).filter(func(a: StringName) -> bool: return sp.attacks[0] == (&"strike" if a == NxContent.strike(sp) else &"announced"))
		assert_int(want.size()).override_failure_message(id).is_equal(2)      # one attack alone; the other can be learned
		if sp.element == &"":                                          # the Void has none
			want = [sp.signature, NxContent.strike(sp), NxContent.first_skill(sp)]
		if NxContent.skill(sp.signature).kind == &"passive":           # what it is by itself is no card
			want.remove_at(0)
		var u := NxBuild.monster(_who(id, [], 0))
		assert_array(u.skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal(want)
		assert_int(u.copies).is_equal(1)


func test_every_species_has_a_speed_of_its_own() -> void:
	var seen := {}
	for id in NxContent.species_ids():
		assert_int(NxContent.species(id).speed).override_failure_message(id).is_between(1, 100)
		seen[NxContent.species(id).speed] = true
	assert_int(seen.size()).is_greater(10)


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
	assert_int(ids.size()).is_equal(17)
	for id in ids:
		var sp := NxContent.species(id)
		kins[sp.kin] = true
		elements[sp.element] = true
		assert_int(sp.ways.size()).is_equal(2)
		var both: Array = []
		for k in 2:
			var g := _who(id)
			assert_array(Growth.follow(g, k)).override_failure_message(id).is_empty()
			assert_int(Growth.points_left(g)).is_equal(0)
			assert_bool(Growth.left(g) == 0 or Growth.open(g).is_empty()).override_failure_message(id).is_true()
			both.append(g.nodes.keys().filter(func(n: String) -> bool: return not Growth.is_stat(n)))
			g = _who(id, [], 4)
			Growth.follow(g, k)                                        # as far as its rank goes
			assert_int(Growth.left(g)).is_equal(0)
		assert_bool(both[0] == both[1]).override_failure_message(id).is_false()
	assert_array([kins.size(), elements.size()]).is_equal([8, 8])


func test_random_battle_draws_the_test_set_early_or_late_and_names_the_preset() -> void:
	var kins := {}
	var elements := {}
	var ids := NxContent.drawn_ids()
	for id in ids:
		assert_array(NxContent.tried_ids()).contains([id])
		kins[NxContent.species(id).kin] = true
		elements[NxContent.species(id).element] = true
	assert_array([ids.size(), kins.size(), elements.size()]).is_equal([8, 8, 8])
	var before := [NxSession.team, NxSession.tamer, NxSession.monster_rank]
	for i in 6:
		NxSession.randomize_all()
		assert_array(NxSession.TEST_RANKS).contains([NxSession.monster_rank])
		for g in NxSession.team:
			assert_array(ids).contains([g.species])
			assert_str(NxBuild.monster(g).rank).ends_with(" · " + g.preset)
	NxSession.team = before[0]
	NxSession.tamer = before[1]
	NxSession.monster_rank = before[2]
	var one := _who(&"emberfang")
	Growth.follow(one, 0)
	Growth.forget(one, "own", one.nodes.keys()[0])                 # changed by hand: no preset any more
	assert_bool(one.has("preset")).is_false()


func test_a_monster_fights_with_four_skills_and_the_tamer_with_its_upgrades() -> void:
	var g := _who(&"emberfang", ["learn_pounce", "learn_drive", "learn_maul"])
	assert_int(NxBuild.monster(g, true).skills.size()).is_equal(5)
	assert_array(NxBuild.monster(g).skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal([&"roar", &"teardown", &"maul", &"pounce", &"drive"])
	g.carried = [&"teardown", &"maul"]
	assert_array(NxBuild.monster(g).skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal([&"roar", &"teardown", &"maul"])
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
			nodes = {"stat_conditioning_1": 1, "roar_up1": 1, "learn_pounce": 1, "stat_discipline_1": 1, "elem_up1": 1}, bonds = {}, carried = [&"pounce"]}
	Growth.trim(g)
	assert_that(g.nodes).is_equal({"learn_pounce": ""})
	assert_array(g.carried).is_equal([&"teardown", &"pounce"])         # the attack it always has with it stays


func test_random_battle_presets_get_immediate_damage_in_the_first_slot() -> void:
	for id: StringName in [&"duskviper", &"reedtoad", &"razorgrass"]:
		for k in 2:
			var g := _who(id, [], 2)
			assert_array(Growth.follow(g, k)).is_empty()
			var card := NxBuild.monster(g).skills[0]
			assert_array([card.damage, card.cost]).is_equal([1, 1])
			assert_bool(card.kind in [&"surge", &"leap"]).is_false()


func test_a_monster_takes_one_of_its_two_masteries() -> void:
	var g := _who(&"emberfang", [], 11)
	assert_str(_why(g, "own_mastery")).is_empty()
	assert_str(_why(g, "own_mastery2")).is_empty()
	_learn(g, "own_mastery2")
	assert_str(_why(g, "own_mastery")).is_equal("it has chosen Battle Cry")
	assert_bool(NxBuild.monster(g).traits.has(&"eager")).is_true()


func test_new_test_monsters_grow_one_choice_per_rank_and_keep_both_attacks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 127
	for id in NxContent.TEST_SET:
		var g := Growth.fresh(id, rng)
		var sp := NxContent.species(id)
		var body := NxContent.skill(sp.signature).kind == &"passive"
		assert_bool(Growth.drawn(g)).is_true()
		assert_int(Growth.max_rank_of(g)).is_equal(12)
		assert_array(Growth.tree_options(g)).is_empty()
		assert_int(NxBuild.monster(g).skills.size()).is_equal(2 if body else 3)
		var original: Array = g.tree.duplicate(true)
		g.rank = 3
		Growth.tree_take(g, g.tree[2].entries[0])
		assert_array(g.choices).is_empty()
		Growth.spend(g, rng)
		assert_array([g.choices.size(), Growth.left(g), Growth.points_left(g)]).is_equal([3, 0, 0])
		var first: Array = g.choices.duplicate(true)
		Growth.change_build(g)
		assert_array(g.choices).is_empty()
		g.rank = 12
		Growth.follow(g, 1)
		var u := NxBuild.monster(g)
		assert_int(g.choices.size()).is_equal(12)
		assert_int(u.skills.size()).is_equal(4 if body else 5)
		assert_array(u.skills.map(func(c: Dictionary) -> StringName: return c.id)).contains(NxContent.attacks(sp))
		assert_int(Growth.passives_learned(g)).is_less_equal(3)
		assert_array(NxBuild.monster(g, true).skills).is_equal(u.skills)
		Growth.change_build(g)
		assert_array(g.choices).is_equal(first)
		assert_array(g.tree).is_equal(original)
		g.rank = 1
		Growth.trim(g)
		assert_int(g.choices.size()).is_equal(1)
		Growth.change_build(g)
		assert_int(g.choices.size()).is_equal(1)
		Growth.tree_undo(g)
		assert_array(g.choices).is_empty()


func test_home_choices_replace_an_entry_and_never_grant_a_sixth_skill() -> void:
	var g := Growth.fresh(&"emberfang", RandomNumberGenerator.new(), 12)
	var fits := Growth.all_helps()
	Growth.at_home(g, fits)
	var homes := 0
	for knot: Dictionary in g.tree:
		var chosen: Dictionary = knot.entries[0]
		for e: Dictionary in knot.extra:
			if e.has("home"):
				assert_bool(Growth.tree_locked(e, {})).is_true()
				assert_bool(Growth.tree_locked(e, fits)).is_false()
				assert_str(Growth.tree_why(g, e)).is_not_empty()
				chosen = e
				homes += 1
		Growth.tree_take(g, chosen, fits)
	assert_array([homes, g.choices.size(), Growth.left(g, fits)]).is_equal([4, 12, 0])
	assert_int(NxBuild.monster(g).skills.size()).is_equal(5)
	assert_int(Growth.passives_learned(g)).is_less_equal(3)


func test_signature_passives_and_masteries_reach_the_fighter_within_three_passives() -> void:
	for id: StringName in [&"raincrane", &"rootcrag", &"bellwarden"]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 127
		var g := Growth.fresh(id, rng, 12)
		var own := NxContent.own_nodes(NxContent.species(id))
		var passive: Dictionary = own.filter(func(n: Dictionary) -> bool: return n.id.begins_with("own_up") and n.effect == "trait")[0]
		var at := 8 if id == &"rootcrag" else 2
		# Exercise the exact problematic pair independent of which alternatives were drawn.
		g.tree[at].entries[0] = NxDrawnTree._entry(passive, "own")
		for i in 12:
			var e: Dictionary = g.tree[i].entries[0]
			if i == 11 and e.kind != "passive":
				e = g.tree[i].entries[1]
			Growth.tree_take(g, e)
		assert_int(Growth.passives_learned(g)).is_equal(3)
		assert_bool(NxBuild.monster(g).traits.has(StringName(passive.target))).is_true()


func test_drawn_tree_and_two_builds_survive_the_inner_world_save_format() -> void:
	var g := Growth.fresh(&"raincrane", RandomNumberGenerator.new(), 12)
	Growth.follow(g, 0)
	var first := NxBuild.monster(g)
	Growth.change_build(g)
	Growth.follow(g, 1)
	var second := NxBuild.monster(g)
	var file := ConfigFile.new()
	var path := "user://test_tree_%d.cfg" % Time.get_ticks_usec()
	file.set_value("land", "monsters", [[g]])
	assert_int(file.save(path)).is_equal(OK)
	var saved := ConfigFile.new()
	assert_int(saved.load(path)).is_equal(OK)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var loaded: Dictionary = saved.get_value("land", "monsters")[0][0]
	Growth.trim(loaded)
	assert_int(typeof(loaded.species)).is_equal(TYPE_STRING_NAME)
	assert_array(loaded.tree).is_equal(g.tree)
	assert_array(loaded.choices).is_equal(g.choices)
	assert_array(NxBuild.monster(loaded).skills).is_equal(second.skills)
	Growth.change_build(loaded)
	assert_array(loaded.choices).is_equal(g.other.choices)
	assert_array(NxBuild.monster(loaded).skills).is_equal(first.skills)
	Growth.tree_undo(loaded)
	Growth.tree_take(loaded, loaded.tree[11].entries[0])
	assert_int(loaded.choices.size()).is_equal(12)


func test_drawn_body_and_foreign_choices_work_without_training_or_equipment() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var g := Growth.fresh(&"emberfang", rng, 12)
	g.talent = 3
	g.tree = NxDrawnTree.draw(NxContent.species(g.species), rng, g.talent)
	var stat := Training.base(-1, 4)
	var stars := 0
	for knot: Dictionary in g.tree:
		var choice: Dictionary = knot.entries[0]
		for e: Dictionary in knot.extra:
			if e.side == "foreign":
				if stars == 0:
					choice = e
				else:
					assert_str(Growth.tree_why(g, e)).is_not_empty()
				stars += 1
		if choice.kind == "stat":
			stat[Training.FIELDS.find(choice.id)] += choice.amount
		if choice.node.get("effect") == "gift":
			var gift := NxContent.gift(StringName(choice.node.target))
			for i in Training.FIELDS.size():
				stat[i] += int(gift.get(Training.FIELDS[i], 0))
		Growth.tree_take(g, choice)
	assert_int(stars).is_equal(3)
	var u := NxBuild.monster(g)
	assert_array([u.max_hp, u.movement, u.max_ap, u.power]).is_equal(stat)
	assert_int(g.choices.size()).is_equal(12)
