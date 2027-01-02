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
## How a square is divided, in squares from its upper edge: where feet and discs stand, the HP of a Copy (`BAR`; higher where a Statue
## lies under it, `BAR_RAISED`, as the front of the plinth below it shows the Power), the plinth of a Statue (`SLAB` its top, `FRONT` its
## front). Every figure is fitted into its square (`FigureRoom`): nothing that stands reaches into another one.
const FEET := 0.74
const BAR := 0.85
const BAR_RAISED := 0.745
const SLAB := Vector2(0.52, 0.86)
const FRONT := Vector2(0.86, 0.975)
const COPY_ROOM := Rect2(0.02, 0.02, 0.96, 0.88)
const FLOAT_ROOM := Rect2(0.02, 0.02, 0.96, 0.78)       # what floats keeps some air under it
const STATUE_ROOM := Rect2(0.1, 0.17, 0.8, 0.66)        # its name stands above it
## The signs of what is in force on a Copy stand under each other at the left edge of its square, beside the figure and above its HP:
## the middle of the first and the way to the next, in squares.
const STATES := Vector2(-0.4, 0.11)
const STATE_STEP := 0.165
const BODY := 0.86             # the most a unit of a body measures against a square
const VIEW_PX := BodyFigure.VIEW_PX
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
const THORNS := 12                # the points of the ring round a figure with Thorns or Barbs
## The sign of what an aimed Surge does to an enemy as it is announced (`NxBattle.announce_reach`).
const ANNOUNCE_SIGNS := {"push": &"push", "pull": &"pull", "hold": &"hindering", "slow": &"hindering", "turn": &"hindering"}
## The looks of a board, one per region, each with its Block `block_<look>.png` and its ground
## `ground_<look>.png`; a look without a ground of its own shows `plain.png`.
const LOOKS: Array[StringName] = [&"meadow", &"snow", &"desert", &"mountain"]
## The look of a board while a battle does not know its region, and of a look without a picture.
const LOOK_DEFAULT := &"meadow"
const BLOCK_SIZE := 0.84         # the width of the picture of a Block against a square
## The depth round what is left of the board, and how long a ring takes to break and sink.
const DEPTH := Color(0.045, 0.06, 0.058)
const FALL_TIME := 1.1
const FLOW_SIZE := 0.8        # the picture of a Flow against a square
## The size of the figure of a Statue against that of a Copy: it is small and grey, so that a Copy stands out.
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
var _glow := ShaderMaterial.new()      # the line of light round who acts
var _frame := FretBox.make(UiTheme.LACQUER, UiTheme.BRONZE, 0.0, 0, 3.0)
var _ground: Node2D
var _rings := 0                # how many rings the ground shows as fallen
var _fall_due := false         # a ring has fallen in the battle and waits for its moment in `play`
var _falling := 2.0            # how far the last ring has sunk, 0 … 1; above: nothing falls
var _top: Node2D
var _pieces: Array[Node2D] = []
var _headings := {}                # unit index -> the board direction it was last turned to
var _blocks := {}
var _hover := Vector2i(-1, -1)
var _named := Vector2i(-1, -1)      # the square pointed at when the names were last drawn
var _sources := {}             # positions of the Copies whose attacks are in focus
var _dots: Array[Vector2i] = []   # squares to step on where a Statue stands
var _notes := {}               # square -> [text, colour]
var _font: Font
var _title: Font
var _time := 0.0


func build(p_battle: NxBattle) -> void:
	battle = p_battle
	_glow.shader = preload("res://battle/board/active_figure.gdshader")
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
	_rings = battle.rings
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
		_place_figure(piece)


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
	return _centre(p) + Vector2(0, (FEET - 0.5) * _t)


## A height in a square (`FEET`, `BAR` …) as seen from the node of a figure, in pixels.
func _y(part: float) -> float:
	return (part - FEET) * _t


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
	if _falling <= 1.0:
		_falling += delta / FALL_TIME
		_ground.queue_redraw()
	if _hover != _named:
		_named = _hover
		for i in _pieces.size():
			if battle.units[i].statue:
				(_pieces[i].get_node("Plate") as Node2D).queue_redraw()
	var breath := 0.5 + 0.5 * sin(_time * 5.0)
	for i in _pieces.size():       # and who acts glows
		var now := _acts(battle.units[i])
		var mark: Node2D = _pieces[i].get_node("Turn")
		mark.visible = now
		mark.modulate.a = 0.75 + 0.25 * breath
		var s := _pieces[i].get_node_or_null("Sprite") as Sprite2D
		if s != null and not battle.units[i].statue:
			s.material = _glow if now else null
	_glow.set_shader_parameter("strength", 0.75 + 0.25 * breath)


## Whether it is the turn of `u`.
func _acts(u: NxUnit) -> bool:
	return u.alive and not battle.over and battle.round_no > 0 and battle.active() == u


# ---------------------------------------------------------------- figures as pictures

## Lays the picture of a Block (the paper cut away, its foot at the bottom of the picture) onto its disc.
func _place_block(holder: Node2D) -> void:
	var s: Sprite2D = holder.get_node("Sprite")
	if s.texture == null:
		return
	var px := _t * BLOCK_SIZE / s.texture.get_width()
	s.scale = Vector2.ONE * px
	s.position = Vector2(0, _t * 0.1 - s.texture.get_height() * px / 2.0)


