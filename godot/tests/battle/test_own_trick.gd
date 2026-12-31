extends GdUnitTestSuite
## The own skills that are tricks: a passive or a card of one monster alone (docs/battle/monsters.md).

const Shapes := preload("res://tests/battle/shapes.gd")


## One Copy of A (unit 2) at (3, 4) facing the first of B (unit 3) at (3, 3); the second of B at (0, 0); the Statues at (3, 6)
## and (3, 0). With two Copies of A those of B are units 4 and 5. A Copy has 3 HP, A 9 AP, B is slower.
func _duel(skills: Array, traits: Array = [], copies := 1) -> NxBattle:
	var a := _monster("A", 3, skills, copies)
	a.max_ap = 9
	a.traits.assign(traits)
	NxBattle.SIZE = 7
	var b := _monster("B", 1, [&"shove", &"lash"], 2)
	Shapes.small(a)
	Shapes.small(b)
	var x := NxBattle.new()
	x.terrain.resize(49)
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	for st: NxUnit in [x.units[0], x.units[1]]:
		for k in st.mould.copies:
			x._call_copy(st)
	x.start()
	Shapes.room(x, 2)
	x.units[2].pos = Vector2i(3, 4)
	x.units[2 + copies].pos = Vector2i(3, 3)
	x.units[3 + copies].pos = Vector2i(0, 0)
	return x


func _monster(name: String, speed: int, skills: Array, at_start: int) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 3
	u.max_ap = 3
	u.movement = speed
	u.speed = speed
	u.copies = at_start
	u.power = 2
	for id: StringName in skills:
		var c := NxContent.card(id)
		c.kin = false
		c.elem = NxContent.element_ids().any(func(e: StringName) -> bool: return NxContent.tree(e).skills[0] == id)
		u.skills.append(c)
	return u


func _turn_of(x: NxBattle, u: NxUnit) -> void:
	x.end_turn()
	while x.active() != u:
		x.end_turn()


func test_the_passives_that_act_as_it_announces() -> void:
	var x := _duel([&"wail"], [&"grasp", &"grasphold"])
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 3))
	assert_int(x.units[3].held).is_equal(2)                        # its turn has begun
	x = _duel([&"wail"], [&"grasp", &"grasp3", &"graspap"])
	x.units[3].pos = Vector2i(0, 4)
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(2, 4))
	assert_int(x.units[2].boost).is_equal(1)
	x = _duel([&"blaze"], [&"haze", &"hazegain"])
	x.use_skill(0, 0)
	assert_array([x.active().index, x.units[3].ap, x.units[2].boost]).is_equal([3, 2, 1])
	x = _duel([&"thunderstrike"], [&"blind"])
	x.use_skill(0, 0, Vector2i(3, 3))                              # the light mark on who stands ahead
	assert_int(x.units[3].held).is_equal(2)
	x = _duel([&"thunderstrike"], [&"shock", &"shockstatue"])
	x.units[4].pos = Vector2i(2, 6)                                # beside the Statue of A
	x.use_skill(0, 0)
	assert_array([x.units[3].pos, x.units[4].pos]).is_equal([Vector2i(3, 2), Vector2i(1, 6)])
	x = _duel([&"thunderstrike"], [&"shock"])                      # once for the attack, not again for its upgrade
	x.units[2].skills[0].twists = [&"hasten"] as Array[StringName]
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 2))


func test_the_leap_before_the_attack_is_marked_and_a_body_in_the_way_stops_it() -> void:
	var x := _duel([&"blaze"], [&"tigerpounce", &"tigerpouncefree"])
	x.units[3].pos = Vector2i(6, 6)
	x.units[3].hp = 2
	x.use_skill(0, 0)
	assert_array(x.pending_area(x.units[2])).contains_exactly_in_any_order([Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2)])
	x.units[3].pos = Vector2i(3, 3)
	assert_bool(Vector2i(3, 3) in x.pending_area(x.units[2])).is_true()
	x.units[3].pos = Vector2i(3, 2)
	while x.active().index != 2:
		x.end_turn()
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 3))
	assert_int(x.units[3].hp).is_equal(0)
	assert_int(x.units[2].free_steps).is_equal(3)
	x = _duel([&"blaze"], [&"tigerpounce", &"tigerpounce2", &"tigerpounceover"])
	x.use_skill(0, 0)
	assert_bool(Vector2i(3, 0) in x.pending_area(x.units[2])).is_true()      # over who stands ahead


