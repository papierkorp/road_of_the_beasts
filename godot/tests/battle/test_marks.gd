extends GdUnitTestSuite
## The basic skills with the marks of the pools (docs/battle/monsters.md §3): what a card says is what happens.

const N := 0
const E := 1
const S := 2
const W := 3


func _monster(name: String, speed: int, cards: Array, traits: Array = []) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 6
	u.max_ap = 9
	u.movement = 3
	u.speed = speed
	u.copies = 1
	u.power = 4
	u.traits.assign(traits)
	u.skills.assign(cards)
	return u


## On an empty board of 7 × 7: A with its cards at (3, 4), its Statue at (3, 6) · the enemy B at `foe`, its Statue at (3, 0) · the own C at
## `friend`, its Statue at (0, 6); `friend` outside the board: there is none. All with 6 HP, 9 AP and 4 Power; A is first, B last.
func _board(cards: Array, foe := Vector2i(3, 3), friend := Vector2i(-1, -1), traits: Array = []) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	var own := friend.x >= 0
	var all := [[_monster("A", 90, cards, traits), 0, 0, Vector2i(3, 6)], [_monster("B", 10, [NxContent.card(&"surge"), NxContent.card(&"strike")]), 1, 0, Vector2i(3, 0)]]
	if own:
		all.append([_monster("C", 50, [NxContent.card(&"strike")]), 0, 1, Vector2i(0, 6)])
	for m: Array in all:
		NxBattle._mould(m[0], m[1])
		x._raise_statue(m[1], m[2], m[0], m[3])
	for k in all.size():
		x._call_copy(x.units[k])
	var at := [Vector2i(3, 4), foe, friend]
	for k in all.size():
		x.units[all.size() + k].pos = at[k]
	x.start()
	return x


func _a(x: NxBattle) -> NxUnit: return _copy(x, "A")
func _b(x: NxBattle) -> NxUnit: return _copy(x, "B")
func _c(x: NxBattle) -> NxUnit: return _copy(x, "C")


func _copy(x: NxBattle, name: String) -> NxUnit:
	return x.units.filter(func(u: NxUnit) -> bool: return u.copy_of >= 0 and x.units[u.copy_of].mould.name == name).back()


## The basic skill `base` with the marks `marks` in this order: [pool, name] each; the first is the one it is learned with. Each must go on it.
func _card(base: StringName, marks: Array) -> Dictionary:
	var c := NxBasics.card(base, marks[0][0], marks[0][1])
	assert_str(String(c.marked[0].name)).override_failure_message("%s does not go on %s" % [marks[0][1], base]).is_equal(marks[0][1])
	for m: Array in marks.slice(1):
		var its := NxBasics.mark(m[0], m[1])
		assert_str(NxBasics.why(c, its)).override_failure_message("%s on %s" % [m[1], c.name]).is_equal("")
		NxBasics.take(c, m[0], its)
	return c


## Uses the first card facing north; what was announced acts.
func _use(x: NxBattle, at := NxBattle.NOWHERE, i := 0) -> void:
	assert_bool(x.use_skill(i, N, at)).is_true()


func _act(x: NxBattle) -> void:
	for k in 12:
		if _a(x).pending.is_empty():
			return
		x.end_turn()


func _blocks(x: NxBattle) -> int:
	return x.terrain.count(NxBattle.BLOCK)


func _same(got: Variant, want: Variant, what: String) -> void:
	assert_that(got).override_failure_message("%s: %s instead of %s" % [what, got, want]).is_equal(want)


## The foe for a test of each basic skill: in reach of a Pull, of the others, away for a Move.
func _foe(b: StringName) -> Vector2i:
	return Vector2i(3, 2) if b == &"pull" else Vector2i(3, 3) if b != &"move" else Vector2i(0, 0)


func test_the_bare_ones() -> void:
	var x := _board([NxContent.card(&"strike")])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos, _a(x).ap], [5, Vector2i(3, 3), Vector2i(3, 4), 7], "Strike")
	x = _board([NxContent.card(&"surge")])
	_use(x)
	assert_bool(x.active() == _b(x)).is_true()                     # it ends the turn
	_act(x)
	_same(_b(x).hp, 4, "Surge")
	x = _board([NxContent.card(&"push")])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).ap], [6, Vector2i(3, 2), 8], "Push")
	x = _board([NxContent.card(&"pull")], Vector2i(3, 2))
	_use(x)
	_same([_b(x).hp, _b(x).pos], [6, Vector2i(3, 3)], "Pull")
	x = _board([NxContent.card(&"move")], Vector2i(0, 0))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 2), "Move")
	x = _board([NxContent.card(&"move")], Vector2i(3, 2))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 3), "Move, somebody in the way")
	assert_bool(x.can_use(0)).is_false()                           # once a turn


func test_every_strike_goes_once_a_turn_and_takes_power_from_a_bare_statue() -> void:
	var x := _board([_card(&"strike", [[&"general", "Long"]]), _card(&"strike", [[&"kin_stone", "Shoving"]])])
	_use(x)
	_use(x, NxBattle.NOWHERE, 1)
	_same(_b(x).hp, 4, "two Strikes")
	assert_bool(x.can_use(0) or x.can_use(1)).is_false()
	x = _board([_card(&"strike", [[&"general", "Long"]])], Vector2i(6, 0))
	_a(x).pos = Vector2i(3, 2)
	_b(x).alive = false
	_use(x)
	_same(x.units[1].hp, 3, "the exposed Statue")


