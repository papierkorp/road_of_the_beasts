extends GdUnitTestSuite
## The basic skills with the marks and the upgrades of the pools (docs/battle/monsters.md §3): what a card says is what happens.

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
	var all := [[_monster("A", 90, cards, traits), 0, 0, Vector2i(3, 6)], [_monster("B", 10, [NxBasics.bare(&"surge"), NxBasics.bare(&"strike")]), 1, 0, Vector2i(3, 0)]]
	if own:
		all.append([_monster("C", 50, [NxBasics.bare(&"strike")]), 0, 1, Vector2i(0, 6)])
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


## A card with the mark of a pool, and with upgrades on top: {pool: names}.
func _card(basic: StringName, pool: StringName, ups := {}) -> Dictionary:
	var c := NxBasics.card(basic, pool)
	for from: StringName in ups:
		for name: String in ups[from]:
			NxBasics.take(c, from, NxBasics.named(NxBasics.upgrades_of(from), name))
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


func test_the_bare_ones() -> void:
	var x := _board([NxBasics.bare(&"strike")])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos, _a(x).ap], [5, Vector2i(3, 3), Vector2i(3, 4), 7], "Strike")
	x = _board([NxBasics.bare(&"surge")])
	_use(x)
	assert_bool(x.active() == _b(x)).is_true()                     # it ends the turn
	_act(x)
	_same(_b(x).hp, 4, "Surge")
	x = _board([NxBasics.bare(&"push")])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).ap], [6, Vector2i(3, 2), 8], "Push")
	x = _board([NxBasics.bare(&"pull")], Vector2i(3, 2))
	_use(x)
	_same([_b(x).hp, _b(x).pos], [6, Vector2i(3, 3)], "Pull")
	x = _board([NxBasics.bare(&"move")], Vector2i(0, 0))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 2), "Move")
	x = _board([NxBasics.bare(&"move")], Vector2i(3, 2))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 3), "Move, somebody in the way")
	assert_bool(x.can_use(0)).is_false()                           # once a turn


func test_every_strike_goes_once_a_turn_and_takes_power_from_a_bare_statue() -> void:
	var x := _board([_card(&"strike", &"elem_wind"), _card(&"strike", &"kin_stone")])
	_use(x)
	_use(x, NxBattle.NOWHERE, 1)
	_same(_b(x).hp, 4, "two Strikes")
	assert_bool(x.can_use(0) or x.can_use(1)).is_false()
	x = _board([_card(&"strike", &"elem_wind")], Vector2i(6, 0))
	_a(x).pos = Vector2i(3, 2)
	_b(x).alive = false
	_use(x)
	_same(x.units[1].hp, 3, "the exposed Statue")


func test_beast() -> void:
	var x := _board([_card(&"strike", &"kin_beast")])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos], [5, Vector2i(3, 2), Vector2i(3, 3)], "Charging Strike")
	x = _board([_card(&"strike", &"kin_beast", {&"kin_beast": ["Charging II"]})])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 2)], "Charging II")
	x = _board([_card(&"surge", &"kin_beast")])
	_use(x)
	_act(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos], [4, Vector2i(3, 2), Vector2i(3, 3)], "Charging Surge")
	x = _board([_card(&"surge", &"kin_beast")], Vector2i(0, 0))
	_use(x)
	_act(x)
	_same(_a(x).pos, Vector2i(3, 3), "Charging Surge, nobody there")
	x = _board([_card(&"push", &"kin_beast")])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 2), Vector2i(3, 3)], "Charging Push")
	x = _board([_card(&"pull", &"kin_beast")], Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 4), Vector2i(3, 5)], "Charging Pull")
	x = _board([_card(&"move", &"kin_beast")])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 2)], "Charging Move")


func test_winged() -> void:
	for b in NxMarks.BASIC:
		var x := _board([_card(b, &"kin_winged")], Vector2i(3, 2) if b == &"pull" else Vector2i(3, 3) if b != &"move" else Vector2i(0, 0))
		_use(x)
		_same([x.active() == _a(x), _a(x).free_steps], [true, 1], "Flitting %s" % b)
		x.step(E)
		_same(_a(x).pos, Vector2i(4, 4) if b != &"move" else Vector2i(4, 2), "Flitting %s, the step" % b)
		if b == &"surge":
			assert_bool(x.active() == _a(x)).is_false()
	var x := _board([_card(&"strike", &"kin_winged", {&"kin_winged": ["Dive"]})], Vector2i(3, 1), Vector2i(3, 3))
	_use(x)
	_same([_b(x).hp, _a(x).pos], [5, Vector2i(3, 2)], "Dive")
	x = _board([_card(&"move", &"kin_winged", {&"kin_winged": ["Vault"]})])
	_use(x)
	_same(_a(x).pos, Vector2i(3, 2), "Vault")


