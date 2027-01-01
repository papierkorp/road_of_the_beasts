extends "res://overworld/qi_vein/qi_vein.gd"
## The qi garden to try (a prototype; rules in `qi_garden_rules.gd`): the qi vein with homes that have wishes, on a
## free board that takes one home after the other, and in a few set puzzles. The keys and the drawing of the vein are
## those of the qi vein; homes and things are lifted with `inner_place` and set down with it, a home on another
## one changes places with it. While a home is held, the board shows how all would stand if it were set down.

const GARDEN_HOW := """The vein runs from the Heart, 1 strength less each square. Bends turn it, Forks halve it, Lanterns colour it.
A home shows three wishes: its Element's vein beside it, one more thing it likes (green), one it dislikes (red, struck out).
Harmony is the likes met less the dislikes met: 2 is positive, 0 or 1 neutral, less is negative.
A vein running into a home, or the opposite Element beside it, counts as a dislike met.
Everything but the rocks can be moved. A %s stops the vein as a rock does."""
## The signs of the legend; one for each kind of wish.
const SIGNS: Array[Dictionary] = [{kind = "strong", id = ""}, {kind = "gentle", id = ""}, {kind = "home", id = ""},
		{kind = "piece", id = ""}, {kind = "foreign", id = ""}, {kind = "thing", id = "bamboo"},
		{kind = "thing", id = "jar"}, {kind = "thing", id = "incense"}]
const SIGN_WORDS := {"strong": "vein of 4 or more", "gentle": "vein of 1 or 2", "home": "another home",
		"piece": "Bend, Fork, Lantern", "foreign": "another Element"}
## A thing in the hand is a `_kind` from here on, in the order of `QiGardenRules.THINGS`.
const THING := 100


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
	left.add_child(UiTheme.title("The Qi Garden"))
	_list = _column(left, 0)
	left.add_child(UiTheme.title("How it works", 26))
	for line in (GARDEN_HOW % QiGardenRules.THING_WORD).split("\n"):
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
	_new = _button(actions, "New board", _choose.bind(0))
	_button(actions, "Main menu", func() -> void: PauseMenu.to_main_menu(get_tree()))

	var right := _column(columns, 400)
	right.add_child(UiTheme.title("Pieces and %ss" % QiGardenRules.THING_WORD, 26))
	_tray = GridContainer.new()
	_tray.columns = 2
	right.add_child(_tray)
	right.add_child(UiTheme.label("%s lays, turns a piece, lifts a home; %s takes up, %s turns." % [
			UiTheme.key_text(&"inner_place"), UiTheme.key_text(&"inner_remove"), UiTheme.key_text(&"inner_rotate")],
			20, UiTheme.DIM, true))
	right.add_child(UiTheme.title("Strength of the Heart", 26))
	_strengths = HBoxContainer.new()
	right.add_child(_strengths)
	right.add_child(UiTheme.title("Signs", 26))
	var legend := Control.new()
	legend.custom_minimum_size = Vector2(400, 4 * 40)
	legend.draw.connect(_draw_legend.bind(legend))
	right.add_child(legend)
	right.add_child(UiTheme.title("Under the pointer", 26))
	_info = UiTheme.label("", UiTheme.TEXT_SIZE, UiTheme.TEXT, true)
	right.add_child(_info)
	_rng.randomize()
	_choose(0)


func _is_free_board() -> bool:
	return _puzzle == 0


func _choose(i: int) -> void:
	_puzzle = i
	_board = QiGardenRules.free_board(_rng) if i == 0 else QiGardenRules.PUZZLES[i - 1].duplicate(true)
	_board.merge({things = {}, reach = _board.strength})
	_pieces = {}
	_undo.clear()
	_held = -1
	_kind = _board.stock.keys()[0]
	_turn = 0
	_best = 0
	_refresh()


func _reset() -> void:
	_held = -1
	if not _pieces.is_empty() or not _board.things.is_empty():
		_remember()
		_pieces = {}
		_board.things = {}
	_refresh()


func _go_on() -> void:
	if not _is_free_board():
		_choose((_puzzle + 1) % (QiGardenRules.PUZZLES.size() + 1))
		return
	_held = -1
	_remember()
	QiGardenRules.add_home(_board, _pieces, _rng)
	_best = 0
	_refresh()


