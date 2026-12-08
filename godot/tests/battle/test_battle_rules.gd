extends GdUnitTestSuite
## The rules of the battle (docs/battle.md), each on a small board built by hand.


func _unit(name: String, hp: int, tempo: int, skills: Array = [], aura: StringName = &"mire") -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = hp
	u.max_ap = 3
	u.tempo = tempo
	u.aura = aura
	for s: StringName in skills:
		u.skills.append(NxContent.card(s))
	return u


## A battle on an empty board: side 0 first in `a`, side 1 in `b`; `at` gives every monster its square.
func _battle(a: Array[NxUnit], b: Array[NxUnit], at: Array[Vector2i]) -> NxBattle:
	var x := NxBattle.create(a, b, 1, false)
	x.terrain.fill(NxBattle.PLAIN)
	for i in x.units.size():
		x.units[i].pos = at[i]
		x.units[i].pace = 0                    # steps cost AP here; the case of Tempo sets it
	x.start()
	x.events.clear()
	return x


func test_the_content_is_sound() -> void:
	assert_array(NxContent.problems()).is_empty()
	assert_int(NxContent.species_ids().size()).is_greater_equal(6)


func test_the_faster_monster_acts_first_and_a_tie_goes_to_side_one_in_round_one() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 3), _unit("C", 5, 4)], [Vector2i(0, 6), Vector2i(0, 0), Vector2i(6, 0)])
	assert_array(x.queue).is_equal([2, 0, 1])


func test_a_step_costs_one_ap_and_a_block_blocks() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 3), Vector2i(0, 0)])
	x.terrain[3 * 7 + 4] = NxBattle.BLOCK
	assert_bool(x.can_step(1)).is_false()
	assert_bool(x.step(0)).is_true()
	assert_int(x.active().ap).is_equal(2)
	assert_that(x.active().pos).is_equal(Vector2i(3, 2))


func test_a_strike_damages_and_pushes_at_once() -> void:
	var x := _battle([_unit("A", 5, 3, [&"ram"])], [_unit("B", 5, 1)], [Vector2i(3, 3), Vector2i(3, 2)])
	x.use_skill(0, 0)
	assert_int(x.units[1].hp).is_equal(4)
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 1))


func test_a_push_against_the_edge_is_a_collision() -> void:
	var x := _battle([_unit("A", 5, 3, [&"shove"])], [_unit("B", 5, 1)], [Vector2i(3, 2), Vector2i(3, 1)])
	x.use_skill(0, 0)                                  # Shove pushes 2: one square, then the edge
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 0))
	assert_int(x.units[1].hp).is_equal(4)


func test_a_push_into_a_monster_hurts_both() -> void:
	var x := _battle([_unit("A", 5, 3, [&"gust"])], [_unit("B", 5, 1), _unit("C", 5, 1)],
		[Vector2i(3, 4), Vector2i(3, 3), Vector2i(3, 1)])
	x.units[0].skills[0].shape = &"front"
	x.units[0].skills[0].push = 2
	x.use_skill(0, 0)
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 2))
	assert_int(x.units[1].hp).is_equal(4)
	assert_int(x.units[2].hp).is_equal(4)


func test_harm_ground_hurts_who_enters_walking_or_pushed() -> void:
	var x := _battle([_unit("A", 5, 3, [&"gust"])], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(3, 3)])
	x.terrain[2 * 7 + 3] = NxBattle.HARM
	x.terrain[4 * 7 + 4] = NxBattle.HARM
	x.use_skill(0, 0)
	assert_int(x.units[1].hp).is_equal(4)
	x.step(1)
	assert_int(x.units[0].hp).is_equal(4)


func test_an_announced_attack_ends_the_turn_and_acts_at_the_start_of_the_next_one() -> void:
	var x := _battle([_unit("A", 5, 3, [&"windblade"])], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(3, 2)])
	x.use_skill(0, 0)
	assert_int(x.active().index).is_equal(1)           # the turn is over
	assert_int(x.units[1].hp).is_equal(5)              # nothing has happened yet
	x.end_turn()                                       # B stays; round 2 begins with A
	assert_int(x.units[1].hp).is_equal(1)
	assert_bool(x.units[0].pending.is_empty()).is_true()
	assert_int(x.active().index).is_equal(0)
	assert_int(x.active().ap).is_equal(3)


func test_who_leaves_the_squares_is_not_hit() -> void:
	var x := _battle([_unit("A", 5, 3, [&"windblade"])], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(3, 2)])
	x.use_skill(0, 0)
	x.step(1)
	x.end_turn()
	assert_int(x.units[1].hp).is_equal(5)


func test_an_announced_attack_moves_with_its_monster() -> void:
	var a := _unit("A", 5, 3, [&"windblade"])
	var x := _battle([a], [_unit("B", 5, 1, [&"shove"]), _unit("C", 5, 1)], [Vector2i(3, 4), Vector2i(2, 4), Vector2i(5, 2)])
	x.use_skill(0, 0)                                  # A announces north: column 3
	x.use_skill(0, 1)                                  # B shoves A two squares east: the attack now takes column 5
	x.end_turn()
	x.end_turn()
	assert_that(a.pos).is_equal(Vector2i(5, 4))
	assert_int(x.units[2].hp).is_equal(1)


func test_an_announced_attack_lapses_when_its_monster_falls() -> void:
	var x := _battle([_unit("A", 1, 3, [&"windblade"])], [_unit("B", 5, 1, [&"ram"]), _unit("C", 5, 1)],
		[Vector2i(3, 4), Vector2i(3, 5), Vector2i(3, 2)])
	x.use_skill(0, 0)
	x.use_skill(0, 0)                                  # B strikes A down
	assert_bool(x.units[0].alive).is_false()
	assert_bool(x.over).is_true()                      # A was the whole side
	assert_int(x.units[2].hp).is_equal(5)


func test_an_announced_attack_hits_allies_too() -> void:
	var x := _battle([_unit("A", 5, 3, [&"windblade"]), _unit("D", 5, 1)], [_unit("B", 5, 2)],
		[Vector2i(3, 4), Vector2i(3, 3), Vector2i(0, 0)])
	x.use_skill(0, 0)
	x.end_turn()
	x.end_turn()
	assert_int(x.units[1].hp).is_equal(1)


func test_a_spring_heals_at_the_start_of_the_turn() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 3), Vector2i(0, 0)])
	x.terrain[3 * 7 + 3] = NxBattle.SPRING
	x.units[0].hp = 3
	x.end_turn()
	x.end_turn()
	assert_int(x.units[0].hp).is_equal(4)


func test_thorn_hide_hurts_an_enemy_that_enters_the_aura_once() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1, [], &"thorns")], [Vector2i(3, 5), Vector2i(3, 2)])
	x.step(0)
	assert_int(x.units[0].hp).is_equal(5)
	x.step(0)                                          # (3,3) is next to B
	assert_int(x.units[0].hp).is_equal(4)


func test_mire_makes_a_step_out_of_the_aura_cost_two() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1, [], &"mire")], [Vector2i(3, 3), Vector2i(3, 2)])
	assert_int(x.step_cost()).is_equal(2)
	x.step(2)
	assert_int(x.active().ap).is_equal(1)
	assert_int(x.step_cost()).is_equal(1)


func test_ward_takes_one_from_the_damage_of_an_ally_beside_it() -> void:
	var x := _battle([_unit("A", 5, 3, [&"ram"])], [_unit("B", 5, 1), _unit("W", 5, 1, [], &"ward")],
		[Vector2i(3, 4), Vector2i(3, 3), Vector2i(4, 3)])
	x.units[0].skills[0].push = 0
	x.units[0].skills[0].damage = 2
	x.use_skill(0, 0)
	assert_int(x.units[1].hp).is_equal(4)


func test_tailwind_gives_an_ally_one_ap() -> void:
	var x := _battle([_unit("A", 5, 3), _unit("G", 5, 1, [], &"gale")], [_unit("B", 5, 2)],
		[Vector2i(3, 4), Vector2i(3, 5), Vector2i(0, 0)])
	assert_int(x.units[0].ap).is_equal(4)


func test_dread_takes_one_from_the_damage_of_an_enemy_in_the_aura() -> void:
	var x := _battle([_unit("A", 5, 3, [&"ram"])], [_unit("B", 5, 1, [], &"dread")], [Vector2i(3, 4), Vector2i(3, 3)])
	x.use_skill(0, 0)
	assert_int(x.units[1].hp).is_equal(5)
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 2))


func test_nothing_makes_a_monster_stand_against_a_push_and_lifesap_heals_an_ally() -> void:
	var x := _battle([_unit("A", 5, 3, [&"gust"])], [_unit("B", 5, 1), _unit("R", 5, 1, [], &"lifesap")],
		[Vector2i(3, 5), Vector2i(3, 4), Vector2i(2, 4)])
	x.units[1].hp = 3
	x.units[2].hp = 3
	x.use_skill(0, 0)
	assert_that(x.units[1].pos).is_not_equal(Vector2i(3, 4))           # no aura holds it
	var y := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1), _unit("R", 5, 1, [], &"lifesap")],
		[Vector2i(3, 5), Vector2i(3, 2), Vector2i(2, 2)])
	y.units[1].hp = 3
	y.units[2].hp = 3
	y.end_turn()
	assert_int(y.units[1].hp).is_equal(4)                              # the ally in the aura
	y.end_turn()
	assert_int(y.units[2].hp).is_equal(3)                              # not its own monster


