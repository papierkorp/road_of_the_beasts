class_name NxBoard2D
extends Node2D
## The board of the battle in 2D: seen straight from above, every square a painted picture, the figures upright
## on their squares with name and HP. It draws what the screen gives it, plays the events of the battle and reports taps and the
## square under the pointer; it decides no rule.
##
## The figures are the bodies of `MonsterBody`, each rendered into a picture by a small 3D view of its own, until
## painted figures exist. A picture drawn in `_draw` must be held (`_art`): the canvas keeps no reference to it.

signal cell_tapped(cell: Vector2i)
signal cell_hovered(cell: Vector2i)

const GAP := 0.03
const STEP_TIME := 0.2
const BODY := 0.86             # size of a figure against a square
const VIEW_PX := 384
const VIEW_UNITS := 2.1
const CAM_PITCH := 30.0
const CAM_YAW := 28.0
const LOOK_Y := 0.6
const ART_TINT := Color(0.9, 0.9, 0.88)
const ART_DIR := "res://assets/board/"
const PLAIN_SPAN := 3.0          # squares one picture of the plain ground lies over
const HARM_SPAN := 2.0
const FADE := 0.26               # how far into a square a painted ground runs out
const KEY_SHADER := "res://assets/shaders/ground_key.gdshader"
## The look every Element without a picture of its own falls back to, per rule.
## The stains on the ground say what a square does, in every look: it hurts, it heals.
const DISC_TEETH := 14            # the points of the disc under a figure of the opponent
const STAIN_POINTS := 28
const STAIN_HARM := Color(UiTheme.CINNABAR, 0.36)
const STAIN_HEAL := Color(0.16, 0.56, 0.5, 0.34)
const LOOK_DEFAULT := {"harm": "wood", "block": "earth", "warden": "wood"}
const BLOCK_SIZE := 0.84         # the width of the picture of a Block against a square
const STONE := Color(0.62, 0.58, 0.52)      # the disc under what stands and belongs to no side
const WATER := Color(0.16, 0.33, 0.5)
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
var _ground: Node2D
var _lay: Node2D               # the painted grounds that run on from square to square
var _round: Node2D             # the painted grounds that lie as one round picture
var _top: Node2D
var _pieces: Array[Node2D] = []
var _blocks := {}
var _hover := Vector2i(-1, -1)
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
	back.add_child(UiTheme.paper_rect())
	add_child(back)
	_ground = Node2D.new()
	_ground.show_behind_parent = true
	_ground.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_ground.draw.connect(_draw_ground)
	add_child(_ground)
	_lay = _painted_layer(false, _draw_lay)
	_round = _painted_layer(true, _draw_round)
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
	var room := Rect2(side_room.x + 30.0, 80.0, view.x - side_room.x - side_room.y - 60.0, view.y - 130.0)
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
	elif event is InputEventMouseMotion:
		var c := cell_at_screen(make_input_local(event).position)
		if c != _hover:
			_hover = c
			cell_hovered.emit(c)
	elif event.is_action_pressed(&"battle_select"):
		var c := cell_at_screen(make_input_local(event).position)
		if c.x >= 0:
			cell_tapped.emit(c)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()                 # the announced attacks breathe


# ---------------------------------------------------------------- figures as pictures

