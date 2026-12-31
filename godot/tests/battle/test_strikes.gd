extends GdUnitTestSuite
## The Strikes of the Kins (docs/battle/monsters.md §1): one test for each, what they leave alone and what holds their damage.

const NORTH := 0


func _monster(name: String, speed: int, skills: Array) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 9
	u.max_ap = 9
	u.movement = 3
	u.speed = speed
	u.copies = 1
	u.power = 3
	for id: StringName in skills:
		u.skills.append(NxContent.card(id))
		u.skills[-1].strike = NxContent.kin_ids().any(func(k: StringName) -> bool: return NxContent.tree(k).strike == id)
	return u


## On an empty board of 7 × 7: the Statues at (3, 6) and (3, 0) · A at (3, 4) with the skill `id` · the Copies of B at `foes`.
func _duel(id: StringName, foes: Array, traits: Array = []) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	var a := _monster("A", 9, [id])
	a.traits.assign(traits)
	var b := _monster("B", 1, [&"shove"])
	b.copies = foes.size()
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	x._call_copy(x.units[0])
	for k in foes.size():
		x._call_copy(x.units[1])
	x.units[2].pos = Vector2i(3, 4)
	for k in foes.size():
		x.units[3 + k].pos = foes[k]
	x.start()
	return x


func _lost(x: NxBattle) -> Array:
	return x.units.filter(func(u: NxUnit) -> bool: return u.side == 1 and not u.statue).map(func(u: NxUnit) -> int: return u.max_hp - u.hp)


func test_every_kin_has_one_for_2_ap_once_a_turn() -> void:
	for k in NxContent.kin_ids():
		var x := _duel(NxContent.tree(k).strike, [Vector2i(3, 3)])
		assert_int(x.cost_of(x.units[2], 0)).is_equal(2)
		x.use_skill(0, NORTH)
		assert_array(_lost(x)).override_failure_message(k).is_equal([1])
		assert_int(x.units[2].ap).is_equal(7)
		assert_bool(x.can_use(0)).is_false()
		assert_bool(x.units[2].pending.is_empty()).is_true()       # at once


func test_a_living_copy_protects_its_statue_from_every_strike() -> void:
	for k in NxContent.kin_ids():
		var x := _duel(NxContent.tree(k).strike, [Vector2i(0, 0)])
		x.units[2].pos = Vector2i(3, 1)
		x.use_skill(0, NORTH)
		assert_array([x.units[1].hp, x.units[1].pos]).override_failure_message(k).is_equal([3, Vector2i(3, 0)])


func test_every_kin_strike_takes_exactly_one_power_while_exposed() -> void:
	for k in NxContent.kin_ids():
		var x := _duel(NxContent.tree(k).strike, [Vector2i(0, 0)])
		x.units[2].pos = Vector2i(3, 1)
		x.units[2].skills[0].damage = 3
		x._damage(x.units[3], 9, "Copy falls", &"edge")
		assert_bool(x.exposed(x.units[1])).is_true()
		assert_int(x.preview(0, NORTH).units[1].hp).override_failure_message(k).is_equal(1)
		assert_int(x.units[1].hp).is_equal(2)
		x.use_skill(0, NORTH)
		assert_int(x.units[1].hp).override_failure_message(k).is_equal(1)
		assert_bool(x.events.any(func(e: Dictionary) -> bool: return e.type == "damage" and e.get("kind") == &"exposed")).is_true()
		assert_bool(x._call_copy(x.units[1])).is_true()
		assert_bool(x.exposed(x.units[1])).is_false()


func test_a_strike_felling_the_last_copy_in_its_shape_does_not_take_power_twice() -> void:
	var x := _duel(&"thornwhip", [Vector2i(3, 1)])
	x.units[2].pos = Vector2i(3, 2)
	x.units[3].hp = 1
	x.use_skill(0, NORTH)
	assert_bool(x.exposed(x.units[1])).is_true()
	assert_int(x.units[1].hp).is_equal(2)


func test_a_strike_that_runs_on_over_the_last_copy_finds_its_statue_exposed() -> void:
	var x := _duel(&"teardown", [Vector2i(3, 1)])
	x.units[2].pos = Vector2i(3, 2)
	x.units[2].skills[0].reach = 2                                  # Long Spring
	x.units[3].hp = 1
	x.use_skill(0, NORTH)
	assert_bool(x.units[3].alive).is_false()
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 1))
	assert_int(x.units[1].hp).is_equal(1)                          # the fallen Copy cost it 1, the exposed Statue behind it 1


