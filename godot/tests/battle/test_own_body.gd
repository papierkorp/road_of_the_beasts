extends GdUnitTestSuite
## The own skills that are no card (bodies): what a Copy has by where it stands, by what it has done and by what befell it;
## and the masteries several monsters share.

const Shapes := preload("res://tests/battle/shapes.gd")

const HIT := {id = &"hit", name = "Hit", kind = &"strike", cost = 1, damage = 1, push = 0, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &""}
const PUSH := {id = &"push", name = "Push", kind = &"strike", cost = 1, damage = 0, push = 2, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &""}
const RUN := {id = &"run", name = "Run", kind = &"dash", cost = 1, damage = 0, push = 0, shape = &"front", reach = 2, lays = &"block", hits = 1, also = &""}
const JAB := {id = &"jab", name = "Jab", kind = &"surge", cost = 2, damage = 2, push = 0, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &"", elem = true}


func _monster(name: String, traits: Array) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 3
	u.max_ap = 3
	u.movement = 3 if name == "A" else 1
	u.speed = u.movement
	u.copies = 1
	u.power = 2
	for c: Dictionary in [HIT, PUSH, RUN, JAB]:
		u.skills.append(c.duplicate())
	u.traits.assign(traits)
	return u


## On an empty board of 7 × 7: the Statues at (3, 6) and (3, 0), units 0 and 1; the Copy of A, unit 2, at (3, 4); that of
## B, unit 3, at (3, 3). A Copy has 3 HP and 3 AP, that of A 3 Movement and that of B 1.
func _duel(traits: Array, foe: Array = [], ground := {}) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	x.edge_falls = false
	for c: Vector2i in ground:
		x.terrain[c.y * 7 + c.x] = ground[c]
	x._raise_statue(0, 0, _monster("A", traits), Vector2i(3, 6))
	x._raise_statue(1, 0, _monster("B", foe), Vector2i(3, 0))
	NxBattle._mould(x.units[0].mould, 0)
	NxBattle._mould(x.units[1].mould, 1)
	x._call_copy(x.units[0])
	x._call_copy(x.units[1])
	x.units[2].pos = Vector2i(3, 4)
	x.units[3].pos = Vector2i(3, 3)
	x.start()
	Shapes.room(x, 2)
	x.events.clear()
	return x


func _until_turn_of(x: NxBattle, u: NxUnit) -> void:
	x.end_turn()
	while x.active() != u:
		x.end_turn()


## The AP the Copy of A begins its turn with from `at`, its enemy at `foe`.
func _ap(x: NxBattle, at: Vector2i, foe: Vector2i, hp := 3) -> int:
	var u := x.units[2]
	u.pos = at
	x.units[3].pos = foe
	u.max_hp = maxi(hp, 3)
	u.hp = hp
	u.boost = 0
	_until_turn_of(x, u)
	return u.ap


func _hurt(x: NxBattle, u: NxUnit, amount: int) -> int:
	var before := u.hp
	Shapes.blow(x, u, amount)
	return before - u.hp


func test_every_body_is_sound_in_full_and_in_the_special_branch() -> void:
	for id in NxContent.skill_ids():
		var s := NxContent.skill(id)
		if s.kind != &"passive":
			continue
		assert_str(BattleTerms.gives_text({gives = s.gives})).is_not_empty()
		assert_str(BattleTerms.gives_text({gives = NxContent.gift(id)})).is_not_empty()
		var u := NxUnit.new()
		NxBuild._give(u, NxContent.gift(id))
		assert_bool(not u.traits.is_empty() or u.max_hp + u.max_ap + u.movement + u.speed > NxUnit.new().max_hp + NxUnit.new().max_ap + NxUnit.new().movement + NxUnit.new().speed or u.copies > 1 or u.copy_rounds < 2).is_true()