func test_scaled() -> void:
	var x := _board([_card(&"strike", &"kin_scaled")], Vector2i(3, 1))
	_use(x)
	_same([_b(x).hp, _a(x).pos], [5, Vector2i(3, 2)], "Running Strike")
	x = _board([_card(&"surge", &"kin_scaled", {&"kin_scaled": ["Onrush"]})], Vector2i(0, 0))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 2), "Running Surge: runs, then announces")
	_b(x).pos = Vector2i(3, 0)
	x.units[1].pos = Vector2i(6, 6)
	_act(x)
	_same([_a(x).pos, _b(x).hp], [Vector2i(3, 1), 4], "Onrush")
	x = _board([_card(&"push", &"kin_scaled")], Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 3)], "Running Push")
	x = _board([_card(&"pull", &"kin_scaled", {&"kin_scaled": ["Coil"]})], Vector2i(3, 1))
	_use(x)
	_same([_a(x).pos, _b(x).pos], [Vector2i(3, 3), Vector2i(3, 4)], "Running Pull, Coil")
	x = _board([_card(&"move", &"kin_scaled", {&"kin_scaled": ["Shed"]})])
	_use(x)
	_same([_a(x).pos, x.ground(Vector2i(3, 4))], [Vector2i(3, 2), NxBattle.BLOCK], "Running Move, Shed")


func test_stone() -> void:
	var x := _board([_card(&"strike", &"kin_stone")])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos], [5, Vector2i(3, 2), Vector2i(3, 4)], "Shoving Strike")
	x = _board([_card(&"surge", &"elem_wind", {&"kin_stone": ["Landslide"]})])
	_use(x)
	_act(x)
	_same(_b(x).hp, 3, "Landslide")
	x = _board([_card(&"push", &"kin_stone")])
	_use(x)
	_same(_b(x).pos, Vector2i(3, 1), "Shoving Push")
	x = _board([_card(&"push", &"kin_stone", {&"kin_stone": ["Overthrow"]})])
	_use(x)
	_same(_b(x).pos, Vector2i(3, 6), "Overthrow, thrown and pushed on")
	x = _board([_card(&"move", &"kin_stone")], Vector2i(3, 2))
	_use(x)
	_same([_a(x).pos, _b(x).pos], [Vector2i(3, 3), Vector2i(3, 1)], "Shoving Move")
	assert_bool(NxBasics.offered(&"kin_stone").has(&"pull") or NxBasics.offered(&"kin_stone").has(&"surge")).is_false()


func test_flora() -> void:
	for b: StringName in [&"strike", &"push"]:
		var x := _board([_card(b, &"kin_flora")], Vector2i(3, 5))
		_a(x).pos = Vector2i(0, 0)
		_use(x)
		_same([_b(x).hp, _b(x).pos], [5, Vector2i(3, 5)] if b == &"strike" else [6, Vector2i(3, 4)], "Rooted %s" % b)
	var x := _board([_card(&"pull", &"kin_flora")], Vector2i(3, 4))
	_a(x).pos = Vector2i(0, 0)
	_use(x)
	_same(_b(x).pos, Vector2i(3, 5), "Rooted Pull")
	x = _board([_card(&"strike", &"kin_flora", {&"kin_flora": ["Rooted II"]})], Vector2i(6, 2), Vector2i(6, 3))
	_use(x)
	_same(_b(x).hp, 5, "Rooted II: from another own Copy")
	x = _board([_card(&"move", &"kin_flora")], Vector2i(0, 0))
	_a(x).pos = Vector2i(0, 3)
	_same(x.picks(_a(x), _a(x).skills[0], N), [Vector2i(0, 3), Vector2i(3, 6)] as Array[Vector2i], "Rooted Move, where it may begin")
	_use(x, Vector2i(3, 6))
	_same(_a(x).pos, Vector2i(3, 4), "Rooted Move")
	x = _board([_card(&"surge", &"kin_flora")])
	_use(x)
	x._push(_a(x), Vector2i(1, 0), 1)
	_same(_a(x).pos, Vector2i(3, 4), "Rooted Surge: nothing moves it")
	_act(x)
	x._push(_a(x), Vector2i(1, 0), 1)
	_same([_b(x).hp, _a(x).pos], [4, Vector2i(4, 4)], "Rooted Surge has acted")


