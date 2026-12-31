extends Control
## The qi vein to try (a prototype; rules in `qi_vein_rules.gd`): lead the vein of the Heart past the homes with a few
## pieces, in set puzzles or on a free board that takes one home after the other. `inner_place` lays the chosen piece
## and turns one that lies, `inner_rotate` turns too, `inner_remove` takes one up; on the free board `inner_place`
## also lifts and sets down a home and turns the Heart. Nothing is kept but the puzzles solved, until the game closes.

const CELL := 88.0
const PLAIN := Color(1.0, 0.82, 0.3)
const COLORS: Array[Color] = [Color(0.86, 0.27, 0.13), Color(0.16, 0.42, 0.82), Color(0.30, 0.58, 0.20),
		Color(0.62, 0.66, 0.74), Color(0.58, 0.41, 0.20), Color(0.38, 0.76, 0.70), Color(0.62, 0.34, 0.82),
		Color(0.25, 0.20, 0.36)]
const MOODS: Array[String] = ["negative", "neutral", "positive"]
const HOW := """The vein runs straight from the Heart. Every square costs 1 strength; rocks, homes and the edge stop it.
A Bend turns it the way of its arrow; a Fork sends half on and half the way of its arrow; a Lantern gives it an Element.
A home is positive when its Element passes beside it.
It is negative when a vein rushes into it or its opposite passes: Fire–Water, Wood–Metal, Earth–Wind, Thunder–Shadow. Both: neutral.
Veins that meet join: the first one there keeps its course. Opposites put each other out."""

## The names of the puzzles solved.
static var _solved := {}

## The puzzle shown; as many as there are puzzles stands for the free board.
var _puzzle := 0
var _board := {}
var _pieces := {}
var _vein := {}
var _undo: Array[Dictionary] = []
var _kind := QiVeinRules.BEND
var _turn := 0
## The home of the free board that is being moved, or -1.
var _held := -1
var _best := 0
## The square the pointer is on; outside the board (-1, -1).
var _pointer := Vector2i(-1, -1)
var _time := 0.0
var _rng := RandomNumberGenerator.new()
var _plate: Control
var _list: VBoxContainer
var _tray: GridContainer
var _strengths: HBoxContainer
var _state: Label
var _result: Label
var _info: Label
var _next: Button
var _new: Button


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
	left.add_child(UiTheme.title("The Qi Vein"))
	_list = _column(left, 0)
	left.add_child(UiTheme.title("How it works", 26))
	for line in HOW.split("\n"):
		left.add_child(UiTheme.label(line, 20, UiTheme.TEXT, true))

	var middle := _column(columns, 0)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 14)
	_state = _text(middle, 28)
	_plate = Control.new()
	_plate.custom_minimum_size = Vector2(QiVeinRules.SIZE) * CELL
	_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_plate.draw.connect(_draw_plate)
	_plate.gui_input.connect(_plate_input)
	_plate.mouse_exited.connect(func() -> void: _pointer = Vector2i(-1, -1))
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
	_new = _button(actions, "New board", _choose.bind(QiVeinRules.PUZZLES.size()))
	_button(actions, "Main menu", func() -> void: PauseMenu.to_main_menu(get_tree()))

	var right := _column(columns, 400)
	right.add_child(UiTheme.title("Pieces", 26))
	_tray = GridContainer.new()
	_tray.columns = 2
	right.add_child(_tray)
	right.add_child(UiTheme.label("%s lays a piece or turns one, %s takes it up, %s turns." % [
			UiTheme.key_text(&"inner_place"), UiTheme.key_text(&"inner_remove"), UiTheme.key_text(&"inner_rotate")],
			20, UiTheme.DIM, true))
	right.add_child(UiTheme.title("Strength of the Heart", 26))
	_strengths = HBoxContainer.new()
	right.add_child(_strengths)
	right.add_child(UiTheme.title("Under the pointer", 26))
	_info = UiTheme.label("", UiTheme.TEXT_SIZE, UiTheme.TEXT, true)
	right.add_child(_info)
	_rng.randomize()
	_choose(0)


func _process(delta: float) -> void:
	_time += delta
	_info.text = _words_for(_pointer)
	_plate.queue_redraw()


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
	return _puzzle == QiVeinRules.PUZZLES.size()


