class_name NxBoard2D
extends Node2D
## The board of the battle in 2D: seen straight from above, every square a painted picture, the figures upright
## on their squares with name and HP. It draws what the screen gives it, plays the events of the battle and reports taps and the
## square under the pointer; it decides no rule.
##
## The figures are the bodies of `MonsterBody`, each rendered into a picture by a small 3D view of its own, until
## painted figures exist. A picture drawn in `_draw` must be held (`_art`): the canvas keeps no reference to it.

## The board is zoomed by `ZOOM_STEP` per turn of the wheel (the actions `camera_zoom_in`, `camera_zoom_out`), up to
## `ZOOM_MOST` times its whole view, around the pointer; `camera_drag` shifts the zoomed board.
const ZOOM_STEP := 1.15
const ZOOM_MOST := 2.5

signal cell_tapped(cell: Vector2i)
signal cell_hovered(cell: Vector2i)

const GAP := 0.03
const STEP_TIME := 0.2
const DASH_TIME := 0.12            # seconds for a square of a skill that carries its user (`dash`)
const BODY := 0.86             # size of a figure against a square
const VIEW_PX := BodyFigure.VIEW_PX
const VIEW_UNITS := BodyFigure.VIEW_UNITS
const CAM_PITCH := BodyFigure.CAM_PITCH
const LOOK_Y := BodyFigure.LOOK_Y
const GROUND_LINE := Color(0.2, 0.19, 0.17, 0.22)     # the lines between the squares, dark on the light ground
const ART_DIR := "res://battle/board/pictures/"
## The frame round the board, in pixels, and the tone laid over the painted ground, so that it sits in the lacquer: a
## warmer and darker stone.
const FRAME_WIDTH := 18.0
const GROUND_TONE := Color(0.80, 0.77, 0.67)
const PLAIN_SPAN := 7.0          # squares one picture of the plain ground lies over: the largest board, so it never repeats
const DISC_TEETH := 14            # the points of the disc under a figure of the opponent
## The looks of a board, one per region, each with its Block `block_<look>.png` and its ground
## `ground_<look>.png`; a look without a ground of its own shows `plain.png`.
const LOOKS: Array[StringName] = [&"meadow", &"snow", &"desert", &"mountain"]
## The look of a board while a battle does not know its region, and of a look without a picture.
const LOOK_DEFAULT := &"meadow"
const BLOCK_SIZE := 0.84         # the width of the picture of a Block against a square
const FLOW_SIZE := 0.8        # the picture of a Flow against a square
## The size of the figure of a Statue against that of a Copy: it is small and grey, so that a Copy stands out.
const STATUE_SIZE := 0.72
const STONE := Color(0.62, 0.58, 0.52)      # the disc under what stands and belongs to no side
const WATER := Color(0.45, 0.7, 0.9)
const MUTE := Color(0.5, 0.45, 0.38)
const GOLD := Color(0.93, 0.68, 0.16)

var battle: NxBattle
var aim := {}
var steps := {}
var inspected := -1
var side_room := Vector2.ZERO:
	set(v):
		side_room = v
		if battle != null:
			_layout()
			settle()
			refresh()

var _t := 100.0                # a square in pixels
var _origin := Vector2.ZERO
var _stage: Node2D
var _art := {}
var _frame := FretBox.make(UiTheme.LACQUER, UiTheme.BRONZE, 0.0, 0, 3.0)
var _ground: Node2D
var _top: Node2D
var _pieces: Array[Node2D] = []
var _headings := {}                # unit index -> the board direction it was last turned to
var _blocks := {}
var _hover := Vector2i(-1, -1)
var _sources := {}             # positions of the Copies whose attacks are in focus
var _notes := {}               # square -> [text, colour]
var _font: Font
var _title: Font
var _time := 0.0


func build(p_battle: NxBattle) -> void:
	battle = p_battle
	_font = UiTheme.text_font() if UiTheme.text_font() != null else ThemeDB.fallback_font
	_title = UiTheme.title_font() if UiTheme.title_font() != null else _font
	var back := CanvasLayer.new()
	back.layer = -1
	back.add_child(UiTheme.ground_rect())
	add_child(back)
	_ground = Node2D.new()
	_ground.show_behind_parent = true
	_ground.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_ground.draw.connect(_draw_ground)
	add_child(_ground)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	add_child(_stage)
	_top = Node2D.new()
	_top.z_index = 50
	_top.draw.connect(_draw_top)
	add_child(_top)
	_layout()
	refresh()


