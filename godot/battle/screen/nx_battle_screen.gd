extends Control
## The battle of the new draft (docs/battle/battle.md): the board, the order of the round, the card of a monster,
## its skills and a log that names the cause of every point of damage. The player's side is side 1 (blue, bottom).

const SETUP_SCENE := "res://progression/screens/setup/setup.tscn"
const SELF_SCENE := "res://battle/screen/battle.tscn"
const PACE := 0.55

var b: NxBattle
var _view: NxBoard2D
## Width of the left and the right panel.
var _room := Vector2.ZERO
## The left panel is shown (it can be put away).
var _left_open := true
## The square the pointer rests on or the last one tapped.
var _look := Vector2i(-1, -1)
var _queue: VBoxContainer
var _log: RichTextLabel
var _card: RichTextLabel
## While it is pressed a tap only looks at a square: what a pointer does by resting on it.
var _look_only: Button
var _skills: GridContainer
var _hint: Label
var _confirm: Button
var _cancel: Button
var _end: Button
var _aim_skill := -1
var _aim_dir := -1
## The Seal is being aimed (against a wild monster); it takes `_aim_cells` like a tamer skill.
var _aim_seal := false
## The tamer skill being aimed, and the squares chosen for it (a Nudge takes two).
var _aim_tamer := -1
var _aim_cells: Array[Vector2i] = []
var _tamer_box: VBoxContainer
var _foe: RichTextLabel
var _busy := false
var _human := [true, false]
var _pause: PauseMenu                      # Escape, when no aim is open: continue, the team, again, settings, main menu
var _lines: Array[String] = []
## Quick Hand: the player may use a tamer skill before this enemy acts; the turn it was last offered in.
var _quick_open := false
var _quick_asked := -1
signal quick_closed
## Counts the calls of `_after`.
var _shown := 0
## The monster a tap chose to look at: the card comes back to it when the pointer leaves the board, and stays on
## it while “Look” is on. -1: none. It is let go when another monster's turn begins, unless “Look” is on.
var _pinned := -1
var _pinned_turn := -1
## The show board: what a tap sets (`_bench_items`), of which monster and for which side.
var _bench: OptionButton
var _bench_species: OptionButton
var _bench_side: OptionButton
## Each [text, what, ...]: &"play", &"copy", &"statue", &"ground" with its terrain and the look of a Block, &"clear".
var _bench_items: Array = []
## AP and Tempo of a Copy on the show board, filled up after every action.
const ENDLESS := 99


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	_pause = PauseMenu.new()
	_pause.busy = func() -> bool: return _aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal
	add_child(_pause)
	if NxSession.wild != &"":                   # a wild monster: the only way out is back to where it was met
		_pause.add_entry("Flee", _leave_wild.bind(false))
	else:
		if not NxSession.auto:
			_pause.add_entry("Change the team", func(): get_tree().change_scene_to_file(SETUP_SCENE))
		_pause.add_entry("Start again", func(): get_tree().change_scene_to_file(SELF_SCENE))
	_human = [not NxSession.auto, NxSession.hotseat and not NxSession.auto]
	if NxSession.showcase:                  # every Copy on the show board is played by hand
		_human = [true, true]
	_build_ui()
	_new_battle()


func _new_battle() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var ids := NxContent.species_ids()
	var rank := NxSession.monster_rank
	var stage := NxBuild.tamer_stage(rank)
	if NxSession.team.is_empty():           # opened without the setup screen
		for i in 3:
			NxSession.team.append(NxBuild.random_monster(NxContent.species(ids[rng.randi_range(0, ids.size() - 1)]), rank, rng))
	var mine: Array[NxUnit] = []
	var foes: Array[NxUnit] = []
	if not NxSession.showcase:                    # the show board starts without monsters: they are set by hand
		for k in mini(NxSession.team.size(), NxSession.team_size):
			mine.append(NxBuild.monster(NxSession.team[k], stage))
		for i in NxSession.foe_size:                  # the first rises of a monster drawn for the other side learn skills
			var sp := NxContent.species(NxSession.wild) if NxSession.wild != &"" else NxContent.species(ids[rng.randi_range(0, ids.size() - 1)])
			foes.append(NxBuild.monster(NxBuild.random_monster(sp, rank, rng, NxBuild.SKILLS_FIRST), stage))
	NxBattle.SIZE = 7 if NxSession.showcase else NxBattle.board_size(maxi(mine.size(), foes.size()))
	b = NxBattle.create(mine, foes, rng.randi())
	b.board_look = NxBoard2D.LOOK_DEFAULT          # the region of a battle is not known yet
	if NxSession.showcase:
		b.endless = true
		b.edge_falls = false
		_lay_showcase()
	b.tamers[0] = NxBuild.tamer(NxSession.tamer_nodes, NxSession.tamer_carried, NxSession.tamer_rank)
	if NxSession.wild != &"":                      # a wild monster has no tamer
		b.tamers[1] = NxBuild.tamer([], [], NxSession.tamer_rank)
	else:
		b.tamers[1] = NxBuild.random_tamer(NxSession.tamer_rank, rng)      # as many nodes as the player's, drawn at random
	b.wild = NxSession.wild != &""
	_show_board()
	_set_next()


## The show board: the Block of every region and the four Flows, row by row from the far side. No
## monster stands on it: the tools of the left panel set Copies, Statues, Blocks and Flows and clear squares
## (`_bench_tap`), nothing ends the battle, and a Copy has endless AP and Tempo.
func _lay_showcase() -> void:
	b.terrain.fill(NxBattle.PLAIN)
	b.block_look.clear()
	var free: Array[Vector2i] = []
	for y in NxBattle.SIZE:
		for x in NxBattle.SIZE:
			if x == 0 or y == 0 or x == NxBattle.SIZE - 1 or y == NxBattle.SIZE - 1:      # the ring no Statue is set on
				free.append(Vector2i(x, y))
	for look in NxBoard2D.LOOKS:
		var at: Vector2i = free.pop_front()
		b.terrain[b._at(at)] = NxBattle.BLOCK
		b.block_look[b._at(at)] = look
	for d in 4:
		b.terrain[b._at(free.pop_front())] = NxBattle.FLOW_N + d


