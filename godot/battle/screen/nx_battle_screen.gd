extends Control
## The battle of the new draft (docs/battle/battle.md): the board, the order of the round, the card of a monster,
## its skills and a log that names the cause of every point of damage. The player's side is side 1 (blue, bottom).

const PACE := 0.55

## What the battle was told (`BattleSetup.next`).
var _setup: BattleSetup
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
## The square chosen besides, for a skill that takes one (`NxBattle.picks`), and whether the direction is settled, so that
## a tap now chooses that square.
var _aim_at := NxBattle.NOWHERE
var _aim_fixed := false
## The ways of a Move that may begin elsewhere than at its Copy: {end, start, dir, path} each, one for an end; empty: it is aimed by its side.
var _ways: Array[Dictionary] = []
## The Seal is being aimed (against a wild monster); it takes `_aim_cells` like a tamer skill.
var _aim_seal := false
## The tamer skill being aimed, and the squares chosen for it (a Nudge takes two).
var _aim_tamer := -1
var _aim_cells: Array[Vector2i] = []
var _tamer_box: VBoxContainer
var _foe: RichTextLabel
var _busy := false
## Plans the turns of the AI beside the game; it is dropped with the screen.
var _thinker := NxThinker.new()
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
## The show board: what a tap sets (`_bench_items`), of which monster (`BattleSetup.bench`) and for which side.
var _bench: OptionButton
var _bench_species: OptionButton
var _bench_side: OptionButton
## Each [text, what, ...]: &"play", &"copy", &"statue", &"ground" with its terrain and the look of a Block, &"clear".
var _bench_items: Array = []
## AP and Movement of a Copy on the show board, filled up after every action.
const ENDLESS := 99


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	_pause = PauseMenu.new()
	_pause.busy = func() -> bool: return _aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal
	add_child(_pause)
	_setup = BattleSetup.next if BattleSetup.next != null else BattleSetup.example()
	_human = _setup.human.duplicate()
	for way in _setup.ways:
		if way.pause:
			_pause.add_entry(way.text, _leave.bind(way))
	_build_ui()
	_new_battle()


func _exit_tree() -> void:
	_thinker.drop()


func _new_battle() -> void:
	var mine: Array[NxUnit] = _setup.teams[0]
	var foes: Array[NxUnit] = _setup.teams[1]
	NxBattle.SIZE = 7 if _setup.showcase else NxBattle.board_size(maxi(mine.size(), foes.size()))
	b = NxBattle.create(mine, foes, randi())
	b.board_look = NxBoard2D.LOOK_DEFAULT          # the region of a battle is not known yet
	if _setup.showcase:
		b.endless = true
		b.edge_falls = false
		_lay_showcase()
	b.tamers.assign(_setup.tamers)
	b.wild = _setup.wild
	_show_board()
	_set_next()


## The show board: the Block of every region and the four Flows, row by row from the far side. No
## monster stands on it: the tools of the left panel set Copies, Statues, Blocks and Flows and clear squares
## (`_bench_tap`), nothing ends the battle, and a Copy has endless AP and Movement.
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
	_view.aim = {dirs = [b.place_squares()], cells = [], moves = {}}
	_hint.text = "%sSet %s: tap a marked square." % ["Side %d: " % (p.side + 1) if _human[1] else "", what]
	_end.disabled = true
	_confirm.visible = false
	_cancel.visible = false
	_hint.add_theme_color_override("font_color", UiTheme.WARN)
	_show_card()
	_view.refresh()