## Lays the picture of a figure into its square, as large as it has room there. One that raises itself while its attack waits is a little
## smaller then; `slow`: it comes to that in a moment.
func _place_figure(piece: Node2D, slow := false) -> void:
	var room: Dictionary = piece.get_meta(&"waiting" if piece.get_meta(&"waits", false) else &"room")
	var size := minf(room.size, BODY) * _t
	var feet := _y(room.feet)
	if piece.get_meta(&"body") is SheetFigure:
		var figure: SheetFigure = piece.get_meta(&"body")
		figure.resize(size)
		figure.position.y = feet
		return
	var s: Sprite2D = piece.get_node("Sprite")
	var to := Vector2.ONE * size * float(piece.get_meta(&"units")) / VIEW_PX
	var at := Vector2(0, feet - LOOK_Y * cos(deg_to_rad(CAM_PITCH)) * size)
	if not slow:
		s.scale = to
		s.position = at
	elif not s.scale.is_equal_approx(to):
		var tw := create_tween().set_parallel()
		tw.tween_property(s, "scale", to, 0.2)
		tw.tween_property(s, "position", at, 0.2)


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
		root.set_meta(&"room", {size = 0.68, feet = FEET})
		root.set_meta(&"waiting", {size = 0.68, feet = FEET})
	else:
		var look := u.look.duplicate()
		look["color"] = STONE.lightened(0.15) if u.statue else Color(look.get("color", Color(0.6, 0.6, 0.6))).lerp(MUTE, 0.28)
		var body := MonsterBody.of_look(look)          # a Statue: its monster in stone, on the plinth of its side
		var reach := FigureRoom.of(u.species)
		var space := STATUE_ROOM if u.statue else FLOAT_ROOM if float(reach[2]) < 0.0 else COPY_ROOM
		var units := maxf(BodyFigure.VIEW_UNITS, 2.0 * (maxf(float(reach.max()), float(FigureRoom.of(u.species, true).max())) + 0.1))     # a large one in a wider view, not cut off
		body.view_yaw = deg_to_rad(BodyFigure.CAM_YAW)
		body.face(facing, true)
		body.fell.connect(func() -> void: root.visible = false)
		var view := BodyFigure.make_view(CAM_PITCH, BodyFigure.CAM_YAW, VIEW_PX, units)
		view.add_child(body)
		if not u.pending.is_empty():
			body.charge()
		root.add_child(view)
		root.set_meta(&"body", body)
		root.set_meta(&"units", units)
		root.set_meta(&"room", FigureRoom.fit(u.species, space, FEET))
		root.set_meta(&"waiting", FigureRoom.fit(u.species, space, FEET, true))
		root.set_meta(&"waits", not u.pending.is_empty())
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
	_place_figure(root)
	var turn := Node2D.new()
	turn.name = "Turn"
	turn.z_index = 19
	turn.visible = false
	turn.draw.connect(_draw_turn.bind(turn))
	root.add_child(turn)
	var plate := Node2D.new()
	plate.name = "Plate"
	plate.z_index = 20
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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
	draw_disc(n, r, color, teeth)


## The drawing of the signs, each on its own: the board draws with them, and so does the help (`BattleHelp.board_signs`), which shows
## them at the size of a square `t`. What stands on a square is drawn round its feet `o`.
static func draw_disc(n: CanvasItem, r: float, color: Color, teeth := 0, o := Vector2.ZERO) -> void:
	n.draw_set_transform(o, 0.0, Vector2(1.0, 0.5))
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


## A ring of points round the disc of a figure that hurts who comes near (Thorns, Barbs).
static func draw_thorns(n: CanvasItem, t: float, r: float, color: Color, o := Vector2.ZERO) -> void:
	n.draw_set_transform(o, 0.0, Vector2(1.0, 0.5))
	n.draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(UiTheme.PAPER_LIGHT, 0.9), t * 0.03, true)
	n.draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, color, t * 0.015, true)
	for k in THORNS:
		var way := Vector2.from_angle(TAU * k / THORNS)
		var side := way.orthogonal() * t * 0.025
		n.draw_colored_polygon(PackedVector2Array([way * r + side, way * r - side, way * (r + t * 0.07)]), color)
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A height in a square (`FEET`, `BAR` …) as seen from the feet of a figure, in pixels, for a square of `t`.
static func height(part: float, t: float) -> float:
	return (part - FEET) * t


## The disc under a Copy, or the plinth of a Statue, in the colour of its side.
func _draw_base(n: Node2D, u: NxUnit) -> void:
	if not u.alive:
		return
	if not u.statue:
		draw_copy_disc(n, _t, u.side)
		var barbs := not u.pending.is_empty() and NxMarks.has(battle.pending_card(u), "barbs") > 0
		if u.bristling > 0 or barbs:           # Thorns, in ink; Barbs of its waiting attack, in red
			draw_thorns(n, _t, _t * 0.42, UiTheme.CINNABAR if barbs and u.bristling == 0 else UiTheme.INK)
		return
	draw_plinth(n, _t, u.side)


## The disc of a Copy of `side`: round for the first side, with points for the opponent.
static func draw_copy_disc(n: CanvasItem, t: float, side: int, o := Vector2.ZERO) -> void:
	draw_disc(n, t * 0.33, UiTheme.SIDE[side], DISC_TEETH if side == 1 else 0, o)


## The plinth of a Statue of `side`.
static func draw_plinth(n: CanvasItem, t: float, side: int, o := Vector2.ZERO) -> void:
	n.draw_set_transform(o)
	var w := t * 0.8                           # a plinth of stone with a slab in the colour of its side: square where
	var top := Rect2(-w / 2.0, height(SLAB.x, t), w, height(SLAB.y, t) - height(SLAB.x, t))      # everything else stands on a round disc
	var front := Rect2(-w / 2.0, height(FRONT.x, t), w, height(FRONT.y, t) - height(FRONT.x, t))
	n.draw_rect(front, STONE.darkened(0.4))
	n.draw_rect(top, STONE)
	n.draw_rect(top.grow(-t * 0.05), UiTheme.SIDE[side])
	if side == 1:                               # the opponent's: a rim of points, as on its discs
		var inner := top.grow(-t * 0.05)
		for k in 7:
			var x := inner.position.x + inner.size.x * (k + 0.5) / 7.0
			n.draw_colored_polygon(PackedVector2Array([Vector2(x - t * 0.035, inner.position.y), Vector2(x + t * 0.035, inner.position.y), Vector2(x, inner.position.y + t * 0.05)]), STONE)
			n.draw_colored_polygon(PackedVector2Array([Vector2(x - t * 0.035, inner.end.y), Vector2(x + t * 0.035, inner.end.y), Vector2(x, inner.end.y - t * 0.05)]), STONE)
	n.draw_rect(top, Color(UiTheme.INK, 0.8), false, 2.0)
	n.draw_rect(front, Color(UiTheme.INK, 0.8), false, 2.0)
	n.draw_set_transform(Vector2.ZERO)


## Whose turn it is: four gold corners round its square, which go with it. The line of light round the figure is `_glow`.
func _draw_turn(n: Node2D) -> void:
	draw_turn(n, _t)


