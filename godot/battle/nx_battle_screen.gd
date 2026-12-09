extends Control
## The battle of the new draft (docs/battle.md): the board, the order of the round, the card of a monster,
## its skills and a log that names the cause of every point of damage. The player's side is side 1 (blue, bottom).

const SETUP_SCENE := "res://battle/nx_setup.tscn"
const MENU_SCENE := "res://game/menu.tscn"
const SELF_SCENE := "res://battle/nx_battle.tscn"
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
## The tamer skill being aimed, and the squares chosen for it (a Nudge takes two).
var _aim_tamer := -1
var _aim_cells: Array[Vector2i] = []
var _tamer_box: VBoxContainer
var _pay: CheckButton
var _foe: RichTextLabel
var _busy := false
var _human := [true, false]
var _lines: Array[String] = []
## Placement: the battle as it will start, while `b` shows it; the own monster picked up.
var _plan: NxBattle
var _placing := false
var _picked := -1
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


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	_human = [not NxSession.auto, NxSession.hotseat and not NxSession.auto]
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
	var bench: NxUnit = null                  # the fourth monster waits outside
	for k in NxSession.team.size():
		if k < NxSession.team_size:
			mine.append(NxBuild.monster(NxSession.team[k], stage))
		elif k == 3:
			bench = NxBuild.monster(NxSession.team[k], stage)
	var foes: Array[NxUnit] = []
	for i in NxSession.foe_size:                  # the first rises of a monster met in the wild or drawn for a tamer learn skills
		foes.append(NxBuild.monster(NxBuild.random_monster(NxContent.species(ids[rng.randi_range(0, ids.size() - 1)]), rank, rng, NxBuild.SKILLS_FIRST), stage))
	NxBattle.SIZE = NxBattle.board_size(maxi(mine.size(), foes.size()))
	if NxSession.statues and not NxSession.showcase:      # the statue battle: no tamer, no reserve, a board of Blocks
		for m in mine + foes:
			m.copies = NxSession.copies
			m.copies_start = NxSession.copies_start
			m.copy_rounds = NxSession.copy_rounds
			m.statue_hits = NxSession.statue_hits
			m.statue_moves = NxSession.statue_moves
		b = NxBattle.create_statues(mine, foes, rng.randi(), NxSession.copy_hp)
		b.board_look = NxBoard2D.random_look(rng)
		_show_board()
		_set_next()
		return
	var wild := NxSession.wild and not NxSession.hotseat and not NxSession.auto
	# wild monsters are met on their own ground: the board of the first one's Element, with its home advantage
	b = NxBattle.create(mine, foes, rng.randi(), true, NxContent.species(foes[0].species).element if wild else &"", NxSession.home if wild else 0)
	if b.board_element == &"":            # a board without an Element: its look is drawn
		b.board_look = NxBoard2D.random_look(rng)
	if NxSession.showcase and NxBattle.SIZE == 7:
		_lay_showcase()
	b.wild = wild
	b.tamers[0] = NxBuild.tamer(NxSession.tamer_nodes, NxSession.tamer_carried, b.wild, NxSession.tamer_rank)
	if b.tamers[0].passives.has(&"reserve"):
		b.tamers[0].reserve = bench
	if not b.wild:                           # another tamer: as many nodes as the player's, drawn at random
		b.tamers[1] = NxBuild.random_tamer(NxSession.tamer_rank, rng)
	else:
		b.tamers[1].stage = stage             # wild monsters: the fall of their tree follows their own stage
	if b.tamers[0].passives.has(&"place") and not NxSession.hotseat and not NxSession.auto:
		_plan = b                             # Placement: shown on a started copy, begun for real afterwards
		_placing = true
		b = _plan.clone()
	b.start()
	_show_board()
	if _placing:
		_refresh()
	else:
		_after()


