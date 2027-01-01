extends GdUnitTestSuite
## The opponent (`NxAi`): what it sees in a fall, a wound and a Copy that is missing, its styles and its levels.

const Shapes := preload("res://tests/battle/shapes.gd")


func _card(name: String, kind: StringName, cost: int, damage: int, shape: StringName) -> Dictionary:
	return Shapes.filled({id = StringName(name.to_lower()), name = name, kind = kind, cost = cost, damage = damage, push = 0, category = [], shape = shape, reach = 0,
			lays = &"block", hits = 1, uses = 0, gives = {}})


func _monster(name: String, speed: int, cards: Array) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 4
	u.max_ap = 2
	u.movement = 1
	u.speed = speed
	u.power = 3
	for c: Dictionary in cards:
		u.skills.append(c)
	return u


## An empty board of 7 × 7, A at (3, 6) with its Copy (unit 2) against B at (3, 0) with its Copy (unit 3); A acts first.
func _duel(cards: Array) -> NxBattle:
	NxBattle.SIZE = 7
	var a := _monster("A", 50, cards)
	var b := _monster("B", 40, [_card("Rend", &"surge", 2, 3, &"front")])
	var x := NxBattle.new()
	x.terrain.resize(49)
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	x._call_copy(x.units[0])
	x._call_copy(x.units[1])
	x.start()
	x.events.clear()
	return x


func _play(x: NxBattle, plan: Array[Dictionary]) -> void:
	for a in plan:
		NxAi.act(x, a)


const BITE := ["Bite", &"strike", 2, 1, &"front"]
const REND := ["Rend", &"surge", 2, 3, &"front"]


func test_it_fells_a_copy_that_is_nearly_down() -> void:
	for style in 3:
		for level in 3:
			var x := _duel([_card.callv(BITE)])
			x.units[2].pos = Vector2i(1, 4)
			x.units[3].pos = Vector2i(1, 2)
			x.units[3].hp = 1
			_play(x, NxAi._search(x, NxAi.LEVELS[level], style).plan)      # what it finds; what it plays may be less
			assert_bool(x.units[3].alive).override_failure_message("style %d, level %d" % [style, level]).is_false()


func test_a_copy_that_falls_before_its_turn_counts_more() -> void:
	var early := _duel([_card.callv(BITE)])
	early._damage(early.units[3], 4, "test", &"edge")
	var late := _duel([_card.callv(BITE)])
	late.queue = [3, 2] as Array[int]
	late.turn = 1
	late._damage(late.units[3], 4, "test", &"edge")
	assert_float(NxAi._missed(early, 0)).is_equal(NxAi.TURN * 2)
	assert_float(NxAi._missed(late, 0)).is_equal(NxAi.TURN)
	assert_float(NxAi._missed(early, 1)).is_equal(-NxAi.TURN * 2)
	assert_float(NxAi.score(early, 0)).is_greater(NxAi.score(late, 0))


func test_a_wound_counts_more_the_closer_the_copy_is_to_its_fall() -> void:
	var x := _duel([_card.callv(BITE)])
	var worth := []
	for hp in [4, 3, 2, 1]:
		x.units[3].hp = hp
		worth.append(NxAi.score(x, 0))
	assert_float(worth[1] - worth[0]).is_greater(0.0)
	assert_float(worth[2] - worth[1]).is_greater(worth[1] - worth[0])
	assert_float(worth[3] - worth[2]).is_greater(worth[2] - worth[1])


func test_an_ally_that_can_still_strike_makes_a_wound_worth_more() -> void:
	var x := _duel([_card.callv(BITE)])
	x.units[2].pos = Vector2i(3, 5)
	x.units[3].pos = Vector2i(3, 3)
	x.units[3].hp = 2
	var near := NxAi._risk(x, x.units[3], NxAi._turns(x))
	x.units[2].pos = Vector2i(0, 6)
	x.units[3].pos = Vector2i(6, 0)
	assert_float(near).is_greater(NxAi._risk(x, x.units[3], NxAi._turns(x)))


func test_an_attack_on_a_statue_counts_more_when_nobody_can_answer() -> void:
	var x := _duel([_card.callv(REND)])
	x.units[2].pos = Vector2i(3, 1)
	x.use_skill(0, 0)
	var answered := NxAi._held(x, x.units[1], 3, 0, 2, NxAi._turns(x), {})
	x.units[3].alive = false
	assert_float(NxAi._held(x, x.units[1], 3, 0, 2, NxAi._turns(x), {})).is_greater(answered)