func test_spirit() -> void:
	var x := _board([_card(&"strike", &"kin_spirit")])
	_use(x)
	_same([_b(x).hp, _b(x).pos, _a(x).pos], [5, Vector2i(3, 4), Vector2i(3, 3)], "Trading Strike")
	x = _board([_card(&"surge", &"elem_fire", {&"kin_spirit": ["Fade"]})])
	_use(x)
	_act(x)
	_same([_b(x).hp, _a(x).free_steps], [4, 1], "Fade")
	assert_bool(NxBasics.offered(&"kin_spirit").has(&"surge")).is_false()
	x = _board([_card(&"push", &"kin_spirit")])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 4), Vector2i(3, 3)], "Trading Push")
	x = _board([_card(&"pull", &"kin_spirit")], Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 4), Vector2i(3, 3)], "Trading Pull")
	x = _board([_card(&"move", &"kin_spirit")], Vector2i(3, 2))
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 4), Vector2i(3, 2)], "Trading Move")
	x = _board([_card(&"move", &"kin_spirit", {&"kin_spirit": ["Passage"]})], Vector2i(0, 0))
	_a(x).pos = Vector2i(0, 3)
	_use(x, Vector2i(3, 6))
	_same([_a(x).pos, x.picks(_a(x), _a(x).skills[0], N).size()], [Vector2i(3, 4), 0], "Passage, once a battle")


func test_swarm_uses_its_cards_more_than_once() -> void:
	for b in NxMarks.BASIC:
		var at := Vector2i(3, 2) if b == &"pull" else Vector2i(3, 3) if b != &"move" else Vector2i(0, 0)
		if b == &"surge":                      # an announcement ends the turn: there a friend goes 1
			var y := _board([_card(b, &"kin_swarm")], at, Vector2i(0, 4))
			_use(y)
			_same(_c(y).pos, Vector2i(0, 3), "Swarming Surge")
			continue
		for more: Array in [[], ["Swarming II"]]:      # alone on the board: it asks for nobody
			var y := _board([_card(b, &"kin_swarm", {&"kin_swarm": more})], at)
			_a(y).ap = 9
			for k in 2 + more.size():
				_b(y).pos = at
				_a(y).pos = Vector2i(3, 4)
				assert_bool(y.can_use(0)).override_failure_message("%s, use %d" % [b, k + 1]).is_true()
				_use(y)
			_same([y.can_use(0), _a(y).ap], [false, 9 - (2 + more.size()) * int(_a(y).skills[0].cost)], "Swarming %s" % b)
	var x := _board([_card(&"push", &"kin_swarm", {&"kin_swarm": ["Sending"]})], Vector2i(3, 3), Vector2i(0, 4))
	_use(x)
	_same(_c(x).pos, Vector2i(0, 3), "Sending")
	x = _board([_card(&"pull", &"kin_swarm", {&"kin_swarm": ["Gather"]})], Vector2i(0, 0), Vector2i(3, 1))
	_use(x)
	_same(_c(x).pos, Vector2i(3, 3), "Gather")
	x = _board([_card(&"move", &"kin_swarm", {&"kin_swarm": ["Join"]})], Vector2i(0, 0), Vector2i(6, 3))
	_use(x, Vector2i(6, 4))
	_same(_a(x).pos, Vector2i(6, 4), "Join")
	x = _board([_card(&"surge", &"kin_swarm", {&"kin_swarm": ["Our Own"]})], Vector2i(0, 0), Vector2i(3, 2))
	_use(x)
	_c(x).pos = Vector2i(3, 3)
	_act(x)
	_same(_c(x).hp, 6, "Our Own")


