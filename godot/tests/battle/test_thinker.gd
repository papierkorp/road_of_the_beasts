extends GdUnitTestSuite
## The AI thinks in a thread beside the game (`NxThinker`): the same plans, and nothing is left when it is dropped.


func _battle(rank: int, seed: int) -> NxBattle:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var ids := NxContent.drawn_ids()
	var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
	for side in 2:
		for i in 3:
			teams[side].append(NxBuild.monster(Growth.random_monster(ids[(i + 3 * side) % ids.size()], rank, rng)))
	NxBattle.SIZE = 7
	var b := NxBattle.create(teams[0], teams[1], seed)
	while not b.placing.is_empty():
		b.place(NxAi.place(b))
	b.start()
	b.events.clear()
	return b


func _wait(t: NxThinker) -> int:
	var frames := 0
	while t.thinking():
		await get_tree().process_frame
		frames += 1
	return frames


func test_it_plans_the_same_as_without_a_thread() -> void:
	var b := _battle(15, 3)
	var t := NxThinker.new()
	for k in 4:
		var level: int = [2, 1, 0, 2][k]
		var plan := NxAi.plan(b.clone(), level)
		t.start(b, level)
		await _wait(t)
		assert_array(t.take(b)).is_equal(plan)
		assert_array(b.events).is_empty()                          # nothing of its search reaches the battle
		var serial := b.serial
		for a in plan:
			NxAi.act(b, a)
			if b.over or b.serial != serial:
				break
		if b.serial == serial:
			b.end_turn()
		b.events.clear()


func test_a_plan_for_a_battle_that_has_changed_is_dropped() -> void:
	var b := _battle(3, 4)
	var t := NxThinker.new()
	t.start(b, 0)
	b.end_turn()
	await _wait(t)
	assert_that(t.take(b)).is_null()
	assert_that(NxThinker._running).is_null()


func test_a_new_search_drops_the_one_that_runs() -> void:
	var b := _battle(15, 3)
	var plan := NxAi.plan(b.clone(), 1)
	var one := NxThinker.new()
	var two := NxThinker.new()
	one.start(b)
	OS.delay_msec(30)
	var began := Time.get_ticks_msec()
	two.start(b, 1)
	assert_int(Time.get_ticks_msec() - began).is_less(500)
	assert_that(one.take(b)).is_null()
	await _wait(two)
	assert_array(two.take(b)).is_equal(plan)
	assert_bool(NxAi.stop).is_false()
	assert_bool(NxAi._planning).is_false()


func _screen() -> Control:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var s := BattleSetup.new()
	var ids := NxContent.drawn_ids()
	for side in 2:
		for i in 3:
			s.teams[side].append(NxBuild.monster(Growth.random_monster(ids[i + 3 * side], 15, rng)))
	s.human.assign([false, false])
	BattleSetup.next = s
	var screen: Control = load(BattleSetup.SCENE).instantiate()
	add_child(screen)
	return screen


func test_the_screen_runs_on_while_it_thinks_and_can_be_left() -> void:
	var level: int = GameSettings.difficulty
	GameSettings.difficulty = NxAi.HARD
	var screen := _screen()
	var b: NxBattle = screen.b
	var frames := 0
	var longest := 0
	var last := Time.get_ticks_msec()
	var until := last + 20000
	while b.serial < 4 and Time.get_ticks_msec() < until:          # some turns are played
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		if screen._thinker.thinking():
			frames += 1
			longest = maxi(longest, now - last)
		last = now
	assert_int(b.serial).is_greater_equal(4)
	assert_int(frames).is_greater(20)
	print("frames while it thought: %d, the longest %d ms" % [frames, longest])
	assert_int(longest).is_less(400)
	# paused: nobody acts, though the search may end
	get_tree().paused = true
	await get_tree().process_frame
	var stood := NxThinker._stand(b)
	for k in 200:
		await get_tree().process_frame
	await get_tree().create_timer(3.0).timeout
	assert_int(NxThinker._stand(b)).is_equal(stood)
	get_tree().paused = false
	# left in the middle of a thought
	until = Time.get_ticks_msec() + 20000
	while not screen._thinker.thinking() and Time.get_ticks_msec() < until:
		await get_tree().process_frame
	assert_bool(screen._thinker.thinking()).is_true()
	var began := Time.get_ticks_msec()
	remove_child(screen)
	print("left after %d ms" % (Time.get_ticks_msec() - began))
	assert_int(Time.get_ticks_msec() - began).is_less(500)
	assert_that(NxThinker._running).is_null()
	assert_bool(NxAi.stop).is_false()
	screen.queue_free()
	for k in 30:
		await get_tree().process_frame
	GameSettings.difficulty = level
	BattleSetup.next = null