func test_what_follows_once_the_attack_has_acted() -> void:
	var x := _duel([&"windblade"], [&"sown", &"sownap"])
	x.units[3].pos = Vector2i(6, 6)
	x.use_skill(0, 0)
	_turn_of(x, x.units[2])                                        # it leaves its free step
	var new_one := x.units[-1]
	assert_array([new_one.pos, new_one.copy_of, new_one.boost]).is_equal([Vector2i(3, 2), 0, 1])
	assert_int(x.units[0].next_copy).is_equal(0)
	x = _duel([&"thunderstrike"], [&"ball", &"ballpush"])
	x.units[3].pos = Vector2i(5, 3)
	x.use_skill(0, 0, Vector2i(4, 3))
	while x.active().index != 2:
		x.end_turn()
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(4, 3), Vector2i(6, 3)])
	x = _duel([&"wail"], [&"echo"])                                # it waits again, but the Copy has its turn
	x.use_skill(0, 0)
	x.units[3].hp = 2
	_turn_of_again(x)
	assert_int(x.units[3].hp).is_equal(1)
	assert_bool(x.units[2].pending.is_empty()).is_false()
	assert_bool(x.can_step(1)).is_true()
	assert_bool(x.can_use(0)).is_false()
	_turn_of(x, x.units[2])
	assert_bool(x.units[3].alive).is_false()
	assert_bool(x.units[2].pending.is_empty()).is_true()


func _turn_of_again(x: NxBattle) -> void:
	while x.active().index != 2:
		x.end_turn()


func test_a_flame_acts_as_its_copy_falls_and_a_thread_catches_one() -> void:
	var x := _duel([&"blaze"], [&"pyre"])
	x.units[2].hp = 1
	x.units[3].hp = 4
	x.units[3].skills[0].damage = 1
	x.units[3].skills[0].push = 0
	x.use_skill(0, 0)
	x.use_skill(0, 2)                                              # B fells it
	assert_bool(x.units[2].alive).is_false()
	assert_int(x.units[3].hp).is_equal(2)
	x = _duel([&"blaze"], [&"thread", &"threadhold"])
	x.end_turn()
	x.units[2].hp = 1
	x.units[3].skills[0].damage = 1
	x.units[3].hp = 6
	x.use_skill(0, 2)
	assert_array([x.units[2].alive, x.units[2].hp, x.units[2].pos, x.units[3].held, x.units[3].hp]).is_equal([true, 1, Vector2i(3, 5), 1, 5])
	x.units[2].pos = Vector2i(3, 4)
	x.units[3].used.clear()
	x.use_skill(0, 2)
	assert_bool(x.units[2].alive).is_false()                       # once a battle


func test_what_an_enemy_brings_upon_itself() -> void:
	var x := _duel([&"shove"], [&"static", &"staticslow"])
	x.end_turn()
	x.use_skill(0, 2)
	assert_array([x.units[3].ap, x.units[3].haste_next]).is_equal([0, -10])
	x = _duel([&"clawgrip"], [&"snap"])
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_int(x.units[3].held).is_equal(1)
	x.units[4].pos = Vector2i(2, 3)
	x._enter(x.units[4], Vector2i(2, 3))                           # on a diagonal: only with Bright Lure
	assert_int(x.units[4].held).is_equal(0)
	x = _duel([&"needles"], [&"impale", &"larder"])
	x.units[3].hp = 1
	x.use_skill(0, 0)
	assert_int(x.active().index).is_equal(3)
	x.step(0)
	assert_bool(x.units[3].alive).is_false()
	assert_int(x.units[2].boost).is_equal(2)
	x = _duel([&"shift"], [&"bewitch", &"witchturn"])
	x.units[3].pos = Vector2i(3, 2)
	x.units[3].pending = {skill = 1, dir = 2}
	x.use_skill(0, 0)
	assert_array([x.units[3].pos, x.units[3].held, x.units[3].pending.dir]).is_equal([Vector2i(3, 4), 1, 0])