func _choose(i: int) -> void:
	_puzzle = i
	_board = QiVeinRules.free_board(_rng) if _is_free_board() else QiVeinRules.PUZZLES[i].duplicate(true)
	_pieces = {}
	_undo.clear()
	_held = -1
	_kind = QiVeinRules.BEND
	_turn = 0
	_best = 0
	_refresh()


## Remembers the board as it stands, before a change.
func _remember() -> void:
	_undo.append({board = _board.duplicate(true), pieces = _pieces.duplicate(true)})


func _take_back() -> void:
	if _held >= 0:
		_held = -1
	elif not _undo.is_empty():
		var last: Dictionary = _undo.pop_back()
		if last.board.homes.size() != _board.homes.size():
			_best = 0
		_board = last.board
		_pieces = last.pieces
	_refresh()


func _reset() -> void:
	_held = -1
	if not _pieces.is_empty():
		_remember()
		_pieces = {}
	_refresh()


func _go_on() -> void:
	if not _is_free_board():
		_choose(_puzzle + 1)
		return
	_held = -1
	_remember()
	QiVeinRules.add_home(_board, _pieces, _rng)
	_best = 0
	_refresh()


func _set_strength(strength: int) -> void:
	_remember()
	_board.strength = strength
	_refresh()


func _left(kind: int) -> int:
	var laid := _pieces.values().filter(func(p: Dictionary) -> bool: return p.kind == kind).size()
	return int(_board.stock.get(kind, 0)) - laid


func _refresh() -> void:
	_vein = QiVeinRules.flow(_board, _pieces)
	var counts := QiVeinRules.count(_board, _vein)
	var homes: int = _board.homes.size()
	_result.text = ""
	if _is_free_board():
		_best = maxi(_best, counts[0])
		_state.text = "Free board: %d positive · %d neutral · %d negative" % counts
		_result.text = "%d of %d homes positive, the best with these homes was %d.\n%s moves a home and turns the Heart." % [
				counts[0], homes, _best, UiTheme.key_text(&"inner_place")]
	else:
		var given: int = QiVeinRules.PUZZLES[_puzzle].strength
		_state.text = "%s: %d of %d homes positive" % [_board.name, counts[0], homes]
		_result.text = _board.hint
		if counts[0] == homes and _board.strength <= given:
			_result.text = "Solved: the qi flows well past every home."
			_solved[_board.name] = true
		elif counts[0] == homes:
			_result.text = "Every home is positive, but only with a stronger Heart. It can be done with %d." % given
	_result.add_theme_color_override("font_color", UiTheme.GOOD if counts[0] == homes else UiTheme.TEXT)
	_next.text = "Next home" if _is_free_board() else "Next puzzle" if _puzzle < QiVeinRules.PUZZLES.size() - 1 \
			else "Free board"
	_new.visible = _is_free_board()
	_fill_list()
	_fill_tray()


func _clear(box: Control) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


func _fill_list() -> void:
	_clear(_list)
	for i in QiVeinRules.PUZZLES.size() + 1:
		var text := "Free board"
		if i < QiVeinRules.PUZZLES.size():
			var title: String = QiVeinRules.PUZZLES[i].name
			text = "%d  %s%s" % [i + 1, title, "  ✓" if _solved.has(title) else ""]
		_toggle(_button(_list, text, _choose.bind(i)), i == _puzzle)


func _fill_tray() -> void:
	_clear(_tray)
	_clear(_strengths)
	for kind: int in _board.stock:
		if _board.stock[kind] == 0:
			continue
		var b := _button(_tray, "%s  %d" % [QiVeinRules.kind_name(kind), _left(kind)], _choose_kind.bind(kind))
		b.custom_minimum_size.x = 196
		_toggle(b, kind == _kind)
	for s in QiVeinRules.STRENGTHS:
		var b := _button(_strengths, str(s), _set_strength.bind(s))
		b.custom_minimum_size.x = 80
		_toggle(b, s == _board.strength)


func _toggle(b: Button, on: bool) -> void:
	b.toggle_mode = true
	b.button_pressed = on


func _choose_kind(kind: int) -> void:
	_kind = kind
	_held = -1
	_fill_tray.call_deferred()


