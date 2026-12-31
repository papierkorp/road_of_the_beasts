extends GdUnitTestSuite
## A Statue is a ghost: a Copy may stand on it and nothing lies under it. And the warning of a skill that would do nothing.

const NORTH := 0
const EAST := 1
const SOUTH := 2

const CARDS := {
	&"gust": {kind = &"strike", cost = 1, damage = 0, push = 1, shape = &"far"},
	&"hook": {kind = &"strike", cost = 1, damage = 0, push = -1, shape = &"far", also = &"flowunder"},
	&"shove": {kind = &"strike", cost = 1, damage = 0, push = 1, shape = &"front"},
	&"claw": {kind = &"strike", cost = 1, damage = 1, push = 0, shape = &"front", strike = true},
	&"rush": {kind = &"dash", cost = 1, damage = 1, push = 0, shape = &"front", reach = 3, strike = true},
	&"rend": {kind = &"surge", cost = 1, damage = 2, push = 0, shape = &"front"},
	&"brook": {kind = &"terrain", cost = 1, damage = 0, push = 0, shape = &"front", lays = &"flow"},
	&"tug": {kind = &"strike", cost = 1, damage = 0, push = -1, shape = &"far"},
	&"passage": {kind = &"castle", cost = 1, damage = 0, push = 0, shape = &"front", reach = 4},
	&"roots": {kind = &"walk", cost = 1, damage = 0, push = 0, shape = &"front", reach = 1},
	&"wall": {kind = &"terrain", cost = 1, damage = 0, push = 0, shape = &"front"},
}


func _monster(name: String, speed: int, skills: Array) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 4
	u.max_ap = 9
	u.movement = 3
	u.speed = speed
	u.copies = 1
	u.power = 3
	for id: StringName in skills:
		u.skills.append({id = id, name = String(id), reach = 0, lays = &"block", hits = 1, also = &""}.merged(CARDS[id], true))
	return u


## 7 × 7, empty: the Statue of A at (3, 5), of B at (3, 1), their Copies, units 2 and 3, on `a` and `b`; A acts.
func _duel(skills: Array, a: Vector2i, b: Vector2i) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	var ma := _monster("A", 9, skills)
	var mb := _monster("B", 1, [&"shove"])
	NxBattle._mould(ma, 0)
	NxBattle._mould(mb, 1)
	x._raise_statue(0, 0, ma, Vector2i(3, 5))
	x._raise_statue(1, 0, mb, Vector2i(3, 1))
	x._call_copy(x.units[0])
	x._call_copy(x.units[1])
	if a != NxBattle.NOWHERE:
		x.units[2].pos = a
	if b != NxBattle.NOWHERE:
		x.units[3].pos = b
	x.start()
	return x


func test_a_copy_comes_on_its_ghost_and_beside_it_when_that_is_taken() -> void:
	var x := _duel([&"shove"], NxBattle.NOWHERE, NxBattle.NOWHERE)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 5))
	x._call_copy(x.units[0])
	assert_that(x.units[4].pos).is_equal(Vector2i(3, 4))


func test_a_copy_steps_on_an_enemy_ghost_and_off_it() -> void:
	var x := _duel([&"shove"], Vector2i(3, 2), Vector2i(0, 0))
	assert_bool(x.step(NORTH)).is_true()
	assert_object(x.unit_at(Vector2i(3, 1))).is_same(x.units[2])
	assert_object(x.statue_at(Vector2i(3, 1))).is_same(x.units[1])
	assert_bool(x.step(NORTH)).is_true()


func test_two_copies_never_share_a_ghost() -> void:
	var x := _duel([&"shove"], Vector2i(3, 2), Vector2i(3, 1))
	assert_bool(x.can_step(NORTH)).is_false()


func test_a_push_goes_onto_a_ghost_and_over_it() -> void:
	var x := _duel([&"shove"], Vector2i(3, 3), Vector2i(3, 2))
	x.use_skill(0, NORTH)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 1))
	x = _duel([&"shove"], Vector2i(3, 2), Vector2i(3, 1))
	x.use_skill(0, NORTH)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 0))
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 1))


func test_an_announced_attack_strikes_the_copy_and_the_ghost_under_it() -> void:
	var x := _duel([&"rend"], Vector2i(3, 2), Vector2i(3, 1))
	x.use_skill(0, NORTH)
	x.end_turn()
	assert_int(x.units[3].hp).is_equal(2)
	assert_int(x.units[1].hp).is_equal(2)