func test_aquatic() -> void:
	var x := _board([_card(&"strike", &"kin_aquatic")], Vector2i(3, 2))
	_use(x)
	_same([_b(x).hp, _b(x).pos], [5, Vector2i(3, 3)], "Dragging Strike")
	x = _board([_card(&"strike", &"kin_aquatic")], Vector2i(3, 2), Vector2i(3, 3))
	_use(x)
	_same([_b(x).hp, _c(x).hp], [6, 5], "Dragging Strike: the first one only")
	x = _board([_card(&"surge", &"kin_aquatic")], Vector2i(3, 2))
	_use(x)
	_act(x)
	_same([_b(x).hp, _b(x).pos], [4, Vector2i(3, 3)], "Dragging Surge")
	x = _board([_card(&"pull", &"kin_aquatic")], Vector2i(3, 1))
	_use(x)
	_same(_b(x).pos, Vector2i(3, 3), "Dragging Pull")
	x = _board([_card(&"move", &"kin_aquatic")], Vector2i(3, 5))
	_use(x)
	_same([_a(x).pos, _b(x).pos], [Vector2i(3, 2), Vector2i(3, 3)], "Dragging Move")
	assert_bool(NxBasics.offered(&"kin_aquatic").has(&"push")).is_false()


func test_fire_and_wind_make_it_larger() -> void:
	for w: Array in [[&"strike", 3, 2], [&"surge", 3, 2], [&"push", 3, 2], [&"pull", 3, 2]]:
		var x := _board([_card(w[0], &"elem_fire"), _card(w[0], &"elem_wind"), _card(w[0], &"elem_fire", {&"elem_fire": ["Wide II"]}), _card(w[0], &"elem_wind", {&"elem_wind": ["Reaching II"]})], Vector2i(0, 0))
		_same(range(4).map(func(i: int) -> int: return x.area(_a(x), _a(x).skills[i], N).size()), [3, 2, 6, 3], "Wide and Reaching %s" % w[0])
	var x := _board([_card(&"move", &"elem_fire"), NxBasics.bare(&"strike")], Vector2i(0, 0))
	_use(x)
	_same(x.area(_a(x), _a(x).skills[1], N).size(), 3, "Wide Move: its next Strike is larger")
	_use(x, NxBattle.NOWHERE, 1)
	_same(x.area(_a(x), _a(x).skills[1], N).size(), 1, "and only that one")
	x = _board([_card(&"move", &"elem_fire"), NxBasics.bare(&"surge")], Vector2i(2, 1))
	_use(x)
	_use(x, NxBattle.NOWHERE, 1)
	_act(x)
	_same(_b(x).hp, 4, "Wide Move: its next Surge is larger")
	x = _board([_card(&"move", &"elem_wind")], Vector2i(0, 0))
	_use(x)
	_same(_a(x).pos, Vector2i(3, 1), "Reaching Move")


func test_what_goes_beyond_the_largest_shape_is_lost() -> void:
	var c := _card(&"strike", &"elem_fire", {&"elem_fire": ["Wide II"]})
	for k in 5:
		NxMarks.put(c, {bigger = 1})
	_same([c.shape, c.damage], [&"block", 1], "the largest shape")
	var x := _board([c])
	_a(x).stoked = 3
	_same(x.widened(_a(x), c).damage, 1, "stoked beyond the largest")


func test_water() -> void:
	for b: StringName in [&"strike", &"push", &"pull", &"surge", &"move"]:
		var x := _board([_card(b, &"elem_water")], Vector2i(3, 2) if b == &"pull" else Vector2i(3, 3) if b != &"move" else Vector2i(0, 0))
		_use(x)
		if b == &"surge":
			_same(x.ground(Vector2i(3, 3)), NxBattle.PLAIN, "Flowing Surge, not yet")
			_act(x)
		var at: Vector2i = {&"strike": Vector2i(3, 3), &"push": Vector2i(3, 2), &"pull": Vector2i(3, 3), &"surge": Vector2i(3, 3), &"move": Vector2i(3, 4)}[b]
		_same(x.ground(at), NxBattle.FLOW_N + (S if b == &"pull" else N), "Flowing %s" % b)
	var x := _board([_card(&"move", &"elem_water", {&"elem_water": ["Flowing II"]})], Vector2i(0, 0))
	_use(x)
	_same([x.ground(Vector2i(3, 4)), x.ground(Vector2i(3, 3))], [NxBattle.FLOW_N, NxBattle.FLOW_N], "Flowing II")
	x = _board([_card(&"move", &"elem_water", {&"elem_water": ["Ride"]})], Vector2i(0, 0))
	x.terrain[x._at(Vector2i(3, 3))] = NxBattle.FLOW_N
	_use(x)
	_same(_a(x).pos, Vector2i(3, 1), "Ride")