func test_a_second_or_swallowed_copy_still_protects_the_statue() -> void:
	var x := _duel(&"stonefist", [Vector2i(0, 0), Vector2i(0, 1)])
	x.units[2].pos = Vector2i(3, 1)
	x._damage(x.units[3], 9, "Copy falls", &"edge")
	assert_bool(x.exposed(x.units[1])).is_false()
	x.units[4].alive = false
	x.units[4].inside = 2
	x.use_skill(0, NORTH)
	assert_int(x.units[1].hp).is_equal(2)


func test_only_a_kin_strike_can_follow_up_and_bond_does_not_trigger() -> void:
	var x := _duel(&"stonefist", [Vector2i(0, 0)])
	x.units[2].pos = Vector2i(3, 1)
	x.tamers[1].passives.append(&"bond")
	x._damage(x.units[3], 9, "Copy falls", &"edge")
	x.units[2].skills[0].strike = false
	x.units[2].skills[0].own = true
	assert_int(x.preview(0, NORTH).units[1].hp).is_equal(2)
	x.units[2].skills[0].strike = true
	x.use_skill(0, NORTH)
	assert_int(x.units[1].hp).is_equal(1)
	assert_int(x.tamers[1].spent).is_equal(0)


func test_the_ai_can_finish_an_exposed_statue_with_dragging_bite() -> void:
	var x := _duel(&"dragbite", [Vector2i(0, 0)])
	x.units[2].pos = Vector2i(3, 2)
	x.units[1].hp = 2
	x._damage(x.units[3], 9, "Copy falls", &"edge")
	for act in NxAi.plan(x, NxAi.HARD, NxAi.HUNTER):
		NxAi.act(x, act)
	assert_bool(x.units[1].alive).is_false()
	assert_int(x.winner).is_equal(0)


func test_split_cannot_spend_the_last_power() -> void:
	var x := _duel(&"split", [Vector2i(0, 0)])
	x.units[0].hp = 1
	assert_bool(x.can_use(0)).is_false()
	assert_bool(x.use_skill(0, NORTH)).is_false()
	assert_int(x.living(0).size()).is_equal(1)
	assert_int(x.units[0].hp).is_equal(1)


func test_scaled_runs_up_to_2_squares_and_strikes() -> void:
	var x := _duel(&"fangrush", [Vector2i(3, 1)])
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1])
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 2))
	x = _duel(&"fangrush", [Vector2i(3, 1)])
	x.units[2].pos = Vector2i(3, 5)                                # a square too far
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([0])


func test_winged_strikes_and_may_step_away() -> void:
	var x := _duel(&"talonpass", [Vector2i(3, 3)])
	x.use_skill(0, NORTH)
	assert_int(x.units[2].free_steps).is_equal(1)
	var ap := x.units[2].ap
	var pace := x.units[2].pace
	x.step(2)
	assert_array([x.units[2].pos, x.units[2].ap, x.units[2].pace]).is_equal([Vector2i(3, 5), ap, pace])
	x = _duel(&"talonpass", [Vector2i(0, 0)])                      # it struck nobody
	x.use_skill(0, NORTH)
	assert_int(x.units[2].free_steps).is_equal(0)


func test_stone_strikes_and_pushes_1() -> void:
	var x := _duel(&"stonefist", [Vector2i(3, 3)])
	x.use_skill(0, NORTH)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 2))


func test_flora_reaches_2_squares() -> void:
	var x := _duel(&"thornwhip", [Vector2i(3, 2), Vector2i(3, 1)])
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1, 0])


func test_spirit_strikes_across_the_corners_ahead() -> void:
	var x := _duel(&"ghosttouch", [Vector2i(2, 3), Vector2i(4, 3), Vector2i(4, 5)])
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1, 1, 0])


func test_swarm_strikes_the_4_squares_around() -> void:
	var x := _duel(&"stings", [Vector2i(2, 4), Vector2i(3, 5), Vector2i(2, 3)])
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1, 1, 0])


func test_beast_takes_the_square_of_who_falls() -> void:
	var x := _duel(&"teardown", [Vector2i(3, 3)])
	x.use_skill(0, NORTH)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 4))           # it stands: no way through
	x = _duel(&"teardown", [Vector2i(3, 3)])
	x.units[3].hp = 1
	x.use_skill(0, NORTH)
	assert_bool(x.units[3].alive).is_false()
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 3))


func test_aquatic_pulls_from_2_squares_away() -> void:
	var x := _duel(&"dragbite", [Vector2i(3, 2), Vector2i(3, 1)])
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1, 0])                        # the first on the line alone
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 3))


