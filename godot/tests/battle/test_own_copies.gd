extends GdUnitTestSuite
## The own skills that hunt Copies: damage at once, by where the user or its target stands. What their card says falls (2),
## what hangs on a condition or comes of it besides stays 1.

const Shapes := preload("res://tests/battle/shapes.gd")


func _monster(name: String, speed: int, skills: Array, copies: int) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 5
	u.max_ap = 9
	u.movement = 3
	u.speed = speed
	u.copies = copies
	u.power = 2
	for id: StringName in skills:
		u.skills.append(NxContent.card(id))
	u.skills[0].own = true
	return u


## On an empty board of 7 × 7, all with 5 HP: the Statues at (3, 6) and (3, 0) · A at (3, 4), with `copies` 2 its second
## at (6, 6) · B at (3, 3) and (0, 0). `also` changes the own skill of A, the first of `skills`.
func _duel(skills: Array, also: StringName = &"", copies := 1, traits: Array = []) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	var a := _monster("A", 9, skills, copies)
	if also != &"":
		a.skills[0].also = also
	a.traits.assign(traits)
	var b := _monster("B", 1, [&"shove", &"lash"], 2)
	Shapes.small(a)
	Shapes.small(b)
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	for st: NxUnit in [x.units[0], x.units[1]]:
		for k in st.mould.copies:
			x._call_copy(st)
	x.units[2].pos = Vector2i(3, 4)
	if copies > 1:
		x.units[3].pos = Vector2i(6, 6)
	x.units[2 + copies].pos = Vector2i(3, 3)
	x.units[3 + copies].pos = Vector2i(0, 0)
	x.start()
	Shapes.room(x, copies + 1)
	return x


## The HP the two Copies of B have lost.
func _lost(x: NxBattle) -> Array:
	return x.units.filter(func(u: NxUnit) -> bool: return u.side == 1 and not u.statue).slice(0, 2).map(func(u: NxUnit) -> int: return u.max_hp - maxi(0, u.hp))


func test_where_the_target_stands() -> void:
	var x := _duel([&"anvilblow"])                                 # nothing around it but who strikes
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([0, 0])
	x = _duel([&"anvilblow"])                                      # the edge, a Block, a Copy: 1 at most
	x.units[2].pos = Vector2i(0, 1)
	x.terrain[1] = NxBattle.BLOCK
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([0, 1])
	for far: Array in [[&"distant", 2, 0], [&"distant", 1, 1]]:
		x = _duel([&"cairnfall"], far[0])
		x.units[3].pos = Vector2i(3, far[1])
		x.use_skill(0, 0)
		assert_array(_lost(x)).is_equal([far[2], 0])
	x = _duel([&"souledge"])                            # to the edge, through everyone
	x.units[4].pos = Vector2i(3, 1)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 1])


func test_what_has_happened_to_the_target() -> void:
	var x := _duel([&"torrentclaw", &"shove"])
	x.use_skill(1, 0)
	x.units[2].pos = x.units[3].pos + Vector2i(0, 1)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])                        # it was pushed before
	for dir in 4:                                                  # an attack that waits: nothing where it holds who strikes
		x = _duel([&"nightclaws"])
		x.units[3].pending = {skill = 1, dir = dir}
		x.use_skill(0, 0)
		assert_array(_lost(x)).is_equal([0 if dir == 2 else 1, 0])
	for hp: Array in [[5, 3], [4, 2], [1, 1]]:                     # half of what it has left, rounded up
		x = _duel([&"pincer"], &"vise")
		x.units[3].hp = hp[0]
		x.use_skill(0, 0)
		assert_int(x.units[3].hp).is_equal(hp[0] - hp[1])
	x = _duel([&"pincer"], &"vise")
	x.use_skill(0, 0)
	assert_int(x.units[3].held).is_equal(1)
	x = _duel([&"needlestorm"], &"giant")
	x.units[2].hp = 1
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	x = _duel([&"discharge"])                                      # who is faster is passed by
	x.units[4].pos = Vector2i(3, 2)
	x.units[4].speed = 50
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])


func test_what_the_user_has_done_or_pays() -> void:
	var x := _duel([&"galesnap"])                                  # it ran a square before it struck
	x.units[2].pos = Vector2i(3, 5)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	x = _duel([&"boilover"])
	assert_int(x.preview(0, 0).units[3].hp).is_equal(4)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	assert_bool(x.ground(x.units[3].pos) >= NxBattle.FLOW_N).is_true()      # and it stands on a Flow
	x = _duel([&"heronstab"])
	assert_int(x.cost_of(x.units[2], 0)).is_equal(1)
	x.step(1)
	assert_int(x.cost_of(x.units[2], 0)).is_equal(2)
	x = _duel([&"grassblades"], &"", 2, [&"overgrowth", &"restless"])
	x.use_skill(0, 0)
	assert_int(x.area(x.units[2], x.units[2].skills[0], 0).size()).is_equal(8)      # Star
	assert_bool(x.can_use(0)).is_true()                            # Restless
	assert_array([x.units[3].grown, x.units[0].grown]).is_equal([1, 1])
	x._call_copy(x.units[0])
	assert_int(x.units[-1].grown).is_equal(1)                      # Overgrowth


