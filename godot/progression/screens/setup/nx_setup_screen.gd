extends Control
## The setup of the battle: the tamer and up to three monsters, how they are played, what they learn
## on the card (`GrowthCard`). The other side is drawn at random (`NxSession.start`).

const TEAM := NxSession.MAX_TEAM

var _columns: HBoxContainer
var _rank: Label
## Where nodes are learned, over the screen.
var _card: GrowthCard
var _size: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.ground_rect())
	for p in NxContent.problems():
		push_error("NxContent: " + p)
	NxSession.complete()
	_card = GrowthCard.new()
	_card.trying = true
	_card.changed.connect(_rebuild)
	add_child(_card)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	margin.add_child(col)

	var bar := HFlowContainer.new()                # it wraps where the screen is narrow, as on a phone
	bar.add_theme_constant_override("h_separation", 12)
	bar.add_theme_constant_override("v_separation", 8)
	col.add_child(bar)
	_bar_button(bar, "Back", func(): PauseMenu.to_main_menu(get_tree()))
	var title := Label.new()
	title.text = "Battle"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UiTheme.ACCENT)
	title.custom_minimum_size.x = 140
	bar.add_child(title)
	var dice := _bar_button(bar, "Random", func():
		NxSession.randomize_all(NxSession.monster_rank)
		_rebuild())
	dice.tooltip_text = "Draws three monsters, a way to play each, and the tamer anew, at the rank of the monsters."
	_bar_button(bar, "−", _change_rank.bind(-1))
	_rank = Label.new()
	bar.add_child(_rank)
	_bar_button(bar, "+", _change_rank.bind(1))
	_bar_button(bar, "−", _change_size.bind(-1, false)).tooltip_text = "One monster less on your side."
	_bar_button(bar, "+", _change_size.bind(1, false)).tooltip_text = "One monster more on your side."
	_size = Label.new()
	bar.add_child(_size)
	_bar_button(bar, "−", _change_size.bind(-1, true)).tooltip_text = "One monster less on the other side."
	_bar_button(bar, "+", _change_size.bind(1, true)).tooltip_text = "One monster more on the other side."
	var two := CheckBox.new()
	two.text = "Two players at this device"
	two.button_pressed = NxSession.hotseat
	two.toggled.connect(func(on: bool): NxSession.hotseat = on)
	bar.add_child(two)
	var ghosts := CheckBox.new()
	ghosts.text = "Statues are ghosts"
	ghosts.tooltip_text = "A trial: a Copy may stand on a Statue, its own or an enemy's. Nothing is laid there, and what strikes the square strikes both. Random Battle goes by it too."
	ghosts.button_pressed = NxSession.ghosts
	ghosts.toggled.connect(func(on: bool): NxSession.ghosts = on)
	bar.add_child(ghosts)
	var start := _bar_button(bar, "Start the battle", func(): NxSession.start(get_tree()))
	start.custom_minimum_size.x = 240

	# the columns scroll sideways where they do not fit; on a handheld the whole of them scrolls both ways and the
	# lists inside them do not scroll on their own
	var around := ScrollContainer.new()
	around.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not UiTheme.handheld():
		around.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(around)
	_columns = HBoxContainer.new()
	_columns.add_theme_constant_override("separation", 12)
	_columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	around.add_child(_columns)
	_rebuild()


## What holds a long list of a column: it scrolls on its own, but not on a handheld, where the screen scrolls as a
## whole and a list in it shows all it has.
func _list_box(col: Control) -> Control:
	var box: Control
	if UiTheme.handheld():
		box = MarginContainer.new()
	else:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		box = scroll
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(box)
	return box


func _bar_button(parent: Control, text: String, action: Callable) -> Button:
	var x := Button.new()
	x.text = text
	x.custom_minimum_size = Vector2(56, 48)
	x.pressed.connect(action)
	parent.add_child(x)
	return x


func _change_size(by: int, foe: bool) -> void:
	if foe:
		NxSession.foe_size = clampi(NxSession.foe_size + by, 1, TEAM)
	else:
		NxSession.team_size = clampi(NxSession.team_size + by, 1, TEAM)
	_rebuild()