## What the pointer is on, in words.
func _words_for(at: Vector2i) -> String:
	if _held >= 0:
		return "Set the home down on a free square."
	if at == _board.heart:
		return "The Heart: the vein leaves it with strength %d." % _board.strength
	var home := QiVeinRules.home_at(_board, at)
	if not home.is_empty():
		var state := QiVeinRules.home_state(home, _vein)
		var why: Array = state.good + state.bad
		return "A home of %s: %s.\n%s." % [QiVeinRules.ELEMENTS[home.element], MOODS[state.mood + 1],
				"No vein of its Element passes beside it" if why.is_empty() else ", but ".join(why) if state.mood == 0
				else " and ".join(why)]
	if (_board.rocks as Array).has(at):
		return "A rock: it stops the vein and cannot be moved."
	var words := ""
	if _pieces.has(at):
		words = QiVeinRules.kind_name(_pieces[at].kind) + ".\n"
	var cell: Dictionary = _vein.cells.get(at, {})
	if cell.is_empty():
		return words + ("The vein does not reach this square." if QiVeinRules.inside(at) else "Point at a home, a rock or the vein.")
	if cell.quenched:
		return words + "Two opposites meet and put each other out."
	if cell.still:
		return words + "Two veins just as strong meet at the same time and stop each other. A Bend here would lead them on."
	return words + "%s vein, strength %d." % ["Plain" if cell.element < 0 else QiVeinRules.ELEMENTS[cell.element], cell.strength]


func _plate_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_pointer = Vector2i((event.position / CELL).floor())
	var at := _pointer
	if event.is_action_pressed(&"inner_place"):
		if _held >= 0:
			if QiVeinRules.is_free(_board, _pieces, at):
				_remember()
				_board.homes[_held].at = at
				_held = -1
				_refresh()
			elif at == _board.homes[_held].at:
				_held = -1
		elif _pieces.has(at) or at == _board.heart:
			_turn_at(at)
		elif _is_free_board() and not QiVeinRules.home_at(_board, at).is_empty():
			_held = (_board.homes as Array).find(QiVeinRules.home_at(_board, at))
		elif QiVeinRules.is_free(_board, _pieces, at) and _left(_kind) > 0:
			_remember()
			_pieces[at] = {kind = _kind, turn = _turn}
			_refresh()
	elif event.is_action_pressed(&"inner_remove"):
		if _held >= 0:
			_held = -1
		elif _pieces.has(at):
			_remember()
			_kind = _pieces[at].kind
			_turn = _pieces[at].turn
			_pieces.erase(at)
			_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inner_rotate"):
		_turn_at(_pointer)


## Turns the piece on a square, the Heart of a free board, or else the piece about to be laid.
func _turn_at(at: Vector2i) -> void:
	if at == _board.heart:
		if _is_free_board():
			_remember()
			_board.turn = (int(_board.turn) + 1) % 4
	elif _pieces.has(at):
		if _pieces[at].kind < QiVeinRules.LANTERN:
			_remember()
			_pieces[at].turn = (int(_pieces[at].turn) + 1) % 4
			_turn = _pieces[at].turn
	else:
		_turn = (_turn + 1) % 4
	_refresh()


# --- drawing

func _center(at: Vector2i) -> Vector2:
	return (Vector2(at) + Vector2(0.5, 0.5)) * CELL


func _color(element: int) -> Color:
	return PLAIN if element < 0 else COLORS[element]


func _draw_plate() -> void:
	var whole := Rect2(Vector2.ZERO, Vector2(QiVeinRules.SIZE) * CELL)
	_plate.draw_rect(whole, UiTheme.PAPER_SHADE)
	for x in range(1, QiVeinRules.SIZE.x):
		_plate.draw_line(Vector2(x * CELL, 0), Vector2(x * CELL, whole.size.y), Color(UiTheme.INK_SOFT, 0.3), 1.5)
	for y in range(1, QiVeinRules.SIZE.y):
		_plate.draw_line(Vector2(0, y * CELL), Vector2(whole.size.x, y * CELL), Color(UiTheme.INK_SOFT, 0.3), 1.5)
	_plate.draw_rect(whole, UiTheme.BRONZE, false, 4.0)
	_draw_vein()
	for r: Vector2i in _board.rocks:
		_draw_rock(_center(r))
	_draw_heart()
	for at: Vector2i in _pieces:
		_draw_piece(at, _pieces[at], 1.0)
	for at: Vector2i in _vein.cells:
		_draw_strength(at)
	for i in _board.homes.size():
		var home: Dictionary = _board.homes[i]
		_draw_home(_center(home.at), home, 0.35 if i == _held else 1.0)
	if QiVeinRules.is_free(_board, _pieces, _pointer):
		if _held >= 0:
			_draw_home(_center(_pointer), _board.homes[_held], 0.7)
		elif _left(_kind) > 0:
			_draw_piece(_pointer, {kind = _kind, turn = _turn}, 0.5)