func test_earth() -> void:
	for b: StringName in [&"strike", &"surge", &"push", &"pull"]:
		var x := _board([_card(b, &"elem_earth")], Vector2i(3, 2) if b == &"pull" else Vector2i(3, 3))
		_same(x.picks(_a(x), _a(x).skills[0], N).size(), 3 if b != &"pull" else 4, "Walling %s, where" % b)
		_use(x, Vector2i(4, 4))
		_same([x.ground(Vector2i(4, 4)), _blocks(x)], [NxBattle.BLOCK, 1], "Walling %s" % b)
	var x := _board([_card(&"push", &"elem_earth", {&"elem_earth": ["Walling II"]})])
	_use(x, Vector2i(4, 4))
	_same([x.ground(Vector2i(4, 4)), x.ground(Vector2i(2, 4))], [NxBattle.BLOCK, NxBattle.BLOCK], "Walling II")
	x = _board([_card(&"move", &"elem_earth")], Vector2i(0, 0))
	_use(x)
	_same([_a(x).pos, x.ground(Vector2i(3, 4))], [Vector2i(3, 2), NxBattle.BLOCK], "Walling Move")


func test_wood_and_shadow_count_their_uses() -> void:
	for b in NxMarks.BASIC:
		var foe := Vector2i(3, 2) if b == &"pull" else Vector2i(3, 3) if b != &"move" else Vector2i(0, 0)
		var x := _board([_card(b, &"elem_wood")], foe)
		_use(x)
		_same([_a(x).hp, _a(x).max_hp], [7, 7], "Growing %s" % b)
		for k in 2:
			NxMarks._give(x, _a(x), _a(x).skills[0])
		_same(_a(x).hp, 8, "Growing %s, twice a battle" % b)
		x = _board([_card(b, &"elem_shadow")], foe)
		_use(x)
		assert_bool(_a(x).ward).is_true()
		var left := 1 if b in [&"strike", &"surge"] else 0
		for k in 2:
			_a(x).ward = false
			NxMarks._give(x, _a(x), _a(x).skills[0])
			_same(_a(x).ward, k < left, "Covered %s, use %d" % [b, k + 2])
	var x := _board([_card(&"push", &"elem_wood", {&"elem_wood": ["Growing II"]})], Vector2i(3, 3), Vector2i(2, 4))
	_use(x)
	_same([_a(x).hp, _c(x).hp], [7, 7], "Growing II")


func test_metal_and_thunder() -> void:
	for b in NxMarks.BASIC:
		var foe := Vector2i(3, 2) if b == &"pull" else Vector2i(3, 3) if b != &"move" else Vector2i(0, 0)
		var x := _board([_card(b, &"elem_metal")], foe)
		_use(x)
		var hp := _b(x).hp
		x._enter(_b(x), _a(x).pos + Vector2i(1, 0), "move")
		_same(_b(x).hp, hp - 1, "Thorned %s" % b)
		x = _board([_card(b, &"elem_thunder")], foe)
		_use(x)
		if b == &"surge":
			_same(_a(x).haste_next, 20, "Crackling Surge")
			continue
		var u := _a(x)
		_same([u.boost, x.can_use(0)], [1, false], "Crackling %s" % b)
		for k in 2:                             # twice a battle
			u.used.clear()
			u.ap = 9
			_b(x).pos = foe
			u.pos = Vector2i(3, 4)
			_use(x)
			_same(u.boost, 2, "Crackling %s, use %d" % [b, k + 2])
	var x := _board([_card(&"push", &"elem_metal", {&"elem_metal": ["Thorned II"]})])
	_use(x)
	x._enter(_b(x), Vector2i(4, 4), "move")
	_same(_b(x).hp, 4, "Thorned II")
	x = _board([_card(&"surge", &"elem_metal", {&"elem_metal": ["Barbs"]})], Vector2i(2, 2))
	_use(x)
	x._enter(_b(x), Vector2i(3, 3), "move")
	_same(_b(x).hp, 5, "Barbs")


func test_the_void_nails_a_waiting_attack() -> void:
	var x := _board([_card(&"push", &"kin_void")])
	_b(x).pending = {skill = 0, dir = S}
	_use(x)
	_same([_b(x).pos, x.pending_area(_b(x))], [Vector2i(3, 2), [Vector2i(3, 4)] as Array[Vector2i]], "Nailing Push")