func test_the_light_of_a_fairy_ring_hurts_enemies_beside_the_own_statue_alone() -> void:
	var x := _duel([&"wail"], [&"fairyring"], 2)
	x.units[3].pos = Vector2i(2, 6)
	x.units[5].pos = Vector2i(4, 6)
	x.use_skill(0, 0)
	assert_bool(Vector2i(4, 6) in x.pending_light(x.units[2])).is_true()
	x.end_turn()
	_turn_of_again(x)
	assert_array([x.units[3].hp, x.units[5].hp]).is_equal([3, 2])


func test_flows_of_the_moat_and_the_pool() -> void:
	var x := _duel([&"lilymoat"])
	x.use_skill(0, 1)
	for c: Vector2i in [Vector2i(3, 5), Vector2i(2, 6), Vector2i(4, 6)]:
		assert_int(x.ground(c)).is_equal(NxBattle.FLOW_E)
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.PLAIN)
	x = _duel([&"whirlpool"], [&"rapids"])
	x.use_skill(0, 0)
	assert_array([x.ground(Vector2i(3, 3)), x.ground(Vector2i(4, 3)), x.ground(Vector2i(4, 5)), x.ground(Vector2i(2, 5)), x.ground(Vector2i(2, 3))]).is_equal(
			[NxBattle.FLOW_E, NxBattle.FLOW_S, NxBattle.FLOW_W, NxBattle.FLOW_N, NxBattle.FLOW_E])
	x.units[3].pending = {skill = 1, dir = 2}
	assert_that(x._acts_at(x.units[3], x.pending_card(x.units[3]))).is_equal(Vector2i(5, 3))      # Rapids: 2 squares, and the marks know it
	x.end_turn()
	assert_that(x.units[3].pos).is_equal(Vector2i(5, 3))
	x = _duel([&"rivulet"], [&"drown"])
	x.use_skill(0, 0)
	x.end_turn()
	assert_int(x.units[3].held).is_equal(1)


func test_the_cards_that_move_others() -> void:
	var x := _duel([&"toll"])
	x.units[4].pos = Vector2i(3, 2)
	x.use_skill(0, 1)
	assert_array([x.units[2].pos, x.units[3].pos, x.units[4].pos]).is_equal([Vector2i(3, 4), Vector2i(4, 3), Vector2i(4, 2)])
	x = _duel([&"toll"], [&"tollpin"])                             # a row is moved once; onto its Statue
	x.units[4].pos = Vector2i(3, 1)
	x.use_skill(0, 0)
	assert_array([x.units[3].pos, x.units[4].pos, x.units[4].held, x.units[3].held]).is_equal([Vector2i(3, 2), Vector2i(3, 0), 1, 1])
	x = _duel([&"slippast"], [&"slipstep"])
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos, x.units[2].free_steps]).is_equal([Vector2i(3, 2), Vector2i(3, 4), 1])
	x = _duel([&"tailwhirl"], [&"dizzy"])
	x.units[4].pos = Vector2i(4, 4)
	x.units[3].pending = {skill = 1, dir = 2}
	x.put_ground(Vector2i(3, 5), NxBattle.BLOCK)
	x.use_skill(0, 0)                                              # the one in the east cannot go south, so the north one stays too
	assert_array([x.units[3].pos, x.units[4].pos]).is_equal([Vector2i(3, 3), Vector2i(4, 4)])
	x.put_ground(Vector2i(3, 5), NxBattle.PLAIN)
	x.units[2].used.clear()
	x.use_skill(0, 0)
	assert_array([x.units[3].pos, x.units[4].pos, x.units[3].pending.dir]).is_equal([Vector2i(4, 4), Vector2i(3, 5), 3])
	x = _duel([&"gateslam"], [&"gatepin"])
	x.use_skill(0, 0)
	assert_array([x.units[3].pos, x.ground(Vector2i(3, 3)), x.units[3].held]).is_equal([Vector2i(3, 2), NxBattle.BLOCK, 1])