func _build_ui() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE          # taps beside the panels reach the board
	var narrow := get_viewport_rect().size.x < 1500          # a phone: the board keeps the room
	_room = Vector2(280 if narrow else 410, 390 if narrow else 540)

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
	if _setup.showcase:
		_build_bench(left)
	left.add_child(_title("Order of the round"))
	_queue = VBoxContainer.new()
	_queue.add_theme_constant_override("separation", 2)
	left.add_child(_queue)
	_foe = RichTextLabel.new()
	_foe.bbcode_enabled = true
	_foe.fit_content = true
	_foe.add_theme_font_size_override("normal_font_size", 19)
	_foe.add_theme_font_size_override("bold_font_size", 19)
	left.add_child(_foe)
	left.add_child(HSeparator.new())
	left.add_child(_title("What happened"))
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.add_theme_font_size_override("normal_font_size", 19)
	left.add_child(_log)

	# beside the left panel: put it away for more of the board, and look at squares without acting
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	tools.position = Vector2(_room.x + 14, 14)
	add_child(tools)
	var fold := Button.new()
	fold.text = "◀ Info"
	fold.custom_minimum_size = Vector2(110, 58)
	fold.pressed.connect(func() -> void:
		left_panel.visible = not left_panel.visible
		fold.text = "◀ Info" if left_panel.visible else "Info ▶"
		tools.position.x = (_room.x if left_panel.visible else 0.0) + 14
		_left_open = left_panel.visible
		_view.side_room = _side_room())
	tools.add_child(fold)
	var help := Button.new()
	help.text = "Rules"
	help.custom_minimum_size = Vector2(110, 58)
	help.tooltip_text = "Every rule of the battle in short points."
	help.pressed.connect(_show_rules)
	tools.add_child(help)
	_look_only = Button.new()
	_look_only.text = "Look"
	_look_only.toggle_mode = true
	_look_only.custom_minimum_size = Vector2(110, 58)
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
	_card.add_theme_font_size_override("normal_font_size", 20)
	_card.add_theme_font_size_override("bold_font_size", 20)
	right.add_child(_card)
	right.add_child(HSeparator.new())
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
	for one: Array in _setup.bench:
		_bench_species.add_item(one[0])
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
			var m: NxUnit = _setup.bench[_bench_species.selected][1].call()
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


## What a skill button shows: its signs (`SkillSigns`; the one of an announced attack is red), its name and its AP.
func _skill_face(card: Dictionary, cost: int, faded: bool, picked := false, left := -1, shut := "") -> Control:
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	row.modulate.a = 0.45 if faded else 1.0
	row.add_child(SkillSigns.row(card.get("category", []), 24, UiTheme.LACQUER if picked else UiTheme.ACCENT, UiTheme.CINNABAR if picked else UiTheme.WARN))
	var name := Label.new()
	name.text = BattleTerms.skill_name(card)
	name.clip_text = true
	if name.text.length() > 9:               # a long name still fits half the panel
		name.add_theme_font_size_override("font_size", 17)
	if picked:                                # the button is bronze through: its name in lacquer
		name.add_theme_color_override("font_color", UiTheme.LACQUER)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if shut == "":
		row.add_child(name)
	else:                                     # why the card cannot be used stands under its name
		var both := VBoxContainer.new()
		both.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		both.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		both.add_theme_constant_override("separation", -4)
		both.add_child(name)
		var why := Label.new()
		why.text = shut
		why.clip_text = true
		why.add_theme_font_size_override("font_size", 15)
		why.self_modulate.a = 2.0             # the card is faded, its reason is not
		why.add_theme_color_override("font_color", UiTheme.WARN)
		both.add_child(why)
		row.add_child(both)
	var price := Label.new()
	price.text = "%d AP" % cost + ("" if left < 0 else " ×%d" % left)
	price.add_theme_font_size_override("font_size", 17)
	price.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if picked:
		price.add_theme_color_override("font_color", UiTheme.LACQUER)
	row.add_child(price)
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
	var section := OptionButton.new()
	for part: Array in BattleHelp.rules():
		section.add_item(part[0])
	section.add_item("All rules")
	bar.add_child(section)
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
	text.add_theme_font_size_override("normal_font_size", 21)
	text.add_theme_font_size_override("bold_font_size", 21)
	var page := VBoxContainer.new()               # the text, and the signs on the board drawn as the board draws them
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	page.add_child(text)
	var signs := BattleHelp.signs_grid()
	page.add_child(signs)
	var show := func(index: int) -> void:
		text.text = BattleHelp.rules_text(index, true)
		signs.visible = BattleHelp.shows_signs(index)
		scroll.scroll_vertical = 0
	show.call(0)
	section.item_selected.connect(func(index: int) -> void: show.call(-1 if index == section.item_count - 1 else index))


func _button(parent: Control, text: String, action: Callable) -> Button:
	var x := Button.new()
	x.text = text
	x.custom_minimum_size = Vector2(0, 60)
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.pressed.connect(action)
	parent.add_child(x)
	return x


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"battle_cancel") and (_aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal):
		_cancel_aim()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"battle_confirm") and (_skill_ready() or _tamer_ready() or (_aim_seal and not _aim_cells.is_empty())):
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
	if _setup.showcase and _bench.selected > 0 and not _busy and not _look_only.button_pressed:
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
	if _aim_skill >= 0 and not _ways.is_empty():
		var way := _way_to(c)
		if way.is_empty():
			_cancel_aim()
		elif _aim_dir == way.dir and _aim_at == way.start:
			_confirm_aim()
		else:
			_take_way(way)
		return
	if _aim_skill >= 0 and _aim_fixed:
		if c == _aim_at and _skill_ready():
			_confirm_aim()
		elif c in _choices():
			_aim_at = c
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
	for dir in 4:
		if c == b.step_square(dir) and b.stander_at(c) == null:
			if b.step(dir):
				_after()
			return
	_inspect(c)


