extends Control
## The array puzzle to try (a prototype, task T93; rules in `array_rules.gd`): choose a pattern, `inner_place` plants
## the next flag and, on the first one, closes the circle; `inner_remove` takes the last step back. The best quality of
## each pattern is kept until the game is closed; nothing costs. A talisman pattern once closed makes further lots by
## a button.

const PLATE := 620.0
const QI := Color(1.0, 0.82, 0.3)

## The fewest flags each pattern was made with, by name.
static var _best := {}
## The talismans made, until the game is closed.
static var _talismans := 0

var _pattern := 0
var _flags: Array[Vector2i] = []
var _closed := false
var _plate: Control
var _list: VBoxContainer
var _state: Label
var _result: Label
var _again: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.ground_rect())
	add_child(PauseMenu.new())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 32)
	margin.add_child(columns)

	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(430, 0)
	_list.add_theme_constant_override("separation", 6)
	columns.add_child(_list)

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 14)
	columns.add_child(middle)
	_text(middle, "Plant flags: the qi runs straight from each to the next. Close the circle through every eye.\nLines never cross; nothing runs through a stone; no flag on an eye. Fewer flags, higher quality.\n%s plants a flag (on the first one: closes), %s takes a step back." % [
			UiTheme.key_text(&"inner_place"), UiTheme.key_text(&"inner_remove")])
	_plate = Control.new()
	_plate.custom_minimum_size = Vector2(PLATE, PLATE)
	_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_plate.draw.connect(_draw_plate)
	_plate.gui_input.connect(_plate_input)
	_plate.mouse_exited.connect(_plate.queue_redraw)
	middle.add_child(_plate)
	_state = _text(middle, "")
	_result = _text(middle, "")
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_child(actions)
	_again = _button(actions, "", _make_again)
	_button(actions, "Clear", _clear)
	_button(actions, "Main menu", func() -> void: PauseMenu.to_main_menu(get_tree()))
	_choose(0)


