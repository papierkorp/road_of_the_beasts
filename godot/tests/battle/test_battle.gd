extends GdUnitTestSuite
## The rules of the battle (docs/battle/battle.md): Statues, Copies, announced attacks, the row a push moves, the tamer.


func _monster(name: String, tempo: int, skills: Array, copies := 2, at_start := 1, rounds := 2) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 3
	u.max_ap = 3
	u.tempo = tempo
	u.copies = copies
	u.copies_start = at_start
	u.copy_rounds = rounds
	for s: StringName in skills:
		u.skills.append(NxContent.card(s))
	return u


## One monster a side on an empty board of 7 × 7, set by hand for the cases: the Statues at (3, 6) and (3, 0),
## units 0 and 1; the Copies of A beside its Statue, north first, then those of B. A Copy has 3 HP.
func _battle(a: NxUnit, b: NxUnit) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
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
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 5))           # north of its Statue first
	assert_that(x.units[3].pos).is_equal(Vector2i(2, 6))           # then west
	assert_int(x.units[2].max_hp).is_equal(3)                      # the HP of its monster
	assert_bool(x.active().copy_of == 0).is_true()                 # Copies have the turns, Statues none
	assert_int(x.queue.size()).is_equal(3)


func test_a_monster_starts_with_its_own_skill_alone_and_that_is_an_announced_attack() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var u := NxBuild.monster({species = id, nodes = [], carried = []}, 1)
		assert_array(u.skills.map(func(c: Dictionary) -> StringName: return c.id)).is_equal([sp.signature])
		assert_bool(u.skills[0].kind in [&"surge", &"leap"]).is_true()
		var attack: StringName = NxContent.tree(sp.element).skills[0]      # the attack of its Element is learned with a rise
		assert_bool(NxBuild.open_nodes(sp, [], &"", 1).any(func(n: Dictionary) -> bool: return n.effect == "learn" and StringName(n.target) == attack)).is_true()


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
	assert_int(x.units[1].hp).is_equal(1)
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


func test_the_side_whose_last_statue_falls_has_lost_whatever_copies_stand() -> void:
	var x := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	x.units[2].pos = Vector2i(3, 1)
	x.units[3].pos = Vector2i(6, 3)
	x.use_skill(1, 0)                                              # Rend at the Statue of B
	x.end_turn()
	assert_bool(x.over).is_true()
	assert_int(x.winner).is_equal(0)
	assert_bool(x.units[3].alive).is_true()


func test_a_statue_stands_the_hits_its_monster_gives_it_and_an_attack_hits_its_own_side_too() -> void:
	var a := _monster("A", 3, [&"ram", &"rend"])
	a.statue_hits = 2
	var x := _battle(a, _monster("B", 1, [&"ram", &"rend"]))
	x.units[2].pos = Vector2i(3, 5)
	x.use_skill(1, 2)                                              # Rend south, at its own Statue
	x.end_turn()
	assert_int(x.units[0].hp).is_equal(1)
	assert_bool(x.over).is_false()


func test_a_push_moves_the_whole_row_until_the_edge_a_block_or_a_statue() -> void:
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


func test_shapes_stand_on_four_ladders_and_a_diagonal_is_struck_and_not_moved() -> void:
	for shape: StringName in NxContent.SHAPE_LADDERS[4][1]:        # a special shape is no step of a ladder
		assert_bool(NxContent.SHAPE_NEXT.has(shape) or NxContent.SHAPE_NEXT.values().has(shape)).is_false()
	assert_int(NxContent.SHAPE_TITLES.size()).is_equal(16)         # twelve shapes on ladders and four special ones
	for ladder: Array in NxContent.SHAPE_LADDERS.slice(0, 4):
		var steps: Array = ladder[1]
		for k in range(1, steps.size()):
			assert_that(NxContent.SHAPE_NEXT[steps[k - 1]]).is_equal(steps[k])
			for c: Vector2i in NxContent.SHAPES[steps[k - 1]]:     # every step holds the one before
				assert_bool(NxContent.SHAPES[steps[k]].has(c)).is_true()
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