func test_ap_by_the_place_a_turn_begins_on() -> void:
	var far := Vector2i(0, 0)
	assert_int(_ap(_duel([&"pearl"]), Vector2i(2, 6), far)).is_equal(4)      # beside its Statue
	assert_int(_ap(_duel([&"pearl"]), Vector2i(3, 4), far)).is_equal(3)
	assert_int(_ap(_duel([&"pearl", &"pearl2"]), Vector2i(3, 4), far)).is_equal(4)
	assert_int(_ap(_duel([&"bloodup"]), Vector2i(3, 4), Vector2i(3, 3))).is_equal(5)
	assert_int(_ap(_duel([&"bloodup"]), Vector2i(3, 4), far)).is_equal(3)
	assert_int(_ap(_duel([&"ambush"]), Vector2i(3, 4), far)).is_equal(5)
	assert_int(_ap(_duel([&"ambush"]), Vector2i(3, 4), Vector2i(3, 2))).is_equal(3)
	var x := _duel([&"choir"])
	x._call_copy(x.units[0])
	x.units[4].pos = Vector2i(1, 4)
	assert_int(_ap(x, Vector2i(0, 4), far)).is_equal(5)


func test_ap_by_hp_by_the_round_and_by_who_was_first() -> void:
	var far := Vector2i(0, 0)
	assert_array([2, 3, 6].map(func(hp: int) -> int: return _ap(_duel([&"strongback", &"greatbear"]), Vector2i(3, 4), far, hp))).is_equal([3, 4, 6])
	var x := _duel([&"lastember"])
	var pace := x.active().pace
	_ap(x, Vector2i(3, 4), far, 1)
	assert_int(x.units[2].pace).is_equal(pace + 2)
	for early in [false, true]:                                    # from round 3 on, or from round 2 on
		x = _duel([&"nightbloom", &"earlydusk"] if early else [&"nightbloom"])
		var gets := [x.active().ap]
		for k in 2:
			gets.append(_ap(x, Vector2i(3, 4), far))
		assert_array(gets).is_equal([3, 5, 5] if early else [3, 3, 4])
	x = _duel([&"stormfront", &"stormeye", &"stormwing"])
	assert_array([x.active().ap, x.active().pace, x.active().guard]).is_equal([4, 4, 1])
	x.units[3].speed = 9                                           # now the enemy acts before it
	_until_turn_of(x, x.units[2])
	assert_int(x.units[2].ap).is_equal(3)


func test_what_has_fallen_feeds_carrion_and_mourning() -> void:
	var x := _duel([&"carrion", &"mourning", &"wake"])
	x._call_copy(x.units[0])
	Shapes.blow(x, x.units[4], 9)
	assert_array([x.units[2].hp, x.units[2].boost]).is_equal([4, 1])
	_until_turn_of(x, x.units[2])
	assert_int(x.units[2].ap).is_equal(5)                          # Carrion and Wake
	Shapes.blow(x, x.units[3], 9)                     # an enemy Copy: for Mourning alone
	assert_int(x.units[2].hp).is_equal(5)
	x = _duel([&"mourning", &"mournall"])
	Shapes.blow(x, x.units[3], 9)
	x._call_copy(x.units[0])
	assert_int(x.units[-1].hp).is_equal(4)
	x = _duel([&"feast"])
	x.units[3].hp = 1
	x.use_skill(0, 0)
	assert_int(x.units[2].hp).is_equal(4)


func test_free_steps_and_movement() -> void:
	var x := _duel([&"firststep"])
	var a := x.units[2]
	x.step(1)
	x.step(1)
	assert_int(a.pace).is_equal(2)
	x = _duel([&"prowl"])                                          # free as long as nobody is near
	a = x.units[2]
	a.pos = Vector2i(0, 6)
	x.step(0)                                                      # (0, 5): 5 squares from the enemy
	assert_int(a.pace).is_equal(3)
	a.pos = Vector2i(2, 4)
	x.step(3)
	assert_int(a.pace).is_equal(2)
	x = _duel([&"glide"])                                          # 1 in its next turn for each AP left
	_until_turn_of(x, x.units[2])
	assert_int(x.units[2].pace).is_equal(6)
	x = _duel([&"deepwell", &"wellhp"])
	x.end_turn()
	assert_array([x.units[2].boost, x.units[2].hp]).is_equal([2, 4])
	x = _duel([&"riptide"])
	x.use_skill(1, 0)
	assert_int(x.units[2].pace).is_equal(5)