func test_the_cards_that_move_its_own_side() -> void:
	var x := _duel([&"mothflight"], [&"flighthaste"], 2)
	x.units[2].skills[0].reach = 2
	x.units[3].pos = Vector2i(5, 4)
	x.use_skill(0, 1)
	assert_array([x.units[2].pos, x.units[3].pos, x.units[3].haste_next]).is_equal([Vector2i(5, 4), Vector2i(6, 4), 20])
	x = _duel([&"galewake"])
	x.units[3].pos = Vector2i(6, 3)
	x.use_skill(0, 1)
	assert_that(x.units[2].pos).is_equal(Vector2i(5, 4))
	assert_array([x.ground(Vector2i(3, 4)), x.ground(Vector2i(4, 4)), x.ground(Vector2i(5, 4))]).is_equal([NxBattle.FLOW_E, NxBattle.FLOW_E, NxBattle.PLAIN])
	x = _duel([&"walkingroots"])                                   # out of the attack that holds the Statue
	x.use_skill(0, 0, Vector2i(2, 6))
	assert_that(x.units[0].pos).is_equal(Vector2i(2, 6))
	x.units[2].used.clear()
	assert_bool(x.can_use(0)).is_false()
	x = _duel([&"sanddive"], [&"quicksand"])
	assert_bool(x.can_use(0)).is_false()                           # no Block
	x.put_ground(Vector2i(1, 0), NxBattle.BLOCK)
	x.use_skill(0, 0, Vector2i(1, 0))
	assert_that(x.units[2].pos).is_equal(Vector2i(1, 0))
	assert_array([x.ground(Vector2i(1, 0)), x.ground(Vector2i(3, 4)), x.units[4].held]).is_equal([NxBattle.PLAIN, NxBattle.BLOCK, 1])


func test_a_block_is_eaten_and_a_light_is_snuffed_out() -> void:
	var x := _duel([&"gnaw"], [&"gnawap", &"mound"])
	x.put_ground(Vector2i(2, 4), NxBattle.BLOCK)
	x.use_skill(0, 3)
	assert_array([x.units[2].hp, x.units[2].ap, x.units[-1].pos, x.units[-1].copy_of]).is_equal([4, 10, Vector2i(2, 4), 0])
	x = _duel([&"snuffout"], [&"relight"])
	x.units[3].pending = {skill = 1, dir = 2}
	x.use_skill(0, 0)
	assert_bool(x.units[2].alive).is_false()
	assert_bool(x.units[3].pending.is_empty()).is_true()
	assert_int(x.units[0].next_copy).is_equal(2)


## Every own skill of this kind can be read, used in every direction and seen before it is used.
func test_every_trick_has_words_and_a_preview() -> void:
	for id in NxContent.skill_ids():
		var card := NxContent.card(id)
		if not card.kind in BattleTerms.TRICK_KINDS:
			continue
		assert_str(BattleTerms.card_text(card)).contains("AP")
		assert_str(BattleTerms.card_text(card)).not_contains(String(card.kind) + " ·")
		for dir in 4:
			var x := _duel([id])
			x.put_ground(Vector2i(2, 4), NxBattle.BLOCK)
			var at: Array = x.picks(x.units[2], x.units[2].skills[0], dir)
			var seen := x.preview(0, dir, at[0] if not at.is_empty() else NxBattle.NOWHERE)
			assert_bool(x.use_skill(0, dir, at[0] if not at.is_empty() else NxBattle.NOWHERE)).is_true()
			assert_that(seen.units[2].pos).is_equal(x.units[2].pos)