## The show board: every ground and everything that stands, in every look, once, row by row from the far side:
## Harm Ground of the eight Elements, a Spring, Seal Ground, the four Currents, the Blocks and the Wardens of the
## eight Elements. The start rows and the squares of the trees stay as they are; little room is left to move.
func _lay_showcase() -> void:
	var elements := NxContent.element_ids()
	b.terrain.fill(NxBattle.PLAIN)
	b.harm_look.clear()
	b.block_look.clear()
	b.under.clear()
	b.units = b.units.filter(func(u: NxUnit) -> bool: return u.side != NxBattle.NEUTRAL)
	var free: Array[Vector2i] = []
	for y in range(1, NxBattle.SIZE - 1):
		for x in NxBattle.SIZE:
			if b.unit_at(Vector2i(x, y)) == null:
				free.append(Vector2i(x, y))
	for e in elements:
		var at: Vector2i = free.pop_front()
		b.terrain[b._at(at)] = NxBattle.HARM
		b.harm_look[b._at(at)] = e
	b.terrain[b._at(free.pop_front())] = NxBattle.SPRING
	b.terrain[b._at(free.pop_front())] = NxBattle.SEAL
	b.seal_until = 99
	for d in 4:
		b.terrain[b._at(free.pop_front())] = NxBattle.CURRENT_N + d
	for e in elements:
		var at: Vector2i = free.pop_front()
		b.terrain[b._at(at)] = NxBattle.BLOCK
		b.block_look[b._at(at)] = e
	for e in elements:
		b._warden(free.pop_front())
		b.units[-1].look = e


func _show_board() -> void:
	if _view != null:
		_view.queue_free()
	_view = NxBoard2D.new()
	_view.side_room = _side_room()
	add_child(_view)
	move_child(_view, 0)
	_view.build(b)
	_view.cell_tapped.connect(_on_cell)
	_view.cell_hovered.connect(_on_hover)


func _side_room() -> Vector2:
	return Vector2(_room.x if _left_open else 0.0, _room.y)


## Placement: a tap on an own monster picks it up, a tap on a free square of the two back rows sets it down.
func _place_tap(c: Vector2i) -> void:
	var t := b.unit_at(c)
	if t != null and t.side == 0:
		_picked = t.index
	elif _picked >= 0 and t == null and c.y >= NxBattle.SIZE - 2 and b.ground(c) != NxBattle.BLOCK:
		b.units[_picked].pos = c
		_plan.units[_picked].pos = c
		_picked = -1
		_view.settle()
	_look_at(c)
	_refresh()


## A statue battle before it starts: what the AI has to set it sets, what a player has to set waits for a tap on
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


func _begin_battle() -> void:
	_placing = false
	b = _plan
	b.start()
	_show_board()
	_after()


func _call_reserve() -> void:
	if _my_turn() and b.use_reserve():
		_aim_skill = -1
		_aim_tamer = -1
		_after()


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
	back.text = "Leave"
	back.pressed.connect(func(): get_tree().change_scene_to_file(MENU_SCENE if NxSession.auto else SETUP_SCENE))
	left.add_child(back)
	var painted := CheckButton.new()
	painted.text = "Painted figures"
	painted.button_pressed = NxSession.painted
	painted.toggled.connect(func(on: bool) -> void:
		NxSession.painted = on
		_show_board()
		_refresh())
	left.add_child(painted)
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
	_pay = CheckButton.new()
	_pay.text = "Save Tempo"
	_pay.tooltip_text = "Off: a step takes 1 Tempo while the monster has any, then 1 AP. On: every step takes 1 AP and the Tempo stays. The choice holds until you change it."
	_pay.toggled.connect(func(on: bool):
		if _my_turn():
			b.steps_with_ap[b.active().side] = on
			_refresh())
	right.add_child(_pay)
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


