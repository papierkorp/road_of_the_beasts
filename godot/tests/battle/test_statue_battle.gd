extends GdUnitTestSuite
## The statue battle, a test of other rules (godot/README.md): Statues, Copies, and announced attacks as the only
## thing that hits.


func _monster(name: String, tempo: int, skills: Array, copies := 2, at_start := 1, rounds := 2) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 9
	u.max_ap = 3
	u.tempo = tempo
	u.aura = &"mire"
	u.copies = copies
	u.copies_start = at_start
	u.copy_rounds = rounds
	for s: StringName in skills:
		u.skills.append(NxContent.card(s))
	return u


## One monster a side on an empty board of 7 × 7, set by hand for the cases: the Statues at (3, 6) and (3, 0),
## units 0 and 1; the Copies of A beside its Statue, north first, then those of B.
func _battle(a: NxUnit, b: NxUnit, hp: StringName = &"") -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.statues = true
	x.edge_falls = true
	x.copy_hp = hp
	x.terrain.resize(49)
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	for st: NxUnit in [x.units[0], x.units[1]]:
		for k in st.mould.copies_start:
			x._call_copy(st)
	x.start()
	x.events.clear()
	return x


func test_every_monster_has_a_statue_and_its_copies_at_the_start() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"], 3, 2), _monster("B", 1, [&"ram", &"rend"]))
	assert_bool(x.units[0].statue and x.units[1].statue).is_true()
	assert_that(x.units[0].pos).is_equal(Vector2i(3, 6))
	assert_int(x.copies_of(x.units[0])).is_equal(2)
	assert_int(x.copies_of(x.units[1])).is_equal(1)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 5))           # the nearest free square, toward the other side
	assert_int(x.units[2].hp).is_equal(1)
	assert_bool(x.active().copy_of == 0).is_true()                 # Copies have the turns, Statues none
	assert_int(x.queue.size()).is_equal(3)


func test_a_monster_without_an_announced_attack_takes_one_and_dead_skills_are_left_out() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"thornseed"]), _monster("B", 1, [&"rend"]))
	var kinds := x.units[2].skills.map(func(c: Dictionary) -> StringName: return c.kind)
	assert_bool(kinds.has(&"surge")).is_true()
	assert_bool(kinds.has(&"terrain")).is_false()


func test_a_strike_and_a_collision_do_not_hurt_and_a_statue_is_not_moved() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	var a := x.units[2]
	var foe := x.units[3]
	a.pos = Vector2i(2, 1)
	foe.pos = Vector2i(2, 0)
	x.use_skill(0, 0)                                              # Ram north: 1 damage, a push against the edge
	assert_bool(foe.alive).is_true()
	assert_int(foe.hp).is_equal(1)
	a.pos = Vector2i(3, 1)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)                                              # Ram at the Statue
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 0))
	assert_bool(x.units[1].alive).is_true()


func test_an_announced_attack_fells_a_copy_and_a_new_one_comes_after_its_rounds() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"], 1), _monster("B", 1, [&"ram", &"rend"], 1, 1, 2))
	var a := x.units[2]
	var foe := x.units[3]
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


func test_the_side_whose_last_statue_falls_has_lost_whatever_copies_stand() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	var a := x.units[2]
	a.pos = Vector2i(3, 1)
	x.units[3].pos = Vector2i(6, 3)
	x.use_skill(1, 0)                                              # Rend at the Statue of B
	x.end_turn()
	assert_bool(x.over).is_true()
	assert_int(x.winner).is_equal(0)
	assert_bool(x.units[3].alive).is_true()


func test_a_statue_stands_the_hits_its_monster_gives_it_and_can_be_pushed_when_it_says_so() -> void:
	var b := _monster("B", 1, [&"ram", &"rend"])
	b.statue_hits = 2
	b.statue_moves = true
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), b)
	var a := x.units[2]
	a.pos = Vector2i(3, 2)
	x.units[3].pos = Vector2i(6, 3)
	x.units[1].pos = Vector2i(3, 1)
	x.use_skill(0, 0)                                              # Ram moves the Statue
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 0))
	a.pos = Vector2i(3, 1)
	a.ap = 3
	x.use_skill(1, 0)
	x.end_turn()
	assert_bool(x.over).is_false()
	assert_int(x.units[1].hp).is_equal(1)