## The board is laid out in the room of the screen it stands in, which on a phone is narrower than the window
## (the camera cutout), and follows it when that room changes.
func _layout() -> void:
	var screen := get_parent() as Control
	var view := screen.size if screen != null else get_viewport().get_visible_rect().size
	if screen != null and not screen.resized.is_connected(_on_resized):
		screen.resized.connect(_on_resized)
	var room := Rect2(side_room.x + 36.0, 112.0, view.x - side_room.x - side_room.y - 72.0, view.y - 144.0)
	_t = floorf(minf(room.size.x, room.size.y) / NxBattle.SIZE)
	_origin = room.position + (room.size - Vector2.ONE * _t * NxBattle.SIZE) / 2.0
	for p: Vector2i in _blocks:
		_place_block(_blocks[p])
		(_blocks[p].get_child(0) as Node2D).queue_redraw()
		(_blocks[p] as Node2D).position = _stand(p)
	for piece in _pieces:
		if piece.get_meta(&"size") > 0.0:
			_place_sprite(piece, piece.get_meta(&"size"))
		else:
			(piece.get_meta(&"body") as SheetFigure).resize(_t)


func _on_resized() -> void:
	scale = Vector2.ONE
	position = Vector2.ZERO
	if battle != null:
		_layout()
		settle()
		refresh()


func _rect(p: Vector2i) -> Rect2:
	return Rect2(_origin + Vector2(p) * _t, Vector2.ONE * _t).grow(-GAP * _t)


func _centre(p: Vector2i) -> Vector2:
	return _origin + (Vector2(p) + Vector2(0.5, 0.5)) * _t


## Where the feet of a figure are.
func _stand(p: Vector2i) -> Vector2:
	return _centre(p) + Vector2(0, 0.2 * _t)


## The square under a point of the board's own room.
func cell_at_screen(pos: Vector2) -> Vector2i:
	var p := Vector2i(((pos - _origin) / _t).floor())
	return p if battle.inside(p) else Vector2i(-1, -1)


func focus_attack(cell: Vector2i) -> void:
	_hover = cell
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if battle == null:
		return
	# where the event lies on the board itself: the screen, and the board with it, may be moved in from the edge
	if event is InputEventScreenTouch:
		if not event.pressed:
			var c := cell_at_screen(make_input_local(event).position)
			if c.x >= 0:
				cell_tapped.emit(c)
	elif event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	elif event.is_action_pressed(&"camera_zoom_in"):
		_zoom_at(event, ZOOM_STEP)
	elif event.is_action_pressed(&"camera_zoom_out"):
		_zoom_at(event, 1.0 / ZOOM_STEP)
	elif event is InputEventMouseMotion and Input.is_action_pressed(&"camera_drag") and scale.x > 1.0:
		_shift(position + event.relative)
	elif event is InputEventMouseMotion:
		var c := cell_at_screen(make_input_local(event).position)
		if c != _hover:
			_hover = c
			cell_hovered.emit(c)
	elif event.is_action_pressed(&"battle_select"):
		var c := cell_at_screen(make_input_local(event).position)
		if c.x >= 0:
			cell_tapped.emit(c)


## Zooms the board by `factor` around the pointer, between its whole view and `ZOOM_MOST` times as large.
func _zoom_at(event: InputEvent, factor: float) -> void:
	var screen := get_parent() as CanvasItem
	var at: Vector2 = screen.make_input_local(event).position if screen != null else (event as InputEventMouse).position
	var held := (at - position) / scale.x
	scale = Vector2.ONE * clampf(scale.x * factor, 1.0, ZOOM_MOST)
	_shift(at - held * scale.x)


## Moves the zoomed board to `to`, never so far that the room of the whole view shows an empty edge.
func _shift(to: Vector2) -> void:
	var screen := get_parent() as Control
	var view := screen.size if screen != null else get_viewport().get_visible_rect().size
	position = to.clamp(view * (1.0 - scale.x), Vector2.ZERO)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()                 # the announced attacks breathe


# ---------------------------------------------------------------- figures as pictures

## Lays the picture of a Block (the paper cut away, its foot at the bottom of the picture) onto its disc.
func _place_block(holder: Node2D) -> void:
	var s: Sprite2D = holder.get_node("Sprite")
	if s.texture == null:
		return
	var px := _t * BLOCK_SIZE / s.texture.get_width()
	s.scale = Vector2.ONE * px
	s.position = Vector2(0, _t * 0.1 - s.texture.get_height() * px / 2.0)


## Lays a picture of a figure so that the feet of the figure lie on the node.
func _place_sprite(holder: Node2D, size: float) -> void:
	var s: Sprite2D = holder.get_node("Sprite")
	var px := _t * BODY * size / (VIEW_PX / VIEW_UNITS)
	s.scale = Vector2.ONE * px
	s.position = Vector2(0, -LOOK_Y * cos(deg_to_rad(CAM_PITCH)) * _t * BODY * size)