## The ways of the vein: into every square and out of it, first all the dark edges, then the qi, then what drifts.
func _draw_vein() -> void:
	var ways: Array[Dictionary] = []
	for at: Vector2i in _vein.cells:
		var cell: Dictionary = _vein.cells[at]
		for dir: Vector2i in cell.ins:
			var source: Dictionary = _vein.cells.get(at - dir, {})
			var from_heart: bool = at - dir == _board.heart
			ways.append({from = _center(at) - Vector2(dir) * CELL / 2, to = _center(at), into = true,
					strength = _board.strength if from_heart else source.arm,
					color = PLAIN if from_heart else _color(source.element)})
		for dir: Vector2i in cell.outs:
			var to := at + dir
			if _vein.cells.has(to) and (_vein.cells[to].ins as Array).has(dir):
				ways.append({from = _center(at), to = _center(at) + Vector2(dir) * CELL / 2, into = false,
						strength = cell.arm, color = _color(cell.element)})
	for w in ways:
		_plate.draw_line(w.from, w.to, UiTheme.INK, _width(w.strength) + 6.0)
		_plate.draw_circle(w.to, _width(w.strength) / 2 + 3.0, UiTheme.INK)
	for w in ways:
		_plate.draw_line(w.from, w.to, w.color, _width(w.strength))
	for at: Vector2i in _vein.cells:
		var cell: Dictionary = _vein.cells[at]
		if not cell.quenched:
			_plate.draw_circle(_center(at), _width(cell.strength if cell.outs.size() < 2 else cell.arm) / 2, _color(cell.element))
	for w in ways:
		for phase: float in [0.0, 0.5]:
			var t := fposmod(_time * 0.7 + phase, 1.0) * 2.0 - (0.0 if w.into else 1.0)
			if t >= 0.0 and t < 1.0:
				_draw_chevron((w.from as Vector2).lerp(w.to, t), (w.to - w.from).normalized(), 4.0 + _width(w.strength) * 0.3)
	for at: Vector2i in _vein.cells:
		var cell: Dictionary = _vein.cells[at]
		if cell.quenched or cell.still:
			_plate.draw_circle(_center(at), 24.0, UiTheme.PAPER)
			_plate.draw_arc(_center(at), 24.0, 0, TAU, 32, UiTheme.CINNABAR, 5.0, true)
			_draw_cross(_center(at), 10.0, UiTheme.CINNABAR)
	for at: Vector2i in _vein.hits:
		for dir: Vector2i in _vein.hits[at]:
			var tip := _center(at) - Vector2(dir) * CELL * 0.42
			var side := Vector2(dir).orthogonal() * 17.0
			_plate.draw_colored_polygon(PackedVector2Array([tip, tip - Vector2(dir) * 24.0 + side,
					tip - Vector2(dir) * 24.0 - side]), UiTheme.CINNABAR)


func _width(strength: int) -> float:
	return 5.0 + 2.2 * minf(strength, 12)


func _draw_chevron(at: Vector2, dir: Vector2, size: float) -> void:
	var side := dir.orthogonal() * size
	_plate.draw_polyline(PackedVector2Array([at - dir * size + side, at, at - dir * size - side]), UiTheme.PAPER_LIGHT, 3.0, true)


func _draw_cross(at: Vector2, size: float, color: Color) -> void:
	for d: Vector2 in [Vector2(1, 1), Vector2(1, -1)]:
		_plate.draw_line(at - d * size, at + d * size, color, 5.0, true)


func _draw_strength(at: Vector2i) -> void:
	var cell: Dictionary = _vein.cells[at]
	if not cell.quenched:
		_words(Vector2(at) * CELL + Vector2(14, 21), str(cell.strength), 22, UiTheme.INK)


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


