extends GdUnitTestSuite
## The own skills that hunt Statues: announced attacks of odd shapes, from other places, at other prices.

const Shapes := preload("res://tests/battle/shapes.gd")

const NORTH := 0
const EAST := 1


## An empty board of 7 × 7: the Statue of A at (3, 6), that of B at (3, 0); one Copy of A at (3, 4) with `card` as its own
## skill, `copies` − 1 more of it in the corner below, one Copy of B at (6, 6) that can shove. All have 3 HP and 9 AP.
func _field(card: Dictionary, copies := 1) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	var own := {id = &"test", name = "Test", kind = &"surge", cost = 2, damage = 1, push = 0, shape = &"front", reach = 0, lays = &"block", hits = 1,
			also = &"", uses = 0, own = true, twists = [] as Array[StringName]}
	own.merge(card, true)
	var a := NxUnit.new()
	var b := NxUnit.new()
	for m: NxUnit in [a, b]:
		m.name = "A" if m == a else "B"
		m.max_hp = 3
		m.max_ap = 9
		m.copies = 3
		m.power = 2
	a.speed = 9
	a.skills = [own, NxContent.card(&"shove")] as Array[Dictionary]
	b.skills = [NxContent.card(&"shove")] as Array[Dictionary]
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	for k in copies:
		x._call_copy(x.units[0])
		x.units[-1].pos = Vector2i(3, 4) if k == 0 else Vector2i(k - 1, 6)
	x._call_copy(x.units[1])
	x.units[-1].pos = Vector2i(6, 6)
	for st: NxUnit in [x.units[0], x.units[1]]:
		st.copies = x.copies_of(st)
	x.start()
	for st: NxUnit in [x.units[0], x.units[1]]:
		st.copies = 3
		st.next_copy = 1 + st.copy_rounds
	x.events.clear()
	return x


func _foe(x: NxBattle) -> NxUnit:
	return x.living(1)[0]


## Its next turn begins: the attack has acted.
func _act(x: NxBattle) -> void:
	while not x.over and not x.units[2].pending.is_empty():
		x.end_turn()


func _has(cells: Array[Vector2i], list: Array) -> void:
	assert_array(cells).contains_exactly_in_any_order(list)


func test_a_column_passes_blocks_and_its_own_side() -> void:
	var x := _field({also = &"column"}, 2)
	var a := x.units[2]
	x.units[3].pos = Vector2i(3, 3)
	x.terrain[2 * 7 + 3] = NxBattle.BLOCK
	_has(x.area(a, a.skills[0], NORTH), [Vector2i(3, 2), Vector2i(3, 1)])
	_foe(x).pos = Vector2i(3, 1)
	x.use_skill(0, NORTH)
	_act(x)
	assert_array([x.units[3].hp, _foe(x).hp]).is_equal([3, 2])
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.PLAIN)


func test_a_river_goes_the_way_the_flows_carry() -> void:
	var x := _field({also = &"river", shape = &"line2"})
	x.terrain[3 * 7 + 3] = NxBattle.FLOW_E
	_has(x.area(x.units[2], x.units[2].skills[0], NORTH), [Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)])
	x.terrain[3 * 7 + 4] = NxBattle.FLOW_W                         # two that carry into each other: it ends
	_has(x.area(x.units[2], x.units[2].skills[0], NORTH), [Vector2i(3, 3), Vector2i(4, 3)])


func test_a_shock_runs_through_everyone_side_by_side_into_the_statue() -> void:
	var x := _field({also = &"conduct"}, 2)
	x.units[1].hp = 1
	x.units[2].pos = Vector2i(3, 3)
	_foe(x).pos = Vector2i(3, 2)
	x.units[3].pos = Vector2i(3, 1)
	var foe := _foe(x)
	x.use_skill(0, NORTH)
	_has(x.pending_area(x.units[2]), [Vector2i(3, 2), Vector2i(3, 1), Vector2i(3, 0)])
	_act(x)
	assert_int(x.winner).is_equal(0)
	assert_array([x.units[3].hp, foe.hp]).is_equal([2, 2])


func test_a_block_in_a_cone_burst_strikes_around_it() -> void:
	var x := _field({also = &"shrapnel", shape = &"line2"})
	x.terrain[2 * 7 + 3] = NxBattle.BLOCK
	_foe(x).pos = Vector2i(2, 2)
	x.use_skill(0, NORTH)
	_has(x.pending_area(x.units[2]), [Vector2i(3, 3), Vector2i(3, 2), Vector2i(3, 1), Vector2i(2, 2), Vector2i(4, 2)])
	_act(x)                                                        # the Block is gone by then, its squares are not
	assert_int(_foe(x).hp).is_equal(2)
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.PLAIN)


func test_an_attack_from_every_own_copy_and_one_from_the_statue_too() -> void:
	var x := _field({also = &"host"}, 2)
	_has(x.area(x.units[2], x.units[2].skills[0], NORTH), [Vector2i(3, 3), Vector2i(0, 5)])
	x = _field({also = &"twin", shape = &"ring"})
	x.units[2].pos = Vector2i(0, 0)
	_has(x.area(x.units[2], x.units[2].skills[0], NORTH), [Vector2i(1, 0), Vector2i(0, 1), Vector2i(3, 5), Vector2i(2, 6), Vector2i(4, 6)])


