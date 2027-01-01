extends GdUnitTestSuite
## The card shows the whole draw, even when only the first knot can be taken.


func test_choose_and_undo_on_the_same_tree() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var g := Growth.fresh(&"raincrane", rng, 1)
	var card: GrowthCard = auto_free(GrowthCard.new())
	card.trying = true
	add_child(card)
	await card.open(g)
	var name_before: String = g.tree[0].entries[0].name
	var first := _button(card, name_before)
	assert_bool(first.disabled).is_false()
	assert_bool(_button(card, g.tree[-1].entries[0].name).disabled).is_true()
	assert_bool(card._tree_scroll.get_v_scroll_bar().visible).is_false()
	first.pressed.emit()
	for i in 5:
		await get_tree().process_frame
	assert_int(g.choices.size()).is_equal(1)
	assert_bool(_button(card, "✓ " + name_before).disabled).is_true()
	_button(card, "Undo last choice").pressed.emit()
	for i in 5:
		await get_tree().process_frame
	assert_array(g.choices).is_empty()
	assert_bool(_button(card, name_before).disabled).is_false()


## Every entry shows the signs of its categories beside its whole name and names them in its detail; a stat has none.
func test_the_entries_show_their_categories() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var card: GrowthCard = auto_free(GrowthCard.new())
	add_child(card)
	for id: StringName in [&"cragboar", &"raincrane"]:
		var g := Growth.fresh(id, rng, 12, 3)
		Growth.choose_random(g, rng)
		await card.open(g)
		var buttons := card._tree_scroll.find_children("*", "Button", true, false)
		var at := 0
		for knot: Dictionary in _by_row(g.tree):
			for e: Dictionary in knot.entries + knot.extra:
				var b: Button = buttons[at]
				at += 1
				assert_str(b.text).contains(e.name)
				var signs := b.find_children("*", "TextureRect", true, false)
				assert_int(signs.size()).override_failure_message(e.name).is_equal(e.cats.size())
				for c: String in e.cats:
					assert_str(b.tooltip_text).contains(BattleTerms.CATEGORIES[StringName(c)].name)
				if not signs.is_empty():
					var wide := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.SMALL).x
					assert_float(b.global_position.x + 10 + wide).override_failure_message(e.name).is_less(signs[0].global_position.x)
		assert_int(at).is_equal(buttons.size())


## The knots as the card lays them out: a row for each place, a column for each stage.
func _by_row(tree: Array) -> Array:
	return range(tree.size()).map(func(i: int) -> Dictionary: return tree[i % GrowthCard.COLUMNS * NxContent.STEPS + floori(i / float(GrowthCard.COLUMNS))])


## Every page of the overview is written, and a shape names a skill under “By an upgrade” only where a tree can lead there.
func test_the_overview_shows_the_tree_and_no_upgrade_nobody_is_offered() -> void:
	var pages := {}
	for page: Array in load("res://progression/screens/overview/nx_overview.gd").pages():
		pages[page[0]] = page[1]
		assert_int(page[1].length()).override_failure_message(page[0]).is_greater(200)
	for kind: String in NxDrawnTree.ORDER:
		assert_str(pages["Growth"]).contains(NxDrawnTree.KNOTS[kind])
	assert_str(pages["Shapes"]).contains("[b]By an upgrade:[/b] ")
	var later := ""
	for part in pages["Shapes"].split("[b]By an upgrade:[/b] ").slice(1):
		later += ", " + part.get_slice("[/cell]", 0).strip_edges() + ","
	assert_str(later).contains(", Thorn Whip,")
	for id in NxContent.kin_ids():
		for sk in NxContent.tree(id).skills.slice(1 if id == &"kin_void" else 0):
			var shape := NxContent.technique_upgrade(sk).any(func(n: Dictionary) -> bool: return n.effect == "shape")
			assert_bool(later.contains(", %s," % NxContent.skill(sk).display_name)).override_failure_message(sk).is_equal(shape)


func test_the_setup_shows_the_tree_of_every_monster() -> void:
	var before := [NxSession.team, NxSession.tamer]
	NxSession.randomize_all(12)
	NxSession.team[0] = Growth.random_monster(&"voidgazer", 12, RandomNumberGenerator.new())
	var screen: Control = auto_free(load(NxSession.SETUP_SCENE).instantiate())
	add_child(screen)
	var trees := screen.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Learning tree · 12 / 12 chosen")
	assert_int(trees.size()).is_equal(NxSession.team_size)
	for g: Dictionary in [NxSession.team[0], NxSession.tamer]:
		await screen._card.open(g)
		assert_bool(screen._card.visible).is_true()
	NxSession.team = before[0]
	NxSession.tamer = before[1]


func _button(card: GrowthCard, text: String) -> Button:
	for b: Button in card.find_children("*", "Button", true, false):
		if b.text == text:
			return b
	return null
