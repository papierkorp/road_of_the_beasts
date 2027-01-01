extends GdUnitTestSuite
## The own thing of each monster the random battles draw (docs/battle/monsters.md §8), by the cards it begins with.

const Shapes := preload("res://tests/battle/shapes.gd")
const NORTH := 0
const EAST := 1


## `species` as it begins (at `stage`, with the own entries `ids`): its Copy, unit 2, at (3, 4), an enemy Copy, unit 3, at `foe`, on an empty board of 7 × 7 with
## the Statues at (3, 6) and (3, 0). The Copies have 5 HP and 9 AP; `own` more Copies of its side stand in the corner below. The enemy has a
## Surge and a push.
func _field(species: StringName, foe := Vector2i(3, 3), ids: Array = [], own := 0, stage := 1) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	x.edge_falls = false
	var sp := NxContent.species(species)
	var a := NxBuild.unit(sp, stage, Shapes.own(species, ids))
	var b := NxUnit.new()
	b.name = "B"
	b.skills = [NxBasics.bare(&"surge"), Shapes.card(&"shove")] as Array[Dictionary]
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


func test_who_is_drawn_begins_with_its_own_thing_and_two_basic_skills() -> void:
	assert_int(NxContent.drawn_ids().size()).is_equal(27)
	for id in NxContent.drawn_ids():
		var sp := NxContent.species(id)
		var u := NxBuild.unit(sp)
		assert_int(u.skills.filter(func(c: Dictionary) -> bool: return c.has("basic") and not c.get("own", false)).size()).override_failure_message(id).is_equal(2)
		assert_int(u.skills.filter(func(c: Dictionary) -> bool: return c.has("own")).size()).override_failure_message(id).is_equal(0 if NxContent.skill(sp.signature).kind == &"passive" else 1)


func test_every_upgrade_and_mastery_of_an_own_thing_changes_its_monster() -> void:
	for id in NxContent.drawn_ids():
		var sp := NxContent.species(id)
		var nodes := NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id.begins_with("own_"))
		assert_array(nodes.map(func(n: Dictionary) -> String: return n.id)).override_failure_message(id).contains(["own_up1", "own_mastery"])
		var plain := _what(NxBuild.unit(sp, 4))
		for n: Dictionary in nodes:
			for part: Dictionary in [n] + n.get("more", []):
				var alone := {id = n.id, name = n.name}.merged(part).duplicate()
				alone.erase("more")
				alone.erase("speed")
				assert_bool(_what(NxBuild.unit(sp, 4, [NxDrawnTree._entry(alone, "own")])) == plain).override_failure_message("%s: %s" % [id, n.name]).is_false()


func _what(u: NxUnit) -> Array:
	return [u.max_hp, u.movement, u.max_ap, u.power, u.speed, u.copies, u.copy_rounds, u.traits, u.skills, u.announces, u.felled]


## A heavy Surge, with the 3 AP of Core: it strikes a Copy and a Statue, as its card and its preview say, and the AI announces it.
func test_a_heavy_surge_costs_3_ap_and_takes_2_power() -> void:
	for own: bool in [false, true]:                                # a basic one, and an own one
		var b := _field(&"emberfang")
		var a := b.units[2]
		var heavy := NxBasics.named(NxBasics.upgrades_of(&"elem_fire"), "Heavy Blaze")
		a.skills = [NxContent.own_card(NxContent.species(&"emberfang")) if own else NxBasics.bare(&"surge")] as Array[Dictionary]
		assert_bool(NxBasics.fits(a.skills[0], &"elem_fire", heavy)).is_true()
		NxBasics.take(a.skills[0], &"elem_fire", heavy)
		assert_str(CardLines.facts(a.skills[0])).starts_with("3 AP · announced · 3 dmg · 2 Power")
		assert_str(BattleTerms.card_text(a.skills[0])).contains("takes 2 Power from a Statue")
		b.units[1].pos = Vector2i(3, 2)
		if not own:                                                # Roar reaches that far by itself
			b.units[3].pos = Vector2i(3, 3)
		a.ap = 2
		assert_bool(b.can_use(0)).is_false()
		a.ap = 3
		assert_bool(b.can_use(0)).is_true()
		var p := b.preview(0, NORTH)
		assert_str(BattleTerms.aim_outcome(b.units[3], p.units[3])).is_equal("HP 5→2")
		_use(b, "basic")
		assert_array([a.ap, b.units[3].hp, b.units[1].hp]).is_equal([0, 5, 3])
		_next_turn(b, a)
		assert_array([b.units[3].hp, b.units[1].hp]).is_equal([2, 1 if own else 3])