func _thing(kind: int) -> String:
	return QiGardenRules.THINGS.keys()[kind - THING]


func _left(kind: int) -> int:
	if kind < THING:
		return super(kind)
	return int(_board.things_stock.get(_thing(kind), 0)) - _board.things.values().count(_thing(kind))


func _refresh() -> void:
	_vein = QiGardenRules.flow(_board, _pieces)
	var counts := QiGardenRules.count(_board, _pieces, _vein)
	var positive: int = counts.homes[0]
	var homes: int = _board.homes.size()
	_state.text = "Harmony %d of %d:  %d positive · %d neutral · %d negative" % ([counts.harmony, homes * 2] + counts.homes)
	if _is_free_board():
		_best = maxi(_best, counts.harmony)
		_board.reach = QiGardenRules.grown(_board.reach, positive)
		var next := "The Heart has grown as far as it can."
		for step in QiGardenRules.GROWTH:
			if step[1] > _board.reach:
				next = "%d positive homes let the Heart grow to %d." % step
				break
		_result.text = "The best harmony with these homes was %d. %s" % [_best, next]
	else:
		_result.text = _board.hint
		if positive == homes:
			_result.text = "Solved: every home is positive."
			_solved[_board.name] = true
	_result.add_theme_color_override("font_color", UiTheme.GOOD if positive == homes else UiTheme.TEXT)
	_next.text = "Next home" if _is_free_board() else "Next puzzle" if _puzzle < QiGardenRules.PUZZLES.size() else "Free board"
	_new.visible = _is_free_board()
	_fill_list()
	_fill_tray()


func _fill_list() -> void:
	_clear(_list)
	for i in QiGardenRules.PUZZLES.size() + 1:
		var text := "Free board"
		if i > 0:
			var title: String = QiGardenRules.PUZZLES[i - 1].name
			text = "%d  %s%s" % [i, title, "  ✓" if _solved.has(title) else ""]
		_toggle(_button(_list, text, _choose.bind(i)), i == _puzzle)


func _fill_tray() -> void:
	_clear(_tray)
	_clear(_strengths)
	for kind: int in _board.stock:
		if _board.stock[kind] > 0:
			_tray_button(kind, QiVeinRules.kind_name(kind))
	for i in QiGardenRules.THINGS.size():
		if _board.things_stock.has(_thing(THING + i)):
			_tray_button(THING + i, QiGardenRules.THINGS[_thing(THING + i)])
	var strengths: Array = [_board.strength]
	if _is_free_board():
		strengths = [QiGardenRules.START] + QiGardenRules.GROWTH.map(func(step: Array) -> int: return step[1])
	for s: int in strengths:
		var b := _button(_strengths, str(s), _set_strength.bind(s))
		b.custom_minimum_size.x = 80
		b.disabled = s > _board.reach
		_toggle(b, s == _board.strength)


func _tray_button(kind: int, title: String) -> void:
	var b := _button(_tray, "%s  %d" % [title, _left(kind)], _choose_kind.bind(kind))
	b.custom_minimum_size.x = 196
	b.add_theme_font_size_override("font_size", 20)
	_toggle(b, kind == _kind)


# --- words

func _words_for(at: Vector2i) -> String:
	if _held >= 0:
		return "%s\nSet it down on a free square, or on another home to change places." % _home_words(_board.homes[_held])
	if _board.things.has(at):
		return "%s, a %s: it stops the vein. A click lifts it." % [QiGardenRules.THINGS[_board.things[at]], QiGardenRules.THING_WORD]
	var home := QiVeinRules.home_at(_board, at)
	return super(at) if home.is_empty() else _home_words(home)


## A home in words, as it stands on the board or, while it is held, as it would stand under the pointer.
func _home_words(home: Dictionary) -> String:
	var board := _seen_board()
	var i: int = _board.homes.find(home)
	home = board.homes[i]
	var state := QiGardenRules.home_state(board, _pieces, QiGardenRules.flow(board, _pieces), home)
	var out := "A home of %s: %s, harmony %d." % [QiVeinRules.ELEMENTS[home.element], QiVeinRules.MOODS[state.mood + 1], state.harmony]
	return out + QiGardenRules.report(board, home, state)