func _make_monster(u: NxUnit) -> Node2D:
	var root := Node2D.new()
	root.position = _stand(u.pos)
	root.visible = u.alive
	var base := Node2D.new()
	base.name = "Base"
	base.draw.connect(_draw_base.bind(base, u))
	root.add_child(base)
	var facing := Vector2(0, -1) if u.side == 0 else Vector2(0, 1)
	if not u.statue and not BodyFigure.has_model(u.species) and SheetFigure.has_sheet(u.species):
		var figure := SheetFigure.create(u.species, _t)
		figure.name = "Figure"
		figure.face(facing, true)
		figure.fell.connect(func() -> void: root.visible = false)
		root.add_child(figure)
		root.set_meta(&"body", figure)
		root.set_meta(&"size", 0.0)
	else:
		var look := u.look.duplicate()
		look["color"] = STONE.lightened(0.15) if u.statue else Color(look.get("color", Color(0.6, 0.6, 0.6))).lerp(MUTE, 0.28)
		var body := MonsterBody.of_look(look)          # a Statue: its monster in stone, on the plinth of its side
		var size := STATUE_SIZE if u.statue else 1.0
		body.view_yaw = deg_to_rad(BodyFigure.CAM_YAW)
		body.face(facing, true)
		body.fell.connect(func() -> void: root.visible = false)
		var view := BodyFigure.make_view()
		view.add_child(body)
		if not u.pending.is_empty():
			body.charge()
		root.add_child(view)
		root.set_meta(&"body", body)
		root.set_meta(&"size", size)
		var s := Sprite2D.new()
		s.name = "Sprite"
		s.texture = view.get_texture()
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if u.statue:
			var stone := ShaderMaterial.new()
			stone.shader = preload("res://look/figures/stone.gdshader")
			s.material = stone
			body.still()
		root.add_child(s)
		_place_sprite(root, size)
	var plate := Node2D.new()
	plate.name = "Plate"
	plate.z_index = 20
	plate.draw.connect(_draw_plate.bind(plate, u))
	root.add_child(plate)
	_stage.add_child(root)
	return root


## The figure of a monster: a `MonsterBody` or a `SheetFigure`, which move under the same names.
func _body(i: int) -> Node:
	return _pieces[i].get_meta(&"body")


## What says "something stands here": a shadow and a disc under it. Everything that takes a square has one, and
## nothing that lies on the ground has.
## `teeth`: the rim is cut into so many points; the disc of the opponent has them, so a side is known without its colour.
func _draw_disc(n: Node2D, r: float, color: Color, teeth := 0) -> void:
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	n.draw_circle(Vector2(0, 6), r * 1.08, Color(UiTheme.INK, 0.35))
	if teeth == 0:
		n.draw_circle(Vector2.ZERO, r, color)
		n.draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(UiTheme.INK, 0.8), 2.0, true)
	else:
		var rim := PackedVector2Array()
		for i in teeth * 2:
			rim.append(Vector2.from_angle(TAU * i / (teeth * 2)) * r * (1.1 if i % 2 == 0 else 0.86))
		n.draw_colored_polygon(rim, color)
		rim.append(rim[0])
		n.draw_polyline(rim, Color(UiTheme.INK, 0.8), 2.0, true)
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The disc under a figure, in the colour of its side, and a gold ring when it acts.
func _draw_base(n: Node2D, u: NxUnit) -> void:
	if not u.alive:
		return
	if u.statue:                              # a plinth of stone with a slab in the colour of its side: square where
		var w := _t * 0.78                      # everything else stands on a round disc
		var top := Rect2(-w / 2.0, -_t * 0.2, w, _t * 0.36)
		var front := Rect2(-w / 2.0, top.end.y, w, _t * 0.13)
		n.draw_rect(Rect2(front.position + Vector2(0, 5), front.size).grow(3), Color(UiTheme.INK, 0.3))
		n.draw_rect(front, STONE.darkened(0.25))
		n.draw_rect(top, STONE)
		n.draw_rect(top.grow(-_t * 0.05), UiTheme.SIDE[u.side])
		if u.side == 1:                         # the opponent's: a rim of points, as on its discs
			var inner := top.grow(-_t * 0.05)
			for k in 7:
				var x := inner.position.x + inner.size.x * (k + 0.5) / 7.0
				n.draw_colored_polygon(PackedVector2Array([Vector2(x - _t * 0.035, inner.position.y), Vector2(x + _t * 0.035, inner.position.y), Vector2(x, inner.position.y + _t * 0.05)]), STONE)
				n.draw_colored_polygon(PackedVector2Array([Vector2(x - _t * 0.035, inner.end.y), Vector2(x + _t * 0.035, inner.end.y), Vector2(x, inner.end.y - _t * 0.05)]), STONE)
		n.draw_rect(top, Color(UiTheme.INK, 0.8), false, 2.0)
		n.draw_rect(front, Color(UiTheme.INK, 0.8), false, 2.0)
		return
	var r := _t * 0.33
	_draw_disc(n, r, UiTheme.SIDE[u.side], DISC_TEETH if u.side == 1 else 0)
	if not battle.over and battle.active() == u:
		n.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		n.draw_arc(Vector2.ZERO, r * 1.3, 0.0, TAU, 48, GOLD, _t * 0.06, true)
		n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## HP at the feet of a figure, and what the aimed skill would do to it. The board shows no name: a Copy carries
