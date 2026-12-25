extends Control
## The smithing puzzle to try (a prototype, task T88; rules in `smithing_rules.gd`): choose a blank and a material,
## `inner_place` lays the piece, `inner_rotate` turns it, `inner_remove` takes one out; a full blank is forged. What
## was found stands in the forge book until the game is closed; nothing is kept and nothing costs.

const CELL := 120.0

## The patterns found, by name.
static var _found := {}

var _blank := 0
var _material := 0
var _turns := 0
## The pieces laid, each {material, squares, bent, shard}.
var _pieces: Array[Dictionary] = []
## The preparations: whether the chosen piece is bent, the material split into shards (-1 none), whether a click mutes,
## the muted squares; and whether the chosen one is a shard of the split material.
var _bent := false
var _split := -1
var _muting := false
var _muted: Array[Vector2i] = []
var _shard := false
var _board: Control
var _materials_box: VBoxContainer
var _book: RichTextLabel
var _state: Label
var _result: Label
var _forge: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	var paper := UiTheme.ground_rect()
	add_child(paper)
	var pause := PauseMenu.new()
	add_child(pause)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 32)
	margin.add_child(columns)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(360, 0)
	left.add_theme_constant_override("separation", 6)
	columns.add_child(left)
	var blanks := HBoxContainer.new()
	left.add_child(blanks)
	for i in SmithingRules.BLANKS.size():
		_button(blanks, SmithingRules.BLANKS[i].name, _choose_blank.bind(i))
	_materials_box = VBoxContainer.new()
	_materials_box.add_theme_constant_override("separation", 4)
	left.add_child(_materials_box)

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 14)
	columns.add_child(middle)
	_text(middle, "Each feeds the next (vein):  Wood → Fire → Earth → Metal → Water → Wood.\nAny other two that touch crack.  Fill the whole blank, then forge.\n%s lays a piece, %s turns it, %s takes one out." % [
			UiTheme.key_text(&"inner_place"), UiTheme.key_text(&"inner_rotate"), UiTheme.key_text(&"inner_remove")])
	_board = Control.new()
	_board.custom_minimum_size = Vector2(3, 3) * CELL
	_board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_board.draw.connect(_draw_board)
	_board.gui_input.connect(_board_input)
	_board.mouse_exited.connect(_board.queue_redraw)
	middle.add_child(_board)
	_state = _text(middle, "")
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_child(actions)
	_forge = _button(actions, "Forge", _strike)
	_button(actions, "Clear", _clear)
	_button(actions, "Main menu", func() -> void: PauseMenu.to_main_menu(get_tree()))
	_result = _text(middle, "")

	_book = RichTextLabel.new()
	_book.bbcode_enabled = true
	_book.custom_minimum_size = Vector2(430, 0)
	columns.add_child(_book)
	_choose_blank(0)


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


func _choose_blank(i: int) -> void:
	_blank = i
	_clear()
	_book_text()


func _clear() -> void:
	_pieces.clear()
	_muted.clear()
	_split = -1
	_bent = false
	_muting = false
	_shard = false
	_result.text = ""
	_refresh()


## The pieces of material `m` not yet laid.
func _left(m: int) -> int:
	return SmithingRules.STOCK - _pieces.filter(func(p: Dictionary) -> bool: return p.material == m and not p.shard).size() \
			- (1 if _split == m else 0)


## The shards of the split material not yet laid.
func _shards() -> int:
	if _split < 0:
		return 0
	return (SmithingRules.MATERIALS[_split].cells as Array).size() \
			- _pieces.filter(func(p: Dictionary) -> bool: return p.shard).size()


func _bend_used() -> bool:
	return _pieces.any(func(p: Dictionary) -> bool: return p.bent)


## The squares of the piece in hand, not turned.
func _form() -> Array:
	return [Vector2i(0, 0)] if _shard else SmithingRules.form(_material, _bent)


## Square -> element without the muted squares: what veins and cracks are read from.
func _sounding() -> Dictionary:
	var out := _cells()
	for c in _muted:
		out.erase(c)
	return out


## Square -> element of what lies in the blank.
func _cells() -> Dictionary:
	var out := {}
	for p in _pieces:
		for c: Vector2i in p.squares:
			out[c] = SmithingRules.MATERIALS[p.material].element
	return out