func test_flutter_steps_after_the_announcement() -> void:
	var x := _duel([&"flutter", &"petalveil"])
	var me := x.serial
	x.use_skill(3, 1)
	assert_int(x.serial).is_equal(me)
	assert_bool(x.units[2].ward).is_true()
	x.step(1)
	assert_int(x.serial).is_equal(me + 1)
	assert_array(x.pending_area(x.units[2])).contains_exactly([Vector2i(5, 4)])
	x = _duel([&"flutter", &"flutter2"])
	me = x.serial
	x.use_skill(3, 1)
	x.step(3)
	assert_int(x.serial).is_equal(me)
	x.step(3)
	assert_that(x.units[2].pos).is_equal(Vector2i(1, 4))
	assert_int(x.serial).is_equal(me + 1)


func test_slipstream_counts_steps_and_runs() -> void:
	var x := _duel([&"slipstream", &"slipstream2", &"mistbody"])
	var a := x.units[2]
	x.use_skill(2, 1)                                              # 2 squares for 1 AP, and 1 AP back
	assert_array([a.ap, a.guard]).is_equal([3, 1])
	x.step(1)
	x.step(0)
	assert_int(a.ap).is_equal(4)
	_until_turn_of(x, a)
	assert_int(a.gained.size()).is_equal(0)


func test_flows() -> void:
	var flows := {Vector2i(0, 0): NxBattle.FLOW_N, Vector2i(4, 4): NxBattle.FLOW_E, Vector2i(6, 6): NxBattle.FLOW_S}
	var x := _duel([&"dowry", &"flowspeed", &"longveil"], [], flows)
	assert_int(x.units[2].hp).is_equal(6)
	assert_int(x.speed_of(x.units[2])).is_equal(33)
	x.step(3)
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.FLOW_W)
	x.step(0)                                                      # the first step alone
	assert_int(x.ground(Vector2i(2, 4))).is_equal(NxBattle.PLAIN)
	x = _duel([&"slide", &"riverborn", &"slickfur"], [], flows)
	x.step(1)
	assert_that(x.units[2].pos).is_equal(Vector2i(5, 4))
	assert_array([x.units[2].pace, x.units[2].boost, x.units[2].guard]).is_equal([3, 2, 1])
	x = _duel([&"slide", &"longslide"], [], flows)
	x.step(1)
	assert_that(x.units[2].pos).is_equal(Vector2i(6, 4))


func test_blows() -> void:
	var x := _duel([&"ironskin", &"onrush"])
	assert_int(_hurt(x, x.units[2], 3)).is_equal(1)
	assert_int(x.units[2].pace).is_equal(5)
	x = _duel([&"strucktree", &"strucklarge", &"struckspeed"])
	for k in 2:
		_hurt(x, x.units[2], 1)
	assert_array([x.units[2].max_ap, x.units[2].bloomed, x.units[2].haste_next]).is_equal([5, 2, 20])
	x = _duel([&"ironmane"])
	assert_int(_hurt(x, x.units[2], 1)).is_equal(0)                # the enemy stands beside it
	x.units[3].pos = Vector2i(0, 0)
	assert_int(_hurt(x, x.units[2], 1)).is_equal(1)
	x = _duel([&"paperkite"])                                      # 1 Movement in place of each HP
	assert_int(_hurt(x, x.units[2], 2)).is_equal(0)
	assert_int(x.units[2].pace).is_equal(1)
	x = _duel([&"undying"])
	_hurt(x, x.units[2], 9)
	assert_int(x.units[2].hp).is_equal(1)
	_hurt(x, x.units[2], 9)
	assert_bool(x.units[2].alive).is_false()
	x = _duel([], [&"plate", &"ringing"])
	x.use_skill(0, 0)
	assert_array([x.units[3].hp, x.units[2].boost]).is_equal([3, -2])
	x.units[2].used.clear()
	x.use_skill(0, 0)
	assert_int(x.units[3].hp).is_equal(2)
	_until_turn_of(x, x.units[2])
	assert_bool(x.units[3].ward).is_true()                         # a new round, a new plate