func test_ramming_adds_to_the_collision_and_stubborn_steps_back_for_nothing() -> void:
	var x := _battle([_unit("A", 9, 3, [&"ram"])], [_unit("B", 9, 1)], [Vector2i(3, 1), Vector2i(3, 0)])
	x.units[0].traits.append(&"ramming")
	var hp_before := x.units[1].hp
	x.use_skill(0, 0)
	var plain := _battle([_unit("A", 9, 3, [&"ram"])], [_unit("B", 9, 1)], [Vector2i(3, 1), Vector2i(3, 0)])
	plain.use_skill(0, 0)
	assert_int(hp_before - x.units[1].hp).is_equal(9 - plain.units[1].hp + 1)
	var y := _battle([_unit("A", 9, 3, [&"ram"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 4)])
	y.units[1].traits.append(&"stubborn")
	y.use_skill(0, 0)
	y.end_turn()
	assert_int(y.step_cost()).is_equal(0)
	assert_int(y.step_tempo()).is_equal(0)


func test_second_wind_fills_the_tempo_and_ends_the_turn() -> void:
	var x := _battle([_unit("A", 9, 3, [&"secondwind"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 1)])
	x.units[0].pace = 0
	x.use_skill(0, 0)
	assert_int(x.units[0].pace).is_equal(x.units[0].tempo)
	assert_that(x.active()).is_equal(x.units[1])


func test_a_rush_stops_at_a_monster_and_strikes_it() -> void:
	var x := _battle([_unit("A", 5, 3, [&"charge"])], [_unit("B", 5, 1)], [Vector2i(3, 5), Vector2i(3, 2)])
	x.use_skill(0, 0)
	assert_that(x.units[0].pos).is_equal(Vector2i(3, 3))
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 1))
	assert_int(x.units[1].hp).is_equal(4)


func test_a_pull_draws_a_monster_toward_the_user() -> void:
	var x := _battle([_unit("A", 5, 3, [&"hook"])], [_unit("B", 5, 1)], [Vector2i(3, 5), Vector2i(3, 2)])
	x.use_skill(0, 0)
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 3))


func test_thornseed_lays_harm_ground_on_plain_squares() -> void:
	var x := _battle([_unit("A", 5, 3, [&"thornseed"])], [_unit("B", 5, 1)], [Vector2i(3, 5), Vector2i(0, 0)])
	x.use_skill(0, 0)
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.HARM)
	assert_int(x.ground(Vector2i(2, 4))).is_equal(NxBattle.HARM)


func test_what_a_monster_lays_takes_the_look_of_its_element_and_a_block_keeps_it_when_moved() -> void:
	var a := _unit("A", 5, 3, [&"thornseed", &"wall"])
	a.species = &"emberfang"                           # Fire, on a board without an Element
	var x := _battle([a], [_unit("B", 5, 1)], [Vector2i(3, 5), Vector2i(0, 0)])
	x.terrain[x._at(Vector2i(6, 6))] = NxBattle.HARM
	x.use_skill(0, 0)
	assert_that(x.look(Vector2i(3, 4))).is_equal(&"elem_fire")
	assert_that(x.look(Vector2i(6, 6))).is_equal(&"")      # what the board holds takes the look of the board
	x.board_look = &"elem_water"                       # a board without an Element draws a look
	assert_that(x.look(Vector2i(6, 6))).is_equal(&"elem_water")
	assert_that(x.clone().look(Vector2i(6, 6))).is_equal(&"elem_water")
	x.board_look = &""
	assert_that(x.clone().look(Vector2i(3, 4))).is_equal(&"elem_fire")
	x.terrain[x._at(Vector2i(1, 1))] = NxBattle.BLOCK
	x.block_look[x._at(Vector2i(1, 1))] = &"elem_water"
	x._move_block(Vector2i(1, 1), Vector2i(1, 0))
	assert_that(x.look(Vector2i(2, 1))).is_equal(&"elem_water")
	assert_bool(x.block_look.has(x._at(Vector2i(1, 1)))).is_false()


func test_an_announced_rush_runs_at_the_start_of_the_next_turn() -> void:
	var x := _battle([_unit("A", 9, 3, [&"dive"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 2)])
	x.use_skill(0, 0)
	assert_int(x.active().index).is_equal(1)
	assert_that(x.units[0].pos).is_equal(Vector2i(3, 5))
	x.end_turn()
	assert_that(x.units[0].pos).is_equal(Vector2i(3, 3))
	assert_int(x.units[1].hp).is_equal(4)
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 1))


func test_armoured_takes_no_collision_damage_when_moved() -> void:
	var b := _unit("B", 5, 1)
	b.traits = [&"armoured"]
	var x := _battle([_unit("A", 5, 3, [&"gust"])], [b], [Vector2i(3, 1), Vector2i(3, 0)])
	x.use_skill(0, 0)
	assert_int(b.hp).is_equal(5)


func test_aloft_is_not_hurt_by_harm_ground() -> void:
	var a := _unit("A", 5, 3)
	a.traits = [&"aloft"]
	var x := _battle([a], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	x.terrain[3 * 7 + 3] = NxBattle.HARM
	x.step(0)
	assert_int(a.hp).is_equal(5)


func test_heavy_is_moved_one_square_at_most() -> void:
	var b := _unit("B", 5, 1)
	b.traits = [&"heavy"]
	var x := _battle([_unit("A", 5, 3, [&"shove"])], [b], [Vector2i(3, 5), Vector2i(3, 4)])
	x.use_skill(0, 0)
	assert_that(b.pos).is_equal(Vector2i(3, 3))


func test_barbed_hurts_what_is_pushed_into_it() -> void:
	var c := _unit("C", 5, 1)
	c.traits = [&"barbed"]
	var x := _battle([_unit("A", 5, 3, [&"gust"])], [_unit("B", 5, 1), c], [Vector2i(3, 5), Vector2i(3, 4), Vector2i(3, 3)])
	x.units[0].skills[0].shape = &"front"
	x.use_skill(0, 0)
	assert_int(x.units[1].hp).is_equal(3)
	assert_int(c.hp).is_equal(4)


func test_every_monster_has_a_skill_no_other_has() -> void:
	var owners := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		assert_bool(owners.has(sp.signature)).is_false()
		owners[sp.signature] = id
	for id in NxContent.kin_ids() + NxContent.element_ids():           # and no branch teaches it
		for n in NxContent.tree_nodes(id):
			assert_bool(n.effect == "learn" and owners.has(StringName(n.target))).is_false()


func test_a_current_carries_who_enters_it_one_square_on() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	x.terrain[3 * 7 + 3] = NxBattle.CURRENT_E
	x.step(0)
	assert_that(x.units[0].pos).is_equal(Vector2i(4, 3))


func test_a_current_carries_a_monster_once_per_action() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	x.terrain[3 * 7 + 3] = NxBattle.CURRENT_E
	x.terrain[3 * 7 + 4] = NxBattle.CURRENT_W          # would send it straight back
	x.step(0)
	assert_that(x.units[0].pos).is_equal(Vector2i(4, 3))


func test_a_blocked_current_is_a_collision_and_carries_again_at_the_start_of_the_turn() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(4, 3)])
	x.terrain[3 * 7 + 3] = NxBattle.CURRENT_E
	x.step(0)                                          # B stands in the way
	assert_that(x.units[0].pos).is_equal(Vector2i(3, 3))
	assert_int(x.units[0].hp).is_equal(4)
	assert_int(x.units[1].hp).is_equal(4)
	x.end_turn()
	x.step(0)                                          # B leaves
	x.end_turn()                                       # round 2: A is carried before it acts
	assert_that(x.units[0].pos).is_equal(Vector2i(4, 3))


func test_a_sprite_has_no_turn_hurts_who_enters_its_aura_and_fades_with_its_caller() -> void:
	var a := _unit("A", 5, 3, [&"brood"])
	var x := _battle([a], [_unit("B", 5, 1), _unit("C", 5, 1, [&"ram"])], [Vector2i(3, 4), Vector2i(3, 1), Vector2i(0, 0)])
	x.use_skill(0, 0)
	var sprite := x.unit_at(Vector2i(3, 3))
	assert_bool(sprite != null and sprite.sprite).is_true()
	assert_array(x.queue).has_size(3)
	x.end_turn()
	x.step(2)                                          # B walks to (3, 2), beside the Sprite
	assert_int(x.units[1].hp).is_equal(4)
	x._damage(a, 5, "test")                            # its caller falls
	assert_bool(sprite.alive).is_false()


func test_a_caller_has_any_number_of_sprites_and_each_fades_after_three_rounds() -> void:
	var a := _unit("A", 5, 3, [&"brood"])
	var x := _battle([a], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	x.use_skill(0, 0)                                  # round 1
	x.end_turn()
	x.end_turn()
	x.use_skill(0, 1)                                  # round 2: a second one beside the first
	assert_int(x.rounds_left(x.units[2])).is_equal(2)
	assert_int(x.rounds_left(x.units[3])).is_equal(3)
	assert_int(x.rounds_left(x.units[0])).is_equal(0)
	assert_int(x.units.filter(func(u: NxUnit) -> bool: return u.sprite and u.alive).size()).is_equal(2)
	for i in 4:
		x.end_turn()                                   # round 4 begins: the first has stood rounds 1 to 3
	var sprites := x.units.filter(func(u: NxUnit) -> bool: return u.sprite and u.alive)
	assert_array(sprites).has_size(1)
	assert_that(sprites[0].pos).is_equal(Vector2i(4, 4))
	x.end_turn()
	x.end_turn()                                       # round 5: the second too
	assert_array(x.units.filter(func(u: NxUnit) -> bool: return u.sprite and u.alive)).is_empty()


func test_a_sprite_called_beside_an_enemy_hurts_it() -> void:
	var x := _battle([_unit("A", 5, 3, [&"brood"])], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(3, 2)])
	x.use_skill(0, 0)                                  # the Sprite stands on (3, 3), beside B
	assert_int(x.units[1].hp).is_equal(4)