func _refresh() -> void:
	for c in _materials_box.get_children():
		c.queue_free()
	for m in SmithingRules.MATERIALS.size():
		_material_button(m, false)
	if _split >= 0 and _shards() > 0:
		_material_button(_split, true)
	_text(_materials_box, "Preparations, one each:")
	var row := HBoxContainer.new()
	_materials_box.add_child(row)
	for i in SmithingRules.PREPARATIONS.size():
		var prep: Dictionary = SmithingRules.PREPARATIONS[i]
		var b := _button(row, "%s\n%s" % [prep.name, prep.element], _prepare.bind(i))
		b.tooltip_text = prep.effect
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		match i:
			SmithingRules.BEND:
				b.button_pressed = _bent
				b.disabled = _bend_used() or _shard or (SmithingRules.MATERIALS[_material].cells as Array).size() < 2
			SmithingRules.SPLIT:
				b.button_pressed = _split >= 0
				# undone only while no shard lies; else the chosen piece must have more than a square and be there
				b.disabled = _pieces.any(func(p: Dictionary) -> bool: return p.shard) if _split >= 0 \
						else (SmithingRules.MATERIALS[_material].cells as Array).size() < 2 or _left(_material) == 0
			SmithingRules.MUTE:
				b.button_pressed = _muting
	var cells := _cells()
	var free := SmithingRules.squares(SmithingRules.BLANKS[_blank]).size() - cells.size()
	_forge.disabled = free > 0
	var result := SmithingRules.read(_sounding())
	var chain: Array = result.chain
	_state.text = "%d squares free · %d cracks · longest vein: %s" % [free, result.cracks.size(),
			_chain_text(chain) if chain.size() > 1 else "none"]
	_board.queue_redraw()


func _material_button(m: int, shard: bool) -> void:
	var def: Dictionary = SmithingRules.MATERIALS[m]
	var chosen := m == _material and shard == _shard
	var count := _shards() if shard else _left(m)
	var b := _button(_materials_box, "", func() -> void:
		_material = m
		_shard = shard
		_bent = false
		_muting = false
		_turns = 0
		_refresh())
	b.custom_minimum_size = Vector2(0, 50)
	b.toggle_mode = true
	b.button_pressed = chosen and not _muting
	b.disabled = count == 0
	b.text = "          %s%s · %s  ×%d" % ["Shard of " if shard else "", def.name,
			SmithingRules.ELEMENT_NAMES[def.element], count]
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var icon := Control.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(10, 8)
	var cells: Array = [Vector2i(0, 0)] if shard else SmithingRules.form(m, _bent and chosen)
	var squares := SmithingRules.shape(cells, _turns if chosen else 0)
	icon.draw.connect(func() -> void:
		var low := 0
		for s in squares:
			low = mini(low, s.x)
		for s in squares:
			var at := Vector2(s - Vector2i(low, 0)) * 11.0
			icon.draw_rect(Rect2(at, Vector2(10, 10)), SmithingRules.ELEMENT_COLORS[def.element]))
	b.add_child(icon)


func _prepare(i: int) -> void:
	match i:
		SmithingRules.BEND:
			_bent = not _bent
			_muting = false
		SmithingRules.SPLIT:
			if _split >= 0:
				_split = -1
				_shard = false
			else:
				_split = _material
				_shard = true
				_bent = false
			_muting = false
		SmithingRules.MUTE:
			_muting = not _muting
	_refresh()


func _chain_text(chain: Array) -> String:
	return " → ".join(PackedStringArray(chain.map(func(e: int) -> String: return SmithingRules.ELEMENT_NAMES[e])))


## The square under the pointer on the board.
func _hovered() -> Vector2i:
	return Vector2i((_board.get_local_mouse_position() / CELL).floor())


