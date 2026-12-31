extends GdUnitTestSuite
## The rules of the battle (docs/battle/battle.md): Statues, Copies, announced attacks, the row a push moves, the tamer.

const Shapes := preload("res://tests/battle/shapes.gd")

## The skills of these tests, their own: what the game's skills cost and deal may change without them.
const CARDS := {
	&"passthrough": {name = "Pass", kind = &"leap", cost = 2, damage = 3, push = 0, shape = &"front", reach = 4, lays = &"block", hits = 1, also = &"through"},
	&"push": {name = "Push", kind = &"strike", cost = 2, damage = 1, push = 1, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &""},
	&"bite": {name = "Bite", kind = &"strike", cost = 1, damage = 1, push = 0, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &""},
	&"clawgrip": {name = "Claw Grip", kind = &"strike", cost = 2, damage = 1, push = -1, shape = &"far", reach = 0, lays = &"block", hits = 1, also = &""},
	&"dive": {name = "Dive", kind = &"leap", cost = 2, damage = 3, push = 0, shape = &"front", reach = 4, lays = &"block", hits = 1, also = &""},
	&"flare": {name = "Flare", kind = &"strike", cost = 1, damage = 0, push = 1, shape = &"ring", reach = 0, lays = &"block", hits = 1, also = &""},
	&"heave": {name = "Heave", kind = &"surge", cost = 2, damage = 3, push = 0, shape = &"line2", reach = 0, lays = &"block", hits = 1, also = &"block"},
	&"hook": {name = "Hook", kind = &"surge", cost = 2, damage = 2, push = 0, shape = &"reach23", reach = 0, lays = &"block", hits = 1, also = &"hold"},
	&"maw": {name = "Maw", kind = &"surge", cost = 2, damage = 3, push = 0, shape = &"arc", reach = 0, lays = &"block", hits = 2, also = &""},
	&"ram": {name = "Ram", kind = &"strike", cost = 2, damage = 1, push = 2, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &""},
	&"rend": {name = "Rend", kind = &"surge", cost = 2, damage = 4, push = 0, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &""},
	&"roar": {name = "Searing Roar", kind = &"surge", cost = 2, damage = 3, push = 0, shape = &"arc", reach = 0, lays = &"block", hits = 1, also = &"gather"},
	&"shove": {name = "Shove", kind = &"strike", cost = 1, damage = 0, push = 2, shape = &"front", reach = 0, lays = &"block", hits = 1, also = &""},
	&"snare": {name = "Snare", kind = &"hold", cost = 2, damage = 0, push = 0, shape = &"reach23", reach = 0, lays = &"block", hits = 1, also = &""},
	&"turnabout": {name = "Turnabout", kind = &"turn", cost = 1, damage = 0, push = 0, shape = &"line2", reach = 0, lays = &"block", hits = 1, also = &""},
	&"undertow": {name = "Undertow", kind = &"surge", cost = 2, damage = 3, push = 0, shape = &"line2", reach = 0, lays = &"block", hits = 1, also = &"flow"},
}


func _card(id: StringName) -> Dictionary:
	var c: Dictionary = CARDS[id].duplicate() if CARDS.has(id) else NxContent.card(id)
	c.id = id
	return c


func _monster(name: String, movement: int, skills: Array, copies := 2, at_start := 1, rounds := 2) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 3
	u.max_ap = 3
	u.movement = movement
	u.speed = movement
	u.copies = copies
	u.power = 2                               # falls to one announced attack
	u.set_meta(&"at_start", at_start)
	u.copy_rounds = rounds
	for s: StringName in skills:
		u.skills.append(_card(s))
	return u


## One monster a side on an empty board of 7 × 7, set by hand for the cases: the Statues at (3, 6) and (3, 0),
## units 0 and 1; the Copies of A, the first on its Statue, then beside it, north first, then those of B. A Copy has 3 HP.
func _battle(a: NxUnit, b: NxUnit) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	for st: NxUnit in [x.units[0], x.units[1]]:      # fewer than it has at one time where a case wants that
		for k in st.mould.get_meta(&"at_start"):
			x._call_copy(st)
		st.copies = st.mould.get_meta(&"at_start")
	x.tamer_from = 1
	x.start()
	for st: NxUnit in [x.units[0], x.units[1]]:
		st.copies = st.mould.copies
		st.next_copy = 1 + st.copy_rounds if x.copies_of(st) < st.copies else 0
	x.events.clear()
	return x


func _tamer(x: NxBattle, side: int, skill: StringName, flags: Array = []) -> void:
	var card := NxContent.tamer_card(skill)
	card.flags = flags
	x.tamers[side] = NxBattle.new_tamer([card])


func test_the_content_is_sound() -> void:
	assert_array(NxContent.problems()).is_empty()


func test_every_monster_has_a_statue_and_its_copies_at_the_start() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"], 3, 2), _monster("B", 1, [&"ram", &"rend"]))
	assert_bool(x.units[0].statue and x.units[1].statue).is_true()
	assert_that(x.units[0].pos).is_equal(Vector2i(3, 6))
	assert_int(x.copies_of(x.units[0])).is_equal(2)
	assert_int(x.copies_of(x.units[1])).is_equal(1)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 6))           # on its Statue first
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 5))           # then north of it
	assert_int(x.units[2].max_hp).is_equal(3)                      # the HP of its monster
	assert_bool(x.active().copy_of == 0).is_true()                 # Copies have the turns, Statues none
	assert_int(x.queue.size()).is_equal(3)


func test_a_skill_at_once_hurts_a_copy_and_neither_hurts_nor_moves_a_statue() -> void:
	var b := _monster("B", 1, [&"ram", &"rend"])
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), b)
	var a := x.units[2]
	var foe := x.units[3]
	a.pos = Vector2i(2, 2)
	foe.pos = Vector2i(2, 1)
	x.use_skill(0, 0)                                              # Ram north: 1 damage, pushes 1
	assert_int(foe.hp).is_equal(2)
	assert_that(foe.pos).is_equal(Vector2i(2, 0))
	a.pos = Vector2i(2, 1)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)                                              # against the edge: it stays, and nothing hurts
	assert_int(foe.hp).is_equal(1)
	assert_that(foe.pos).is_equal(Vector2i(2, 0))
	a.pos = Vector2i(3, 1)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)                                              # Ram at the Statue
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 0))
	assert_int(x.units[1].hp).is_equal(2)
	assert_bool(x.over).is_false()


func test_an_announced_attack_acts_at_the_start_of_the_next_turn_and_a_new_copy_comes_after_its_rounds() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"], 1), _monster("B", 1, [&"ram", &"rend"], 1, 1, 2))
	var a := x.units[2]
	var foe := x.units[3]
	assert_int(x.skill_damage(a, a.skills[1])).is_equal(4)         # Rend, as its card says
	a.pos = Vector2i(2, 3)
	foe.pos = Vector2i(2, 2)
	x.use_skill(1, 0)                                              # A announces Rend north
	x.end_turn()                                                   # B stays
	assert_int(x.round_no).is_equal(2)                             # Rend acted at the start of A's turn
	assert_bool(foe.alive).is_false()
	assert_bool(x.over).is_false()
	assert_int(x.units[1].next_copy).is_equal(4)
	x.end_turn()
	assert_int(x.round_no).is_equal(3)
	assert_int(x.copies_of(x.units[1])).is_equal(0)
	x.end_turn()
	assert_int(x.round_no).is_equal(4)
	assert_int(x.copies_of(x.units[1])).is_equal(1)
	assert_int(x.units[1].next_copy).is_equal(0)


func test_every_copy_a_statue_misses_comes_when_its_rounds_are_over() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"], 3, 1, 2))
	assert_int(x.copies_of(x.units[1])).is_equal(1)
	assert_int(x.units[1].next_copy).is_equal(3)
	for k in 4:
		x.end_turn()
	assert_int(x.round_no).is_equal(3)                             # both missing Copies came together
	assert_int(x.copies_of(x.units[1])).is_equal(3)
	assert_int(x.units[1].next_copy).is_equal(0)


func test_the_side_whose_last_statue_falls_has_lost_and_its_copies_go_with_it() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	x.units[2].pos = Vector2i(3, 1)
	x.units[3].pos = Vector2i(6, 3)
	x.units[1].hp = 1
	x.use_skill(1, 0)                                              # Rend at the Statue of B
	x.end_turn()
	assert_bool(x.over).is_true()
	assert_int(x.winner).is_equal(0)
	assert_bool(x.units[3].alive).is_false()


func test_a_statue_stands_the_hits_its_monster_gives_it_and_an_attack_hits_its_own_side_too() -> void:
	var a := _monster("A", 3, [&"ram", &"rend"])
	a.power = 4
	var x := _battle(a, _monster("B", 1, [&"ram", &"rend"]))
	x.units[2].pos = Vector2i(3, 5)
	x.use_skill(1, 2)                                              # Rend south, at its own Statue
	x.end_turn()
	assert_int(x.units[0].hp).is_equal(3)                          # 4 Power, 1 gone
	assert_bool(x.over).is_false()


func test_a_push_moves_the_whole_row_until_the_edge_or_a_block_and_goes_onto_a_statue() -> void:
	var x := _battle(_monster("A", 3, [&"shove", &"rend"]), _monster("B", 1, [&"ram", &"rend"], 2, 2))
	var a := x.units[2]
	var b1 := x.units[3]
	var b2 := x.units[4]
	a.pos = Vector2i(0, 5)
	b1.pos = Vector2i(0, 4)
	b2.pos = Vector2i(0, 3)
	x.use_skill(0, 0)                                              # Shove pushes 2: both go 2
	assert_that(b1.pos).is_equal(Vector2i(0, 2))
	assert_that(b2.pos).is_equal(Vector2i(0, 1))
	assert_int(b1.hp + b2.hp).is_equal(6)                          # nothing hurts
	a.pos = Vector2i(0, 3)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)                                              # one square, then the edge holds the row
	assert_that(b1.pos).is_equal(Vector2i(0, 1))
	assert_that(b2.pos).is_equal(Vector2i(0, 0))
	a.pos = Vector2i(3, 2)                                         # a Copy before the Statue of B at (3, 0)
	b1.pos = Vector2i(3, 1)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)
	assert_that(b1.pos).is_equal(Vector2i(3, 0))                   # onto it; the Statue stands
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 0))
	x.terrain[2 * 7 + 5] = NxBattle.BLOCK                          # a Block ends a row
	a.pos = Vector2i(5, 5)
	b1.pos = Vector2i(5, 4)
	b2.pos = Vector2i(5, 3)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)
	assert_that(b1.pos).is_equal(Vector2i(5, 4))
	assert_that(b2.pos).is_equal(Vector2i(5, 3))


