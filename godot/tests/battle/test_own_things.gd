extends GdUnitTestSuite
## The own pools of the monsters that have one (docs/battle/monsters.md §3, §4): their marks, the entries that change the monster, their
## masteries, and what some of their cards do.

const Shapes := preload("res://tests/battle/shapes.gd")
const NORTH := 0
const EAST := 1


## `species` as it begins at `stage`, or with the cards `cards`: its Copy, unit 2, at (3, 4), an enemy Copy, unit 3, at `foe`, on an empty board
## of 7 × 7 with the Statues at (3, 6) and (3, 0). The Copies have 5 HP and 9 AP; `own` more Copies of its side stand in the corner below. The
## enemy has a Surge and a push.
func _field(species: StringName, foe := Vector2i(3, 3), cards: Array = [], own := 0, stage := 1) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	x.edge_falls = false
	var sp := NxContent.species(species)
	var a := NxBuild.unit(sp, stage)
	if not cards.is_empty():
		a.skills.assign(cards)
	var b := NxUnit.new()
	b.name = "B"
	b.skills = [NxContent.card(&"surge"), Shapes.card(&"shove")] as Array[Dictionary]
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


## The card `base` with the own mark `name` of `species`.
func _own(species: StringName, base: StringName, name: String) -> Dictionary:
	return NxBasics.card(base, species, name)


func _next_turn(x: NxBattle, u: NxUnit) -> void:
	var serial := x.serial
	while x.serial == serial or x.active() != u:
		x.end_turn()


func _what(u: NxUnit) -> Array:
	return [u.max_hp, u.movement, u.max_ap, u.power, u.speed, u.copies, u.copy_rounds, u.traits, u.skills, u.announces, u.felled]


## The 32 of the test set, which Random Battle draws, and Tombgate and Duskviper have an own pool; the others not yet.
func test_34_species_have_an_own_pool_the_test_set_among_them() -> void:
	assert_int(NxContent.drawn_ids().size()).is_equal(32)
	var own := 0
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var has := not sp.marks.is_empty()
		own += 1 if has else 0
		if id in NxContent.drawn_ids():
			assert_bool(has).override_failure_message(id).is_true()
		assert_bool(not sp.mastery.is_empty()).override_failure_message(id).is_equal(has)
		assert_bool(NxBasics.pools_of(sp).has(id)).override_failure_message(id).is_equal(has)
		if has:
			assert_int(NxBasics.marks_of(id).size()).override_failure_message(id).is_greater(0)
	assert_int(own).is_equal(34)


## What an own pool has besides its marks (a passive of the monster), and its mastery, changes the monster it is chosen for.
func test_every_own_mastery_and_passive_changes_its_monster() -> void:
	for id in NxContent.species_ids().filter(func(s: StringName) -> bool: return not NxContent.species(s).marks.is_empty()):
		var sp := NxContent.species(id)
		var cards: Array = []                                      # every card its own marks go on, learned
		for m in NxBasics.marks_of(id):
			for b in NxBasics.basics_of(sp).filter(func(x: StringName) -> bool: return NxBasics.begins(m, x)):
				cards.append({kind = "active", node = NxBasics.card_node(b, id, m)})
		var plain := _what(NxBuild.unit(sp, 4, cards))
		for n in NxContent.own_changes(sp):
			assert_bool(_what(NxBuild.unit(sp, 4, cards + [{kind = "passive", node = n}])) == plain).override_failure_message("%s: %s" % [id, n.name]).is_false()
		var mastery := {kind = "mastery", node = NxBasics.mastery_node(id, sp.mastery)}
		assert_bool(_what(NxBuild.unit(sp, 4, cards + [mastery])) == plain).override_failure_message("%s: %s" % [id, sp.mastery.name]).is_false()


## A heavy Surge, with the 3 AP of Core: it strikes a Copy and a Statue, as its card and its preview say.
func test_a_heavy_surge_costs_3_ap_and_takes_2_power() -> void:
	var c := NxBasics.card(&"surge", NxBasics.GENERAL, "Heavy")
	assert_str(CardLines.facts(c)).starts_with("3 AP · announced · 3 dmg · 2 Power")
	assert_str(BattleTerms.card_text(c)).contains("takes 2 Power from a Statue")
	var b := _field(&"emberfang", Vector2i(3, 3), [c])
	var a := b.units[2]
	b.units[1].pos = Vector2i(3, 2)
	a.ap = 2
	assert_bool(b.can_use(0)).is_false()
	a.ap = 3
	assert_bool(b.can_use(0)).is_true()
	var p := b.preview(0, NORTH)
	assert_str(BattleTerms.aim_outcome(b.units[3], p.units[3])).is_equal("HP 5→2")
	assert_bool(b.use_skill(0, NORTH)).is_true()
	assert_array([a.ap, b.units[3].hp, b.units[1].hp]).is_equal([0, 5, 3])
	_next_turn(b, a)
	assert_array([b.units[3].hp, b.units[1].hp]).is_equal([2, 3])