## its number in a tag at the head of its HP, and so does a monster with something announced (⚡). A Statue
## carries the name of its monster in capitals.
func _draw_plate(n: Node2D, u: NxUnit) -> void:
	if not u.alive:
		return
	var w := _t * 0.8
	var top := -_t * (0.7 - 0.17)          # the feet stand 0.2 below the middle of the square
	var y := _t * 0.13
	if u.statue:                              # no HP: its Power, a diamond each
		var exposed := battle.round_no > 0 and battle.exposed(u)
		var text := u.mould.name.to_upper() + (" !" if exposed else "")
		var fs := int(_t * 0.15)
		var tw := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var under := battle.stander_at(u.pos) != null
		if under:                               # the Copy on it has the middle of the square: its Power goes to the side
			text = "!" if exposed else ""
		n.draw_string_outline(_font, Vector2(-tw / 2.0, top), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, Color(UiTheme.PAPER_LIGHT, 0.95))
		n.draw_string(_font, Vector2(-tw / 2.0, top), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTheme.SIDE[u.side].darkened(0.35))
		var pip := _t * minf(0.11, 0.6 / u.hp)      # many of them still stand on its square
		for k in u.hp:
			var at := Vector2(-_t * 0.42, top + pip * (1.2 + 2.1 * k)) if under else Vector2((k - (u.hp - 1) / 2.0) * pip * 1.5, y + pip * 0.9)
			var rim := PackedVector2Array([at + Vector2(0, -pip), at + Vector2(pip * 0.7, 0), at + Vector2(0, pip), at + Vector2(-pip * 0.7, 0)])
			n.draw_colored_polygon(rim, UiTheme.WARN if exposed else UiTheme.PAPER_LIGHT)
			rim.append(rim[0])
			n.draw_polyline(rim, UiTheme.INK, 2.0, true)
		_draw_aim_mark(n, u, top + _t * (0.2 if under else -0.02))
		return
	var tag := u.name.get_slice(" ", u.name.get_slice_count(" ") - 1)
	if not tag.is_valid_int():
		tag = ""
	if not u.pending.is_empty():
		tag += "⚡"
	var bar := Rect2(-w / 2.0, y, w, _t * 0.11)
	if tag != "":
		var ts := int(_t * 0.12)
		var pill := Rect2(bar.position, Vector2(_font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x + _t * 0.05, bar.size.y))
		bar.position.x += pill.size.x
		bar.size.x -= pill.size.x
		n.draw_rect(pill.grow(2), UiTheme.INK)
		n.draw_string(_font, Vector2(pill.position.x + _t * 0.025, y + bar.size.y - 1), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, ts, UiTheme.PAPER_LIGHT)
	n.draw_rect(bar.grow(2), UiTheme.INK)
	n.draw_rect(bar, UiTheme.PAPER_LIGHT)
	n.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(u.hp) / maxf(1.0, u.max_hp), 0.0, 1.0), bar.size.y)), UiTheme.SIDE[u.side].lerp(UiTheme.PAPER_LIGHT, 0.25))
	var hp := "%d/%d" % [u.hp, u.max_hp]
	var hs := int(_t * 0.12)
	var hw := _font.get_string_size(hp, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
	n.draw_string_outline(_font, Vector2(bar.get_center().x - hw / 2.0, y + bar.size.y - 1), hp, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, 5, Color(UiTheme.PAPER_LIGHT, 0.9))
	n.draw_string(_font, Vector2(bar.get_center().x - hw / 2.0, y + bar.size.y - 1), hp, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, UiTheme.INK)
	_draw_aim_mark(n, u, top - _t * 0.02)


## What the aimed skill would do to a figure, above it.
func _draw_aim_mark(n: Node2D, u: NxUnit, y: float) -> void:
	var mark: String = aim.get("outcomes", {}).get(u.index, "")
	if not mark.is_empty():
		var ms := int(_t * 0.19)
		var mw := _title.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms).x
		if mw > _t * 0.96:
			ms = maxi(1, int(ms * _t * 0.96 / mw))
			mw = _title.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms).x
		var at := Vector2(-mw / 2.0, y + _t * 0.3)
		n.draw_string_outline(_title, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms, 10, UiTheme.PAPER_LIGHT)
		n.draw_string(_title, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms, UiTheme.CINNABAR)


