extends Control
## Radiance to try (a prototype; rules in `radiance_rules.gd`): lay things that radiate their Element so that every home
## is reached by its own and not by the opposite, in set puzzles or on a free board that takes one home after the other.
## `inner_place` lays the chosen thing and takes a laid one up again, as `inner_remove` does; on the free board it also
## lifts and sets down a home, if homes may move. Nothing is kept but the puzzles solved, until the game closes.

const CELL := 88.0
const COLORS: Array[Color] = [Color(0.86, 0.27, 0.13), Color(0.16, 0.42, 0.82), Color(0.30, 0.58, 0.20),
		Color(0.50, 0.54, 0.64), Color(0.58, 0.41, 0.20), Color(0.20, 0.68, 0.66), Color(0.62, 0.34, 0.82),
		Color(0.25, 0.20, 0.36)]
const MOODS: Array[String] = ["negative", "neutral", "positive"]
const HOW := """Every thing radiates its Element to all squares within 2 steps. Nothing blocks it.
A home adds up what reaches it: +1 for its own Element, −1 for the opposite. The others count nothing.
Above 0 it is positive, at 0 neutral, below 0 negative.
Opposites are Fire–Water, Wood–Metal, Earth–Wind, Thunder–Shadow.
Things, homes and rocks never share a square."""

## The names of the puzzles solved.
static var _solved := {}

## The puzzle shown; as many as there are puzzles stands for the free board.
var _puzzle := 0
var _board := {}
## The things laid: square → Element.
var _things := {}
var _undo: Array[Dictionary] = []
## The Element of the thing about to be laid.
var _chosen := 0
## Whether the homes of the free board may be moved.
var _homes_move := false
## The home of the free board that is being moved, or -1.
var _held := -1
var _best := 0
## The square the pointer is on; outside the board (-1, -1).
var _pointer := Vector2i(-1, -1)
## The glow of all things, worked out when the board changes: [{shape, color}], and the signs in it: [{at, element}].
var _glow: Array[Dictionary] = []
var _signs: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _plate: Control
var _list: VBoxContainer
var _tray: VBoxContainer
var _state: Label
var _result: Label
var _info: Label
var _next: Button
var _new: Button
var _move: Button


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

	var left := _column(columns, 400)
	left.add_child(UiTheme.title("Radiance"))
	_list = _column(left, 0)
	left.add_child(UiTheme.title("How it works", 26))
	for line in HOW.split("\n"):
		left.add_child(UiTheme.label(line, 20, UiTheme.TEXT, true))

	var middle := _column(columns, 0)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 14)
	_state = _text(middle, 28)
	_plate = Control.new()
	_plate.custom_minimum_size = Vector2(RadianceRules.SIZE) * CELL
	_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_plate.draw.connect(_draw_plate)
	_plate.gui_input.connect(_plate_input)
	_plate.mouse_exited.connect(func() -> void: _point_at(Vector2i(-1, -1)))
	middle.add_child(_plate)
	_result = _text(middle, 24)
	_result.custom_minimum_size = Vector2(0, 68)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	middle.add_child(actions)
	_button(actions, "Undo", _take_back)
	_button(actions, "Reset", _reset)
	_next = _button(actions, "", _go_on)
	_move = _button(actions, "Move homes", _switch_moving)
	_new = _button(actions, "New board", _choose.bind(RadianceRules.PUZZLES.size()))
	_button(actions, "Main menu", func() -> void: PauseMenu.to_main_menu(get_tree()))

	var right := _column(columns, 400)
	right.add_child(UiTheme.title("Things", 26))
	_tray = _column(right, 0)
	right.add_child(UiTheme.label("%s lays a thing, %s takes it up." % [UiTheme.key_text(&"inner_place"),
			UiTheme.key_text(&"inner_remove")], 20, UiTheme.DIM, true))
	right.add_child(UiTheme.title("Under the pointer", 26))
	_info = UiTheme.label("", UiTheme.TEXT_SIZE, UiTheme.TEXT, true)
	right.add_child(_info)
	_rng.randomize()
	_choose(0)