func test_shapes_stand_on_four_ladders_and_a_diagonal_is_struck_and_not_moved() -> void:
	for shape: StringName in NxContent.SHAPE_LADDERS[4][1]:        # a special shape is no step of a ladder
		assert_bool(NxContent.SHAPE_NEXT.has(shape) or NxContent.SHAPE_NEXT.values().has(shape)).is_false()
	assert_int(BattleTerms.SHAPE_TITLES.size()).is_equal(NxContent.SHAPE_LADDERS.reduce(func(n: int, l: Array) -> int: return n + l[1].size(), 0))
	for ladder: Array in NxContent.SHAPE_LADDERS.slice(0, 4):
		var steps: Array = ladder[1]
		for k in range(1, steps.size()):
			assert_that(NxContent.SHAPE_NEXT[steps[k - 1]]).is_equal(steps[k])
			for c: Vector2i in BattleTerms.SHAPES[steps[k - 1]]:     # every step holds the one before
				assert_bool(BattleTerms.SHAPES[steps[k]].has(c)).is_true()
	var x := _battle(_monster("A", 3, [&"flare", &"rend"]), _monster("B", 1, [&"ram", &"rend"], 2, 2))
	var a := x.units[2]
	a.skills[0].shape = &"burst"
	a.skills[0].damage = 1
	a.pos = Vector2i(3, 3)
	x.units[3].pos = Vector2i(4, 4)                                # on a diagonal
	x.units[4].pos = Vector2i(3, 2)                                # straight north
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(4, 4))
	assert_int(x.units[3].hp).is_less(3)
	assert_that(x.units[4].pos).is_not_equal(Vector2i(3, 2))


func test_a_plinth_moves_for_its_own_side_alone_and_one_square() -> void:
	var m := _monster("B", 1, [&"shove", &"rend"], 2, 2)
	m.statue_moves = true
	var x := _battle(_monster("A", 3, [&"shove", &"rend"]), m)
	var a := x.units[2]
	var st := x.units[1]
	var own := x.units[4]
	x.units[3].pos = Vector2i(0, 0)
	st.pos = Vector2i(3, 3)
	a.pos = Vector2i(3, 4)
	x.use_skill(0, 0)                                              # an enemy pushes: it stands
	assert_that(st.pos).is_equal(Vector2i(3, 3))
	own.pos = Vector2i(3, 4)
	a.pos = Vector2i(6, 6)
	x._apply(own, own.skills[0], 0)                                # its own side pushes: 1 square, whatever Shove says
	assert_that(st.pos).is_equal(Vector2i(3, 2))


func test_an_own_skill_does_one_thing_besides_when_it_acts() -> void:
	var x := _battle(_monster("A", 3, [&"hook", &"heave", &"undertow", &"roar"]), _monster("B", 1, [&"ram", &"rend"]))
	var a := x.units[2]
	var foe := x.units[3]
	a.pos = Vector2i(2, 4)
	foe.pos = Vector2i(2, 2)
	x.use_skill(0, 0)                                              # Hook north, 2 squares off
	assert_int(foe.held).is_equal(0)                               # announced: nothing yet
	x.end_turn()
	assert_int(foe.hp).is_equal(1)
	assert_int(foe.held).is_equal(1)                               # it acts: the Copy struck is held
	foe.pos = Vector2i(0, 0)
	x._apply_skill(a, a.skills[1], 0)                              # Heave: Blocks where it struck nothing
	assert_int(x.ground(Vector2i(2, 3))).is_equal(NxBattle.BLOCK)
	assert_int(x.ground(Vector2i(2, 2))).is_equal(NxBattle.BLOCK)
	a.pos = Vector2i(5, 4)
	x._apply_skill(a, a.skills[2], 0)                              # Undertow: Flows toward the Copy
	assert_int(x.ground(Vector2i(5, 3))).is_equal(NxBattle.FLOW_S)
	var before := a.boost
	x._apply_skill(a, a.skills[3], 0)                              # Searing Roar: 2 AP more in its next turn
	assert_int(a.boost).is_equal(before + 2)


func test_the_passives_of_scaled_winged_flora_and_spirit() -> void:
	var x := _battle(_monster("A", 3, [&"snare", &"rend", &"bite"], 2, 2), _monster("B", 1, [&"ram", &"rend"], 2, 2))
	var a := x.units[2]
	var ally := x.units[3]
	var foe := x.units[4]
	var foe2 := x.units[5]
	a.pace = 0
	a.pos = Vector2i(3, 2)
	foe.pos = Vector2i(3, 3)
	foe2.pos = Vector2i(6, 0)
	foe.pending = {skill = 1, dir = 0}                             # Rend north: it marks the square of A
	assert_int(x.step_cost()).is_equal(1)                          # a step out of it costs what any step costs
	foe.traits.append(&"braced")                                   # its announced attack waits: no damage
	Shapes.blow(x, foe, 2)
	assert_int(foe.hp).is_equal(3)
	foe.pending = {}
	x._damage(foe, 1, "test", &"skill")
	assert_int(foe.hp).is_equal(2)
	foe2.pos = Vector2i(3, 0)
	x.units[1].pos = Vector2i(0, 0)
	x.use_skill(0, 0)                                              # Snare takes the second and third square ahead
	assert_int(foe2.held).is_equal(1)
	assert_int(foe2.hp).is_equal(3)
	foe2.hp = 2
	foe2.held = 0
	foe2.traits.append(&"aloft")                                   # Aloft: it cannot be held
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)
	assert_int(foe2.held).is_equal(0)
	x.terrain[0 * NxBattle.SIZE + 5] = NxBattle.FLOW_E          # and a Flow does not carry it
	x._enter(foe2, Vector2i(5, 0))
	assert_that(foe2.pos).is_equal(Vector2i(5, 0))
	a.traits.append(&"bloodscent")                                 # Blood Scent: 1 more to a Copy that has lost HP
	assert_int(x._damage_to(a, a.skills[2], foe2)).is_equal(2)
	assert_int(x._damage_to(a, a.skills[2], ally)).is_equal(1)
	ally.pos = Vector2i(4, 2)                                      # Bite east: an ally without and with Bodiless
	x.use_skill(2, 1)
	assert_int(ally.hp).is_equal(2)
	ally.traits.append(&"bodiless")
	a.used.clear()
	a.ap = 3
	x.use_skill(2, 1)
	assert_int(ally.hp).is_equal(2)


func test_the_statue_traits_of_the_elements_answer_an_attack_announced_on_the_statue() -> void:
	var m := _monster("B", 1, [&"ram", &"rend"], 3, 1)
	m.power = 6
	m.traits.assign([&"lastcall", &"splinter", &"retaliation"])
	var x := _battle(_monster("A", 3, [&"rend", &"ram"]), m)
	var a := x.units[2]
	var st := x.units[1]
	var guard := x.units[3]
	a.pos = Vector2i(3, 1)
	x.use_skill(0, 0)                                              # A announces Rend on the Statue
	assert_int(st.hp).is_equal(6)                                  # nothing has hit it yet
	assert_int(x.copies_of(st)).is_equal(2)                        # Last Call: a Copy comes at once
	assert_bool(x.queue.has(x.units[-1].index)).is_true()          # and has its turn this round
	assert_that(a.pos).is_equal(Vector2i(3, 2))                    # Splinter: what stands beside is pushed away
	assert_int(a.hp).is_equal(3)
	assert_int(guard.ap).is_equal(4)                               # Retaliation: 1 AP more for its Copies
	m = _monster("B", 1, [&"ram", &"rend"], 3, 1)
	m.traits.assign([&"wrath", &"freshcall", &"farcall"])
	x = _battle(_monster("A", 3, [&"rend", &"ram"]), m)
	a = x.units[2]
	st = x.units[1]
	guard = x.units[3]
	assert_that(guard.pos).is_equal(Vector2i(3, 2))                # Far Call: within 2 steps, nearest to the enemy Statue
	assert_bool(guard.fresh).is_true()                             # Fresh Call
	assert_int(x.skill_damage(guard, guard.skills[0])).is_equal(1) # Wrath: nothing while no attack holds the Statue
	a.pos = Vector2i(3, 1)
	x.use_skill(0, 0)
	assert_bool(x.threatened(st)).is_true()
	assert_int(x.skill_damage(guard, guard.skills[0])).is_equal(3) # Wrath: 2 more while one does


func test_an_attack_takes_the_power_its_card_says_and_a_bodyguard_takes_it_all() -> void:
	assert_int(_card(&"maw").hits).is_equal(2)
	var m := _monster("B", 1, [&"ram", &"rend"])
	m.power = 6
	var x := _battle(_monster("A", 3, [&"maw", &"bite"]), m)
	var a := x.units[2]
	var st := x.units[1]
	x.units[3].pos = Vector2i(6, 6)
	a.pos = Vector2i(3, 1)
	x._announced = true
	x._strike(a, a.skills[0], 0)                                   # Maw north: the Statue at (3, 0)
	assert_int(st.hp).is_equal(4)
	m.traits.append(&"bodyguard")
	x.units[3].pos = Vector2i(4, 0)
	x._strike(a, a.skills[0], 0)                                   # the Copy beside it falls for all of it
	assert_bool(x.units[3].alive).is_false()
	assert_int(st.hp).is_equal(3)                                  # and is a fallen Copy
	x._announced = false


func test_a_pull_moves_no_row_and_a_flow_carries_once() -> void:
	var x := _battle(_monster("A", 3, [&"clawgrip", &"rend"]), _monster("B", 1, [&"ram", &"rend"], 2, 2))
	var a := x.units[2]
	var b1 := x.units[3]
	var b2 := x.units[4]
	a.pos = Vector2i(6, 6)                                         # Claw Grip pulls on the second square ahead
	b1.pos = Vector2i(6, 5)
	b2.pos = Vector2i(6, 4)
	x.use_skill(0, 0)
	assert_that(b2.pos).is_equal(Vector2i(6, 4))                   # b1 stands between: it does not come
	assert_that(b1.pos).is_equal(Vector2i(6, 5))
	x.terrain[3 * 7 + 1] = NxBattle.FLOW_E
	x.terrain[3 * 7 + 2] = NxBattle.FLOW_E
	a.pos = Vector2i(1, 4)
	a.pace = 3
	x.step(0)                                                      # onto a Flow east: carried one square, not two
	assert_that(a.pos).is_equal(Vector2i(2, 3))