func test_every_style_and_level_takes_the_win_by_the_fall_of_a_copy() -> void:
	for style in 3:
		for level in 3:
			var x := _duel([_card.callv(REND), _card.callv(BITE)])
			x.units[2].pos = Vector2i(4, 1)                      # beside the Statue and beside the Copy
			x.units[3].pos = Vector2i(4, 0)
			x.units[3].hp = 1
			x.units[1].hp = 1
			_play(x, NxAi.plan(x, level, style))
			assert_int(x.winner).override_failure_message("style %d, level %d" % [style, level]).is_equal(0)
	for level in 3:                                              # no slip overlooks it
		for hp in [1, 2, 3]:                                     # other positions, other draws
			var x := _duel([_card.callv(BITE)])
			x.units[1].hp = 1
			x.units[2].pos = Vector2i(3, 2)
			x.units[2].hp = hp
			x.units[3].pos = Vector2i(3, 1)
			x.units[3].hp = 1
			_play(x, NxAi.plan(x, level))
			assert_int(x.winner).override_failure_message("level %d" % level).is_equal(0)


func test_the_styles_choose_their_own_target() -> void:
	var held := []
	for style: int in [NxAi.HUNTER, NxAi.STATUES]:
		var x := _duel([_card.callv(REND)])
		x.units[2].pos = Vector2i(3, 1)                          # the Statue to the north, the Copy to the east
		x.units[2].pace = 0
		x.units[3].pos = Vector2i(4, 1)
		x.units[3].hp = 3
		x.units[3].held = 1
		_play(x, NxAi.plan(x, NxAi.HARD, style))
		held.append(x.pending_area(x.units[2]))
	assert_array(held[0]).is_equal([Vector2i(4, 1)])
	assert_array(held[1]).is_equal([Vector2i(3, 0)])


func test_the_same_position_gives_the_same_plan() -> void:
	for style in 3:
		for level in 3:
			var x := _duel([_card.callv(REND), _card.callv(BITE)])
			assert_array(NxAi.plan(x, level, style)).is_equal(NxAi.plan(x.clone(), level, style))


func test_easy_walks_as_far_as_hard() -> void:
	var x := _duel([_card.callv(BITE)])
	x.units[2].pace = 3
	x.units[2].pos = Vector2i(0, 4)
	x.units[3].pos = Vector2i(0, 0)
	x.units[3].hp = 1
	_play(x, NxAi._search(x, NxAi.LEVELS[0], NxAi.FREE).plan)      # what it finds; what it plays may be less
	assert_bool(x.units[3].alive).is_false()


## What a turn is worth to who plays it.
func _worth(x: NxBattle, plan: Array[Dictionary]) -> float:
	var y := x.clone(true)
	NxAi._play(y, plan)
	return NxAi.score(y, 0)


func test_easy_and_normal_slip_and_never_by_more_than_their_level_allows() -> void:
	var slips := [0, 0]
	for k in 24:
		var x := _duel([_card.callv(REND), _card.callv(BITE)])
		x.units[2].pos = Vector2i(1 + k % 5, 2 + k / 12)
		x.units[3].pos = Vector2i(1 + (k / 5 + 2 * k) % 5, 1)
		x.units[3].hp = 1 + k % 3
		for level in 2:
			var sharp: Dictionary = NxAi.LEVELS[level].merged({slip = 0.0}, true)
			var best := _worth(x, NxAi._search(x, sharp, NxAi.FREE).plan)
			var less := best - _worth(x, NxAi.plan(x, level))
			assert_float(less).is_less_equal(NxAi.LEVELS[level].slip + 1.0)
			slips[level] += int(less > 1.0)
	assert_int(slips[1]).is_greater(0)
	assert_int(slips[0]).is_greater(0)
	assert_float(NxAi.LEVELS[NxAi.HARD].slip).is_equal(0.0)


func test_two_positions_that_differ_are_never_taken_for_one() -> void:
	var x := _duel([_card.callv(REND)])
	x.units[3].pending = {skill = 0, dir = 0}
	var y := x.clone()
	y.units[3].pending.dir = 1
	assert_bool(NxAi._key(x) == NxAi._key(y)).is_false()
	assert_bool(NxAi._key(x) == NxAi._key(x.clone())).is_true()


# ---------------------------------------------------------------- thinking of the answer

## A's Copy beside B's Statue and beside B's Copy, which can walk away but not answer in any other way.
func _choice() -> NxBattle:
	var x := _duel([_card.callv(REND)])
	x.units[2].pos = Vector2i(3, 1)
	x.units[2].pace = 0
	x.units[3].pos = Vector2i(4, 1)
	x.units[3].hp = 3
	x.units[3].skills = [] as Array[Dictionary]
	return x


