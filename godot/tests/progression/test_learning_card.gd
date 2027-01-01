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
	assert_bool(_button(card, GrowthCard._entry_name(g.tree[-1].entries[0])).disabled).is_true()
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


## Every entry shows the signs of its categories beside its whole name and names them in its detail; one of the body shows its two sides instead.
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
		for knot: Dictionary in g.tree:
			for e: Dictionary in knot.entries + knot.extra:
				var b: Button = buttons[at]
				at += 1
				if e.has("gives"):                         # what it gives and what it takes, each in its colour
					var sides := b.find_children("*", "Label", true, false)
					assert_array(sides.map(func(l: Label) -> String: return l.text.strip_edges())).is_equal(NxStats.body_texts(e).filter(func(t: String) -> bool: return t != ""))
					assert_bool(sides.size() == 1 or sides[0].get_theme_color("font_color") != sides[1].get_theme_color("font_color")).is_true()
					continue
				assert_str(b.text).contains(GrowthCard._entry_name(e))
				assert_str(GrowthCard._entry_name(e)).contains(String(e.name).trim_suffix(" II"))
				var signs := b.find_children("*", "TextureRect", true, false)
				assert_int(signs.size()).override_failure_message(e.name).is_equal(e.cats.size())
				for c: String in e.cats:
					assert_str(b.tooltip_text).contains(BattleTerms.SIGNS[StringName(c)][0])
				var speed := BattleTerms.speed_text(NxContent.node_speed(e.node))
				var words := b.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
				assert_array(words).override_failure_message(e.name).is_equal([] if speed == "" else [speed.trim_suffix(" Speed")])
				assert_bool(speed == "" or b.tooltip_text.contains(speed)).override_failure_message(e.name).is_true()
				if not signs.is_empty():
					var wide := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
					assert_float(b.global_position.x + 10 + wide).override_failure_message(e.name + " " + speed).is_less(signs[0].get_parent().get_child(0).global_position.x)
		assert_int(at).is_equal(buttons.size())


## Every page of the overview is written: each pool with its marks, passives and masteries, each monster with what it begins with, and
## nothing of what is gone.
func test_the_overview_shows_every_pool_and_every_monster() -> void:
	var pages := {}
	for page: Array in load("res://progression/screens/overview/nx_overview.gd").pages():
		pages[page[0]] = page[1]
		assert_int(page[1].length()).override_failure_message(page[0]).is_greater(200)
	for kind: String in NxDrawnTree.ORDER:
		assert_str(pages["Growth"]).contains(NxDrawnTree.KNOTS[kind])
	for id in NxContent.pool_ids():
		var page: String = pages["Kins" if String(id).begins_with("kin_") else "Elements" if String(id).begins_with("elem_") else "Everybody"]
		for m in NxBasics.marks_of(id):
			assert_str(page).override_failure_message("%s: %s" % [id, m.name]).contains("%s[/color][/b]" % m.name)
		for n in NxContent.pool_nodes(id).filter(func(x: Dictionary) -> bool: return x.effect != "mark"):
			assert_str(page).override_failure_message("%s: %s" % [id, n.name]).contains("[b]%s[/b]" % n.name)
	for b in NxBasics.all_basics():
		assert_str(pages["Basic skills"]).contains("[b]%s[/b]" % NxContent.skill(b).display_name)
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		assert_str(pages["Monsters"]).contains("[b]%s[/b]" % sp.display_name)
		for m in sp.marks:
			assert_str(pages["Monsters"]).override_failure_message("%s: %s" % [id, m.name]).contains(("%s[/color][/b]" if m.has("on") else "[b]%s[/b]") % m.name)      # a mark, or an entry that changes the monster
		if not sp.mastery.is_empty():
			assert_str(pages["Monsters"]).contains("[b]%s[/b]" % sp.mastery.name)
	var all := "".join(pages.values())
	for word: String in ["Technique", "Nature", "Dragging Bite", "Upheaval", "Graft", "oreign", "ignature", "Relay", "Categor", "Own things", "Upgrades of", "<null>"]:
		assert_bool(all.contains(word)).override_failure_message(word).is_false()


## The filter takes a word as it is read and a sign by its name; a page with few sections has a button for each.
func test_the_overview_filters_and_leads_to_a_pool() -> void:
	var overview: GDScript = load("res://progression/screens/overview/nx_overview.gd")
	var kins := func(filter: String) -> String: return overview.pages(filter).filter(func(p: Array) -> bool: return p[0] == "Kins")[0][1]
	assert_str(kins.call("Charging")).contains("Charging[/color][/b]").not_contains("Hauling[/color][/b]")
	assert_str(kins.call("MASTERY")).contains("[b]Stampede[/b]").not_contains("Charging[/color][/b]")
	assert_str(kins.call("img")).contains("Nothing here holds")
	var screen: Control = auto_free(overview.new())
	add_child(screen)
	var tab: int = overview.pages().map(func(p: Array) -> String: return p[0]).find("Kins")
	screen._tabs.current_tab = tab
	for i in 3:
		await get_tree().process_frame
	var b: Button = screen._pages_of[tab].find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "Swarm")[0]
	b.pressed.emit()
	await get_tree().process_frame
	assert_int(screen._pages_of[tab].get_child(1).scroll_vertical).is_greater(500)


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