func _column(parent: Control, width: float) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(width, 0)
	c.add_theme_constant_override("separation", 8)
	parent.add_child(c)
	return c


func _text(parent: Control, font_size: int) -> Label:
	var l := UiTheme.label("", font_size, UiTheme.TEXT, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 48)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _is_free_board() -> bool:
	return _puzzle == RadianceRules.PUZZLES.size()


func _choose(i: int) -> void:
	_puzzle = i
	_board = RadianceRules.free_board(_rng) if _is_free_board() else RadianceRules.PUZZLES[i].duplicate(true)
	_things = {}
	_undo.clear()
	_held = -1
	_chosen = _board.stock.keys()[0]
	_best = 0
	_refresh()


## Remembers the board as it stands, before a change.
func _remember() -> void:
	_undo.append({board = _board.duplicate(true), things = _things.duplicate()})


func _take_back() -> void:
	if _held >= 0:
		_held = -1
	elif not _undo.is_empty():
		var last: Dictionary = _undo.pop_back()
		if last.board.homes.size() != _board.homes.size():
			_best = 0
		_board = last.board
		_things = last.things
		if not _board.stock.has(_chosen):
			_chosen = _board.stock.keys()[0]
	_refresh()


func _reset() -> void:
	_held = -1
	if not _things.is_empty():
		_remember()
		_things = {}
	_refresh()


func _go_on() -> void:
	if not _is_free_board():
		_choose(_puzzle + 1)
		return
	_held = -1
	_remember()
	RadianceRules.add_home(_board, _things, _rng)
	_best = 0
	if _left(_chosen) == 0 and _left(_board.homes[-1].element) > 0:
		_chosen = _board.homes[-1].element
	_refresh()


func _switch_moving() -> void:
	_homes_move = not _homes_move
	_held = -1
	_best = 0
	_refresh()


func _left(element: int) -> int:
	return int(_board.stock.get(element, 0)) - _things.values().count(element)


func _refresh() -> void:
	var counts := RadianceRules.count(_board, _things)
	var homes: int = _board.homes.size()
	if _is_free_board():
		_best = maxi(_best, counts[0])
		_state.text = "Free board: %d positive · %d neutral · %d negative" % counts
		_result.text = "%d of %d homes positive, the best with these homes was %d.\n%s" % [counts[0], homes, _best,
				"%s moves a home too." % UiTheme.key_text(&"inner_place") if _homes_move else "The homes stay where they came."]
	else:
		_state.text = "%s: %d of %d homes positive" % [_board.name, counts[0], homes]
		_result.text = _board.hint
		if counts[0] == homes:
			_result.text = "Solved: every home is reached by what does it good."
			_solved[_board.name] = true
	_result.add_theme_color_override("font_color", UiTheme.GOOD if counts[0] == homes else UiTheme.TEXT)
	_next.text = "Next home" if _is_free_board() else "Next puzzle" if _puzzle < RadianceRules.PUZZLES.size() - 1 \
			else "Free board"
	_new.visible = _is_free_board()
	_move.visible = _is_free_board()
	_toggle(_move, _homes_move)
	_fill_list()
	_fill_tray()
	_work_out_glow()
	_show_pointer()


func _clear(box: Control) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


func _fill_list() -> void:
	_clear(_list)
	for i in RadianceRules.PUZZLES.size() + 1:
		var text := "Free board"
		if i < RadianceRules.PUZZLES.size():
			var title: String = RadianceRules.PUZZLES[i].name
			text = "%d  %s%s" % [i + 1, title, "  ✓" if _solved.has(title) else ""]
		_toggle(_button(_list, text, _choose.bind(i)), i == _puzzle)