func _show_board() -> void:
	if _view != null:
		_view.queue_free()
	_view = NxBoard2D.new()
	_view.z_index = -100                  # everything of the board, its marks and plates too, lies under the panels
	_view.side_room = _side_room()
	add_child(_view)
	move_child(_view, 0)
	_view.build(b)
	_view.cell_tapped.connect(_on_cell)
	_view.cell_hovered.connect(_on_hover)


func _side_room() -> Vector2:
	return Vector2(_room.x if _left_open else 0.0, _room.y)


## Before the battle starts: what the AI has to set it sets, what a player has to set waits for a tap on
## one of the marked squares (`_on_cell`); when nothing is left the battle starts.
func _set_next() -> void:
	while not b.placing.is_empty() and not _human[b.placing[0].side]:
		b.place(NxAi.place(b))
	b.events.clear()
	if b.placing.is_empty():
		_hint.add_theme_color_override("font_color", UiTheme.DIM)
		b.start()
		_after()
		return
	var p: Dictionary = b.placing[0]
	var what: String = "the Statue of %s" % p.mould.name
	_view.steps = {}
	_view.aim = {dirs = [b.place_squares()], cells = [], hits = {}, moves = {}, falls = []}
	_hint.text = "%sSet %s: tap one of the marked squares." % ["Side %d: " % (p.side + 1) if _human[1] else "", what]
	_end.disabled = true
	_confirm.visible = false
	_cancel.visible = false
	_hint.add_theme_color_override("font_color", UiTheme.CINNABAR)
	_show_card()
	_view.refresh()


func _build_ui() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE          # taps beside the panels reach the board
	var narrow := get_viewport_rect().size.x < 1500          # a phone: the board keeps the room
	_room = Vector2(250 if narrow else 350, 350 if narrow else 460)

	var left_panel := PanelContainer.new()
	left_panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	left_panel.offset_right = _room.x
	add_child(left_panel)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	left_panel.add_child(left)
	var back := Button.new()
	back.text = "Menu (%s)" % UiTheme.key_text(&"pause")
	back.pressed.connect(func(): _pause.open())
	left.add_child(back)
	if NxSession.showcase:
		_build_bench(left)
	left.add_child(_title("Order of the round"))
	_queue = VBoxContainer.new()
	_queue.add_theme_constant_override("separation", 2)
	left.add_child(_queue)
	_foe = RichTextLabel.new()
	_foe.bbcode_enabled = true
	_foe.fit_content = true
	_foe.add_theme_font_size_override("normal_font_size", 15)
	_foe.add_theme_font_size_override("bold_font_size", 15)
	left.add_child(_foe)
	left.add_child(_title("What happened"))
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.add_theme_font_size_override("normal_font_size", 16)
	left.add_child(_log)

	# beside the left panel: put it away for more of the board, and look at squares without acting
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	tools.position = Vector2(_room.x + 10, 10)
	add_child(tools)
	var fold := Button.new()
	fold.text = "◀ Info"
	fold.custom_minimum_size = Vector2(96, 48)
	fold.pressed.connect(func() -> void:
		left_panel.visible = not left_panel.visible
		fold.text = "◀ Info" if left_panel.visible else "Info ▶"
		tools.position.x = (_room.x if left_panel.visible else 0.0) + 10
		_left_open = left_panel.visible
		_view.side_room = _side_room())
	tools.add_child(fold)
	var help := Button.new()
	help.text = "Rules"
	help.custom_minimum_size = Vector2(96, 48)
	help.tooltip_text = "Every rule of the battle in short points."
	help.pressed.connect(_show_rules)
	tools.add_child(help)
	_look_only = Button.new()
	_look_only.text = "Look"
	_look_only.toggle_mode = true
	_look_only.custom_minimum_size = Vector2(96, 48)
	_look_only.tooltip_text = "While it is on, a tap on a square only shows what is there."
	tools.add_child(_look_only)

	var right_panel := PanelContainer.new()
	right_panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	right_panel.offset_left = -_room.y
	add_child(right_panel)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right_panel.add_child(right)
	_card = RichTextLabel.new()
	_card.bbcode_enabled = true
	_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_theme_font_size_override("normal_font_size", 17)
	_card.add_theme_font_size_override("bold_font_size", 17)
	right.add_child(_card)
	_hint = Label.new()
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_color_override("font_color", UiTheme.DIM)
	right.add_child(_hint)
	_skills = GridContainer.new()                 # name and AP only; the card above and the hint say what a skill does
	_skills.columns = 2
	_skills.add_theme_constant_override("h_separation", 6)
	_skills.add_theme_constant_override("v_separation", 6)
	right.add_child(_skills)
	_tamer_box = VBoxContainer.new()
	_tamer_box.add_theme_constant_override("separation", 4)
	right.add_child(_tamer_box)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	right.add_child(buttons)
	_confirm = _button(buttons, "Confirm", _confirm_aim)
	_cancel = _button(buttons, "Cancel", _cancel_aim)
	_end = _button(buttons, "End turn", _end_turn)
	var foot := Control.new()                 # the corner below belongs to the opener of the cheat menu
	foot.custom_minimum_size.y = 44
	right.add_child(foot)