func test_a_thorn_hide_pushed_onto_a_monster_hurts_it_and_one_that_steps_there_does_not() -> void:
	var x := _battle([_unit("A", 5, 3, [&"ram"], &"thorns")], [_unit("B", 5, 1)], [Vector2i(3, 5), Vector2i(2, 2)])
	x._warden(Vector2i(3, 4))
	x.use_skill(0, 0)                                  # Ram pushes the Warden to (3, 3): not yet beside B
	assert_int(x.units[1].hp).is_equal(5)
	x.units[2].pos = Vector2i(2, 4)
	x.units[1].pos = Vector2i(2, 2)
	x._push(x.units[2], Vector2i(0, -1), 1)            # the Warden is moved to (2, 3), beside B
	assert_int(x.units[1].hp).is_equal(4)
	x.units[2].alive = false
	x.units[0].pos = Vector2i(2, 4)
	x.step(0)                                          # A, with a Thorn Hide of its own, walks to (2, 3)
	assert_int(x.units[1].hp).is_equal(4)
	x._push(x.units[0], Vector2i(1, 0), 1)             # moved away and back by others
	x._push(x.units[0], Vector2i(-1, 0), 1)
	assert_int(x.units[1].hp).is_equal(3)


func test_the_side_without_monsters_loses_though_a_sprite_stands() -> void:
	var a := _unit("A", 1, 3, [&"brood"])
	var x := _battle([a], [_unit("B", 5, 1, [&"spark"])], [Vector2i(3, 4), Vector2i(3, 6)])
	x.use_skill(0, 0)
	x.end_turn()
	x.use_skill(0, 0)                                  # Spark: the second square ahead
	assert_bool(x.over).is_true()
	assert_int(x.winner).is_equal(1)


func test_recall_marks_a_square_and_returns_to_it_once() -> void:
	var a := _unit("A", 5, 3, [&"recall"])
	var x := _battle([a], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	x.use_skill(0, 0)
	assert_that(a.marker).is_equal(Vector2i(3, 4))
	x.step(0)
	x.step(0)
	x.end_turn()
	x.end_turn()
	x.use_skill(0, 0)
	assert_that(a.pos).is_equal(Vector2i(3, 4))
	assert_that(a.marker).is_equal(Vector2i(-1, -1))


func test_recall_needs_a_free_square() -> void:
	var a := _unit("A", 5, 3, [&"recall"])
	var x := _battle([a], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(3, 6)])
	x.use_skill(0, 0)
	x.step(0)
	x.end_turn()
	x.step(0)
	x.step(0)                                          # B stands on the marker
	x.end_turn()
	assert_bool(x.can_use(0)).is_false()


func test_shift_changes_places() -> void:
	var x := _battle([_unit("A", 5, 3, [&"shift"])], [_unit("B", 5, 1)], [Vector2i(3, 5), Vector2i(3, 2)])
	x.use_skill(0, 0)
	assert_that(x.units[0].pos).is_equal(Vector2i(3, 2))
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 5))


func test_a_skill_lays_a_block_a_spring_or_a_current() -> void:
	var x := _battle([_unit("A", 5, 5, [&"wall", &"wellspring", &"riptide"])], [_unit("B", 5, 1)], [Vector2i(3, 5), Vector2i(0, 0)])
	x.units[0].ap = 5
	x.use_skill(0, 0)
	x.use_skill(1, 1)
	x.use_skill(2, 3)
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.BLOCK)
	assert_int(x.ground(Vector2i(4, 5))).is_equal(NxBattle.SPRING)
	assert_int(x.ground(Vector2i(2, 5))).is_equal(NxBattle.CURRENT_W)


func test_the_stat_branch_is_one_of_the_drawn_ones_and_changes_the_tree() -> void:
	var sp := NxContent.species(&"thornback")
	assert_int(NxContent.natures().size()).is_greater_equal(3)
	var a := NxContent.nodes(sp, &"nature_bulwark").map(func(n): return n.id)
	var c := NxContent.nodes(sp, &"nature_runner").map(func(n): return n.id)
	assert_bool(a.has("tough") and not c.has("tough")).is_true()
	assert_bool(c.has("quick") and not a.has("quick")).is_true()
	var ram: Dictionary = NxBuild.unit(sp, ["learn_ram", "fierce"], &"nature_striker").skills[1]
	assert_int(ram.damage).is_equal(NxContent.skill(&"ram").damage + 1)


func test_chill_frenzy_and_skitter() -> void:
	var s := _unit("S", 5, 3)
	s.traits = [&"skitter"]
	var x := _battle([s, _unit("F", 5, 2, [&"ram"], &"mire")], [_unit("B", 5, 1, [], &"chill")], [Vector2i(3, 4), Vector2i(0, 6), Vector2i(3, 3)])
	assert_int(s.ap).is_equal(2)                       # Chill
	assert_int(x.step_cost()).is_equal(0)              # Skitter
	x.step(1)
	assert_int(x.step_cost()).is_equal(1)
	var y := _battle([_unit("A", 5, 3, [&"ram"]), _unit("F", 5, 2, [], &"frenzy")], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(2, 4), Vector2i(3, 3)])
	y.use_skill(0, 0)
	assert_int(y.units[2].hp).is_equal(3)              # Ram 1, Frenzy 1


func _tamer(x: NxBattle, ids: Array, taken: Array = []) -> void:
	x.tamers[0] = NxBuild.tamer(taken, ids, true)


func test_a_tamer_skill_costs_no_ap_and_works_once_per_battle() -> void:
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	_tamer(x, [&"mend"])
	x.units[0].hp = 2
	assert_bool(x.use_tamer(1, Vector2i(3, 4))).is_true()
	assert_int(x.units[0].hp).is_equal(5)
	assert_int(x.units[0].ap).is_equal(3)
	assert_bool(x.can_tamer(1)).is_false()
	x.end_turn()
	x.end_turn()
	assert_bool(x.can_tamer(1)).is_false()


func test_an_upgrade_gives_a_tamer_skill_a_second_use() -> void:
	var x := _battle([_unit("A", 20, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	_tamer(x, [&"mend"], ["mend_twice", "mend_big"])
	x.units[0].hp = 2
	assert_bool(x.use_tamer(1, Vector2i(3, 4))).is_true()
	assert_int(x.units[0].hp).is_equal(8)
	assert_bool(x.use_tamer(1, Vector2i(3, 4))).is_true()
	assert_bool(x.can_tamer(1)).is_false()


func test_a_wild_monster_that_falls_on_seal_ground_is_caught() -> void:
	var x := _battle([_unit("A", 5, 3, [&"ram"])], [_unit("B", 1, 1), _unit("C", 5, 1)], [Vector2i(3, 4), Vector2i(3, 3), Vector2i(0, 0)])
	x.wild = true
	_tamer(x, [])
	x.use_tamer(0, Vector2i(3, 3))
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.SEAL)
	x.units[0].skills[0].push = 0
	x.use_skill(0, 0)
	assert_array(x.caught).is_equal([1])
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.PLAIN)


func test_seal_ground_lies_three_rounds_on_five_squares_and_longer_and_wider_by_the_tree() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	_tamer(x, [])
	x.use_tamer(0, Vector2i(3, 2))
	assert_int(x.ground(Vector2i(4, 2))).is_equal(NxBattle.SEAL)       # the square and the 4 around it
	assert_int(x.ground(Vector2i(4, 3))).is_equal(NxBattle.PLAIN)
	for k in 4:
		x.end_turn()                                   # into round 3
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.SEAL)
	for k in 2:
		x.end_turn()                                   # into round 4
	assert_int(x.round_no).is_equal(4)
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.PLAIN)
	var y := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	_tamer(y, [], ["seal_wide", "seal_long"])
	y.use_tamer(0, Vector2i(3, 2))
	assert_int(y.ground(Vector2i(4, 2))).is_equal(NxBattle.SEAL)
	assert_int(y.ground(Vector2i(4, 3))).is_equal(NxBattle.SEAL)
	for k in 6:
		y.end_turn()                                   # into round 4
	assert_int(y.ground(Vector2i(3, 2))).is_equal(NxBattle.SEAL)


func test_a_drawing_seal_pulls_and_a_walled_seal_raises_blocks_that_go_with_it() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(0, 6), Vector2i(3, 0)])
	_tamer(x, [], ["seal_pull", "seal_walls"])
	x.use_tamer(0, Vector2i(3, 2))
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 1))            # pulled 1 toward the centre
	assert_int(x.ground(Vector2i(3, 1))).is_equal(NxBattle.SEAL)    # it stands on the Seal Ground now
	assert_int(x.ground(Vector2i(2, 1))).is_equal(NxBattle.BLOCK)    # Blocks around the five squares
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.BLOCK)
	for k in 6:
		x.end_turn()                                   # into round 4
	assert_int(x.ground(Vector2i(2, 1))).is_equal(NxBattle.PLAIN)


func test_a_binding_seal_makes_an_enemy_pay_for_leaving() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(0, 6), Vector2i(3, 2)])
	_tamer(x, [], ["seal_bind"])
	x.use_tamer(0, Vector2i(3, 2))
	x.end_turn()
	assert_int(x.step_cost()).is_equal(2)


func test_a_nudge_moves_any_monster_and_a_hard_landing_hurts() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(3, 4), Vector2i(3, 1)])
	_tamer(x, [&"nudge"])
	x.terrain[2 * 7 + 3] = NxBattle.HARM
	assert_bool(x.use_tamer(1, Vector2i(3, 1), Vector2i(3, 2))).is_true()
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 2))
	assert_int(x.units[1].hp).is_equal(4)
	var y := _battle([_unit("A", 5, 3)], [_unit("B", 9, 1)], [Vector2i(3, 4), Vector2i(3, 1)])
	_tamer(y, [&"nudge"], ["nudge_far", "nudge_hard"])
	y.use_tamer(1, Vector2i(3, 1), Vector2i(3, 0))                  # 1 square, then the edge
	assert_that(y.units[1].pos).is_equal(Vector2i(3, 0))
	assert_int(y.units[1].hp).is_equal(6)