## The squares the chosen piece would take, or none if it does not fit.
func _fit(at: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _muting or (_shards() if _shard else _left(_material)) == 0:
		return out
	var open := SmithingRules.squares(SmithingRules.BLANKS[_blank])
	var cells := _cells()
	for s in SmithingRules.shape(_form(), _turns):
		var c := at + s
		if not open.has(c) or cells.has(c):
			out.clear()
			return out
		out.append(c)
	return out


func _board_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_board.queue_redraw()
	elif event.is_action_pressed(&"inner_place") and _muting:
		var c := _hovered()
		if _muted.has(c):
			_muted.erase(c)
		elif _cells().has(c):
			_muted = [c]
		_result.text = ""
		_refresh()
	elif event.is_action_pressed(&"inner_place"):
		var squares := _fit(_hovered())
		if not squares.is_empty():
			_pieces.append({material = _material, squares = squares, bent = _bent, shard = _shard})
			_bent = false
			if _shard and _shards() == 0:
				_shard = false
			_result.text = ""
			_refresh()
	elif event.is_action_pressed(&"inner_remove"):
		var c := _hovered()
		for i in _pieces.size():
			if (_pieces[i].squares as Array).has(c):
				for gone: Vector2i in _pieces[i].squares:
					_muted.erase(gone)
				_pieces.remove_at(i)
				_result.text = ""
				_refresh()
				break


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inner_rotate"):
		_turns = (_turns + 1) % 4
		_refresh()


func _draw_board() -> void:
	for c in SmithingRules.squares(SmithingRules.BLANKS[_blank]):
		var r := Rect2(Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-3)
		_board.draw_rect(r, UiTheme.PAPER_SHADE)
		_board.draw_rect(r, UiTheme.INK_SOFT, false, 2.0)
	var font := UiTheme.text_font(600)
	for p in _pieces:
		var def: Dictionary = SmithingRules.MATERIALS[p.material]
		var color: Color = SmithingRules.ELEMENT_COLORS[def.element]
		for c: Vector2i in p.squares:
			var r := Rect2(Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-7)
			_board.draw_rect(r, color)
			# joined to the other squares of the same piece
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				if (p.squares as Array).has(c + d):
					_board.draw_rect(Rect2(r.position + Vector2(d) * (CELL - 14.0), r.size).grow_individual(0, 0, 0, 0), color)
			_board.draw_string(font, Vector2(c) * CELL + Vector2(14, 34), SmithingRules.ELEMENT_NAMES[def.element],
					HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	for c in _muted:
		var r := Rect2(Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-7)
		_board.draw_rect(r, Color(0.14, 0.05, 0.24, 0.75))
		_board.draw_string(font, Vector2(c) * CELL + Vector2(14, CELL - 18), "mute", HORIZONTAL_ALIGNMENT_LEFT, -1, 20,
				Color.WHITE)
	var result := SmithingRules.read(_sounding())
	for e: Array in result.veins:
		var a := (Vector2(e[0]) + Vector2(0.5, 0.5)) * CELL
		var b := (Vector2(e[1]) + Vector2(0.5, 0.5)) * CELL
		var from := a.lerp(b, 0.28)
		var to := a.lerp(b, 0.72)
		var back := (from - to).normalized() * 16.0
		for line: Array in [[UiTheme.INK, 11.0], [Color(1.0, 0.86, 0.35), 6.0]]:
			_board.draw_line(from, to, line[0], line[1])
			_board.draw_line(to, to + back.rotated(0.6), line[0], line[1])
			_board.draw_line(to, to + back.rotated(-0.6), line[0], line[1])
	for e: Array in result.cracks:
		var mid := (Vector2(e[0]) + Vector2(e[1]) + Vector2.ONE) * CELL / 2.0
		var along := Vector2(e[1] - e[0]).orthogonal()
		var across := Vector2(e[1] - e[0])
		var points := PackedVector2Array()
		for i in 7:
			points.append(mid + along * (i - 3) * 14.0 + across * (7.0 if i % 2 == 0 else -7.0))
		_board.draw_polyline(points, UiTheme.INK, 9.0)
		_board.draw_polyline(points, UiTheme.CINNABAR, 5.0)
	var ghost := _fit(_hovered())
	for c in ghost:
		var color: Color = SmithingRules.ELEMENT_COLORS[SmithingRules.MATERIALS[_material].element]
		_board.draw_rect(Rect2(Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-7), Color(color, 0.5))


func _strike() -> void:
	var blank: Dictionary = SmithingRules.BLANKS[_blank]
	var cells := _sounding()
	var result := SmithingRules.read(cells)
	var p := SmithingRules.pattern(blank, result, cells)
	var quality := SmithingRules.quality(result.cracks.size())
	if p.is_empty():
		var chain: Array = result.chain
		_result.text = "A plain piece: no pattern woke.\n" + ("The vein breaks after %s." % _chain_text(chain)
				if chain.size() > 1 else "Nothing in it feeds anything.")
		return
	var new := not _found.has(p.name)
	_found[p.name] = true
	_result.text = "%s%s %s: %s." % ["New in your forge book!\n" if new else "", quality, p.name, p.effect]
	_book_text()


func _book_text() -> void:
	var blank: Dictionary = SmithingRules.BLANKS[_blank]
	var t := "[font_size=28]Forge Book · %s[/font_size]\n\n" % blank.name
	for p: Dictionary in blank.patterns:
		if _found.has(p.name):
			var how: String = _chain_text(p.vein) if p.has("vein") else "two cracks of %s and %s" % [
					SmithingRules.ELEMENT_NAMES[p.clash[0]], SmithingRules.ELEMENT_NAMES[p.clash[1]]]
			t += "[b]%s[/b] · %s\n%s\n\n" % [p.name, p.effect, how]
		else:
			t += "[b]???[/b]\n[i]“%s”[/i]\n\n" % p.hint
	_book.text = t