## A small world of its own that renders one figure with a clear ground.
func _figure_view() -> SubViewport:
	var v := SubViewport.new()
	v.size = Vector2i(VIEW_PX, VIEW_PX)
	v.transparent_bg = true
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.97, 0.92)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	v.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 40, 0)
	sun.light_energy = 0.45
	sun.light_color = Color(1.0, 0.96, 0.9)
	v.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = VIEW_UNITS
	cam.near = 0.1
	cam.far = 60.0
	var target := Vector3(0, LOOK_Y, 0)
	var dir := Vector3(sin(deg_to_rad(CAM_YAW)) * cos(deg_to_rad(CAM_PITCH)), sin(deg_to_rad(CAM_PITCH)),
			cos(deg_to_rad(CAM_YAW)) * cos(deg_to_rad(CAM_PITCH)))
	cam.transform = Transform3D(Basis.looking_at(-dir, Vector3.UP), target + dir * 20.0)
	cam.current = true
	v.add_child(cam)
	return v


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
	var base := Node2D.new()
	base.name = "Base"
	base.draw.connect(_draw_base.bind(base, u))
	root.add_child(base)
	var facing := Vector2(0, -1) if u.side == 0 else Vector2(0, 1)
	if NxSession.painted and not u.tree and not u.sprite and not u.statue and u.side != NxBattle.NEUTRAL and SheetFigure.has_sheet(u.species):
		var figure := SheetFigure.create(u.species, _t)
		figure.name = "Figure"
		figure.face(facing, true)
		figure.fell.connect(func() -> void: root.visible = false)
		root.add_child(figure)
		root.set_meta(&"body", figure)
		root.set_meta(&"size", 0.0)
	else:
		var sp := NxContent.species(u.species)
		var kin: MonsterBody.Kin = (sp.look_kin if sp != null else 0) as MonsterBody.Kin
		var color: Color = (sp.look_color if sp != null else Color(0.6, 0.6, 0.6)).lerp(MUTE, 0.28)
		var body: MonsterBody
		var size := 1.0
		if u.tree:
			body = MonsterBody.create(MonsterBody.Kin.FLORA, UiTheme.SIDE[u.side].lerp(UiTheme.JADE, 0.5), "auto")
			size = 0.8
		elif u.side == NxBattle.NEUTRAL:
			body = MonsterBody.create(MonsterBody.Kin.FLORA, UiTheme.SIDE[u.side], "thornbush")
			body.set_card_picture(_look_picture("warden", u.look if u.look != &"" else battle.board_look))      # a Warden grows from the board
		elif u.statue:                           # its monster in stone, on the disc of its side
			body = MonsterBody.of_species(u.species, kin, STONE.lightened(0.15), sp.look_body if sp != null else "auto")
			size = 1.1
		elif u.sprite:
			body = MonsterBody.create(MonsterBody.Kin.SPIRIT, UiTheme.SIDE[u.side].lerp(UiTheme.PAPER_LIGHT, 0.35), "wisp")
			size = 0.6
		else:
			body = MonsterBody.of_species(u.species, kin, color, sp.look_body if sp != null else "auto")
		body.face(facing, true)
		body.fell.connect(func() -> void: root.visible = false)
		var view := _figure_view()
		view.add_child(body)
		root.add_child(view)
		root.set_meta(&"body", body)
		root.set_meta(&"size", size)
		var s := Sprite2D.new()
		s.name = "Sprite"
		s.texture = view.get_texture()
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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
	var r := _t * (0.2 if u.sprite else 0.33)
	_draw_disc(n, r, UiTheme.SIDE[u.side], DISC_TEETH if u.side == 1 else 0)
	if not battle.over and battle.active() == u:
		n.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		n.draw_arc(Vector2.ZERO, r * 1.3, 0.0, TAU, 48, GOLD, _t * 0.06, true)
		n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Name and HP above a figure, and what the aimed skill would do to it.