## Mixed teams can include monsters with longer progressions.
func _team_max_rank() -> int:
	var highest := 0
	for g: Dictionary in NxSession.team.slice(0, NxSession.team_size):
		highest = maxi(highest, Growth.max_rank_of(g))
	return highest


## The rank of every monster of the team; a lower one takes back what it no longer gives.
func _change_rank(by: int) -> void:
	var highest := _team_max_rank()
	NxSession.monster_rank = clampi(mini(NxSession.monster_rank, highest) + by, 0, highest)
	for g in NxSession.team:
		g.rank = NxSession.monster_rank
		Growth.trim(g)
	_rebuild()


func _rebuild() -> void:
	_rank.text = "Monster rank: %d" % mini(NxSession.monster_rank, _team_max_rank())
	for c in _columns.get_children():
		c.queue_free()
	_columns.add_child(_tamer_column())
	_size.text = "%d against %d" % [NxSession.team_size, NxSession.foe_size]
	for i in NxSession.team_size:
		_columns.add_child(_column(i))


func _column(i: int) -> Control:
	var m: Dictionary = NxSession.team[i]
	var sp := NxContent.species(m.species)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.x = 400
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)

	var pick := OptionButton.new()
	var ids := NxContent.tried_ids()          # those to try first stand first
	ids.append_array(NxContent.species_ids().filter(func(id: StringName) -> bool: return not ids.has(id)))
	for id in ids:
		pick.add_item(NxContent.species(id).display_name)
	pick.select(ids.find(m.species))
	pick.custom_minimum_size.y = 48
	pick.item_selected.connect(func(k: int):
		NxSession.team[i] = Growth.random_monster(ids[k], NxSession.monster_rank, _dice())
		_rebuild())
	col.add_child(pick)
	var family := " · ".join(sp.trees.map(func(id: StringName) -> String: return NxContent.tree_name(id)))
	if Growth.drawn(m):
		col.add_child(UiTheme.label("%s · %s\n%s" % [family, NxContent.TALENT_NAMES[m.talent - 1], Growth.rank_of(m)], UiTheme.SMALL, UiTheme.DIM, true))
	else:
		var aptitude := OptionButton.new()
		for profile in Training.NAMES:
			aptitude.add_item("%s · %s" % [profile, family])
		aptitude.select(m.get("profile", 0))
		aptitude.tooltip_text = "Try another natural growth path. Trades you can no longer pay are refunded. Aptitude is permanent at home."
		aptitude.item_selected.connect(func(k: int) -> void:
			m.profile = k
			Growth.trim(m)
			_rebuild())
		col.add_child(aptitude)
	var ways := HBoxContainer.new()
	col.add_child(ways)
	for k in sp.ways.size():                  # the ways written down, a press each
		var x := Button.new()
		x.text = sp.ways[k].name
		x.tooltip_text = sp.ways[k].text
		x.custom_minimum_size.y = 44
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		x.pressed.connect(func():
			Growth.follow(m, k)
			_rebuild())
		ways.add_child(x)
	if not Growth.drawn(m):
		var gift := OptionButton.new()
		for k in 3:
			gift.add_item("Talent: %s" % NxContent.TALENT_NAMES[k])
		gift.select(clampi(m.talent, 1, 3) - 1)
		gift.custom_minimum_size.y = 44
		gift.clip_text = true
		gift.tooltip_text = "Drawn once when a monster spawns: how many foreign entries it can choose from. Set here to try each; they are drawn anew."
		gift.item_selected.connect(func(k: int):
			m.talent = k + 1
			_draw_special(m))
		col.add_child(gift)
	col.add_child(_grow_button(m))
	var builds := HBoxContainer.new()
	col.add_child(builds)
	for k in 2:
		var on := k == int(m.get("build", 0))
		var x := _toggle(builds, "Build %d" % (k + 1), on, on)
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if on:
			x.add_theme_stylebox_override("disabled", UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.GOOD))
			x.add_theme_color_override("font_disabled_color", UiTheme.TEXT)
		x.tooltip_text = "Two builds of the same monster. Switch freely in setup."
		x.pressed.connect(func():
			Growth.change_build(m)
			_rebuild())
	if not Growth.drawn(m):
		var again := Button.new()
		again.text = "Draw its foreign entries anew"
		again.add_theme_font_size_override("font_size", 18)
		again.pressed.connect(_draw_special.bind(m))
		col.add_child(again)
	var u := NxBuild.monster(m)
	var carried := [] if Growth.drawn(m) else NxBuild.loadout(m)
	var slots := 0 if Growth.drawn(m) else Growth.slots(m)
	var card := RichTextLabel.new()
	card.bbcode_enabled = true
	card.fit_content = true
	card.add_theme_font_size_override("normal_font_size", 18)
	card.add_theme_font_size_override("bold_font_size", 18)
	var t := "[b]HP[/b] %d   [b]AP[/b] %d   [b]Movement[/b] %d   [b]Speed[/b] %d\n" % [u.max_hp, u.max_ap, u.movement, u.speed]
	t += "[b]Statue[/b] · %d Power · a fallen Copy is back %s\n" % [u.power, "in the next round" if u.copy_rounds == 1 else "after %d rounds" % u.copy_rounds]
	for id in u.traits:
		t += "%s[b]Passive · %s[/b]: %s\n" % [_signs(NxCategory.of({effect = "trait", target = String(id)})), BattleTerms.TRAITS[id][0], CardLines.trait_text(id)]
	if Growth.drawn(m):
		t += "[b]Active skills · %d[/b]\n" % u.skills.size()
	else:
		t += "[b]Skills · signature and %d of %d carried, an attack among them[/b] (it knows %d more)\n" % [carried.size(), slots, Growth.known_skills(m).size() - carried.size()]
	if NxContent.skill(sp.signature).kind == &"passive":
		t += "%s[b]%s[/b] ◉ Signature skill: %s\n" % [_signs(NxContent.skill(sp.signature).category), NxContent.skill(sp.signature).display_name, CardLines.text(NxContent.card(sp.signature))]
	var skills := u.skills if Growth.drawn(m) else NxBuild.monster(m, true).skills
	for c in skills:
		var own: bool = c.has("own")
		var line := "%s[b]%s[/b]%s: %s" % [_signs(c.category), c.name, " ◉ Signature skill" if own else (" ◆ Announced attack" if c.has("elem") else (" ▲ Strike" if c.has("strike") else "")), CardLines.text(c)]
		t += ("● %s\n" % line) if Growth.drawn(m) or own or carried.has(c.id) else "[color=#%s]○ %s[/color]\n" % [UiTheme.DIM.to_html(false), line]
	card.text = t.strip_edges()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box(col).add_child(card)
	if Growth.drawn(m):
		return panel
	var carry := HFlowContainer.new()
	col.add_child(carry)
	for c in skills:
		var id: StringName = c.id
		if c.has("own"):
			continue                              # always with it: it takes no place
		var on: bool = carried.has(id)
		var x := _toggle(carry, c.name, on, Growth.last_attack(m, carried, id) or not on and carried.size() >= slots)
		x.custom_minimum_size = Vector2(180, 44)
		x.tooltip_text = "Its only attack here: it carries one at least" if Growth.last_attack(m, carried, id) else "Carried into the battle" if on else "Known, not carried"
		x.pressed.connect(func():
			m.carried = carried.duplicate()          # with nothing chosen it was the first it knows
			if on:
				m.carried.erase(id)
			else:
				m.carried.append(id)
			_rebuild())
	return panel