func test_statues_are_set_in_the_order_of_speed_and_a_copy_comes_on_its_own_or_beside_it_in_a_fixed_order_or_not_at_all() -> void:
	NxBattle.SIZE = 7
	var a: Array[NxUnit] = [_monster("Slow", 2, [&"ram", &"rend"]), _monster("Fast", 6, [&"ram", &"rend"])]
	var b: Array[NxUnit] = [_monster("Mid", 4, [&"ram", &"rend"], 3, 1, 1)]
	var x := NxBattle.create(a, b, 5)
	assert_array(x.placing.map(func(p: Dictionary) -> String: return p.mould.name)).is_equal(["Slow", "Mid", "Fast"])
	assert_int(Array(x.terrain).count(NxBattle.BLOCK)).is_equal(NxBattle.BLOCKS)
	x.terrain.fill(NxBattle.PLAIN)
	assert_bool(x.place_squares().has(Vector2i(0, 0))).is_true()   # the edge may take a Statue
	assert_bool(x.on_edge(NxAi.place(x))).is_false()               # the AI keeps off it
	x.terrain[2 * 7 + 3] = NxBattle.BLOCK                          # around (3, 3) all but the west
	x.terrain[4 * 7 + 3] = NxBattle.BLOCK
	x.terrain[3 * 7 + 4] = NxBattle.BLOCK
	x.place(Vector2i(5, 5))
	x.place(Vector2i(3, 3))
	x.place(Vector2i(1, 1))
	assert_bool(x.placing.is_empty()).is_true()
	var mid := x.units[1]
	var called := x.units.filter(func(u: NxUnit) -> bool: return u.copy_of == mid.index)
	assert_array(called.map(func(u: NxUnit) -> Vector2i: return u.pos)).is_equal([Vector2i(3, 3), Vector2i(2, 3)])      # on it; north is a Block: west
	assert_that(x.units.filter(func(u: NxUnit) -> bool: return u.copy_of == 2)[0].pos).is_equal(Vector2i(1, 1))
	x.start()
	assert_int(mid.next_copy).is_equal(1)
	while x.round_no < 3:
		x.end_turn()
	assert_int(x.copies_of(mid)).is_equal(2)                       # neither its own square nor one beside it is free: the third does not come
	assert_int(mid.next_copy).is_equal(1)                          # it stays due


func test_a_tie_in_speed_goes_to_side_one_and_first_move_adds_to_speed() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 3, [&"ram", &"rend"]))
	assert_int(x.active().side).is_equal(0)
	x.end_turn()
	x.end_turn()
	assert_int(x.round_no).is_equal(2)
	assert_int(x.active().side).is_equal(0)                        # in every round
	x.tamers[1].passives = [&"first"]
	x.end_turn()
	x.end_turn()
	assert_int(x.active().side).is_equal(1)


func test_steadfast_and_evasive_take_one_off_and_the_edge_falls_with_all_on_it() -> void:
	var b := _monster("B", 1, [&"ram", &"rend"])
	b.traits = [&"evasive"]
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), b)
	x.units[2].pos = Vector2i(2, 2)
	x.units[3].pos = Vector2i(2, 1)
	x.use_skill(0, 0)                                              # Ram: 1 damage, 1 less
	assert_int(x.units[3].hp).is_equal(3)
	x.round_no = NxBattle.EDGE_FIRST - 1
	x.units[2].pos = Vector2i(3, 3)
	x.turn = x.queue.size() - 1
	x.end_turn()                                                   # the edge falls: both Statues stand on it
	assert_bool(x.over).is_true()
	assert_int(x.winner).is_equal(2)


func test_a_bolt_strikes_copies_at_the_start_of_a_turn_and_no_statue_and_a_guard_keeps_a_copy() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	_tamer(x, 0, &"bolt")
	var foe := x.units[3]
	foe.hp = 2
	var at := foe.pos
	assert_bool(x.use_tamer(0, at)).is_true()                      # at the Copy of B, in the turn of A's Copy
	assert_bool(x.can_tamer(0)).is_false()                         # once per battle
	x.end_turn()
	foe.pos = at                                                   # it stays where the Bolt was called
	x.end_turn()
	assert_bool(foe.alive).is_false()                              # it struck at the start of that Copy's next turn
	x._strike_bolt({cells = [Vector2i(3, 0)], damage = 3, name = "Bolt"})
	assert_bool(x.over).is_false()                                 # a Statue takes no hit from a Bolt
	assert_int(x.units[1].hp).is_equal(1)
	var y := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	_tamer(y, 1, &"guard")
	y.units[2].pos = Vector2i(2, 2)
	y.units[3].pos = Vector2i(2, 1)
	y.end_turn()
	assert_bool(y.use_tamer(0, Vector2i(2, 1))).is_true()          # B guards its Copy
	y.end_turn()
	y.use_skill(0, 0)                                              # Ram: no damage, but it is moved
	assert_int(y.units[3].hp).is_equal(3)
	assert_that(y.units[3].pos).is_equal(Vector2i(2, 0))


func test_a_nudge_moves_a_row_now_lets_an_attack_act_and_break_off_ends_one() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"], 2, 2))
	_tamer(x, 0, &"nudge")
	x.units[3].pos = Vector2i(1, 3)
	x.units[4].pos = Vector2i(2, 3)
	assert_bool(x.use_tamer(0, Vector2i(1, 3), Vector2i(2, 3))).is_true()
	assert_that(x.units[3].pos).is_equal(Vector2i(2, 3))
	assert_that(x.units[4].pos).is_equal(Vector2i(3, 3))
	assert_bool(x.tamer_targets(0).has(Vector2i(3, 0))).is_false() # not a Statue
	var y := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	_tamer(y, 0, &"now")
	_tamer(y, 1, &"break_off")
	y.units[2].pos = Vector2i(3, 2)
	y.units[2].pending = {skill = 1, dir = 0}                     # Rend north waits; the Statue is two squares off
	y.units[2].pos = Vector2i(3, 1)
	y.units[3].pos = Vector2i(3, 2)                                # a Copy of B south of it: Rend is turned on it
	y.units[2].pending.dir = 2
	assert_bool(y.use_tamer(0, Vector2i(3, 1))).is_true()          # Now!: it acts at once, on Copies only
	assert_bool(y.units[3].alive).is_false()
	y.units[2].pending = {skill = 1, dir = 0}                     # and north, at the Statue: no hit
	y.tamers[0].used.clear()
	y.tamers[0].spent = 0
	assert_bool(y.use_tamer(0, Vector2i(3, 1))).is_true()
	assert_bool(y.over).is_false()
	assert_int(y.units[1].hp).is_equal(1)                          # 2, and 1 for the fallen Copy
	y.again = y.units[2].index                                     # Again! gives no turn after an announcement
	y.units[2].ap = 3
	y.units[2].used.clear()
	y.use_skill(1, 1)                                              # east, at nobody
	assert_int(y.again).is_equal(-1)
	assert_int(y.round_no).is_equal(2)
	var z := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	_tamer(z, 1, &"break_off")
	z.units[2].pos = Vector2i(3, 1)
	z.use_skill(1, 0)                                              # A announces Rend at the Statue of B
	assert_bool(z.use_tamer(0, Vector2i(3, 1))).is_true()          # B breaks it off
	z.end_turn()
	assert_bool(z.over).is_false()
	assert_int(z.units[1].hp).is_equal(2)


func test_bond_gives_one_use_more_for_every_hit_of_an_announced_attack_on_an_own_statue() -> void:
	NxBattle.SIZE = 7
	var a: Array[NxUnit] = [_monster("A1", 5, [&"ram", &"rend"]), _monster("A2", 4, [&"ram", &"rend"])]
	var b: Array[NxUnit] = [_monster("B", 1, [&"ram", &"rend"])]
	var x := NxBattle.create(a, b, 3)
	x.terrain.fill(NxBattle.PLAIN)
	x.place(Vector2i(3, 1))                                        # B
	x.place(Vector2i(1, 5))                                        # A2
	x.place(Vector2i(5, 5))                                        # A1
	x.tamers[0].passives = [&"bond"]
	x.start()
	var own := x.statues_of(0)
	var before := x.tamer_actions(0)
	x._announced = true
	x._damage(own[0], 1, "a test", &"skill")                      # one use more, though none was used yet
	x._announced = false
	assert_int(x.tamer_actions(0)).is_equal(before + 1)
	x._damage(own[1], 1, "the edge", &"edge")                      # the falling edge gives nothing
	assert_int(x.tamer_actions(0)).is_equal(before + 1)


func test_nothing_is_announced_in_an_extra_turn() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	var a := x.units[2]
	assert_bool(x.can_use(1)).is_true()                            # its own turn: Rend can be announced
	x.turn = x.queue.size()
	x.queue.append(a.index)                                        # a turn after every Copy has had one (Overdrive, Last Call)
	a.ap = 3
	a.used.clear()
	assert_bool(x.extra_turn()).is_true()
	assert_bool(x.can_use(1)).is_false()
	assert_bool(x.can_use(0)).is_true()                            # a skill at once still can


func test_an_announced_rush_breaks_the_blocks_on_its_way() -> void:
	var x := _battle(_monster("A", 3, [&"dive", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	var a := x.units[2]
	a.pos = Vector2i(3, 5)
	x.terrain[4 * 7 + 3] = NxBattle.BLOCK                          # a Block north of A, at (3, 4)
	x._announced = true
	x._apply(a, a.skills[0], 0)
	x._announced = false
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.PLAIN)
	assert_that(a.pos).is_equal(Vector2i(3, 1))                    # it runs its whole reach


func test_a_flow_carries_the_copy_alone_and_a_square_not_free_keeps_it() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	var a := x.units[2]
	var b := x.units[3]
	x.terrain[3 * 7 + 1] = NxBattle.FLOW_E
	a.pos = Vector2i(1, 4)
	b.pos = Vector2i(2, 3)
	a.pace = 3
	x.step(0)                                                      # onto a Flow east, whose next square is taken
	assert_that(a.pos).is_equal(Vector2i(1, 3))
	assert_that(b.pos).is_equal(Vector2i(2, 3))                    # no row is moved


func test_a_nudge_moves_a_copy_onto_a_plinth_statue_and_never_the_statue() -> void:
	var m := _monster("A", 3, [&"ram", &"rend"])
	m.statue_moves = true
	var n := _monster("B", 1, [&"ram", &"rend"])
	n.statue_moves = true
	var x := _battle(m, n)
	_tamer(x, 0, &"nudge")
	var own := x.units[0]
	own.pos = Vector2i(3, 3)
	x.units[2].pos = Vector2i(3, 2)
	assert_bool(x.use_tamer(0, Vector2i(3, 2), Vector2i(3, 3))).is_true()
	assert_that(own.pos).is_equal(Vector2i(3, 3))                  # its own, under it, stays
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 3))
	x.tamers[0].used.clear()
	x.tamers[0].spent = 0
	x.units[3].pos = Vector2i(2, 0)
	assert_bool(x.use_tamer(0, Vector2i(2, 0), Vector2i(3, 0))).is_true()
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 0))           # the enemy's stands
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 0))


func test_the_ai_plays_battles_with_tamers_to_their_end() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var ids := NxContent.species_ids()
	for rank: int in [0, 7]:
		for size: int in [1, 3]:
			NxBattle.SIZE = NxBattle.board_size(size)
			var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
			for side in 2:
				for i in size:
					teams[side].append(NxBuild.monster(Growth.random_monster(ids[rng.randi_range(0, ids.size() - 1)], rank, rng)))
			var x := NxBattle.create(teams[0], teams[1], rng.randi())
			assert_int(x.tamer_from).is_equal(2)
			for side in 2:
				x.tamers[side] = NxBuild.tamer(Growth.random_tamer(rank, rng))
			while not x.placing.is_empty():
				x.place(NxAi.place(x))
			x.start()
			var guard := 0
			while not x.over and guard < 600:
				guard += 1
				var me := x.serial
				for act in NxAi.plan(x):
					NxAi.act(x, act)
					if x.over or x.serial != me:
						break
				if not x.over and x.serial == me:
					x.end_turn()
			assert_bool(x.over).is_true()
			assert_int(x.round_no).is_less_equal(20)
	NxBattle.SIZE = 7