func _draw_plate(n: Node2D, u: NxUnit) -> void:
	if not u.alive:
		return
	var w := _t * 0.8
	var seen := u.index == inspected
	var fs := int(_t * (0.17 if seen else 0.15))
	var text := u.name + (" ⚡" if not u.pending.is_empty() else "")
	if u.statue:                              # the name of its monster in capitals; its Copies carry a number
		text = u.mould.name.to_upper()
	if battle.rounds_left(u) > 0:               # a called Sprite: the rounds it still stands
		text += " (%d)" % battle.rounds_left(u)
	var tw := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var top := -_t * (0.7 - 0.17)          # the feet stand 0.2 below the middle of the square
	n.draw_string_outline(_font, Vector2(-tw / 2.0, top), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, Color(UiTheme.PAPER_LIGHT, 0.95))
	n.draw_string(_font, Vector2(-tw / 2.0, top), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTheme.SIDE[u.side].darkened(0.35))
	var y := _t * 0.13
	if battle.statues and not (u.sprite and not u.statue) and (u.statue or battle.copy_hp == &""):       # no HP here: a Statue shows the hits it stands as
		var pip := _t * 0.11                                       # diamonds, a Copy falls to one and shows nothing
		for k in (u.hp if u.statue else 0):
			var at := Vector2((k - (u.hp - 1) / 2.0) * pip * 1.5, y + pip * 0.9)
			var rim := PackedVector2Array([at + Vector2(0, -pip), at + Vector2(pip * 0.7, 0), at + Vector2(0, pip), at + Vector2(-pip * 0.7, 0)])
			n.draw_colored_polygon(rim, UiTheme.PAPER_LIGHT)
			rim.append(rim[0])
			n.draw_polyline(rim, UiTheme.INK, 2.0, true)
		_draw_aim_mark(n, u, top - _t * 0.02)
		return
	var bar := Rect2(-w / 2.0, y, w, _t * 0.11)
	n.draw_rect(bar.grow(2), UiTheme.INK)
	n.draw_rect(bar, UiTheme.PAPER_LIGHT)
	n.draw_rect(Rect2(bar.position, Vector2(w * clampf(float(u.hp) / maxf(1.0, u.max_hp), 0.0, 1.0), bar.size.y)), UiTheme.SIDE[u.side].lerp(UiTheme.PAPER_LIGHT, 0.25))
	var hp := "%d/%d" % [u.hp, u.max_hp]
	var hs := int(_t * 0.12)
	var hw := _font.get_string_size(hp, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
	n.draw_string_outline(_font, Vector2(-hw / 2.0, y + bar.size.y - 1), hp, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, 5, Color(UiTheme.PAPER_LIGHT, 0.9))
	n.draw_string(_font, Vector2(-hw / 2.0, y + bar.size.y - 1), hp, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, UiTheme.INK)
	_draw_aim_mark(n, u, top - _t * 0.02)


## What the aimed skill would do to a figure, above it.
func _draw_aim_mark(n: Node2D, u: NxUnit, y: float) -> void:
	var hits: Dictionary = aim.get("hits", {})
	if hits.has(u.index):
		var mark := ("−%d" % hits[u.index]) + (" ✕" if u.index in aim.get("falls", []) else "")
		var ms := int(_t * 0.26)
		var mw := _title.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms).x
		var at := Vector2(-mw / 2.0, y + _t * 0.3)
		n.draw_string_outline(_title, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms, 10, UiTheme.PAPER_LIGHT)
		n.draw_string(_title, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, ms, UiTheme.CINNABAR)


# ---------------------------------------------------------------- the events of the battle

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
				_later(t, func() -> void:
					_body(i).face(dir)
					if blow:
						_body(i).attack()
					else:
						_body(i).cast())
				t += MonsterBody.strike_time() + (0.1 if blow else 0.25)
			"move", "push":
				var from := _stand(e.from)
				var to := _stand(e.to)
				var dir := Vector2(e.to - e.from)
				var pushed: bool = e.type == "push"
				var piece := _pieces[i]
				_later(t, func() -> void:
					piece.position = from
					if pushed:
						_body(i).pushed(dir, STEP_TIME)
					else:
						_body(i).face(dir)
						_body(i).walk(STEP_TIME)
					create_tween().tween_property(piece, "position", to, STEP_TIME))
				t += STEP_TIME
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
			"fall":
				_later(t, func() -> void: _body(i).defeated())
				t += 0.3
	return t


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
				((_blocks[p] as Node2D).get_node("Sprite") as Sprite2D).texture = _look_picture("block", battle.look(p))
				_place_block(_blocks[p])
			if _blocks.has(p):
				(_blocks[p] as Node2D).visible = is_block
	for piece in _pieces:
		(piece.get_node("Base") as Node2D).queue_redraw()
		(piece.get_node("Plate") as Node2D).queue_redraw()
	queue_redraw()
	_ground.queue_redraw()
	_top.queue_redraw()


func settle() -> void:
	for u in battle.units:
		if u.alive:
			_pieces[u.index].position = _stand(u.pos)


func _dashed_frame(r: Rect2, color: Color, width: float) -> void:
	var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for k in 4:
		draw_dashed_line(c[k], c[(k + 1) % 4], color, width, _t * 0.13, true)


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