## The signs of what a skill or passive is for, with the words of the first, for a text.
static func _signs(all: Array) -> String:
	var t := ""
	for c: StringName in all:
		t += "[img=18x18]%s[/img] " % (UiTheme.ICONS % BattleTerms.category_icon(c))
	return t + ("" if all.is_empty() else "[color=#%s]%s[/color]  " % [UiTheme.ACCENT.to_html(false), BattleTerms.category_text(all[0])])


## Draws the foreign entries of a monster anew by its talent.
func _draw_special(g: Dictionary) -> void:
	Growth.empty(g, "special")
	g.specials = Growth.random_specials(NxContent.species(g.species), _dice(), g.talent)
	Growth.trim(g)
	_rebuild()


## Opens the card for this individual.
func _grow_button(g: Dictionary) -> Button:
	var x := Button.new()
	if Growth.drawn(g):
		x.text = "Learning tree · %d / %d chosen" % [g.choices.size(), Growth.total(g)]
	elif Growth.is_tamer(g):
		x.text = "Grow · %d of %d rises left" % [Growth.left(g), Growth.total(g)]
	else:
		x.text = "Grow · %d/%d choices · %d training" % [Growth.left(g), Growth.total(g), Growth.points_left(g)]
	x.custom_minimum_size.y = 52
	x.pressed.connect(_card.open.bind(g))
	return x