func test_the_show_board_is_set_by_hand_and_nothing_ends_its_battle() -> void:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	x.endless = true
	x.edge_falls = false
	x.start()
	assert_object(x.active()).is_null()                            # no Copy stands: the round waits
	assert_bool(x.over).is_false()
	var a := x.put_copy(0, _monster("A", 3, [&"ram", &"rend"]), Vector2i(3, 3))
	assert_object(x.active()).is_same(a)
	assert_object(x.put_copy(1, _monster("B", 1, [&"ram"]), Vector2i(3, 3))).is_null()      # the square is taken
	var foe := x.put_copy(1, _monster("B", 1, [&"ram"]), Vector2i(3, 2))
	assert_array(x.queue).is_equal([a.index, foe.index])           # it has its turn in the running round
	var st := x.put_statue(1, _monster("C", 2, [&"ram"]), Vector2i(0, 0))
	assert_bool(st.statue and st.side == 1).is_true()
	assert_int(x.copies_of(st)).is_equal(0)
	assert_bool(x.put_ground(Vector2i(5, 5), NxBattle.BLOCK, &"desert")).is_true()
	assert_that(x.look(Vector2i(5, 5))).is_equal(&"desert")
	assert_bool(x.put_ground(Vector2i(3, 2), NxBattle.BLOCK)).is_false()      # no Block where something stands
	assert_bool(x.put_ground(Vector2i(1, 1), NxBattle.FLOW_E)).is_true()
	assert_bool(x.take(Vector2i(5, 5)) and x.ground(Vector2i(5, 5)) == NxBattle.PLAIN).is_true()
	assert_bool(x.take(Vector2i(5, 5))).is_false()                 # a bare square
	assert_bool(x.take(Vector2i(0, 0)) and not st.alive).is_true()
	assert_bool(x.over).is_false()                                 # a side without a Statue has not lost here
	assert_bool(x.take(Vector2i(3, 3))).is_true()                  # the Copy whose turn it is: the next one acts
	assert_object(x.active()).is_same(foe)
	x.take(Vector2i(3, 2))
	assert_object(x.active()).is_null()


func test_the_seal_catches_by_a_copy_that_falls_on_it_or_by_the_statue_while_a_copy_stands_on_it() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	assert_bool(x.can_seal()).is_false()                           # no wild monster
	x.wild = true
	var foe := x.units[3]
	assert_bool(x.lay_seal(foe.pos)).is_true()
	assert_bool(x.can_seal()).is_false()                           # once a battle
	Shapes.blow(x, foe, foe.hp)
	assert_bool(x.caught.size() == 1 and not x.units[1].alive).is_true()
	x._check_over()
	assert_int(x.winner).is_equal(0)

	var y := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	y.wild = true
	y.units[3].pos = Vector2i(3, 1)
	y.lay_seal(y.units[1].pos)                                     # under the Statue alone: it does not count
	y._damage(y.units[1], 1, "test", &"edge")
	assert_array(y.caught).is_empty()

	var z := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	z.wild = true
	z.lay_seal(z.units[3].pos)
	z._damage(z.units[1], 1, "test", &"edge")                      # the Statue falls, its Copy on the Seal
	assert_int(z.caught.size()).is_equal(1)
	assert_bool(z.units[3].alive).is_false()


func test_the_seal_lies_until_its_copy_has_had_its_turn_again_and_its_upgrades() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	x.wild = true
	assert_int(x.seal_area(Vector2i(3, 3)).size()).is_equal(1)
	var me := x.active()
	x.lay_seal(Vector2i(3, 3))
	x.end_turn()                                                   # the wild Copy acts: the Seal still lies
	assert_bool(x.seal.is_empty()).is_false()
	x.end_turn()                                                   # its own Copy is back: it has faded
	assert_that(x.active()).is_same(me)
	assert_bool(x.seal.is_empty()).is_true()
	assert_bool(x.can_seal()).is_false()                           # once a battle
	x.tamers[0].passives = [&"seal_wide", &"seal_long", &"seal_twice"]
	assert_int(x.seal_area(Vector2i(3, 3)).size()).is_equal(5)
	assert_bool(x.can_seal()).is_true()
	x.lay_seal(Vector2i(3, 3))
	_until_turn_of(x, me)
	assert_bool(x.seal.is_empty()).is_false()                      # a turn longer
	_until_turn_of(x, me)
	assert_bool(x.seal.is_empty()).is_true()


## Ends turns until the turn of `u` begins again.
func _until_turn_of(x: NxBattle, u: NxUnit) -> void:
	x.end_turn()
	while x.active() != u:
		x.end_turn()


func test_a_battle_needs_nothing_but_its_setup() -> void:
	var s := BattleSetup.example()
	assert_int(s.ways.size()).is_equal(1)
	NxBattle.SIZE = NxBattle.board_size(2)
	var x := NxBattle.create(s.teams[0], s.teams[1], 3)
	while not x.placing.is_empty():
		x.place(NxAi.place(x))
	x.start()
	for u in x.units:                                              # a Statue and its Copies look like their monster
		assert_dict(u.look).is_not_empty()
	var guard := 0
	while not x.over and guard < 600:
		guard += 1
		var me := x.serial
		for act in NxAi.plan(x):
			NxAi.act(x, act)
			if x.over or x.serial != me:
				break
		if not x.over and x.serial == me:
			x.end_turn()
	assert_bool(x.over).is_true()
	NxBattle.SIZE = 7


# ---------------------------------------------------------------- what skills and passives do besides

## A battle of two monsters with the game's own cards `skills` for A (and those of `CARDS` the game has not), Copies at (3, 4) and (3, 3), AP enough.
func _duel(skills: Array, traits: Array = [], copies := 1) -> NxBattle:
	var m := _monster("A", 3, [], maxi(2, copies), copies)
	for id: StringName in skills:
		m.skills.append(NxContent.card(id) if NxContent.skill(id) != null else _card(id))
		var kin: bool = id in NxContent.kin_ids().reduce(func(all: Array, k: StringName) -> Array: return all + NxContent.tree(k).skills, [])
		var elem: bool = id in NxContent.element_ids().map(func(k: StringName) -> StringName: return NxContent.tree(k).skills[0])
		m.skills[-1].merge({kin = kin, elem = elem}, true)
	Shapes.small(m)
	m.traits.assign(traits)
	m.max_ap = 9
	var x := _battle(m, _monster("B", 1, [&"ram", &"rend"], 2, 2))
	x.units[2].pos = Vector2i(3, 4)
	x.units[2 + copies].pos = Vector2i(3, 3)
	x.units[3 + copies].pos = Vector2i(0, 0)
	return x


func test_a_change_of_speed_counts_in_the_next_round_alone() -> void:
	var x := _duel([&"quicken"])
	var foe := x.units[3]
	x.units[2].speed = 5
	foe.speed = 10
	x.units[4].speed = 1
	assert_int(x.active().index).is_equal(2)                       # the order of the running round stays
	x.use_skill(0, 0)
	assert_int(x.speed_of(x.units[2])).is_equal(5)
	while x.round_no < 2:
		x.end_turn()
	assert_int(x.speed_of(x.units[2])).is_equal(15)
	assert_int(x.active().index).is_equal(2)
	while x.round_no < 3:
		x.end_turn()
	assert_int(x.active().index).is_equal(foe.index)


func test_the_own_skills_of_the_first_eight_pairs() -> void:
	var act := func(x: NxBattle) -> void:
		x.use_skill(0, 0)
		while not x.over and x.units[2].alive and not x.units[2].pending.is_empty():
			x.end_turn()
	var x := _duel([&"passthrough"])                               # over everyone, onto the last free square
	x.units[1].pos = Vector2i(6, 0)
	act.call(x)
	assert_bool(x.units[3].alive).is_false()
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 0))
	x = _own(&"fury", {damage = 3})
	act.call(x)
	assert_int(x.queue.count(2)).is_equal(2)


func test_a_swallowed_copy_counts_as_standing_and_comes_back() -> void:
	var x := _duel([&"kelpswallow"])
	x.use_skill(0, 0)                                              # it has 3 HP: too large
	assert_bool(x.units[3].alive).is_true()
	for falls in [true, false]:
		x = _duel([&"kelpswallow"])
		x.units[3].hp = 2
		x.use_skill(0, 0)
		assert_bool(x.units[3].alive).is_false()
		assert_int(x.copies_of(x.units[1])).is_equal(2)
		if falls:
			Shapes.blow(x, x.units[2], 9)
			assert_bool(x.units[-1].alive).is_true()
			assert_int(x.units[-1].hp).is_equal(2)
		while x.round_no < 1 + NxBattle.SWALLOW_ROUNDS:
			x.end_turn()
		assert_bool(x.units.any(func(u: NxUnit) -> bool: return u.inside >= 0)).is_false()
		assert_int(x.copies_of(x.units[1])).is_equal(2)


func test_no_tamer_skill_in_round_1_but_on_an_own_copy_and_stillness_takes_two_uses() -> void:
	var x := _battle(_monster("A", 3, [&"ram"]), _monster("B", 1, [&"ram"]))
	x.tamer_from = NxBattle.TAMER_FROM
	x.tamers[0] = NxBattle.new_tamer([NxContent.tamer_card(&"rally"), NxContent.tamer_card(&"stillness"), NxContent.tamer_card(&"nudge")])
	assert_bool(x.can_tamer(0) or x.can_tamer(1) or x.can_tamer(2)).is_false()
	x.tamers[0].passives = [&"opening"]
	assert_bool(x.can_tamer(0)).is_true()
	assert_bool(x.can_tamer(1)).is_false()
	assert_array(x.tamer_targets(2)).is_equal([x.units[2].pos])
	x.end_turn()
	x.end_turn()
	x.tamers[0].actions = 1
	assert_bool(x.can_tamer(1)).is_false()
	x.tamers[0].actions = 2
	assert_bool(x.use_tamer(1, x.units[3].pos)).is_true()
	assert_int(x.tamer_actions(0)).is_equal(0)