func test_the_element_raises_what_a_monster_gives_its_statue_and_a_path_node_costs_more_than_one_rise() -> void:
	var sp := NxContent.species(&"stoneward")                      # Earth: hits and a third Copy
	var plain := NxBuild.unit(sp, [], &"", &"", 4)
	assert_array([plain.copies, plain.copies_start, plain.copy_rounds, plain.statue_hits]).is_equal([2, 1, 2, 1])
	var grown := NxBuild.unit(sp, ["st_copies", "st_hits", "st_hits2"], &"", &"", 4)
	assert_array([grown.copies, grown.copies_start, grown.copy_rounds, grown.statue_hits]).is_equal([3, 1, 2, 3])
	assert_int(NxBuild.spent(sp, ["st_copies", "st_hits", "st_hits2"])).is_equal(5)      # Third Copy 2, Firm Stone 3, the mastery none
	assert_int(NxBuild.spent(sp, ["st_copies", "st_start"])).is_equal(5)                 # Vanguard keeps its price
	var kin_mastery: Dictionary = NxContent.nodes(sp).filter(func(n: Dictionary) -> bool: return n.get("group", "") == "mastery" or (n.get("mastery", false) and String(n.id).begins_with("mastery")))[0]
	assert_int(NxBuild.price(kin_mastery)).is_equal(0)                                   # a mastery costs no rise
	var fire := NxContent.species(&"emberfang")                    # Fire: more Copies, the next sooner
	assert_bool(NxBuild.open_nodes(fire, [], &"", 1).any(func(n: Dictionary) -> bool: return String(n.id).begins_with("st_"))).is_false()
	var quick := NxBuild.unit(fire, ["st_copies", "st_start", "st_rounds"], &"", &"", 4)
	assert_array([quick.copies, quick.copies_start, quick.copy_rounds, quick.statue_hits]).is_equal([3, 2, 1, 1])
	assert_int(NxBattle.copy_hp(NxBuild.unit(fire, ["st_rounds", "st_hale"], &"", &"", 4))).is_equal(NxBattle.copy_hp(NxBuild.unit(fire, [], &"", &"", 4)) + 2)      # Hale Call
	var all := NxContent.nodes(fire).map(func(n: Dictionary) -> String: return n.id)
	assert_bool(all.has("st_hits") or all.has("st_moves")).is_false()           # two of the four paths, no more
	var open := NxBuild.open_nodes(sp, ["st_copies", "st_hits"], &"", 4).map(func(n: Dictionary) -> String: return n.id)
	assert_bool(open.has("st_start") and open.has("st_hits2")).is_true()        # both paths walked: a mastery of two
	open = NxBuild.open_nodes(sp, ["st_copies", "st_hits", "st_hits2"], &"", 4).map(func(n: Dictionary) -> String: return n.id)
	assert_bool(open.has("st_start")).is_false()                                # one mastery for a Statue
	open = NxBuild.open_nodes(sp, ["st_copies"], &"", 4).map(func(n: Dictionary) -> String: return n.id)
	assert_bool(open.has("st_hits2")).is_false()                                # a mastery ends its path
	for el in NxContent.element_ids():                                          # every path starts below Immortal
		assert_int(NxContent.tree_nodes(el).filter(func(n: Dictionary) -> bool: return n.get("group", "") == "statue_mastery").size()).is_equal(2)
	open = NxBuild.open_nodes(fire, ["own_mastery_1"], &"", 4).map(func(n: Dictionary) -> String: return n.id)
	assert_bool(open.has("own_mastery_2")).is_false()                           # of its two own masteries a monster takes one
	assert_bool(NxBuild.open_nodes(fire, [], &"", 4).any(func(n: Dictionary) -> bool: return n.id == "own_mastery_2")).is_true()
	var rng := RandomNumberGenerator.new()
	for seed_no in 20:                                                          # rises spent at random never go over
		rng.seed = seed_no
		for id in NxContent.species_ids():
			var one := NxContent.species(id)
			assert_int(NxBuild.spent(one, NxBuild.random_nodes(one, 9, rng, &"", 4))).is_less_equal(9)