func test_emberfang_has_1_ap_more_after_its_roar() -> void:
	var x := _field(&"emberfang")
	var a := x.units[2]
	_use(x, "own")
	assert_int(x.pending_area(a).size()).is_equal(6)
	_next_turn(x, a)
	assert_array([a.ap, x.units[3].hp]).is_equal([10, 3])


func test_raincrane_turns_what_waits_ahead_and_by_an_upgrade_pushes_too() -> void:
	for wide: bool in [false, true]:
		var x := _field(&"raincrane", Vector2i(3, 3), ["own_up2"] if wide else [])
		var foe := x.units[3]
		foe.skills = [NxBasics.bare(&"surge")] as Array[Dictionary]
		foe.pending = {skill = 0, dir = 2}                         # at Raincrane
		_use(x, "own")
		assert_array([int(foe.pending.get("dir", 0)), foe.pos, foe.hp]).is_equal([0, Vector2i(3, 2) if wide else Vector2i(3, 3), 5])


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


func test_bladesoul_goes_through_as_its_surge_acts() -> void:
	var x := _field(&"bladesoul")
	var a := x.units[2]
	_use(x, "own")
	x._enter(x.units[3], Vector2i(2, 3), "push")
	_next_turn(x, a)
	assert_array([a.pos, x.units[3].hp]).is_equal([Vector2i(3, 2), 3])      # straight ahead, not aside
	x = _field(&"bladesoul", Vector2i(3, 2))
	_use(x, "own")
	_next_turn(x, x.units[2])
	assert_int(x.units[2].pos.y).is_equal(2)                       # the middle is taken: beside it


func test_galehound_runs_with_every_own_copy() -> void:
	var x := _field(&"galehound", Vector2i(0, 0), [], 2)
	_use(x, "own")
	assert_array([2, 4, 5].map(func(i: int) -> Vector2i: return x.units[i].pos)).is_equal([Vector2i(3, 2), Vector2i(0, 4), Vector2i(1, 4)])
	assert_that(x.units[3].pos).is_equal(Vector2i(0, 0))


func test_dustvulture_leaps_before_its_surge_acts() -> void:
	var x := _field(&"dustvulture")
	var a := x.units[2]
	var i := a.skills.find_custom(func(c: Dictionary) -> bool: return c.has("own"))
	x.use_skill(i, NORTH)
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
	assert_array([int(foe.pending.get("dir", 0)), x.units[2].hp]).is_equal([0, 5])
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


# ---------------------------------------------------------------- the blocks the kit says them with

## As it announces: pulled, pushed, held, from so many squares away or in the squares of the attack, from its Statue too.
func test_what_an_attack_does_as_it_is_announced() -> void:
	for case: Array in [
			[&"abysskraken", "elem", Vector2i(3, 2), [], Vector2i(3, 3), 0],
			[&"abysskraken", "elem", Vector2i(3, 1), ["own_up1"], Vector2i(3, 3), 0],      # 3 squares off, 2 closer
			[&"abysskraken", "elem", Vector2i(5, 4), ["own_mastery"], Vector2i(4, 4), 1],
			[&"thunderdrum", "elem", Vector2i(2, 4), [], Vector2i(1, 4), 0],
			[&"thunderdrum", "elem", Vector2i(2, 6), ["own_mastery"], Vector2i(1, 6), 0],  # from its Statue too
			[&"nightcoil", "own", Vector2i(3, 2), [], Vector2i(3, 2), 1]]:
		var x := _field(case[0], case[2], case[3])
		var a := x.units[2]
		var i := a.skills.find_custom(func(c: Dictionary) -> bool: return c.has("own") if case[1] == "own" else c.has("elem") and not c.has("own"))
		assert_bool(x.use_skill(i, NORTH)).is_true()
		var foe := x.units[3]
		assert_array([foe.pos, int(foe.held > 0), foe.hp]).override_failure_message(str(case)).is_equal([case[4], case[5], 5])