func test_skills_that_take_their_squares_from_the_board() -> void:
	var x := _duel([&"kitestring"])                                # between its Copy and its Statue
	x.units[3].pos = Vector2i(3, 5)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	x = _duel([&"kitestring"], &"crossed", 2)                      # the other own Copy at (6, 6), on a diagonal of (3, 3)
	x.units[2].pos = Vector2i(3, 3)
	x.units[4].pos = Vector2i(5, 5)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	x = _duel([&"undertow"], &"carries")                           # on a Flow, wherever
	x.terrain[0] = NxBattle.FLOW_E
	x.terrain[4 * 7 + 3] = NxBattle.FLOW_E                         # its own Copy stands on one and is spared
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([0, 1])
	assert_that(x.units[4].pos).is_equal(Vector2i(1, 0))
	assert_int(x.units[2].hp).is_equal(5)
	x = _duel([&"gnatcloud"], &"cloud2", 3)                        # around every own Copy, and the Statue
	x.units[3].pos = Vector2i(0, 1)
	x.units[4].pos = Vector2i(0, 2)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 1])
	assert_array([x.units[3].hp, x.units[4].hp]).is_equal([5, 5])
	x.units[5].pos = Vector2i(2, 6)
	assert_bool(x.area(x.units[2], x.units[2].skills[0], 0).has(Vector2i(2, 6))).is_true()
	x = _duel([&"tombecho"])                                       # around its Statue alone
	x.units[4].pos = Vector2i(2, 6)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([0, 1])
	x = _duel([&"tombecho"], &"gate2")
	x.units[4].pos = Vector2i(2, 6)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 1])
	x = _duel([&"rockburst"])
	x.units[2].pos = Vector2i(5, 3)
	x.terrain[3 * 7 + 4] = NxBattle.BLOCK
	x.use_skill(0, 1)                                              # no Block that way
	assert_array(_lost(x)).is_equal([0, 0])
	x.units[2].used.clear()
	x.use_skill(0, 3)
	assert_array(_lost(x)).is_equal([1, 0])
	assert_int(x.units[2].hp).is_equal(5)
	assert_int(x.ground(Vector2i(4, 3))).is_equal(NxBattle.PLAIN)


func test_what_it_leaves_and_where_it_goes() -> void:
	var x := _duel([&"gravehop"])                                  # lands on (3, 2), beside both
	x.units[4].pos = Vector2i(2, 2)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 1])
	x = _duel([&"barkdive"], &"homeward")
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	assert_that(x.units[2].pos).is_equal(Vector2i(3, 5))
	assert_bool(x.units[2].ward).is_true()
	x = _duel([&"tonguesnap"])
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 3))
	assert_array(_lost(x)).is_equal([1, 0])
	x = _duel([&"tonguesnap"], &"swallow")
	x.units[3].hp = 3
	x.use_skill(0, 0)
	assert_int(x.units[3].inside).is_equal(2)
	x = _duel([&"siltsnap"])
	x.use_skill(0, 0)
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.BLOCK)
	x = _duel([&"siltsnap"], &"wallall")
	x.use_skill(0, 0)
	assert_array([x.ground(Vector2i(3, 2)), x.ground(Vector2i(2, 3)), x.ground(Vector2i(4, 3))]).is_equal([NxBattle.BLOCK, NxBattle.BLOCK, NxBattle.BLOCK])
	x = _duel([&"rockdrop"], &"rubble")                            # free: a Block, and who stands beside it is hurt
	x.units[3].pos = Vector2i(4, 2)
	x.use_skill(0, 0)
	assert_int(x.ground(Vector2i(3, 2))).is_equal(NxBattle.BLOCK)
	assert_array(_lost(x)).is_equal([1, 0])
	x = _duel([&"rockdrop"])                                       # taken: it strikes
	x.units[3].pos = Vector2i(3, 2)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	for also: Array in [[&"chain", 1], [&"chainall", 1]]:
		x = _duel([&"sparkthorns"], also[0])
		x.units[4].pos = Vector2i(4, 2)
		x.use_skill(0, 0)
		assert_array(_lost(x)).is_equal([1, also[1]])


func test_who_fells_a_copy_with_beetle_gnaw_is_joined_by_another() -> void:
	for now in [false, true]:
		var x := _duel([&"beetlegnaw"], &"breednow" if now else &"breed")
		x.use_skill(0, 0)
		assert_int(x.living(0).size()).is_equal(1)                 # it has not fallen
		x.units[2].used.clear()
		x.units[3].hp = 1
		x.use_skill(0, 0)
		assert_int(x.living(0).size()).is_equal(2)
		assert_bool(x.queue.has(x.units[-1].index)).is_equal(now)


func test_four_strikes_at_once_do_something_besides_by_an_upgrade() -> void:
	var x := _duel([&"torrentclaw"])                               # a Flow under who it strikes: carried, it takes 1 more next time
	x.units[2].skills[0].twists.append(&"undertow")
	x.use_skill(0, 0)
	assert_bool(x.ground(x.units[3].pos) >= NxBattle.FLOW_N).is_true()
	x = _duel([&"nightclaws"])                                     # the waiting attack faces away
	x.units[2].skills[0].twists.append(&"reverse")
	x.units[3].pending = {skill = 1, dir = 2}
	x.use_skill(0, 0)
	assert_int(int(x.units[3].pending.dir)).is_equal(0)
	x = _duel([&"sparkdance"])                                     # on to another within 2 squares
	x.units[2].skills[0].twists.append(&"chain")
	x.units[4].pos = Vector2i(3, 1)
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([0, 1])                        # no own Copy beside the first
	x = _duel([&"thornstrike"])                                    # who is held is struck harder, then pushed
	x.units[2].skills[0].push = 1
	x.units[3].held = 1
	x.use_skill(0, 0)
	assert_array(_lost(x)).is_equal([1, 0])
	assert_that(x.units[3].pos).is_equal(Vector2i(3, 2))
	for id: StringName in [&"torrentclaw", &"nightclaws", &"sparkdance", &"thornstrike"]:
		assert_bool(NxContent.skill(id).upgrades.any(func(up: Dictionary) -> bool: return up.effect in ["twist", "push"])).is_true()
