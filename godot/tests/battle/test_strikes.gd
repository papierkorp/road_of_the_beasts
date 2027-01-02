extends GdUnitTestSuite
## Strikes of every form: what they do, what they leave alone and what holds their damage.

const Shapes := preload("res://tests/battle/shapes.gd")
const NORTH := 0


func _monster(name: String, speed: int, skills: Array) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 9
	u.max_ap = 9
	u.movement = 3
	u.speed = speed
	u.copies = 1
	u.power = 3
	for id: StringName in skills:
		u.skills.append(Shapes.card(id))
		if id in Shapes.STRIKES:
			u.skills[-1].basic = &"strike"
	return u


## On an empty board of 7 × 7: the Statues at (3, 6) and (3, 0) · A at (3, 4) with the skill `id` · the Copies of B at `foes`.
func _duel(id: StringName, foes: Array, traits: Array = []) -> NxBattle:
	NxBattle.SIZE = 7
	var x := NxBattle.new()
	x.terrain.resize(49)
	var a := _monster("A", 9, [id])
	a.traits.assign(traits)
	var b := _monster("B", 1, [&"shove"])
	b.copies = foes.size()
	NxBattle._mould(a, 0)
	NxBattle._mould(b, 1)
	x._raise_statue(0, 0, a, Vector2i(3, 6))
	x._raise_statue(1, 0, b, Vector2i(3, 0))
	x._call_copy(x.units[0])
	for k in foes.size():
		x._call_copy(x.units[1])
	x.units[2].pos = Vector2i(3, 4)
	for k in foes.size():
		x.units[3 + k].pos = foes[k]
	x.start()
	return x


func _lost(x: NxBattle) -> Array:
	return x.units.filter(func(u: NxUnit) -> bool: return u.side == 1 and not u.statue).map(func(u: NxUnit) -> int: return u.max_hp - u.hp)


## Which of those around it each form strikes, and where the first of them and the user stand then.
func test_each_form_strikes_its_squares() -> void:
	for case: Array in [
			[&"hit_push", [Vector2i(3, 3)], [1], Vector2i(3, 2), Vector2i(3, 4)],
			[&"hit_line", [Vector2i(3, 2), Vector2i(3, 1)], [1, 0], Vector2i(3, 2), Vector2i(3, 4)],
			[&"hit_wide", [Vector2i(2, 3), Vector2i(4, 3), Vector2i(4, 5)], [1, 1, 0], Vector2i(2, 3), Vector2i(3, 4)],
			[&"hit_around", [Vector2i(2, 4), Vector2i(3, 5), Vector2i(2, 3)], [1, 1, 0], Vector2i(2, 4), Vector2i(3, 4)],
			[&"hit_dash", [Vector2i(3, 1)], [1], Vector2i(3, 1), Vector2i(3, 2)],
			[&"hit_dash", [Vector2i(3, 0)], [0], Vector2i(3, 0), Vector2i(3, 1)]]:      # a square too far: it runs its range
		var x := _duel(case[0], case[1])
		x.use_skill(0, NORTH)
		assert_array([_lost(x), x.units[3].pos, x.units[2].pos]).override_failure_message(case[0]).is_equal(case.slice(2))


func test_a_living_copy_protects_its_statue_from_every_strike() -> void:
	for k in Shapes.STRIKES:
		var x := _duel(k, [Vector2i(0, 0)])
		x.units[2].pos = Vector2i(3, 1)
		x.use_skill(0, NORTH)
		assert_array([x.units[1].hp, x.units[1].pos]).override_failure_message(k).is_equal([3, Vector2i(3, 0)])


func test_every_kin_strike_takes_exactly_one_power_while_exposed() -> void:
	for k in Shapes.STRIKES:
		var x := _duel(k, [Vector2i(0, 0)])
		x.units[2].pos = Vector2i(3, 1)
		x.units[2].skills[0].damage = 3
		x._damage(x.units[3], 9, "Copy falls", &"edge")
		assert_bool(x.exposed(x.units[1])).is_true()
		assert_int(x.preview(0, NORTH).units[1].hp).override_failure_message(k).is_equal(1)
		assert_int(x.units[1].hp).is_equal(2)
		x.use_skill(0, NORTH)
		assert_int(x.units[1].hp).override_failure_message(k).is_equal(1)
		assert_bool(x.events.any(func(e: Dictionary) -> bool: return e.type == "damage" and e.get("kind") == &"exposed")).is_true()
		assert_bool(x._call_copy(x.units[1])).is_true()
		assert_bool(x.exposed(x.units[1])).is_false()