func test_attacks_set_on_a_chosen_square() -> void:
	var x := _field({also = &"lob", shape = &"spot", reach = 3, twists = [&"splash"] as Array[StringName]})
	var a := x.units[2]
	assert_bool(x.picks(a, a.skills[0], 0).all(func(c: Vector2i) -> bool: return absi(c.x - 3) + absi(c.y - 4) == 3)).is_true()
	x.use_skill(0, NORTH, Vector2i(5, 3))
	_has(x.pending_area(a), [Vector2i(5, 3)])
	_has(x.pending_light(a), [Vector2i(5, 2), Vector2i(6, 3), Vector2i(5, 4), Vector2i(4, 3)])
	x._enter(a, Vector2i(2, 4), "push")                            # it moves with its Copy
	_has(x.pending_area(a), [Vector2i(4, 3)])
	x = _field({also = &"geyser", shape = &"plus", reach = 2})
	assert_bool(x.can_use(0)).is_false()                           # no Flow
	x.terrain[3 * 7 + 4] = NxBattle.FLOW_E
	assert_bool(x.can_use(0)).is_true()
	x.use_skill(0, NORTH, Vector2i(4, 3))
	_has(x.pending_area(x.units[2]), [Vector2i(4, 3), Vector2i(4, 2), Vector2i(5, 3), Vector2i(4, 4), Vector2i(3, 3)])


func test_an_attack_from_an_enemy_copy_goes_where_that_one_goes() -> void:
	var x := _field({also = &"guise", shape = &"ring", reach = 3, twists = [&"nailed"] as Array[StringName]})
	assert_bool(x.can_use(0)).is_false()                           # nobody within 3
	var foe := _foe(x)
	foe.pos = Vector2i(3, 1)
	x.use_skill(0, NORTH, Vector2i(3, 1))
	assert_int(foe.held).is_not_equal(0)
	assert_bool(x.pending_area(x.units[2]).has(Vector2i(3, 0))).is_true()
	x._enter(foe, Vector2i(5, 1), "push")
	_has(x.pending_area(x.units[2]), [Vector2i(5, 0), Vector2i(6, 1), Vector2i(5, 2), Vector2i(4, 1)])
	Shapes.blow(x, foe, 9)
	assert_bool(x.units[2].pending.is_empty()).is_true()


func test_attacks_that_move_their_copy_first() -> void:
	var x := _field({also = &"stoop", shape = &"ring", reach = 2})
	x.units[2].pos = Vector2i(3, 3)
	x.use_skill(0, NORTH)
	assert_bool(x.pending_area(x.units[2]).has(Vector2i(3, 0))).is_true()
	_foe(x).pos = Vector2i(3, 1)                                   # its landing is taken: one square short
	assert_bool(x.pending_area(x.units[2]).has(Vector2i(3, 0))).is_false()
	_act(x)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 2))
	assert_int(_foe(x).hp).is_equal(2)
	x = _field({also = &"sail", shape = &"broadside"})
	x.units[1].hp = 1
	x.units[2].pos = Vector2i(2, 2)
	x.use_skill(0, NORTH)
	_has(x.pending_area(x.units[2]), [Vector2i(1, 1), Vector2i(3, 1), Vector2i(1, 0), Vector2i(3, 0)])
	_act(x)
	assert_that(x.units[2].pos).is_equal(Vector2i(2, 0))
	assert_int(x.winner).is_equal(0)


func test_what_an_attack_costs_after_a_push_and_with_movement() -> void:
	var x := _field({also = &"chased"})
	var a := x.units[2]
	_foe(x).pos = Vector2i(3, 3)
	assert_int(x.cost_of(a, 0)).is_equal(2)
	x.use_skill(1, NORTH)
	assert_int(x.cost_of(a, 0)).is_equal(1)
	x = _field({also = &"strider", kind = &"leap", reach = 3})
	a = x.units[2]
	a.pace = 1
	a.ap = 1
	assert_bool(x.can_use(0)).is_true()
	x.use_skill(0, NORTH)
	assert_int(a.pace).is_equal(0)


func test_an_attack_is_wider_from_who_stood_still_and_an_omen_stays_on_its_squares() -> void:
	var x := _field({also = &"steady", shape = &"arc"})
	x.use_skill(0, NORTH)
	assert_int(x.pending_area(x.units[2]).size()).is_equal(6)
	x = _field({also = &"steady", shape = &"arc"})
	x.step(EAST)
	x.use_skill(0, NORTH)
	assert_int(x.pending_area(x.units[2]).size()).is_equal(3)
	x = _field({also = &"omen", twists = [&"afterstep"] as Array[StringName]})
	x.use_skill(0, NORTH)
	assert_int(x.active().index).is_equal(2)                       # one free step yet
	x.step(EAST)
	assert_that(x.units[2].pos).is_equal(Vector2i(4, 4))
	_has(x.pending_area(x.units[2]), [Vector2i(3, 3)])
	assert_int(x.active().index).is_not_equal(2)