func test_a_plinth_moves_for_its_own_side_alone_and_a_striding_one_goes_all_the_way() -> void:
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
	m.statue_strides = true
	x._carried.clear()
	own.pos = Vector2i(3, 3)
	x._apply(own, own.skills[0], 0)                                # striding: as far as Shove pushes
	assert_that(st.pos).is_equal(Vector2i(3, 0))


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
	x._apply_skill(a, a.skills[3], 0)                              # Searing Roar: 1 AP more in its next turn
	assert_int(a.boost).is_equal(before + 1)


func test_every_branch_ends_in_a_choice_and_a_kin_and_an_element_teach_three_skills() -> void:
	for id in NxContent.kin_ids() + NxContent.element_ids():
		assert_int(NxContent.tree(id).skills.size()).is_equal(3)
	for id in NxContent.natures():
		assert_int(NxContent.tree(id).nodes.filter(func(n: Dictionary) -> bool: return n.get("group", "") == "stat_mastery").size()).is_equal(3)
	var sp := NxContent.species(&"emberfang")
	var plain := NxBuild.unit(sp, [], &"nature_striker", &"", 4)
	var keen := NxBuild.unit(sp, ["striker_killer"], &"nature_striker", &"", 4)      # Killer Instinct: both kinds of damage
	assert_int(int(keen.skills[0].damage)).is_equal(int(plain.skills[0].damage) + 1)
	var open := NxBuild.open_nodes(sp, ["striker_killer"], &"nature_striker", 4).map(func(n: Dictionary) -> String: return n.id)
	assert_bool(open.has("striker_drive") or open.has("striker_raptor")).is_false()      # one of three
	for id in NxContent.species_ids():                             # its own mastery: one of two
		assert_int(NxContent.nodes(NxContent.species(id)).filter(func(n: Dictionary) -> bool: return String(n.id).begins_with("own_mastery_")).size()).is_equal(2)
	var brood := NxBuild.unit(NxContent.species(&"hivemite"), ["own_mastery_2"], &"", &"", 4)      # an own mastery may raise the Statue
	assert_int(brood.copies).is_equal(3)
	assert_int(NxBuild.spent(NxContent.species(&"hivemite"), ["own_mastery_2"])).is_equal(2)      # and then costs as a Statue node does
	assert_int(NxBuild.spent(NxContent.species(&"brinemaw"), ["own_mastery_2"])).is_equal(3)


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
	foe.traits.append(&"braced")                                   # its announced attack waits: 1 less
	x._damage(foe, 2, "test", &"skill")
	assert_int(foe.hp).is_equal(2)
	foe.pending = {}
	x._damage(foe, 1, "test", &"skill")
	assert_int(foe.hp).is_equal(1)
	a.traits.append(&"thorned")                                    # Snare takes the second and third square ahead
	foe2.pos = Vector2i(3, 0)
	x.units[1].pos = Vector2i(0, 0)
	x.use_skill(0, 0)
	assert_int(foe2.held).is_equal(1)
	assert_int(foe2.hp).is_equal(2)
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
	for id in NxContent.species_ids():                             # every Element gives its Statue something, at Foundation
		var sp := NxContent.species(id)
		assert_bool(NxBuild.open_nodes(sp, [], &"", 2).any(func(n: Dictionary) -> bool: return n.id == "elem_statue")).is_true()
		assert_bool(NxBuild.open_nodes(sp, [], &"", 1).any(func(n: Dictionary) -> bool: return n.id == "elem_statue")).is_false()
	var m := _monster("B", 1, [&"ram", &"rend"], 3, 1)
	m.statue_hits = 3
	m.traits.assign([&"kindle", &"lastcall", &"splinter", &"retaliation"])
	var x := _battle(_monster("A", 3, [&"rend", &"ram"]), m)
	var a := x.units[2]
	var st := x.units[1]
	var guard := x.units[3]
	a.pos = Vector2i(3, 1)
	x.use_skill(0, 0)                                              # A announces Rend on the Statue
	assert_int(st.hp).is_equal(3)                                  # nothing has hit it yet
	assert_int(guard.boost + guard.ap).is_equal(guard.max_ap + 1)  # Kindle: its Copy has 1 AP more in its next turn
	assert_int(x.copies_of(st)).is_equal(2)                        # Last Call: a Copy comes at once
	assert_bool(x.queue.has(x.units[-1].index)).is_true()          # and has its turn this round
	assert_that(a.pos).is_equal(Vector2i(3, 2))                    # Splinter: what stands beside is pushed away
	assert_int(a.hp).is_equal(2)                                   # Retaliation: 1 damage to the Copy that announced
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