func _draw_heart() -> void:
	var at := _center(_board.heart)
	var dir := Vector2(QiVeinRules.DIRS[_board.turn])
	_plate.draw_line(at, at + dir * CELL / 2, UiTheme.INK, _width(_board.strength) + 6.0)
	_plate.draw_line(at, at + dir * CELL / 2, PLAIN, _width(_board.strength))
	_plate.draw_circle(at, 34.0 + 1.5 * sin(_time * 2.0), UiTheme.INK)
	_plate.draw_circle(at, 30.0, UiTheme.CINNABAR)
	_plate.draw_circle(at, 21.0, PLAIN)
	_words(at + Vector2(0, 9), str(_board.strength), 26, UiTheme.INK)


func _draw_piece(at: Vector2i, piece: Dictionary, alpha: float) -> void:
	var c := _center(at)
	if piece.kind >= QiVeinRules.LANTERN:
		var element: int = piece.kind - QiVeinRules.LANTERN
		_plate.draw_circle(c, 25.0, Color(UiTheme.INK, alpha))
		_plate.draw_circle(c, 21.0, Color(COLORS[element], alpha))
		_plate.draw_arc(c, 13.0, 0, TAU, 32, Color(UiTheme.PAPER_LIGHT, alpha), 3.0, true)
		_words(c + Vector2(0, 40), QiVeinRules.ELEMENTS[element], 19, Color(UiTheme.INK, alpha))
		return
	var dir := Vector2(QiVeinRules.DIRS[piece.turn])
	var side := dir.orthogonal()
	var fork: bool = piece.kind == QiVeinRules.FORK
	var tile := Rect2(c - Vector2(22, 22), Vector2(44, 44))
	_plate.draw_rect(tile, Color(UiTheme.JADE if fork else UiTheme.INK_SOFT, alpha))
	_plate.draw_rect(tile, Color(UiTheme.INK, alpha), false, 3.0)
	var light := Color(UiTheme.PAPER_LIGHT, alpha)
	_plate.draw_line(c - dir * (0.0 if fork else 16.0), c + dir * 6.0, light, 6.0)
	if fork:
		_plate.draw_line(c - side * 18.0, c + side * 18.0, light, 6.0)
	_plate.draw_colored_polygon(PackedVector2Array([c + dir * 20.0, c + dir * 4.0 + side * 12.0, c + dir * 4.0 - side * 12.0]), light)


func _draw_home(at: Vector2, home: Dictionary, alpha: float) -> void:
	var mood: int = QiVeinRules.home_state(home, _vein).mood
	var ring: Color = [UiTheme.CINNABAR, UiTheme.INK_SOFT, UiTheme.JADE][mood + 1]
	var tile := Rect2(at - Vector2(39, 39), Vector2(78, 78))
	_plate.draw_rect(tile, Color(UiTheme.PAPER_LIGHT, alpha))
	_plate.draw_rect(tile, Color(ring, alpha), false, 6.0)
	var color := Color(COLORS[home.element], alpha)
	_plate.draw_rect(Rect2(at + Vector2(-19, -8), Vector2(38, 20)), color)
	_plate.draw_colored_polygon(PackedVector2Array([at + Vector2(-31, -6), at + Vector2(-12, -26), at + Vector2(12, -26),
			at + Vector2(31, -6)]), color.darkened(0.25))
	_plate.draw_rect(Rect2(at + Vector2(-6, -2), Vector2(12, 14)), Color(UiTheme.PAPER_LIGHT, alpha))
	_words(at + Vector2(0, 31), QiVeinRules.ELEMENTS[home.element], 19, Color(UiTheme.INK, alpha))
	var badge := at + Vector2(31, -31)
	_plate.draw_circle(badge, 14.0, Color(ring, alpha))
	var white := Color(UiTheme.PAPER_LIGHT, alpha)
	if mood > 0:
		_plate.draw_polyline(PackedVector2Array([badge + Vector2(-7, 0), badge + Vector2(-2, 6), badge + Vector2(7, -5)]), white, 4.0, true)
	elif mood == 0:
		_plate.draw_line(badge - Vector2(7, 0), badge + Vector2(7, 0), white, 4.0)
	else:
		_draw_cross(badge, 5.0, white)