static func draw_turn(n: CanvasItem, t: float, o := Vector2.ZERO) -> void:
	var r := Rect2(o.x - t / 2.0, o.y + height(0.0, t), t, t).grow(-t * 0.025)
	var long := t * 0.2
	for pen: Array in [[UiTheme.INK, t * 0.075], [GOLD.lightened(0.15), t * 0.045]]:
		for k in 4:
			var at := Vector2(r.position.x if k % 2 == 0 else r.end.x, r.position.y if k < 2 else r.end.y)
			var to := Vector2(1 if k % 2 == 0 else -1, 1 if k < 2 else -1) * long
			n.draw_polyline(PackedVector2Array([at + Vector2(to.x, 0), at, at + Vector2(0, to.y)]), pen[0], pen[1], true)


## The Power of a Statue: stones set into the front of its plinth, where no Copy on it hides them; exposed they are red, with a mark.
## Above it the name of its monster in capitals, while no Copy stands there; under a Copy of another monster it shows when pointed at.
func _draw_statue_plate(n: Node2D, u: NxUnit) -> void:
	var on := battle.stander_at(u.pos)
	draw_power(n, _t, _title, u.hp, battle.round_no > 0 and battle.exposed(u))
	if on == null or (on.copy_of != u.index and _hover == u.pos):
		draw_statue_name(n, _t, _font, u.mould.name, u.side)
	_draw_aim_mark(n, u, _y(0.5 if on != null else 0.2))


## `power` stones on the front of a plinth, red and with a mark if `exposed`.
static func draw_power(n: CanvasItem, t: float, title: Font, power: int, exposed: bool, o := Vector2.ZERO) -> void:
	var middle := o.y + height((FRONT.x + FRONT.y) / 2.0, t)
	var pip := Vector2(0.06, 0.076) * t
	var gap := minf(t * 0.17, t * 0.66 / maxi(1, power))
	for k in power:
		var at := Vector2(o.x + (k - (power - 1) / 2.0) * gap, middle)
		var rim := PackedVector2Array([at + Vector2(0, -pip.y), at + Vector2(pip.x, 0), at + Vector2(0, pip.y), at + Vector2(-pip.x, 0)])
		n.draw_colored_polygon(rim, UiTheme.WARN if exposed else UiTheme.PAPER_LIGHT)
		rim.append(rim[0])
		n.draw_polyline(rim, UiTheme.INK, 2.0, true)
	if exposed:
		write(n, title, "!", Vector2(o.x + t * 0.355, middle + t * 0.065), int(t * 0.19), UiTheme.WARN)


## The name of the monster of a Statue, in capitals above its plinth.
static func draw_statue_name(n: CanvasItem, t: float, font: Font, name: String, side: int, o := Vector2.ZERO) -> void:
	var text := name.to_upper()
	var fs := int(t * 0.14)
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if wide > t * 0.92:
		fs = int(fs * t * 0.92 / wide)
	write(n, font, text, o + Vector2(0, height(0.15, t)), fs, UiTheme.SIDE[side].darkened(0.35))


## A word with a light edge, its middle at `at.x`, its line at `at.y`.
func _write(n: Node2D, font: Font, text: String, at: Vector2, size: int, color: Color, edge := 7) -> void:
	write(n, font, text, at, size, color, edge)


static func write(n: CanvasItem, font: Font, text: String, at: Vector2, size: int, color: Color, edge := 7) -> void:
	at.x -= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	n.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, edge, Color(UiTheme.PAPER_LIGHT, 0.95))
	n.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## HP at the feet of a Copy, and what the aimed skill would do to it. A Copy shows no name: it carries its number in a tag at the head of
## its HP, and so does a monster with something announced (⚡).
func _draw_plate(n: Node2D, u: NxUnit) -> void:
	if not u.alive:
		return
	if u.statue:
		_draw_statue_plate(n, u)
		return
	var y := _y(BAR if battle.statue_at(u.pos) == null else BAR_RAISED)
	var tag := u.name.get_slice(" ", u.name.get_slice_count(" ") - 1)
	if not tag.is_valid_int():
		tag = ""
	if not u.pending.is_empty():              # with the turns it still waits, where that is more than one
		tag += wait_tag(battle.turns_left(u))
	draw_hp(n, _t, _font, y, tag, u.hp, u.max_hp, u.side, _acts(u))
	if not u.felled.is_empty():
		draw_felled(n, _t, y, BattleTerms.felled_sign(u.felled))
	var at := Vector2(STATES.x * _t, _y(STATES.y))
	for state in SkillSigns.states(battle, u):
		draw_state(n, _t, at, state)
		at.y += STATE_STEP * _t
	_draw_aim_mark(n, u, _y(0.15))


## What the tag of a Copy says of its announced attack that acts in `turns` turns of it.
static func wait_tag(turns: int) -> String:
	return "⚡" if turns == 1 else " ⚡%d" % turns