func test_now_and_break_change_an_announced_attack() -> void:
	var x := _battle([_unit("A", 5, 4, [&"windblade"]), _unit("D", 5, 3)], [_unit("B", 9, 2, [&"windblade"])], [Vector2i(3, 4), Vector2i(0, 6), Vector2i(3, 2)])
	_tamer(x, [&"now", &"break_off"], ["break_lash"])
	x.use_skill(0, 0)                                  # A announces; D is next
	assert_int(x.active().index).is_equal(1)
	x.use_tamer(1, Vector2i(3, 4))                     # Now!: it acts at once
	assert_int(x.units[2].hp).is_equal(5)
	assert_bool(x.units[0].pending.is_empty()).is_true()
	x.end_turn()
	x.use_skill(0, 2)                                  # B announces
	x.use_tamer(2, Vector2i(3, 2))                     # in A's turn of round 2: Break, with Backlash
	assert_bool(x.units[2].pending.is_empty()).is_true()
	assert_int(x.units[2].hp).is_equal(3)


func test_a_bolt_is_announced_and_strikes_at_the_next_turn_of_its_monster() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 9, 1)], [Vector2i(0, 6), Vector2i(3, 1)])
	_tamer(x, [&"bolt"], ["bolt_scorch"])
	x.use_tamer(1, Vector2i(3, 1))
	assert_int(x.units[1].hp).is_equal(9)
	x.end_turn()
	x.end_turn()                                       # round 2, A's turn begins
	assert_int(x.units[1].hp).is_equal(4)
	assert_int(x.ground(Vector2i(3, 1))).is_equal(NxBattle.HARM)
	assert_bool(x.bolts.is_empty()).is_true()


func test_again_gives_the_monster_another_turn_at_once() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 9, 1)], [Vector2i(0, 6), Vector2i(3, 1)])
	_tamer(x, [&"rally"], ["rally_again"])
	x.use_tamer(1, Vector2i(0, 6))
	assert_int(x.units[0].ap).is_equal(5)
	x.end_turn()
	assert_int(x.active().index).is_equal(0)
	assert_int(x.units[0].ap).is_equal(3)
	x.end_turn()
	assert_int(x.active().index).is_equal(1)


func test_a_block_hurts_who_stands_next_to_it_and_a_spring_heals_who_stands_on_it() -> void:
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 9, 1)], [Vector2i(0, 6), Vector2i(3, 1)])
	_tamer(x, [&"raise_rock", &"springwater"], ["rock_fall", "spring_gush"])
	x.units[0].hp = 2
	x.use_tamer(1, Vector2i(3, 2))
	assert_int(x.units[1].hp).is_equal(7)
	x.use_tamer(2, Vector2i(0, 6))
	assert_int(x.units[0].hp).is_equal(5)


func test_a_tamer_uses_only_so_many_skills_per_battle_and_the_seal_is_free() -> void:
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 9, 1)], [Vector2i(3, 4), Vector2i(3, 1)])
	x.tamers[0] = NxBuild.tamer([], [&"mend", &"nudge"], true, 0)   # Qi Gathering: one skill per battle
	x.units[0].hp = 2
	assert_bool(x.use_tamer(2, Vector2i(3, 1), Vector2i(3, 2))).is_true()
	assert_bool(x.can_tamer(1)).is_false()
	assert_bool(x.can_tamer(0)).is_true()


func test_guard_stops_damage_until_the_next_turn_of_its_monster() -> void:
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 9, 1, [&"ram"])], [Vector2i(3, 2), Vector2i(3, 1)])
	_tamer(x, [&"guard"])
	x.use_tamer(1, Vector2i(3, 2))
	x.end_turn()
	x.use_skill(0, 2)
	assert_int(x.units[0].hp).is_equal(9)
	x.end_turn()                                       # round 2: A's turn begins, the Guard ends
	assert_int(x.units[0].guard).is_equal(0)


func test_two_own_monsters_trade_places() -> void:
	var x := _battle([_unit("A", 9, 3), _unit("D", 9, 2)], [_unit("B", 9, 1)], [Vector2i(3, 4), Vector2i(0, 6), Vector2i(3, 1)])
	_tamer(x, [&"trade"])
	assert_bool(x.use_tamer(1, Vector2i(3, 4), Vector2i(3, 1))).is_false()      # not with an enemy
	assert_bool(x.use_tamer(1, Vector2i(3, 4), Vector2i(0, 6))).is_true()
	assert_that(x.units[0].pos).is_equal(Vector2i(0, 6))
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 4))


func test_a_thorn_field_lays_harm_ground_on_a_cross() -> void:
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 9, 1)], [Vector2i(0, 6), Vector2i(3, 1)])
	_tamer(x, [&"thorn_field"], ["thorn_bite"])
	x.use_tamer(1, Vector2i(3, 2))
	assert_int(x.ground(Vector2i(3, 1))).is_equal(NxBattle.HARM)
	assert_int(x.ground(Vector2i(2, 2))).is_equal(NxBattle.HARM)
	assert_int(x.units[1].hp).is_equal(8)


func test_stillness_makes_an_enemy_sit_out_its_next_turn() -> void:
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 9, 2), _unit("C", 9, 1)], [Vector2i(0, 6), Vector2i(3, 1), Vector2i(5, 1)])
	_tamer(x, [&"stillness"])
	x.use_tamer(1, Vector2i(3, 1))
	x.end_turn()
	assert_int(x.active().index).is_equal(2)           # B sat out, C acts
	x.end_turn()
	x.end_turn()
	assert_int(x.active().index).is_equal(1)           # round 2: B acts again


func test_second_wind_calls_the_last_fallen_back_with_one_hp_once() -> void:
	var x := _battle([_unit("A", 9, 3), _unit("D", 1, 2)], [_unit("B", 9, 5, [&"ram"])], [Vector2i(0, 6), Vector2i(3, 2), Vector2i(3, 1)])
	x.tamers[0] = NxBuild.tamer(["wind_ready"], [&"second_wind"], true)
	x.use_skill(0, 2)                                  # B fells D
	assert_bool(x.units[1].alive).is_false()
	x.end_turn()
	assert_int(x.active().index).is_equal(0)
	assert_bool(x.use_tamer(1, Vector2i(1, 6))).is_true()
	var back := x.units[3]
	assert_int(back.hp).is_equal(1)
	assert_that(back.pos).is_equal(Vector2i(1, 6))
	assert_bool(x.can_tamer(1)).is_false()             # used, and no monster left to call
	x.end_turn()
	assert_int(x.active().index).is_equal(3)           # Ready: it acts in this round, last


func test_a_firm_seal_catches_at_two_hp() -> void:
	var x := _battle([_unit("A", 9, 3, [&"ram"])], [_unit("B", 3, 1), _unit("C", 5, 1)], [Vector2i(3, 4), Vector2i(3, 3), Vector2i(0, 0)])
	x.wild = true
	_tamer(x, [], ["seal_firm"])
	x.use_tamer(0, Vector2i(3, 3))
	x.units[0].skills[0].push = 0
	x.use_skill(0, 0)                                  # Ram 1: 3 → 2
	assert_array(x.caught).is_equal([1])


func test_the_passives_of_the_tamer() -> void:
	var x := NxBattle.create([_unit("A", 9, 3)], [_unit("B", 9, 3), _unit("C", 9, 3)], 1, false)
	x.terrain.fill(NxBattle.PLAIN)
	x.tamers[1] = NxBuild.tamer(["p_first", "p_head", "p_bond"], [&"mend", &"nudge"], false, 0)
	x.start()
	assert_int(x.active().side).is_equal(1)            # First Move
	assert_int(x.active().ap).is_equal(4)              # Head Start
	x.use_tamer(1, x.units[0].pos, x.units[0].pos + Vector2i(0, -1))
	assert_int(x.tamer_actions(1)).is_equal(0)
	x._damage(x.units[2], 9, "test")
	assert_int(x.tamer_actions(1)).is_equal(1)         # Bond


func test_the_reserve_takes_the_place_and_the_turn_once() -> void:
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 9, 1)], [Vector2i(3, 4), Vector2i(3, 1)])
	x.tamers[0].reserve = _unit("R", 7, 2)
	assert_bool(x.use_reserve()).is_true()
	assert_bool(x.units[0].alive).is_false()
	assert_int(x.active().index).is_equal(2)
	assert_that(x.active().pos).is_equal(Vector2i(3, 4))
	assert_int(x.active().ap).is_equal(3)
	assert_bool(x.can_reserve()).is_false()
	assert_bool(x.over).is_false()


func test_a_quick_hand_acts_in_the_turn_of_an_enemy() -> void:
	var x := _battle([_unit("A", 9, 1)], [_unit("B", 9, 3)], [Vector2i(3, 4), Vector2i(3, 1)])
	_tamer(x, [&"mend", &"rally"])
	x.units[0].hp = 2
	assert_int(x.active().side).is_equal(1)
	x.quick = 0
	assert_bool(x.can_tamer(2)).is_false()             # Rally acts on the monster whose turn it is
	assert_bool(x.use_tamer(1, Vector2i(3, 4))).is_true()
	x.quick = -1
	assert_int(x.units[0].hp).is_equal(5)
	assert_bool(x.tamers[0].quick_used).is_true()


func test_a_stage_gives_a_skill_a_slot_and_a_tier_and_a_step_gives_a_point() -> void:
	assert_int(NxBuild.tamer_stage(0)).is_equal(1)
	assert_int(NxBuild.tamer_stage(4)).is_equal(2)
	assert_int(NxBuild.tamer_points(0)).is_equal(0)
	assert_int(NxBuild.tamer_points(3)).is_equal(3)
	assert_int(NxBuild.tamer_points(4)).is_equal(3)                 # the stage itself gives no point
	assert_int(NxBuild.tamer_points(15)).is_equal(12)
	assert_int(NxBuild.tamer_slots(8)).is_equal(2)
	assert_int(NxBuild.tamer_slots(8, ["p_slot"])).is_equal(3)
	assert_int(NxBuild.tamer_picks(8)).is_equal(5)
	assert_int(NxBuild.tamer_actions(8)).is_equal(2)
	var ids := NxBuild.open_tamer_nodes([], [&"mend"], 0).map(func(n): return n.id)
	assert_bool(ids.has("mend_big")).is_true()
	assert_bool(ids.has("mend_twice")).is_false()                   # tier 2
	assert_bool(ids.has("nudge_far")).is_false()                    # not learned
	assert_bool(ids.has("seal_firm")).is_false()                    # tier 3
	assert_int(NxBuild.tamer([], [&"mend"], false).skills.size()).is_equal(1)
	assert_int(NxContent.tamer_skill(&"bolt").tier).is_equal(4)     # a skill is learned from its stage on
	var rng := RandomNumberGenerator.new()
	for k in 10:
		for c: Dictionary in NxBuild.random_tamer(3, rng).skills:
			assert_int(NxContent.tamer_skill(c.id).tier).is_equal(1)