func _draw() -> void:
	if battle == null:
		return
	# the plate the squares lie on
	var n := NxBattle.SIZE
	var markers := {}
	var auras := [{}, {}, {}]
	var threats := [{}, {}, {}]
	for u in battle.units:
		if not u.alive:
			continue
		if u.marker.x >= 0:
			markers[u.marker] = UiTheme.SIDE[u.side]
		for c in (battle.aura_squares(u) if u.aura != &"" else []):
			auras[u.side][c] = maxf(auras[u.side].get(c, 0.0), 0.95 if u.index == inspected else 0.6)
		if not u.pending.is_empty():
			var card: Dictionary = u.skills[u.pending.skill]
			var text := ("%d" % battle.skill_damage(u, card)) if int(card.damage) > 0 else ""
			if int(card.push) != 0:
				text += "»" if int(card.push) > 0 else "«"
			for c in battle.pending_area(u):
				threats[u.side][c] = (threats[u.side][c] + "+" + text) if threats[u.side].has(c) else text
	for bolt in battle.bolts:
		for c: Vector2i in bolt.cells:
			var text := "%d⚡" % bolt.damage
			threats[bolt.side][c] = (threats[bolt.side][c] + "+" + text) if threats[bolt.side].has(c) else text
	var aimed := {}
	for cells: Array in aim.get("dirs", []):
		for c: Vector2i in cells:
			aimed[c] = Color(UiTheme.OCHRE, 0.28)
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
			var insets := [0.05, 0.19, 0.12]
			var note := ""
			var note_color: Color = UiTheme.INK
			for side in 3:
				var col: Color = UiTheme.SIDE[side]
				if auras[side].has(p):
					draw_rect(r.grow(-insets[side] * _t), Color(col, 0.08))
					_dashed_frame(r.grow(-insets[side] * _t), Color(col, auras[side][p]), _t * 0.045)
				if side == NxBattle.NEUTRAL:
					continue
				if threats[side].has(p):
					_hatch(r.grow(-(0.02 + 0.07 * side) * _t), Color(col, 0.62 * pulse))
					if threats[side][p] != "":
						note += ("  " if note != "" else "") + threats[side][p]
						note_color = col.darkened(0.2)
			if markers.has(p):
				draw_arc(r.get_center(), _t * 0.25, 0.0, TAU, 40, markers[p], _t * 0.06, true)
			if steps.has(p):
				var harm: int = steps[p].harm
				draw_circle(r.get_center(), _t * 0.13, UiTheme.CINNABAR if harm > 0 else UiTheme.OCHRE)
				draw_arc(r.get_center(), _t * 0.13, 0.0, TAU, 32, UiTheme.INK, 2.0, true)
				if harm > 0:
					note = "−%d" % harm
					note_color = UiTheme.CINNABAR
				elif steps[p].get("tempo", 0) > 0:
					note = "1 T" if steps[p].cost == 0 else "1 T + %d AP" % steps[p].cost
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
	var plate := sheet.grow(_t * 0.1)
	g.draw_rect(Rect2(plate.position + Vector2(0, _t * 0.14), plate.size), Color(UiTheme.INK, 0.85))
	g.draw_rect(plate, Color(0.33, 0.30, 0.27))
	g.draw_rect(plate, UiTheme.INK, false, 3.0)
	var tex := _picture("plain")
	g.draw_texture_rect_region(tex, sheet, Rect2(Vector2.ZERO, Vector2(tex.get_size()) * n / PLAIN_SPAN), ART_TINT)
	if battle.edge_round() > 0 and battle.edge_round() - battle.round_no <= 1:
		for y in n:
			for x in n:
				if battle.on_edge(Vector2i(x, y)):
					g.draw_rect(Rect2(_origin + Vector2(x, y) * _t, Vector2.ONE * _t), Color(UiTheme.INK, 0.28))
	for y in n:
		for x in n:
			if _is_current(Vector2i(x, y)):
				_draw_current(Vector2i(x, y))
			elif battle.ground(Vector2i(x, y)) == NxBattle.SPRING:
				_stain(Vector2(x, y) + Vector2(0.5, 0.5), 0.47, STAIN_HEAL)
			elif battle.ground(Vector2i(x, y)) == NxBattle.HARM:
				var q := Vector2i(x, y)
				var wash := STAIN_HARM
				var open := _harm_open(q)
				_stain(Vector2(q) + Vector2(0.5, 0.5), 0.47, wash)
				for k in [1, 2]:                         # toward the right and down: the stains of one look run together
					if open[k]:
						_stain(Vector2(q) + Vector2(0.5, 0.5) + Vector2(NxBattle.DIRS[k]) * 0.5, 0.3, Color(wash, wash.a * 0.6))
	var line := Color(UiTheme.INK, 0.3)
	for k in range(1, n):
		g.draw_line(_origin + Vector2(k * _t, 0), _origin + Vector2(k * _t, n * _t), line, maxf(1.5, _t * 0.014), true)
		g.draw_line(_origin + Vector2(0, k * _t), _origin + Vector2(n * _t, k * _t), line, maxf(1.5, _t * 0.014), true)
	g.draw_rect(sheet, Color(UiTheme.INK, 0.85), false, 3.0)
	_lay.queue_redraw()
	_round.queue_redraw()