func test_only_the_card_of_a_strike_raises_its_damage() -> void:
	for traits: Array in [[&"bloodscent"], [&"jaws"]]:      # passives that would make it more
		var x := _duel(&"fangrush", [Vector2i(3, 3)], traits)
		x.units[3].hp = 6
		x.units[3].held = 1
		x.use_skill(0, NORTH)
		assert_int(x.units[3].hp).override_failure_message(str(traits)).is_equal(5)
	var x := _duel(&"thornwhip", [Vector2i(3, 3)])
	x.units[2].skills[0].damage = 4
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([4])
	x = _duel(&"thornwhip", [Vector2i(3, 3)])                      # no larger shape: that is no damage for it
	x.units[2].skills[0].merge({shape = &"line3", larger = 1}, true)
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1])
	x = _duel(&"stonefist", [Vector2i(3, 3)], [&"juggernaut"])     # what comes of it besides stays 1
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([2])
	x = _duel(&"shove", [Vector2i(3, 3)])                          # and so does what any other skill deals
	x.units[2].skills[0].damage = 3
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1])


func test_the_ai_uses_a_strike() -> void:
	for k in NxContent.kin_ids():
		var x := _duel(NxContent.tree(k).strike, [Vector2i(3, 3)])
		x.units[3].hp = 1
		for act in NxAi.plan(x, NxAi.HARD, NxAi.HUNTER):
			NxAi.act(x, act)
		assert_bool(x.units[3].alive).override_failure_message(k).is_false()


func test_an_announced_attack_takes_the_power_on_its_card() -> void:
	for x: Array in [[&"thunderstrike", 1], [&"tombcleave", 2]]:
		var c := NxContent.card(x[0])
		assert_int(c.hits).is_equal(x[1])
		assert_bool(BattleTerms.card_text(c).contains("takes %d Power from a Statue" % x[1])).is_true()
		var y := _duel(&"stonefist", [Vector2i(0, 0)])
		y.units[2].pos = Vector2i(3, 1)
		c.shape = &"front"
		y._announced = true
		y._strike(y.units[2], c, NORTH)
		assert_int(y.units[1].hp).is_equal(3 - x[1])
	assert_array([NxBattle.HIT_POWER, NxBattle.FALL_POWER, NxBattle.BLOW]).is_equal([1, 1, 1])


func test_preview_distinguishes_simultaneous_and_sequential_power_loss() -> void:
	for id in [&"thornwhip", &"teardown"]:
		var x := _duel(id, [Vector2i(3, 1)])
		x.units[2].pos = Vector2i(3, 2)
		x.units[3].hp = 1
		var card: Dictionary = x.units[2].skills[0]
		if id == &"teardown":
			card.reach = 2
		assert_str(BattleTerms.skill_mark(card)).is_equal("▲")
		var p := x.preview(0, NORTH)
		assert_str(BattleTerms.aim_outcome(x.units[3], p.units[3])).is_equal("HP 1→0 ✕")
		assert_str(BattleTerms.aim_outcome(x.units[1], p.units[1])).is_equal("Power 3→2" if id == &"thornwhip" else "Power 3→1")
		assert_str(BattleTerms.aim_outcome(x.units[0], p.units[0])).is_empty()
		x.use_skill(0, NORTH)
		assert_int(p.units[1].hp).is_equal(x.units[1].hp)


func test_preview_marks_statue_lost_with_its_copy() -> void:
	var x := _duel(&"thornwhip", [Vector2i(3, 1)])
	x.units[2].pos = Vector2i(3, 2)
	x.units[1].hp = 1
	x.units[3].hp = 1
	var p := x.preview(0, NORTH)
	assert_str(BattleTerms.aim_outcome(x.units[1], p.units[1])).is_equal("Power 1→0 ✕")
	assert_str(BattleTerms.skill_mark({own = true, kind = &"surge"})).is_equal("●")
	assert_str(BattleTerms.skill_mark({elem = true})).is_equal("◆")
	assert_str(BattleTerms.skill_mark({kind = &"strike"})).is_equal("●")
	assert_str(BattleTerms.skill_mark(NxContent.card(&"bankedheat"))).is_equal("○")
	assert_str(BattleHelp.rules_text()).contains("! Exposed")


func test_battle_help_opens_on_basics_and_can_show_each_section() -> void:
	var screen = load("res://battle/screen/battle.tscn").instantiate()
	add_child(screen)
	screen._show_rules()
	var layer: Node = screen.get_node("Rules")
	var picker: OptionButton = layer.find_children("*", "OptionButton", true, false)[0]
	var body: RichTextLabel = layer.find_children("*", "RichTextLabel", true, false)[0]
	assert_str(body.text).is_equal(BattleHelp.rules_text(0))
	var sections := BattleHelp.rules()
	for i in sections.size():
		picker.item_selected.emit(i)
		assert_str(body.text).contains(sections[i][0])
	picker.item_selected.emit(picker.item_count - 1)
	assert_str(body.text).is_equal(BattleHelp.rules_text())
	screen.free()