func test_a_strike_leaves_a_protected_ghost_and_takes_from_an_exposed_one() -> void:
	var x := _duel([&"claw"], Vector2i(3, 2), Vector2i(3, 1))
	x.use_skill(0, NORTH)
	assert_int(x.units[3].hp).is_equal(3)
	assert_int(x.units[1].hp).is_equal(3)
	x.units[3].alive = false
	x.units[2].used.clear()
	x.use_skill(0, NORTH)
	assert_int(x.units[1].hp).is_equal(2)


func test_a_rush_passes_a_protected_ghost_and_stops_at_an_exposed_one() -> void:
	var x := _duel([&"rush"], Vector2i(3, 2), Vector2i(0, 6))
	x.use_skill(0, NORTH)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 0))
	assert_int(x.units[1].hp).is_equal(3)
	x = _duel([&"rush"], Vector2i(3, 3), Vector2i(0, 6))
	x.units[3].alive = false
	x.use_skill(0, NORTH)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 2))
	assert_int(x.units[1].hp).is_equal(2)


func test_nothing_is_laid_on_a_ghost_even_under_a_copy() -> void:
	for id: StringName in [&"brook", &"wall"]:
		for foe: Vector2i in [Vector2i(3, 1), Vector2i(0, 0)]:
			var x := _duel([id], Vector2i(3, 2), foe)
			x.use_skill(0, NORTH)
			assert_int(x.ground(Vector2i(3, 1))).is_equal(NxBattle.PLAIN)
	var y := _duel([&"shove"], Vector2i(3, 3), Vector2i(0, 0))
	y.put_ground(Vector2i(3, 2), NxBattle.BLOCK)
	y.use_skill(0, NORTH)
	assert_int(y.ground(Vector2i(3, 2))).is_equal(NxBattle.BLOCK)


func test_a_skill_that_would_do_nothing_is_known_before() -> void:
	var x := _duel([&"gust", &"rend"], Vector2i(2, 3), Vector2i(3, 3))
	assert_bool(NxAi.idle(x, 0, EAST)).is_true()            # it stands too near
	assert_bool(NxAi.idle(x, 1, SOUTH)).is_false()          # an announced attack may wait on nobody
	x.units[3].pos = Vector2i(4, 3)
	assert_bool(NxAi.idle(x, 0, EAST)).is_false()
	x.put_ground(Vector2i(5, 3), NxBattle.BLOCK)
	assert_bool(NxAi.idle(x, 0, EAST)).is_true()            # it cannot be moved
	assert_that(x.units[3].pos).is_equal(Vector2i(4, 3))


## The own Statue between them changes nothing.
func test_gust_pushes_over_a_statue() -> void:
	var x := _duel([&"gust"], Vector2i(3, 3), Vector2i(3, 5))
	x.units[0].pos = Vector2i(3, 4)
	x.use_skill(0, SOUTH)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 6))


## A Flow at `at` is gone and the Statue of A stands there.
func _stands_plain(x: NxBattle, at: Vector2i) -> void:
	assert_that(x.units[0].pos).is_equal(at)
	assert_int(x.ground(at)).is_equal(NxBattle.PLAIN)


func test_a_flow_vanishes_where_a_statue_comes_to_stand() -> void:
	for flow in 4:
		var x := _duel([&"passage"], Vector2i(3, 4), Vector2i(0, 0))
		x.terrain[x._at(Vector2i(3, 4))] = NxBattle.FLOW_N + flow
		x.use_skill(0, NORTH)
		_stands_plain(x, Vector2i(3, 4))
		assert_that(x.units[2].pos).is_equal(Vector2i(3, 5))
		x = _duel([&"roots"], Vector2i(0, 4), Vector2i(0, 0))
		x.terrain[x._at(Vector2i(2, 5))] = NxBattle.FLOW_N + flow
		x.use_skill(0, NORTH, Vector2i(2, 5))
		_stands_plain(x, Vector2i(2, 5))


func test_a_pushed_and_a_pulled_statue_clears_the_flow_it_comes_on() -> void:
	for id: StringName in [&"shove", &"tug"]:
		var x := _duel([id], Vector2i(3, 6) if id == &"shove" else Vector2i(3, 2), Vector2i(0, 0))
		x.units[0].mould.statue_moves = true
		x.terrain[x._at(Vector2i(3, 4))] = NxBattle.FLOW_N + EAST
		x.units[0].pos = Vector2i(3, 5)
		if id == &"tug":                                       # it stands two squares behind the Flow
			x.units[2].pos = Vector2i(3, 3)
		x.use_skill(0, NORTH if id == &"shove" else SOUTH)
		_stands_plain(x, Vector2i(3, 4))                       # not carried on either