func test_beast() -> void:
	var x := _board([_card(&"strike", [[&"kin_beast", "Charging"]])])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos], [5, Vector2i(3, 2), Vector2i(3, 3)], "Charging Strike")
	x = _board([_card(&"strike", [[&"kin_beast", "Charging"], [&"kin_stone", "Shoving"]])])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 2)], "Charging Shoving Strike")
	x = _board([_card(&"surge", [[&"kin_beast", "Charging"]])])
	_use(x)
	_act(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos], [4, Vector2i(3, 2), Vector2i(3, 3)], "Charging Surge")
	x = _board([_card(&"surge", [[&"kin_beast", "Charging"]])], Vector2i(0, 0))
	_use(x)
	_act(x)
	_same(_a(x).pos, Vector2i(3, 3), "Charging Surge, nobody there")
	x = _board([_card(&"push", [[&"kin_beast", "Charging"]])])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 2), Vector2i(3, 3)], "Charging Push")
	x = _board([_card(&"pull", [[&"kin_beast", "Hauling"]])], Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 4), Vector2i(3, 5)], "Hauling Pull")
	x = _board([_card(&"move", [[&"kin_beast", "Barging"]])])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 2)], "Barging Move")
	x = _board([_card(&"move", [[&"kin_beast", "Trampling"]])], Vector2i(2, 3), Vector2i(4, 2))
	_use(x)
	_same([_a(x).pos, _b(x).pos, _c(x).pos], [Vector2i(3, 2), Vector2i(1, 3), Vector2i(5, 2)], "Trampling Move: who stands beside its way is pushed off it")


func test_winged() -> void:
	for b in NxBasics.FOR_ALL:
		var x := _board([_card(b, [[&"kin_winged", "Flitting"]])], _foe(b))
		_use(x)
		_same([x.active() == _a(x), _a(x).free_steps], [true, 1], "Flitting %s" % b)
		x.step(E)
		_same(_a(x).pos, Vector2i(4, 4) if b != &"move" else Vector2i(4, 2), "Flitting %s, the step" % b)
		if b == &"surge":
			assert_bool(x.active() == _a(x)).is_false()
	var x := _board([_card(&"strike", [[&"kin_winged", "Strafing"]])])
	_use(x)
	_same([_b(x).hp, _a(x).pos], [5, Vector2i(3, 2)], "Strafing Strike: it strikes, then flies over who it struck")
	x = _board([_card(&"move", [[&"kin_winged", "Soaring"]])])
	_use(x)
	_same(_a(x).pos, Vector2i(3, 2), "Soaring Move")
	x = _board([_card(&"surge", [[&"kin_winged", "Circling"]])], Vector2i(0, 0))
	_use(x)
	_same(_a(x).free_steps, 0, "Circling Surge, announced")
	_act(x)
	_same(_a(x).free_steps, 1, "Circling Surge, once it has acted")


func test_scaled() -> void:
	var x := _board([_card(&"strike", [[&"kin_scaled", "Running"]])], Vector2i(3, 1))
	_use(x)
	_same([_b(x).hp, _a(x).pos], [5, Vector2i(3, 2)], "Running Strike")
	x = _board([_card(&"surge", [[&"kin_scaled", "Running"]])], Vector2i(3, 1))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 2), "Running Surge: runs, then announces")
	x = _board([_card(&"surge", [[&"kin_scaled", "Rushing"]])], Vector2i(0, 0))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 4), "Rushing Surge: announced where it stands")
	_b(x).pos = Vector2i(3, 1)
	x.units[1].pos = Vector2i(6, 6)
	_act(x)
	_same([_a(x).pos, _b(x).hp], [Vector2i(3, 2), 4], "Rushing Surge: runs as it acts")
	x = _board([_card(&"push", [[&"kin_scaled", "Running"]])], Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 3)], "Running Push")
	x = _board([_card(&"pull", [[&"kin_scaled", "Running"], [&"kin_scaled", "Coiling"]])], Vector2i(3, 1))
	_use(x)
	_same([_a(x).pos, _b(x).pos], [Vector2i(3, 3), Vector2i(3, 4)], "Running Coiling Pull")
	x = _board([_card(&"move", [[&"kin_scaled", "Slithering"]])], Vector2i(0, 0))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 1), "Slithering Move: 1 further")


func test_stone() -> void:
	var x := _board([_card(&"strike", [[&"kin_stone", "Shoving"]])])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos], [5, Vector2i(3, 2), Vector2i(3, 4)], "Shoving Strike")
	x = _board([_card(&"surge", [[&"general", "Fierce"]])])
	_use(x)
	_act(x)
	_same(_b(x).hp, 3, "Fierce Surge")
	x = _board([_card(&"push", [[&"general", "Far"]])])
	_use(x)
	_same(_b(x).pos, Vector2i(3, 1), "Far Push")
	x = _board([_card(&"strike", [[&"kin_stone", "Throwing"]])], Vector2i(3, 3), Vector2i(3, 2))
	_use(x)
	_same([_b(x).hp, _b(x).pos], [5, Vector2i(3, 1)], "Throwing Strike, over another")
	x = _board([_card(&"move", [[&"kin_stone", "Ramming"]])], Vector2i(3, 2))
	x.units[1].pos = Vector2i(6, 0)
	_use(x)
	_same([_a(x).pos, _b(x).pos], [Vector2i(3, 3), Vector2i(3, 0)], "Ramming Move")
	x = _board([_card(&"strike", [[&"kin_stone", "Braced"]])])
	_use(x)
	x.end_turn()
	_b(x).ap = 9
	assert_bool(x.use_skill(1, S)).is_true()
	_same(_a(x).hp, 6, "Braced Strike: −1 dmg taken")
	x = _board([NxContent.card(&"strike")], Vector2i(3, 3), Vector2i(-1, -1), [&"surefoot"])
	x._damage(_a(x), 1, "a test", &"skill")
	x._damage(_a(x), 1, "a test", &"skill")
	_same(_a(x).hp, 5, "Surefooted: the first hit of a round 1 less, the second not")