func test_a_statue_that_can_be_pushed_moves_one_square_and_a_current_carries_it_on() -> void:
	var b := _monster("B", 1, [&"ram", &"rend"])
	b.statue_moves = true
	var x := _battle(_monster("A", 3, [&"shove", &"rend"]), b)
	x.units[3].pos = Vector2i(6, 3)
	x.units[1].pos = Vector2i(3, 3)
	x.units[2].pos = Vector2i(3, 4)
	x.use_skill(0, 0)                                              # Shove pushes 2: a Statue goes 1
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 2))
	x.terrain[1 * 7 + 3] = NxBattle.CURRENT_E
	x.units[2].pos = Vector2i(3, 3)
	x.units[2].used.clear()
	x.units[2].ap = 3
	x.use_skill(0, 0)                                              # onto a Current east
	assert_that(x.units[1].pos).is_equal(Vector2i(4, 1))


func test_a_push_moves_the_whole_row_until_the_edge_a_block_or_a_statue_that_stands() -> void:
	var b := _monster("B", 1, [&"ram", &"rend"], 2, 2)
	var x := _battle(_monster("A", 3, [&"shove", &"rend"]), b)
	var a := x.units[2]
	var b1 := x.units[3]
	var b2 := x.units[4]
	a.pos = Vector2i(0, 5)
	b1.pos = Vector2i(0, 4)
	b2.pos = Vector2i(0, 3)
	x.use_skill(0, 0)                                              # Shove pushes 2: both go 2
	assert_that(b1.pos).is_equal(Vector2i(0, 2))
	assert_that(b2.pos).is_equal(Vector2i(0, 1))
	assert_bool(b1.alive and b2.alive).is_true()
	a.pos = Vector2i(0, 3)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)                                              # one square, then the edge holds the row
	assert_that(b1.pos).is_equal(Vector2i(0, 1))
	assert_that(b2.pos).is_equal(Vector2i(0, 0))
	a.pos = Vector2i(3, 2)                                         # a Copy before the Statue of B at (3, 0), which stands
	b1.pos = Vector2i(3, 1)
	a.used.clear()
	a.ap = 3
	x.use_skill(0, 0)
	assert_that(b1.pos).is_equal(Vector2i(3, 1))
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


func test_a_row_moves_a_statue_that_can_be_pushed_one_square_and_a_pull_moves_no_row() -> void:
	var b := _monster("B", 1, [&"ram", &"rend"])
	b.statue_moves = true
	var x := _battle(_monster("A", 3, [&"shove", &"hook"]), b)
	var a := x.units[2]
	var b1 := x.units[3]
	var st := x.units[1]
	a.pos = Vector2i(3, 5)
	b1.pos = Vector2i(3, 4)
	st.pos = Vector2i(3, 3)
	x.use_skill(0, 0)                                              # Shove pushes 2: the Statue is heavy and goes 1
	assert_that(st.pos).is_equal(Vector2i(3, 2))
	assert_that(b1.pos).is_equal(Vector2i(3, 3))
	a.pos = Vector2i(6, 6)                                         # Hook pulls the Statue at (6, 4); the Copy at (6, 5) is between
	st.pos = Vector2i(6, 4)
	b1.pos = Vector2i(6, 5)
	x.use_skill(1, 0)
	assert_that(st.pos).is_equal(Vector2i(6, 4))
	assert_that(b1.pos).is_equal(Vector2i(6, 5))