func test_every_skill_can_be_used_every_way_and_leaves_a_sound_board() -> void:
	for id in NxContent.skill_ids():
		if NxContent.skill(id).kind == &"passive":
			continue
		for dir in 4:
			var x := _duel([id], [&"roots", &"brood", &"suction", &"pursuit", &"flyby", &"runup", &"ashes", &"fixedpoint", &"burstout", &"veilcall", &"monolith", &"sting", &"hunt", &"firstblow", &"reserve"], 2)
			x.units[5].pending = {skill = 1, dir = 2}
			x.units[3].pos = Vector2i(2, 4)
			x.units[4].pos = Vector2i(3, 3)
			x.units[5].pos = Vector2i(4, 4)
			x.terrain[5 * 7 + 3] = NxBattle.BLOCK
			x.terrain[3 * 7 + 2] = NxBattle.FLOW_E
			x.units[2].skills[0].own = true
			assert_str(BattleTerms.card_text(x.units[2].skills[0])).is_not_empty()
			x.preview(0, dir)
			x.use_skill(0, dir)
			for k in 12:
				if not x.over:
					x.end_turn()
			var taken := {}
			for u in x.units:
				if u.alive:
					assert_bool(x.inside(u.pos) and not taken.has([u.pos, u.statue]) and (x.ground(u.pos) == NxBattle.PLAIN if u.statue else x.ground(u.pos) != NxBattle.BLOCK)).override_failure_message("%s %d: %s" % [id, dir, u.name]).is_true()
					taken[[u.pos, u.statue]] = true


## A Copy of A at (3, 4) that has announced its own skill `also` (a Jab north of 1 damage), one of B north of it; `card`
## changes the card.
func _own(also: StringName, card := {}, more: Array = [], copies := 1) -> NxBattle:
	var x := _duel([&"rend"] + more, [], copies)
	var c: Dictionary = x.units[2].skills[0]
	c.merge({kind = &"surge", damage = 1, push = 0, shape = &"front", also = also, own = true, kin = false}, true)
	c.merge(card, true)
	return x


func _resolve(x: NxBattle, dir := 0) -> void:
	x._announced = true
	x._apply(x.units[2], x.units[2].skills[0], dir)
	x._announced = false


func test_own_skills_that_ask_where_or_who_the_struck_copy_is() -> void:
	var x := _own(&"bigger")
	var a := x.units[2]
	var foe := x.units[3]
	var deals := func() -> int: return x._damage_to(a, a.skills[0], foe)
	foe.hp = a.hp
	assert_int(deals.call()).is_equal(1)
	a.hp -= 1
	assert_int(deals.call()).is_equal(2)


func test_own_skills_that_leave_something_behind_or_move_their_copy() -> void:
	var x := _own(&"wallin")
	_resolve(x)
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.BLOCK)
	x = _own(&"advance", {shape = &"line3"})
	_resolve(x)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 1))
	x = _own(&"home")
	_resolve(x)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 5))
	x = _own(&"both")
	assert_array(x.area(x.units[2], x.units[2].skills[0], 0)).contains_exactly_in_any_order([Vector2i(3, 3), Vector2i(3, 5)])
	x = _own(&"switch", {}, [], 2)
	var own: NxUnit = x.living(0).filter(func(u: NxUnit) -> bool: return u != x.units[2])[0]
	var stood := own.pos
	x.units[2].pos = Vector2i(5, 4)
	_resolve(x)
	assert_that(x.units[2].pos).is_equal(stood)
	assert_that(own.pos).is_equal(Vector2i(5, 4))


func test_own_skills_that_slow_hasten_and_give_ap() -> void:
	var x := _own(&"slow")
	_resolve(x)
	assert_int(x.units[3].haste_next).is_equal(-10)
	x = _own(&"hasten")
	_resolve(x)
	assert_int(x.units[2].haste_next).is_equal(10)
	x = _own(&"triumph")
	x.units[1].max_hp = 3
	x.units[1].hp = 3
	x.units[3].pos = Vector2i(6, 6)
	x.units[2].pos = Vector2i(3, 1)
	_resolve(x)
	assert_int(x.units[2].boost).is_equal(2)


func test_an_early_own_skill_costs_1_less_in_the_first_turn() -> void:
	var x := _own(&"early", {cost = 2})
	assert_int(x.cost_of(x.units[2], 0)).is_equal(1)
	x.turn = 1
	assert_int(x.cost_of(x.units[2], 0)).is_equal(2)


func test_a_firm_attack_is_not_turned_or_broken_off() -> void:
	var x := _own(&"firm")
	x.units[2].pending = {skill = 0, dir = 0}
	var foe := x.units[3]
	foe.skills = [_card(&"turnabout")] as Array[Dictionary]
	x._apply(foe, foe.skills[0], 2)
	assert_int(x.units[2].pending.dir).is_equal(0)


func test_there_are_two_monsters_for_every_pair_and_no_own_skill_twice() -> void:
	var pairs := {}
	var own := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		if sp.element != &"":                       # the Void stands beside the grid
			pairs["%s %s" % [sp.kin, sp.element]] = int(pairs.get("%s %s" % [sp.kin, sp.element], 0)) + 1
		assert_bool(own.has(sp.signature)).is_false()
		own[sp.signature] = true
	assert_int(pairs.size()).is_equal(64)
	assert_bool(pairs.values().all(func(n: int) -> bool: return n == 2)).is_true()


func test_the_void_holds_a_waiting_attack_back_nails_it_down_and_takes_it_over() -> void:
	var waiting := func(skills: Array, traits: Array) -> NxBattle:
		var y := _duel(skills, traits)
		y.units[4].alive = false
		y.units[3].pending = {skill = 1, dir = 2}
		return y
	var x: NxBattle = waiting.call([&"stasis"], [])
	var foe := x.units[3]
	x.use_skill(0, 0)
	assert_int(int(foe.pending.wait)).is_equal(1)
	x.end_turn()                                                   # its turn: the attack waits, it can step and strike
	assert_int(x.active().index).is_equal(3)
	assert_int(x.units[2].hp).is_equal(3)
	assert_bool(x.can_use(0) and not x.can_use(1) and x.can_step(1)).is_true()
	x.end_turn()
	x.units[2].used.clear()
	x.use_skill(0, 0)                                              # not a second time
	assert_int(int(foe.pending.wait)).is_equal(0)
	x.end_turn()
	assert_bool(x.units[2].hp < 3 or not x.units[2].alive).is_true()
	x = waiting.call([&"shove"], [&"fixedpoint"])                  # pushed away, the attack stays where it was
	x.units[1].pos = Vector2i(6, 0)
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_not_equal(Vector2i(3, 3))
	assert_array(x.pending_area(x.units[3])).is_equal([Vector2i(3, 4)])
	x = waiting.call([&"usurp"], [])
	x.units[3].pos = Vector2i(3, 2)
	assert_bool(x.use_skill(0, 1)).is_false()                      # nothing waits there
	x.use_skill(0, 0)
	assert_bool(x.units[3].pending.is_empty()).is_true()
	assert_str(x.pending_card(x.units[2]).name).is_equal("Rend")
	assert_int(x.active().index).is_equal(3)                       # it has announced: its turn is over
	x.end_turn()
	assert_int(x.units[2].skills.size()).is_equal(1)               # it has acted and is gone
	assert_int(x.units[3].hp).is_equal(3)


func test_void_gaze_says_which_way_it_faces_as_it_acts() -> void:
	var x := _duel([&"voidgaze", &"shove"])
	var foe := x.units[3]
	x.units[4].alive = false
	foe.pos = Vector2i(4, 4)
	x.use_skill(0, 0)
	foe.hp = 2
	assert_int(x.pending_area(x.units[2]).size()).is_equal(4)      # all four ways are marked
	x.end_turn()
	assert_bool(x.aiming).is_true()
	assert_bool(x.can_step(0) or x.can_use(1)).is_false()
	assert_bool(x.clone().aiming).is_true()
	x.use_skill(0, 1)
	assert_int(foe.hp).is_equal(0)
	assert_int(x.active().index).is_equal(2)                       # and its turn goes on
	assert_bool(x.can_step(0) and x.active().ap > 0).is_true()


# ---------------------------------------------------------------- Kin, Element and own skill

const FLOW := NxBattle.FLOW_N


func test_a_flow_carries_before_the_announced_attack_acts_and_the_marks_show_it() -> void:
	var x := _duel([&"rend"])
	var a := x.units[2]
	x.terrain[4 * 7 + 3] = FLOW + 1                                # under A, east
	x.units[3].pos = Vector2i(4, 3)
	x.use_skill(0, 0)
	assert_array(x.pending_area(a)).contains_exactly([Vector2i(4, 3)])      # where it will act, not where it stands
	_until_turn_of(x, a)
	assert_that(a.pos).is_equal(Vector2i(4, 4))
	assert_bool(x.units[3].alive).is_false()
	x = _duel([&"rend"])                                           # a Block in the way of the Flow: it acts where it stands
	x.terrain[4 * 7 + 3] = FLOW + 1
	x.terrain[4 * 7 + 4] = NxBattle.BLOCK
	x.use_skill(0, 0)
	assert_array(x.pending_area(x.units[2])).contains_exactly([Vector2i(3, 3)])


func test_fire_rises_once_it_has_acted_and_does_not_add_up() -> void:
	var x := _duel([&"blaze", &"stoke"])                           # A at (3, 4): 3 squares, 6 with Rise
	var a := x.units[2]
	x.units[3].pos = Vector2i(6, 6)
	x.use_skill(0, 0)
	assert_int(x.pending_area(a).size()).is_equal(3)
	assert_array(x.pending_light(a)).is_empty()                    # no light mark
	assert_bool(a.risen).is_false()
	for k in 2:                                                    # the second after Rise is no larger than the first
		_until_turn_of(x, a)
		assert_bool(a.risen).is_true()
		x.use_skill(0, 0)
		assert_int(x.pending_area(a).size()).is_equal(6)
		assert_int(x.skill_damage(a, x.pending_card(a))).is_equal(2)
	_until_turn_of(x, a)
	x.use_skill(1, 0)
	x.use_skill(0, 0)                                              # Stoke comes on top
	assert_int(x.pending_area(a).size()).is_equal(9)
	x = _duel([&"blaze"])                                          # at the largest size it stays, without more damage
	a = x.units[2]
	a.skills[0].shape = &"block"
	a.risen = true
	x.use_skill(0, 0)
	assert_int(x.pending_area(a).size()).is_equal(9)
	assert_int(x.skill_damage(a, x.pending_card(a))).is_equal(2)
	x = _duel([&"blaze"])                                          # and it goes with its Copy
	a = x.units[2]
	a.risen = true
	Shapes.blow(x, a, 9)
	while x.copies_of(x.units[0]) == 0:
		x.end_turn()
	assert_bool(x.units[-1].risen).is_false()


func test_who_runs_or_is_moved_into_the_waiting_attack_of_metal_is_hurt_once_a_turn() -> void:
	var x := _duel([&"needles", &"barbs"])
	var a := x.units[2]
	var foe := x.units[3]
	foe.pos = Vector2i(1, 3)
	x.use_skill(0, 0)
	x.serial += 1
	x._enter(foe, Vector2i(2, 3), "move")
	assert_int(foe.hp).is_equal(2)
	x._enter(foe, Vector2i(3, 3), "push")                          # the same turn
	assert_int(foe.hp).is_equal(2)
	x = _duel([&"needles", &"barbs"])                              # Barbs: 2, for the next attack alone
	a = x.units[2]
	x.units[3].pos = Vector2i(1, 3)
	x.use_skill(1, 0)
	x.use_skill(0, 0)
	assert_int(a.barbed).is_equal(0)
	x.serial += 1
	x._enter(x.units[3], Vector2i(2, 3), "push")
	assert_int(x.units[3].hp).is_equal(1)