func test_flora() -> void:
	for b: StringName in [&"strike", &"push"]:
		var x := _board([_card(b, [[&"kin_flora", "Rooted"]])], Vector2i(3, 5))
		_a(x).pos = Vector2i(0, 0)
		_use(x)
		_same([_b(x).hp, _b(x).pos], [5, Vector2i(3, 5)] if b == &"strike" else [6, Vector2i(3, 4)], "Rooted %s" % b)
	var x := _board([_card(&"pull", [[&"kin_flora", "Rooted"]])], Vector2i(3, 4))
	_a(x).pos = Vector2i(0, 0)
	_use(x)
	_same(_b(x).pos, Vector2i(3, 5), "Rooted Pull")
	x = _board([_card(&"move", [[&"kin_flora", "Rooted"]])], Vector2i(0, 0))
	_a(x).pos = Vector2i(0, 3)
	_same(x.picks(_a(x), _a(x).skills[0]), [Vector2i(0, 3), Vector2i(3, 6)] as Array[Vector2i], "Rooted Move, where it may begin")
	_use(x, Vector2i(3, 6))
	_same(_a(x).pos, Vector2i(3, 4), "Rooted Move")
	x = _board([_card(&"strike", [[&"kin_flora", "Rooted"]])], Vector2i(3, 3))
	_use(x)
	_same(_b(x).hp, 6, "Rooted Strike: from its Statue, though an enemy stands ahead of its Copy")
	x = _board([_card(&"surge", [[&"kin_flora", "Steady"]])])
	_use(x)
	x._push(_a(x), Vector2i(1, 0), 1)
	_same(_a(x).pos, Vector2i(3, 4), "Steady Surge: nothing moves it")
	_act(x)
	x._push(_a(x), Vector2i(1, 0), 1)
	_same([_b(x).hp, _a(x).pos], [4, Vector2i(4, 4)], "Steady Surge has acted")
	x = _board([_card(&"strike", [[&"kin_flora", "Homing"]])])
	_use(x)
	_same([_b(x).hp, _a(x).pos], [5, Vector2i(3, 6)], "Homing Strike")


func test_spirit() -> void:
	var x := _board([_card(&"move", [[&"kin_spirit", "Passing"]])])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 3), Vector2i(3, 2)], "Passing Move: through who stands in the way")
	x = _board([_card(&"move", [[&"kin_spirit", "Trading"]])], Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 4), Vector2i(3, 2)], "Trading Move")
	x = _board([_card(&"surge", [[&"kin_spirit", "Sparing"]])], Vector2i(0, 0), Vector2i(3, 2))
	_use(x)
	_c(x).pos = Vector2i(3, 3)
	_act(x)
	_same(_c(x).hp, 6, "Sparing Surge")
	x = _board([_card(&"move", [[&"kin_spirit", "Mirrored"]])], Vector2i(0, 0), Vector2i(0, 3))
	assert_bool(x.picks(_a(x), _a(x).skills[0]).has(Vector2i(0, 3))).is_true()
	_use(x, Vector2i(0, 3))
	_same([_a(x).pos, _c(x).pos], [Vector2i(0, 3), Vector2i(3, 4)], "Mirrored Move")


func test_swarm_uses_its_cards_more_than_once() -> void:
	for b: StringName in [&"strike", &"push", &"pull", &"move"]:
		var y := _board([_card(b, [[&"kin_swarm", "Swarming"]])], _foe(b))
		_a(y).ap = 9
		for k in 2:
			_b(y).pos = _foe(b)
			_a(y).pos = Vector2i(3, 4)
			assert_bool(y.can_use(0)).override_failure_message("%s, use %d" % [b, k + 1]).is_true()
			_use(y)
		_same([y.can_use(0), _a(y).ap], [false, 9 - 2 * int(_a(y).skills[0].cost)], "Swarming %s" % b)
	var x := _board([_card(&"surge", [[&"kin_swarm", "Sending"]])], Vector2i(0, 0), Vector2i(0, 4))
	_use(x)
	_same(_c(x).pos, Vector2i(0, 3), "Sending Surge, as it is announced")
	x = _board([_card(&"push", [[&"kin_swarm", "Sending"]])], Vector2i(3, 3), Vector2i(0, 4))
	_use(x)
	_same(_c(x).pos, Vector2i(0, 3), "Sending Push")
	x = _board([_card(&"pull", [[&"kin_swarm", "Gathering"]])], Vector2i(0, 0), Vector2i(3, 1))
	_use(x)
	_same(_c(x).pos, Vector2i(3, 3), "Gathering Pull")
	x = _board([_card(&"move", [[&"kin_swarm", "Joining"]])], Vector2i(0, 0), Vector2i(6, 3))
	_use(x, Vector2i(6, 4))
	_same(_a(x).pos, Vector2i(6, 4), "Joining Move")


func test_aquatic() -> void:
	var x := _board([_card(&"strike", [[&"kin_aquatic", "Dragging"]])], Vector2i(3, 2))
	_use(x)
	_same([_b(x).hp, _b(x).pos], [5, Vector2i(3, 3)], "Dragging Strike")
	x = _board([_card(&"strike", [[&"kin_aquatic", "Dragging"]])], Vector2i(3, 2), Vector2i(3, 3))
	_use(x)
	_same([_b(x).hp, _c(x).hp], [6, 5], "Dragging Strike: the first one only")
	x = _board([_card(&"surge", [[&"kin_aquatic", "Dragging"]])], Vector2i(3, 2))
	_use(x)
	_act(x)
	_same([_b(x).hp, _b(x).pos], [4, Vector2i(3, 3)], "Dragging Surge")
	x = _board([_card(&"pull", [[&"general", "Long"]])], Vector2i(3, 1))
	_use(x)
	_same(_b(x).pos, Vector2i(3, 2), "Long Pull")
	x = _board([_card(&"move", [[&"kin_aquatic", "Towing"]])], Vector2i(3, 5))
	_use(x)
	_same([_a(x).pos, _b(x).pos], [Vector2i(3, 2), Vector2i(3, 3)], "Towing Move")
	x = _board([_card(&"strike", [[&"kin_aquatic", "Eddying"]])], Vector2i(5, 4))
	_use(x)
	_same(_b(x).pos, Vector2i(4, 4), "Eddying Strike")