## The tools of the show board: what a tap on a square sets, of which monster and for which side.
func _build_bench(left: VBoxContainer) -> void:
	left.add_child(_title("Show board"))
	_bench_items = [["A tap plays", &"play"], ["A tap sets a Copy", &"copy"], ["A tap sets a Statue", &"statue"]]
	for look in NxBoard2D.LOOKS:
		_bench_items.append(["A tap lays a Block · %s" % String(look).capitalize(), &"ground", NxBattle.BLOCK, look])
	for d in 4:
		_bench_items.append(["A tap lays a Flow %s" % NxBattle.DIR_NAMES[d], &"ground", NxBattle.FLOW_N + d, &""])
	_bench_items.append(["A tap lays Plain ground", &"ground", NxBattle.PLAIN, &""])
	_bench_items.append(["A tap clears the square", &"clear"])
	_bench = OptionButton.new()
	_bench.fit_to_longest_item = false
	_bench.tooltip_text = "What a tap on a square of the board does. After a Copy or a Statue is set, a tap plays again."
	for item: Array in _bench_items:
		_bench.add_item(item[0])
	_bench.select(1)
	left.add_child(_bench)
	_bench_species = OptionButton.new()
	_bench_species.fit_to_longest_item = false
	_bench_species.tooltip_text = "The monster a Copy or a Statue is set of, with nodes drawn at random and every skill it knows."
	for id in NxContent.species_ids():
		_bench_species.add_item(NxContent.species(id).display_name)
		_bench_species.set_item_metadata(_bench_species.item_count - 1, id)
	left.add_child(_bench_species)
	_bench_side = OptionButton.new()
	_bench_side.add_item("Side 1 (yours)")
	_bench_side.add_item("Side 2 (the other)")
	left.add_child(_bench_side)


## A tap on the show board while a tool is chosen: sets or clears, then shows it.
func _bench_tap(c: Vector2i) -> void:
	var item: Array = _bench_items[_bench.selected]
	var done := false
	match item[1]:
		&"copy", &"statue":
			var rng := RandomNumberGenerator.new()
			rng.randomize()
			var sp := NxContent.species(_bench_species.get_selected_metadata())
			var m := NxBuild.monster(NxBuild.random_monster(sp, NxSession.monster_rank, rng), NxBuild.tamer_stage(NxSession.monster_rank), true)
			done = (b.put_copy(_bench_side.selected, m, c) if item[1] == &"copy" else b.put_statue(_bench_side.selected, m, c)) != null
			if done:
				_bench.select(0)
		&"ground":
			done = b.put_ground(c, item[2], item[3])
		&"clear":
			done = b.take(c)
	if done:
		_aim_skill = -1
		_aim_dir = -1
		_aim_tamer = -1
		_aim_cells = []
		_after()


## What a skill button shows: a small tag of its kind (announced in red, else what it does), its name and its AP.
func _skill_face(card: Dictionary, faded: bool, picked := false) -> Control:
	var tags := NxContent.skill_tags(card)
	var announced: bool = tags.when == "ANNOUNCED"
	var what: String = "ANN" if announced else {"DAMAGE": "DMG", "TERRAIN": "LAND"}.get(tags.what[-1] if not tags.what.is_empty() else "SELF", tags.what[-1] if not tags.what.is_empty() else "SELF")
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	row.modulate.a = 0.45 if faded else 1.0
	var tag := Label.new()
	tag.text = what
	tag.custom_minimum_size = Vector2(44, 0)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tag.add_theme_font_size_override("font_size", 13)
	tag.add_theme_color_override("font_color", UiTheme.PAPER_LIGHT)
	var plate := StyleBoxFlat.new()
	plate.bg_color = UiTheme.CINNABAR if announced else UiTheme.INK_SOFT
	plate.set_corner_radius_all(4)
	plate.set_content_margin_all(3)
	tag.add_theme_stylebox_override("normal", plate)
	row.add_child(tag)
	var name := Label.new()
	name.text = "%s · %d AP" % [card.name, int(card.cost)]
	name.clip_text = true
	if picked:                                # the button is inked through: its name in paper
		name.add_theme_color_override("font_color", UiTheme.PAPER_LIGHT)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(name)
	return row


func _title(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", UiTheme.ACCENT)
	return l


## The rules of the battle over the board, until it is closed.
func _show_rules() -> void:
	if has_node(^"Rules"):
		get_node(^"Rules").queue_free()
		return
	var layer := CanvasLayer.new()             # above the names and bars the board draws on top
	layer.name = "Rules"
	layer.layer = 10
	add_child(layer)
	var panel := PanelContainer.new()
	panel.theme = theme
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 40)
	layer.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	var bar := HBoxContainer.new()
	col.add_child(bar)
	var title := _title("Battle rules")
	title.add_theme_font_size_override("font_size", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	var close := Button.new()
	close.text = "Close"
	close.custom_minimum_size = Vector2(110, 48)
	close.pressed.connect(layer.queue_free)
	bar.add_child(close)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("normal_font_size", 18)
	text.add_theme_font_size_override("bold_font_size", 18)
	text.text = preload("res://progression/screens/overview/nx_overview.gd").pages()[0][1]
	scroll.add_child(text)


func _button(parent: Control, text: String, action: Callable) -> Button:
	var x := Button.new()
	x.text = text
	x.custom_minimum_size = Vector2(0, 52)
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.pressed.connect(action)
	parent.add_child(x)
	return x


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"battle_cancel") and (_aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal):
		_cancel_aim()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"battle_confirm") and ((_aim_skill >= 0 and _aim_dir >= 0) or _tamer_ready() or (_aim_seal and not _aim_cells.is_empty())):
		_confirm_aim()
		get_viewport().set_input_as_handled()


func _my_turn() -> bool:
	return not b.over and not _busy and b.active() != null and _human[b.active().side]


## The player's tamer may act: in an own turn, or before an enemy's with Quick Hand.
func _tamer_turn() -> bool:
	return _my_turn() or _quick_open