## The HP of a Copy as a bar at the height `y`, its tag at its head; gold round it while `acts`.
static func draw_hp(n: CanvasItem, t: float, font: Font, y: float, tag: String, hp: int, max_hp: int, side: int, acts: bool, o := Vector2.ZERO) -> void:
	var w := t * 0.8
	var bar := Rect2(o.x - w / 2.0, o.y + y, w, t * 0.1)
	if acts:                                  # who acts: its HP in gold
		n.draw_rect(bar.grow(5), UiTheme.INK)
		n.draw_rect(bar.grow(3.5), GOLD)
	if tag != "":
		var head := draw_tag(n, t, font, tag, y, o)
		bar.position.x += head
		bar.size.x -= head
	n.draw_rect(bar.grow(2), UiTheme.INK)
	n.draw_rect(bar, UiTheme.PAPER_LIGHT)
	n.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(hp) / maxf(1.0, max_hp), 0.0, 1.0), bar.size.y)), UiTheme.SIDE[side].lerp(UiTheme.PAPER_LIGHT, 0.25))
	var text := "%d/%d" % [hp, max_hp]
	var hs := int(t * 0.115)
	var hw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
	n.draw_string_outline(font, Vector2(bar.get_center().x - hw / 2.0, bar.position.y + bar.size.y - 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, 5, Color(UiTheme.PAPER_LIGHT, 0.9))
	n.draw_string(font, Vector2(bar.get_center().x - hw / 2.0, bar.position.y + bar.size.y - 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, UiTheme.INK)


## A sign of the icon set in white, kept here: what is drawn holds no picture alive.
static var _signs := {}


static func sign_picture(name: String) -> Texture2D:
	if not _signs.has(name):
		_signs[name] = UiTheme.icon(name)
	return _signs[name]


func _sign(name: String) -> Texture2D:
	return sign_picture(name)


## What is in force on a Copy (`SkillSigns.STATES`): its sign in a round, at `at`; held in red.
static func draw_state(n: CanvasItem, t: float, at: Vector2, state: StringName) -> void:
	n.draw_circle(at, t * 0.078, UiTheme.PAPER_LIGHT)
	n.draw_circle(at, t * 0.068, UiTheme.CINNABAR if state == &"held" else UiTheme.INK)
	n.draw_texture_rect(sign_picture("state_%s" % state), Rect2(at - Vector2.ONE * t * 0.048, Vector2.ONE * t * 0.096), false, UiTheme.PAPER_LIGHT)


## It does something to who fells it: the sign of that (`BattleTerms.felled_sign`) on a red seal over the end of its HP. Its card says what.
static func draw_felled(n: CanvasItem, t: float, y: float, sign: StringName, o := Vector2.ZERO) -> void:
	var at := o + Vector2(t * 0.36, y - t * 0.1)
	n.draw_circle(at, t * 0.13, UiTheme.INK)
	n.draw_circle(at, t * 0.115, UiTheme.CINNABAR)
	n.draw_texture_rect(sign_picture(BattleTerms.sign_icon(sign)), Rect2(at - Vector2.ONE * t * 0.085, Vector2.ONE * t * 0.17), false, UiTheme.PAPER_LIGHT)


## The tag at the head of the HP; says how wide it is.
static func draw_tag(n: CanvasItem, t: float, font: Font, tag: String, y: float, o := Vector2.ZERO) -> float:
	var ts := int(t * 0.115)
	var pill := Rect2(o.x - t * 0.4, o.y + y, font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x + t * 0.05, t * 0.1)
	n.draw_rect(pill.grow(2), UiTheme.INK)
	n.draw_string(font, Vector2(pill.position.x + t * 0.025, pill.position.y + pill.size.y - 1), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, ts, UiTheme.PAPER_LIGHT)
	return pill.size.x


## What the aimed skill would do to a figure, above it.
func _draw_aim_mark(n: Node2D, u: NxUnit, y: float) -> void:
	draw_outcome(n, _t, _title, aim.get("outcomes", {}).get(u.index, ""), y)


static func draw_outcome(n: CanvasItem, t: float, title: Font, mark: String, y: float, o := Vector2.ZERO) -> void:
	if not mark.is_empty():
		var ms := int(t * 0.19)
		var mw := title.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms).x
		if mw > t * 0.96:
			ms = maxi(1, int(ms * t * 0.96 / mw))
			mw = title.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms).x
		var at := o + Vector2(-mw / 2.0, y + t * 0.3)
		n.draw_string_outline(title, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms, 10, UiTheme.PAPER_LIGHT)
		n.draw_string(title, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms, UiTheme.CINNABAR)


# ---------------------------------------------------------------- the events of the battle

## How a body acts out a skill event (T80): `attack` for a blow (a strike, a rush, an announced attack that acts),
## `charge` for announcing an attack, `cast` for a skill without damage.
static func _how(e: Dictionary) -> StringName:
	var kind: StringName = e.get("kind", &"")
	if e.type == "resolve" or kind in [&"strike", &"dash"] + BattleTerms.BOARD_KINDS:
		return &"attack"
	if e.type == "announce" and kind == &"surge":
		return &"charge"
	return &"cast"


func play(events: Array[Dictionary]) -> float:
	while _pieces.size() < battle.units.size():
		_pieces.append(_make_monster(battle.units[_pieces.size()]))
	var t := 0.0
	_fall_due = battle.rings > _rings
	for e in events:
		var i: int = e.unit
		if e.type == "round":
			if _fall_due and e.text.begins_with("The edge") and not e.text.contains("next round"):
				_later(t, _break_edge)
				t += FALL_TIME * 0.8
			continue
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