func _text(parent: Control, text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _choose(i: int) -> void:
	_pattern = i
	_clear()
	_list_patterns()


func _list_patterns() -> void:
	for c in _list.get_children():
		c.queue_free()
	_text(_list, "Array patterns")
	for i in ArrayRules.PATTERNS.size():
		var p: Dictionary = ArrayRules.PATTERNS[i]
		var made: String = "not made yet" if not _best.has(p.name) else "%s (%d flags)" % [
				ArrayRules.quality(p, _best[p.name]), _best[p.name]]
		var b := _button(_list, "%s\n%s" % [p.name, made], _choose.bind(i))
		b.custom_minimum_size = Vector2(0, 76)
		b.tooltip_text = p.effect
		b.toggle_mode = true
		b.button_pressed = i == _pattern


func _clear() -> void:
	_flags.clear()
	_closed = false
	_result.text = ""
	_refresh()


func _refresh() -> void:
	var p: Dictionary = ArrayRules.PATTERNS[_pattern]
	var eyes: int = (p.eyes as Array).size()
	_state.text = "%s: %s · %d flags · %d of %d eyes lit" % [p.name, p.effect, _flags.size(),
			eyes - ArrayRules.dark_eyes(p, _flags, _closed).size(), eyes]
	_again.visible = p.has("talisman") and _best.has(p.name)
	if _again.visible:
		_again.text = "Make a lot without the puzzle (+%d, you have %d)" % [ArrayRules.lot(p, _best[p.name]), _talismans]
	_plate.queue_redraw()


func _make_again() -> void:
	var p: Dictionary = ArrayRules.PATTERNS[_pattern]
	_talismans += ArrayRules.lot(p, _best[p.name])
	_refresh()


func _close() -> void:
	var p: Dictionary = ArrayRules.PATTERNS[_pattern]
	_closed = true
	var dark := ArrayRules.dark_eyes(p, _flags, true).size()
	if dark > 0:
		_result.text = "The circle is closed, but %d %s dark." % [dark, "eye stays" if dark == 1 else "eyes stay"]
	else:
		var quality := ArrayRules.quality(p, _flags.size())
		_result.text = "The array wakes: %s, %s with %d flags.%s" % [p.name, quality, _flags.size(),
				"" if _flags.size() <= int(p.least) else "\nA master closes it with fewer."]
		_best[p.name] = mini(_best.get(p.name, 99), _flags.size())
		if p.has("talisman"):
			var made := ArrayRules.lot(p, _flags.size())
			_talismans += made
			_result.text += "\n%d talisman%s made." % [made, "" if made == 1 else "s"]
		_list_patterns()
	_refresh()


## Pixels between two points of the plate.
func _step() -> float:
	return PLATE / int(ArrayRules.PATTERNS[_pattern].size)


func _at(point: Vector2i) -> Vector2:
	return (Vector2(point) + Vector2(0.5, 0.5)) * _step()


func _hovered() -> Vector2i:
	return Vector2i((_plate.get_local_mouse_position() / _step()).floor())


func _plate_input(event: InputEvent) -> void:
	var p: Dictionary = ArrayRules.PATTERNS[_pattern]
	if event is InputEventMouseMotion:
		_plate.queue_redraw()
	elif event.is_action_pressed(&"inner_place") and not _closed:
		var at := _hovered()
		if not _flags.is_empty() and at == _flags[0]:
			if ArrayRules.can_close(p, _flags):
				_close()
		elif ArrayRules.can_plant(p, _flags, at):
			_flags.append(at)
			_refresh()
	elif event.is_action_pressed(&"inner_remove") and not _flags.is_empty():
		if _closed:
			_closed = false
		else:
			_flags.pop_back()
		_result.text = ""
		_refresh()


func _draw_plate() -> void:
	var p: Dictionary = ArrayRules.PATTERNS[_pattern]
	var step := _step()
	var size: int = p.size
	_plate.draw_rect(Rect2(Vector2.ZERO, Vector2(PLATE, PLATE)), UiTheme.PAPER_SHADE)
	_plate.draw_rect(Rect2(Vector2.ZERO, Vector2(PLATE, PLATE)), UiTheme.INK_SOFT, false, 3.0)
	for y in size:
		for x in size:
			_plate.draw_circle(_at(Vector2i(x, y)), 5.0, UiTheme.INK_SOFT)

	for i in _flags.size() - (0 if _closed else 1):
		_qi(_at(_flags[i]), _at(_flags[(i + 1) % _flags.size()]), 1.0)
	var hover := _hovered()
	if not _closed and not _flags.is_empty() and hover != _flags.back():
		var allowed := ArrayRules.can_close(p, _flags) if hover == _flags[0] else ArrayRules.can_plant(p, _flags, hover)
		if allowed:
			_qi(_at(_flags.back()), _at(hover), 0.45)
		elif Rect2i(0, 0, size, size).has_point(hover):
			_plate.draw_dashed_line(_at(_flags.back()), _at(hover), UiTheme.CINNABAR, 3.0, 12.0)

	for s: Vector2i in p.stones:
		_plate.draw_circle(_at(s), step * 0.27, UiTheme.INK)
		_plate.draw_circle(_at(s) - Vector2(1, 2) * step * 0.025, step * 0.22, Color(0.45, 0.43, 0.40))
	var dark := ArrayRules.dark_eyes(p, _flags, _closed)
	for e: Vector2i in p.eyes:
		var lit := not dark.has(e)
		_plate.draw_circle(_at(e), step * 0.19, QI if lit else UiTheme.PAPER_SHADE)
		_plate.draw_arc(_at(e), step * 0.19, 0, TAU, 40, UiTheme.CINNABAR, 6.0, true)
		_plate.draw_circle(_at(e), step * 0.06, UiTheme.CINNABAR)

	for i in _flags.size():
		_flag(_at(_flags[i]), step, 1.0, i == 0)
	if not _closed and ArrayRules.can_plant(p, _flags, hover):
		_flag(_at(hover), step, 0.45, false)


func _qi(from: Vector2, to: Vector2, alpha: float) -> void:
	_plate.draw_line(from, to, Color(UiTheme.INK, alpha), 12.0, true)
	_plate.draw_line(from, to, Color(QI, alpha), 7.0, true)


## A flag whose pole stands on `at`; the first one, where the circle closes, is cinnabar.
func _flag(at: Vector2, step: float, alpha: float, first: bool) -> void:
	var top := at + Vector2(0, -step * 0.42)
	var cloth := PackedVector2Array([top, top + Vector2(step * 0.34, step * 0.11), top + Vector2(0, step * 0.22)])
	_plate.draw_line(at, top, Color(UiTheme.INK, alpha), 6.0)
	_plate.draw_colored_polygon(cloth, Color(UiTheme.CINNABAR if first else Color(0.20, 0.42, 0.55), alpha))
	_plate.draw_polyline(cloth + PackedVector2Array([top]), Color(UiTheme.INK, alpha), 3.0, true)
	_plate.draw_circle(at, 9.0, Color(UiTheme.INK, alpha))
