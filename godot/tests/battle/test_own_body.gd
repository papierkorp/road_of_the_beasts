extends GdUnitTestSuite
## The own things that are no card (bodies), and the masteries several monsters share.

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


func _hurt(x: NxBattle, u: NxUnit, amount: int) -> int:
	var before := u.hp
	Shapes.blow(x, u, amount)
	return before - u.hp


func test_every_body_is_sound() -> void:
	for id in NxContent.skill_ids():
		var s := NxContent.skill(id)
		if s.kind != &"passive":
			continue
		assert_str(BattleTerms.gives_text(NxContent.card(id))).is_not_empty()
		var u := NxUnit.new()
		NxBuild._give(u, s.gives)
		u.announces = s.announces
		assert_bool(not u.traits.is_empty() or not u.announces.is_empty() or u.max_hp + u.max_ap + u.movement + u.speed > NxUnit.new().max_hp + NxUnit.new().max_ap + NxUnit.new().movement + NxUnit.new().speed or u.copies > 1 or u.copy_rounds < 2).is_true()


func test_who_takes_no_damage_can_always_be_moved() -> void:
	for id: StringName in [&"", &"steadfast", &"evasive"]:
		var x := _duel([id])
		x.units[2].fast = true                                     # Take Root and the like
		assert_bool(x.unrooted(x.units[2])).is_equal(id != &"")
		x._push(x.units[2], Vector2i(1, 0), 1)
		assert_that(x.units[2].pos).override_failure_message(id).is_equal(Vector2i(3, 4) if id == &"" else Vector2i(4, 4))
	for guard in [1, 2]:                                           # the last upgrade of the tamer's Guard is the exception
		var g := _duel([])
		g.units[2].fast = true
		g.units[2].guard = guard
		g._push(g.units[2], Vector2i(1, 0), 1)
		assert_that(g.units[2].pos).is_equal(Vector2i(4, 4) if guard == 1 else Vector2i(3, 4))
	var w := _duel([])                                             # cover against one blow does not count
	w.units[2].fast = true
	w.units[2].ward = true
	w._push(w.units[2], Vector2i(1, 0), 1)
	assert_that(w.units[2].pos).is_equal(Vector2i(3, 4))


## A monster whose own things hold it where it stands gets no mastery that would undo them.
func test_no_monster_undoes_its_own_hold() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		if str(NxContent.own_card(sp).get("gives", {}).get("trait", "")) != "anchored":
			continue
		for m: Dictionary in sp.masteries:
			assert_bool(str(m.value) in ["steadfast", "evasive"]).override_failure_message(id).is_false()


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


func test_heavy_hearth_and_kiln_wall_last_until_its_next_turn() -> void:
	var x := _duel([&"bankedheat", &"kilnwall"])
	var a := x.units[2]
	x.use_skill(3, 1)                                              # as it announces, until its next turn
	assert_array([a.fast, a.brace]).is_equal([true, true])
	_until_turn_of(x, a)
	assert_array([a.fast, a.brace]).is_equal([false, false])
	x.end_turn()                                                   # nothing announced
	assert_array([a.fast, a.brace]).is_equal([false, false])


func test_masteries_that_let_nothing_hurt_or_move_it() -> void:
	for id: StringName in [&"evasive", &"steadfast"]:
		var x := _duel([], [id])
		x.use_skill(0, 0)                                          # Hit, at once
		assert_int(x.units[3].hp).is_equal(3 if id == &"evasive" else 2)
		x.use_skill(3, 0)                                          # Jab, announced: 2
		var before := x.units[3].hp
		_until_turn_of(x, x.units[2])
		assert_int(before - x.units[3].hp).is_equal(2 if id == &"evasive" else 0)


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
	x = _duel([&"eager"])
	assert_int(x.active().ap).is_equal(5)
	_until_turn_of(x, x.units[2])
	assert_int(x.units[2].ap).is_equal(3)


func test_a_mastery_makes_the_attack_steps_larger() -> void:
	var x := _duel([])
	var plain: Array = [x.widened(x.units[2], x.units[2].skills[3]).shape]
	var card: Dictionary = x.units[2].skills[3].merged({larger = 1}, true)
	assert_array(plain).not_contains([x.widened(x.units[2], card).shape])