func _fill_tray() -> void:
	_clear(_tray)
	for element: int in _board.stock:
		var b := _button(_tray, "%s (%s)  %d" % [RadianceRules.THINGS[element], RadianceRules.ELEMENTS[element],
				_left(element)], _choose_thing.bind(element))
		b.custom_minimum_size.y = 56
		b.draw.connect(func() -> void:
			b.draw_circle(Vector2(34, 28), 23.0, UiTheme.PAPER_LIGHT)
			_draw_sign(b, Vector2(34, 28), element, 0.8, 1.0))
		_toggle(b, element == _chosen)


func _toggle(b: Button, on: bool) -> void:
	b.toggle_mode = true
	b.button_pressed = on


func _choose_thing(element: int) -> void:
	_chosen = element
	_held = -1
	_fill_tray.call_deferred()
	_show_pointer()


# --- the pointer

func _point_at(at: Vector2i) -> void:
	_pointer = at
	_show_pointer()


func _show_pointer() -> void:
	_info.text = _words_for(_pointer)
	_plate.queue_redraw()


## The Element whose reach is shown from the square under the pointer: that of the thing there or, on a free square, of
## the one about to be laid; -1 for none.
func _shown_element() -> int:
	if _held >= 0:
		return -1
	if _things.has(_pointer):
		return _things[_pointer]
	return _chosen if _left(_chosen) > 0 and RadianceRules.is_free(_board, _things, _pointer) else -1


## The home whose reasons are shown: the one under the pointer or the one being moved, as it would stand there.
func _shown_home() -> Dictionary:
	if _held >= 0:
		return {at = _pointer, element = _board.homes[_held].element} if _may_set_down(_pointer) else {}
	return RadianceRules.home_at(_board, _pointer)


func _may_set_down(at: Vector2i) -> bool:
	return RadianceRules.is_free(_board, _things, at) or at == _board.homes[_held].at


## What the pointer is on, in words.
func _words_for(at: Vector2i) -> String:
	var home := _shown_home()
	if not home.is_empty():
		var own: String = RadianceRules.ELEMENTS[home.element]
		var parts: Array[String] = []
		for r in RadianceRules.reasons(home, _things):
			parts.append("%s %s" % [_signed(r.worth), RadianceRules.THINGS[r.element]])
		if parts.is_empty():
			return "A home of %s: neutral.\nNeither %s nor %s, its opposite, reaches it." % [own, own,
					RadianceRules.ELEMENTS[home.element ^ 1]]
		var sum := RadianceRules.total(home, _things)
		return "A home of %s.\n%s: %s, %s." % [own, ", ".join(parts), _signed(sum), MOODS[signi(sum) + 1]]
	if _held >= 0:
		return "Set the home down on a free square."
	var element := _shown_element()
	if element >= 0:
		var good := 0
		var bad := 0
		for h: Dictionary in _board.homes:
			var w := RadianceRules.worth(h.element, element) if RadianceRules.reaches(at, h.at) else 0
			good += int(w > 0)
			bad += int(w < 0)
		var words := "%s%s: +1 for %s, −1 for %s." % [RadianceRules.THINGS[element], "" if _things.has(at) else " here",
				_homes(good), _homes(bad)]
		if not _things.has(at):
			var after := _things.duplicate()
			after[at] = element
			words += "\nPositive homes: %d → %d." % [RadianceRules.count(_board, _things)[0], RadianceRules.count(_board, after)[0]]
		return words
	if (_board.rocks as Array).has(at):
		return "A rock: nothing can stand here. It does not block what radiates."
	if RadianceRules.inside(at):
		return "No %s is left. Take one up or choose another thing." % RadianceRules.THINGS[_chosen]
	return "Point at a home to see why it is good or bad, or at a free square to see what the chosen thing would do there."


func _homes(n: int) -> String:
	return "1 home" if n == 1 else "%d homes" % n


func _signed(n: int) -> String:
	return "+%d" % n if n > 0 else "−%d" % -n if n < 0 else "0"