func test_water_leaves_flows_and_hover_gives_a_step_after_the_announcement() -> void:
	var x := _duel([&"wave", &"hover", &"shove"])
	var a := x.units[2]
	x.units[3].pos = Vector2i(6, 6)
	x.use_skill(1, 0)
	var me := x.serial
	x.use_skill(0, 0)
	assert_int(x.serial).is_equal(me)                              # its turn goes on for the step alone
	assert_bool(x.can_use(2)).is_false()
	x.step(1)
	assert_int(x.serial).is_equal(me + 1)
	assert_array(x.pending_area(a)).contains_exactly([Vector2i(4, 3), Vector2i(4, 2)])
	_until_turn_of(x, a)
	assert_int(x.ground(Vector2i(4, 3))).is_equal(NxBattle.FLOW_N)
	x = _duel([&"wave", &"hover"])                                   # it may leave the step
	x.use_skill(1, 0)
	x.use_skill(0, 0)
	x.end_turn()
	assert_bool(x.active() != x.units[2] and not x.units[2].pending.is_empty()).is_true()


func test_wood_grows_as_it_announces_twice_at_most() -> void:
	var x := _duel([&"lash"])
	var a := x.units[2]
	x.units[1].pos = Vector2i(6, 0)
	x.units[3].pos = Vector2i(6, 6)
	for k in 4:
		x.use_skill(0, 1)
		assert_array([a.hp, a.max_hp]).is_equal([3 + mini(k + 1, 2), 3 + mini(k + 1, 2)])
		_until_turn_of(x, a)


func test_wind_steps_on_after_it_is_announced_and_its_squares_go_along() -> void:
	var x := _duel([&"windblade"])
	var a := x.units[2]
	assert_array(x.picks(a, a.skills[0], 0)).is_empty()            # it begins where its shape does
	x.use_skill(0, 0)
	assert_array(x.pending_area(a)).contains_exactly([Vector2i(3, 2)])
	assert_array([x.active(), a.free_steps]).is_equal([a, 1])
	x.step(1)
	assert_array(x.pending_area(a)).contains_exactly([Vector2i(4, 2)])
	assert_bool(x.active() == a).is_false()


## A monster as it grows, at Foundation, with the entries `ids` of its pools learned, against one that stands in the corner.
func _grown(species: StringName, ids: Array) -> NxBattle:
	var pools := NxDrawnTree._pools(NxContent.species(species))
	var all: Array = pools.up + pools.strong + pools.passive + pools.mastery
	var choices := ids.map(func(id: String) -> Dictionary: return all.filter(func(e: Dictionary) -> bool: return e.id == id)[0])
	var a := NxBuild.monster({species = species, rank = 3, choices = choices})
	a.speed = 100
	var b := _monster("B", 1, [&"push"])
	for m: NxUnit in [a, b]:
		m.set_meta(&"at_start", 1)
	var x := _battle(a, b)
	x.units[2].pos = Vector2i(3, 4)
	x.units[3].pos = Vector2i(0, 0)
	return x


func test_the_free_step_of_wind_and_gliding_wind() -> void:
	var elem := func(c: Dictionary) -> bool: return c.has("elem")
	var x := _grown(&"galehound", [])
	var u := x.units[2]
	var pace := u.pace
	x.use_skill(u.skills.find_custom(elem), 0)
	assert_array([x.active().index, u.free_steps, x.can_step(1)]).is_equal([2, 1, true])
	x.step(1)                                                      # one, and the turn is over
	assert_array([u.pos, u.pace, u.free_steps, x.active().index]).is_equal([Vector2i(4, 4), pace, 0, 3])
	x = _grown(&"galehound", [])                                   # not taken it lapses
	x.use_skill(x.units[2].skills.find_custom(elem), 0)
	x.end_turn()
	assert_array([x.units[2].pos, x.units[2].free_steps, x.active().index]).is_equal([Vector2i(3, 4), 0, 3])
	x = _grown(&"kitespirit", ["own_mastery"])                     # with the step of Flutter two
	x.use_skill(x.units[2].skills.find_custom(elem), 0)
	assert_int(x.units[2].free_steps).is_equal(2)
	for ids: Array in [[], ["elem_up1"]]:                          # Gliding Wind: 1 Movement once it has acted
		x = _grown(&"galehound", ids)
		x.use_skill(x.units[2].skills.find_custom(elem), 0)
		_until_turn_of(x, x.units[2])
		assert_int(x.units[2].pace).is_equal(x.units[2].movement + ids.size())


func test_ember_wings_gives_a_free_step_after_fire_spit_alone() -> void:
	for own: bool in [true, false]:
		var x := _grown(&"emberspit", ["own_mastery2"])
		x.use_skill(x.units[2].skills.find_custom(func(c: Dictionary) -> bool: return c.has("own" if own else "elem")), 0)
		assert_array([x.units[2].pending.is_empty(), x.units[2].free_steps, x.active().index]).is_equal([false, 1, 2] if own else [false, 0, 3])
		if own:
			x.step(1)                                              # one square: Long Stride adds none to it
			assert_array([x.units[2].pos, x.active().index]).is_equal([Vector2i(4, 4), 3])


func test_thunder_is_faster_and_shadow_is_covered_as_they_announce() -> void:
	var x := _duel([&"thunderstrike"])
	var a := x.units[2]
	assert_array(x.picks(a, a.skills[0], 0)).is_empty()            # no second square, no light mark
	x.use_skill(0, 0)
	assert_array([a.haste, a.haste_next]).is_equal([0, 10])
	assert_array(x.pending_light(a)).is_empty()
	var before := a.speed
	while x.round_no < 2:
		x.end_turn()
	assert_int(x.speed_of(a)).is_equal(before + 10)
	x = _duel([&"wail"])
	a = x.units[2]
	x.units[3].pending = {skill = 1, dir = 2}
	x.use_skill(0, 1)
	assert_int(x.units[2].hp).is_equal(3)                          # the attack that waited beside it has acted since: Cover took it
	assert_bool(a.ward).is_false()
	Shapes.blow(x, a, 1)                                           # and only that one
	assert_int(a.hp).is_equal(2)


## A light mark on a square of choice comes with Blinding Flash and Ball Lightning alone.
func test_a_light_mark_on_a_second_square_comes_with_a_signature_skill() -> void:
	for id: StringName in [&"blind", &"ball"]:
		var x := _duel([&"thunderstrike"], [id])
		var a := x.units[2]
		x.units[3].pos = Vector2i(5, 2)                            # 2 squares from (3, 2)
		assert_bool(x.picks(a, a.skills[0], 0).has(Vector2i(5, 2))).is_true()
		assert_bool(x.picks(a, a.skills[0], 0).has(Vector2i(6, 2)) or x.picks(a, a.skills[0], 0).has(Vector2i(3, 2))).is_false()
		x.use_skill(0, 0, Vector2i(5, 2))
		assert_array(x.pending_light(a)).contains_exactly([Vector2i(5, 2)])
		x._enter(a, Vector2i(3, 5), "push")                        # and it moves with its Copy
		assert_array(x.pending_light(a)).contains_exactly([Vector2i(5, 3)])


func test_earth_lays_a_block_on_the_side_it_chooses_and_the_skills_that_make_an_attack_larger_count_once() -> void:
	var x := _duel([&"upheaval"])
	x.use_skill(0, 0, Vector2i(4, 4))
	assert_int(x.ground(Vector2i(4, 4))).is_equal(NxBattle.BLOCK)
	assert_int(x.ground(Vector2i(2, 4))).is_equal(NxBattle.PLAIN)
	x = _duel([&"upheaval"])
	x.units[2].skills[0].also = &"cover2"
	x.use_skill(0, 0, Vector2i(4, 4))
	assert_int(x.ground(Vector2i(2, 4))).is_equal(NxBattle.BLOCK)
	x = _duel([&"blaze", &"stoke"])
	var a := x.units[2]
	x.use_skill(1, 0)
	x.use_skill(0, 1)
	assert_int(x.pending_area(a).size()).is_equal(6)
	assert_int(a.stoked).is_equal(0)


func test_no_skill_of_a_kin_hurts() -> void:
	for kin in NxContent.kin_ids().filter(func(k: StringName) -> bool: return not NxContent.tree(k).apart):
		for id in NxContent.tree(kin).skills:
			for dir in 4:
				var x := _duel([id], [], 2)
				x.units[3].pos = Vector2i(2, 4)
				var all := x.units.filter(func(u: NxUnit) -> bool: return u.side == 1).map(func(u: NxUnit) -> int: return u.hp)
				x.use_skill(0, dir)
				assert_array(x.units.filter(func(u: NxUnit) -> bool: return u.side == 1).map(func(u: NxUnit) -> int: return u.hp)).is_equal(all)


func test_scaled_and_winged() -> void:
	var x := _duel([&"ram"], [&"runup"])                           # Run-up: 3 squares in place of 2
	x.units[2].pos = Vector2i(2, 5)
	x.units[3].pos = Vector2i(2, 2)
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(2, 3), Vector2i(2, 1)])
	x = _duel([&"slither"])                                        # straight through who stands ahead
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos, x.units[3].hp]).is_equal([Vector2i(3, 2), Vector2i(3, 3), 3])
	x = _duel([&"shed"])
	x.units[2].pos = Vector2i(2, 4)
	x.use_skill(0, 0)
	assert_that(x.units[2].pos).is_equal(Vector2i(2, 3))
	assert_int(x.ground(Vector2i(2, 4))).is_equal(NxBattle.BLOCK)
	x = _duel([&"swoop"], [&"flyby"])
	x.use_skill(0, 0)
	assert_int(x.step_cost(1) + x.step_movement(1)).is_equal(0)    # Fly-by
	x = _duel([&"swoop"])
	x.units[1].pos = Vector2i(6, 0)
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 4), Vector2i(3, 1)])
	x = _duel([&"vault"])
	x.use_skill(0, 0)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 2))