## The pointer rests on a square: the panel tells what stands and lies there; while a skill is aimed, the skill
## turns to that side.
func _on_hover(c: Vector2i) -> void:
	if _aim_skill >= 0 and not _ways.is_empty() and _my_turn():
		var way := _way_to(c)
		if not way.is_empty() and not (_aim_dir == way.dir and _aim_at == way.start):
			_look = c
			_take_way(way)
			return
	elif _aim_skill >= 0 and _aim_fixed and _my_turn():
		if c in _choices() and c != _aim_at:
			_aim_at = c
			_look = c
			_refresh()
			return
	elif _aim_tamer < 0 and _aim_skill >= 0 and _my_turn() and c.x >= 0:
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
	if shown == null and _setup.showcase:           # the show board while no Copy stands
		_card.text = "[font_size=30][color=#%s]Show board[/color][/font_size]\nChoose on the left what a tap on a square sets: a [b]Copy[/b] or a [b]Statue[/b] of the chosen monster for the chosen side, a [b]Block[/b] of a region, a [b]Flow[/b], Plain ground, or nothing (the square is cleared).\n\nA Copy has endless AP and Movement and may use a skill again and again. Both sides are played here, nothing ends the battle, and a Statue calls no Copies.%s" % [UiTheme.ACCENT.to_html(false), _square_text(_look)]
		return
	if shown == null:                         # a statue battle before it starts: what to do, and whose Statue is set
		var t := "[font_size=30][color=#%s]Set your Statues[/color][/font_size]\n" % UiTheme.ACCENT.to_html(false)
		t += "The battle starts when all Statues stand. [b]Tap one of the marked squares[/b] to set the Statue named below; its Copy comes on the same square. The slowest monster sets first, and the other side sets its own in between.\n\n"
		if not b.placing.is_empty():
			var p: Dictionary = b.placing[0]
			t += "[b]Statue %d of %d[/b]\n" % [b.units.size() + 1, b.units.size() + b.placing.size()]
			t += _card_text(p.mould)
		_card.text = t.strip_edges() + _square_text(_look)
		return
	_card.text = _card_text(shown).strip_edges() + _picked_text() + _square_text(_look)


## What the Statue of a monster does by its traits, and where its next Copy comes first.
func _statue_traits(st: NxUnit) -> String:
	var t := ""
	for id in CardLines.free_traits(st.mould):
		if String(BattleTerms.TRAITS[id][1]).begins_with("its Statue: "):
			t += "\n[b]%s[/b] · %s" % [BattleTerms.TRAITS[id][0], CardLines.trait_text(id).trim_prefix("its Statue: ")]
	return t


## The shape of the skill that is picked: its name and its small picture.
func _picked_text() -> String:
	var u := b.active()
	if _aim_skill < 0 or u == null or _aim_skill >= u.skills.size():
		return ""
	var card: Dictionary = u.skills[_aim_skill]
	if not BattleTerms.SHAPE_TITLES.has(card.shape) or card.kind in BattleTerms.NO_SHAPE:
		return ""
	return "\n%s\n[b]%s · %s[/b]\n%s" % [UiTheme.parting(), BattleTerms.skill_name(card), BattleTerms.SHAPE_TITLES[card.shape], BattleHelp.shape_picture(card.shape)]