## A layer of painted grounds over the paper of the board: the paper of a picture is cut away there.
func _painted_layer(round: bool, draws: Callable) -> Node2D:
	var layer := Node2D.new()
	layer.show_behind_parent = true
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	layer.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var mat := ShaderMaterial.new()
	mat.shader = load(KEY_SHADER)
	mat.set_shader_parameter(&"round", round)
	layer.material = mat
	layer.draw.connect(draws)
	add_child(layer)
	return layer


## The picture of a rule (`harm`, `block`, `warden`) in the look of `element`; an Element without a picture of its
## own, and a board without a look, take the look of `LOOK_DEFAULT`.
func _look_picture(rule: String, element: StringName) -> Texture2D:
	return _picture(rule + "_" + _look_name(rule, element))


func _look_name(rule: String, element: StringName) -> String:
	var name := String(element).trim_prefix("elem_")
	return name if element != &"" and ResourceLoader.exists(ART_DIR + rule + "_" + name + ".png") else LOOK_DEFAULT[rule]


func _harm_open(p: Vector2i) -> Array[bool]:
	var name := _look_name("harm", battle.look(p))
	var open: Array[bool] = []
	for d: Vector2i in NxBattle.DIRS:          # it grows together with Harm Ground of its own look only
		open.append(battle.inside(p + d) and battle.ground(p + d) == NxBattle.HARM and _look_name("harm", battle.look(p + d)) == name)
	return open


## A stain under a square that hurts or heals: a wash with an uneven rim, so that what the square does is seen
## before its picture is read. `r` in squares; the form is drawn from the place, so it stays from draw to draw.
func _stain(at: Vector2, r: float, color: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(at * 64.0))
	var a := rng.randf() * TAU
	var b := rng.randf() * TAU
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for i in STAIN_POINTS:
		var t := TAU * i / STAIN_POINTS
		var d := Vector2(cos(t), sin(t))
		var reach := r * _t * pow(pow(absf(d.x), 4.0) + pow(absf(d.y), 4.0), -0.25) * (1.0 + 0.1 * sin(3.0 * t + a) + 0.06 * sin(7.0 * t + b))
		inner.append(_origin + at * _t + d * reach * 0.66)
		outer.append(_origin + at * _t + d * reach * 1.1)
	var clear := Color(color, 0.0)
	_ground.draw_colored_polygon(inner, color)
	for i in STAIN_POINTS:
		var j := (i + 1) % STAIN_POINTS
		_ground.draw_polygon(PackedVector2Array([inner[i], inner[j], outer[j], outer[i]]), PackedColorArray([color, color, clear, clear]))