# --- input

## The board as it is, or as it would be if the held home were set down under the pointer.
func _seen_board() -> Dictionary:
	if _held < 0 or not _can_drop(_pointer):
		return _board
	var seen := _board.duplicate()
	seen.homes = _board.homes.duplicate(true)
	_drop(seen, _pointer)
	return seen


func _can_drop(at: Vector2i) -> bool:
	return QiGardenRules.is_free(_board, _pieces, at) or not QiVeinRules.home_at(_board, at).is_empty()


## Sets the held home down on a square of `board`; a home that stands there takes its place.
func _drop(board: Dictionary, at: Vector2i) -> void:
	var other := QiVeinRules.home_at(board, at)
	if not other.is_empty():
		other.at = board.homes[_held].at
	board.homes[_held].at = at


func _plate_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_pointer = Vector2i((event.position / CELL).floor())
	var at := _pointer
	if event.is_action_pressed(&"inner_place"):
		if _held >= 0:
			if _can_drop(at):
				if _board.homes[_held].at != at:
					_remember()
					_drop(_board, at)
				_held = -1
				_refresh()
		elif _pieces.has(at) or at == _board.heart:
			_turn_at(at)
		elif _board.things.has(at):
			_lift_thing(at)
		elif not QiVeinRules.home_at(_board, at).is_empty():
			_held = _board.homes.find(QiVeinRules.home_at(_board, at))
		elif QiGardenRules.is_free(_board, _pieces, at) and _left(_kind) > 0:
			_remember()
			if _kind >= THING:
				_board.things[at] = _thing(_kind)
			else:
				_pieces[at] = {kind = _kind, turn = _turn}
			_refresh()
	elif event.is_action_pressed(&"inner_remove"):
		if _held < 0 and _board.things.has(at):
			_lift_thing(at)
		else:
			super(event)


## Takes a thing into the hand.
func _lift_thing(at: Vector2i) -> void:
	_remember()
	_kind = THING + QiGardenRules.THINGS.keys().find(_board.things[at])
	_board.things.erase(at)
	_refresh()


# --- drawing

func _draw_plate() -> void:
	var board := _board
	var vein := _vein
	if _held >= 0:
		_board = _seen_board()
		_vein = QiGardenRules.flow(_board, _pieces)
	var hand := _kind
	if _kind >= THING:                            # the hand of the vein knows no things
		_kind = -1
	super()
	_kind = hand
	for at: Vector2i in _board.things:
		QiDrawing.thing(_plate, _center(at), _board.things[at], 1.0, 1.0)
		QiDrawing.words(_plate, _center(at) + Vector2(0, 40), (QiGardenRules.THINGS[_board.things[at]] as String).get_slice(" ", 0), 19, UiTheme.INK)
	if _held >= 0:
		_plate.draw_rect(Rect2(_center(_board.homes[_held].at) - Vector2(44, 44), Vector2(88, 88)), UiTheme.OCHRE, false, 5.0)
	elif _kind >= THING and _left(_kind) > 0 and QiGardenRules.is_free(_board, _pieces, _pointer):
		QiDrawing.thing(_plate, _center(_pointer), _thing(_kind), 1.0, 0.5)
	_board = board
	_vein = vein


func _draw_home(at: Vector2, home: Dictionary, _alpha: float) -> void:
	QiDrawing.card(_plate, at, _board, home, QiGardenRules.home_state(_board, _pieces, _vein, home))


func _draw_legend(legend: Control) -> void:
	for i in SIGNS.size():
		@warning_ignore("integer_division")
		var at := Vector2(18 + 208 * (i % 2), 20 + 40 * (i / 2))
		legend.draw_rect(Rect2(at - Vector2(18, 18), Vector2(36, 36)), UiTheme.PAPER_LIGHT)
		QiDrawing.wish_sign(legend, at, SIGNS[i])
		var text: String = QiGardenRules.THINGS[SIGNS[i].id] if SIGNS[i].kind == "thing" else SIGN_WORDS[SIGNS[i].kind]
		legend.draw_string(UiTheme.text_font(), at + Vector2(24, 7), text, HORIZONTAL_ALIGNMENT_LEFT, 164, 18, UiTheme.TEXT)