func test_a_skill_goes_out_from_the_statue_or_from_every_own_copy() -> void:
	var x := _field(&"tombgate", Vector2i(3, 5))
	x.units[2].pos = Vector2i(0, 0)
	_use(x, "own")
	assert_int(x.units[3].hp).is_equal(4)
	x = _field(&"galelocusts", Vector2i(1, 5), [], 2)              # the others stand at (0, 6) and (1, 6)
	_use(x, "own")
	assert_array(x.pending_area(x.units[2])).contains_exactly_in_any_order([Vector2i(3, 3), Vector2i(0, 5), Vector2i(1, 5)])
	_next_turn(x, x.units[2])
	assert_int(x.units[3].hp).is_equal(3)


## The own Copy falls once the skill has acted, for 1 Power of its Statue; the last Power cannot be spent.
func test_the_own_copy_is_the_price() -> void:
	for id: StringName in [&"ashbloom", &"wicklight"]:
		var x := _field(id)
		var i := x.units[2].skills.find_custom(func(c: Dictionary) -> bool: return c.has("own"))
		x.units[3].pending = {skill = 0, dir = 2}
		x.units[0].hp = 1
		assert_bool(x.can_use(i)).is_false()
		x.units[0].hp = 3
		var seen := x.preview(i, NORTH)
		_use(x, "own")
		assert_array([x.units[2].alive, x.units[0].hp, x.units[3].hp]).is_equal([false, 2, 4 if id == &"ashbloom" else 5])
		assert_array([seen.units[2].alive, seen.units[0].hp, seen.units[3].hp, seen.units[3].pending.is_empty()]).is_equal([false, 2, x.units[3].hp, id == &"wicklight"])


func test_a_line_between_two_own_bodies_strikes_who_stands_in_it() -> void:
	var x := _field(&"kitespirit", Vector2i(3, 5))                 # between it and its Statue
	_use(x, "own")
	assert_int(x.units[3].hp).is_equal(4)
	for ids: Array in [[], ["own_up1"]]:                           # (0, 6) and (3, 3): on a diagonal by Crossed Kite String alone
		x = _field(&"kitespirit", Vector2i(2, 4), ids, 1)
		x.units[2].pos = Vector2i(3, 3)
		_use(x, "own")
		assert_int(x.units[3].hp).is_equal(5 - ids.size())


func test_undertow_gate_slam_and_sand_dive() -> void:
	var x := _field(&"mirefang", Vector2i(0, 1))                   # wherever the Flow lies
	x.put_ground(Vector2i(0, 1), NxBattle.FLOW_E)
	_use(x, "own")
	assert_array([x.units[3].hp, x.units[3].pos]).is_equal([4, Vector2i(0, 1)])
	x = _field(&"gatelion")
	_use(x, "own")
	assert_array([x.units[3].pos, x.ground(Vector2i(3, 3))]).is_equal([Vector2i(3, 2), NxBattle.BLOCK])
	x = _field(&"dunecrawler")
	var i := x.units[2].skills.find_custom(func(c: Dictionary) -> bool: return c.has("own"))
	assert_bool(x.can_use(i)).is_false()                           # no Block
	x.put_ground(Vector2i(1, 0), NxBattle.BLOCK)
	assert_bool(x.use_skill(i, NORTH, Vector2i(1, 0))).is_true()
	assert_array([x.units[2].pos, x.ground(Vector2i(1, 0)), x.ground(Vector2i(3, 4))]).is_equal([Vector2i(1, 0), NxBattle.PLAIN, NxBattle.BLOCK])