## Nobody advances in a row that cannot: the Copy on the other Statue is not pushed off it first.
func test_a_statue_is_stopped_by_a_statue_and_leaves_the_copy_on_it() -> void:
	var x := _duel([&"shove"], Vector2i(3, 3), Vector2i(3, 1))
	x.units[0].mould.statue_moves = true
	x.units[0].pos = Vector2i(3, 2)
	x.use_skill(0, NORTH)
	assert_array([x.units[0].pos, x.units[3].pos, x.units[1].pos]).is_equal([Vector2i(3, 2), Vector2i(3, 1), Vector2i(3, 1)])


func test_the_show_board_lays_nothing_under_a_statue() -> void:
	var x := _duel([&"shove"], Vector2i(0, 6), Vector2i(0, 0))
	for kind: int in [NxBattle.BLOCK, NxBattle.FLOW_N]:
		assert_bool(x.put_ground(Vector2i(3, 5), kind)).is_false()
	assert_object(x.put_copy(1, x.units[1].mould, Vector2i(3, 5))).is_not_null()


func _battle(seed: int) -> NxBattle:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
	var ids := NxContent.species_ids()
	for side in 2:
		for i in 3:
			teams[side].append(NxBuild.monster(Growth.random_monster(ids[rng.randi_range(0, ids.size() - 1)], 12, rng)))
	NxBattle.SIZE = 7
	var x := NxBattle.create(teams[0], teams[1], seed)
	return x


## Whole battles of every kind of monster: no two Copies and no two Statues ever share a square, no Copy a Block, no Statue anything.
func test_battles_keep_the_board_in_order() -> void:
	for seed in 6:
		var x := _battle(seed)
		while not x.placing.is_empty():
			x.place(NxAi.place(x))
		x.start()
		var turns := 0
		while not x.over and turns < 120:
			turns += 1
			var serial := x.serial
			for a in NxAi.plan(x, 0):
				if x.over or x.serial != serial:
					break
				NxAi.act(x, a)
			if not x.over and x.serial == serial:
				x.end_turn()
			var seen := {}
			for u in x.units:
				if u.alive:
					var key := [u.pos, u.statue]
					assert_bool(seen.has(key)).override_failure_message("seed %d: two on %s" % [seed, key]).is_false()
					seen[key] = true
					assert_int(x.ground(u.pos)).is_not_equal(NxBattle.BLOCK)
					if u.statue:
						assert_int(x.ground(u.pos)).is_equal(NxBattle.PLAIN)


func test_the_screen_warns_of_a_skill_that_hits_nobody_and_keeps_skills_apart() -> void:
	BattleSetup.next = null
	var screen = load("res://battle/screen/battle.tscn").instantiate()
	add_child(screen)
	screen.b = _duel([&"gust", &"claw"], Vector2i(2, 3), Vector2i(3, 3))
	screen._view.battle = screen.b
	screen._aim_skill = 0
	screen._aim_dir = EAST
	assert_bool(screen._my_turn()).is_true()
	screen._refresh()
	assert_str(screen._hint.text).contains("Hits nobody")
	screen._aim_dir = -1
	screen._refresh()
	assert_bool(screen._hint.text.contains("Hits nobody")).is_false()
	assert_str(screen._card_text(screen.b.units[2])).contains(CardLines.text(screen.b.units[2].skills[0]) + "\n")
	assert_str(screen._square_text(Vector2i(3, 1))).contains("a ghost")
	screen.free()


func test_rain_hook_lays_a_flow_the_way_it_pulled_and_none_on_a_ghost() -> void:
	var x := _duel([&"hook"], Vector2i(3, 6), Vector2i(3, 4))              # pulled onto the ghost of A
	x.use_skill(0, NORTH)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 5))
	assert_int(x.ground(Vector2i(3, 5))).is_equal(NxBattle.PLAIN)
	x = _duel([&"hook"], Vector2i(5, 5), Vector2i(5, 3))                   # a Flow carries it round a corner
	x.terrain[x._at(Vector2i(5, 4))] = NxBattle.FLOW_N + EAST
	x.use_skill(0, NORTH)
	assert_that(x.units[3].pos).is_equal(Vector2i(6, 4))
	assert_int(x.ground(Vector2i(6, 4))).is_equal(NxBattle.FLOW_N + SOUTH)