## What lies on a square: its terrain and the announced attacks that will take it.
func _square_text(c: Vector2i) -> String:
	if c.x < 0:
		return ""
	var lines: Array[String] = []
	var ghost := b.statue_at(c)
	if ghost != null:
		lines.append("[color=#%s][b]%s[/b][/color] · Power %d/%d%s · a ghost: a Copy may stand here, nothing is laid here, a skill strikes both" % [UiTheme.SIDE_TEXT[ghost.side].to_html(false), ghost.name, ghost.hp, ghost.max_hp, " · [b]! Exposed[/b]" if b.round_no > 0 and b.exposed(ghost) else ""])
	match b.ground(c):
		NxBattle.BLOCK: lines.append("[b]Block[/b] · blocks steps and pushes · push or pull 1 square if free")
		NxBattle.FLOW_N, NxBattle.FLOW_E, NxBattle.FLOW_S, NxBattle.FLOW_W:
			lines.append("[b]Flow[/b] · carries 1 square %s, on entering and at the start of a turn; the next Flow carries on, each once" % NxBattle.DIR_NAMES[b.ground(c) - NxBattle.FLOW_N])
	if b.edge_round() > 0 and b.on_edge(c):
		lines.append("[color=#%s][b]The edge[/b] · falls at the start of round %d[/color]" % [UiTheme.WARN.to_html(false), b.edge_round()])
	for u in b.units:
		if not u.alive:
			continue
		var col: String = UiTheme.SIDE_TEXT[u.side].to_html(false)
		if not u.pending.is_empty() and c in b.pending_area(u):
			var card := b.pending_card(u)
			var what := "%d dmg to a Copy, %d Power from a Statue" % [b.skill_damage(u, card), maxi(b.HIT_POWER, int(card.hits))] if int(card.damage) > 0 else "no damage"
			if int(card.push) != 0:
				what += ", %s %d" % ["pushes" if int(card.push) > 0 else "pulls", absi(int(card.push))]
			lines.append("[color=#%s][b]%s[/b] of %s[/color] · %s · acts %s" % [col, card.name, u.name, what, _when(u)])
		elif c in b.pending_light(u):
			lines.append("[color=#%s][b]%s[/b] of %s[/color] · light mark: 1 dmg to a Copy" % [col, b.pending_card(u).name, u.name])
	for bolt in b.bolts:
		if c in bolt.cells:
			lines.append("[b]%s[/b] · %d damage to Copies at the start of %s’s next turn" % [bolt.name, bolt.damage, b.units[bolt.unit].name])
	if lines.is_empty():
		return ""
	return "\n%s\n[color=#%s]This square[/color]\n%s" % [UiTheme.parting(), UiTheme.ACCENT.to_html(false), "\n".join(lines)]


## When the attack that waits acts.
func _when(u: NxUnit) -> String:
	return "in its next turn" if b.turns_left(u) == 1 else "in %d turns of it" % b.turns_left(u)


## The direction a tapped square stands for: the side of the monster it lies on; on a diagonal, the direction
## whose squares hold it.
func _dir_for(c: Vector2i) -> int:
	var u := b.active()
	var here := _own_square(u.skills[_aim_skill])
	if here.x >= 0:
		return 0 if c == here else -1
	var card: Dictionary = u.skills[_aim_skill]
	if NxMarks.has(card, "rooted") > 0:          # its squares lie round its Statue or another own Copy
		for dir in 4:
			if NxMarks.source(b, u, card, dir) >= 0 and c in b.area(u, card, dir):
				return dir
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


## The one square a skill that faces nowhere is tapped on: the monster's own square for a skill on itself; (-1, -1) for a skill that is aimed to a side.
func _own_square(card: Dictionary) -> Vector2i:
	if card.kind in BattleTerms.SELF_KINDS:
		return b.active().pos
	return Vector2i(-1, -1)


## The squares the picked skill takes one of, once its direction is known; empty: it asks for none.
func _choices() -> Array[Vector2i]:
	return [] as Array[Vector2i] if _aim_skill < 0 or _aim_dir < 0 else b.picks(b.active(), b.active().skills[_aim_skill])