func test_the_battle_ends_when_a_side_has_no_monster_left() -> void:
	var x := _battle([_unit("A", 5, 3, [&"ram"])], [_unit("B", 1, 1)], [Vector2i(3, 4), Vector2i(3, 3)])
	x.use_skill(0, 0)
	assert_bool(x.over).is_true()
	assert_int(x.winner).is_equal(0)


func test_the_tree_changes_the_monster() -> void:
	var sp := NxContent.species(&"thornback")           # Scaled, Wood: it starts with Shell Spin, its own, alone
	var plain := NxBuild.unit(sp, [], &"nature_bulwark")
	assert_array(plain.skills.map(func(c): return c.id)).is_equal([&"shellspin"])
	var grown := NxBuild.unit(sp, ["tough", "shellspin_up1", "learn_charge", "aura_wide", "aura_strong", "kin_passive"], &"nature_bulwark")
	assert_int(grown.max_hp).is_equal(plain.max_hp + 2)
	assert_int(grown.skills.size()).is_equal(plain.skills.size() + 1)
	assert_int(grown.skills[0].damage).is_equal(plain.skills[0].damage + 1)
	assert_bool(grown.aura_wide and grown.aura_strong).is_true()
	assert_bool(grown.traits.has(&"armoured")).is_true()
	assert_int(NxContent.skill(&"shellspin").damage).is_equal(plain.skills[0].damage)      # the data stays as it is


func test_a_node_opens_only_after_the_node_it_needs() -> void:
	var sp := NxContent.species(&"thornback")
	var ids := NxBuild.open_nodes(sp, [], &"nature_bulwark").map(func(n): return n.id)
	assert_bool(ids.has("tough")).is_true()
	assert_bool(ids.has("tougher")).is_false()
	assert_bool(ids.has("shellspin_up1")).is_true()                    # its own skill is known from the start
	assert_bool(ids.has("ram_up1")).is_false()                         # Ram must be learned first
	var taken := ["tough", "tougher", "vigor"]
	NxBuild.drop(sp, taken, "tough", &"nature_bulwark")
	assert_array(taken).is_empty()


func test_every_skill_has_three_upgrades_a_stage_apart() -> void:
	for id in NxContent.skill_ids():
		assert_int(NxContent.skill(id).upgrades.size()).is_equal(3)
	var made := NxContent.skill_nodes(&"charge", 2, false)             # a skill of Foundation
	assert_array(made.map(func(n): return int(n.tier))).is_equal([2, 2, 3, 4])
	assert_str(made[1].needs).is_equal("learn_charge")
	assert_array(NxContent.skill_nodes(&"blaze", 3, false).map(func(n): return int(n.tier))).is_equal([3, 3, 4, 4])


func test_a_kin_and_an_element_branch_follow_their_rule() -> void:
	for id in NxContent.kin_ids():
		var nodes := NxContent.tree_nodes(id)
		assert_int(nodes.size()).is_equal(13)                          # passive, 2 skills with 3 upgrades, slot, 3 masteries
		assert_int(nodes.filter(func(n): return n.has("group")).size()).is_equal(3)
		assert_bool(nodes.any(func(n): return n.effect in ["hp", "ap", "tempo"])).is_false()
	for id in NxContent.element_ids():
		var nodes := NxContent.tree_nodes(id)
		assert_int(nodes.size()).is_equal(10)                          # 2 skills with 3 upgrades, 2 aura nodes
		for tier in [1, 2, 3, 4]:
			assert_bool(nodes.any(func(n): return int(n.tier) == tier)).is_true()


func test_a_monster_takes_one_mastery_of_its_kin() -> void:
	var sp := NxContent.species(&"thornback")
	var open := NxBuild.open_nodes(sp, [], &"nature_bulwark", 4).map(func(n): return n.id)
	assert_bool(open.has("mastery_juggernaut") and open.has("mastery_ramming") and open.has("own_mastery")).is_true()
	open = NxBuild.open_nodes(sp, ["mastery_juggernaut"], &"nature_bulwark", 4).map(func(n): return n.id)
	assert_bool(open.has("mastery_ramming") or open.has("mastery_bulwark")).is_false()
	assert_bool(open.has("own_mastery")).is_true()


func test_only_an_announced_attack_hurts_a_tree_of_life_and_its_fall_hurts_its_side() -> void:
	var x := NxBattle.create([_unit("A", 9, 3, [&"ram", &"windblade"])], [_unit("B", 9, 1), _unit("C", 9, 1)], 1)
	x.terrain.fill(NxBattle.PLAIN)
	for u in x.units:
		u.pace = 0
	var tree := x.units[4]                             # A, B, C, the tree of side 1, the tree of side 2
	assert_bool(tree.tree and tree.side == 1).is_true()
	x.units[0].pos = Vector2i(3, 3)
	x.units[0].max_ap = 5
	x.units[1].pos = Vector2i(0, 0)
	x.units[2].pos = Vector2i(6, 0)
	tree.pos = Vector2i(3, 2)
	x.start()
	x.use_skill(0, 0)                                  # Ram: at once, pushes 1, no damage to a tree
	assert_bool(tree.alive).is_true()
	assert_that(tree.pos).is_equal(Vector2i(3, 1))
	x.step(0)
	x.use_skill(1, 0)                                  # Talon: announced, 4 on a line of 3
	x.end_turn()
	x.end_turn()                                       # round 2: it acts
	assert_bool(tree.alive).is_false()
	assert_int(x.units[1].hp).is_equal(9 - NxBattle.TREE_HARM[0])      # one announced attack felled it; stage 1
	assert_int(x.units[2].hp).is_equal(9 - NxBattle.TREE_HARM[0])
	assert_int(x.units[0].hp).is_equal(9)
	for k in 30:
		if x.round_no >= 2 + NxBattle.TREE_ROUNDS:
			break
		x.end_turn()
	assert_bool(x.units[-1].tree and x.units[-1].alive and x.units[-1].side == 1).is_true()      # it stands again


func test_an_upgrade_lets_a_sprite_stand_longer() -> void:
	var x := _battle([_unit("A", 9, 3, [&"brood"])], [_unit("B", 9, 1)], [Vector2i(3, 4), Vector2i(0, 0)])
	x.units[0].skills[0].lasts = 5
	x.use_skill(0, 0)
	for i in 8:
		x.end_turn()                                   # round 5 begins
	assert_bool(x.units[2].alive).is_true()
	x.end_turn()
	x.end_turn()                                       # round 6
	assert_bool(x.units[2].alive).is_false()


func test_a_step_is_paid_with_tempo_while_there_is_any_then_with_ap() -> void:
	var x := _battle([_unit("A", 9, 2)], [_unit("B", 9, 1)], [Vector2i(3, 6), Vector2i(0, 0)])
	x.units[0].pace = 2
	x.step(0)
	x.step(0)
	assert_int(x.units[0].ap).is_equal(3)
	assert_int(x.units[0].pace).is_equal(0)
	assert_int(x.step_cost()).is_equal(1)
	x.step(0)
	assert_int(x.units[0].ap).is_equal(2)
	x.end_turn()
	x.end_turn()
	assert_int(x.units[0].pace).is_equal(0)            # nothing gives it back
	assert_int(x.active().index).is_equal(0)           # and the order of the round stays


func test_a_side_may_pay_its_steps_with_ap_and_keep_its_tempo() -> void:
	var x := _battle([_unit("A", 9, 2)], [_unit("B", 9, 1)], [Vector2i(3, 6), Vector2i(0, 0)])
	x.units[0].pace = 2
	x.steps_with_ap[0] = true
	x.step(0)
	assert_int(x.units[0].ap).is_equal(2)
	assert_int(x.units[0].pace).is_equal(2)
	x.steps_with_ap[0] = false
	x.step(0)
	assert_int(x.units[0].ap).is_equal(2)
	assert_int(x.units[0].pace).is_equal(1)


func test_a_long_stride_carries_a_paid_step_one_square_further() -> void:
	var x := _battle([_unit("A", 9, 2)], [_unit("B", 9, 1)], [Vector2i(3, 6), Vector2i(0, 0)])
	x.units[0].traits.append(&"stride")
	x.step(0)                                          # paid with 1 AP
	assert_int(x.step_cost()).is_equal(0)
	x.step(0)
	assert_int(x.units[0].ap).is_equal(2)
	assert_int(x.step_cost()).is_equal(1)


func test_gather_gives_ap_in_the_next_turn_and_overdrive_a_second_turn_in_the_next_round() -> void:
	var x := _battle([_unit("A", 9, 2, [&"gather", &"overdrive"])], [_unit("B", 9, 1)], [Vector2i(3, 6), Vector2i(0, 0)])
	x.use_skill(0, 0)
	assert_int(x.units[0].ap).is_equal(2)
	x.end_turn()
	x.end_turn()
	assert_int(x.units[0].ap).is_equal(5)              # round 2
	x.use_skill(1, 0)                                  # Overdrive ends the turn
	assert_int(x.active().index).is_equal(1)
	x.end_turn()
	assert_array(x.queue).is_equal([0, 1, 0])          # round 3: A, B, and A again
	x.end_turn()
	x.end_turn()
	assert_int(x.active().index).is_equal(0)
	assert_int(x.round_no).is_equal(3)