## Every card of every pool with each upgrade that fits it: used without a fault, and the preview of it is what happens.
func test_every_upgrade_changes_its_card_and_the_preview_is_true() -> void:
	var tried := 0
	for id in NxContent.kin_ids() + NxContent.element_ids():
		for b in NxBasics.offered(id):
			for up in [{}] + NxBasics.upgrades_of(id).slice(1).filter(func(u: Dictionary) -> bool: return u.on.has(String(b)) and NxBasics.fits(NxBasics.card(b, id), id, u)):
				var c := NxBasics.card(b, id)
				var what: String = c.name
				if not up.is_empty():
					what += " + " + up.name
					var before := BattleTerms.card_text(c)
					NxBasics.take(c, id, up)
					assert_str(BattleTerms.card_text(c)).override_failure_message(what + " says nothing new").is_not_equal(before)
				for line in CardLines.extras(c):
					assert_int(line.length()).override_failure_message("%s: %s" % [what, line]).is_less_equal(CardLines.MOST)
				tried += 1
				for foe: Vector2i in [Vector2i(3, 3), Vector2i(3, 2), Vector2i(3, 1)]:
					var x := _board([c], foe, Vector2i(2, 4))
					var seen := x.preview(0, N)
					_use(x)
					if b == &"surge":
						continue
					for i in x.units.size():
						assert_array([seen.units[i].pos, seen.units[i].hp]).override_failure_message("%s: the preview of %s" % [what, x.units[i].name]).is_equal([x.units[i].pos, x.units[i].hp])
					assert_array(seen.terrain).override_failure_message(what + ": the preview of the ground").is_equal(x.terrain)
	assert_int(tried).is_greater(200)


func test_the_passives_of_the_pools() -> void:
	var x := _board([NxBasics.bare(&"surge")], Vector2i(0, 0), Vector2i(-1, -1), [&"updraft", &"burrs"])
	_use(x)
	_same([x.active() == _a(x), _a(x).free_steps, _a(x).bristling], [true, 1, 1], "Updraft, Burrs")
	x = _board([_card(&"push", &"kin_stone")], Vector2i(3, 3), Vector2i(-1, -1), [&"pursuit"])
	_use(x)
	_same(_a(x).free_steps, 1, "Pursuit")
	x = _board([_card(&"strike", &"kin_scaled")], Vector2i(3, 0), Vector2i(-1, -1), [&"runfirst"])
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
	_same(x._body_speed(_a(x)), 0, "Static in round 1")
	x.round_no = 2
	_same(x._body_speed(_a(x)), 20, "Static in round 2")
	x = _board([_card(&"push", &"elem_metal")], Vector2i(3, 3), Vector2i(-1, -1), [&"irongarden"])
	_use(x)
	x._begin_turn()
	_same(_a(x).bristling, 1, "Iron Garden")
	x = _board([_card(&"push", &"elem_shadow")], Vector2i(3, 3), Vector2i(2, 4), [&"shareddark"])
	_use(x)
	_same(_c(x).ward, true, "Shared Dark")
	x = _board([NxBasics.bare(&"surge")], Vector2i(4, 3), Vector2i(-1, -1), [&"rubbled"])
	x.terrain[x._at(Vector2i(3, 3))] = NxBattle.BLOCK
	_use(x)
	_act(x)
	_same([_b(x).hp, _blocks(x)], [5, 0], "Rubble")


func test_take_root_acts_from_the_statue() -> void:
	var x := _board([NxContent.card(&"takeroot"), NxBasics.bare(&"strike")], Vector2i(3, 5))
	_a(x).pos = Vector2i(0, 0)
	_use(x)
	_use(x, NxBattle.NOWHERE, 1)
	_same([_b(x).hp, x._stands(_a(x))], [5, true], "Take Root")