## An Element at random among those with a picture of their own: the look of a board without an Element.
static func random_look(rng: RandomNumberGenerator) -> StringName:
	var with: Array[StringName] = []
	for id in NxContent.element_ids():
		var name := String(id).trim_prefix("elem_")
		if ["harm_", "block_", "warden_"].any(func(rule: String) -> bool: return ResourceLoader.exists(ART_DIR + rule + name + ".png")):
			with.append(id)
	return with[rng.randi_range(0, with.size() - 1)] if not with.is_empty() else &""


func _picture(name: String) -> Texture2D:
	if not _art.has(name):
		_art[name] = load(ART_DIR + name + ".png")
	return _art[name]


func _is_current(p: Vector2i) -> bool:
	return battle.inside(p) and battle.ground(p) >= NxBattle.CURRENT_N and battle.ground(p) <= NxBattle.CURRENT_W


## A Current: a sweep of the brush whose form is the way it carries. Three strokes set in thin and pale and
## swell toward the front, the middle one ahead of the others and ending in a head.
func _draw_current(p: Vector2i) -> void:
	var g := _ground
	var d := Vector2(NxBattle.DIRS[battle.ground(p) - NxBattle.CURRENT_N])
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


## Harm Ground: it lies in the paper, runs on into a neighbour of its kind and runs out everywhere else.
func _draw_lay() -> void:
	var n := NxBattle.SIZE
	for y in n:
		for x in n:
			var p := Vector2i(x, y)
			if not battle.inside(p):
				continue
			var ground := battle.ground(p)
			var whole := Rect2(_origin + Vector2(p) * _t, Vector2.ONE * _t)
			if ground == NxBattle.HARM:
				var tex := _look_picture("harm", battle.look(p))
				var part := Vector2(tex.get_size()) / HARM_SPAN
				var open := _harm_open(p)
				_lay_square(tex, whole, Rect2(Vector2(x, y) * part, part), 0.0, open, 1.0)


## One square of a picture that runs out toward every side that is not `open` (up, right, down, left of the
## picture): nine parts, the outer ones fading.
func _lay_square(tex: Texture2D, r: Rect2, src: Rect2, turn: float, open: Array, strength: float) -> void:
	var at := [0.0, FADE, 1.0 - FADE, 1.0]
	_lay.draw_set_transform(r.get_center(), turn)
	for j in 3:
		for i in 3:
			var points := PackedVector2Array()
			var colors := PackedColorArray()
			var uvs := PackedVector2Array()
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var f := Vector2(at[c.x], at[c.y])
				var full: bool = (c.y > 0 or open[0]) and (c.x < 3 or open[1]) and (c.y < 3 or open[2]) and (c.x > 0 or open[3])
				points.append((f - Vector2(0.5, 0.5)) * r.size)
				colors.append(Color(strength, 0, 0, 1.0 if full else 0.0))
				uvs.append((src.position + f * src.size) / Vector2(tex.get_size()))
			_lay.draw_polygon(points, colors, uvs, tex)
	_lay.draw_set_transform(Vector2.ZERO)


## Spring and Seal: one round picture in the middle of its square, its rim running out.
func _draw_round() -> void:
	var n := NxBattle.SIZE
	for y in n:
		for x in n:
			var p := Vector2i(x, y)
			if not battle.inside(p):
				continue
			var ground := battle.ground(p)
			var whole := Rect2(_origin + Vector2(p) * _t, Vector2.ONE * _t)
			if ground == NxBattle.SPRING:           # the pool in the middle of its picture, without the ones at its corners
				_round.draw_texture_rect(_picture("spring"), whole.grow(_t * 0.14), false, Color(0.76, 0, 0, 1.0))
			elif ground == NxBattle.SEAL:
				_round.draw_texture_rect(_picture("seal"), whole.grow(-_t * 0.03), false, Color(0.97, 0, 0, 1.0))


## What a square says, above the figures.
func _draw_top() -> void:
	for p: Vector2i in _notes:
		var text: String = _notes[p][0]
		var fs := int(_t * 0.21)
		var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at := _rect(p).position + Vector2((_rect(p).size.x - w) / 2.0, _t * (0.3 if _notes[p][2] else 0.52))
		_top.draw_string_outline(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 9, Color(UiTheme.PAPER_LIGHT, 0.95))
		_top.draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _notes[p][1])