func test_the_general_marks_and_fire_make_it_larger() -> void:
	for b: StringName in [&"strike", &"surge", &"push"]:
		var x := _board([_card(b, [[&"general", "Wide"]]), _card(b, [[&"general", "Long"]]), _card(b, [[&"elem_fire", "Blazing"]])], Vector2i(0, 0))
		_same(range(3).map(func(i: int) -> int: return x.area(_a(x), _a(x).skills[i], N).size()), [3, 2, 4], "Wide, Long and Blazing %s" % b)
	var x := _board([_card(&"move", [[&"elem_fire", "Heated"]]), NxContent.card(&"strike")], Vector2i(0, 0))
	_use(x)
	_same(x.area(_a(x), _a(x).skills[1], N).size(), 3, "Heated Move: its next Strike is larger")
	_use(x, NxBattle.NOWHERE, 1)
	_same(x.area(_a(x), _a(x).skills[1], N).size(), 1, "and only that one")
	x = _board([_card(&"move", [[&"elem_fire", "Heated"]]), NxContent.card(&"surge")], Vector2i(2, 1))
	_use(x)
	_use(x, NxBattle.NOWHERE, 1)
	_act(x)
	_same(_b(x).hp, 4, "Heated Move: its next Surge is larger")
	x = _board([_card(&"move", [[&"general", "Far"]])], Vector2i(0, 0))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 1), "Far Move")


func test_what_goes_beyond_the_largest_shape_is_lost() -> void:
	var c := _card(&"strike", [[&"general", "Wide"]])
	for k in 5:
		NxMarks.put(c, {bigger = 1})
	_same([c.shape, c.damage], [&"block", 1], "the largest shape")
	var x := _board([c])
	_a(x).stoked = 3
	_same(x.widened(_a(x), c).damage, 1, "stoked beyond the largest")


func test_water() -> void:
	for b: StringName in [&"strike", &"push", &"pull", &"surge", &"move"]:
		var x := _board([_card(b, [[&"elem_water", "Flowing"]])], _foe(b))
		_use(x)
		if b == &"surge":
			_same(x.ground(Vector2i(3, 3)), NxBattle.PLAIN, "Flowing Surge, not yet")
			_act(x)
		var at: Vector2i = {&"strike": Vector2i(3, 3), &"push": Vector2i(3, 2), &"pull": Vector2i(3, 3), &"surge": Vector2i(3, 3), &"move": Vector2i(3, 4)}[b]
		_same(x.ground(at), NxBattle.FLOW_N + (S if b == &"pull" else N), "Flowing %s" % b)
	var x := _board([_card(&"move", [[&"elem_water", "Flowing"]])], Vector2i(0, 0))
	x.terrain[x._at(Vector2i(3, 3))] = NxBattle.FLOW_E             # a run ends on a Flow that takes it in, and goes along
	_same(x.preview(0, N).units[2].pos, Vector2i(4, 3), "a Move onto a Flow, seen before")
	_use(x)
	_same(_a(x).pos, Vector2i(4, 3), "a Move onto a Flow")
	x = _board([_card(&"strike", [[&"elem_water", "Drifting"]])])
	_use(x)
	_same(x.ground(Vector2i(3, 4)), NxBattle.FLOW_N, "Drifting Strike")


func test_earth() -> void:
	for b: StringName in [&"strike", &"surge", &"push", &"pull"]:
		var x := _board([_card(b, [[&"elem_earth", "Walling"]])], _foe(b))
		_same(x.picks(_a(x), _a(x).skills[0]).size(), 3 if b != &"pull" else 4, "Walling %s, where" % b)
		_use(x, Vector2i(4, 4))
		_same([x.ground(Vector2i(4, 4)), _blocks(x)], [NxBattle.BLOCK, 1], "Walling %s" % b)
	var x := _board([_card(&"move", [[&"elem_earth", "Shedding"]])], Vector2i(0, 0))
	_use(x)
	_same([_a(x).pos, x.ground(Vector2i(3, 4))], [Vector2i(3, 2), NxBattle.BLOCK], "Shedding Move")
	x = _board([_card(&"strike", [[&"elem_earth", "Penning"]])])
	_use(x)
	_same(x.ground(Vector2i(3, 2)), NxBattle.BLOCK, "Penning Strike")


func test_wood_and_shadow_count_their_uses() -> void:
	for b in NxBasics.FOR_ALL:
		var x := _board([_card(b, [[&"elem_wood", "Growing"]])], _foe(b))
		_use(x)
		_same([_a(x).hp, _a(x).max_hp], [7, 7], "Growing %s" % b)
		for k in 2:
			NxMarks._give(x, _a(x), _a(x).skills[0])
		_same(_a(x).hp, 8, "Growing %s, twice a battle" % b)
		x = _board([_card(b, [[&"elem_shadow", "Covered"]])], _foe(b))
		_use(x)
		assert_bool(_a(x).ward).is_true()
		var left := 1 if b in [&"strike", &"surge"] else 0
		for k in 2:
			_a(x).ward = false
			NxMarks._give(x, _a(x), _a(x).skills[0])
			_same(_a(x).ward, k < left, "Covered %s, use %d" % [b, k + 2])
	var x := _board([_card(&"push", [[&"elem_wood", "Nursing"]])], Vector2i(3, 3), Vector2i(2, 4))
	_use(x)
	_same([_a(x).hp, _c(x).hp], [6, 7], "Nursing Push")
	x = _board([_card(&"push", [[&"elem_wood", "Seeding"]])])
	_use(x)
	_same(x.units[0].seeds, 1, "Seeding Push")