func test_nothing_moves_who_stands_by_a_block_or_has_not_stepped() -> void:
	var x := _duel([&"bouldered", &"boulderskin"], [], {Vector2i(2, 4): NxBattle.BLOCK})
	x._push(x.units[2], Vector2i(1, 0), 2)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 4))
	assert_int(_hurt(x, x.units[2], 1)).is_equal(0)
	x.put_ground(Vector2i(2, 4), NxBattle.PLAIN)
	x._push(x.units[2], Vector2i(1, 0), 2)
	assert_that(x.units[2].pos).is_equal(Vector2i(5, 4))
	x = _duel([&"anchored", &"stillmind", &"insight", &"stillguard"])
	x.end_turn()
	x._push(x.units[2], Vector2i(1, 0), 2)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 4))
	assert_array([x.units[2].haste_next, x.units[2].boost, x.units[2].ward]).is_equal([10, 2, true])
	x = _duel([&"anchored", &"stillmind"])
	x.step(1)
	x.end_turn()
	assert_array([x.units[2].fast, x.units[2].haste_next]).is_equal([false, 0])
	x = _duel([&"bearstand"])
	x._push(x.units[2], Vector2i(1, 0), 3)
	assert_that(x.units[2].pos).is_equal(Vector2i(4, 4))


func test_who_takes_no_damage_can_always_be_moved() -> void:
	var block := {Vector2i(2, 4): NxBattle.BLOCK}
	for id: StringName in [&"braced", &"steadfast", &"evasive"]:
		var x := _duel([&"bouldered", id], [], block)
		if id == &"braced":                                        # only while its own attack waits
			x._push(x.units[2], Vector2i(1, 0), 1)
			assert_that(x.units[2].pos).is_equal(Vector2i(3, 4))
			x.use_skill(3, 0)
		assert_bool(x.unrooted(x.units[2])).is_true()
		x._push(x.units[2], Vector2i(1, 0), 1)
		assert_that(x.units[2].pos).override_failure_message(id).is_equal(Vector2i(4, 4))
	var g := _duel([&"heavy"])
	for guard in [1, 2]:                                           # the last upgrade of the tamer's Guard is the exception
		g.units[2].pos = Vector2i(3, 4)
		g.units[2].guard = guard
		g._push(g.units[2], Vector2i(1, 0), 1)
		assert_that(g.units[2].pos).is_equal(Vector2i(4, 4) if guard == 1 else Vector2i(3, 4))
	var w := _duel([&"heavy"])                                     # cover against one blow does not count
	w.units[2].ward = true
	w._push(w.units[2], Vector2i(1, 0), 1)
	assert_that(w.units[2].pos).is_equal(Vector2i(3, 4))


## A monster whose own things hold it where it stands gets no mastery that would undo them.
func test_no_monster_undoes_its_own_hold() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		if not str(NxContent.skill(sp.signature).gives.get("trait", "")) in ["bouldered", "anchored"]:
			continue
		for m: Dictionary in sp.masteries:
			assert_bool(str(m.value) in ["steadfast", "evasive", "braced", "clamshut"]).override_failure_message(id).is_false()


func test_a_step_pushes_on_what_is_in_the_way() -> void:
	var x := _duel([&"trample"])
	x.step(0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 3), Vector2i(3, 2)])
	x.step(0)
	x.units[2].pace = 9
	assert_bool(x.step(0)).is_true()                               # its Statue stands behind the enemy, who goes onto it
	assert_array([x.units[2].pos, x.units[3].pos, x.units[1].pos]).is_equal([Vector2i(3, 1), Vector2i(3, 0), Vector2i(3, 0)])
	assert_bool(x.can_step(0)).is_false()                          # the edge
	x = _duel([&"trample"], [], {Vector2i(4, 4): NxBattle.BLOCK})   # a Block too
	x.step(1)
	assert_that(x.units[2].pos).is_equal(Vector2i(4, 4))
	assert_int(x.ground(Vector2i(5, 4))).is_equal(NxBattle.BLOCK)


func test_what_grows_and_what_an_attack_leaves() -> void:
	var x := _duel([&"overgrown", &"oldidol"])
	var a := x.units[2]
	for k in 5:
		_until_turn_of(x, a)
	assert_array([a.hp, a.ap]).is_equal([6, 5])
	x = _duel([&"overgrown", &"oldmoss"])
	_until_turn_of(x, x.units[2])
	_until_turn_of(x, x.units[2])                                  # round 3, where its second Copy has come
	assert_array(x.living(0).map(func(u: NxUnit) -> int: return u.hp)).is_equal([5, 5])
	x = _duel([&"longsleep"])
	x.end_turn()
	assert_int(x.units[2].hp).is_equal(4)
	x = _duel([&"bankedheat", &"kilnwall"])
	a = x.units[2]
	x.use_skill(3, 1)                                              # as it announces, until its next turn
	assert_array([a.fast, a.brace]).is_equal([true, true])
	_until_turn_of(x, a)
	assert_array([a.fast, a.brace]).is_equal([false, false])
	x.end_turn()                                                   # nothing announced
	assert_array([a.fast, a.brace]).is_equal([false, false])
	x = _duel([&"uncoil", &"uncoilap", &"uncoilpush"])
	a = x.units[2]
	x.use_skill(3, 1)
	while x.active() != a:
		x.end_turn()
	assert_array([a.pace, a.ap]).is_equal([5, 5])
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 2))