# ---------------------------------------------------------------- the events of the battle

## How a body acts out a skill event (T80): `attack` for a blow (a strike, a rush, an announced attack that acts),
## `charge` for announcing an attack, `cast` for a skill without damage.
static func _how(e: Dictionary) -> StringName:
	var kind: StringName = e.get("kind", &"")
	if e.type == "resolve" or kind in [&"strike", &"dash"] + BattleTerms.BOARD_KINDS:
		return &"attack"
	if e.type == "announce" and kind in [&"surge", &"leap"]:
		return &"charge"
	return &"cast"


func play(events: Array[Dictionary]) -> float:
	while _pieces.size() < battle.units.size():
		_pieces.append(_make_monster(battle.units[_pieces.size()]))
	var t := 0.0
	for e in events:
		var i: int = e.unit
		match e.type:
			"use", "resolve", "announce":
				var dir := Vector2(e.to - e.from)
				var blow: bool = e.type != "announce"
				var turn := _turn(i, dir)                  # it turns first, then acts
				_later(t, func() -> void: _body(i).face(dir))
				var how := _how(e)
				_later(t + turn, func() -> void:
					var body := _body(i)
					if how == &"attack":
						body.attack()
					elif how == &"charge" and body is MonsterBody:
						body.charge()
					else:
						body.cast())
				t += turn + MonsterBody.strike_time() + (0.1 if blow else 0.25)
			"move", "dash", "push":
				var from := _stand(e.from)
				var to := _stand(e.to)
				var dir := Vector2(e.to - e.from)
				var pushed: bool = e.type == "push"
				var dash: bool = e.type == "dash"          # a square of a skill that carries its user: run, not walked
				var secs := DASH_TIME if dash else STEP_TIME
				var piece := _pieces[i]
				if not pushed:
					_turn(i, dir)                          # a walk turns as it goes
				_later(t, func() -> void:
					piece.position = from
					if pushed:
						_body(i).pushed(dir, secs)
					else:
						_body(i).face(dir)
						if dash and _body(i) is MonsterBody:
							_body(i).walk(secs, true)
						else:
							_body(i).walk(secs)
					create_tween().tween_property(piece, "position", to, secs))
				t += secs
			"teleport":
				var to := _stand(e.to)
				var piece := _pieces[i]
				_later(t, func() -> void:
					piece.position = to
					_body(i).healed())
				t += 0.15
			"damage":
				var at: Vector2i = e.to
				var amount: int = e.amount
				_later(t, func() -> void:
					_body(i).hit()
					_floating(at, "−%d" % amount if amount > 0 else "0", UiTheme.CINNABAR))
				t += 0.12
			"heal":
				var at: Vector2i = battle.units[i].pos
				_later(t, func() -> void:
					_body(i).healed()
					_floating(at, "+%d" % e.amount, UiTheme.JADE))
				t += 0.12
			"hold":
				if e.get("kind", &"") == &"lapse" and _body(i) is MonsterBody:   # an announced attack came to nothing
					_later(t, func() -> void: _body(i).uncharge())
				elif e.get("kind", &"") == &"turned":            # it faces the way its attack now goes
					var dir := Vector2(e.to - e.from)
					_later(t, func() -> void: _body(i).face(dir))
			"fall":
				_later(t, func() -> void: _body(i).defeated())
				t += 0.3
	return t


## Notes that unit `i` turns to `dir` and says how many seconds a model or body needs for it before it acts
## (`MonsterBody.turn_time`); a paper figure needs none.
func _turn(i: int, dir: Vector2) -> float:
	if dir.length_squared() < 0.001:
		return 0.0
	var from: Vector2 = _headings.get(i, Vector2(0, -1) if battle.units[i].side == 0 else Vector2(0, 1))
	_headings[i] = dir
	var body := _body(i) as MonsterBody
	return MonsterBody.turn_time(from, dir, body.view_yaw) if body != null else 0.0


func _later(seconds: float, what: Callable) -> void:
	if seconds <= 0.0:
		what.call()
	else:
		var tw := create_tween()
		tw.tween_interval(seconds)
		tw.tween_callback(what)


func _floating(p: Vector2i, text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.z_index = 60
	l.add_theme_font_override("font", _title)
	l.add_theme_font_size_override("font_size", int(_t * 0.3))
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
	l.add_theme_constant_override("outline_size", 10)
	add_child(l)
	l.position = _centre(p) + Vector2(-_t * 0.2, -_t * 1.0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - _t * 0.5, 0.9).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)


# ---------------------------------------------------------------- what lies on the board now

