extends GdUnitTestSuite
## The own thing of each monster of the test set (docs/battle/monsters.md §8), by the cards it begins with, and that an own
## announced attack is its Surge and not a second one.

const Shapes := preload("res://tests/battle/shapes.gd")
const NORTH := 0
const EAST := 1


## `species` as it begins (at `stage`, with the entries `ids` of its pools): its Copy, unit 2, at (3, 4), an enemy Copy, unit 3, at `foe`, on an empty board of 7 × 7 with
## the Statues at (3, 6) and (3, 0). The Copies have 5 HP and 9 AP; `own` more Copies of its side stand in the corner below. The enemy can announce a
## Jab and push.
func _field(species: StringName, foe := Vector2i(3, 3), ids: Array = [], own := 0, stage := 1) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	x.edge_falls = false
	var sp := NxContent.species(species)
	var pools := NxDrawnTree._pools(sp)
	var all: Array = pools.up + pools.passive + pools.mastery
	var a := NxBuild.unit(sp, stage, ids.map(func(id: String) -> Dictionary: return all.filter(func(e: Dictionary) -> bool: return e.id == id)[0]))
	var b := NxUnit.new()
	b.name = "B"
	b.skills = [NxContent.card(&"mitebite"), NxContent.card(&"shove")] as Array[Dictionary]
	for m: NxUnit in [a, b]:
		m.max_hp = 5
		m.max_ap = 9
		m.power = 3
		m.speed = 90 if m == a else 1
	a.copies = 1 + own
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	x._call_copy(x.units[0])
	x._call_copy(x.units[1])
	for k in own:
		x._call_copy(x.units[0])
		x.units[-1].pos = Vector2i(k, 6)
	x.units[2].pos = Vector2i(3, 4)
	x.units[3].pos = foe
	x.start()
	assert_int(x.active().index).is_equal(2)
	x.events.clear()
	return x


## Uses the skill of the acting Copy that has the mark `what` (`own`, `elem`, `strike`).
func _use(x: NxBattle, what: String, dir := NORTH) -> void:
	assert_bool(x.use_skill(x.active().skills.find_custom(func(c: Dictionary) -> bool: return c.has(what)), dir)).is_true()


func _next_turn(x: NxBattle, u: NxUnit) -> void:
	var serial := x.serial
	while x.serial == serial or x.active() != u:
		x.end_turn()


func test_none_of_the_test_set_begins_with_two_announced_attacks() -> void:
	for id in NxContent.TEST_SET:
		var sp := NxContent.species(id)
		var u := NxBuild.unit(sp)
		var waits := u.skills.filter(func(c: Dictionary) -> bool: return c.kind in [&"surge", &"leap"])
		assert_int(waits.size()).override_failure_message(id).is_equal(1)
		assert_that(BattleTerms.skill_word(waits[0])).is_equal(&"surge")
		assert_bool(NxBattle.does(waits[0], NxContent.skill(NxContent.tree(sp.element).skills[0]).also)).override_failure_message(id).is_true()      # the effect of its Element
		assert_int(u.skills.filter(func(c: Dictionary) -> bool: return c.has("own")).size()).override_failure_message(id).is_equal(0 if NxContent.skill(sp.signature).kind == &"passive" else 1)


func test_every_upgrade_and_mastery_of_the_test_set_changes_its_monster() -> void:
	for id in NxContent.TEST_SET:
		var sp := NxContent.species(id)
		var nodes := NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id.begins_with("own_"))
		assert_array(nodes.map(func(n: Dictionary) -> String: return n.id)).override_failure_message(id).contains(["own_up1", "own_mastery", "own_mastery2"])
		var plain := _what(NxBuild.unit(sp, 4))
		for n: Dictionary in nodes:
			for part: Dictionary in [n] + n.get("more", []):
				var alone := {id = n.id, name = n.name}.merged(part).duplicate()
				alone.erase("more")
				alone.erase("speed")
				assert_bool(_what(NxBuild.unit(sp, 4, [NxDrawnTree._entry(alone, "own")])) == plain).override_failure_message("%s: %s" % [id, n.name]).is_false()


