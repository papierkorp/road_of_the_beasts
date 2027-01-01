extends Control
## The Skill Kit (`SkillKit`): on the left a basic skill and the marks that go on it, out of the pool of everybody, of the Kins, the Elements and
## single monsters; on the right the finished card with its text, its squares and who can have it. It reads the data of the game, changes and
## keeps nothing.

const LEFT := 1180.0
const PLATE_HEIGHT := 300.0
const HIT := UiTheme.WARN
const EXTRA := UiTheme.ACCENT

var state := {}
var _rows: VBoxContainer
var _name: Label
var _signs: HBoxContainer
var _text: RichTextLabel
var _whole: Label
var _plate: Control
var _legend: HFlowContainer
var _sources: Label
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.ground_rect())
	add_child(PauseMenu.new())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var page := _box(margin, 12)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	page.add_child(bar)
	_button(bar, "Back", func() -> void: PauseMenu.to_main_menu(get_tree()))
	bar.add_child(UiTheme.title("Skill Kit"))
	var note := UiTheme.label("The cards of the game to try out: nothing here is kept. %d marks at most; a number behind one is its Speed." % NxBasics.MAX_MARKS, 20, UiTheme.DIM)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(note)
	_button(bar, "Draw a random card", func() -> void: show_state(SkillKit.random(_rng)))
	_button(bar, "Start over", func() -> void: show_state(state.merged({marks = []}, true)))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(columns)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = LEFT
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	_rows = _box(scroll, 6)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_make_card(columns)
	_rng.randomize()
	show_state(SkillKit.turn(SkillKit.start(), &"kin_beast", NxBasics.marks_of(&"kin_beast")[0].name))


## Escape goes back to the main menu, as in the other menus.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		PauseMenu.to_main_menu(get_tree())


func show_state(s: Dictionary) -> void:
	state = SkillKit.fit(s)
	_fill_rows()
	var c := SkillKit.card(state)
	_name.text = BattleTerms.skill_name(c)
	for old in _signs.get_children():
		_signs.remove_child(old)
		old.queue_free()
	_signs.add_child(SkillSigns.row(c.category, 30))
	_text.text = SkillSigns.card_text(c)
	_whole.text = BattleTerms.card_text(c)
	var who := SkillKit.who(state).map(func(id: StringName) -> String: return NxContent.species(id).display_name)
	_sources.text = "No monster has it bare." if state.marks.is_empty() else "No monster: these pools do not meet in one." if who.is_empty() else "%d monsters: %s" % [who.size(), ", ".join(who)] if who.size() > 1 else who[0]
	_fill_legend(c)
	_plate.queue_redraw()


# --- what can be chosen ----------------------------------------------------------------------------------------------

func _fill_rows() -> void:
	for old in _rows.get_children():
		_rows.remove_child(old)
		old.queue_free()                                   # one of them may be the button that was just pressed
	var row := _row("Skill")
	for b: StringName in NxBasics.all_basics():
		_tile(row, _base_name(b), state.base == b, "", CardLines.text(NxContent.card(b)), func() -> void: show_state(SkillKit.on_basic(state, b)))
	row = _row("Pools")
	_filter(row, "Kins", NxContent.kin_ids(), state.kin, func(id: StringName) -> void: show_state(state.merged({kin = id}, true)))
	_filter(row, "Elements", NxContent.element_ids(), state.elem, func(id: StringName) -> void: show_state(state.merged({elem = id}, true)))
	_filter(row, "monsters", SkillKit.owners(), state.species, func(id: StringName) -> void: show_state(SkillKit.of_monster(state, id)))
	for pool in SkillKit.offers(state):
		row = _row("Everybody" if pool.pool == NxBasics.GENERAL else NxBasics.pool_name(pool.pool), SkillSigns.source_color(pool.pool))
		for its: Dictionary in pool.marks:
			_tile(row, its.name + ("" if its.speed == 0 else "  %+d" % its.speed), its.on, its.why, its.text, func() -> void: show_state(SkillKit.turn(state, pool.pool, its.name)))


## A basic skill that differs by pool says what it lays or gives.
static func _base_name(b: StringName) -> String:
	var title := NxContent.skill(b).display_name
	return title if NxBasics.basic_of(b) == b else "%s %s" % [title, {&"root": "unmoved", &"hp": "HP"}.get(StringName(String(b).get_slice("_", 1)), String(b).get_slice("_", 1).capitalize())]


## A list of pools: all, none or one.
func _filter(row: Control, what: String, ids: Array, chosen: StringName, action: Callable) -> void:
	var all: Array = [SkillKit.ALL, SkillKit.NONE] + ids
	_list(row, ["All " + what, "No " + what] + ids.map(func(id: StringName) -> String: return NxBasics.pool_name(id)), all.find(chosen), func(k: int) -> void: action.call(all[k]))


# --- the card --------------------------------------------------------------------------------------------------------