## What a skill button shows: a small tag of its kind (announced in red, else what it does), its name and its AP.
func _skill_face(card: Dictionary, faded: bool, picked := false) -> Control:
	var tags := NxContent.skill_tags(card)
	var announced: bool = tags.when == "ANNOUNCED"
	var what: String = "ANN" if announced else {"DAMAGE": "DMG", "TERRAIN": "LAND", "SUMMON": "CALL"}.get(tags.what[-1] if not tags.what.is_empty() else "SELF", tags.what[-1] if not tags.what.is_empty() else "SELF")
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
	text.text = preload("res://battle/nx_overview.gd").statue_rules() if b.statues else preload("res://battle/nx_overview.gd").pages()[0][1]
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
	if event.is_action_pressed(&"battle_cancel") and (_aim_skill >= 0 or _aim_tamer >= 0):
		_cancel_aim()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"battle_confirm") and ((_aim_skill >= 0 and _aim_dir >= 0) or _tamer_ready()):
		_confirm_aim()
		get_viewport().set_input_as_handled()


func _my_turn() -> bool:
	return not b.over and not _busy and not _placing and b.active() != null and _human[b.active().side]


## The player's tamer may act: in an own turn, or before an enemy's with Quick Hand.
func _tamer_turn() -> bool:
	return _my_turn() or _quick_open


# ---------------------------------------------------------------- input

func _on_cell(c: Vector2i) -> void:
	if _placing:
		_place_tap(c)
		return
	if not b.placing.is_empty():
		if b.place(c):
			_set_next()
		return
	if _look_only.button_pressed or (not _my_turn() and not (_quick_open and _aim_tamer >= 0)):
		_inspect(c)
		return
	var u := b.active()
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
	if shown == null:                         # a statue battle before it starts: what to do, and whose Statue is set
		var t := "[font_size=26][color=#%s]Set your Statues[/color][/font_size]\n" % UiTheme.OCHRE.to_html(false)
		t += "The battle starts when all Statues stand. [b]Tap one of the marked squares[/b] to set the Statue named below; its Copies come beside it. The slowest monster sets first, and the other side sets its own in between.\n\n"
		if not b.placing.is_empty():
			var p: Dictionary = b.placing[0]
			t += "[b]Statue %d of %d[/b]\n" % [b.units.size() + 1, b.units.size() + b.placing.size()]
			t += _card_text(p.mould)
		_card.text = t + _square_text(_look)
		return
	_card.text = _card_text(shown) + _square_text(_look)


## What lies on a square: its terrain, the auras over it and the announced attacks that will take it.
func _square_text(c: Vector2i) -> String:
	if c.x < 0:
		return ""
	var lines: Array[String] = []
	match b.ground(c):
		NxBattle.BLOCK: lines.append("[b]Block[/b] · blocks steps and pushes · a push moves it 1 square")
		NxBattle.HARM: lines.append("[b]Harm Ground[/b] · 1 damage on entering")
		NxBattle.SPRING: lines.append("[b]Spring[/b] · heals 1 HP at the start of a turn")
		NxBattle.CURRENT_N, NxBattle.CURRENT_E, NxBattle.CURRENT_S, NxBattle.CURRENT_W:
			pass
		NxBattle.SEAL: lines.append("[b]Seal Ground[/b] · to the end of round %d · a wild monster that falls here is caught" % b.seal_until)
	match b.ground(c):
		NxBattle.CURRENT_N, NxBattle.CURRENT_E, NxBattle.CURRENT_S, NxBattle.CURRENT_W:
			lines.append("[b]Current[/b] · carries 1 square %s, on entering and at the start of a turn" % NxBattle.DIR_NAMES[b.ground(c) - NxBattle.CURRENT_N])
	if b.edge_round() > 0 and b.on_edge(c):
		lines.append("[color=#%s][b]The edge[/b] · falls at the start of round %d[/color]" % [UiTheme.CINNABAR.to_html(false), b.edge_round()])
	for u in b.units:
		if not u.alive:
			continue
		var col: String = UiTheme.SIDE[u.side].to_html(false)
		if u.marker == c:
			lines.append("[color=#%s][b]Marker[/b] of %s[/color]" % [col, u.name])
		if b.in_aura(u, c):
			var aura: Array = NxContent.AURAS[u.aura]
			lines.append("[color=#%s][b]%s[/b] of %s[/color]" % [col, aura[0], u.name])
		if not u.pending.is_empty() and c in b.pending_area(u):
			var card: Dictionary = u.skills[u.pending.skill]
			var what := "%d damage" % b.skill_damage(u, card) if int(card.damage) > 0 else "no damage"
			if b.statues and int(card.damage) > 0:
				what = "hits" if b.copy_hp == &"" else "%d damage to Copies, a hit to a Statue" % b.skill_damage(u, card)
			elif b.statues:
				what = "no hit"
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