func test_stone_and_flora() -> void:
	var x := _duel([&"shove"], [&"planted"])
	x.units[3].pos = Vector2i(3, 3)
	x.units[4].pos = Vector2i(6, 6)
	x.use_skill(0, 0)                                              # 2 squares are free
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 1))
	x.end_turn()
	assert_int(x.units[2].boost).is_equal(1)                       # Rooted Weight
	x = _duel([&"throw"])
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 5))
	x = _duel([&"tremor"], [], 2)                                  # everyone around it, 1 away
	x.units[3].pos = Vector2i(2, 4)
	x.units[4].pos = Vector2i(4, 4)
	x.use_skill(0, 0)
	assert_array([x.units[3].pos, x.units[4].pos]).is_equal([Vector2i(1, 4), Vector2i(5, 4)])
	x = _duel([&"takeroot"])
	for left in [true, false]:                                     # until its next turn, twice a battle
		x.use_skill(0, 0)
		x._push(x.units[2], Vector2i(1, 0), 2)
		assert_that(x.units[2].pos).is_equal(Vector2i(3, 4))
		_until_turn_of(x, x.units[2])
		assert_array([x.units[2].fast, x.can_use(0)]).is_equal([false, left])
	x = _duel([&"rootbond"], [], 2)                                # the own Copy beside it, not an enemy
	x.units[3].pos = Vector2i(4, 4)
	x.use_skill(0, 1)
	assert_array([x.units[2].fast, x.units[3].fast]).is_equal([false, true])
	x._push(x.units[3], Vector2i(1, 0), 2)
	assert_that(x.units[3].pos).is_equal(Vector2i(4, 4))
	x = _duel([&"rootbond"])
	x.use_skill(0, 0)
	assert_bool(x.units[3].fast).is_false()
	x = _duel([&"runner", &"rend"], [], 2)               # from another own Copy, an announced attack too
	x.units[3].pos = Vector2i(0, 5)
	x.use_skill(0, 0, Vector2i(0, 5))
	x.use_skill(1, 0)
	assert_array(x.pending_area(x.units[2])).contains_exactly([Vector2i(0, 4)])
	Shapes.blow(x, x.units[3], 9)                     # it lapses with who it goes out from
	assert_bool(x.units[2].pending.is_empty()).is_true()
	x = _duel([&"runner", &"shove"], [])
	x.units[3].pos = Vector2i(2, 6)                                # beside the Statue of A at (3, 6)
	x.use_skill(0, 0, Vector2i(3, 6))
	x.use_skill(1, 3)
	assert_that(x.units[3].pos).is_equal(Vector2i(0, 6))
	assert_int(x.units[2].via).is_equal(-1)


func test_spirit_and_swarm() -> void:
	var x := _duel([&"shift"])
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 2), Vector2i(3, 4)])
	x = _duel([&"mirrorwalk"], [], 2)                              # with an own Copy, wherever it stands
	x.units[3].pos = Vector2i(6, 6)
	assert_array(x.picks(x.units[2], x.units[2].skills[0], 0)).contains_exactly([Vector2i(6, 6)])
	assert_that(x.preview(0, 0, Vector2i(6, 6)).units[2].pos).is_equal(Vector2i(6, 6))
	x.use_skill(0, 0, Vector2i(6, 6))
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(6, 6), Vector2i(3, 4)])
	assert_bool(_duel([&"mirrorwalk"]).can_use(0)).is_false()      # alone it changes with nobody
	x = _duel([&"passage"])                            # the Statue of A at (3, 6), its Copy 2 squares off
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[0].pos]).is_equal([Vector2i(3, 6), Vector2i(3, 4)])
	x.units[2].used.clear()
	assert_bool(x.can_use(0)).is_false()                           # once a battle
	x = _duel([&"usher"], [], 2)                                   # the other own Copy goes, as far as the way is free
	x.units[3].pos = Vector2i(5, 5)
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 4), Vector2i(5, 3)])
	x.units[2].used.clear()
	x.use_skill(0, 1)
	assert_that(x.units[3].pos).is_equal(Vector2i(6, 3))
	x = _duel([&"regroup"], [], 2)
	x.units[3].pos = Vector2i(0, 0)
	x.units[5].pos = Vector2i(6, 6)
	x.use_skill(0, 0, Vector2i(1, 0))
	assert_that(x.units[2].pos).is_equal(Vector2i(1, 0))
	x = _duel([&"split"], [&"burstout"])
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 1))           # Burst Out
	var made := x.living(0)
	assert_int(made.size()).is_equal(2)
	assert_bool(made.all(func(u: NxUnit) -> bool: return u.hp == 1 and u.movement == 0 and u.sprout and not x.queue.has(u.index))).is_true()
	assert_int(x.units[0].next_copy).is_equal(0)
	while x.active() != made[0]:
		x.end_turn()
	assert_int(x.round_no).is_equal(2)
	assert_bool(x.can_use(0)).is_false()                           # it does not split again


func test_a_swarm_comes_back_where_it_fell() -> void:
	var m := _monster("A", 3, [&"ram"], 1, 1)
	m.traits = [&"brood"]
	var x := _battle(m, _monster("B", 1, [&"ram"]))
	x.units[2].pos = Vector2i(1, 4)
	Shapes.blow(x, x.units[2], 9)
	x.units[2].pos = Vector2i(-9, -9)
	while x.copies_of(x.units[0]) == 0:
		x.end_turn()
	assert_that(x.units.filter(func(u: NxUnit) -> bool: return u.alive and u.copy_of == 0)[0].pos).is_equal(Vector2i(1, 4))


func test_ashes_reach_the_next_copy_when_none_is_left() -> void:
	var m := _monster("A", 3, [&"ram"], 1, 1)
	m.traits = [&"ashes"]
	var x := _battle(m, _monster("B", 1, [&"ram"]))
	Shapes.blow(x, x.units[2], 9)
	while x.copies_of(x.units[0]) == 0:
		x.end_turn()
	var next: NxUnit = x.units.filter(func(u: NxUnit) -> bool: return u.alive and u.copy_of == 0)[0]
	assert_array([next.ap + next.boost - next.max_ap * int(next == x.active()), x.units[0].ashes]).is_equal([1, false])


func test_beast_and_aquatic() -> void:
	var x := _duel([&"maul"], [&"pursuit"])
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 3), Vector2i(3, 2)])      # it follows
	assert_int(x.step_movement(0)).is_equal(0)                     # Pursuit
	assert_int(x.step_movement(1)).is_equal(1)
	x = _duel([&"pounce"])
	x.units[1].pos = Vector2i(6, 0)
	x.units[3].pos = Vector2i(2, 2)
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 2), Vector2i(1, 2)])
	x = _duel([&"drive"])
	x.units[1].pos = Vector2i(6, 0)
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 1), Vector2i(3, 0)])
	x = _duel([&"clawgrip"])
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 3))
	x = _duel([&"eddy"])                                           # from two squares away, on every side
	x.units[3].pos = Vector2i(3, 2)
	x.units[4].pos = Vector2i(5, 4)
	x.use_skill(0, 0)
	assert_array([x.units[3].pos, x.units[4].pos]).is_equal([Vector2i(3, 3), Vector2i(4, 4)])
	x = _duel([&"drag"])                          # along on every step
	x.use_skill(0, 0)
	x.step(1)
	x.step(1)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(5, 4), Vector2i(4, 4)])


func test_who_steps_away_from_beside_an_aquatic_with_suction_pays_1_more() -> void:
	var x := _duel([&"shove"])
	x.units[3].traits = [&"suction"] as Array[StringName]
	x.units[2].pace = 1
	assert_array([x.step_movement(1), x.step_cost(1)]).is_equal([1, 1])
	x.step(1)
	assert_array([x.units[2].pace, x.units[2].ap]).is_equal([0, 8])
	assert_int(x.step_cost(1)).is_equal(1)                         # on a diagonal now: what any step costs


func test_the_first_own_skills_that_strike_at_once() -> void:
	var x := _duel([&"razorfeathers"])                             # the first on the line alone
	x.units[4].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_array([x.units[3].hp, x.units[4].hp]).is_equal([2, 3])
	x = _duel([&"thornstrike"])
	x.units[3].held = 1
	x.use_skill(0, 0)
	assert_int(x.units[3].hp).is_equal(2)
	x = _duel([&"sparkdance"], [], 2)
	x.units[3].pos = Vector2i(2, 3)
	x.use_skill(0, 0)
	assert_int(x.units[4].hp).is_equal(2)
	x = _duel([&"ashburst"], [], 2)
	x.units[3].pos = Vector2i(2, 4)
	x.use_skill(0, 0)
	assert_bool(x.units[2].alive).is_false()
	assert_array([x.units[3].hp, x.units[4].hp]).is_equal([2, 2])  # own ones too


func test_the_first_own_skills_that_are_tricks() -> void:
	var x := _duel([&"hush"])
	x.units[3].pending = {skill = 1, dir = 2}
	x.use_skill(0, 0)
	assert_bool(x.units[3].pending.is_empty()).is_true()
	x = _duel([&"nourish"], [], 2)
	x.use_skill(0, 0)
	assert_bool(x.units[2].alive).is_false()
	assert_int(x.units[3].hp).is_equal(4)
	x = _duel([&"rainhook"])
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 3))
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.FLOW_S)
	x = _duel([&"shove"])                                          # Veil: no damage in round 1, but it is moved
	var foe := x.units[3]
	foe.traits = [&"veil"] as Array[StringName]
	Shapes.blow(x, foe, 2)
	assert_int(foe.hp).is_equal(3)
	x.use_skill(0, 0)
	assert_that(foe.pos).is_not_equal(Vector2i(3, 3))
	x.round_no = 2
	Shapes.blow(x, foe, 2)
	assert_int(foe.hp).is_equal(1)


func test_what_a_copy_uses_on_itself_and_who_is_slowed() -> void:
	var x := _duel([&"heartwood", &"shroud", &"tailwind", &"jolt", &"quicken"])
	var a := x.units[2]
	x.use_skill(0, 0)                                              # Heartwood: twice a battle, and it keeps the HP
	assert_array([a.hp, a.max_hp, x.uses_left(a, a.skills[0])]).is_equal([4, 4, 1])
	x.use_skill(1, 0)
	x.use_skill(2, 0)
	assert_int(a.pace).is_equal(5)
	Shapes.blow(x, a, 2)                                           # Shroud takes the first alone
	x._damage(a, 1, "test", &"skill")
	assert_int(a.hp).is_equal(3)
	x.use_skill(3, 0)
	x.use_skill(4, 0)
	assert_array([a.haste_next, x.units[3].haste_next, x.units[3].hp]).is_equal([10, -10, 3])


func test_what_an_element_gives_the_own_copy_it_is_aimed_at() -> void:
	var given := func(id: StringName) -> NxBattle:                 # to unit 3 in the east; an enemy ahead gets nothing
		var x := _duel([id], [], 2)
		x.units[3].pos = Vector2i(4, 4)
		x.use_skill(0, 0)
		x.units[2].used.clear()
		x.use_skill(0, 1)
		return x
	var x: NxBattle = given.call(&"kindle")
	assert_array([x.units[2].stoked, x.units[3].stoked, x.units[4].stoked]).is_equal([0, 1, 0])
	x = given.call(&"graft")
	assert_array([x.units[2].hp, x.units[3].hp, x.units[3].max_hp, x.units[4].hp]).is_equal([3, 4, 4, 3])
	x = given.call(&"cloak")
	assert_array([x.units[2].ward, x.units[3].ward, x.units[4].ward]).is_equal([false, true, false])
	x = given.call(&"fairwind")
	assert_array([x.units[3].pace_next, x.units[4].pace_next]).is_equal([2, 0])