func test_metal_and_thunder() -> void:
	for b in NxBasics.FOR_ALL:
		var x := _board([_card(b, [[&"elem_metal", "Thorned"]])], _foe(b))
		_use(x)
		var hp := _b(x).hp
		x._enter(_b(x), _a(x).pos + Vector2i(1, 0), "move")
		_same(_b(x).hp, hp - 1, "Thorned %s" % b)
		x = _board([_card(b, [[&"elem_thunder", "Quick"]])], _foe(b))
		_use(x)
		_same(_a(x).haste_next, 20, "Quick %s" % b)
		if b == &"surge":
			continue
		x = _board([_card(b, [[&"elem_thunder", "Charged"]])], _foe(b))
		_use(x)
		var u := _a(x)
		_same([u.boost, x.can_use(0)], [1, false], "Charged %s" % b)
		for k in 2:                             # twice a battle
			u.used.clear()
			u.ap = 9
			_b(x).pos = _foe(b)
			u.pos = Vector2i(3, 4)
			_use(x)
			_same(u.boost, 2, "Charged %s, use %d" % [b, k + 2])
	var x := _board([_card(&"push", [[&"elem_metal", "Hedging"]])], Vector2i(3, 3), Vector2i(2, 4))
	_use(x)
	_same(_c(x).bristling, 1, "Hedging Push")
	x = _board([_card(&"surge", [[&"elem_metal", "Barbed"]])], Vector2i(2, 2))
	_use(x)
	x._enter(_b(x), Vector2i(3, 3), "move")
	_same(_b(x).hp, 5, "Barbed Surge")


func test_the_void() -> void:
	var x := _board([_card(&"push", [[&"kin_void", "Nailing"]])])
	_b(x).pending = {skill = 0, dir = S}
	_use(x)
	_same([_b(x).pos, x.pending_area(_b(x))], [Vector2i(3, 2), [Vector2i(3, 4)] as Array[Vector2i]], "Nailing Push")
	x = _board([_card(&"strike", [[&"kin_void", "Halting"]])])
	_b(x).pending = {skill = 0, dir = S}
	_use(x)
	_same(x.turns_left(_b(x)), 2, "Halting Strike")
	x = _board([_card(&"strike", [[&"kin_void", "Slowing"]])])
	_use(x)
	_same(_b(x).haste_next, -20, "Slowing Strike")


## Every basic skill with every mark that goes on it, and with every second mark that goes with that: it says something new, its lines are
## short (those of the own pools apart), it is used without a fault, and the preview of it is what happens.
func test_every_mark_changes_its_card_and_the_preview_is_true() -> void:
	var tried := 0
	var pools := NxContent.pool_ids()
	for pool in pools + NxContent.species_ids():
		for m in NxBasics.marks_of(pool):
			for b in NxBasics.all_basics():
				if not NxBasics.begins(m, b) and (NxBasics.words(m, b).is_empty() or NxBasics.why(NxContent.card(b), m) != ""):
					continue
				var seconds: Array = [null]
				if pool in pools:
					for p2 in pools:
						seconds.append_array(NxBasics.marks_of(p2).filter(func(m2: Dictionary) -> bool: return m2.name != m.name and NxBasics.why(NxBasics.card(b, pool, m.name), m2) == "").map(func(m2: Dictionary) -> Array: return [p2, m2]))
				for second: Variant in seconds:
					var c := NxBasics.card(b, pool, m.name)
					var what: String = c.name
					assert_str(BattleTerms.card_text(c)).override_failure_message(what + " says nothing new").is_not_equal(BattleTerms.card_text(NxContent.card(b)))
					if second != null:
						var before := BattleTerms.card_text(c)
						NxBasics.take(c, second[0], second[1])
						what += " + " + second[1].name
						assert_str(BattleTerms.card_text(c)).override_failure_message(what + " says nothing new").is_not_equal(before)
					if pool in pools:
						for line in CardLines.extras(c):
							assert_int(line.length()).override_failure_message("%s: %s" % [what, line]).is_less_equal(CardLines.MOST)
					tried += 1
					if c.kind in BattleTerms.SELF_KINDS or c.basic == &"place" or second != null and tried % 7 != 0:
						continue                   # the pairs are many: a part of them is played
					for foe: Vector2i in [Vector2i(3, 3), Vector2i(3, 2), Vector2i(3, 1)]:
						var x := _board([c], foe, Vector2i(2, 4))
						if not x.can_use(0):
							continue
						var seen := x.preview(0, N)
						_use(x)
						if c.kind == &"surge":
							continue
						for i in x.units.size():
							assert_array([seen.units[i].pos, seen.units[i].hp]).override_failure_message("%s: the preview of %s" % [what, x.units[i].name]).is_equal([x.units[i].pos, x.units[i].hp])
						assert_array(seen.terrain).override_failure_message(what + ": the preview of the ground").is_equal(x.terrain)
	assert_int(tried).is_greater(1000)