# ---------------------------------------------------------------- input

func _on_cell(c: Vector2i) -> void:
	if not b.placing.is_empty():
		if b.place(c):
			_set_next()
		return
	if NxSession.showcase and _bench.selected > 0 and not _busy and not _look_only.button_pressed:
		_bench_tap(c)
		return
	if _look_only.button_pressed or (not _my_turn() and not (_quick_open and _aim_tamer >= 0)):
		_inspect(c)
		return
	var u := b.active()
	if _aim_seal:
		if not _aim_cells.is_empty() and c == _aim_cells[0]:
			_confirm_aim()
		elif c in b.seal_targets():
			_aim_cells = [c]
			_refresh()
		else:
			_cancel_aim()
		return
	if _aim_tamer >= 0:
		var nudge: bool = b.tamer().skills[_aim_tamer].kind in [&"nudge", &"trade"]
		if _tamer_ready() and c == _aim_cells[-1]:
			_confirm_aim()
		elif nudge and not _aim_cells.is_empty() and c in b.tamer_second(_aim_tamer, _aim_cells[0]):
			_aim_cells = [_aim_cells[0], c]
			_refresh()
		elif c in b.tamer_targets(_aim_tamer):
			_aim_cells = [c]
			_refresh()
		else:
			_cancel_aim()
		return
	if _aim_skill >= 0:
		var dir := _dir_for(c)
		if dir < 0:
			_cancel_aim()
		elif dir == _aim_dir:
			_confirm_aim()
		else:
			_aim_dir = dir
			_refresh()
		return
	var d := c - u.pos
	if absi(d.x) + absi(d.y) == 1 and b.unit_at(c) == null:
		if b.step(NxBattle.DIRS.find(d)):
			_after()
		return
	_inspect(c)


## The pointer rests on a square: the panel tells what stands and lies there; while a skill is aimed, the skill
## turns to that side.
func _on_hover(c: Vector2i) -> void:
	if _aim_tamer < 0 and _aim_skill >= 0 and _my_turn() and c.x >= 0:
		var dir := _dir_for(c)
		if dir >= 0 and dir != _aim_dir:
			_aim_dir = dir
			_look = c
			_refresh()
			return
	if _pinned >= 0 and _look_only.button_pressed:
		return                                  # the card stays on the monster that was tapped
	_look_at(c, _pinned)


## A tap that does nothing else looks at the square and keeps the card on a monster standing there.
func _inspect(c: Vector2i) -> void:
	var t := b.unit_at(c) if c.x >= 0 else null
	_pinned = t.index if t != null else -1
	_pinned_turn = b.serial
	_look_at(c)


## Shows what is on a square, or on no square; the order of the round and the buttons stay as they are.
func _look_at(c: Vector2i, unit := -1) -> void:
	_look = c
	var t := b.unit_at(c) if c.x >= 0 else null
	_view.inspected = t.index if t != null else unit
	_show_card()
	_view.refresh()


func _show_card() -> void:
	var seen: int = _view.inspected
	var shown := b.units[seen] if seen >= 0 and b.units[seen].alive else b.active()
	if shown == null and NxSession.showcase:           # the show board while no Copy stands
		_card.text = "[font_size=26][color=#%s]Show board[/color][/font_size]\nChoose on the left what a tap on a square sets: a [b]Copy[/b] or a [b]Statue[/b] of the chosen monster for the chosen side, a [b]Block[/b] of a region, a [b]Flow[/b], Plain ground, or nothing (the square is cleared).\n\nA Copy has endless AP and Tempo and may use a skill again and again. Both sides are played here, nothing ends the battle, and a Statue calls no Copies.%s" % [UiTheme.OCHRE.to_html(false), _square_text(_look)]
		return
	if shown == null:                         # a statue battle before it starts: what to do, and whose Statue is set
		var t := "[font_size=26][color=#%s]Set your Statues[/color][/font_size]\n" % UiTheme.OCHRE.to_html(false)
		t += "The battle starts when all Statues stand. [b]Tap one of the marked squares[/b] to set the Statue named below; its Copies come beside it. The slowest monster sets first, and the other side sets its own in between.\n\n"
		if not b.placing.is_empty():
			var p: Dictionary = b.placing[0]
			t += "[b]Statue %d of %d[/b]\n" % [b.units.size() + 1, b.units.size() + b.placing.size()]
			t += _card_text(p.mould)
		_card.text = t + _square_text(_look)
		return
	_card.text = _card_text(shown) + _picked_text() + _square_text(_look)


## What the Statue of a monster does by its traits, and where its next Copy comes first.
func _statue_traits(st: NxUnit) -> String:
	var t := ""
	for id in st.mould.traits:
		if String(NxContent.TRAITS[id][1]).begins_with("its Statue: "):
			t += "\n[b]%s[/b] · %s" % [NxContent.TRAITS[id][0], String(NxContent.TRAITS[id][1]).trim_prefix("its Statue: ")]
	return t


## The shape of the skill that is picked: its name and its small picture.
func _picked_text() -> String:
	var u := b.active()
	if _aim_skill < 0 or u == null or _aim_skill >= u.skills.size():
		return ""
	var card: Dictionary = u.skills[_aim_skill]
	if not NxContent.SHAPE_TITLES.has(card.shape) or card.kind in [&"dash", &"leap", &"marker", &"jump", &"gather", &"overdrive", &"wind"]:
		return ""
	return "\n[b]%s · %s[/b]\n%s" % [card.name, NxContent.SHAPE_TITLES[card.shape], preload("res://progression/screens/overview/nx_overview.gd").shape_picture(card.shape)]