func _make_card(columns: Control) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(panel)
	var col := _box(panel, 10)
	_name = UiTheme.title("", 32)
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var head := HBoxContainer.new()
	head.add_child(_name)
	_signs = HBoxContainer.new()
	head.add_child(_signs)
	col.add_child(head)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.fit_content = true
	_text.add_theme_font_size_override("normal_font_size", 23)
	_text.custom_minimum_size.y = 190
	col.add_child(_text)
	_plate = Control.new()
	_plate.custom_minimum_size = Vector2(0, PLATE_HEIGHT)
	_plate.draw.connect(_draw_plate)
	col.add_child(_plate)
	_legend = HFlowContainer.new()
	_legend.alignment = FlowContainer.ALIGNMENT_CENTER
	_legend.add_theme_constant_override("h_separation", 18)
	col.add_child(_legend)
	col.add_child(HSeparator.new())
	col.add_child(UiTheme.label("In full", 20, UiTheme.ACCENT))
	_whole = UiTheme.label("", 19, UiTheme.DIM, true)
	col.add_child(_whole)
	col.add_child(UiTheme.label("Who can have it", 20, UiTheme.ACCENT))
	_sources = UiTheme.label("", 19, UiTheme.DIM, true)
	col.add_child(_sources)


## The squares of the card, its Copy facing up.
func _draw_plate() -> void:
	var c := SkillKit.card(state)
	var hit := SkillKit.squares(c)
	var more := SkillKit.further(c)
	var low := Vector2i(-1, -2)
	var high := Vector2i(2, 2)
	for o: Vector2i in hit + more:
		low = low.min(o)
		high = high.max(o)
	var wide := maxi(absi(low.y), high.y)
	var count := Vector2i(wide * 2 + 1, high.x - low.x + 1)
	var cell := minf(64.0, minf(_plate.size.x / count.x, _plate.size.y / count.y))
	var start := (_plate.size - Vector2(count) * cell) / 2.0
	for x in range(low.x, high.x + 1):
		for y in range(-wide, wide + 1):
			var o := Vector2i(x, y)
			var r := Rect2(start + Vector2(y + wide, high.x - x) * cell, Vector2(cell, cell)).grow(-2.0)
			_plate.draw_rect(r, UiTheme.LACQUER.lerp(UiTheme.TEXT, 0.12))
			if hit.has(o):
				_plate.draw_rect(r, HIT if c.kind != &"move" else UiTheme.JADE_DEEP)
			elif more.has(o):
				_plate.draw_rect(r, Color(EXTRA, 0.35))
				_plate.draw_rect(r.grow(-2.0), EXTRA, false, 3.0)
			if o == Vector2i.ZERO:
				var at := r.get_center()
				_plate.draw_circle(at, cell * 0.36, UiTheme.TEXT, true, -1.0, true)
				_plate.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -cell * 0.28), at + Vector2(cell * 0.2, cell * 0.1), at + Vector2(-cell * 0.2, cell * 0.1)]), UiTheme.JADE_DEEP)


func _fill_legend(c: Dictionary) -> void:
	for old in _legend.get_children():
		_legend.remove_child(old)
		old.queue_free()
	_mark(UiTheme.TEXT, "its Copy, facing up")
	if SkillKit.squares(c).is_empty():
		_legend.add_child(UiTheme.label("no squares", 19, UiTheme.DIM))
		return
	_mark(UiTheme.JADE_DEEP if c.kind == &"move" else HIT, "its way" if c.kind in [&"move", &"dash", &"flight"] else "its squares")
	if not SkillKit.further(c).is_empty():
		_mark(EXTRA, "as far as it runs")


func _mark(color: Color, text: String) -> void:
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 6)
	var dot := ColorRect.new()
	dot.color = color
	dot.custom_minimum_size = Vector2(18, 18)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pair.add_child(dot)
	pair.add_child(UiTheme.label(text, 19, UiTheme.DIM))
	_legend.add_child(pair)


# --- small things ----------------------------------------------------------------------------------------------------

func _row(title: String, color := UiTheme.ACCENT) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 6)
	_rows.add_child(row)
	var l := UiTheme.label(title, 21, color)
	l.custom_minimum_size = Vector2(150, 42)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	return row


## `why` shuts it; the pointer on it says what it does and why it is shut.
func _tile(parent: Control, text: String, chosen: bool, why: String, what: String, action: Callable) -> Button:
	var b := _button(parent, text, action)
	b.toggle_mode = true
	b.set_pressed_no_signal(chosen)
	b.disabled = why != ""
	b.tooltip_text = _upper(what) + ("" if why == "" else "\n(%s)" % why)
	return b


func _list(parent: Control, texts: Array, chosen: int, action: Callable) -> void:
	var o := OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	o.custom_minimum_size = Vector2(0, 42)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.clip_text = true
	o.fit_to_longest_item = false
	_slim(o)
	parent.add_child(o)
	for text: String in texts:
		o.add_item(text)
	o.select(chosen)
	o.get_popup().max_size = Vector2i(1100, 900)
	o.item_selected.connect(action)


func _box(parent: Node, gap: int) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	parent.add_child(b)
	return b


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 42)
	_slim(b)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


## Less air inside a tile than the look gives it, so that all pools stand on one screen.
func _slim(b: Button) -> void:
	for state_name: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var s: StyleBox = theme.get_stylebox(state_name, "Button").duplicate()
		s.set_content_margin_all(5.0)
		s.content_margin_left = 10.0
		s.content_margin_right = 10.0
		b.add_theme_stylebox_override(state_name, s)


func _upper(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)