func _what(u: NxUnit) -> Array:
	return [u.max_hp, u.movement, u.max_ap, u.power, u.speed, u.copies, u.copy_rounds, u.traits, u.skills]


## An upgrade of the Element goes on the Surge the monster has, also from a tree drawn while that was another.
func test_the_upgrades_of_the_element_go_on_the_own_surge() -> void:
	var sp := NxContent.species(&"sparkflies")
	var e: Dictionary = NxDrawnTree._pools(sp).up.filter(func(x: Dictionary) -> bool: return x.id == "elem_up4")[0]
	for on: StringName in [&"sparkdance", &"thunderstrike"]:
		var u := NxBuild.unit(sp, 4, [e.merged({on = on}, true)])
		assert_array([u.skills[0].id, u.skills[0].cost, u.skills[0].damage, u.skills[0].hits]).is_equal([&"sparkdance", 3, 3, 2])


## A heavy Surge, with the 3 AP of Core: it strikes a Copy and a Statue, as its card and its preview say, and the AI announces it.
func test_a_heavy_surge_costs_3_ap_and_takes_2_power() -> void:
	for x: Array in [[&"thornback", &"lash"], [&"emberfang", &"roar"]]:      # the Surge of the Element, and an own one
		var b := _field(x[0], Vector2i(3, 3), ["elem_up4"])
		var a := b.units[2]
		var i := a.skills.find_custom(func(c: Dictionary) -> bool: return c.has("elem"))
		assert_that(a.skills[i].id).is_equal(x[1])
		assert_str(CardLines.facts(a.skills[i])).starts_with("3 AP · announced · 3 dmg · 2 Power")
		assert_str(BattleTerms.card_text(a.skills[i])).contains("takes 2 Power from a Statue")
		b.units[1].pos = Vector2i(3, 2)
		a.ap = 2
		assert_bool(b.can_use(i)).is_false()
		a.ap = 3
		assert_bool(b.can_use(i)).is_true()
		var p := b.preview(i, NORTH)
		assert_str(BattleTerms.aim_outcome(b.units[3], p.units[3])).is_equal("HP 5→2")
		assert_str(BattleTerms.aim_outcome(b.units[1], p.units[1])).is_equal("Power 3→1")
		b.units[1].hp = 2                                          # what a plain Surge would leave standing
		var plan := NxAi.plan(b)
		assert_bool(plan.any(func(act: Dictionary) -> bool: return act.type == "skill" and act.i == i)).override_failure_message("%s: %s" % [x[0], plan]).is_true()
		b.units[1].hp = 3
		_use(b, "elem")
		assert_array([a.ap, b.units[3].hp, b.units[1].hp]).is_equal([0, 5, 3])
		_next_turn(b, a)
		assert_array([b.units[3].hp, b.units[1].hp]).is_equal([2, 1])


func test_an_own_surge_is_a_card_of_its_own_for_another_monster() -> void:
	for id: StringName in [&"roar", &"sparkdance", &"souledge", &"dustdive", &"stolenmask"]:
		var c := NxContent.foreign_card(id)
		assert_that(BattleTerms.skill_word(c)).is_equal(&"technique")
		assert_array(c.twists).is_empty()                          # without the effect of an Element
		assert_bool(BattleTerms.ALSO.has(c.also)).is_true()


func test_emberfang_has_1_ap_more_after_its_roar() -> void:
	var x := _field(&"emberfang")
	var a := x.units[2]
	_use(x, "own")
	assert_int(x.pending_area(a).size()).is_equal(6)
	_next_turn(x, a)
	assert_array([a.ap, a.risen, x.units[3].hp]).is_equal([10, true, 3])


func test_raincrane_pulls_and_leaves_a_flow() -> void:
	var x := _field(&"raincrane", Vector2i(3, 2))
	_use(x, "own")
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 3))
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.FLOW_S)