## What lies on a square: its terrain and the announced attacks that will take it.
func _square_text(c: Vector2i) -> String:
	if c.x < 0:
		return ""
	var lines: Array[String] = []
	match b.ground(c):
		NxBattle.BLOCK: lines.append("[b]Block[/b] · blocks steps and pushes · a push moves it 1 square")
		NxBattle.FLOW_N, NxBattle.FLOW_E, NxBattle.FLOW_S, NxBattle.FLOW_W:
			lines.append("[b]Flow[/b] · carries 1 square %s, on entering and at the start of a turn" % NxBattle.DIR_NAMES[b.ground(c) - NxBattle.FLOW_N])
	if b.edge_round() > 0 and b.on_edge(c):
		lines.append("[color=#%s][b]The edge[/b] · falls at the start of round %d[/color]" % [UiTheme.CINNABAR.to_html(false), b.edge_round()])
	for u in b.units:
		if not u.alive:
			continue
		var col: String = UiTheme.SIDE[u.side].to_html(false)
		if u.marker == c:
			lines.append("[color=#%s][b]Marker[/b] of %s[/color]" % [col, u.name])
		if not u.pending.is_empty() and c in b.pending_area(u):
			var card: Dictionary = u.skills[u.pending.skill]
			var what := "%d damage to Copies, %s to a Statue" % [b.skill_damage(u, card), "a hit" if int(card.get("hits", 1)) <= 1 else "%d hits" % card.hits] if int(card.damage) > 0 else "no damage"
			if int(card.push) != 0:
				what += ", %s %d" % ["pushes" if int(card.push) > 0 else "pulls", absi(int(card.push))]
			lines.append("[color=#%s][b]%s[/b] of %s[/color] · %s" % [col, card.name, u.name, what])
	if lines.is_empty():
		return ""
	return "\n\n[color=#%s]This square[/color]\n%s" % [UiTheme.ACCENT.to_html(false), "\n".join(lines)]


## The direction a tapped square stands for: the side of the monster it lies on; on a diagonal, the direction
## whose squares hold it.
func _dir_for(c: Vector2i) -> int:
	var u := b.active()
	var here := _own_square(u.skills[_aim_skill])
	if here.x >= 0:
		return 0 if c == here else -1
	var d := c - u.pos
	if d == Vector2i.ZERO:
		return -1
	if absi(d.x) != absi(d.y):
		if absi(d.x) > absi(d.y):
			return 1 if d.x > 0 else 3
		return 2 if d.y > 0 else 0
	for dir in 4:
		if c in b.area(u, u.skills[_aim_skill], dir):
			return dir
	return 1 if d.x > 0 else 3


## The one square a skill that faces nowhere is tapped on: the monster's own square for a skill on itself (Gather,
## Wind, Overdrive), the square of the mark for a Marker; (-1, -1) for a skill that is aimed to a side.
func _own_square(card: Dictionary) -> Vector2i:
	if card.kind in [&"gather", &"overdrive", &"wind"]:
		return b.active().pos
	if card.kind == &"marker":
		return b.area(b.active(), card, 0)[0]
	return Vector2i(-1, -1)


func _pick_skill(i: int) -> void:
	if not _my_turn() or i < 0 or i >= b.active().skills.size():
		return
	if _aim_skill == i:
		_cancel_aim()
		return
	_aim_seal = false
	_aim_tamer = -1
	_aim_skill = i
	_aim_dir = 0 if _own_square(b.active().skills[i]).x >= 0 else -1          # it faces nowhere
	_refresh()


func _pick_tamer(i: int) -> void:
	if not _tamer_turn():
		return
	if _aim_tamer == i:
		_cancel_aim()
		return
	_aim_seal = false
	_aim_skill = -1
	_aim_dir = -1
	_aim_tamer = i
	_aim_cells = []
	if b.tamer().skills[i].kind == &"rally":           # it has one target: the monster whose turn it is
		_aim_cells = [b.active().pos]
	_refresh()


func _pick_seal() -> void:
	if not _my_turn() or _aim_seal:
		_cancel_aim()
		return
	_aim_skill = -1
	_aim_dir = -1
	_aim_tamer = -1
	_aim_cells = []
	_aim_seal = true
	_refresh()


## Every square a tamer skill needs is chosen.
func _tamer_ready() -> bool:
	return _aim_tamer >= 0 and _aim_cells.size() == (2 if b.tamer().skills[_aim_tamer].kind in [&"nudge", &"trade"] else 1)


func _cancel_aim() -> void:
	_aim_seal = false
	_aim_skill = -1
	_aim_dir = -1
	_aim_tamer = -1
	_aim_cells = []
	_refresh()


func _confirm_aim() -> void:
	if _aim_seal:
		if _my_turn() and not _aim_cells.is_empty():
			var at := _aim_cells[0]
			_aim_seal = false
			_aim_cells = []
			if b.lay_seal(at):
				_after()
			else:
				_refresh()
		return
	if _tamer_turn() and _tamer_ready():
		var k := _aim_tamer
		var cells := _aim_cells
		_aim_tamer = -1
		_aim_cells = []
		if b.use_tamer(k, cells[0], cells[1] if cells.size() > 1 else Vector2i(-1, -1)):
			if _quick_open:
				_close_quick()
			_after()
		else:
			_refresh()
		return
	if not _my_turn() or _aim_skill < 0 or _aim_dir < 0:
		return
	var i := _aim_skill
	var dir := _aim_dir
	_aim_skill = -1
	_aim_dir = -1
	if b.use_skill(i, dir):
		_after()
	else:
		_refresh()


func _end_turn() -> void:
	if not _my_turn():
		return
	_aim_seal = false
	_aim_skill = -1
	b.end_turn()
	_after()


# ---------------------------------------------------------------- flow