func test_what_happens_as_an_attack_is_announced() -> void:
	var x := _field({also = &"reel", shape = &"line3"})
	_foe(x).pos = Vector2i(3, 1)
	x.use_skill(0, NORTH)
	assert_that(_foe(x).pos).is_equal(Vector2i(3, 2))
	x = _field({also = &"clutch", shape = &"line2"})
	_foe(x).pos = Vector2i(3, 2)
	x.use_skill(0, NORTH)
	assert_bool(x.can_step(EAST)).is_false()
	x = _field({twists = [&"shake", &"sap"] as Array[StringName]})
	_foe(x).pos = Vector2i(4, 4)
	x.use_skill(0, NORTH)
	assert_that(_foe(x).pos).is_equal(Vector2i(6, 4))
	assert_int(x.units[2].hp).is_equal(4)


func test_a_twist_comes_on_top_and_pincers_take_one_power_more_from_a_statue() -> void:
	var x := _field({also = &"column", twists = [&"advance", &"gather"] as Array[StringName]})
	x.use_skill(0, NORTH)
	_act(x)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 3))
	assert_int(x.units[2].ap).is_equal(11)
	for k in 2:
		x = _field({twists = [&"pincer"] as Array[StringName]}, 2)
		x.units[1].max_hp = 3
		x.units[1].hp = 3
		x.units[2].pos = Vector2i(3, 1)
		x.units[3].pos = Vector2i(2 + 3 * k, 0)
		x.use_skill(0, NORTH)
		_act(x)
		assert_int(x.units[1].hp).is_equal(1 + k)


func test_the_words_of_the_cards_and_the_special_shapes() -> void:
	for id in NxContent.skill_ids():
		assert_bool(BattleTerms.card_text(NxContent.card(id)).contains("{n}")).is_false()
	for shape: StringName in BattleTerms.SPECIAL_NEXT:             # the larger form holds the smaller one
		for c: Vector2i in BattleTerms.SHAPES[shape]:
			assert_bool(BattleTerms.SHAPES[BattleTerms.SPECIAL_NEXT[shape]].has(c)).is_true()
	var spit := NxContent.species(&"emberspit")
	var u := NxBuild.unit(spit, 4, NxContent.own_nodes(spit).filter(func(n: Dictionary) -> bool: return n.id in ["own_up1", "own_mastery"]).map(NxDrawnTree._entry.bind("own")))
	assert_array(u.skills[0].twists).is_equal([&"splash"])
	assert_that(u.skills[0].also).is_equal(&"lobany")


## The own skill of `id` as its mastery `k` leaves it.
func _mastered(id: StringName, k: int) -> Dictionary:
	var sp := NxContent.species(id)
	var u := NxBuild.unit(sp)
	for change: Dictionary in [sp.masteries[k - 1]] + sp.masteries[k - 1].get("more", []):
		NxBuild._apply_node(u, NxContent.own_change(sp, change))
	return u.skills.filter(func(c: Dictionary) -> bool: return c.id == sp.signature)[0]


func test_what_a_mastery_adds_to_an_own_skill_beside_a_copy_or_safety() -> void:
	# at once: AP or Speed gone from who it struck
	for m: Array in [[&"barkbeetles", 1, "robbed"], [&"cinderwasps", 1, "slow"], [&"tombgate", 2, "slow"]]:
		var x := _field(_mastered(m[0], m[1]))
		_foe(x).pos = Vector2i(3, 5) if m[0] == &"tombgate" else Vector2i(3, 3)
		x.use_skill(0, NORTH)
		if m[2] == "slow":
			assert_int(_foe(x).haste_next).override_failure_message(m[0]).is_equal(-10)
		else:
			x.end_turn()
			assert_int(_foe(x).ap).override_failure_message(m[0]).is_equal(8)
	# as it is announced: who stands in it is held
	for m: Array in [[&"inkshade", 2], [&"galelocusts", 2]]:
		var x := _field(_mastered(m[0], m[1]))
		_foe(x).pos = Vector2i(3, 3)
		x.use_skill(0, NORTH)
		assert_int(_foe(x).held).override_failure_message(m[0]).is_greater(0)
	# once it has acted
	var h := _field(_mastered(&"nightheron", 2))
	h.units[0].hp = 9                                              # its ring reaches its own Statue
	h.use_skill(0, NORTH)
	_act(h)
	assert_int(h.units[2].haste_next).is_equal(10)
	var t := _field(_mastered(&"duneants", 2))
	t.units[2].pos = Vector2i(3, 1)
	t.units[1].hp = 4
	t.use_skill(0, NORTH)
	_act(t)
	assert_int(t.units[2].ap).is_equal(11)
	var y := _field({})
	assert_int(y.area(y.units[2], _mastered(&"leafspecter", 2), NORTH).size()).is_greater(y.area(y.units[2], NxContent.card(&"leafomen"), NORTH).size())
	assert_int(y.light_area(y.units[2], _mastered(&"hivemite", 2), NORTH).size()).is_greater(y.light_area(y.units[2], NxContent.card(&"mitebite"), NORTH).size())