func test_every_mastery_changes_what_it_says() -> void:
	var sp := {}
	for id in NxContent.species_ids():
		for pool in NxContent.species(id).trees:
			sp[pool] = NxContent.species(id)
	for pool: StringName in sp:
		for m in NxContent.tree(pool).masteries:
			for b: String in m.get("on", {}):
				var start := [{basic = StringName(b), pool = pool}] if NxBasics.offered(pool).has(StringName(b)) else []
				if start.is_empty():
					continue
				var entry := NxDrawnTree._entry(NxBasics.mastery_node(pool, m), "kin")
				var plain := NxBuild.unit(sp[pool], 4, [], start)
				var with := NxBuild.unit(sp[pool], 4, [entry], start)
				var k: int = plain.skills.size() - 1
				if m.name in ["Maelstrom", "Storm"] and plain.skills[k].push == 0 or m.name in ["One Root", "Ghost Walk"]:      # nothing to add to here
					continue
				assert_str(BattleTerms.card_text(with.skills[k])).override_failure_message("%s does nothing for %s" % [m.name, plain.skills[k].name]).is_not_equal(BattleTerms.card_text(plain.skills[k]))
	var card := func(id: StringName, pool: StringName, name: String, b: StringName) -> Dictionary:
		var m := NxBasics.named(NxContent.tree(pool).masteries, name)
		return NxBuild.unit(NxContent.species(id), 4, [NxDrawnTree._entry(NxBasics.mastery_node(pool, m), "kin")], [{basic = b, pool = pool}]).skills.back()
	var x := _board([card.call(&"emberfang", &"kin_beast", "Stampede", &"push")])
	_use(x)
	_same([_b(x).pos, _a(x).pos], [Vector2i(3, 1), Vector2i(3, 2)], "Stampede")
	x = _board([card.call(&"sparkflies", &"kin_swarm", "One Mind", &"push")], Vector2i(3, 3), Vector2i(0, 4))
	_use(x)
	_same(_c(x).pos, Vector2i(0, 3), "One Mind")
	x = _board([card.call(&"rootcrag", &"kin_flora", "One Root", &"strike")])
	_same(NxMarks.has(_a(x).skills[0], "rooted"), 1, "One Root")
	x = _board([card.call(&"duskviper", &"kin_scaled", "Endless Coil", &"strike")], Vector2i(3, 1), Vector2i(3, 3))
	_use(x)
	_same([_b(x).hp, _a(x).pos], [5, Vector2i(3, 2)], "Endless Coil")
	x = _board([card.call(&"hollowmask", &"elem_shadow", "Long Night", &"surge")])
	for k in 4:
		_a(x).ward = false
		NxMarks._give(x, _a(x), _a(x).skills[0])
		assert_bool(_a(x).ward).is_true()


## What one monster has of its own works with the marks of its Kin and its Element: the Barbs of Metal, the Trading of Spirit.
func test_impale_and_bewitch_go_with_the_marks() -> void:
	var x := _board([_card(&"surge", &"elem_metal", {&"elem_metal": ["Barbs"]})], Vector2i(3, 3), Vector2i(-1, -1), [&"impale", &"impalehold"])
	_use(x)
	assert_bool(x.active() == _b(x)).is_true()
	x.step(N)                                                      # out of the squares that wait
	_same([_b(x).hp, _b(x).held], [5, 1], "Impale")
	for basic: StringName in [&"strike", &"move"]:
		x = _board([_card(basic, &"kin_spirit")], Vector2i(3, 3), Vector2i(-1, -1), [&"bewitch", &"witchstep", &"witchsteal"])
		_use(x)
		_same([_a(x).pos, _b(x).pos, _b(x).held, _b(x).boost, _a(x).free_steps], [Vector2i(3, 3), Vector2i(3, 4), 1, -1, 1], "Bewitch, %s" % basic)


# ---------------------------------------------------------------- own Statues moved by a mastery

## The pushes of who has Moving Mountain and the pulls of who has Drifting Anchor move an own Statue, 1 square an action, whatever the card says.
func test_a_mastery_moves_own_statues_by_its_pushes_or_its_pulls() -> void:
	for case: Array in [[&"push", &"kin_stone", &"statuepush", Vector2i(3, 3), Vector2i(3, 2)], [&"pull", &"kin_aquatic", &"statuepull", Vector2i(3, 2), Vector2i(3, 3)],
			[&"strike", &"kin_stone", &"statuepush", Vector2i(3, 3), Vector2i(3, 2)], [&"strike", &"kin_aquatic", &"statuepull", Vector2i(3, 2), Vector2i(3, 3)]]:
		for word: StringName in [&"", &"statuepush", &"statuepull"]:
			var x := _board([_card(case[0], case[1])], Vector2i(6, 0), Vector2i(-1, -1), [word])
			var st: NxUnit = x.units[0]
			st.pos = case[3]
			var hp := st.hp
			_use(x)
			_same([st.pos, st.hp], [case[4] if word == case[2] else case[3], hp], "%s %s with %s" % [case[1], case[0], word])
			x = _board([_card(case[0], case[1])], Vector2i(6, 0), Vector2i(-1, -1), [word])
			x.units[1].pos = case[3]                                # the enemy's stands
			_use(x)
			_same(x.units[1].pos, case[3], "the enemy's Statue, %s" % word)