func test_the_passives_of_the_pools() -> void:
	var x := _board([NxContent.card(&"surge")], Vector2i(0, 0), Vector2i(-1, -1), [&"updraft", &"burrs"])
	_use(x)
	_same([x.active() == _a(x), _a(x).free_steps, _a(x).bristling], [true, 1, 1], "Updraft, Burrs")
	x = _board([_card(&"push", [[&"general", "Far"]])], Vector2i(3, 3), Vector2i(-1, -1), [&"pursuit"])
	_use(x)
	_same([_b(x).pos, _a(x).pos, _a(x).free_steps], [Vector2i(3, 1), Vector2i(3, 2), 0], "Pursuit: goes after who it pushed")
	x = _board([_card(&"strike", [[&"kin_scaled", "Running"]])], Vector2i(3, 0), Vector2i(-1, -1), [&"runfirst"])
	_a(x).pos = Vector2i(3, 5)
	x.units[1].pos = Vector2i(6, 0)
	_use(x)
	_same([_a(x).pos, _b(x).hp], [Vector2i(3, 1), 5], "Run-up")
	x = _board([], Vector2i(0, 0), Vector2i(3, 3), [&"smooth"])
	assert_bool(x.can_step(N)).is_true()
	x.step(N)
	_same(_a(x).pos, Vector2i(3, 2), "Smooth")
	x = _board([], Vector2i(3, 3), Vector2i(-1, -1), [&"smooth"])
	assert_bool(x.can_step(N)).is_false()
	for over: StringName in [&"ghostwalk", &"opensky"]:
		x = _board([], Vector2i(3, 3), Vector2i(-1, -1), [over])
		x.step(N)
		_same(_a(x).pos, Vector2i(3, 2), over)
	x = _board([], Vector2i(0, 0), Vector2i(-1, -1), [&"opensky"])
	x.terrain[x._at(Vector2i(3, 3))] = NxBattle.BLOCK
	x.step(N)
	_same(_a(x).pos, Vector2i(3, 2), "Open Sky, a Block")
	x = _board([], Vector2i(0, 0), Vector2i(-1, -1), [&"deepsoil"])
	assert_bool(x._stands(_a(x))).is_false()
	_a(x).pos = Vector2i(3, 6)
	assert_bool(x._stands(_a(x))).is_true()
	x = _board([], Vector2i(0, 0), Vector2i(-1, -1), [&"firstspark", &"breeze", &"cairn"])
	_same([_a(x).stoked, _a(x).pace, _blocks(x)], [1, 4, 1], "First Spark, Breeze, Cairn")
	x = _board([], Vector2i(0, 0), Vector2i(-1, -1), [&"wetfeet"])
	x.terrain[x._at(Vector2i(3, 4))] = NxBattle.FLOW_N
	x._begin_turn()
	_same(_a(x).pace, 4, "Wet Feet")
	x = _board([], Vector2i(0, 0), Vector2i(-1, -1), [&"sapling", &"dusk", &"firstspark"])
	_same([_a(x).hp, _a(x).ward], [6, false], "the first Copy")
	_a(x).alive = false
	x._call_copy(x.units[0])
	_same([_a(x).hp, _a(x).ward, _a(x).stoked], [7, true, 0], "Sapling, Dusk")
	x = _board([], Vector2i(0, 0), Vector2i(-1, -1), [&"warmup"])
	_same(x._body_speed(_a(x)), 10, "Static")
	x = _board([_card(&"push", [[&"elem_metal", "Thorned"]])], Vector2i(3, 3), Vector2i(-1, -1), [&"irongarden"])
	_use(x)
	x._begin_turn()
	_same(_a(x).bristling, 1, "Iron Garden")
	x = _board([_card(&"push", [[&"elem_shadow", "Covered"]])], Vector2i(3, 3), Vector2i(2, 4), [&"shareddark"])
	_use(x)
	_same(_c(x).ward, true, "Shared Dark")
	x = _board([NxContent.card(&"surge")], Vector2i(4, 3), Vector2i(-1, -1), [&"rubbled"])
	x.terrain[x._at(Vector2i(3, 3))] = NxBattle.BLOCK
	_use(x)
	_act(x)
	_same([_b(x).hp, _blocks(x)], [5, 0], "Rubble")


## First Spark, Run-up, Updraft and Burrs work once a round, not once a battle.
func test_passives_once_a_round_come_again_the_next_round() -> void:
	var x := _board([NxContent.card(&"surge")], Vector2i(0, 0), Vector2i(-1, -1), [&"updraft", &"burrs"])
	_use(x)
	_act(x)
	_a(x).free_steps = 0
	_a(x).bristling = 0
	var round_no := x.round_no
	while x.active() != _a(x) or x.round_no == round_no:
		x.end_turn()
	_a(x).pos = Vector2i(3, 4)
	_use(x)
	_same([_a(x).free_steps, _a(x).bristling], [1, 1], "Updraft, Burrs in the next round")
	_use_again_in_round(x)


## A second announcement in the same round gives nothing; it cannot be made in one turn, so the count is looked at directly.
func _use_again_in_round(x: NxBattle) -> void:
	assert_bool(NxMarks.once_a_round(x, _a(x), "updraft")).is_false()


func test_strengthen_stands_and_acts_from_the_statue() -> void:
	var x := _board([NxContent.card(&"strengthen_root"), NxContent.card(&"strike")], Vector2i(3, 5))
	_a(x).pos = Vector2i(0, 0)
	_use(x)
	_use(x, NxBattle.NOWHERE, 1)
	_same([_b(x).hp, x._stands(_a(x))], [5, true], "Strengthen of the Flora")