## Who fells a Copy takes damage, goes back to its Statue or comes onto the square of the fallen, by any skill of it.
func test_who_fells_it() -> void:
	for case: Array in [[{damage = 2}, 3, Vector2i(3, 4)], [{home = 1}, 5, Vector2i(3, 6)], [{onto = 1}, 5, Vector2i(3, 3)]]:
		for announced: bool in [false, true]:
			var x := _field(&"emberfang")
			var a := x.units[2]
			a.skills = [NxBasics.bare(&"surge" if announced else &"strike")] as Array[Dictionary]
			x.units[3].felled = case[0]
			x.units[3].hp = 1
			var seen := x.preview(0, NORTH)
			x.use_skill(0, NORTH)
			if announced:
				_next_turn(x, a)
			assert_array([x.units[3].alive, a.hp, a.pos]).override_failure_message(str(case)).is_equal([false, case[1], case[2]])
			assert_array([seen.units[2].hp, seen.units[2].pos]).is_equal([a.hp, a.pos])


## The corner cases: no feller, nobody left to be moved, no room, one that stands fast, two that fall at once.
func test_who_fells_it_at_the_corners() -> void:
	var fell := func(felled: Dictionary, change: Callable) -> NxBattle:
		var x := _field(&"emberfang", Vector2i(3, 3), [], 1)
		x.units[2].skills = [NxBasics.bare(&"strike")] as Array[Dictionary]
		x.units[3].felled = felled
		x.units[3].hp = 1
		change.call(x)
		x.use_skill(0, NORTH)
		return x
	var x := _field(&"emberfang")                                  # over the edge: nobody has felled it
	x.units[3].felled = {damage = 2}
	x._damage(x.units[3], 9, "test", &"edge")
	x._settle_falls()
	assert_int(x.units[2].hp).is_equal(5)
	x = fell.call({damage = 2, onto = 1}, func(b: NxBattle) -> void: b.units[2].hp = 2)      # the feller falls: 1 Power, and nothing more
	assert_array([x.units[2].alive, x.units[0].hp]).is_equal([false, 2])
	x = fell.call({home = 1}, func(b: NxBattle) -> void: b.units[4].pos = Vector2i(3, 6))     # a Copy stands on its Statue: beside it, north first
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 5))
	x = fell.call({home = 1}, func(b: NxBattle) -> void: b.units[2].fast = true)
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 4))
	x = fell.call({home = 1}, func(b: NxBattle) -> void: b.units[2].held = 2)                # held: it cannot step, and is moved all the same
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 6))
	x = fell.call({onto = 1}, func(b: NxBattle) -> void: b.put_ground(Vector2i(3, 3), NxBattle.FLOW_E))      # a Flow there carries it on
	assert_that(x.units[2].pos).is_equal(Vector2i(4, 3))
	x = fell.call({onto = 1}, func(b: NxBattle) -> void:           # two at once: in the order they fell, both
		b.units[2].skills[0].shape = &"arc"
		b.units[1].copies = 2
		b._call_copy(b.units[1])
		b.units[5].pos = Vector2i(4, 3)
		b.units[5].hp = 1
		b.units[5].felled = {damage = 1})
	assert_array([x.units[2].pos, x.units[2].hp]).is_equal([Vector2i(3, 3), 4])


## A species without an own thing: it begins with two skills, and its mastery knot has the pools alone.
func test_a_species_without_an_own_thing_grows_and_fights() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bare := NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).signature == &"")
	assert_int(bare.size()).is_equal(NxContent.species_ids().size() - 27)
	var sp := NxContent.species(bare[0])
	assert_array([NxContent.own_card(sp), NxContent.own_nodes(sp).size(), NxBuild.unit(sp).skills.size()]).is_equal([{}, 0, 2])
	var knot: Dictionary = Growth.fresh(sp.id, rng, 12, 3).tree[-1]
	assert_int((knot.entries + knot.extra).filter(func(e: Dictionary) -> bool: return not e.has("home")).size()).is_equal(4)