## Not another own Copy, not the enemy's, and not by way of the mastery of somebody else.
func test_a_mastery_that_moves_statues_is_that_of_its_monster_alone() -> void:
	var x := _board([_card(&"push", &"kin_stone")], Vector2i(6, 0), Vector2i(0, 3), [&"statuepush"])
	x.units[0].pos = Vector2i(0, 2)
	x._apply(_c(x), _card(&"push", &"kin_stone"), N)
	_same(x.units[0].pos, Vector2i(0, 2), "pushed by C, who has it not")
	x.units[2].pos = Vector2i(3, 3)                                # the Statue of C, pushed by A
	_use(x)
	_same(x.units[2].pos, Vector2i(3, 2), "any own Statue")


func test_moves_take_an_own_statue_along_or_push_it() -> void:
	var x := _board([_card(&"move", &"kin_aquatic")], Vector2i(6, 0), Vector2i(-1, -1), [&"statuepull"])
	x.units[0].pos = Vector2i(3, 5)
	_use(x)
	_same(x.units[0].pos, Vector2i(3, 4), "Dragging Move")
	x = _board([_card(&"move", &"kin_stone")], Vector2i(6, 0), Vector2i(-1, -1), [&"statuepush"])
	x.units[1].pos = Vector2i(6, 6)
	x.units[0].pos = _a(x).pos + NxBattle.DIRS[N] * (int(_a(x).skills[0].reach) + 1)
	var was := x.units[0].pos
	_use(x)
	_same(x.units[0].pos, was + NxBattle.DIRS[N], "Shoving Move")


## Wandering Pearl: pushed and pulled by every own skill, by none of the enemy's.
func test_wandering_pearl_is_moved_by_its_own_side_alone() -> void:
	assert_str(NxContent.species(&"boulderclam").masteries[0].name).is_equal("Wandering Pearl")
	for side in 2:
		for card: Dictionary in [_card(&"push", &"kin_stone"), _card(&"pull", &"kin_aquatic"), _card(&"strike", &"kin_stone"), _card(&"move", &"kin_stone")]:
			var x := _board([card], Vector2i(6, 0))
			x.units[1].pos = Vector2i(6, 6)
			var st: NxUnit = x.units[side]
			st.mould.statue_moves = true
			var at := Vector2i(3, 2) if card.basic == &"pull" else Vector2i(3, 3 - (int(card.reach) if card.basic == &"move" else 0))
			st.pos = at
			_use(x)
			_same(st.pos != at, side == 0, "%s, side %d" % [card.name, side])


func test_the_ai_saves_its_statue_by_such_a_mastery() -> void:
	for level in 3:
		var x := _board([_card(&"push", &"kin_stone")], Vector2i(4, 3), Vector2i(-1, -1), [&"statuepush"])      # from a waiting attack
		x.end_turn()
		x.units[0].pos = Vector2i(3, 3)
		x.units[0].hp = 1
		assert_bool(x.use_skill(0, W)).is_true()
		_a(x).pace = 0
		for a in NxAi._search(x, NxAi.LEVELS[level], NxAi.FREE).plan:
			NxAi.act(x, a)
		_act_b(x)
		assert_bool(x.units[0].alive).override_failure_message("waiting attack, level %d" % level).is_true()
		x = _board([_card(&"pull", &"kin_aquatic")], Vector2i(0, 1), Vector2i(-1, -1), [&"statuepull"])      # from the edge that falls
		x.round_no = NxBattle.EDGE_FIRST - 1
		for a in NxAi._search(x, NxAi.LEVELS[level], NxAi.FREE).plan:
			NxAi.act(x, a)
		assert_bool(x.on_edge(x.units[0].pos)).override_failure_message("edge, level %d" % level).is_false()


func _act_b(x: NxBattle) -> void:
	for k in 12:
		if x.over or _b(x).pending.is_empty():
			return
		x.end_turn()