func _plate_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_point_at(Vector2i((event.position / CELL).floor()))
	var at := _pointer
	if event.is_action_pressed(&"inner_place"):
		if _held >= 0:
			if _may_set_down(at):
				if at != _board.homes[_held].at:
					_remember()
					_board.homes[_held].at = at
				_held = -1
				_refresh()
		elif _things.has(at):
			_take_up(at)
		elif _is_free_board() and _homes_move and not RadianceRules.home_at(_board, at).is_empty():
			_held = (_board.homes as Array).find(RadianceRules.home_at(_board, at))
			_show_pointer()
		elif RadianceRules.is_free(_board, _things, at) and _left(_chosen) > 0:
			_remember()
			_things[at] = _chosen
			_refresh()
	elif event.is_action_pressed(&"inner_remove"):
		if _held >= 0:
			_held = -1
			_show_pointer()
		elif _things.has(at):
			_take_up(at)


## Takes a thing off the board; it is then the one about to be laid.
func _take_up(at: Vector2i) -> void:
	_remember()
	_chosen = _things[at]
	_things.erase(at)
	_refresh()


# --- drawing

func _center(at: Vector2i) -> Vector2:
	return (Vector2(at) + Vector2(0.5, 0.5)) * CELL


func _mood_color(value: int) -> Color:
	return [UiTheme.CINNABAR, UiTheme.INK_SOFT, UiTheme.JADE][signi(value) + 1]


## The colour on every square that something reaches, fainter with the distance, and the sign of each Element in the
## corner of the free ones. Where several Elements reach a square they share it in stripes, so that none is lost in a mixture.
func _work_out_glow() -> void:
	_glow.clear()
	_signs.clear()
	var light := {}                                       # square → {Element: strength}
	for from: Vector2i in _things:
		for at in RadianceRules.squares(from):
			var far := absi(from.x - at.x) + absi(from.y - at.y)
			var here: Dictionary = light.get_or_add(at, {})
			here[_things[from]] = here.get(_things[from], 0.0) + [0.5, 0.42, 0.27][far]
	for at: Vector2i in light:
		var elements: Array = light[at].keys()
		elements.sort()
		var corner := Vector2(at) * CELL
		var square := PackedVector2Array([corner, corner + Vector2(CELL, 0), corner + Vector2(CELL, CELL), corner + Vector2(0, CELL)])
		for i in elements.size() if RadianceRules.is_free(_board, _things, at) else 0:
			_signs.append({at = corner + Vector2(15 + i * 21, CELL - 15), element = elements[i]})
		if elements.size() == 1:
			_glow.append({shape = square, color = _light_color(elements[0], light[at][elements[0]])})
			continue
		var width := CELL / 4.0
		for i in 8:
			var x := corner.x + i * width
			var band := PackedVector2Array([Vector2(x, corner.y), Vector2(x + width, corner.y),
					Vector2(x + width - CELL, corner.y + CELL), Vector2(x - CELL, corner.y + CELL)])
			var element: int = elements[i % elements.size()]
			for shape in Geometry2D.intersect_polygons(square, band):
				_glow.append({shape = shape, color = _light_color(element, light[at][element])})


func _light_color(element: int, strength: float) -> Color:
	return Color(COLORS[element], minf(strength, 0.7))