func test_statues_are_set_in_the_order_of_tempo_and_a_copy_comes_beside_in_a_fixed_order_or_not_at_all() -> void:
	NxBattle.SIZE = 7
	var a: Array[NxUnit] = [_monster("Slow", 2, [&"ram", &"rend"]), _monster("Fast", 6, [&"ram", &"rend"])]
	var b: Array[NxUnit] = [_monster("Mid", 4, [&"ram", &"rend"], 3, 1, 1)]
	var x := NxBattle.create_statues(a, b, 5)
	assert_array(x.placing.map(func(p: Dictionary) -> String: return p.mould.name)).is_equal(["Slow", "Mid", "Fast"])
	assert_int(Array(x.terrain).count(NxBattle.BLOCK)).is_equal(NxBattle.STATUE_BLOCKS)
	assert_bool(x.place(Vector2i(0, 0))).is_false()               # not on the outermost ring
	x.terrain.fill(NxBattle.PLAIN)
	x.terrain[2 * 7 + 3] = NxBattle.BLOCK                          # north of (3, 3)
	x.place(Vector2i(5, 5))
	x.place(Vector2i(3, 3))
	x.place(Vector2i(1, 1))
	assert_bool(x.placing.is_empty()).is_true()
	var mid := x.units[1]
	assert_that(x.units.filter(func(u: NxUnit) -> bool: return u.copy_of == mid.index)[0].pos).is_equal(Vector2i(2, 3))      # north is a Block: west
	assert_that(x.units.filter(func(u: NxUnit) -> bool: return u.copy_of == 2)[0].pos).is_equal(Vector2i(1, 0))
	x.terrain[4 * 7 + 3] = NxBattle.BLOCK                          # south and east shut too
	x.terrain[3 * 7 + 4] = NxBattle.BLOCK
	x.start()
	assert_int(mid.next_copy).is_equal(2)
	while x.round_no < 3:
		x.end_turn()
	assert_int(x.copies_of(mid)).is_equal(1)                       # no square beside it: none comes
	assert_int(mid.next_copy).is_equal(2)                          # it stays due


func test_copies_with_hp_take_damage_from_skills_and_a_statue_still_takes_hits() -> void:
	var b := _monster("B", 1, [&"ram", &"rend"])
	b.statue_hits = 2
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), b, &"small")
	var a := x.units[2]
	var foe := x.units[3]
	assert_int(foe.max_hp).is_equal(3)                             # a third of 9
	a.pos = Vector2i(2, 2)
	foe.pos = Vector2i(2, 1)
	x.use_skill(0, 0)                                              # Ram: 1 damage at once, pushed against the edge row
	assert_int(foe.hp).is_equal(2)
	assert_that(foe.pos).is_equal(Vector2i(2, 0))
	a.pos = Vector2i(3, 1)                                         # Rend (7, halved to 4) at the Statue: a hit, no more
	a.ap = 3
	x.use_skill(1, 0)
	x.end_turn()
	assert_int(x.units[1].hp).is_equal(1)
	a.pos = Vector2i(2, 1)                                         # and at the Copy: it falls
	x.use_skill(1, 0)
	x.end_turn()
	assert_bool(foe.alive).is_false()
	var y := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]), &"cards")
	assert_int(y.units[3].max_hp).is_equal(9)
	y.units[2].pos = Vector2i(2, 2)
	y.units[3].pos = Vector2i(2, 1)
	y.use_skill(1, 0)
	y.end_turn()
	assert_int(y.units[3].hp).is_equal(2)                          # Rend deals its 7


func test_the_ai_plays_statue_battles_to_their_end() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var ids := NxContent.species_ids()
	for hp: StringName in NxBattle.COPY_HP_NAMES:
		for size: int in [1, 3]:
			NxBattle.SIZE = NxBattle.board_size(size)
			var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
			for side in 2:
				for i in size:
					teams[side].append(NxBuild.monster(NxBuild.random_monster(NxContent.species(ids[rng.randi_range(0, ids.size() - 1)]), 2, rng), 1))
			var x := NxBattle.create_statues(teams[0], teams[1], rng.randi(), hp)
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