func _dice() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return rng


# ---------------------------------------------------------------- the tamer

## The tamer: its rank, the skills it learned, which of them it carries, and its passives.
func _tamer_column() -> Control:
	var g := NxSession.tamer
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.x = 400
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	var bar := HBoxContainer.new()
	col.add_child(bar)
	var title := Label.new()
	title.text = "Tamer"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", UiTheme.ACCENT)
	title.custom_minimum_size.x = 100
	bar.add_child(title)
	_bar_button(bar, "−", _change_tamer_rank.bind(-1))
	var name := Label.new()
	name.text = " %s " % Growth.rank_of(g)
	bar.add_child(name)
	_bar_button(bar, "+", _change_tamer_rank.bind(1))
	col.add_child(_grow_button(g))
	var slots := Growth.slots(g)
	var info := Label.new()
	info.text = "Learned %d skills · carried %d of %d · used per battle %d" % [g.skills.size(), g.carried.size(), slots, Growth.TAMER_ACTIONS[Growth.stage_of(g) - 1]]
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 18)
	col.add_child(info)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	_list_box(col).add_child(list)
	for id: StringName in g.skills:
		var carried: bool = g.carried.has(id)
		var card := NxBuild.tamer_card(g, id)
		var row := HBoxContainer.new()
		list.add_child(row)
		for c: StringName in card.category:
			row.add_child(UiTheme.icon_rect(BattleTerms.category_icon(c), 22, UiTheme.ACCENT))
		var head := Label.new()
		head.text = card.name
		head.tooltip_text = ", ".join(card.category.map(BattleTerms.category_text))
		head.mouse_filter = Control.MOUSE_FILTER_PASS
		head.add_theme_font_size_override("font_size", 22)
		head.add_theme_color_override("font_color", UiTheme.ACCENT)
		head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(head)
		_toggle(row, "Carried" if carried else "Carry", carried, not carried and g.carried.size() >= slots).pressed.connect(func():
			if carried:
				g.carried.erase(id)
			else:
				g.carried.append(id)
			_rebuild())
		_text(list, BattleTerms.tamer_card_text(card))
	for n in NxContent.tamer_branch(&""):
		if g.nodes.has(n.id):
			_text(list, "Passive · %s: %s" % [n.name, NxContent.tamer_node_text(n)])
	return panel


func _text(parent: Control, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 18)
	parent.add_child(l)


func _toggle(parent: Control, text: String, on: bool, off: bool) -> Button:
	var x := Button.new()
	x.text = text
	x.toggle_mode = true
	x.button_pressed = on
	x.disabled = off
	x.custom_minimum_size = Vector2(110, 44)
	x.add_theme_font_size_override("font_size", 18)
	parent.add_child(x)
	return x


## A lower rank takes back what it no longer gives.
func _change_tamer_rank(by: int) -> void:
	NxSession.tamer.rank = clampi(NxSession.tamer.rank + by, 0, Growth.max_rank_of(NxSession.tamer))
	Growth.trim(NxSession.tamer)
	_rebuild()