func test_an_attack_with_two_hits_takes_two_from_a_statue_and_a_bodyguard_takes_them_all() -> void:
	assert_int(NxContent.card(&"maw").hits).is_equal(2)
	var m := _monster("B", 1, [&"ram", &"rend"])
	m.statue_hits = 3
	var x := _battle(_monster("A", 3, [&"maw", &"bite"]), m)
	var a := x.units[2]
	var st := x.units[1]
	x.units[3].pos = Vector2i(6, 6)
	a.pos = Vector2i(3, 1)
	x._announced = true
	x._strike(a, a.skills[0], 0)                                   # Maw north: the Statue at (3, 0)
	assert_int(st.hp).is_equal(1)
	m.traits.append(&"bodyguard")
	x.units[3].pos = Vector2i(4, 0)
	x._strike(a, a.skills[0], 0)                                   # the Copy beside it falls for both hits
	assert_bool(x.units[3].alive).is_false()
	assert_int(st.hp).is_equal(1)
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


func test_statues_are_set_in_the_order_of_tempo_and_a_copy_comes_beside_in_a_fixed_order_or_not_at_all() -> void:
	NxBattle.SIZE = 7
	var a: Array[NxUnit] = [_monster("Slow", 2, [&"ram", &"rend"]), _monster("Fast", 6, [&"ram", &"rend"])]
	var b: Array[NxUnit] = [_monster("Mid", 4, [&"ram", &"rend"], 3, 1, 1)]
	var x := NxBattle.create(a, b, 5)
	assert_array(x.placing.map(func(p: Dictionary) -> String: return p.mould.name)).is_equal(["Slow", "Mid", "Fast"])
	assert_int(Array(x.terrain).count(NxBattle.BLOCK)).is_equal(NxBattle.BLOCKS)
	x.terrain.fill(NxBattle.PLAIN)
	assert_bool(x.place_squares().has(Vector2i(0, 0))).is_true()   # the edge may take a Statue
	assert_bool(x.on_edge(NxAi.place(x))).is_false()               # the AI keeps off it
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


func test_a_tie_in_tempo_goes_to_side_one_and_first_move_of_side_two_turns_it() -> void:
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
	assert_int(y.units[1].hp).is_equal(1)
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
	assert_int(z.units[1].hp).is_equal(1)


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


func test_a_nudge_moves_an_own_plinth_statue_in_its_row_and_never_an_enemy_one() -> void:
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
	assert_that(own.pos).is_equal(Vector2i(3, 4))                  # its own Plinth Statue goes with the row
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 3))
	x.tamers[0].used.clear()
	x.tamers[0].spent = 0
	x.units[3].pos = Vector2i(2, 0)
	assert_bool(x.use_tamer(0, Vector2i(2, 0), Vector2i(3, 0))).is_true()
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 0))           # the enemy's stands
	assert_that(x.units[3].pos).is_equal(Vector2i(2, 0))


func test_the_ai_plays_battles_with_tamers_to_their_end() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var ids := NxContent.species_ids()
	for rank: int in [0, 13]:
		for size: int in [1, 3]:
			NxBattle.SIZE = NxBattle.board_size(size)
			var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
			for side in 2:
				for i in size:
					teams[side].append(NxBuild.monster(NxBuild.random_monster(NxContent.species(ids[rng.randi_range(0, ids.size() - 1)]), rank, rng), NxBuild.tamer_stage(rank)))
			var x := NxBattle.create(teams[0], teams[1], rng.randi())
			for side in 2:
				x.tamers[side] = NxBuild.random_tamer(rank, rng)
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
	x._damage(foe, foe.hp, "test", &"skill")
	assert_bool(x.caught.size() == 1 and not x.units[1].alive).is_true()
	x._check_over()
	assert_int(x.winner).is_equal(0)

	var y := _battle(_monster("A", 3, [&"ram", &"rend"]), _monster("B", 1, [&"ram", &"rend"]))
	y.wild = true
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