func test_a_monster_carries_fewer_skills_than_it_knows_and_its_own_takes_no_place() -> void:
	var m := {species = &"hivemite", talent = 1, nature = &"nature_striker", blueprint = &"sturdy", specials = ["sp_slot", "sp_gather"], nodes = ["learn_bite", "learn_brood", "learn_slash", "learn_needles"], carried = []}
	assert_int(NxBuild.monster(m, 3, true).skills.size()).is_equal(5)          # Burrow Charge, Bite, Brood, Slash, Needle Rain
	assert_int(NxBuild.monster(m, 1).skills.size()).is_equal(3)                # its own and two
	m.carried = []                                     # what it chose stays; with nothing chosen the first it knows
	assert_int(NxBuild.monster(m, 3).skills.size()).is_equal(4)
	m.nodes.append("sp_slot")
	assert_int(NxBuild.skill_slots(m, 3)).is_equal(4)
	m.carried = [&"brood", &"slash"]
	var ids := NxBuild.monster(m, 1).skills.map(func(c): return c.id)
	assert_array(ids).contains_exactly_in_any_order([&"burrow", &"brood", &"slash"])


func test_the_special_branch_opens_at_core_and_talent_sets_how_much_it_draws() -> void:
	var rng := RandomNumberGenerator.new()
	var stone := NxContent.species(&"stoneward")
	for k in 20:
		var drawn := NxBuild.random_specials(stone, rng, 1)
		assert_int(drawn.size()).is_equal(NxContent.TALENT_NODES[0])
		assert_bool(drawn.has("sp_stride")).is_false()                              # the pool shuts Stone out of it
	assert_int(NxBuild.random_specials(stone, rng, 3).size()).is_equal(NxContent.TALENT_NODES[2])
	for n in NxContent.tree_nodes(NxContent.SPECIAL_POOL):
		assert_int(int(n.tier)).is_greater_equal(NxContent.SPECIAL_STAGE)
	assert_int(NxBuild.rises(7, 3)).is_equal(NxBuild.rises(7, 1))                  # Foundation: no rises on top yet
	assert_int(NxBuild.rises(8, 3)).is_equal(NxBuild.rises(8, 1) + 2)              # Core
	var made := NxContent.special_nodes(["sp_gather"])                            # a skill of the pool brings its upgrades
	assert_int(made.size()).is_equal(4)
	assert_str(made[1].needs).is_equal("sp_gather")
	var m := NxBuild.random_monster(stone, 15, rng)
	assert_int(NxBuild.monster(m, 4).skills.size()).is_less_equal(NxBuild.skill_slots(m, 4) + 1)


func test_a_stage_opens_a_tier_of_the_tree_and_adds_the_stats_of_the_blueprint() -> void:
	var sp := NxContent.species(&"thornback")
	var early := NxBuild.open_nodes(sp, [], &"nature_bulwark", 1).map(func(n): return n.id)
	assert_bool(early.has("shellspin_up1")).is_true()
	assert_bool(early.has("aura_wide")).is_false()                  # tier 2
	assert_bool(NxBuild.open_nodes(sp, [], &"nature_bulwark", 2).map(func(n): return n.id).has("aura_wide")).is_true()
	var young := NxBuild.unit(sp, [], &"nature_bulwark", &"sturdy", 1)
	var old := NxBuild.unit(sp, [], &"nature_bulwark", &"sturdy", 4)
	assert_int(young.max_hp).is_equal(sp.hp)
	assert_int(old.max_hp).is_equal(sp.hp + 6)
	assert_int(NxBuild.unit(sp, [], &"nature_bulwark", &"tireless", 3).max_ap).is_equal(sp.ap + 1)
	assert_int(NxBuild.rises(0)).is_equal(3)                             # the rises of the start
	assert_int(NxBuild.rises(15)).is_equal(15)
	for id: StringName in NxContent.species_ids():                  # every monster has far more nodes than rises
		var all := NxContent.nodes(NxContent.species(id), &"nature_runner")
		assert_int(all.size()).is_greater_equal(30)
		for tier in [1, 2, 3, 4]:
			assert_int(all.filter(func(n): return int(n.tier) == tier).size()).is_greater_equal(5)


func test_the_ai_plays_a_battle_to_its_end() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var ids := NxContent.species_ids()
	var teams: Array = [[], []]
	for side in 2:
		for i in 3:
			var sp := NxContent.species(ids[rng.randi_range(0, ids.size() - 1)])
			teams[side].append(NxBuild.monster(NxBuild.random_monster(sp, 9, rng), 3))
	var a: Array[NxUnit] = []
	a.assign(teams[0])
	var c: Array[NxUnit] = []
	c.assign(teams[1])
	var x := NxBattle.create(a, c, 7)
	x.tamers[0] = NxBuild.random_tamer(9, rng)
	x.tamers[1] = NxBuild.random_tamer(9, rng)
	x.start()
	var turns := 0
	while not x.over and turns < 300:
		turns += 1
		var serial := x.serial
		for act in NxAi.plan(x):
			NxAi.act(x, act)
			if x.over or x.serial != serial:
				break
		if not x.over and x.serial == serial:
			x.end_turn()
	assert_bool(x.over).is_true()


func test_the_overview_names_every_species_skill_and_tamer_skill() -> void:
	var all := ""
	for page: Array in preload("res://battle/nx_overview.gd").pages():
		all += page[1]
	for id in NxContent.species_ids():
		assert_str(all).contains(NxContent.species(id).display_name)
	for id in NxContent.skill_ids():
		assert_str(all).contains(NxContent.skill(id).display_name)
	for id in NxContent.tamer_skill_ids():
		assert_str(all).contains(NxContent.tamer_skill(id).display_name)
	for n in NxContent.tree_nodes(NxContent.SPECIAL_POOL):
		assert_str(all).contains(n.name)


func test_everything_can_be_drawn_at_random() -> void:
	for k in 20:
		NxSession.randomize_all()
		assert_int(NxSession.team.size()).is_equal(4)
		var stage := NxBuild.tamer_stage(NxSession.monster_rank)
		for m in NxSession.team:
			var u := NxBuild.monster(m, stage)
			assert_int(u.skills.size()).is_greater(0)
			assert_int(m.nodes.size()).is_less_equal(NxBuild.rises(NxSession.monster_rank, m.talent))
		assert_int(NxSession.tamer_carried.size()).is_less_equal(NxBuild.tamer_slots(NxSession.tamer_rank, NxSession.tamer_nodes))
		assert_int(NxSession.tamer_nodes.size()).is_less_equal(NxBuild.tamer_points(NxSession.tamer_rank))
	NxSession.team.clear()
	NxSession.tamer_skills = []
	NxSession.tamer_carried = []
	NxSession.tamer_nodes = []


func test_a_stronger_aura_counts_twice_and_the_second_auras_act() -> void:
	# Thorn Hide, stronger: 2 damage on entering
	var x := _battle([_unit("A", 9, 3)], [_unit("B", 9, 1, [], &"thorns")], [Vector2i(3, 4), Vector2i(3, 2)])
	x.units[1].aura_strong = true
	x.step(0)
	assert_int(x.units[0].hp).is_equal(7)
	# Scorch: an enemy that starts its turn in the aura takes 1
	var y := _battle([_unit("A", 9, 3, [], &"scorch")], [_unit("B", 9, 1)], [Vector2i(3, 3), Vector2i(3, 2)])
	y.end_turn()
	assert_int(y.units[1].hp).is_equal(8)
	# Slick: an enemy pushed while it stands in the aura slides 1 further
	var z := _battle([_unit("A", 9, 3, [&"ram"], &"slick")], [_unit("B", 9, 1)], [Vector2i(3, 4), Vector2i(3, 3)])
	z.use_skill(0, 0)
	assert_that(z.units[1].pos).is_equal(Vector2i(3, 1))
	# Gloom: an enemy in the aura pushes 1 less; Bastion: an ally in the aura takes no collision damage
	var w := _battle([_unit("A", 9, 3, [&"ram"])], [_unit("B", 9, 1, [], &"gloom")], [Vector2i(3, 4), Vector2i(3, 3)])
	w.use_skill(0, 0)
	assert_that(w.units[1].pos).is_equal(Vector2i(3, 3))
	var v := _battle([_unit("A", 9, 3, [&"shove"])], [_unit("B", 9, 1), _unit("C", 9, 1, [], &"bastion")], [Vector2i(3, 2), Vector2i(3, 1), Vector2i(4, 0)])
	v.use_skill(0, 0)                                  # B is shoved into the edge beside C's Bastion
	assert_int(v.units[1].hp).is_equal(9)