## The ring breaks off: its ground sinks, and who stood on it with it.
func _break_edge() -> void:
	_rings = battle.rings
	_fall_due = false
	_falling = 0.0
	for u in battle.units:
		var piece := _pieces[u.index]
		if not u.alive and piece.visible and not battle.inside(u.pos):
			var tw := create_tween().set_parallel()
			tw.tween_property(piece, "position:y", piece.position.y + _t * 0.5, FALL_TIME * 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			tw.tween_property(piece, "scale", Vector2.ONE * 0.55, FALL_TIME * 0.7)
			tw.tween_property(piece, "modulate", Color(0.2, 0.2, 0.2, 0.0), FALL_TIME * 0.7)
	refresh()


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
	if not _fall_due:
		_rings = battle.rings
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
			if _blocks.has(p) and (battle.inside(p) or not _fall_due):      # on the ring it stays until that breaks
				(_blocks[p] as Node2D).visible = is_block
	for i in _pieces.size():
		var piece := _pieces[i]
		if battle.units[i].statue:      # a ghost, gone under who stands on it: its plinth says enough
			(piece.get_node("Sprite") as Node2D).modulate.a = 0.6 if battle.stander_at(battle.units[i].pos) == null else 0.0
		elif piece.get_meta(&"waits", false) == battle.units[i].pending.is_empty():
			piece.set_meta(&"waits", not battle.units[i].pending.is_empty())
			_place_figure(piece, true)
		(piece.get_node("Base") as Node2D).queue_redraw()
		(piece.get_node("Turn") as Node2D).queue_redraw()
		(piece.get_node("Plate") as Node2D).queue_redraw()
	queue_redraw()
	_ground.queue_redraw()
	_top.queue_redraw()


func settle() -> void:
	for u in battle.units:
		if u.alive:
			_pieces[u.index].position = _stand(u.pos)


func _hatch(r: Rect2, color: Color) -> void:
	draw_hatch(self, _t, r, color)


## A heavy mark of an announced attack: the square hatched in the colour of its side.
static func draw_hatch(n: CanvasItem, t: float, r: Rect2, color: Color) -> void:
	var s := r.size.x
	var gap := s / 5.0
	var c := gap * 0.5
	while c < 2.0 * s:
		var a := Vector2(maxf(0.0, c - s), minf(c, s))
		var b := Vector2(minf(c, s), maxf(0.0, c - s))
		n.draw_line(r.position + a, r.position + b, color, t * 0.05, true)
		c += gap
	n.draw_rect(r, Color(color, minf(1.0, color.a + 0.25)), false, t * 0.045)


## A light mark: a broken frame, so that it is told from the hatching of a heavy one.
func _light(r: Rect2, color: Color) -> void:
	draw_light(self, _t, r, color)


static func draw_light(n: CanvasItem, t: float, r: Rect2, color: Color) -> void:
	n.draw_rect(r, Color(color, 0.12))
	var corners := [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]
	for k in 4:
		n.draw_dashed_line(corners[k], corners[(k + 1) % 4], color, t * 0.04, t * 0.11)


## Where Flows carry on who comes onto the first square of `way`: a line over their squares to the last one.
func _draw_drift(way: Array) -> void:
	if way.size() < 2:
		return
	var line := PackedVector2Array()
	for c: Vector2i in way:
		line.append(_centre(c))
	draw_drift(self, _t, line)


## The same through the middles of the squares, `line`.
static func draw_drift(n: CanvasItem, t: float, line: PackedVector2Array) -> void:
	var d := line[-2].direction_to(line[-1])
	line[0] += line[0].direction_to(line[1]) * t * 0.16
	line[-1] -= d * t * 0.1
	var side := Vector2(-d.y, d.x) * t * 0.12
	var head := PackedVector2Array([line[-1] + d * t * 0.16, line[-1] - d * t * 0.04 + side, line[-1] - d * t * 0.04 - side])
	for pen: Array in [[UiTheme.INK, 0.1], [UiTheme.OCHRE.lightened(0.35), 0.055]]:
		n.draw_polyline(line, pen[0], t * pen[1], true)
	n.draw_colored_polygon(head, UiTheme.OCHRE.lightened(0.35))
	head.append(head[0])
	n.draw_polyline(head, UiTheme.INK, 2.0, true)


## What an aimed Surge does to an enemy as it is announced (`ANNOUNCE_SIGNS`): its sign on a red round in a corner, at `at`.
static func draw_announce(n: CanvasItem, t: float, at: Vector2, word: String) -> void:
	n.draw_circle(at, t * 0.09, UiTheme.PAPER_LIGHT)
	n.draw_circle(at, t * 0.078, UiTheme.CINNABAR)
	n.draw_texture_rect(sign_picture(BattleTerms.sign_icon(ANNOUNCE_SIGNS[word])), Rect2(at - Vector2.ONE * t * 0.055, Vector2.ONE * t * 0.11), false, UiTheme.PAPER_LIGHT)


## The Seal: a red stamp on the ground of the square `r`.
static func draw_seal(n: CanvasItem, t: float, r: Rect2) -> void:
	var stamp := r.grow(-0.09 * t)
	n.draw_rect(stamp, Color(UiTheme.CINNABAR, 0.16))
	n.draw_rect(stamp, Color(UiTheme.CINNABAR, 0.9), false, maxf(2.0, t * 0.035))
	n.draw_arc(r.get_center(), t * 0.3, 0.0, TAU, 40, Color(UiTheme.CINNABAR, 0.8), maxf(2.0, t * 0.03), true)


## A square to step on, or where a Move can end: an ochre dot, `r` large.
static func draw_dot(n: CanvasItem, t: float, at: Vector2, r := 0.13) -> void:
	n.draw_circle(at, t * r, UiTheme.OCHRE)
	n.draw_arc(at, t * r, 0.0, TAU, 32, UiTheme.INK, 2.0, true)


## Where the aimed skill would move a figure to: a ring of ink on the ground round its feet `at`.
static func draw_moved(n: CanvasItem, t: float, at: Vector2) -> void:
	n.draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
	n.draw_arc(Vector2.ZERO, t * 0.36, 0.0, TAU, 40, UiTheme.INK, t * 0.06, true)
	n.draw_set_transform(Vector2.ZERO)


## A square in gold: of the attack in focus, or the Copy it belongs to (`wide`).
static func draw_focus(n: CanvasItem, r: Rect2, wide := false) -> void:
	if wide:
		n.draw_rect(r.grow(-3), UiTheme.INK, false, 6.0)
	n.draw_rect(r.grow(-3), GOLD if wide else Color(GOLD, 0.85), false, 3.0)


## What a square says in words (`_notes`): its damage, or what a step there costs (`step`, higher on a Statue).
static func draw_note(n: CanvasItem, t: float, font: Font, r: Rect2, text: String, color: Color, step: bool, on_statue := false) -> void:
	var fs := int(t * 0.21)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var at := r.position + Vector2((r.size.x - w) / 2.0, t * (0.52 if not step else 0.33 if on_statue else 0.3))
	n.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 9, Color(UiTheme.PAPER_LIGHT, 0.95))
	n.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)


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
			aimed[c] = aim_color(&"dirs")
	for c: Vector2i in aim.get("light", []):
		aimed[c] = aim_color(&"light")
	for c: Vector2i in aim.get("cells", []):
		aimed[c] = aim_color(&"cells")
	_notes.clear()
	_dots.clear()
	var pulse := 0.8 + 0.2 * sin(_time * 4.0)
	for y in n:
		for x in n:
			var p := Vector2i(x, y)
			if not battle.inside(p):
				continue
			var r := _rect(p)
			if aimed.has(p):
				draw_rect(r.grow(-2), aimed[p])
			var corner := r.position + Vector2.ONE * _t * 0.13
			for word: String in aim.get("announces", {}).get(p, []):      # what the aimed Surge does here as it is announced
				draw_announce(self, _t, corner, word)
				corner.x += _t * 0.2
			if p in (aim.get("ends", []) as Array):          # where a Move can end
				_dots.append(p)
			var note := ""
			var note_color: Color = UiTheme.INK
			for side in 2:
				var col: Color = UiTheme.SIDE[side]
				if dimmed[side].has(p):
					_hatch(r.grow(-0.06 * _t), Color(col, 0.14))
				if not _sources.is_empty() and (threats[side].has(p) or lights[side].has(p)):
					draw_focus(self, r)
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
				draw_seal(self, _t, r)
			if steps.has(p):
				if battle.statue_at(p) != null:      # before the Statue, not behind it
					_dots.append(p)
				draw_dot(self, _t, r.get_center())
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
	_draw_ties()
	_draw_ways()
	for p: Vector2i in steps:
		_draw_drift([p] + steps[p].get("drift", []))
	for way: Array in aim.get("drifts", []):
		_draw_drift(way)
	var moves: Dictionary = aim.get("moves", {})
	for i: int in moves:
		draw_moved(self, _t, _stand(moves[i]))
	_top.queue_redraw()