func test_duskviper_runs_through_and_steals_ap() -> void:
	var x := _field(&"duskviper")
	_use(x, "own")
	var a := x.units[2]
	assert_array([a.pos, a.boost]).is_equal([Vector2i(3, 2), 1])
	assert_array([x.units[3].hp, x.units[3].boost]).is_equal([4, -1])
	assert_str(BattleTerms.card_text(a.skills[0])).contains("steals 1 AP")


func test_sparkflies_have_a_light_mark_around_their_surge() -> void:
	var x := _field(&"sparkflies", Vector2i(4, 2))
	var a := x.units[2]
	_use(x, "own")
	assert_array(x.pending_area(a)).contains_exactly_in_any_order([Vector2i(3, 2), Vector2i(3, 1)])
	assert_array(x.pending_light(a)).contains_exactly_in_any_order([Vector2i(3, 3), Vector2i(2, 2), Vector2i(4, 2), Vector2i(2, 1), Vector2i(4, 1), Vector2i(3, 0)])
	assert_int(a.haste_next).is_equal(10)
	x.units[2].skills[0].damage = 2
	_next_turn(x, a)
	assert_array([x.units[3].hp, x.units[1].hp]).is_equal([4, 3])  # 1 to a Copy, nothing to a Statue


func test_rootcrag_pushes_on_who_stands_in_its_way() -> void:
	var x := _field(&"rootcrag")
	assert_bool(x.step(NORTH)).is_true()
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 3), Vector2i(3, 2)])
	assert_int(NxBuild.unit(NxContent.species(&"rootcrag"), 2).max_hp).is_equal(NxStats.natural(2)[0] + 1)


func test_bellwarden_moves_the_whole_board_once() -> void:
	var x := _field(&"bellwarden", Vector2i(0, 2), [], 1)
	_use(x, "own", EAST)
	assert_array([x.units[2].pos, x.units[3].pos, x.units[4].pos]).is_equal([Vector2i(3, 4), Vector2i(1, 2), Vector2i(1, 6)])
	assert_bool(x.can_use(0)).is_false()


func test_reedtoad_is_back_a_round_sooner_and_has_1_ap_more() -> void:
	var x := _field(&"reedtoad")
	assert_int(x.units[2].ap).is_equal(10)                         # its first turn
	x._damage(x.units[2], 9, "test", &"edge")
	assert_int(x.units[0].next_copy).is_equal(2)
	var u := NxBuild.unit(NxContent.species(&"reedtoad"), 4, NxDrawnTree._pools(NxContent.species(&"reedtoad")).mastery.filter(func(e: Dictionary) -> bool: return e.id == "own_mastery"))
	assert_array([u.skills[-1].id, u.skills[-1].also]).is_equal([&"tonguesnap", &"swallow"])


func test_bladesoul_goes_through_as_its_surge_acts() -> void:
	var x := _field(&"bladesoul")
	var a := x.units[2]
	_use(x, "own")
	x._enter(x.units[3], Vector2i(2, 3), "push")                   # into its Thorns
	assert_int(x.units[3].hp).is_equal(4)
	_next_turn(x, a)
	assert_array([a.pos, x.units[3].hp]).is_equal([Vector2i(3, 2), 2])      # straight ahead, not aside
	x = _field(&"bladesoul", Vector2i(3, 2))
	_use(x, "own")
	_next_turn(x, x.units[2])
	assert_int(x.units[2].pos.y).is_equal(2)                       # the middle is taken: beside it


func test_galehound_leaves_flows_where_it_ran() -> void:
	var x := _field(&"galehound", Vector2i(0, 0))
	_use(x, "own")
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 2))
	assert_array([x.ground(Vector2i(3, 4)), x.ground(Vector2i(3, 3))]).is_equal([NxBattle.FLOW_N, NxBattle.FLOW_N])


