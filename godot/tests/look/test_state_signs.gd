extends GdUnitTestSuite
## The signs of what is in force on a Copy (`SkillSigns.states`).


func _copy(b: NxBattle) -> NxUnit:
	return b.units.filter(func(u: NxUnit) -> bool: return not u.statue)[0]


func _battle() -> NxBattle:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var s := BattleSetup.new()
	for side in 2:
		s.teams[side].append(NxBuild.monster(Growth.random_monster(NxContent.drawn_ids()[side], 0, rng)))
	var b := NxBattle.create(s.teams[0], s.teams[1], 5)
	while not b.placing.is_empty():
		b.place(NxAi.place(b))
	return b


func test_each_state_has_its_sign_and_a_picture() -> void:
	var b := _battle()
	var u := _copy(b)
	u.traits = []
	assert_array(SkillSigns.states(b, u)).is_empty()
	u.ward = true
	u.bristling = 2
	u.fast = true
	u.held = 1
	assert_array(SkillSigns.states(b, u)).contains_exactly([&"cover", &"thorns", &"rooted", &"held"])
	for state: StringName in SkillSigns.STATES:
		assert_object(UiTheme.icon("state_%s" % state)).is_not_null()


func test_rooted_is_shown_only_while_nothing_moves_it() -> void:
	var b := _battle()
	var u := _copy(b)
	u.traits = [&"deepsoil"]
	u.pos = b.units[u.copy_of].pos
	assert_array(SkillSigns.states(b, u)).contains_exactly([&"rooted"])
	u.guard = 1                               # takes no damage, so it can be moved all the same
	assert_array(SkillSigns.states(b, u)).is_empty()
	u.guard = 2
	assert_array(SkillSigns.states(b, u)).contains_exactly([&"rooted"])
	u.guard = 0
	u.held = 3                                # was held, and is free
	u.traits = []
	assert_array(SkillSigns.states(b, u)).is_empty()