func _draw_plate() -> void:
	var whole := Rect2(Vector2.ZERO, Vector2(RadianceRules.SIZE) * CELL)
	_plate.draw_rect(whole, UiTheme.PAPER_SHADE)
	for g in _glow:
		_plate.draw_colored_polygon(g.shape, g.color)
	for x in range(1, RadianceRules.SIZE.x):
		_plate.draw_line(Vector2(x * CELL, 0), Vector2(x * CELL, whole.size.y), Color(UiTheme.INK_SOFT, 0.3), 1.5)
	for y in range(1, RadianceRules.SIZE.y):
		_plate.draw_line(Vector2(0, y * CELL), Vector2(whole.size.x, y * CELL), Color(UiTheme.INK_SOFT, 0.3), 1.5)
	_plate.draw_rect(whole, UiTheme.BRONZE, false, 4.0)
	for s in _signs:
		_plate.draw_circle(s.at, 10.5, Color(UiTheme.PAPER_LIGHT, 0.75))
		_draw_sign(_plate, s.at, s.element, 0.36, 0.9)
	for r: Vector2i in _board.rocks:
		_draw_rock(_center(r))
	var element := _shown_element()
	if element >= 0:
		_draw_reach(_pointer, element)
	for at: Vector2i in _things:
		_draw_thing(at, _things[at], 1.0)
	if element >= 0 and not _things.has(_pointer):
		_draw_thing(_pointer, element, 0.6)
	for i in _board.homes.size():
		_draw_home(_board.homes[i], 0.35 if i == _held else 1.0)
	var home := _shown_home()
	if not home.is_empty():
		_draw_reasons(home)
		_draw_home(home, 1.0)
	if element >= 0:
		for h: Dictionary in _board.homes:
			var worth := RadianceRules.worth(h.element, element)
			if worth != 0 and RadianceRules.reaches(_pointer, h.at):
				_draw_token(_center(h.at) + Vector2(0, -6), _signed(worth), _mood_color(worth), 25.0, 32)


## The edge of what a thing on a square reaches.
func _draw_reach(from: Vector2i, element: int) -> void:
	var edges: Array[PackedVector2Array] = []
	var reached := RadianceRules.squares(from)
	for at in reached:
		for dir: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			if not reached.has(at + dir):
				var middle := _center(at) + Vector2(dir) * CELL / 2
				var side := Vector2(dir).orthogonal() * CELL / 2
				edges.append(PackedVector2Array([middle - side, middle + side]))
	if not _things.has(from):
		for at in reached:
			_plate.draw_rect(Rect2(Vector2(at) * CELL, Vector2(CELL, CELL)), Color(COLORS[element], 0.2))
	for pass_width: float in [10.0, 5.0]:
		for e in edges:
			var along := (e[1] - e[0]).normalized() * pass_width / 2
			_plate.draw_line(e[0] - along, e[1] + along, UiTheme.INK if pass_width > 5.0 else COLORS[element].lightened(0.25), pass_width)


## Lines from a home to all that counts for it: whole ones for the good, broken ones for the harm. They bow round the
## square between, where another thing may stand.
func _draw_reasons(home: Dictionary) -> void:
	var reasons := RadianceRules.reasons(home, _things)
	for r in reasons:
		var from := _center(r.at) + Vector2(0, -6)
		var to := _center(home.at)
		var middle := (from + to) / 2
		if r.at.x == home.at.x or r.at.y == home.at.y:
			middle += (to - from).orthogonal() * 0.55 * ((r.at - home.at) as Vector2i).length() / RadianceRules.REACH
		var line := PackedVector2Array()
		for i in 25:
			var t := i / 24.0
			line.append(from.lerp(middle, t).lerp(middle.lerp(to, t), t))
		_plate.draw_polyline(line, UiTheme.PAPER_LIGHT, 12.0, true)
		if r.worth > 0:
			_plate.draw_polyline(line, _mood_color(1), 6.0, true)
		else:
			for i in range(0, 24, 3):
				_plate.draw_polyline(line.slice(i, i + 3), _mood_color(-1), 6.0, true)
	for r in reasons:
		_draw_token(_center(r.at) + Vector2(0, -6), _signed(r.worth), _mood_color(r.worth), 21.0, 27)