## As it announces: pulled, pushed, held, from so many squares away or in the squares of the attack.
func test_what_an_attack_does_as_it_is_announced() -> void:
	for case: Array in [
			[&"abysskraken", "Grasping", Vector2i(3, 2), Vector2i(3, 3), 0],       # within 2, 1 closer
			[&"abysskraken", "Grasping", Vector2i(4, 4), Vector2i(4, 4), 0],       # beside it: nowhere closer to go
			[&"thunderdrum", "Drumming", Vector2i(2, 4), Vector2i(1, 4), 0],        # beside it, pushed 1
			[&"nightcoil", "Constricting", Vector2i(3, 3), Vector2i(3, 3), 1],     # in it and beside it: held
			[&"nightcoil", "Constricting", Vector2i(3, 2), Vector2i(3, 2), 0]]:     # in it, not beside it: a hold reaches no further
		var x := _field(case[0], case[2], [_own(case[0], &"surge", case[1])])
		assert_bool(x.use_skill(0, NORTH)).is_true()
		var foe := x.units[3]
		assert_array([foe.pos, int(foe.held > 0), foe.hp]).override_failure_message(str(case)).is_equal([case[3], case[4], 5])


func test_a_skill_goes_out_from_every_own_copy() -> void:
	var x := _field(&"galelocusts", Vector2i(1, 5), [_own(&"galelocusts", &"surge", "Clouding")], 2)      # the others stand at (0, 6) and (1, 6)
	assert_bool(x.use_skill(0, NORTH)).is_true()
	assert_bool(x.pending_area(x.units[2]).has(Vector2i(1, 5))).is_true()
	_next_turn(x, x.units[2])
	assert_int(x.units[3].hp).is_less(5)


## The own Copy falls once the skill has acted, for 1 Power of its Statue; the last Power cannot be spent.
func test_the_own_copy_is_the_price() -> void:
	for case: Array in [[&"ashbloom", "Ashen"], [&"wicklight", "Snuffing"]]:
		var x := _field(case[0], Vector2i(3, 3), [_own(case[0], &"strike", case[1])])
		x.units[3].pending = {skill = 0, dir = 2}
		x.units[0].hp = 1
		assert_bool(x.can_use(0)).is_false()
		x.units[0].hp = 3
		var seen := x.preview(0, NORTH)
		assert_bool(x.use_skill(0, NORTH)).is_true()
		assert_array([x.units[2].alive, x.units[0].hp, x.units[3].hp]).override_failure_message(case[1]).is_equal([false, 2, 4])
		var acted := x.events.any(func(e: Dictionary) -> bool: return e.type == "resolve" and e.unit == 3)      # its turn came next
		assert_bool(acted).override_failure_message(case[1]).is_equal(case[0] == &"ashbloom")
		assert_array([seen.units[2].alive, seen.units[0].hp, seen.units[3].hp]).is_equal([false, 2, x.units[3].hp])


func test_a_line_between_two_own_bodies_strikes_who_stands_in_it() -> void:
	var x := _field(&"kitespirit", Vector2i(3, 5), [_own(&"kitespirit", &"strike", "Strung")])      # between it and its Statue
	assert_bool(x.use_skill(0, NORTH)).is_true()
	assert_int(x.units[3].hp).is_equal(4)
	for crossed: bool in [false, true]:                            # (0, 6) and (3, 3): on a diagonal by Crossed alone
		var c := _own(&"kitespirit", &"strike", "Strung")
		if crossed:
			NxBasics.take(c, &"kitespirit", NxBasics.mark(&"kitespirit", "Crossed"))
		x = _field(&"kitespirit", Vector2i(2, 4), [c], 1)
		x.units[2].pos = Vector2i(3, 3)
		assert_bool(x.use_skill(0, NORTH)).is_true()
		assert_int(x.units[3].hp).is_equal(4 if crossed else 5)