func test_dustvulture_leaps_before_its_surge_acts_and_lays_a_block() -> void:
	var x := _field(&"dustvulture")
	var a := x.units[2]
	var i := a.skills.find_custom(func(c: Dictionary) -> bool: return c.has("own"))
	assert_bool(x.picks(a, a.skills[i], NORTH).has(Vector2i(4, 4))).is_true()
	x.use_skill(i, NORTH, Vector2i(4, 4))
	assert_int(x.ground(Vector2i(4, 4))).is_equal(NxBattle.BLOCK)
	assert_array(x.pending_area(a)).contains_exactly_in_any_order([Vector2i(3, 1), Vector2i(3, 3), Vector2i(2, 2), Vector2i(4, 2)])
	_next_turn(x, a)
	assert_array([a.pos, x.units[3].hp]).is_equal([Vector2i(3, 2), 3])
	x = _field(&"dustvulture", Vector2i(5, 3))                     # the AI looks at every way that lands near an enemy
	a = x.units[2]
	assert_array(range(4).filter(func(d: int) -> bool: return NxAi._worth(x, a, a.skills[i], d))).is_equal([NORTH, EAST])


func test_kilnguard_is_not_moved_while_its_surge_waits() -> void:
	var x := _field(&"kilnguard", Vector2i(3, 5))
	var a := x.units[2]
	_use(x, "elem")
	x.use_skill(1, NORTH)                                          # B shoves it
	assert_that(a.pos).is_equal(Vector2i(3, 4))
	_next_turn(x, a)
	x._push(a, Vector2i(1, 0), 1)
	assert_that(a.pos).is_equal(Vector2i(4, 4))


func test_razorgrass_cuts_all_around_and_is_covered() -> void:
	var x := _field(&"razorgrass")
	_use(x, "own")
	assert_array([x.units[3].hp, x.units[2].ward]).is_equal([4, true])
	x = _field(&"razorgrass", Vector2i(3, 3), ["own_mastery"])     # Wild Growth: larger with every use
	_use(x, "own")
	var a := x.units[2]
	assert_int(x.area(a, a.skills[0], NORTH).size()).is_equal(8)


func test_thornback_holds_and_hurts_who_is_held() -> void:
	var x := _field(&"thornback")
	var a := x.units[2]
	_use(x, "own")
	assert_array([x.units[3].hp, x.units[3].held]).is_equal([5, 1])
	x.end_turn()
	assert_bool(range(4).any(x.can_step)).is_false()
	_next_turn(x, a)
	_use(x, "own")                                                 # a turn later it is still held, and hurt
	assert_int(x.units[3].hp).is_equal(4)
	x = _field(&"thornback", Vector2i(3, 3), ["own_up1"])          # pushed out of reach it is held all the same
	_use(x, "own")
	assert_array([x.units[3].pos, x.units[3].held]).is_equal([Vector2i(3, 2), 1])


func test_leechtide_feeds_the_others_twice_and_does_not_fall() -> void:
	var x := _field(&"leechtide", Vector2i(0, 0), [], 2)
	_use(x, "own")
	assert_array([2, 4, 5].map(func(i: int) -> int: return x.units[i].hp)).is_equal([5, 6, 6])
	assert_int(x.units[0].hp).is_equal(3)
	assert_int(x.uses_left(x.units[2], x.units[2].skills[0])).is_equal(1)


func test_hollowmask_turns_what_waits_around_it() -> void:
	var x := _field(&"hollowmask")
	var foe := x.units[3]
	foe.pending = {skill = 0, dir = 2}                             # at Hollowmask
	_use(x, "own")
	assert_array([int(foe.pending.get("dir", 0)), x.units[2].ward]).is_equal([0, true])
	assert_int(x.units[2].hp).is_equal(5)
	x = _field(&"hollowmask", Vector2i(3, 2))                      # out of its squares
	x.units[3].pending = {skill = 0, dir = 1}
	var before := x.units[3].pending
	_use(x, "own")
	assert_int(int(before.dir)).is_equal(1)


func test_thundereel_strikes_and_pushes_on_all_sides() -> void:
	var x := _field(&"thundereel", Vector2i(3, 3), [], 1)
	x.units[4].pos = Vector2i(5, 4)
	_use(x, "own")
	assert_array([x.units[3].pos, x.units[3].hp]).is_equal([Vector2i(3, 2), 4])
	assert_array([x.units[4].pos, x.units[4].hp]).is_equal([Vector2i(6, 4), 4])      # the own side too