func test_hard_announces_nothing_the_other_side_just_leaves() -> void:
	for style in 3:                                              # even one that hunts Copies: this one would step aside
		var x := _choice()
		_play(x, NxAi.plan(x, NxAi.HARD, style))
		assert_array(x.pending_area(x.units[2])).override_failure_message("style %d" % style).is_equal([Vector2i(3, 0)])


func test_an_attack_that_is_left_is_worth_nothing_once_it_is_played_on() -> void:
	var x := _choice()
	var values := []
	for dir in [1, 0]:                                           # at the Copy, at the Statue
		var y := x.clone(true)
		y.use_skill(0, dir)
		values.append(NxAi._played_on(y, 2, y.round_no, 50, 0, NxAi.FREE))
		assert_int(y.active().index).is_equal(2)                 # its own next turn: the attack has acted
		assert_int(y.units[1].hp).is_equal(3 if dir == 1 else 3 - NxBattle.HIT_POWER)
	assert_float(values[1]).is_greater(values[0] + NxAi.POWER)


func test_playing_on_takes_an_ally_for_an_ally() -> void:
	NxBattle.SIZE = 7
	var mine := _monster("A", 50, [_card.callv(REND)])
	var ally := _monster("C", 45, [_card.callv(BITE)])
	var foe := _monster("B", 10, [_card.callv(BITE)])
	var x := NxBattle.new()
	x.terrain.resize(49)
	var k := 0
	for m: NxUnit in [mine, ally, foe]:
		NxBattle._mould(m, int(k == 2))
		x._raise_statue(int(k == 2), k % 2, m, [Vector2i(3, 6), Vector2i(6, 6), Vector2i(3, 0)][k])
		k += 1
	for st in x.units.duplicate():
		x._call_copy(st)
	x.start()
	x.units[3].pos = Vector2i(0, 3)
	x.units[4].pos = Vector2i(2, 2)
	x.units[5].pos = Vector2i(2, 1)
	x.units[5].hp = 1
	x.end_turn()
	NxAi._played_on(x, 3, 1, 50, 0, NxAi.FREE)
	assert_bool(x.units[5].alive).is_false()                      # the ally fells who stands beside it, and not its own side
	assert_bool(x.units[3].alive).is_true()


func test_a_search_within_a_search_leaves_nothing_behind() -> void:
	var x := _duel([_card.callv(REND), _card.callv(BITE)])
	var alone := NxAi.score(x, 0)
	NxAi.plan(x, NxAi.HARD, NxAi.HUNTER)
	assert_int(NxAi._style).is_equal(NxAi.FREE)
	assert_bool(NxAi._since.is_empty()).is_true()
	assert_bool(NxAi._planning).is_false()
	assert_float(NxAi.score(x, 0)).is_equal(alone)


func test_the_search_never_stops_before_the_first_skills_are_tried() -> void:
	var x := _duel([_card.callv(BITE)])
	x.units[2].pace = 3
	x.units[2].pos = Vector2i(0, 4)
	x.units[3].pos = Vector2i(0, 0)
	x.units[3].hp = 1
	var level: Dictionary = NxAi.LEVELS[NxAi.HARD].duplicate()
	level.patience = 0
	var y := NxAi._search(x, level, NxAi.FREE)
	_play(x, y.plan)
	assert_bool(x.units[3].alive).is_false()


# ---------------------------------------------------------------- what the cards say

func test_it_reads_how_hard_and_how_far_a_skill_strikes_from_its_card() -> void:
	var x := _duel([_card.callv(BITE)])                          # 1 Movement, 2 AP, 2 of them for Bite, 1 square
	assert_array(NxAi._strikes(x.units[2])).is_equal([1, 2])
	x.units[2].skills[0].cost = 1
	NxAi._biting.clear()
	assert_array(NxAi._strikes(x.units[2])).is_equal([1, 3])
	x.units[2].skills[0].damage = 3                              # held to what the rules let a skill at once deal
	NxAi._biting.clear()
	assert_int(NxAi._strikes(x.units[2])[0]).is_equal(NxBattle.AT_ONCE_MOST)
	x.units[2].skills[0].basic = &"strike"      # a Strike deals what its card says
	NxAi._biting.clear()
	assert_int(NxAi._strikes(x.units[2])[0]).is_equal(3)
	assert_float(NxAi._danger(12.0, 4, 3)).is_equal(6.0)         # two blows