func test_the_masteries_of_the_kins() -> void:
	var x := _battle([_unit("A", 9, 3, [&"ram", &"bite"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 4)])
	x.units[0].traits.append(&"juggernaut")
	x.units[0].traits.append(&"relentless")
	x.units[0].max_ap = 9
	x.units[0].ap = 9
	x.use_skill(0, 0)                                  # Ram pushes 1, Juggernaut 1 more
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 2))
	assert_bool(x.can_use(0)).is_true()                # Relentless: once more in this turn
	x.use_skill(0, 0)
	assert_bool(x.can_use(0)).is_false()
	var y := _battle([_unit("A", 9, 3, [&"ram", &"windblade"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 4)])
	y.units[1].traits.append(&"evasive")
	y.units[1].traits.append(&"steadfast")
	y.units[0].ap = 9
	y.use_skill(0, 0)                                  # Ram 1 at once: Evasive takes 1
	assert_int(y.units[1].hp).is_equal(9)
	assert_that(y.units[1].pos).is_equal(Vector2i(3, 3))
	y.use_skill(1, 0)                                  # Wind Blade 4, announced
	y.end_turn()
	assert_int(y.units[1].hp).is_equal(6)              # Steadfast takes 1
	var z := _battle([_unit("A", 9, 3, [&"ram"])], [_unit("B", 9, 1), _unit("C", 9, 1)], [Vector2i(3, 5), Vector2i(3, 4), Vector2i(3, 3)])
	z.units[2].traits.append(&"crushing")
	z.use_skill(0, 0)                                  # Ram 1, then B is pushed into C: 1 and 2 more
	assert_int(z.units[1].hp).is_equal(5)


func test_every_kin_and_every_element_has_a_monster() -> void:
	assert_int(NxContent.kin_ids().size()).is_equal(8)
	assert_int(NxContent.element_ids().size()).is_equal(8)
	for id in NxContent.kin_ids():
		assert_bool(NxContent.species_ids().any(func(m): return NxContent.species(m).kin == id)).is_true()
	for id in NxContent.element_ids():
		assert_bool(NxContent.species_ids().any(func(m): return NxContent.species(m).element == id)).is_true()


func test_the_overview_can_be_filtered() -> void:
	var view := preload("res://battle/nx_overview.gd")
	var kins: String = view.pages("Scaled")[2][1]
	assert_str(kins).contains("Juggernaut")            # the whole section of the Kin
	assert_str(kins).not_contains("Aloft")
	var pool: String = view.pages("Gather")[5][1]
	assert_str(pool).contains("Gather")
	assert_str(pool).not_contains("Overdrive")
	assert_str(view.pages("no such word")[0][1]).contains("Nothing here")
	assert_str(view.pages()[2][1]).contains("Aloft")


func test_blood_scent_barbed_grip_and_static() -> void:
	var x := _battle([_unit("A", 9, 3, [&"bite"])], [_unit("B", 9, 1)], [Vector2i(3, 4), Vector2i(3, 3)])
	x.units[0].traits.append(&"bloodscent")
	x.units[1].hp = 4
	x.use_skill(0, 0)
	assert_int(x.units[1].hp).is_equal(2)              # Bite 1, and 1 more below half
	var y := _battle([_unit("A", 9, 3, [&"hook"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 3)])
	y.units[0].traits.append(&"grip")              # Hook 1, and 1 for the pull
	y.use_skill(0, 0)
	assert_int(y.units[1].hp).is_equal(7)
	assert_that(y.units[1].pos).is_equal(Vector2i(3, 4))
	var z := _battle([_unit("A", 9, 3, [&"windblade"])], [_unit("B", 9, 1, [], &"static")], [Vector2i(3, 4), Vector2i(3, 3)])
	z.use_skill(0, 0)
	assert_int(z.units[0].hp).is_equal(8)


func test_every_monster_starts_with_its_own_skill_alone_a_push_or_pull_at_once() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		assert_int(sp.skills.size()).is_equal(1)
		var own := NxContent.skill(sp.skills[0])
		assert_bool(own.kind in [&"strike", &"dash"] and own.push != 0).is_true()
		assert_int(NxBuild.unit(sp, [], &"nature_balanced").skills.size()).is_equal(1)


func test_an_own_mastery_is_a_skill_a_passive_or_a_change_to_the_own_skill() -> void:
	var maw := NxBuild.unit(NxContent.species(&"mirefang"), ["own_mastery"], &"nature_bulwark", &"", 4)
	assert_bool(maw.skills.any(func(c): return c.id == &"maw")).is_true()
	assert_bool(NxBuild.unit(NxContent.species(&"thornback"), ["own_mastery"], &"nature_bulwark", &"", 4).traits.has(&"bristling")).is_true()
	var grip := NxBuild.unit(NxContent.species(&"hookvine"), ["own_mastery"], &"nature_bulwark", &"", 4)
	assert_bool(grip.traits.has(&"grip")).is_true()
	var sp := NxContent.species(&"emberfang")
	var roar := NxBuild.unit(sp, ["own_mastery"], &"nature_bulwark", &"", 4)
	assert_int(roar.skills[0].damage).is_equal(NxContent.skill(sp.signature).damage + 2)


func test_a_cupped_wall_shuts_three_sides_of_the_second_square_ahead() -> void:
	var a := _unit("A", 9, 3, [&"wall"])
	a.skills[0].shape = &"cup"
	var x := _battle([a], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 3)])
	x.use_skill(0, 0)
	for c: Vector2i in [Vector2i(3, 2), Vector2i(2, 3), Vector2i(4, 3)]:
		assert_int(x.ground(c)).is_equal(NxBattle.BLOCK)
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.PLAIN)      # the side toward the user stays open


func test_a_cup_of_currents_carries_back_to_the_square_it_stands_around() -> void:
	var a := _unit("A", 9, 3, [&"riptide"])
	a.skills[0].shape = &"cup"
	var x := _battle([a], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 3)])
	x.use_skill(0, 0)
	x.end_turn()
	x.step(0)                                          # north, onto a Current that carries south
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 3))
	x.step(2)                                          # the open side
	assert_that(x.units[1].pos).is_equal(Vector2i(3, 4))


func test_a_pair_of_wardens_belongs_to_no_side_and_hurts_both() -> void:
	var x := NxBattle.create([_unit("A", 9, 3)], [_unit("B", 9, 1)], 5)
	var wardens := x.units.filter(func(u): return u.side == NxBattle.NEUTRAL)
	assert_int(wardens.size()).is_equal(2)
	assert_that(wardens[1].pos).is_equal(Vector2i(6, 6) - wardens[0].pos)
	x.terrain.fill(NxBattle.PLAIN)
	x.start()
	for u in x.units:
		u.pace = 0
	var warden: NxUnit = wardens[0]
	warden.pos = Vector2i(0, 3)
	wardens[1].pos = Vector2i(6, 3)
	for i in 2:                                        # each side steps next to the warden
		x.units[i].pos = Vector2i(1, 4)
		while x.active() != x.units[i]:
			x.end_turn()
		x.step(0)
		assert_int(x.units[i].hp).is_equal(8)
		x.units[i].pos = Vector2i(5, 0 if i == 0 else 6)
	assert_bool(x.over).is_false()


func test_a_skill_turns_an_announced_attack_holds_a_monster_or_leaps_over_one() -> void:
	# Feint: the announced attack of a monster in its squares now faces the way the Feint faces
	var x := _battle([_unit("A", 9, 1, [&"feint"])], [_unit("B", 9, 3, [&"windblade"])], [Vector2i(3, 5), Vector2i(3, 4)])
	x.use_skill(0, 2)                                  # B announces Wind Blade south, at A
	assert_int(x.active().index).is_equal(0)
	x.use_skill(0, 0)                                  # A feints north: the attack faces north now
	assert_int(x.units[1].pending.dir).is_equal(0)
	x.end_turn()
	assert_int(x.units[0].hp).is_equal(9)
	# Snare: the held monster cannot step in its next turn, and can afterwards
	var y := _battle([_unit("A", 9, 3, [&"snare"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 3)])
	y.use_skill(0, 0)
	y.end_turn()
	assert_int(y.active().index).is_equal(1)
	assert_bool(y.can_step(0)).is_false()
	y.end_turn()
	y.end_turn()
	assert_bool(y.can_step(0)).is_true()
	# Vault: over a monster onto the furthest free square within its reach
	var z := _battle([_unit("A", 9, 3, [&"vault"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 4)])
	z.use_skill(0, 0)
	assert_that(z.units[0].pos).is_equal(Vector2i(3, 3))


func test_a_skill_is_marked_by_when_what_and_where() -> void:
	var ram := NxContent.skill_tags(NxContent.card(&"ram"))
	assert_str(ram.when).is_equal("AT ONCE")
	assert_array(ram.what).contains_exactly_in_any_order(["DAMAGE", "PUSH"])
	assert_str(ram.where).is_equal("NEAR")
	var lash := NxContent.skill_tags(NxContent.card(&"lash"))
	assert_str(lash.when).is_equal("ANNOUNCED")
	assert_bool(lash.what.has("PULL") and lash.where == "FAR").is_true()
	assert_str(NxContent.skill_tags(NxContent.card(&"shellspin")).where).is_equal("AROUND")
	var view := preload("res://battle/nx_overview.gd")
	var skills: String = view.pages("PULL")[7][1]
	assert_str(skills).contains("Hook")
	assert_str(skills).not_contains("Ram")


func test_an_announced_attack_breaks_the_blocks_in_its_squares_and_a_strike_does_not() -> void:
	var x := _battle([_unit("A", 9, 3, [&"boulder", &"gust"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(0, 0)])
	x.terrain[4 * 7 + 3] = NxBattle.BLOCK
	x.use_skill(1, 0)                                  # Gust: at once; the Block is shoved a square and stays whole
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.PLAIN)
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.BLOCK)
	x.use_skill(0, 0)                                  # Boulder: announced, a line of 3
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.BLOCK)
	x.end_turn()
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.PLAIN)      # it acted at the start of A's next turn


func test_one_against_one_is_fought_on_a_board_of_five() -> void:
	assert_int(NxBattle.board_size(1)).is_equal(5)
	assert_int(NxBattle.board_size(3)).is_equal(7)
	NxBattle.SIZE = 5
	var x := NxBattle.create([_unit("A", 9, 3)], [_unit("B", 9, 1)], 3)
	NxBattle.SIZE = 7                                  # the tests that follow take the large board
	assert_int(x.terrain.size()).is_equal(25)
	assert_that(x.units[0].pos).is_equal(Vector2i(2, 4))
	assert_that(x.units[1].pos).is_equal(Vector2i(2, 0))
	assert_that(x.tree_home[0]).is_equal(Vector2i(2, 3))
	assert_int(x.units.filter(func(u): return u.side == NxBattle.NEUTRAL).size()).is_equal(2)
	for u in x.units:
		assert_bool(u.pos.x >= 0 and u.pos.x < 5 and u.pos.y >= 0 and u.pos.y < 5).is_true()