func test_a_second_copy_still_protects_the_statue() -> void:
	var x := _duel(&"hit_push", [Vector2i(0, 0), Vector2i(0, 1)])
	x.units[2].pos = Vector2i(3, 1)
	x._damage(x.units[3], 9, "Copy falls", &"edge")
	assert_bool(x.exposed(x.units[1])).is_false()
	x.use_skill(0, NORTH)
	assert_int(x.units[1].hp).is_equal(2)


func test_only_a_strike_takes_power_from_an_exposed_statue_and_bond_does_not_trigger() -> void:
	var x := _duel(&"hit_push", [Vector2i(0, 0)])
	x.units[2].pos = Vector2i(3, 1)
	x.tamers[1].passives.append(&"bond")
	x._damage(x.units[3], 9, "Copy falls", &"edge")
	x.units[2].skills[0].basic = &""
	assert_int(x.preview(0, NORTH).units[1].hp).is_equal(2)
	x.units[2].skills[0].basic = &"strike"
	x.use_skill(0, NORTH)
	assert_int(x.units[1].hp).is_equal(1)
	assert_int(x.tamers[1].spent).is_equal(0)


func test_the_ai_can_finish_an_exposed_statue_with_a_line() -> void:
	var x := _duel(&"hit_line", [Vector2i(0, 0)])
	x.units[2].pos = Vector2i(3, 2)
	x.units[1].hp = 2
	x._damage(x.units[3], 9, "Copy falls", &"edge")
	for act in NxAi.plan(x, NxAi.HARD, NxAi.HUNTER):
		NxAi.act(x, act)
	assert_bool(x.units[1].alive).is_false()
	assert_int(x.winner).is_equal(0)


func test_split_cannot_spend_the_last_power() -> void:
	var x := _duel(&"split", [Vector2i(0, 0)])
	x.units[0].hp = 1
	assert_bool(x.can_use(0)).is_false()
	assert_bool(x.use_skill(0, NORTH)).is_false()
	assert_int(x.living(0).size()).is_equal(1)
	assert_int(x.units[0].hp).is_equal(1)


func test_only_the_card_of_a_strike_raises_its_damage() -> void:
	var x := _duel(&"hit_line", [Vector2i(3, 3)])
	x.units[2].skills[0].damage = 4
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([4])
	x = _duel(&"hit_line", [Vector2i(3, 3)])                      # no larger shape: that is no damage for it
	x.units[2].skills[0].merge({shape = &"line3", larger = 1}, true)
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1])
	x = _duel(&"shove", [Vector2i(3, 3)])                          # what any other skill deals stays 1
	x.units[2].skills[0].damage = 3
	x.use_skill(0, NORTH)
	assert_array(_lost(x)).is_equal([1])


func test_an_announced_attack_takes_the_power_on_its_card() -> void:
	for x: Array in [[&"late_far", 1], [&"late_far", 2]]:
		var c := Shapes.card(x[0])
		c.hits = x[1]
		assert_bool(BattleTerms.card_text(c).contains("takes %d Power from a Statue" % x[1])).is_true()
		var y := _duel(&"hit_push", [Vector2i(0, 0)])
		y.units[2].pos = Vector2i(3, 1)
		c.shape = &"front"
		y._announced = true
		y._strike(y.units[2], c, NORTH)
		assert_int(y.units[1].hp).is_equal(3 - x[1])
	assert_array([NxBattle.HIT_POWER, NxBattle.FALL_POWER, NxBattle.BLOW]).is_equal([1, 1, 1])