func _pick_skill(i: int) -> void:
	if not _my_turn():
		return
	if _aim_skill == i:
		_cancel_aim()
		return
	_aim_tamer = -1
	_aim_skill = i
	_aim_dir = 0 if b.active().skills[i].kind == &"marker" else -1          # a marker faces nowhere
	_refresh()


func _pick_tamer(i: int) -> void:
	if not _tamer_turn():
		return
	if _aim_tamer == i:
		_cancel_aim()
		return
	_aim_skill = -1
	_aim_dir = -1
	_aim_tamer = i
	_aim_cells = []
	if b.tamer().skills[i].kind == &"rally":           # it has one target: the monster whose turn it is
		_aim_cells = [b.active().pos]
	_refresh()


## Every square a tamer skill needs is chosen.
func _tamer_ready() -> bool:
	return _aim_tamer >= 0 and _aim_cells.size() == (2 if b.tamer().skills[_aim_tamer].kind in [&"nudge", &"trade"] else 1)


func _cancel_aim() -> void:
	_aim_skill = -1
	_aim_dir = -1
	_aim_tamer = -1
	_aim_cells = []
	_refresh()


func _confirm_aim() -> void:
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
	elif not _busy and not _human[b.active().side]:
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
	add_child(layer)
	var panel := PanelContainer.new()
	layer.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var l := Label.new()
	l.text = "Draw" if b.winner == 2 else ("Side %d wins" % (b.winner + 1) if NxSession.hotseat else ("Victory" if b.winner == 0 else "Defeat"))
	l.text += " · round %d" % b.round_no
	if not b.caught.is_empty():
		l.text += "\nCaught: " + ", ".join(b.caught.map(func(k: int) -> String: return b.units[k].name))
	l.add_theme_font_size_override("font_size", 40)
	l.add_theme_color_override("font_color", UiTheme.ACCENT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(l)
	_button(col, "Again", func(): get_tree().change_scene_to_file(SELF_SCENE)).custom_minimum_size.x = 320
	if NxSession.auto:
		_button(col, "Another random battle", func():
			NxSession.showcase = false
			NxSession.randomize_all()
			get_tree().change_scene_to_file(SELF_SCENE))
		_button(col, "Menu", func(): get_tree().change_scene_to_file(MENU_SCENE))
	else:
		_button(col, "Change the team", func(): get_tree().change_scene_to_file(SETUP_SCENE))


# ---------------------------------------------------------------- display

func _refresh() -> void:
	var u := b.active()
	if u == null:                             # a statue battle before it starts: `_set_next` shows what to set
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
		if b.statues and b.copy_hp == &"":
			l.text = "%s%s · T%d" % [state, q.name, q.tempo]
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
	# the tamer: each skill as often per battle as its card says, in the turn of an own monster, free of AP
	for c in _tamer_box.get_children():
		c.queue_free()
	var own := u.side if _human[u.side] else 0
	var tamer: Dictionary = b.tamers[own]
	mine = mine or _quick_open
	if _placing:
		_tamer_box.add_child(_title("Placement"))
		_button(_tamer_box, "Begin the battle", _begin_battle)
	elif _quick_open:
		_tamer_box.add_child(_title("Quick Hand · before %s acts" % u.name))
		_button(_tamer_box, "Let it act", _close_quick)
	if tamer.reserve != null and not tamer.swapped and not _placing:
		var call := _button(_tamer_box, "Call the reserve: %s" % (tamer.reserve as NxUnit).name, _call_reserve)
		call.tooltip_text = NxContent.TAMER_PASSIVES[&"reserve"][1]
		call.disabled = not _my_turn() or not b.can_reserve()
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
	var other: Dictionary = b.tamers[1 - own]
	var lines: Array[String] = []
	for i in other.skills.size():
		var card: Dictionary = other.skills[i]
		var left := b.tamer_left(1 - own, i)
		var text := "[hint=%s]%s ×%d[/hint]" % [NxContent.tamer_card_text(card).replace("[", "(").replace("]", ")"), card.name, left]
		lines.append("[color=#%s]%s[/color]" % [UiTheme.DIM.to_html(false), text] if left <= 0 else text)
	_foe.text = "" if b.wild else "[color=#%s]The other tamer[/color]: %s" % [UiTheme.SIDE[1].to_html(false), " · ".join(lines) if not lines.is_empty() else "no skills"]
	if b.wild:
		_foe.text = "[color=#%s]Wild monsters[/color]" % UiTheme.SIDE[1].to_html(false)
	if b.statues:
		_foe.text = "[color=#%s]Statue battle (test)[/color]: only announced attacks hit · the last Statue to fall loses" % UiTheme.ACCENT.to_html(false)
	_confirm.visible = _aim_skill >= 0 or _aim_tamer >= 0
	_confirm.disabled = not ((_aim_skill >= 0 and _aim_dir >= 0) or _tamer_ready())
	_cancel.visible = _aim_skill >= 0 or _aim_tamer >= 0
	_end.disabled = not _my_turn()
	_pay.disabled = not _my_turn()
	_pay.set_pressed_no_signal(b.steps_with_ap[own])
	# the board
	_view.steps = {}
	_view.aim = {}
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
	if _my_turn() and _aim_skill < 0 and _aim_tamer < 0:
		for dir in 4:
			if b.can_step(dir):
				_view.steps[u.pos + NxBattle.DIRS[dir]] = {cost = b.step_cost(), tempo = b.step_tempo(), harm = b.step_harm(dir)}
	if mine and _aim_skill >= 0:
		var card: Dictionary = u.skills[_aim_skill]
		var aim := {dirs = [], cells = [], hits = {}, moves = {}, falls = []}
		for dir in 4:
			aim.dirs.append(b.area(u, card, dir))
		if _aim_dir >= 0:
			aim.cells = b.area(u, card, _aim_dir)
			_foresee(b.preview(_aim_skill, _aim_dir), aim)
		_view.aim = aim
	if b.over:
		_hint.text = ""
	elif _placing:
		_hint.text = "Tap one of your monsters, then a free square of your two back rows."
	elif _quick_open and _aim_tamer < 0:
		_hint.text = "Quick Hand: use a tamer skill before %s acts, or let it act." % u.name
	elif not mine:
		_hint.text = "%s acts." % u.name
	elif _aim_tamer >= 0:
		if _tamer_ready():
			_hint.text = "Tap again or confirm."
		elif _aim_cells.is_empty():
			_hint.text = "%s: tap one of the marked squares." % b.tamer().skills[_aim_tamer].name
		else:
			_hint.text = "Tap the square beside it where the monster shall go."
	elif _aim_skill < 0:
		_hint.text = "%d AP · %d Tempo" % [u.ap, u.pace]
	else:
		var picked: Dictionary = u.skills[_aim_skill]
		_hint.text = "%s: %s\n%s" % [picked.name, NxContent.card_text(picked, true), "Tap the side it shall face." if _aim_dir < 0 else "Tap again or confirm."]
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
	if u.tree:
		var aura_line := ""
		if u.aura != &"":
			aura_line = "\n[color=#%s][b]%s[/b][/color] · %s" % [UiTheme.ACCENT.to_html(false), NxContent.AURAS[u.aura][0], NxContent.AURAS[u.aura][1].trim_suffix(".")]
		return t + "Falls to %s · nothing else hurts it\nIts fall: %d damage to every monster of its side · back after %d rounds%s" % ["the next announced attack" if u.hp == 1 else "%d announced attacks" % u.hp, b.tree_harm(u.side), NxBattle.TREE_ROUNDS, aura_line]
	if u.statue:
		var left := "none is due"
		if u.next_copy > 0:
			left = "the next at the start of round %d" % maxi(u.next_copy, b.round_no + 1)
		return t + "Falls to %s · nothing else hurts it · %s
Copies: %d of %d · %s (a missing one comes after %d rounds)
When it falls its Copies stay and no more come" % ["the next announced attack" if u.hp == 1 else "%d announced attacks" % u.hp, "can be pushed and pulled" if u.statue_moves else "cannot be moved", b.copies_of(u), u.copies, left, u.copy_rounds]
	var aura: Array = NxContent.AURAS.get(u.aura, ["", "", ""])
	if b.statues and not u.sprite:
		t += "A Copy · %s · [b]AP[/b] %d/%d · [b]Tempo[/b] %d/%d\n" % ["falls to one announced attack" if b.copy_hp == &"" else "[b]HP[/b] %d/%d" % [u.hp, u.max_hp], u.ap, u.max_ap, u.pace, u.tempo]
		if u.held == 3:
			t += "Was held: cannot be held in its next turn\n"
		elif u.held > 0:
			t += "[color=#%s]Held: cannot step %s[/color]\n" % [UiTheme.CINNABAR.to_html(false), "in this turn" if u.held == 2 else "in its next turn"]
	elif u.side == NxBattle.NEUTRAL:
		t += "[b]HP[/b] %d/%d · no side · no turn\n" % [u.hp, u.max_hp]
	elif u.sprite:
		t += "[b]HP[/b] %d/%d · of %s · no turn\nFades at the start of round %d (%s)\n" % [u.hp, u.max_hp, b.units[u.owner].name, u.fades, "1 round left" if b.rounds_left(u) == 1 else "%d rounds left" % b.rounds_left(u)]
	else:
		t += "[b]HP[/b] %d/%d · [b]AP[/b] %d/%d · [b]Tempo[/b] %d/%d\n" % [u.hp, u.max_hp, u.ap, u.max_ap, u.pace, u.tempo]
		if u.held == 3:
			t += "Was held: cannot be held in its next turn\n"
		elif u.held > 0:
			t += "[color=#%s]Held: cannot step %s[/color]\n" % [UiTheme.CINNABAR.to_html(false), "in this turn" if u.held == 2 else "in its next turn"]
	if not u.pending.is_empty():
		t += "[color=#%s]Announced: %s, facing %s[/color]\n" % [col, u.skills[u.pending.skill].name, NxBattle.DIR_NAMES[u.pending.dir]]
	var reach := ("8 squares" if u.aura_wide else "") + (", " if u.aura_wide and u.aura_strong else "") + ("stronger" if u.aura_strong else "")
	var name := "[color=#%s][b]%%s[/b][/color]" % UiTheme.ACCENT.to_html(false)      # the names stand out from what they do
	if u.aura != &"":
		t += "\n" + name % aura[0] + "%s · %s\n" % [" (%s)" % reach if reach != "" else "", aura[1].trim_suffix(".") + ((" · stronger: " + aura[2].trim_suffix(".")) if u.aura_strong else "")]
	for id in u.traits:
		t += name % NxContent.TRAITS[id][0] + " · %s\n" % NxContent.TRAITS[id][1]
	if not u.skills.is_empty():
		t += "\n"
	for card in u.skills:
		t += name % card.name + "%s · %s\n" % [" ★" if NxContent.is_signature(u.species, card.id) else "", NxContent.card_text(card, true)]
	return t