func refresh() -> void:
	if battle == null:
		return
	while _pieces.size() < battle.units.size():
		_pieces.append(_make_monster(battle.units[_pieces.size()]))
	for y in NxBattle.SIZE:
		for x in NxBattle.SIZE:
			var p := Vector2i(x, y)
			var is_block := battle.inside(p) and battle.ground(p) == NxBattle.BLOCK
			if is_block and not _blocks.has(p):
				var holder := Node2D.new()
				var base := Node2D.new()
				base.draw.connect(_draw_disc.bind(base, _t * 0.36, STONE))
				holder.add_child(base)
				var s := Sprite2D.new()
				s.name = "Sprite"
				s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				holder.add_child(s)
				holder.position = _stand(p)
				_stage.add_child(holder)
				_blocks[p] = holder
			if is_block:                          # a Block that was moved here may have another look
				((_blocks[p] as Node2D).get_node("Sprite") as Sprite2D).texture = _block_picture(battle.look(p))
				_place_block(_blocks[p])
			if _blocks.has(p):
				(_blocks[p] as Node2D).visible = is_block
	for i in _pieces.size():
		var piece := _pieces[i]
		if battle.units[i].statue:      # a ghost, all but gone under who stands on it
			(piece.get_node("Sprite") as Node2D).modulate.a = 0.55 if battle.stander_at(battle.units[i].pos) == null else 0.15
		(piece.get_node("Base") as Node2D).queue_redraw()
		(piece.get_node("Plate") as Node2D).queue_redraw()
	queue_redraw()
	_ground.queue_redraw()
	_top.queue_redraw()


func settle() -> void:
	for u in battle.units:
		if u.alive:
			_pieces[u.index].position = _stand(u.pos)


func _hatch(r: Rect2, color: Color) -> void:
	var s := r.size.x
	var gap := s / 5.0
	var c := gap * 0.5
	while c < 2.0 * s:
		var a := Vector2(maxf(0.0, c - s), minf(c, s))
		var b := Vector2(minf(c, s), maxf(0.0, c - s))
		draw_line(r.position + a, r.position + b, color, _t * 0.05, true)
		c += gap
	draw_rect(r, Color(color, minf(1.0, color.a + 0.25)), false, _t * 0.045)


## A light mark: a broken frame, so that it is told from the hatching of a heavy one.
func _light(r: Rect2, color: Color) -> void:
	draw_rect(r, Color(color, 0.12))
	var corners := [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]
	for k in 4:
		draw_dashed_line(corners[k], corners[(k + 1) % 4], color, _t * 0.04, _t * 0.11)


## The way a Flow will lie, at the side it points to.
func _arrow(r: Rect2, d: Vector2, color: Color) -> void:
	var tip := r.get_center() + d * _t * 0.42
	var side := Vector2(-d.y, d.x) * _t * 0.13
	var head := PackedVector2Array([tip, tip - d * _t * 0.16 + side, tip - d * _t * 0.16 - side])
	draw_colored_polygon(head, color)
	head.append(tip)
	draw_polyline(head, UiTheme.INK, 1.5, true)


## A Copy with its own attack takes priority over attacks passing through its square.
static func attack_sources(b: NxBattle, cell: Vector2i) -> Dictionary:
	var sources := {}
	if not b.inside(cell):
		return sources
	var hovered := b.unit_at(cell)
	if hovered != null and not hovered.pending.is_empty():
		sources[cell] = true
		return sources
	for u in b.units:
		if u.alive and not u.pending.is_empty() and (cell in b.pending_area(u) or cell in b.pending_light(u)):
			sources[u.pos] = true
	return sources