## Every mastery changes, for each basic skill it names, at least one card of that skill a monster of its pool can begin with. What a
## mastery does to the words of a card is not written on the card, so the card itself is compared.
func test_every_mastery_changes_what_it_says() -> void:
	var sp := {}
	for id in NxContent.species_ids():
		for pool in NxContent.species(id).trees:
			sp[pool] = NxContent.species(id)
	var data := func(c: Dictionary) -> Array: return [c.marks, c.damage, c.push, c.shape, c.cost, c.reach, c.hits, c.kind, c.uses]
	var tried := 0
	for pool: StringName in sp:
		for m in NxContent.tree(pool).masteries:
			if m.name in ["One Root", "Ghost Walk", "Open Sky"]:      # they go by a passive
				continue
			for b: StringName in NxBasics.basics_of(sp[pool]).filter(func(x: StringName) -> bool: return m.get("on", {}).has(String(x)) or m.get("on", {}).has(String(NxBasics.basic_of(x)))):
				var changed := false
				for p: StringName in [pool, NxBasics.GENERAL]:
					for f in NxBasics.marks_of(p).filter(func(f: Dictionary) -> bool: return NxBasics.begins(f, b)):
						var start := [{base = b, pool = p, mark = f.name}]
						var plain := NxBuild.unit(sp[pool], 4, [], start)
						var with := NxBuild.unit(sp[pool], 4, [{kind = "mastery", node = NxBasics.mastery_node(pool, m)}], start)
						var k := plain.skills.find_custom(func(c: Dictionary) -> bool: return c.base == b)
						changed = changed or data.call(with.skills[k]) != data.call(plain.skills[k])
				tried += 1
				if m.name == "Event Horizon" and b in [&"strike", &"surge"]:      # the Void has no pull on them: the words there wait for one
					continue
				assert_bool(changed).override_failure_message("%s does nothing for any %s" % [m.name, b]).is_true()
	assert_int(tried).is_greater(50)
	var card := func(id: StringName, pool: StringName, name: String, b: StringName, first: Array) -> Dictionary:
		var m := NxBasics.named(NxContent.tree(pool).masteries, name)
		return NxBuild.unit(NxContent.species(id), 4, [{kind = "mastery", node = NxBasics.mastery_node(pool, m)}], [{base = b, pool = first[0], mark = first[1]}]).skills[0]
	var x: NxBattle
	x = _board([card.call(&"emberfang", &"kin_beast", "Stampede", &"push", [&"kin_beast", "Charging"])])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 2)], "Stampede on a Charging Push")
	x = _board([card.call(&"sparkflies", &"kin_swarm", "One Mind", &"push", [&"general", "Far"])], Vector2i(3, 3), Vector2i(0, 4))
	_use(x)
	_same(_c(x).pos, Vector2i(0, 3), "One Mind")
	x = _board([card.call(&"rootcrag", &"kin_flora", "One Root", &"strike", [&"general", "Long"])])
	_same(NxMarks.has(_a(x).skills[0], "rooted"), 1, "One Root")
	x = _board([card.call(&"kilnguard", &"kin_stone", "Avalanche", &"strike", [&"kin_stone", "Shoving"])], Vector2i(3, 3), Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _c(x).pos], [Vector2i(3, 1), Vector2i(3, 2)], "Avalanche: thrown over another, 1 further than pushed")
	x = _board([card.call(&"galehound", &"elem_wind", "Tempest", &"strike", [&"general", "Fierce"])], Vector2i(3, 3), Vector2i(0, 4))
	_use(x)
	_same(_c(x).pace_next, 1, "Tempest: +1 Movement next turn for every other own Copy")
	x = _board([card.call(&"leechtide", &"elem_water", "Flood", &"push", [&"general", "Far"])])
	_use(x)
	_same([_b(x).pos, x.terrain[x._at(Vector2i(3, 1))]], [Vector2i(3, 1), NxBattle.FLOW_N], "Flood: a Flow under who it pushed, the way it went")
	x = _board([card.call(&"nightcoil", &"kin_scaled", "Endless Coil", &"strike", [&"general", "Fierce"])], Vector2i(3, 2))
	_use(x)
	_same([_b(x).hp, _a(x).pos], [4, Vector2i(3, 3)], "Endless Coil: runs 1 first")
	x = _board([card.call(&"hollowmask", &"elem_shadow", "Long Night", &"surge", [&"elem_shadow", "Covered"])])
	for k in 4:
		_a(x).ward = false
		NxMarks._give(x, _a(x), _a(x).skills[0])
		assert_bool(_a(x).ward).is_true()


# ---------------------------------------------------------------- the prices of a mark (docs/battle/battle.md §5)

## Burning costs 1 HP as it is used: no damage, nobody has done it; the last HP cannot be paid.
func test_a_mark_that_costs_1_hp_is_paid_as_the_skill_is_used() -> void:
	var c := _card(&"strike", [[&"elem_fire", "Burning"]])
	assert_str(CardLines.text(c)).contains("costs 1 HP")
	var x := _board([c])
	var ward := _a(x)
	ward.ward = true                                               # Cover does not keep a price off
	_use(x)
	_same([_a(x).hp, _a(x).ward, _b(x).hp], [5, true, 4], "Burning Strike: 1 HP paid, 2 dmg dealt")
	assert_bool(x.events.any(func(e: Dictionary) -> bool: return e.type == "damage" and e.unit == _a(x).index)).is_false()
	x = _board([c])
	_a(x).hp = 1
	assert_bool(x.can_use(0)).is_false()
	assert_str(NxMarks.price_why(x, _a(x), c)).is_equal("needs more HP")
	_a(x).hp = 2
	assert_bool(x.can_use(0)).is_true()


## Overloaded costs 1 AP of the next turn; stolen AP and the price together take 1 AP at most.
func test_a_mark_that_costs_1_ap_of_the_next_turn_takes_it_then() -> void:
	var c := _card(&"strike", [[&"elem_thunder", "Overloaded"]])
	assert_str(CardLines.text(c)).contains("costs 1 AP of its next turn")
	var x := _board([c, _card(&"strike", [[&"elem_thunder", "Overloaded"]])])
	_use(x)
	_same([_a(x).ap, _a(x).boost, _a(x).haste_next], [7, -1, 20], "Overloaded Strike")
	_a(x).used.clear()
	assert_str(NxMarks.price_why(x, _a(x), c)).is_equal("AP gone already")
	assert_bool(x.can_use(1)).is_false()
	x.end_turn()                                                   # B steals nothing more of the next turn
	x._pilfer(_b(x), _a(x))
	_same(_a(x).boost, -1, "stolen and paid: 1 AP at most")
	while x.active() != _a(x):
		x.end_turn()
	_same(_a(x).ap, 8, "the next turn of A")


## Looming waits a turn longer: it acts at the start of the turn after the next one of its Copy, and in between nothing else is announced.
func test_a_surge_that_waits_a_turn_longer() -> void:
	var c := _card(&"surge", [[&"kin_stone", "Looming"]])
	assert_str(CardLines.facts(c)).contains("announced for 2 turns")
	_same([c.damage, c.hits, NxBasics.speed(NxBasics.mark(&"kin_stone", "Looming"))], [3, 2, -2], "Looming Surge: 1 dmg and 1 Power more, −2 Speed")
	var x := _board([c, NxContent.card(&"surge")])
	_use(x)
	_same(x.turns_left(_a(x)), 2, "announced")
	while x.active() != _a(x):
		x.end_turn()
	_same([_b(x).hp, x.turns_left(_a(x))], [6, 1], "its next turn: it waits")
	assert_bool(x.can_use(1)).is_false()                           # no second attack in between
	x.end_turn()
	while x.active() != _a(x):
		x.end_turn()
	_same([_b(x).hp, x.turns_left(_a(x))], [3, 0], "the turn after: it acts")