## Every square a Move or a Swap can end on, if it may go elsewhere than ahead, each with one way there: from its Copy if that reaches it.
func _find_ways(i: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var u := b.active()
	var card: Dictionary = u.skills[i]
	if not NxMarks.places(card) or b.picks(u, card).is_empty():
		return out
	var st: NxUnit = b.units[u.copy_of] if u.copy_of >= 0 else null
	for start in b.picks(u, card):
		var goes: bool = start == u.pos or card.kind == &"move" and st != null and start == st.pos
		for dir in 4 if goes else 1:                # elsewhere it only comes to stand
			var p := b.preview(i, dir, start)
			var end := p.units[u.index].pos
			if not p.units[u.index].alive or end == u.pos or out.any(func(w: Dictionary) -> bool: return w.end == end):
				continue
			var path: Array[Vector2i] = []
			var step := (end - start).sign()
			if start != end and (step.x == 0 or step.y == 0):
				var at := start + step
				while at != end:
					path.append(at)
					at += step
			out.append({end = end, start = start, dir = dir, path = path})
	return out


## The way that ends on `c`, or the only one that goes over it; {}: none.
func _way_to(c: Vector2i) -> Dictionary:
	for w in _ways:
		if w.end == c:
			return w
	var over := _ways.filter(func(w: Dictionary) -> bool: return c in w.path)
	return over[0] if over.size() == 1 else {}


func _take_way(way: Dictionary) -> void:
	_aim_dir = way.dir
	_aim_at = way.start
	_aim_fixed = true
	_refresh()


## Everything the picked skill asks for is chosen.
func _skill_ready() -> bool:
	return _aim_skill >= 0 and _aim_dir >= 0 and (_choices().is_empty() or not _aim_fixed or _aim_at in _choices())


func _pick_skill(i: int) -> void:
	if not _my_turn() or i < 0 or i >= b.active().skills.size():
		return
	if _aim_skill == i:
		_cancel_aim()
		return
	_aim_seal = false
	_aim_tamer = -1
	_aim_skill = i
	_aim_fixed = false
	_aim_at = NxBattle.NOWHERE
	_aim_dir = 0 if _own_square(b.active().skills[i]).x >= 0 else -1          # it faces nowhere
	_ways = _find_ways(i)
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
	if not _my_turn() or not _skill_ready():
		return
	if not _aim_fixed and _choices().size() > 1:      # the direction is settled: now the square
		_aim_fixed = true
		_aim_at = NxBattle.NOWHERE
		_refresh()
		return
	var i := _aim_skill
	var dir := _aim_dir
	var at := _aim_at
	_aim_skill = -1
	_aim_dir = -1
	if b.use_skill(i, dir, at):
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
			var colour := UiTheme.TEXT
			match e.type:
				"damage", "fall": colour = UiTheme.WARN
				"heal", "ap": colour = UiTheme.GOOD
				"round", "over": colour = UiTheme.ACCENT
				"announce", "resolve": colour = UiTheme.SIDE_TEXT[b.units[e.unit].side]
			if e.type == "round" and e.text.begins_with("Round ") and not _lines.is_empty():
				_lines.append(UiTheme.parting())
			_lines.append("[color=#%s]%s[/color]" % [colour.to_html(false), e.text])
	if _setup.showcase and b.active() != null:      # the show board: AP and Movement never run out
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
	if _human[1] or not _human[0] or not t.passives.has(&"quick") or t.quick_used or _quick_asked == b.serial:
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
		var ask := _quick_ready()
		if not ask:                            # it thinks while the board still shows what happened
			_thinker.start(b, GameSettings.difficulty)
		await get_tree().create_timer(maxf(PACE, wait + 0.15), false).timeout
		if not is_inside_tree():
			return
		if ask:                                # the player may act first; the board may then be another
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
		if _thinker.thinking():
			_hint.text = "%s is thinking…" % b.active().name
		while _thinker.thinking() or get_tree().paused:
			await get_tree().process_frame
			if not is_inside_tree():
				return
		var serial := b.serial
		var plan: Variant = _thinker.take(b)
		if plan == null:                       # the battle has changed meanwhile
			continue
		for a: Dictionary in plan:
			NxAi.act(b, a)
			wait = _after()
			await get_tree().create_timer(maxf(PACE * 0.6, wait + 0.15), false).timeout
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
	l.text = "Draw" if b.winner == 2 else ("Side %d wins" % (b.winner + 1) if _human[1] else ("Victory" if b.winner == 0 else "Defeat"))
	l.text += " · round %d" % b.round_no
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_font_override("font", UiTheme.title_font())
	l.add_theme_color_override("font_color", UiTheme.ACCENT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(l)
	if not b.caught.is_empty():
		l.text = "Caught: %s · round %d" % [b.units.filter(func(u: NxUnit) -> bool: return u.statue and u.species == b.caught[0])[0].mould.name, b.round_no]
	for way in _setup.ways:
		if way.end:
			_button(col, way.text, _leave.bind(way)).custom_minimum_size.x = 320


## Takes one of the ways out: whoever sent the battle hears how it stands and says what follows.
func _leave(way: Dictionary) -> void:
	get_tree().paused = false
	way.act.call(get_tree(), {winner = b.winner if b.over else -1, rounds = b.round_no, caught = b.caught.duplicate()})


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
		l.text = "%s%s · Speed %d · %d HP" % [state, q.name, b.speed_of(q), q.hp]
		if q.boost > 0:
			l.text += "  +%d AP" % q.boost
		if q.held == 1 or q.held == 2:
			l.text += "  held"
		if not q.pending.is_empty():
			l.text += "  ⚡%s %s" % ["" if b.turns_left(q) == 1 else str(b.turns_left(q)), q.skills[q.pending.skill].name]
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.mouse_filter = Control.MOUSE_FILTER_STOP          # the pointer on a line shows that monster
		l.mouse_entered.connect(_look_at.bind(q.pos if q.alive else Vector2i(-1, -1), q.index))
		l.mouse_entered.connect(_view.focus_attack.bind(q.pos if q.alive else NxBattle.NOWHERE))
		l.mouse_exited.connect(_view.focus_attack.bind(NxBattle.NOWHERE))
		var col: Color = UiTheme.SIDE_TEXT[q.side]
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
		x.add_child(_skill_face(card, card.cost, not mine or not b.can_use(i), i == _aim_skill, b.uses_left(u, card), NxMarks.price_why(b, u, card)))
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		x.custom_minimum_size = Vector2(0, 60)
		x.toggle_mode = true
		x.button_pressed = i == _aim_skill
		x.tooltip_text = BattleTerms.skill_name(card) + " · " + BattleTerms.card_text(card)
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
		var row := GridContainer.new()
		row.columns = 2
		row.add_theme_constant_override("h_separation", 6)
		row.add_theme_constant_override("v_separation", 6)
		_tamer_box.add_child(row)
		for i in tamer.skills.size():
			var card: Dictionary = tamer.skills[i]
			var x := Button.new()
			x.text = "%s ×%d" % [card.name, b.tamer_left(own, i)]
			x.tooltip_text = BattleTerms.tamer_card_text(card) + ("\nFrom round %d on." % b.tamer_from if b.tamer_early() else "")
			x.add_theme_font_size_override("font_size", 19)
			x.custom_minimum_size = Vector2(0, 50)
			x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			x.clip_text = true
			x.toggle_mode = true
			x.button_pressed = mine and i == _aim_tamer
			x.disabled = not mine or not b.can_tamer(i)
			x.pressed.connect(_pick_tamer.bind(i))
			row.add_child(x)
	if b.wild and own == 0:                     # the Seal: every tamer has it against a wild monster
		var seal := Button.new()
		seal.text = "Seal ×%d" % (b.seal_uses() - b.seals_laid)
		seal.tooltip_text = "Lay it on a square. The wild monster is caught when its Copy falls on it, or its Statue falls while its Copy stands on it."
		seal.add_theme_font_size_override("font_size", 19)
		seal.custom_minimum_size = Vector2(0, 50)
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
		var text := "[hint=%s]%s ×%d[/hint]" % [BattleTerms.tamer_card_text(card).replace("[", "(").replace("]", ")"), card.name, left]
		lines.append("[color=#%s]%s[/color]" % [UiTheme.DIM.to_html(false), text] if left <= 0 else text)
	_foe.text = "[color=#%s]The other tamer[/color]: %s" % [UiTheme.SIDE_TEXT[1].to_html(false), " · ".join(lines) if not lines.is_empty() else "no skills"]
	_confirm.visible = _aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal
	_confirm.disabled = not (_skill_ready() or _tamer_ready() or (_aim_seal and not _aim_cells.is_empty()))
	_cancel.visible = _aim_skill >= 0 or _aim_tamer >= 0 or _aim_seal
	_end.disabled = not _my_turn()
	# the board
	_view.steps = {}
	_view.aim = {}
	if _aim_seal:
		_view.aim = {dirs = [b.seal_targets()] if _aim_cells.is_empty() else [], cells = [] if _aim_cells.is_empty() else b.seal_area(_aim_cells[0]), moves = {}}
	if mine and _aim_tamer >= 0:
		var aim := {dirs = [], cells = [], moves = {}}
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
				_view.steps[b.step_square(dir)] = {cost = b.step_cost(), movement = b.step_movement(), drift = b.step_drift(dir)}
	if mine and _aim_skill >= 0:
		var card: Dictionary = u.skills[_aim_skill]
		var aim := {dirs = [], cells = [], moves = {}}
		var here := _own_square(card)
		for dir in 4:
			aim.dirs.append([here] if here.x >= 0 and dir == 0 else ([] if here.x >= 0 else b.area(u, card, dir)))
		if not _ways.is_empty():
			aim.dirs = []
			aim.ends = _ways.map(func(w: Dictionary) -> Vector2i: return w.end)
			aim.ways = []
			for w in _ways:
				var taken: bool = _aim_dir == w.dir and _aim_at == w.start
				aim.ways.append([u.pos, w.start, w.end, taken])
				if taken:
					aim.cells = w.path + [w.end]
					_foresee(b.preview(_aim_skill, _aim_dir, _aim_at), aim)
		elif _aim_dir >= 0:
			if card.kind == &"surge":
				card = card.merged(b.settled(u, card))
			aim.cells = [here] if here.x >= 0 else b.area(u, card, _aim_dir)
			aim.light = b.light_area(u, card, _aim_dir)
			aim.announces = b.announce_reach(u, card, _aim_dir)      # what it does on announcing, as signs in the squares
			if _aim_fixed:
				aim.dirs = [_choices()]
			_foresee(b.preview(_aim_skill, _aim_dir, _aim_at), aim)
		if card.kind == &"move" and _ways.is_empty():      # a Flow it ends on carries it on
			aim.drifts = []
			for dir in [_aim_dir] if _aim_dir >= 0 else range(4):
				var way := b.area(u, card, dir)
				if not way.is_empty():
					aim.drifts.append([way[-1]] + b.drift(u, way[-1]))
		if card.kind != &"move":      # it goes out from its Statue or another own Copy
			aim.ways = []
			for dir in [_aim_dir] if _aim_dir >= 0 else range(4):
				var from := NxMarks.source(b, u, card, dir)
				if from >= 0:
					aim.ways.append([u.pos, b.units[from].pos, b.units[from].pos + NxBattle.DIRS[dir], _aim_dir >= 0])
		_view.aim = aim
	var warned := false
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
		if b.tamer().skills[_aim_tamer].kind == &"bolt":
			var linked := b.bolt_owner(b.tamer_side())
			if linked != null:
				_hint.text += " Fires at the start of %s’s next turn." % linked.name
	elif _aim_skill < 0:
		_hint.text = "Endless AP and Movement" if _setup.showcase else "%d AP · %d Movement" % [u.ap, u.pace]
	else:
		var picked: Dictionary = u.skills[_aim_skill]
		_hint.text = "%s  %s\n%s" % [BattleTerms.skill_name(picked), CardLines.text(picked), ("Tap the square it shall end on." if not _ways.is_empty() else "Tap the side it shall face.") if _aim_dir < 0 else "Tap one of the marked squares." if _aim_fixed and _aim_at.x < 0 else ("Tap the marked square or confirm." if _own_square(picked).x >= 0 else "Tap again or confirm.")]
		if picked.kind == &"surge" and _aim_dir >= 0:
			_hint.text += " Preview assumes no response."
		if _aim_dir >= 0 and NxAi.idle(b, _aim_skill, _aim_dir):
			_hint.text = "⚠ %s\n%s" % ["Hits nobody: its AP would be lost." if not _aim_meets(u, picked) else "Changes nothing: its AP would be lost.", _hint.text]
			warned = true
	_hint.add_theme_color_override("font_color", UiTheme.WARN if warned else UiTheme.DIM)
	_view.refresh()


## Whether anyone but `u` stands in the squares of the aimed skill.
func _aim_meets(u: NxUnit, card: Dictionary) -> bool:
	return b.area(u, card, _aim_dir).any(func(c: Vector2i) -> bool: return b.units_at(c).any(func(t: NxUnit) -> bool: return t != u))


## Fills `aim` with what the copy `p` of the battle shows: damage, falls and where monsters end up.
func _foresee(p: NxBattle, aim: Dictionary) -> void:
	aim.outcomes = {}
	for k in b.units.size():
		var before := b.units[k]
		var after := p.units[k]
		if not before.alive:
			continue
		if after.alive and after.pos != before.pos:
			aim.moves[k] = after.pos
		var mark := BattleTerms.aim_outcome(before, after)
		if not mark.is_empty():
			aim.outcomes[k] = mark


func _card_text(u: NxUnit) -> String:
	var col: String = UiTheme.SIDE_TEXT[u.side].to_html(false)
	var t := "[font_size=30][color=#%s][b]%s[/b][/color][/font_size]\n" % [col, u.name]
	if u.rank != "":
		t += "[color=#%s]%s[/color]\n" % [UiTheme.ACCENT.to_html(false), u.rank]
	if u.statue:
		var count := b.copies_of(u)
		t += "[b]Power %d/%d[/b] · Copies %d/%d\n" % [u.hp, u.max_hp, count, u.copies]
		if b.round_no > 0:
			t += "[b]! Exposed[/b] · ▲ Strike −%d Power\n" % NxBattle.EXPOSED_POWER if b.exposed(u) else "[b]Protected by living Copies[/b] · ▲ Strike cannot take Power directly\n"
		if u.next_copy > 0:
			t += "Next call: start of round %d if space permits.\n" % maxi(u.next_copy, b.round_no + 1)
		t += "Announced hit: Power loss on card. Fallen Copy: −%d Power (except Split offspring). At zero, all its Copies vanish.\n" % NxBattle.FALL_POWER
		return t + _plinth_text(u) + "\n" + CardLines.masteries_text(u.mould, UiTheme.GOOD).strip_edges() + _statue_traits(u)
	if not b.units.has(u):                    # a monster before its Statue stands
		t += "Its Copies: [b]HP[/b] %d · [b]AP[/b] %d · [b]Movement[/b] %d · [b]Speed[/b] %d\nIts Statue: [b]Power[/b] %d · %d %s · a missing one comes after %d rounds\n" % [u.max_hp, u.max_ap, u.movement, u.speed, u.power, u.copies, "Copy" if u.copies == 1 else "Copies", u.copy_rounds]
	else:
		if _setup.showcase:
			t += "A Copy · [b]HP[/b] %d/%d · [b]AP[/b] endless (%d) · [b]Movement[/b] endless (%d) · [b]Speed[/b] %d\n" % [u.hp, u.max_hp, u.max_ap, u.movement, u.speed]
		else:
			t += "A Copy · [b]HP[/b] %d/%d · [b]AP[/b] %d/%d · [b]Movement[/b] %d/%d · [b]Speed[/b] %d\n" % [u.hp, u.max_hp, u.ap, u.max_ap, u.pace, u.movement, b.speed_of(u)]
		if u.held == 3:
			t += "Was held: cannot be held in its next turn\n"
		elif u.held > 0:
			t += SkillSigns.state_picture(&"held") + " [color=#%s]Held: cannot step %s[/color]\n" % [UiTheme.WARN.to_html(false), "in this turn" if u.held == 2 else "in its next turn"]
		if u.guard > 0:
			t += "Guarded until its next turn: takes no damage%s\n" % (" and is not moved" if u.guard == 2 else "")
		if u.still > 0:
			t += "Sits out its next turn\n"
		if u.haste_next != 0:
			t += "%+d Speed in the next round\n" % u.haste_next
		if u.ward:
			t += SkillSigns.state_picture(&"cover") + " Cover: the next skill that strikes it deals nothing\n"
		if u.brace:
			t += "Takes 1 less damage until its next turn\n"
		if b.unrooted(u):
			t += "Takes no damage now, so it can be moved all the same\n"
		elif u.fast:
			t += SkillSigns.state_picture(&"rooted") + " Rooted: nothing moves it until its next turn\n"
		if u.via >= 0:
			t += "Its next skill goes out from %s\n" % b.units[u.via].name
		if u.sprout:
			t += "Came of a Split: it does not split again\n"
		if u.bristling > 0:
			t += SkillSigns.state_picture(&"thorns") + " Thorns: an enemy that comes beside it takes %d damage, until its next turn\n" % u.bristling
		if u.stoked > 0:
			t += "Its next attack: %d larger\n" % u.stoked
		if u.grown > 0:
			t += "What grows by being used is %d larger\n" % u.grown
		if u.boost != 0:
			t += "%+d AP in its next turn\n" % u.boost
	if not u.pending.is_empty():
		t += "[color=#%s]Announced: %s, facing %s · acts %s%s[/color]\n" % [col, u.skills[u.pending.skill].name, NxBattle.DIR_NAMES[u.pending.dir], _when(u), " · stays on its squares" if u.pending.has("at") else ""]
	var name := "[color=#%s][b]%%s[/b][/color]" % UiTheme.ACCENT.to_html(false)      # the names stand out from what they do
	var free := CardLines.free_traits(u)
	if not u.masteries.is_empty() or not free.is_empty() or not u.announces.is_empty():
		t += "\n"
	t += CardLines.masteries_text(u, UiTheme.GOOD)
	if not u.announces.is_empty():
		t += name % "Its attacks" + " · %s\n" % BattleTerms.announce_text(u.announces, true, true)
	for id in free:
		t += name % BattleTerms.TRAITS[id][0] + " · %s\n" % CardLines.trait_text(id)
	if not u.skills.is_empty():
		t += "\n"
	for card in u.skills:
		t += name % BattleTerms.skill_name(card) + "  " + SkillSigns.card_text(card) + "\n"
	return t


## How a Statue of this monster can be moved, as its hover says it.
func _plinth_text(st: NxUnit) -> String:
	var by: Array[String] = []
	for word: Array in [[&"statuepush", "pushes"], [&"statuepull", "pulls"]]:
		for o in b.units:
			if o.alive and not o.statue and o.side == st.side and o.traits.has(word[0]):
				by.append("the %s of %s" % [word[1], o.name])
	return "Immune to pushes, pulls and Flows." if by.is_empty() else "Only %s move it, 1 square per action." % " and ".join(by)