func test_every_board_holds_what_hurts_and_blocks_and_a_way_without_damage() -> void:
	for size: int in [7, 5]:
		NxBattle.SIZE = size
		for el: StringName in NxBattle.BOARD_THEMES:
			for seed in range(1, 9):
				var x := NxBattle.create([_unit("A", 9, 3)], [_unit("B", 9, 1)], seed, true, el)
				var blocks := 0
				var hurts := x.units.filter(func(u): return u.side == NxBattle.NEUTRAL).size()
				for k in x.terrain.size():
					blocks += int(x.terrain[k] == NxBattle.BLOCK)
					hurts += int(x.terrain[k] == NxBattle.HARM)
				assert_int(blocks).is_greater_equal(2)
				assert_int(hurts).is_greater_equal(2)
				assert_bool(x.open_way()).is_true()
	NxBattle.SIZE = 7


func test_a_home_advantage_lays_harm_ground_and_wardens_in_the_half_of_side_one() -> void:
	var even := NxBattle.create([_unit("A", 9, 3)], [_unit("B", 9, 1)], 4, true, &"elem_earth")
	var home := NxBattle.create([_unit("A", 9, 3)], [_unit("B", 9, 1)], 4, true, &"elem_earth", 2)
	var count := func(x: NxBattle) -> int:
		var n := 0
		for u in x.units:
			n += int(u.side == NxBattle.NEUTRAL and u.pos.y > 3)
		for y in range(4, 7):
			for c in 7:
				n += int(x.ground(Vector2i(c, y)) == NxBattle.HARM)
		return n
	assert_int(count.call(home)).is_greater(count.call(even))


func test_the_edge_falls_at_round_ten_with_all_that_stands_on_it() -> void:
	var x := _battle([_unit("A", 9, 3, [&"shove"]), _unit("C", 9, 3)], [_unit("B", 9, 1)], [Vector2i(2, 2), Vector2i(0, 3), Vector2i(3, 2)])
	x.edge_falls = true
	x.units[1].guard = 1                               # nothing guards against the fall
	assert_int(x.edge_round()).is_equal(10)
	while x.round_no < 10:
		x.end_turn()
	assert_bool(x.units[1].alive).is_false()
	assert_bool(x.units[0].alive and x.units[2].alive).is_true()
	assert_bool(x.inside(Vector2i(0, 3))).is_false()
	assert_bool(x.inside(Vector2i(1, 1))).is_true()
	assert_int(x.edge_round()).is_equal(15)
	while x.active() != x.units[0]:
		x.end_turn()
	x.units[0].pos = Vector2i(3, 2)                    # B is pushed 2 west from (2, 2): (1, 2) is the edge now
	x.units[2].pos = Vector2i(2, 2)
	x.use_skill(0, 3)
	assert_that(x.units[2].pos).is_equal(Vector2i(1, 2))
	assert_int(x.units[2].hp).is_equal(8)              # the collision with the new edge
	while not x.over and x.round_no < 21:
		x.end_turn()
	assert_bool(x.over).is_true()                      # no battle outlasts the board


func test_a_monster_that_was_held_cannot_be_held_again_at_once() -> void:
	var x := _battle([_unit("A", 9, 3, [&"snare"])], [_unit("B", 9, 1)], [Vector2i(3, 5), Vector2i(3, 3)])
	x.use_skill(0, 0)
	x.end_turn()                                       # B: held, it cannot step
	assert_bool(x.can_step(1)).is_false()
	x.end_turn()
	x.use_skill(0, 0)                                  # A tries again: too soon
	x.end_turn()
	assert_bool(x.can_step(1)).is_true()
	x.end_turn()
	x.use_skill(0, 0)                                  # and again, while B's free turn has only just passed
	x.end_turn()
	assert_bool(x.can_step(1)).is_true()
	x.end_turn()
	x.use_skill(0, 0)                                  # now it holds again
	x.end_turn()
	assert_bool(x.can_step(1)).is_false()


func test_a_step_out_of_an_announced_attack_takes_all_ap_and_a_step_with_tempo_does_not() -> void:
	var x := _battle([_unit("A", 9, 5, [&"lash"])], [_unit("B", 9, 1), _unit("C", 9, 1)], [Vector2i(3, 5), Vector2i(3, 3), Vector2i(3, 2)])
	x.use_skill(0, 0)                                  # A announces to the north; that ends its turn
	var b := x.active()
	assert_bool(x.marked(b.pos)).is_true()
	assert_int(x.step_cost()).is_equal(b.ap)
	x.step(1)
	assert_int(b.ap).is_equal(0)
	x.end_turn()
	var c := x.active()
	assert_bool(x.marked(c.pos)).is_true()
	c.pace = 1                                         # with Tempo left the step costs as always
	assert_int(x.step_cost()).is_equal(0)
	x.step(1)
	assert_int(c.ap).is_equal(3)


func test_bristling_lets_a_thorn_hide_hurt_by_its_own_step_every_time() -> void:
	var a := _unit("A", 5, 3, [], &"thorns")
	a.traits = [&"bristling"]
	var x := _battle([a], [_unit("B", 5, 1, [], &"ward")], [Vector2i(3, 4), Vector2i(3, 2)])
	x.step(0)                                          # to (3, 3), beside B
	assert_int(x.units[1].hp).is_equal(4)
	x.step(2)
	x.step(0)                                          # away and back again
	assert_int(x.units[1].hp).is_equal(3)


func test_a_push_moves_a_block_one_square_and_a_block_pushed_into_a_monster_hurts_it() -> void:
	var x := _battle([_unit("A", 5, 3, [&"shove"])], [_unit("B", 5, 1, [], &"ward")], [Vector2i(3, 5), Vector2i(3, 1)])
	x.terrain[x._at(Vector2i(3, 4))] = NxBattle.BLOCK
	x.terrain[x._at(Vector2i(3, 3))] = NxBattle.HARM
	x.use_skill(0, 0)                                  # Shove pushes 2: the Block goes one square, onto the Harm Ground
	assert_int(x.ground(Vector2i(3, 4))).is_equal(NxBattle.PLAIN)
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.BLOCK)
	x._move_block(Vector2i(3, 3), Vector2i(0, -1))      # on: the Harm Ground lies there again
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.HARM)
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.BLOCK)
	x._move_block(Vector2i(3, 2), Vector2i(0, -1))      # B stands in its way
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.BLOCK)
	assert_int(x.units[1].hp).is_equal(4)


func test_a_current_carries_a_block_one_square_on() -> void:
	var x := _battle([_unit("A", 5, 3)], [_unit("B", 5, 1)], [Vector2i(0, 6), Vector2i(6, 0)])
	x.terrain[x._at(Vector2i(3, 4))] = NxBattle.BLOCK
	x.terrain[x._at(Vector2i(3, 3))] = NxBattle.CURRENT_E
	x._move_block(Vector2i(3, 4), Vector2i(0, -1))
	assert_int(x.ground(Vector2i(3, 3))).is_equal(NxBattle.CURRENT_E)
	assert_int(x.ground(Vector2i(4, 3))).is_equal(NxBattle.BLOCK)


## A tree of side 1 on (3, 1) and A on (3, 3) with Wind Blade, which reaches it; `passives` and `stage` of side 1.
func _tree_battle(passives: Array, stage := 1) -> NxBattle:
	var x := NxBattle.create([_unit("A", 9, 3, [&"windblade"])], [_unit("B", 9, 1, [], &"ward")], 1)
	x.terrain.fill(NxBattle.PLAIN)
	x.tamers[1].passives = passives
	x.tamers[1].stage = stage
	for u in x.units:
		u.pace = 0
	x.units[0].pos = Vector2i(3, 3)
	x.units[1].pos = Vector2i(0, 0)
	x.units[3].pos = Vector2i(3, 1)                    # A, B, the tree of side 1, the tree of side 2
	x.units[2].pos = Vector2i(6, 6)
	x.start()
	return x


func test_the_fall_of_a_tree_costs_more_at_a_higher_stage() -> void:
	var x := _tree_battle([], 3)
	x.use_skill(0, 0)
	x.end_turn()
	x.end_turn()
	assert_bool(x.units[3].alive).is_false()
	assert_int(x.units[1].hp).is_equal(9 - 4)


func test_deep_roots_let_a_tree_stand_one_announced_attack_and_its_auras_come_from_the_tamer() -> void:
	var x := _tree_battle([&"roots2", &"tree_life"])
	var tree := x.units[3]
	assert_int(tree.hp).is_equal(2)
	assert_that(tree.aura).is_equal(&"lifesap")
	x.use_skill(0, 0)
	x.end_turn()
	x.end_turn()                                       # the first one: it stands
	assert_bool(tree.alive).is_true()
	assert_int(tree.hp).is_equal(1)
	assert_int(x.units[1].hp).is_equal(9)
	while x.active() != x.units[0]:
		x.end_turn()
	x.use_skill(0, 0)
	while x.active() != x.units[0] and not x.over:
		x.end_turn()                                   # the second fells it
	assert_bool(tree.alive).is_false()
	assert_int(x.units[1].hp).is_equal(7)
	var y := _tree_battle([&"roots2", &"roots3", &"tree_life", &"tree_thorns"])
	assert_int(y.units[3].hp).is_equal(3)
	assert_that(y.units[3].aura).is_equal(&"thorns")


func test_a_shape_upgrade_is_one_step_of_the_ladder_and_every_step_holds_the_one_before() -> void:
	for from: StringName in NxContent.SHAPE_NEXT:
		var to: StringName = NxContent.SHAPE_NEXT[from]
		for c: Vector2i in NxContent.SHAPES[from]:
			assert_bool(NxContent.SHAPES[to].has(c)).is_true()
	assert_bool(NxContent.shape_reaches(&"front", &"block")).is_true()
	assert_bool(NxContent.shape_reaches(&"block", &"arc")).is_false()
	# an announced attack has two steps; taken in any order the wider one stays
	var a := NxBuild.unit(NxContent.species(&"thornback"), ["learn_lash", "lash_up3", "lash_up2"], &"nature_bulwark", &"", 4)
	var lash: Dictionary = a.skills.filter(func(c): return c.id == &"lash")[0]
	assert_that(lash.shape).is_equal(&"line4")
	assert_str(preload("res://battle/nx_overview.gd").pages()[8][0]).is_equal("Shapes")