## After every action: the log, the movements on the board, then the next one to act. Returns the seconds the
## board needs to show what happened.
func _after() -> float:
	for e in b.events:
		if e.text != "":
			var colour := UiTheme.INK
			match e.type:
				"damage", "fall": colour = UiTheme.CINNABAR
				"heal", "ap": colour = UiTheme.JADE
				"round", "over": colour = UiTheme.OCHRE
				"announce", "resolve": colour = UiTheme.SIDE[b.units[e.unit].side]
			_lines.append("[color=#%s]%s[/color]" % [colour.to_html(false), e.text])
	if NxSession.showcase and b.active() != null:      # the show board: AP and Tempo never run out
		b.active().ap = ENDLESS
		b.active().pace = ENDLESS
		b.active().used.clear()
	var seconds: float = _view.play(b.events)
	b.events.clear()
	if _pinned >= 0 and not _look_only.button_pressed and b.serial != _pinned_turn:
		_pinned = -1                            # another turn: the card follows the monster that acts
		_view.inspected = -1
	_shown += 1
	var shown := _shown
	var settle := create_tween()
	settle.tween_interval(seconds + 0.05)
	settle.tween_callback(func() -> void:
		if shown == _shown:                # nothing has played since: every body stands where its monster is
			_view.settle())
	if _lines.size() > 120:
		_lines = _lines.slice(_lines.size() - 120)
	_log.text = "\n".join(_lines)
	_refresh()
	if b.over:
		var end := create_tween()
		end.tween_interval(seconds + 0.4)
		end.tween_callback(_show_end)
	elif not _busy and b.active() != null and not _human[b.active().side]:
		_ai_turn(seconds)
	return seconds


## Quick Hand can be used now: it was not yet, not offered in this turn, and a skill of the tamer could act.
func _quick_ready() -> bool:
	var t: Dictionary = b.tamers[0]
	if NxSession.hotseat or NxSession.auto or not t.passives.has(&"quick") or t.quick_used or _quick_asked == b.serial:
		return false
	b.quick = 0
	var any := false
	for i in t.skills.size():
		any = any or b.can_tamer(i)
	b.quick = -1
	return any


func _close_quick() -> void:
	_quick_open = false
	b.quick = -1
	_aim_tamer = -1
	_aim_cells = []
	quick_closed.emit()


func _ai_turn(wait := 0.0) -> void:
	_busy = true
	_refresh()
	while not b.over and not _human[b.active().side]:
		await get_tree().create_timer(maxf(PACE, wait + 0.15)).timeout
		if not is_inside_tree():
			return
		if _quick_ready():                     # the player may act first; the board may then be another
			_quick_asked = b.serial
			_quick_open = true
			b.quick = 0
			_refresh()
			await quick_closed
			if not is_inside_tree():
				return
			wait = 0.6
			_refresh()
			continue
		var serial := b.serial
		for a in NxAi.plan(b):
			NxAi.act(b, a)
			wait = _after()
			await get_tree().create_timer(maxf(PACE * 0.6, wait + 0.15)).timeout
			if not is_inside_tree():
				return
			if b.over or b.serial != serial:
				break
		wait = 0.0
		if not b.over and b.serial == serial:
			b.end_turn()
			wait = _after()
	_busy = false
	_refresh()