func test_masteries_that_let_nothing_hurt_or_move_it() -> void:
	for id: StringName in [&"evasive", &"steadfast"]:
		var x := _duel([], [id])
		x.use_skill(0, 0)                                          # Hit, at once
		assert_int(x.units[3].hp).is_equal(3 if id == &"evasive" else 2)
		x.use_skill(3, 0)                                          # Jab, announced: 2
		var before := x.units[3].hp
		_until_turn_of(x, x.units[2])
		assert_int(before - x.units[3].hp).is_equal(2 if id == &"evasive" else 0)
	var x := _duel([&"braced"])
	x.use_skill(3, 0)
	assert_int(_hurt(x, x.units[2], 2)).is_equal(0)
	x.units[2].pending = {}
	assert_int(_hurt(x, x.units[2], 2)).is_equal(2)
	x = _duel([], [&"heavy"])
	x.units[3].pos = Vector2i(3, 3)
	x.use_skill(1, 0)                                              # Push
	x.put_ground(Vector2i(3, 3), NxBattle.FLOW_E)
	_until_turn_of(x, x.units[2])
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 3))


func test_masteries_that_give_turns_and_ap() -> void:
	var x := _duel([&"firstblow"])                                 # faster: first in the round, so last in it too
	x.end_turn()
	x.end_turn()
	assert_array([x.active().index, x.round_no, x.can_use(0), x.can_use(3)]).is_equal([2, 1, true, false])
	x.end_turn()
	assert_int(x.round_no).is_equal(2)
	x = _duel([], [&"firstblow"])                                  # the slower one is not first
	x.end_turn()
	x.end_turn()
	assert_int(x.round_no).is_equal(2)
	x = _duel([&"raptor"])
	x.units[3].pos = Vector2i(0, 0)
	x.use_skill(2, 1)                                              # Run: 2 squares for 1 AP, and 1 AP back
	assert_int(x.units[2].ap).is_equal(3)
	x = _duel([&"reserve"])
	_until_turn_of(x, x.units[2])
	assert_int(x.units[2].ap).is_equal(6)
	x = _duel([&"eager"])
	assert_int(x.active().ap).is_equal(5)
	_until_turn_of(x, x.units[2])
	assert_int(x.units[2].ap).is_equal(3)
	x = _duel([&"supple", &"flowfed"])
	x._push(x.units[2], Vector2i(1, 0), 1)
	_until_turn_of(x, x.units[2])
	assert_array([x.units[2].ap, x.units[2].pace]).is_equal([5, 5])
	x.put_ground(x.units[2].pos, NxBattle.FLOW_E)
	var at := x.units[2].pos
	_until_turn_of(x, x.units[2])
	assert_array([x.units[2].ap, x.units[2].pos]).is_equal([5, at])


func test_a_mastery_makes_the_attack_steps_larger() -> void:
	var x := _duel([])
	var plain: Array = [x.widened(x.units[2], x.units[2].skills[3]).shape]
	var card: Dictionary = x.units[2].skills[3].merged({larger = 1}, true)
	assert_array(plain).not_contains([x.widened(x.units[2], card).shape])


## Free steps give a turn no end of its own: the AI has to stop looking ahead by itself.
func test_the_ai_ends_its_plan_with_free_steps_without_end() -> void:
	var x := _duel([&"prowl", &"relentless", &"glide"])
	var a := x.units[2]
	a.pos = Vector2i(0, 6)
	a.pace = 400
	x.units[3].pos = Vector2i(6, 0)
	x.units[3].traits.append(&"suction")
	assert_int(NxAi.plan(x).size()).is_less_equal(NxAi.DEEPEST)