func _draw() -> void:
	if battle == null:
		return
	# the plate the squares lie on
	var n := NxBattle.SIZE
	var arrows := {}                         # the way a Flow will lie that an attack leaves
	var lights := [{}, {}]                   # light marks: Copies alone, 1 damage
	var threats := [{}, {}]
	var dimmed := [{}, {}]
	_sources = attack_sources(battle, _hover)
	for u in battle.units:
		if not u.alive:
			continue
		if not u.pending.is_empty():
			if not _sources.is_empty() and not _sources.has(u.pos):
				for c in battle.pending_area(u) + battle.pending_light(u):
					dimmed[u.side][c] = true
				continue
			var card := battle.pending_card(u)
			var text := ("%d" % battle.skill_damage(u, card)) if int(card.damage) > 0 else ""
			if int(card.push) != 0:
				text += "»" if int(card.push) > 0 else "«"
			for c in battle.pending_area(u):
				threats[u.side][c] = (threats[u.side][c] + "+" + text) if threats[u.side].has(c) else text
			if card.also in [&"flowon", &"flow"]:
				for c in battle.flow_cells(u, card, int(u.pending.dir)):
					arrows[c] = [Vector2(NxBattle.DIRS[int(u.pending.dir) if card.also == &"flowon" else (int(u.pending.dir) + 2) % 4]), UiTheme.SIDE[u.side]]
			for c in battle.pending_light(u):
				lights[u.side][c] = maxi(lights[u.side].get(c, 0), NxBattle.LIGHT_DAMAGE)
	for bolt in battle.bolts:
		for c: Vector2i in bolt.cells:
			if not _sources.is_empty():
				dimmed[bolt.side][c] = true
				continue
			var text := "%d⚡" % int(bolt.damage)
			threats[bolt.side][c] = (threats[bolt.side][c] + "+" + text) if threats[bolt.side].has(c) else text
	var aimed := {}
	for cells: Array in aim.get("dirs", []):
		for c: Vector2i in cells:
			aimed[c] = Color(UiTheme.OCHRE, 0.28)
	for c: Vector2i in aim.get("light", []):
		aimed[c] = Color(GOLD, 0.3)
	for c: Vector2i in aim.get("cells", []):
		aimed[c] = Color(GOLD, 0.6)
	_notes.clear()
	var pulse := 0.8 + 0.2 * sin(_time * 4.0)
	for y in n:
		for x in n:
			var p := Vector2i(x, y)
			if not battle.inside(p):
				continue
			var r := _rect(p)
			if aimed.has(p):
				draw_rect(r.grow(-2), aimed[p])
			var note := ""
			var note_color: Color = UiTheme.INK
			for side in 2:
				var col: Color = UiTheme.SIDE[side]
				if dimmed[side].has(p):
					_hatch(r.grow(-0.06 * _t), Color(col, 0.14))
				if not _sources.is_empty() and (threats[side].has(p) or lights[side].has(p)):
					draw_rect(r.grow(-3), Color(GOLD, 0.85), false, 3.0)
				if threats[side].has(p):
					_hatch(r.grow(-(0.02 + 0.07 * side) * _t), Color(col, 0.62 * pulse))
					if threats[side][p] != "":
						note += ("  " if note != "" else "") + threats[side][p]
						note_color = col.darkened(0.2)
				if lights[side].has(p):
					_light(r.grow(-(0.05 + 0.07 * side) * _t), Color(col, 0.75 * pulse))
					note += ("  " if note != "" else "") + "·%d·" % lights[side][p]
					note_color = col.darkened(0.2)
			if not battle.seal.is_empty() and p in (battle.seal.cells as Array):      # the Seal: a red stamp on the ground
				var stamp := r.grow(-0.09 * _t)
				draw_rect(stamp, Color(UiTheme.CINNABAR, 0.16))
				draw_rect(stamp, Color(UiTheme.CINNABAR, 0.9), false, maxf(2.0, _t * 0.035))
				draw_arc(r.get_center(), _t * 0.3, 0.0, TAU, 40, Color(UiTheme.CINNABAR, 0.8), maxf(2.0, _t * 0.03), true)
			if arrows.has(p):
				_arrow(r, arrows[p][0], Color(arrows[p][1], 0.9))
			if steps.has(p):
				draw_circle(r.get_center(), _t * 0.13, UiTheme.OCHRE)
				draw_arc(r.get_center(), _t * 0.13, 0.0, TAU, 32, UiTheme.INK, 2.0, true)
				if steps[p].get("movement", 0) > 0:
					note = "1 M" if steps[p].cost == 0 else "1 M + %d AP" % steps[p].cost
					note_color = UiTheme.JADE.darkened(0.2)
				elif steps[p].cost == 0:
					note = "free"
					note_color = UiTheme.JADE.darkened(0.2)
				elif steps[p].cost > 1:
					note = "%d AP" % steps[p].cost
					note_color = UiTheme.OCHRE.darkened(0.2)
			if note != "":
				_notes[p] = [note, note_color, steps.has(p)]
	var moves: Dictionary = aim.get("moves", {})
	for i: int in moves:
		draw_set_transform(_stand(moves[i]), 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, _t * 0.36, 0.0, TAU, 40, UiTheme.INK, _t * 0.06, true)
		draw_set_transform(Vector2.ZERO)
	_top.queue_redraw()