## A first mark at the start never has a price of HP or AP, the longer wait, Heavy or a seed.
func test_no_first_mark_at_the_start_has_a_price() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var rng := RandomNumberGenerator.new()
		for k in 5:
			rng.seed = k
			for s: Dictionary in NxBasics.start(sp, rng):
				var fx := NxBasics.words(NxBasics.mark(s.pool, s.mark), s.base)
				for word: String in NxBasics.NOT_AT_START:
					assert_bool(fx.has(word)).override_failure_message("%s begins with %s on %s" % [id, s.mark, s.base]).is_false()


# ---------------------------------------------------------------- own Statues moved by a mastery

## The pushes of who has Moving Mountain and the pulls of who has Drifting Anchor move an own Statue, 1 square an action, whatever the card says.
func test_a_mastery_moves_own_statues_by_its_pushes_or_its_pulls() -> void:
	for case: Array in [[&"push", [&"general", "Far"], &"statuepush", Vector2i(3, 3), Vector2i(3, 2)], [&"pull", [&"general", "Far"], &"statuepull", Vector2i(3, 2), Vector2i(3, 3)],
			[&"strike", [&"kin_stone", "Shoving"], &"statuepush", Vector2i(3, 3), Vector2i(3, 2)], [&"strike", [&"kin_aquatic", "Dragging"], &"statuepull", Vector2i(3, 2), Vector2i(3, 3)]]:
		for word: StringName in [&"", &"statuepush", &"statuepull"]:
			var x := _board([_card(case[0], [case[1]])], Vector2i(6, 0), Vector2i(-1, -1), [word])
			var st: NxUnit = x.units[0]
			st.pos = case[3]
			var hp := st.hp
			_use(x)
			_same([st.pos, st.hp], [case[4] if word == case[2] else case[3], hp], "%s %s with %s" % [case[1], case[0], word])
			x = _board([_card(case[0], [case[1]])], Vector2i(6, 0), Vector2i(-1, -1), [word])
			x.units[1].pos = case[3]                                # the enemy's stands
			_use(x)
			_same(x.units[1].pos, case[3], "the enemy's Statue, %s" % word)


## Not another own Copy, not the enemy's, and not by way of the mastery of somebody else.
func test_a_mastery_that_moves_statues_is_that_of_its_monster_alone() -> void:
	var x := _board([_card(&"push", [[&"general", "Far"]])], Vector2i(6, 0), Vector2i(0, 3), [&"statuepush"])
	x.units[0].pos = Vector2i(0, 2)
	x._apply(_c(x), _card(&"push", [[&"general", "Far"]]), N)
	_same(x.units[0].pos, Vector2i(0, 2), "pushed by C, who has it not")
	x.units[2].pos = Vector2i(3, 3)                                # the Statue of C, pushed by A
	_use(x)
	_same(x.units[2].pos, Vector2i(3, 2), "any own Statue")


func test_moves_take_an_own_statue_along_or_push_it() -> void:
	var x := _board([_card(&"move", [[&"kin_aquatic", "Towing"]])], Vector2i(6, 0), Vector2i(-1, -1), [&"statuepull"])
	x.units[0].pos = Vector2i(3, 5)
	_use(x)
	_same(x.units[0].pos, Vector2i(3, 4), "Towing Move")
	x = _board([_card(&"move", [[&"kin_stone", "Ramming"]])], Vector2i(6, 0), Vector2i(-1, -1), [&"statuepush"])
	x.units[1].pos = Vector2i(6, 6)
	x.units[0].pos = _a(x).pos + NxBattle.DIRS[N] * (int(_a(x).skills[0].reach) + 1)
	var was := x.units[0].pos
	_use(x)
	_same(x.units[0].pos, was + NxBattle.DIRS[N], "Ramming Move")


func test_the_ai_saves_its_statue_by_such_a_mastery() -> void:
	for level in 3:
		var x := _board([_card(&"push", [[&"general", "Far"]])], Vector2i(4, 3), Vector2i(-1, -1), [&"statuepush"])      # from a waiting attack
		x.end_turn()
		x.units[0].pos = Vector2i(3, 3)
		x.units[0].hp = 1
		assert_bool(x.use_skill(0, W)).is_true()
		_a(x).pace = 0
		for a in NxAi._search(x, NxAi.LEVELS[level], NxAi.FREE).plan:
			NxAi.act(x, a)
		_act_b(x)
		assert_bool(x.units[0].alive).override_failure_message("waiting attack, level %d" % level).is_true()
		x = _board([_card(&"pull", [[&"general", "Far"]])], Vector2i(0, 1), Vector2i(-1, -1), [&"statuepull"])      # from the edge that falls
		x.round_no = NxBattle.EDGE_FIRST - 1
		for a in NxAi._search(x, NxAi.LEVELS[level], NxAi.FREE).plan:
			NxAi.act(x, a)
		assert_bool(x.on_edge(x.units[0].pos)).override_failure_message("edge, level %d" % level).is_false()


func _act_b(x: NxBattle) -> void:
	for k in 12:
		if x.over or _b(x).pending.is_empty():
			return
		x.end_turn()


## A leap of Stooping stays as long as it is: nothing that goes further goes on it, and it goes on nothing that goes further already.
func test_a_stooping_leap_takes_no_more_reach() -> void:
	var c := NxBasics.card(&"surge", &"dustvulture", "Stooping")
	assert_str(NxBasics.why(c, NxBasics.mark(&"dustvulture", "Farsighted"))).is_not_equal("")
	var further := NxContent.card(&"surge")
	further.reach = 1
	assert_str(NxBasics.why(further, NxBasics.mark(&"dustvulture", "Stooping"))).is_not_equal("")