func test_the_preview_tells_the_power_a_fallen_copy_takes() -> void:
	var x := _duel(&"hit_line", [Vector2i(3, 1)])
	x.units[2].pos = Vector2i(3, 2)
	x.units[3].hp = 1
	assert_str(BattleTerms.skill_mark(x.units[2].skills[0])).is_equal("▲")
	var p := x.preview(0, NORTH)
	assert_str(BattleTerms.aim_outcome(x.units[3], p.units[3])).is_equal("HP 1→0 ✕")
	assert_str(BattleTerms.aim_outcome(x.units[1], p.units[1])).is_equal("Power 3→2")
	assert_str(BattleTerms.aim_outcome(x.units[0], p.units[0])).is_empty()
	x.use_skill(0, NORTH)
	assert_int(p.units[1].hp).is_equal(x.units[1].hp)


func test_preview_marks_statue_lost_with_its_copy() -> void:
	var x := _duel(&"hit_line", [Vector2i(3, 1)])
	x.units[2].pos = Vector2i(3, 2)
	x.units[1].hp = 1
	x.units[3].hp = 1
	var p := x.preview(0, NORTH)
	assert_str(BattleTerms.aim_outcome(x.units[1], p.units[1])).is_equal("Power 1→0 ✕")
	assert_str(BattleTerms.skill_mark({kind = &"surge"})).is_equal("◆")
	assert_str(BattleTerms.skill_mark({basic = &"strike", kind = &"strike"})).is_equal("▲")
	assert_str(BattleTerms.skill_mark({kind = &"strike"})).is_equal("●")
	assert_str(BattleTerms.skill_mark(NxContent.card(&"cragtrunk"))).is_equal("○")
	assert_str(BattleHelp.rules_text()).contains("! Exposed")


func test_battle_help_opens_on_basics_and_can_show_each_section() -> void:
	var screen = load("res://battle/screen/battle.tscn").instantiate()
	add_child(screen)
	screen._show_rules()
	var layer: Node = screen.get_node("Rules")
	var picker: OptionButton = layer.find_children("*", "OptionButton", true, false)[0]
	var body: RichTextLabel = layer.find_children("*", "RichTextLabel", true, false)[0]
	var signs: GridContainer = layer.find_children("*", "GridContainer", true, false)[0]
	assert_str(body.text).is_equal(BattleHelp.rules_text(0))
	assert_bool(signs.visible).is_false()
	var sections := BattleHelp.rules()
	for i in sections.size():
		picker.item_selected.emit(i)
		assert_str(body.text).contains(sections[i][0])
		assert_bool(signs.visible).is_equal(sections[i][0] == BattleHelp.SIGNS_TITLE)
	picker.item_selected.emit(picker.item_count - 1)
	assert_str(body.text).is_equal(BattleHelp.rules_text(-1, true))
	assert_bool(signs.visible).is_true()
	assert_int(signs.get_child_count()).is_equal(2 * BattleHelp.board_signs().size())
	screen.free()


## Every sign of the help is one the board can draw, and the states, the seals of who fells and the signs of announcing are all there.
func test_help_draws_every_sign_of_the_board() -> void:
	var ids: Array = BattleHelp.board_signs().map(func(s: Array) -> StringName: return s[0])
	for s: StringName in SkillSigns.STATES:
		assert_array(ids).contains([StringName("state_%s" % s)])
	for what: Dictionary in [{"damage": 1}, {"home": true}, {"onto": true}]:
		assert_array(ids).contains([StringName("felled_%s" % BattleTerms.felled_sign(what))])
	for word: String in NxBoard2D.ANNOUNCE_SIGNS:
		assert_bool(ids.any(func(id: StringName) -> bool: return String(id).begins_with("announce_") and NxBoard2D.ANNOUNCE_SIGNS[String(id).trim_prefix("announce_")] == NxBoard2D.ANNOUNCE_SIGNS[word])).is_true()
	var square := Control.new()
	square.size = Vector2.ONE * 92
	var unknown: Array = []
	square.draw.connect(func() -> void:
		unknown.append(&"drawn")
		for id: StringName in ids:
			if not NxBoard2D.draw_sample(square, id, Rect2(Vector2.ZERO, square.size)):
				unknown.append(id))
	add_child(square)
	square.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(unknown).contains([&"drawn"])
	assert_array(unknown.filter(func(id: StringName) -> bool: return id != &"drawn")).is_empty()
	square.free()