func test_the_techniques_of_water_earth_and_metal_that_are_new() -> void:
	var x := _duel([&"rivulet", &"menhir"])
	x.use_skill(0, 1)
	assert_array([x.ground(Vector2i(4, 4)), x.ground(Vector2i(5, 4))]).is_equal([NxBattle.FLOW_E, NxBattle.FLOW_E])
	x.use_skill(1, 3)
	assert_array([x.ground(Vector2i(2, 4)), x.ground(Vector2i(1, 4))]).is_equal([NxBattle.PLAIN, NxBattle.BLOCK])
	x = _duel([&"quills"])                                         # who comes beside it, once a turn, until its next turn
	var foe := x.units[3]
	foe.pos = Vector2i(5, 4)
	x.use_skill(0, 0)
	assert_int(foe.hp).is_equal(3)
	x.serial += 1
	x._enter(foe, Vector2i(4, 4), "move")
	x._enter(foe, Vector2i(5, 4), "move")
	x._enter(foe, Vector2i(4, 4), "move")
	assert_int(foe.hp).is_equal(2)
	foe.pos = Vector2i(6, 6)
	_until_turn_of(x, x.units[2])
	assert_bool(x.units[2].bristling).is_false()


func test_masteries_that_lengthen_what_a_kin_does() -> void:
	var x := _duel([&"push"], [&"monolith", &"reserve"])
	x.end_turn()
	assert_bool(x.units[2].brace).is_true()
	assert_int(x.units[2].boost).is_equal(4)                       # Reserve: 4 at most
	x = _duel([&"push"], [&"hunt"])
	x.units[3].hp = 1
	x.use_skill(0, 0)
	assert_bool(x.units[3].alive).is_false()
	assert_array([x.units[2].ap, x.can_use(0)]).is_equal([9, true])         # Hunt
	x = _duel([&"push"])
	x.units[3].traits = [&"sting"] as Array[StringName]
	x.units[3].hp = 1
	x.use_skill(0, 0)
	assert_bool(x.units[2].alive).is_false()                          # Last Sting
	x = _duel([&"eddy", &"eddy"], [&"roots"])                      # Roots: from the Statue at (3, 6)
	x.units[2].pos = Vector2i(0, 5)
	x.units[3].pos = Vector2i(3, 4)
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 5))
	assert_bool(x.units[2].rooted).is_true()
	x = _duel([&"shove"], [&"bodiless"])
	x.step(0)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 2))


## A card with one of its upgrades that is no number.
func _with(x: NxBattle, i: int, also: StringName, more := {}) -> void:
	x.units[2].skills[i] = x.units[2].skills[i].merged({also = also}.merged(more), true)


## What the upgrades of the pools add besides (`twists`).
func _twisted(id: StringName, word: StringName, copies := 1) -> NxBattle:
	var x := _duel([id], [], copies)
	x.units[2].skills[0].twists = [word] as Array[StringName]
	x.units[1].pos = Vector2i(6, 0)
	return x


func test_the_upgrades_of_the_surges() -> void:
	var x := _twisted(&"blaze", &"share", 2)                       # Rise for the own Copy beside it
	x.units[3].pos = Vector2i(2, 4)
	x.use_skill(0, 1)
	_until_turn_of(x, x.units[2])
	assert_array([x.units[2].risen, x.units[3].risen]).is_equal([true, true])
	x = _twisted(&"lash", &"share", 2)                             # HP for the own Copy beside it
	x.units[3].pos = Vector2i(2, 4)
	x.use_skill(0, 1)
	assert_array([x.units[2].hp, x.units[3].hp]).is_equal([4, 4])
	x = _twisted(&"wave", &"flowfar")                              # line of 2: a third Flow
	x.use_skill(0, 1)
	assert_int(x.pending_area(x.units[2]).size()).is_equal(2)
	_until_turn_of(x, x.units[2])
	assert_array(range(4, 7).map(func(at: int) -> int: return x.ground(Vector2i(at, 4)))).is_equal([NxBattle.FLOW_E, NxBattle.FLOW_E, NxBattle.FLOW_E])
	x = _twisted(&"needles", &"sharper")
	x.units[3].pos = Vector2i(1, 3)
	x.use_skill(0, 0)
	x.serial += 1
	x._enter(x.units[3], Vector2i(2, 3), "push")
	assert_int(x.units[3].hp).is_equal(1)


func test_the_upgrades_of_the_strikes() -> void:
	var x := _twisted(&"thornwhip", &"rootfast")                   # Clinging Roots
	x.use_skill(0, 0)
	assert_bool(x.units[2].fast).is_true()
	x = _twisted(&"stings", &"lead", 2)                            # Leading Stings
	x.units[3].pos = Vector2i(6, 6)
	x.use_skill(0, 0)
	assert_int(x.units[3].pace_next).is_equal(1)
	x = _twisted(&"dragbite", &"tow")                              # Dragging Jaws
	x.use_skill(0, 0)
	x.step(1)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(4, 4), Vector2i(3, 4)])
	x = _twisted(&"ghosttouch", &"trade")                          # Trading Touch
	x.use_skill(0, 0)
	assert_array([x.units[2].pos, x.units[3].pos]).is_equal([Vector2i(3, 3), Vector2i(3, 4)])
	x = _twisted(&"fangrush", &"onward")                           # Unstopped Scales
	x.units[3].hp = 1
	x.units[4].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_array([x.units[3].alive, x.units[2].pos, x.units[4].hp]).is_equal([false, Vector2i(3, 3), 2])
	x = _twisted(&"talonpass", &"glide")                           # Tailwind Feathers
	var pace := x.units[2].pace
	x.use_skill(0, 0)
	assert_int(x.units[2].pace).is_equal(pace + 1)


func test_a_statue_loses_1_power_to_an_announced_attack_and_1_to_each_own_copy_that_falls() -> void:
	var m := _monster("B", 1, [&"ram", &"rend"], 2, 2)
	m.power = 4
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), m)
	var st := x.units[1]
	x._damage(st, 5, "test", &"skill")                             # at once: nothing
	assert_int(st.hp).is_equal(4)
	Shapes.blow(x, st, 5)                                          # whatever its damage
	assert_int(st.hp).is_equal(3)
	Shapes.blow(x, x.units[3], 9)
	assert_int(st.hp).is_equal(2)
	x.units[1].hp = 1
	Shapes.blow(x, x.units[4], 9)                                  # the last Power goes with a Copy: that wins too
	x._check_over()
	assert_array([st.alive, x.winner]).is_equal([false, 0])


func test_a_blow_at_once_deals_1_at_most_an_announced_one_all_of_it() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	var foe := x.units[3]
	x._damage(foe, 3, "test", &"skill")
	assert_int(foe.hp).is_equal(2)
	Shapes.blow(x, foe, 2)
	assert_bool(foe.alive).is_false()


func test_movement_is_new_in_every_turn_and_what_is_left_is_lost() -> void:
	var x := _battle(_monster("A", 2, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	var a := x.units[2]
	assert_int(a.pace).is_equal(2)
	x.step(1)
	assert_array([a.pace, a.ap]).is_equal([1, 3])
	_until_turn_of(x, a)
	assert_int(a.pace).is_equal(2)                                 # not 3
	a.pace_next = 1                                                # what a skill gives for the next turn holds for that one
	_until_turn_of(x, a)
	assert_int(a.pace).is_equal(3)
	_until_turn_of(x, a)
	assert_int(a.pace).is_equal(2)


func test_a_side_of_three_goes_on_with_its_last_statue() -> void:
	NxBattle.SIZE = 9
	var x := NxBattle.new()
	x.terrain.resize(81)
	for i in 6:
		x._raise_statue(i % 2, floori(i / 2.0), _monster("M%d" % i, 1, [&"ram", &"rend"]), Vector2i(1 + 3 * floori(i / 2.0), 8 * (1 - i % 2)))
	x.start()
	for st in x.units.filter(func(u: NxUnit) -> bool: return u.statue):
		st.hp = 1
	Shapes.blow(x, x.units[1], 1)
	x._check_over()
	assert_bool(x.over).is_false()
	Shapes.blow(x, x.units[3], 1)
	x._check_over()
	assert_bool(x.over).is_false()
	assert_array(x.statue_falls).is_equal([Vector2i(1, x.round_no), Vector2i(1, x.round_no)])
	Shapes.blow(x, x.units[5], 1)
	x._check_over()
	assert_bool(x.over).is_true()


func test_announced_attack_clears_a_flow_and_water_lays_a_fresh_one() -> void:
	var x := _duel([&"rend"])
	var c := Vector2i(3, 3)
	x.put_ground(c, NxBattle.FLOW_E)
	_resolve(x)
	assert_int(x.ground(c)).is_equal(NxBattle.PLAIN)
	x = _duel([&"wave"])
	x.put_ground(c, NxBattle.FLOW_E)
	_resolve(x)
	assert_int(x.ground(c)).is_equal(NxBattle.FLOW_N)


func test_flow_step_only_protects_a_voluntary_step() -> void:
	var x := _duel([&"rend"], [&"flowstep"])
	var a := x.units[2]
	x.put_ground(Vector2i(4, 4), NxBattle.FLOW_E)
	assert_bool(x.step(1)).is_true()
	assert_that(a.pos).is_equal(Vector2i(4, 4))
	x.end_turn()
	_until_turn_of(x, a)
	assert_that(a.pos).is_equal(Vector2i(5, 4))


func test_ai_levels_limit_combinations() -> void:
	var x := _duel([&"maul", &"rend"])
	_tamer(x, 0, &"bolt")
	var easy := NxAi.plan(x, 0)
	assert_bool(easy.any(func(a: Dictionary) -> bool: return a.type == "tamer")).is_false()
	assert_int(easy.filter(func(a: Dictionary) -> bool: return a.type == "skill").size()).is_less_equal(1)
	var normal := NxAi.plan(x, 1).filter(func(a: Dictionary) -> bool: return a.type != "step")
	assert_int(normal.size()).is_less_equal(2)
	assert_int(normal.filter(func(a: Dictionary) -> bool: return a.type == "tamer").size()).is_less_equal(1)
	assert_array(NxAi.plan(x, 2)).is_equal(NxAi.plan(x))


func test_hover_links_an_attack_to_its_copy_in_both_directions() -> void:
	var x := _duel([&"rend"])
	var a := x.units[2]
	x.use_skill(0, 0)
	assert_array(NxBoard2D.attack_sources(x, a.pos).keys()).is_equal([a.pos])
	assert_array(NxBoard2D.attack_sources(x, Vector2i(3, 3)).keys()).is_equal([a.pos])
	assert_bool(NxBoard2D.attack_sources(x, Vector2i(1, 1)).is_empty()).is_true()
	assert_bool(NxBoard2D.attack_sources(x, NxBattle.NOWHERE).is_empty()).is_true()
	assert_str(BattleTerms.category_icon(&"others/push")).is_not_equal(BattleTerms.category_icon(&"others/pull"))