## The plate and the ground of the board: one sheet of paper under all squares, the squares as thin lines on it.
func _draw_ground() -> void:
	var n := NxBattle.SIZE
	var g := _ground
	var sheet := Rect2(_origin, Vector2.ONE * _t * n)
	g.draw_style_box(_frame, sheet.grow(FRAME_WIDTH))
	var own := "ground_" + String(battle.board_look if battle.board_look != &"" else LOOK_DEFAULT)
	var has_own := ResourceLoader.exists(ART_DIR + own + ".png")
	var tex := _picture(own if has_own else "plain")
	g.draw_texture_rect_region(tex, sheet, Rect2(Vector2.ZERO, Vector2(tex.get_size()) * n / PLAIN_SPAN), Color.WHITE if has_own else GROUND_TONE)
	if battle.edge_round() > 0 and battle.edge_round() - battle.round_no <= 1:
		for y in n:
			for x in n:
				if battle.on_edge(Vector2i(x, y)):
					g.draw_rect(Rect2(_origin + Vector2(x, y) * _t, Vector2.ONE * _t), Color(UiTheme.INK, 0.28))
	for y in n:
		for x in n:
			if _is_flow(Vector2i(x, y)):
				_draw_flow(Vector2i(x, y))
	var line := GROUND_LINE
	for k in range(1, n):
		g.draw_line(_origin + Vector2(k * _t, 0), _origin + Vector2(k * _t, n * _t), line, maxf(1.5, _t * 0.014), true)
		g.draw_line(_origin + Vector2(0, k * _t), _origin + Vector2(n * _t, k * _t), line, maxf(1.5, _t * 0.014), true)
	g.draw_rect(sheet, Color(UiTheme.INK, 0.85), false, 3.0)


## The picture of the Block of `look` (a region); a look without a picture, and a board without a look, take
## `LOOK_DEFAULT`.
func _block_picture(look: StringName) -> Texture2D:
	var name := String(look) if look != &"" and ResourceLoader.exists(ART_DIR + "block_" + String(look) + ".png") else String(LOOK_DEFAULT)
	return _picture("block_" + name)


func _picture(name: String) -> Texture2D:
	if not _art.has(name):
		_art[name] = load(ART_DIR + name + ".png")
	return _art[name]


func _is_flow(p: Vector2i) -> bool:
	return battle.inside(p) and battle.ground(p) >= NxBattle.FLOW_N and battle.ground(p) <= NxBattle.FLOW_W


## A Flow: its picture (`flow.png`, pointing north) turned the way it carries; without one, a sweep of the
## brush drawn here: three strokes set in thin and pale and swell toward the front, the middle one ahead of the
## others and ending in a head.
func _draw_flow(p: Vector2i) -> void:
	var g := _ground
	var d := Vector2(NxBattle.DIRS[battle.ground(p) - NxBattle.FLOW_N])
	if ResourceLoader.exists(ART_DIR + "flow.png"):
		var pic := _picture("flow")
		var size := Vector2(pic.get_size()) * (_t * FLOW_SIZE / maxf(pic.get_width(), pic.get_height()))
		g.draw_set_transform(_centre(p), d.angle() + PI / 2.0)
		g.draw_texture_rect(pic, Rect2(-size / 2.0, size), false)
		g.draw_set_transform(Vector2.ZERO)
		return
	var side := Vector2(-d.y, d.x)
	var c := _centre(p)
	var bend := 0.05 if (p.x + p.y) % 2 == 0 else -0.05
	for k in 3:
		var mid := k == 1
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		var colors := PackedColorArray()
		for i in 13:
			var f := i / 12.0
			var along := lerpf(-0.44, 0.24, f) if mid else lerpf(-0.4, 0.14, f)
			var at := c + (d * along + side * ((k - 1) * 0.25 + bend * sin(f * PI))) * _t
			var w := _t * 0.05 * (0.2 + 0.8 * f) * (1.0 if mid else 1.0 - smoothstep(0.8, 1.0, f) * 0.85)
			left.append(at + side * w)
			right.append(at - side * w)
			colors.append(Color(WATER, 0.08 + 0.72 * f))
		right.reverse()
		var back := colors.duplicate()
		back.reverse()
		g.draw_polygon(left + right, colors + back)
	var tip := c + d * _t * 0.42
	var head := PackedVector2Array([tip, tip - (d * 0.23 - side * 0.2) * _t, tip - d * _t * 0.13, tip - (d * 0.23 + side * 0.2) * _t])
	g.draw_colored_polygon(head, Color(WATER, 0.8))
	g.draw_polyline(head + PackedVector2Array([tip]), Color(WATER, 0.8), 1.5, true)


## What a square says, above the figures.
func _draw_top() -> void:
	for p: Vector2i in _sources:
		_top.draw_rect(_rect(p).grow(-3), UiTheme.INK, false, 6.0)
		_top.draw_rect(_rect(p).grow(-3), GOLD, false, 3.0)
	for p: Vector2i in _notes:
		var text: String = _notes[p][0]
		var fs := int(_t * 0.21)
		var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at := _rect(p).position + Vector2((_rect(p).size.x - w) / 2.0, _t * (0.3 if _notes[p][2] else 0.52))
		_top.draw_string_outline(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 9, Color(UiTheme.PAPER_LIGHT, 0.95))
		_top.draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _notes[p][1])