## Where an aimed skill goes out from, if not from its Copy, and where it can go (`aim.ways`: [from, start, end, whether it is the chosen
## one]): a frame round the square it starts on, a dotted line from the Copy to it, an arrow on to each end.
func _draw_ways() -> void:
	var framed := {}
	for way: Array in aim.get("ways", []):
		var ink: Color = Color(UiTheme.OCHRE.lightened(0.25), 1.0 if way[3] else 0.7)
		if way[1] != way[0] and not framed.has(way[1]):
			framed[way[1]] = true
			_dots_between(_centre(way[0]), _centre(way[1]), UiTheme.OCHRE.lightened(0.35))
			draw_start(self, _t, _rect(way[1]))
		if way[2] != way[1]:
			draw_way(self, _t, _centre(way[1]), _centre(way[2]), ink)


## The square an aimed skill starts on, framed in ochre (“starts here”).
static func draw_start(n: CanvasItem, t: float, r: Rect2) -> void:
	r = r.grow(-t * 0.02)
	n.draw_rect(r, UiTheme.INK, false, t * 0.075)
	n.draw_rect(r, UiTheme.OCHRE.lightened(0.25), false, t * 0.04)


## A way an aimed skill can go, from the middle `from` to that of its end `end`: pale but the chosen one.
static func draw_way(n: CanvasItem, t: float, from: Vector2, end: Vector2, ink: Color) -> void:
	var d := from.direction_to(end)
	var to := end - d * t * 0.16
	for pen: Array in [[Color(UiTheme.INK, ink.a), 0.1], [ink, 0.055]]:
		n.draw_line(from + d * t * 0.4, to, pen[0], t * pen[1], true)


func _dots_between(from: Vector2, to: Vector2, color: Color) -> void:
	draw_dots(self, _t, from, to, color)


## A dotted line on the ground.
static func draw_dots(n: CanvasItem, t: float, from: Vector2, to: Vector2, color: Color) -> void:
	var gap := t * 0.14
	for k in range(0, int(from.distance_to(to) / gap) + 1):
		var at := from + from.direction_to(to) * gap * k
		n.draw_circle(at, t * 0.04, Color(UiTheme.INK, 0.7))
		n.draw_circle(at, t * 0.027, color)


## What belongs together: a dotted line on the ground from a Statue to each of its Copies, for the monster under the pointer, and for the
## one that acts if it has several Copies.
func _draw_ties() -> void:
	var of := battle.unit_at(_hover) if battle.inside(_hover) else null
	if of == null and battle.round_no > 0 and not battle.over:
		of = battle.active()
		if of != null and of.copy_of >= 0 and battle.copies_of(battle.units[of.copy_of]) < 2:
			return
	if of == null:
		return
	var home := of if of.statue else battle.units[of.copy_of] if of.copy_of >= 0 else null
	if home == null or not home.alive:
		return
	for u in battle.units:
		if u.alive and u.copy_of == home.index and u.pos != home.pos:
			_dots_between(_centre(home.pos), _centre(u.pos), UiTheme.SIDE[home.side].lightened(0.35))


## The plate and the ground of the board: one sheet of paper under all squares, the squares as thin lines on it.
func _draw_ground() -> void:
	var n := NxBattle.SIZE
	var g := _ground
	var sheet := Rect2(_origin, Vector2.ONE * _t * n)
	g.draw_style_box(_frame, sheet.grow(FRAME_WIDTH))
	var own := "ground_" + String(battle.board_look if battle.board_look != &"" else LOOK_DEFAULT)
	var has_own := ResourceLoader.exists(ART_DIR + own + ".png")
	var tex := _picture(own if has_own else "plain")
	var tone: Color = Color.WHITE if has_own else GROUND_TONE
	if _rings == 0:
		g.draw_texture_rect_region(tex, sheet, Rect2(Vector2.ZERO, Vector2(tex.get_size()) * n / PLAIN_SPAN), tone)
	else:
		g.draw_rect(sheet, DEPTH)
		if _falling <= 1.0:
			_draw_sinking(tex, tone)
		_draw_island(tex, tone)
	if battle.edge_round() > 0 and battle.edge_round() - battle.round_no <= 1 and not _fall_due:
		_draw_cracks()
	for y in n:
		for x in n:
			if _is_flow(Vector2i(x, y)):
				_draw_flow(Vector2i(x, y))
	var line := GROUND_LINE
	for k in range(_rings + 1, n - _rings):
		g.draw_line(_origin + Vector2(k, _rings) * _t, _origin + Vector2(k, n - _rings) * _t, line, maxf(1.5, _t * 0.014), true)
		g.draw_line(_origin + Vector2(_rings, k) * _t, _origin + Vector2(n - _rings, k) * _t, line, maxf(1.5, _t * 0.014), true)
	g.draw_rect(sheet, Color(UiTheme.INK, 0.85), false, 3.0)


## A number from 0 to 1 that is always the same for the same place.
static func _chance(a: int, b: int, c := 0) -> float:
	return float(absi(hash(Vector3i(a, b, c))) % 1000) / 999.0