func _draw_token(at: Vector2, text: String, color: Color, radius: float, font_size: int) -> void:
	_plate.draw_circle(at, radius + 3.0, Color(UiTheme.PAPER_LIGHT, color.a))
	_plate.draw_circle(at, radius, color)
	var font := UiTheme.text_font(700)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_plate.draw_string(font, at + Vector2(-width / 2, font_size * 0.34), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size,
			Color(UiTheme.PAPER_LIGHT, color.a))


## A word centred on a point of its base line.
func _words(at: Vector2, text: String, font_size: int, color: Color) -> void:
	var font := UiTheme.text_font(700)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_plate.draw_string_outline(font, at - Vector2(width / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 7,
			Color(UiTheme.PAPER_LIGHT, color.a))
	_plate.draw_string(font, at - Vector2(width / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _draw_rock(at: Vector2) -> void:
	var shape := PackedVector2Array()
	for p: Vector2 in [Vector2(-34, 24), Vector2(-28, -8), Vector2(-8, -28), Vector2(14, -22), Vector2(32, 4), Vector2(30, 26)]:
		shape.append(at + p)
	_plate.draw_colored_polygon(shape, Color(0.45, 0.43, 0.40))
	_plate.draw_colored_polygon(PackedVector2Array([shape[1], shape[2], shape[3], at + Vector2(-4, -4)]), Color(0.58, 0.56, 0.52))
	_plate.draw_polyline(shape + PackedVector2Array([shape[0]]), UiTheme.INK, 4.0, true)


func _draw_thing(at: Vector2i, element: int, alpha: float) -> void:
	var c := _center(at) + Vector2(0, -6)
	_plate.draw_circle(c, 33.0, Color(UiTheme.INK, alpha))
	_plate.draw_circle(c, 29.5, Color(COLORS[element], alpha))
	_plate.draw_circle(c, 25.0, Color(UiTheme.PAPER_LIGHT, alpha))
	_draw_sign(_plate, c, element, 0.95, alpha)
	_words(c + Vector2(0, 44), (RadianceRules.THINGS[element] as String).split(" ")[-1], 18, Color(UiTheme.INK, alpha))


## The sign of an Element, its thing in outline, about 44 across at size 1.
func _draw_sign(on: CanvasItem, at: Vector2, element: int, size: float, alpha: float) -> void:
	var color := Color(COLORS[element], alpha)
	var dark := Color(COLORS[element].darkened(0.45), alpha)
	on.draw_set_transform(at, 0.0, Vector2(size, size))
	match element:
		0:                                                # a lantern
			on.draw_line(Vector2(0, -22), Vector2(0, 21), dark, 4.0)
			on.draw_colored_polygon(PackedVector2Array([Vector2(-8, -13), Vector2(8, -13), Vector2(17, 0), Vector2(8, 13),
					Vector2(-8, 13), Vector2(-17, 0)]), color)
			on.draw_rect(Rect2(-9, -16, 18, 5), dark)
			on.draw_rect(Rect2(-9, 11, 18, 5), dark)
		1:                                                # a pond with two waves
			on.draw_colored_polygon(PackedVector2Array([Vector2(-22, 2), Vector2(-14, -11), Vector2(6, -14), Vector2(21, -5),
					Vector2(20, 8), Vector2(6, 15), Vector2(-13, 13)]), color)
			for y: float in [-4.0, 5.0]:
				on.draw_polyline(PackedVector2Array([Vector2(-13, y), Vector2(-7, y - 4), Vector2(0, y), Vector2(7, y - 4),
						Vector2(13, y)]), Color(UiTheme.PAPER_LIGHT, alpha), 3.0)
		2:                                                # a tree
			on.draw_rect(Rect2(-4, 2, 8, 19), dark)
			for p: Vector2 in [Vector2(-10, -1), Vector2(10, -1), Vector2(0, -11)]:
				on.draw_circle(p, 11.0, color)
		3:                                                # a bell
			on.draw_circle(Vector2(0, 16), 5.0, dark)
			on.draw_colored_polygon(PackedVector2Array([Vector2(-7, -15), Vector2(7, -15), Vector2(12, -4), Vector2(17, 13),
					Vector2(-17, 13), Vector2(-12, -4)]), color)
			on.draw_arc(Vector2(0, -16), 5.0, PI, TAU, 12, dark, 4.0)
			on.draw_line(Vector2(-14, 5), Vector2(14, 5), dark, 3.0)
		4:                                                # a standing stone
			on.draw_colored_polygon(PackedVector2Array([Vector2(-11, 18), Vector2(-10, -12), Vector2(1, -21), Vector2(10, -11),
					Vector2(12, 18)]), color)
			on.draw_line(Vector2(-19, 18), Vector2(19, 18), dark, 5.0)
			on.draw_line(Vector2(-3, -9), Vector2(4, 6), dark, 3.0)
		5:                                                # a chime of three pipes
			on.draw_line(Vector2(-18, -14), Vector2(18, -14), dark, 5.0)
			on.draw_line(Vector2(0, -22), Vector2(0, -14), dark, 3.0)
			for p: Vector2 in [Vector2(-13, 9), Vector2(0, 19), Vector2(13, 12)]:
				on.draw_line(Vector2(p.x, -12), p, color, 7.0)
		6:                                                # a bolt
			on.draw_colored_polygon(PackedVector2Array([Vector2(5, -22), Vector2(-13, 4), Vector2(-2, 4)]), color)
			on.draw_colored_polygon(PackedVector2Array([Vector2(-5, 22), Vector2(13, -4), Vector2(2, -4)]), color)
			on.draw_colored_polygon(PackedVector2Array([Vector2(-2, 4), Vector2(1, -5), Vector2(3, -4), Vector2(0, 5)]), color)
		7:                                                # a crescent
			on.draw_circle(Vector2(-1, 0), 19.0, color)
			on.draw_circle(Vector2(8, -5), 14.5, Color(UiTheme.PAPER_LIGHT, alpha))
	on.draw_set_transform(Vector2.ZERO)


## A home with its sum in the corner and beside it a plus or a minus for every thing that counts.
func _draw_home(home: Dictionary, alpha: float) -> void:
	var at := _center(home.at)
	var sum := RadianceRules.total(home, _things)
	var ring := Color(_mood_color(sum), alpha)
	var tile := Rect2(at - Vector2(39, 39), Vector2(78, 78))
	_plate.draw_rect(tile, Color(UiTheme.PAPER_LIGHT, alpha * 0.4))          # the light on its square shines through
	_plate.draw_rect(tile, ring, false, 6.0)
	var color := Color(COLORS[home.element], alpha)
	_plate.draw_rect(Rect2(at + Vector2(-19, -4), Vector2(38, 18)), color)
	_plate.draw_colored_polygon(PackedVector2Array([at + Vector2(-31, -2), at + Vector2(-12, -20), at + Vector2(12, -20),
			at + Vector2(31, -2)]), color.darkened(0.25))
	_plate.draw_rect(Rect2(at + Vector2(-6, 1), Vector2(12, 13)), Color(UiTheme.PAPER_LIGHT, alpha))
	_words(at + Vector2(0, 32), RadianceRules.ELEMENTS[home.element], 19, Color(UiTheme.INK, alpha))
	var white := Color(UiTheme.PAPER_LIGHT, alpha)
	var pip := at + Vector2(-31, -31)
	for r in RadianceRules.reasons(home, _things):
		_plate.draw_circle(pip, 8.5, white)
		_plate.draw_circle(pip, 7.5, Color(_mood_color(r.worth), alpha))
		_plate.draw_line(pip - Vector2(4, 0), pip + Vector2(4, 0), white, 2.5)
		if r.worth > 0:
			_plate.draw_line(pip - Vector2(0, 4), pip + Vector2(0, 4), white, 2.5)
		pip.x += 14.0
	_draw_token(at + Vector2(29, -28), _signed(sum), ring, 15.0, 21)