func _show_end() -> void:
	var layer := CenterContainer.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 100                           # above the plates and labels of the board
	add_child(layer)
	var panel := PanelContainer.new()
	layer.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var l := Label.new()
	l.text = "Draw" if b.winner == 2 else ("Side %d wins" % (b.winner + 1) if NxSession.hotseat else ("Victory" if b.winner == 0 else "Defeat"))
	l.text += " · round %d" % b.round_no
	l.add_theme_font_size_override("font_size", 40)
	l.add_theme_color_override("font_color", UiTheme.ACCENT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(l)
	if NxSession.wild != &"":
		if not b.caught.is_empty():
			l.text = "Caught: %s · round %d" % [NxContent.species(b.caught[0]).display_name, b.round_no]
		_button(col, "Back", _leave_wild.bind(b.winner == 0)).custom_minimum_size.x = 320
		return
	_button(col, "Again", func(): get_tree().change_scene_to_file(SELF_SCENE)).custom_minimum_size.x = 320
	if NxSession.auto:
		_button(col, "Another random battle", func():
			NxSession.showcase = false
			NxSession.randomize_all()
			get_tree().change_scene_to_file(SELF_SCENE))
		_button(col, "Menu", func(): PauseMenu.to_main_menu(get_tree()))
	else:
		_button(col, "Change the team", func(): get_tree().change_scene_to_file(SETUP_SCENE))


## Leaves a battle against a wild monster for the scene it was met in; `won`: the player won it.
func _leave_wild(won: bool) -> void:
	NxSession.won = won
	get_tree().paused = false
	get_tree().change_scene_to_file(NxSession.back)


# ---------------------------------------------------------------- display

func _refresh() -> void:
	var u := b.active()
	if u == null and b.placing.is_empty():      # the show board while no Copy stands
		for box: Control in [_queue, _skills, _tamer_box]:
			for c in box.get_children():
				c.queue_free()
		_foe.text = ""
		_hint.text = "No Copy stands: set one."
		_confirm.visible = false
		_cancel.visible = false
		_end.disabled = true
		_view.steps = {}
		_view.aim = {}
	if u == null:                             # before the battle starts: `_set_next` shows what to set
		_show_card()
		_view.refresh()
		return
	var mine := _my_turn()
	# the order of the round
	for c in _queue.get_children():
		c.queue_free()
	for k in b.queue.size():
		var q := b.units[b.queue[k]]
		var l := Label.new()
		var state := "▶ " if k == b.turn and not b.over else "    "
		l.text = "%s%s · T%d · %d HP" % [state, q.name, q.tempo, q.hp]
		if q.boost > 0:
			l.text += "  +%d AP" % q.boost
		if q.held == 1 or q.held == 2:
			l.text += "  held"
		if q.twice:
			l.text += "  ×2 next round"
		if not q.pending.is_empty():
			l.text += "  ⚡ %s" % q.skills[q.pending.skill].name
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.mouse_filter = Control.MOUSE_FILTER_STOP          # the pointer on a line shows that monster
		l.mouse_entered.connect(_look_at.bind(q.pos if q.alive else Vector2i(-1, -1), q.index))
		var col: Color = UiTheme.SIDE[q.side]
		l.add_theme_color_override("font_color", Color(col, 0.35) if not q.alive or k < b.turn else col)
		_queue.add_child(l)
	# the card
	_show_card()
	# skills
	for c in _skills.get_children():
		c.queue_free()
	for i in u.skills.size():
		var card: Dictionary = u.skills[i]
		var x := Button.new()
		x.add_child(_skill_face(card, not mine or not b.can_use(i), i == _aim_skill))
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		x.custom_minimum_size = Vector2(0, 52)
		x.toggle_mode = true
		x.button_pressed = i == _aim_skill
		x.tooltip_text = NxContent.card_text(card)
		x.disabled = not mine or not b.can_use(i)
		x.pressed.connect(_pick_skill.bind(i))
		_skills.add_child(x)
	# the tamer: each skill as often per battle as its card says, in the turn of an own Copy, free of AP
	for c in _tamer_box.get_children():
		c.queue_free()
	var own := u.side if _human[u.side] else 0
	var tamer: Dictionary = b.tamers[own]
	mine = mine or _quick_open
	if _quick_open:
		_tamer_box.add_child(_title("Quick Hand · before %s acts" % u.name))
		_button(_tamer_box, "Let it act", _close_quick)
	if not tamer.skills.is_empty():
		var left_now := b.tamer_actions(own)
		_tamer_box.add_child(_title("Tamer" if left_now > 50 else "Tamer · %d more" % left_now))
		var row := HFlowContainer.new()
		_tamer_box.add_child(row)
		for i in tamer.skills.size():
			var card: Dictionary = tamer.skills[i]
			var x := Button.new()
			x.text = "%s ×%d" % [card.name, b.tamer_left(own, i)]
			x.tooltip_text = NxContent.tamer_card_text(card)
			x.add_theme_font_size_override("font_size", 16)
			x.custom_minimum_size = Vector2(0, 44)
			x.toggle_mode = true
			x.button_pressed = mine and i == _aim_tamer
			x.disabled = not mine or not b.can_tamer(i)
			x.pressed.connect(_pick_tamer.bind(i))
			row.add_child(x)
	if b.wild and own == 0:                     # the Seal: every tamer has it against a wild monster
		var seal := Button.new()
		seal.text = "Seal ×%d" % (b.seal_uses() - b.seals_laid)
		seal.tooltip_text = "Lay it on a square. The wild monster is caught when its Copy falls on it, or its Statue falls while its Copy stands on it."
		seal.add_theme_font_size_override("font_size", 16)
		seal.custom_minimum_size = Vector2(0, 44)
		seal.toggle_mode = true
		seal.button_pressed = _aim_seal
		seal.disabled = not _my_turn() or not b.can_seal()
		seal.pressed.connect(_pick_seal)
		_tamer_box.add_child(seal)
	var other: Dictionary = b.tamers[1 - own]
	var lines: Array[String] = []
	for i in other.skills.size():
		var card: Dictionary = other.skills[i]
		var left := b.tamer_left(1 - own, i)
		var text := "[hint=%s]%s ×%d[/hint]" % [NxContent.tamer_card_text(card).replace("[", "(").replace("]", ")"), card.name, left]
		lines.append("[color=#%s]%s[/color]" % [UiTheme.DIM.to_html(false), text] if left <= 0 else text)
	_foe.text = "[color=#%s]The other tamer[/color]: %s" % [UiTheme.SIDE[1].to_html(false), " · ".join(lines) if not lines.is_empty() else "no skills"]
	_confirm.visible = _aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal
	_confirm.disabled = not ((_aim_skill >= 0 and _aim_dir >= 0) or _tamer_ready() or (_aim_seal and not _aim_cells.is_empty()))
	_cancel.visible = _aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal
	_end.disabled = not _my_turn()
	# the board
	_view.steps = {}
	_view.aim = {}
	if _aim_seal:
		_view.aim = {dirs = [b.seal_targets()] if _aim_cells.is_empty() else [], cells = [] if _aim_cells.is_empty() else b.seal_area(_aim_cells[0]), hits = {}, moves = {}, falls = []}
	if mine and _aim_tamer >= 0:
		var aim := {dirs = [], cells = [], hits = {}, moves = {}, falls = []}
		if _aim_cells.is_empty():
			aim.dirs = [b.tamer_targets(_aim_tamer)]
		else:
			aim.cells = b.tamer_area(_aim_tamer, _aim_cells[0])
			if not _tamer_ready():
				aim.dirs = [b.tamer_second(_aim_tamer, _aim_cells[0]).filter(func(c: Vector2i) -> bool: return b.inside(c))]
			else:
				if _aim_cells.size() > 1 and b.inside(_aim_cells[1]):
					aim.cells.append(_aim_cells[1])
				var p := b.clone()
				p.use_tamer(_aim_tamer, _aim_cells[0], _aim_cells[1] if _aim_cells.size() > 1 else Vector2i(-1, -1))
				_foresee(p, aim)
		_view.aim = aim
	if _my_turn() and _aim_skill < 0 and _aim_tamer < 0 and not _aim_seal:
		for dir in 4:
			if b.can_step(dir):
				_view.steps[u.pos + NxBattle.DIRS[dir]] = {cost = b.step_cost(), tempo = b.step_tempo()}
	if mine and _aim_skill >= 0:
		var card: Dictionary = u.skills[_aim_skill]
		var aim := {dirs = [], cells = [], hits = {}, moves = {}, falls = []}
		var here := _own_square(card)
		for dir in 4:
			aim.dirs.append([here] if here.x >= 0 and dir == 0 else ([] if here.x >= 0 else b.area(u, card, dir)))
		if _aim_dir >= 0:
			aim.cells = [here] if here.x >= 0 else b.area(u, card, _aim_dir)
			_foresee(b.preview(_aim_skill, _aim_dir), aim)
		_view.aim = aim
	if b.over:
		_hint.text = ""
	elif _quick_open and _aim_tamer < 0:
		_hint.text = "Quick Hand: use a tamer skill before %s acts, or let it act." % u.name
	elif not mine:
		_hint.text = "%s acts." % u.name
	elif _aim_seal:
		_hint.text = "Seal: tap a square." if _aim_cells.is_empty() else "Tap again or confirm."
	elif _aim_tamer >= 0:
		if _tamer_ready():
			_hint.text = "Tap again or confirm."
		elif _aim_cells.is_empty():
			_hint.text = "%s: tap one of the marked squares." % b.tamer().skills[_aim_tamer].name
		else:
			_hint.text = "Tap the second square."
	elif _aim_skill < 0:
		_hint.text = "Endless AP and Tempo" if NxSession.showcase else "%d AP · %d Tempo" % [u.ap, u.pace]
	else:
		var picked: Dictionary = u.skills[_aim_skill]
		_hint.text = "%s: %s\n%s" % [picked.name, NxContent.card_text(picked, true), "Tap the side it shall face." if _aim_dir < 0 else ("Tap the marked square or confirm." if _own_square(picked).x >= 0 else "Tap again or confirm.")]
	_view.refresh()


## Fills `aim` with what the copy `p` of the battle shows: damage, falls and where monsters end up.
func _foresee(p: NxBattle, aim: Dictionary) -> void:
	for e in p.events:
		if e.type == "damage":
			aim.hits[e.unit] = aim.hits.get(e.unit, 0) + int(e.amount)
		elif e.type == "fall":
			aim.falls.append(e.unit)
	for k in b.units.size():
		if b.units[k].alive and p.units[k].pos != b.units[k].pos:
			aim.moves[k] = p.units[k].pos


func _card_text(u: NxUnit) -> String:
	var col: String = UiTheme.SIDE[u.side].to_html(false)
	var t := "[font_size=26][color=#%s][b]%s[/b][/color][/font_size]\n" % [col, u.name]
	if u.statue:
		var left := "none is due"
		if u.next_copy > 0:
			left = "the next at the start of round %d" % maxi(u.next_copy, b.round_no + 1)
		return t + "Falls to %s · nothing else hurts it · %s
Copies: %d of %d · %s (the missing ones come after %d rounds)
When it falls its Copies stay and no more come" % ["the next announced attack" if u.hp == 1 else "%d announced attacks" % u.hp, _plinth_text(u.mould),
			b.copies_of(u), u.copies, left, u.copy_rounds] + _statue_traits(u)
	if not b.units.has(u):                    # a monster before its Statue stands
		t += "Its Copies: [b]HP[/b] %d · [b]AP[/b] %d · [b]Tempo[/b] %d\nIts Statue: stands %s · %d of %d Copies at the start · the missing ones come after %d rounds\n" % [NxBattle.copy_hp(u), u.max_ap, u.tempo, "1 announced attack" if u.statue_hits <= 1 else "%d announced attacks" % u.statue_hits, mini(u.copies_start, u.copies), u.copies, u.copy_rounds]
	else:
		if NxSession.showcase:
			t += "A Copy · [b]HP[/b] %d/%d · [b]AP[/b] endless (%d) · [b]Tempo[/b] endless (%d)\n" % [u.hp, u.max_hp, u.max_ap, u.tempo]
		else:
			t += "A Copy · [b]HP[/b] %d/%d · [b]AP[/b] %d/%d · [b]Tempo[/b] %d/%d\n" % [u.hp, u.max_hp, u.ap, u.max_ap, u.pace, u.tempo]
		if u.held == 3:
			t += "Was held: cannot be held in its next turn\n"
		elif u.held > 0:
			t += "[color=#%s]Held: cannot step %s[/color]\n" % [UiTheme.CINNABAR.to_html(false), "in this turn" if u.held == 2 else "in its next turn"]
		if u.guard > 0:
			t += "Guarded until its next turn: takes no damage%s\n" % (" and is not moved" if u.guard == 2 else "")
		if u.still > 0:
			t += "Sits out its next turn\n"
	if not u.pending.is_empty():
		t += "[color=#%s]Announced: %s, facing %s[/color]\n" % [col, u.skills[u.pending.skill].name, NxBattle.DIR_NAMES[u.pending.dir]]
	var name := "[color=#%s][b]%%s[/b][/color]" % UiTheme.ACCENT.to_html(false)      # the names stand out from what they do
	if not u.traits.is_empty():
		t += "\n"
	for id in u.traits:
		t += name % NxContent.TRAITS[id][0] + " · %s\n" % NxContent.TRAITS[id][1]
	if not u.skills.is_empty():
		t += "\n"
	for card in u.skills:
		t += name % card.name + "%s · %s\n" % [" ★" if NxContent.is_signature(u.species, card.id) else "", NxContent.card_text(card, true)]
	return t


## How a Statue of this monster can be moved, as its hover says it.
static func _plinth_text(m: NxUnit) -> String:
	if not m.statue_moves:
		return "is never moved"
	return "its own side can push and pull it %s" % ("as far as the skill moves" if m.statue_strides else "1 square per action")