## The line along which the board breaks when `rings` of them are gone, in pixels: round what is left, ragged, a little outward.
func _break_line(rings: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var side := NxBattle.SIZE - 2 * rings
	var steps := side * 5
	var corner := _origin + Vector2.ONE * rings * _t
	var along: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
	var at := corner
	for k in 4:
		for i in steps:
			var ragged := 0.0 if i == 0 else lerpf(-0.015, 0.075, _chance(i, k, rings))
			out.append(at + along[k] * _t * (i + (0.0 if i == 0 else 0.5 * _chance(k, i, rings + 9))) / 5.0 - along[(k + 1) % 4] * _t * ragged)
		at += along[k] * side * _t
	return out


## A piece of the painted ground cut out along `points`, shown `shift` away from where it lay.
func _draw_cut(points: PackedVector2Array, tex: Texture2D, tone: Color, shown := PackedVector2Array()) -> void:
	var uvs := PackedVector2Array()
	for p in points:
		uvs.append((p - _origin) / (_t * PLAIN_SPAN))
	_ground.draw_polygon(points if shown.is_empty() else shown, PackedColorArray([tone]), uvs, tex)


## What is left of the board: an island with a broken, lit rim, its side going down into the depth.
func _draw_island(tex: Texture2D, tone: Color) -> void:
	var rim := _break_line(_rings)
	for k in range(6, 0, -1):
		var low := PackedVector2Array()
		for p in rim:
			low.append(p + Vector2(0, _t * 0.045 * k))
		_ground.draw_colored_polygon(low, STONE.darkened(0.45 + 0.08 * k).lerp(DEPTH, k / 8.0))
	_draw_cut(rim, tex, tone)
	rim.append(rim[0])
	_ground.draw_polyline(rim, Color(UiTheme.INK, 0.85), maxf(3.0, _t * 0.045), true)
	_ground.draw_polyline(rim, STONE.lightened(0.45), maxf(1.5, _t * 0.018), true)


## The ring that breaks off: each of its squares goes down by itself, turning, smaller and darker.
func _draw_sinking(tex: Texture2D, tone: Color) -> void:
	var ring := _rings - 1
	for y in range(ring, NxBattle.SIZE - ring):
		for x in range(ring, NxBattle.SIZE - ring):
			if x != ring and y != ring and x != NxBattle.SIZE - 1 - ring and y != NxBattle.SIZE - 1 - ring:
				continue
			var late := 0.45 * _chance(x, y, 3)
			var f := clampf((_falling - late) / 0.55, 0.0, 1.0)
			if f >= 1.0:
				continue
			var middle := _centre(Vector2i(x, y))
			var half := _t * 0.5
			var cut := PackedVector2Array([middle + Vector2(-half, -half), middle + Vector2(half, -half), middle + Vector2(half, half), middle + Vector2(-half, half)])
			var tremble := Vector2(sin(_time * 60.0 + x * 7.0), cos(_time * 53.0 + y * 5.0)) * _t * 0.012 * (1.0 if f == 0.0 else 0.0)
			var to := Transform2D((_chance(y, x, 5) - 0.5) * 0.9 * f, Vector2.ONE * (1.0 - 0.5 * f * f), 0.0, middle + Vector2(0, _t * 0.45 * f * f) + tremble)
			var shown := PackedVector2Array()
			for p in cut:
				shown.append(to * (p - middle))
			_draw_cut(cut, tex, Color(tone.lerp(DEPTH, 0.42 + 0.58 * f), 1.0 - f * f * f), shown)
			shown.append(shown[0])
			_ground.draw_polyline(shown, Color(UiTheme.INK, 0.8 * (1.0 - f)), maxf(2.0, _t * 0.03), true)


## The round before a ring falls: it lies in shadow, full of cracks, and the line along which it will break gapes already.
func _draw_cracks() -> void:
	var n := NxBattle.SIZE
	for y in n:
		for x in n:
			var p := Vector2i(x, y)
			if battle.on_edge(p):
				draw_cracked(_ground, _t, Rect2(_origin + Vector2(p) * _t, Vector2.ONE * _t), p)
	var seam := _break_line(battle.rings + 1) if n - 2 * battle.rings > 2 else PackedVector2Array()
	if not seam.is_empty():
		seam.append(seam[0])
		_crack(seam, 0.075)


## A square `sq` of the ring that falls next: in shadow, cracked from one point to its sides, the same for the same square `p`.
static func draw_cracked(n: CanvasItem, t: float, sq: Rect2, p: Vector2i) -> void:
	var x := p.x
	var y := p.y
	var centre := sq.get_center()
	n.draw_rect(sq, Color(DEPTH, 0.42))
	var middle := centre + Vector2(_chance(x, y) - 0.5, _chance(y, x) - 0.5) * t * 0.3
	for k in 5:                          # from one point to the sides of the square
		var way := Vector2.from_angle(TAU * (k + 0.7 * _chance(x * 7 + k, y)) / 5.0)
		var crack := PackedVector2Array([middle])
		var at := middle
		for i in 4:
			at += (way + way.orthogonal() * (_chance(x + i, y * 5 + k, i) - 0.5) * 1.3) * t * 0.15
			var held := (at - centre).clamp(-Vector2.ONE * t * 0.49, Vector2.ONE * t * 0.49)
			crack.append(centre + held)
		draw_crack(n, t, crack, 0.03)


## A gap in the ground: dark, its lower lip lit.
func _crack(line: PackedVector2Array, wide: float) -> void:
	draw_crack(_ground, _t, line, wide)


static func draw_crack(n: CanvasItem, t: float, line: PackedVector2Array, wide: float) -> void:
	var lip := PackedVector2Array()
	for p in line:
		lip.append(p + Vector2(0.4, 1.0) * t * wide * 0.45)
	n.draw_polyline(lip, Color(STONE.lightened(0.5), 0.7), t * wide * 0.8, true)
	n.draw_polyline(line, DEPTH, t * wide, true)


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
		draw_focus(_top, _rect(p), true)
	for way: Array in aim.get("ways", []):
		if way[1] != way[0]:
			_write(_top, _font, "starts here", _centre(way[1]) + Vector2(0, _t * (-0.55 if way[1].y > _rings else 0.68)), int(_t * 0.17), UiTheme.OCHRE.darkened(0.3))
			break
	for p in _dots:
		draw_dot(_top, _t, _rect(p).get_center(), 0.11)
	for p: Vector2i in _notes:
		draw_note(_top, _t, _font, _rect(p), _notes[p][0], _notes[p][1], _notes[p][2], battle.statue_at(p) != null)


# ---------------------------------------------------------------- the signs one by one, for the help

## The colour of a square the aimed skill takes (`cells`), takes with a light mark (`light`), or would take facing another way (`dirs`).
static func aim_color(kind: StringName) -> Color:
	match kind:
		&"cells":
			return Color(GOLD, 0.6)
		&"light":
			return Color(GOLD, 0.3)
	return Color(UiTheme.OCHRE, 0.28)


## The fonts of the board: its text, its titles.
static func fonts() -> Array[Font]:
	var text: Font = UiTheme.text_font() if UiTheme.text_font() != null else ThemeDB.fallback_font
	return [text, UiTheme.title_font() if UiTheme.title_font() != null else text]


## One sign of the board as the board draws it, on a square of its ground `sq`: the signs of the help (`BattleHelp.board_signs`), by
## the same name. `state_<state>`, `felled_<sign>` and `announce_<word>` take what follows from `SkillSigns.STATES`,
## `BattleTerms.felled_sign` and `ANNOUNCE_SIGNS`. Says whether it knows the sign.
static func draw_sample(n: CanvasItem, id: StringName, sq: Rect2) -> bool:
	var t := sq.size.x
	var o := sq.position + Vector2(0.5, FEET) * t          # the feet of what stands there
	var c := sq.get_center()
	var f := fonts()
	var plain: Texture2D = load(ART_DIR + "plain.png")
	n.draw_texture_rect_region(plain, sq, Rect2(Vector2.ZERO, Vector2(plain.get_size()) / PLAIN_SPAN), GROUND_TONE)
	n.draw_rect(sq, GROUND_LINE, false, maxf(1.5, t * 0.014))
	var s := String(id)
	var bar := height(BAR, t)
	if s.begins_with("state_"):                               # larger than on the board, so that it is read
		draw_state(n, t * 2.2, c, StringName(s.trim_prefix("state_")))
		return SkillSigns.STATES.has(StringName(s.trim_prefix("state_")))
	if s.begins_with("felled_"):
		draw_copy_disc(n, t, 0, o)
		draw_hp(n, t, f[0], bar, "1", 2, 2, 0, false, o)
		draw_felled(n, t, bar, StringName(s.trim_prefix("felled_")), o)
		return BattleTerms.SIGNS.has(StringName(s.trim_prefix("felled_")))
	if s.begins_with("announce_"):
		draw_hatch(n, t, sq.grow(-0.02 * t), Color(UiTheme.SIDE[0], 0.62))
		draw_announce(n, t * 1.8, sq.position + Vector2.ONE * t * 0.5, s.trim_prefix("announce_"))
		return ANNOUNCE_SIGNS.has(s.trim_prefix("announce_"))
	match id:
		&"copy_own", &"copy_enemy":
			var side := 0 if id == &"copy_own" else 1
			draw_copy_disc(n, t, side, o)
			draw_hp(n, t, f[0], bar, "1" if side == 0 else "2", 2 - side, 2, side, false, o)
		&"statue_own", &"statue_enemy":
			var side := 0 if id == &"statue_own" else 1
			draw_plinth(n, t, side, o)
			draw_power(n, t, f[1], 2, false, o)
			draw_statue_name(n, t, f[0], "Name", side, o)
		&"exposed":
			draw_plinth(n, t, 1, o)
			draw_power(n, t, f[1], 1, true, o)
		&"waits":
			draw_copy_disc(n, t, 1, o)
			draw_hp(n, t, f[0], bar, "1" + wait_tag(2), 2, 2, 1, false, o)
		&"turn":
			draw_copy_disc(n, t, 0, o)
			draw_turn(n, t, o)
			draw_hp(n, t, f[0], bar, "1", 2, 2, 0, true, o)
		&"thorns", &"barbs":
			draw_copy_disc(n, t, 0, o)
			draw_thorns(n, t, t * 0.42, UiTheme.INK if id == &"thorns" else UiTheme.CINNABAR, o)
		&"outcome":
			draw_copy_disc(n, t, 1, o)
			draw_hp(n, t, f[0], bar, "1", 1, 2, 1, false, o)
			draw_outcome(n, t, f[1], "HP 1→0 ✕", height(0.15, t), o)
		&"heavy", &"bolt":
			var col: Color = UiTheme.SIDE[1]
			draw_hatch(n, t, sq.grow(-0.09 * t), Color(col, 0.62))
			draw_note(n, t, f[0], sq, "2»" if id == &"heavy" else "1⚡", col.darkened(0.2), false)
		&"light":
			var col: Color = UiTheme.SIDE[1]
			draw_light(n, t, sq.grow(-0.12 * t), Color(col, 0.75))
			draw_note(n, t, f[0], sq, "·%d·" % NxBattle.LIGHT_DAMAGE, col.darkened(0.2), false)
		&"dimmed":
			draw_hatch(n, t, sq.grow(-0.06 * t), Color(UiTheme.SIDE[1], 0.14))
		&"focus":
			draw_hatch(n, t, sq.grow(-0.09 * t), Color(UiTheme.SIDE[1], 0.62))
			draw_focus(n, sq)
		&"source":
			draw_copy_disc(n, t, 1, o)
			draw_hp(n, t, f[0], bar, "2", 2, 2, 1, false, o)
			draw_focus(n, sq, true)
		&"aim_cells", &"aim_light", &"aim_dirs":
			n.draw_rect(sq.grow(-2), aim_color(StringName(s.trim_prefix("aim_"))))
		&"step":
			draw_dot(n, t, c)
			draw_note(n, t, f[0], sq, "1 M + 1 AP", UiTheme.JADE.darkened(0.2), true)
		&"moved":
			draw_moved(n, t, o)
		&"start":
			draw_start(n, t, sq)
			write(n, f[0], "starts here", c + Vector2(0, -t * 0.2), int(t * 0.17), UiTheme.OCHRE.darkened(0.3))
			draw_way(n, t, c + Vector2(-t * 0.35, t * 0.12), c + Vector2(t * 0.55, t * 0.12), Color(UiTheme.OCHRE.lightened(0.25), 1.0))
		&"drift":
			draw_drift(n, t, PackedVector2Array([c - Vector2(t * 0.4, 0), c, c + Vector2(t * 0.4, 0)]))
		&"tie":
			draw_dots(n, t, c - Vector2(t * 0.4, 0), c + Vector2(t * 0.4, 0), UiTheme.SIDE[0].lightened(0.35))
		&"seal":
			draw_seal(n, t, sq)
		&"edge":
			draw_cracked(n, t, sq, Vector2i(1, 2))
		&"block":
			var pic: Texture2D = load(ART_DIR + "block_%s.png" % LOOK_DEFAULT)
			var px := t * BLOCK_SIZE / pic.get_width()
			draw_disc(n, t * 0.36, STONE, 0, o)
			n.draw_texture_rect(pic, Rect2(o + Vector2(-pic.get_width() * px / 2.0, t * 0.1 - pic.get_height() * px), Vector2(pic.get_size()) * px), false)
		&"flow":
			var pic: Texture2D = load(ART_DIR + "flow.png")
			var size := Vector2(pic.get_size()) * (t * FLOW_SIZE / maxf(pic.get_width(), pic.get_height()))
			n.draw_texture_rect(pic, Rect2(c - size / 2.0, size), false)
		&"hit":
			write(n, f[1], "−1", c + Vector2(-t * 0.2, t * 0.08), int(t * 0.3), UiTheme.CINNABAR, 10)
			write(n, f[1], "+1", c + Vector2(t * 0.22, t * 0.08), int(t * 0.3), UiTheme.JADE, 10)
		_:
			return false
	return true