func test_flooding_gated_and_burrowing() -> void:
	var x := _field(&"mirefang", Vector2i(0, 1), [_own(&"mirefang", &"strike", "Flooding")])      # wherever the Flow lies
	x.put_ground(Vector2i(0, 1), NxBattle.FLOW_E)
	assert_bool(x.use_skill(0, NORTH)).is_true()
	assert_int(x.units[3].hp).is_equal(4)
	x = _field(&"gatelion", Vector2i(3, 3), [_own(&"gatelion", &"push", "Gated")])
	assert_bool(x.use_skill(0, NORTH)).is_true()
	assert_array([x.units[3].pos, x.ground(Vector2i(3, 3))]).is_equal([Vector2i(3, 2), NxBattle.BLOCK])
	x = _field(&"dunecrawler", Vector2i(6, 6), [_own(&"dunecrawler", &"swap", "Burrowing")])
	x.put_ground(Vector2i(1, 0), NxBattle.BLOCK)
	assert_bool(x.picks(x.units[2], x.units[2].skills[0]).has(Vector2i(1, 0))).is_true()
	assert_bool(x.use_skill(0, NORTH, Vector2i(1, 0))).is_true()
	assert_array([x.units[2].pos, x.ground(Vector2i(1, 0)), x.ground(Vector2i(3, 4))]).is_equal([Vector2i(1, 0), NxBattle.PLAIN, NxBattle.BLOCK])


func test_tolling_moves_the_whole_board_once() -> void:
	var x := _field(&"bellwarden", Vector2i(3, 3), [_own(&"bellwarden", &"push", "Tolling")], 1)
	assert_bool(x.use_skill(0, NORTH)).is_true()
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 2))
	assert_that(x.units[4].pos).is_equal(Vector2i(0, 5))
	assert_int(x.uses_left(x.units[2], x.units[2].skills[0])).is_equal(0)


## Who fells a Copy takes damage, goes back to its Statue or comes onto the square of the fallen, by any skill of it.
func test_who_fells_it() -> void:
	for case: Array in [[{damage = 2}, 3, Vector2i(3, 4)], [{home = 1}, 5, Vector2i(3, 6)], [{onto = 1}, 5, Vector2i(3, 3)]]:
		for announced: bool in [false, true]:
			var x := _field(&"emberfang", Vector2i(3, 3), [NxContent.card(&"surge" if announced else &"strike")])
			var a := x.units[2]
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
		var x := _field(&"emberfang", Vector2i(3, 3), [NxContent.card(&"strike")], 1)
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


## A species without an own pool: it begins with two cards, and its mastery knot has the pools alone.
func test_a_species_without_an_own_pool_grows_and_fights() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bare := NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).marks.is_empty())
	assert_int(bare.size()).is_equal(NxContent.species_ids().size() - 34)
	var sp := NxContent.species(bare[0])
	assert_array([NxBasics.marks_of(sp.id).size(), NxBuild.unit(sp).skills.size()]).is_equal([0, 2])
	var knot: Dictionary = Growth.fresh(sp.id, rng, 12, 3).tree[-1]
	assert_str(knot.kind).is_equal("mastery")
	assert_int((knot.entries + knot.extra).size()).is_equal(4)
	assert_bool((knot.entries + knot.extra).any(func(e: Dictionary) -> bool: return e.side == "own")).is_false()


## Searing: a mark on a card may give its whole monster something beside, here for who fells it.
func test_a_mark_on_a_card_may_give_its_monster_something_beside() -> void:
	var a := NxBuild.unit(NxContent.species(&"emberfang"))
	assert_str(String(a.skills[0].marked[0].name)).is_equal("Searing")
	assert_dict(a.felled).is_equal({"damage": 1})
	assert_str(String(a.skills[0].marked[0].text)).contains("who fells its Copy takes 1 damage")


## The board is told where an aimed Surge does something as it is announced, and what: a hold only beside the monster.
func test_the_board_is_told_what_an_aimed_surge_does_as_it_is_announced() -> void:
	var x := _field(&"nightcoil", Vector2i(3, 2), [_own(&"nightcoil", &"surge", "Constricting")])
	assert_dict(x.announce_reach(x.units[2], x.units[2].skills[0], NORTH)).is_equal({Vector2i(3, 3): ["hold"]})
	x = _field(&"thunderdrum", Vector2i(3, 2), [_own(&"thunderdrum", &"surge", "Drumming")])
	var reach := x.announce_reach(x.units[2], x.units[2].skills[0], NORTH)
	assert_array(reach.keys()).contains_exactly_in_any_order([Vector2i(3, 3), Vector2i(4, 4), Vector2i(3, 5), Vector2i(2, 4)])
	assert_array(reach[Vector2i(3, 3)]).is_equal(["push"])
	assert_dict(x.announce_reach(x.units[2], NxContent.card(&"strike"), NORTH)).is_empty()
