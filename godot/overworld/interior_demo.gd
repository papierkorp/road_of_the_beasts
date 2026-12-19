extends Control
## The inside of a house seen from above, as the overworld is: a room of 7 × 5 squares with a wooden floor, a mat of
## tatami under the bed, a wall of paper panels at the back and the door in the front wall. It is a picture to judge
## the look by, like `world_demo.gd`: nothing in it has a rule. The tamer walks freely, as outside; walking out
## through the door leaves the house.

const WORLD_SCENE := "res://overworld/world_demo.tscn"
const ART := "res://assets/overworld/interior_%s.png"
const PERSON_MODEL := "res://assets/overworld/tamer.glb"
## The tamer at the measure and in the view of the map outside (`world_demo.gd`).
const PERSON_SIZE := 0.86
const STEP_TIME := 0.24
const SPEED := 4.0
## The tamer's feet as a box round its feet, in squares, as outside.
const FOOT := Rect2(-0.22, -0.14, 0.44, 0.2)
const ROWS_SEEN := 7.0
## A little larger than the small house is outside (4 × 3), so that its things stand close, as in a lived-in room.
const COLS := 7
## The floor lies on rows `FLOOR_TOP` to `FLOOR_TOP + FLOOR_ROWS - 1`; the wall of screens is the two rows above, the
## front wall one row below it, with the door in the columns `DOOR`.
const FLOOR_TOP := 2
const FLOOR_ROWS := 5
const DOOR: Array[int] = [3]
## Squares of the floor one picture of it lies over, each way.
const WOOD_SPAN := 4.0
const TATAMI_SPAN := 3.0
const TATAMI := Rect2i(0, 2, 2, 3)
const WOOD := Color(0.42, 0.29, 0.2)
## Each: the picture, the square of its left foot, the squares along the row its foot is centred on, how many squares wide it is
## drawn (against the tamer, about 1 square high: [the sizes](../../docs/concept_art/overworld.md#sizes)), whether it is
## turned over.
const THINGS: Array[Dictionary] = [
	{pic = "bed", at = Vector2i(0, 3), blocks = 1, wide = 0.9, flip = false},
	{pic = "lantern", at = Vector2i(1, 2), blocks = 1, wide = 0.5, flip = false},
	{pic = "shelf", at = Vector2i(2, 2), blocks = 1, wide = 0.95, flip = false},
	{pic = "chair", at = Vector2i(3, 3), blocks = 1, wide = 0.45, flip = false},
	{pic = "chair", at = Vector2i(4, 3), blocks = 1, wide = 0.45, flip = false},
	{pic = "table", at = Vector2i(3, 4), blocks = 2, wide = 1.05, flip = false},
	{pic = "chest", at = Vector2i(4, 2), blocks = 1, wide = 0.8, flip = false},
	{pic = "stove", at = Vector2i(6, 2), blocks = 1, wide = 0.95, flip = false},
	{pic = "jar", at = Vector2i(6, 3), blocks = 1, wide = 0.75, flip = false},
	{pic = "lantern", at = Vector2i(5, 4), blocks = 1, wide = 0.5, flip = false},
	{pic = "screen", at = Vector2i(0, 5), blocks = 2, wide = 1.2, flip = false},
	{pic = "plant", at = Vector2i(6, 6), blocks = 1, wide = 0.45, flip = false},
]
## How deep each thing stops the feet behind its foot line, in squares; it stops 0.85 of its width. Only its base
## stops, so that one walks close round it; the bed is longer than a square.
const DEEP := {"bed": 1.85, "table": 0.75, "chair": 0.4, "lantern": 0.3, "shelf": 0.4, "chest": 0.5, "stove": 0.6,
		"jar": 0.45, "screen": 0.25, "plant": 0.35}
const DIRS := {&"world_north": Vector2i(0, -1), &"world_south": Vector2i(0, 1), &"world_west": Vector2i(-1, 0), &"world_east": Vector2i(1, 0)}

var _t := 96.0
var _world: Node2D
var _shadows: Node2D
var _stage: Node2D
var _shadow_pic: Texture2D
var _solids: Array[Rect2] = []            # the bases of the things, in squares
var _player: Node2D
var _player_shadow: Sprite2D
var _player_at := Vector2i(3, 6)
var _pos := Vector2.ZERO                  # the tamer's feet, in squares
var _walk_clock := 0.0
var _heading := Vector2.ZERO
var _route: Array[Vector2i] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := CanvasLayer.new()
	back.layer = -1
	back.add_child(UiTheme.paper_rect())
	add_child(back)
	_t = floorf(get_viewport_rect().size.y / ROWS_SEEN)
	_world = Node2D.new()
	add_child(_world)
	_lay_floor()
	_shadows = Node2D.new()
	_world.add_child(_shadows)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	_lay_walls()
	for thing in THINGS:
		_place(thing)
	_player = BodyFigure.of_model(load(PERSON_MODEL), _t * PERSON_SIZE, 45.0, 0.0, true)
	_stage.add_child(_player)
	_player_shadow = _shadow(Vector2.ZERO, 0.55, 0.36, 0.7)
	_pos = _feet(_player_at) / _t
	_player.position = _pos * _t
	_player.face(Vector2(0, -1), true)
	_build_ui()
	_world.position = _camera()


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var bar := HBoxContainer.new()
	bar.theme = theme
	bar.position = Vector2(14, 12)
	bar.add_theme_constant_override("separation", 12)
	ui.add_child(bar)
	var leave := Button.new()
	leave.text = "Leave"
	leave.custom_minimum_size = Vector2(110, 48)
	leave.pressed.connect(_leave)
	bar.add_child(leave)
	var hint := Label.new()
	hint.text = "Walk: %s %s %s %s, or tap a square. The door is at the bottom" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east")]
	hint.add_theme_color_override("font_color", UiTheme.INK)
	hint.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
	hint.add_theme_constant_override("outline_size", 8)
	bar.add_child(hint)


func _leave() -> void:
	get_tree().change_scene_to_file(WORLD_SCENE)


# ---------------------------------------------------------------- the room

func _feet(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.72)) * _t


## Whether square `c` is floor or the door and the tamer's feet have room on its middle (for a way to a tapped square).
func _walkable(c: Vector2i) -> bool:
	if not (c.y == FLOOR_TOP + FLOOR_ROWS and c.x in DOOR) and not (c.x >= 0 and c.x < COLS and c.y >= FLOOR_TOP and c.y < FLOOR_TOP + FLOOR_ROWS):
		return false
	var feet := Rect2(_feet(c) / _t + FOOT.position, FOOT.size)
	for b in _solids:
		if b.intersects(feet):
			return false
	return true


## Whether the tamer's feet have room at `p`: on the floor or in the door, clear of the base of every thing (one it
## already stands in does not hold it).
func _fits(p: Vector2) -> bool:
	var feet := Rect2(p + FOOT.position, FOOT.size)
	var bottom := float(FLOOR_TOP + FLOOR_ROWS)
	if feet.position.x < 0.0 or feet.end.x > COLS or feet.position.y < FLOOR_TOP + 0.1:
		return false
	if feet.end.y > bottom:
		for x in [feet.position.x, feet.end.x - 0.001]:
			if int(floorf(x)) not in DOOR:
				return false
	var now := Rect2(_pos + FOOT.position, FOOT.size)
	for b in _solids:
		if b.intersects(feet) and not b.intersects(now):
			return false
	return true


## A floor picture tiled over `rect` (in squares), `span` squares to a tile.
func _tile(pic: String, rect: Rect2i, span: float) -> Sprite2D:
	var tex: Texture2D = load(ART % pic)
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(Vector2.ZERO, Vector2(rect.size) * tex.get_width() / span)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.scale = Vector2.ONE * _t * span / tex.get_width()
	s.position = Vector2(rect.position) * _t
	return s


func _lay_floor() -> void:
	_world.add_child(_tile("floor_wood", Rect2i(0, FLOOR_TOP, COLS, FLOOR_ROWS), WOOD_SPAN))
	_world.add_child(_tile("floor_tatami", TATAMI, TATAMI_SPAN))
	var edge := Node2D.new()
	edge.draw.connect(func() -> void:
		edge.draw_rect(Rect2(Vector2(TATAMI.position) * _t, Vector2(TATAMI.size) * _t), UiTheme.INK, false, maxf(3.0, _t * 0.04))
		edge.draw_rect(Rect2(Vector2(0, FLOOR_TOP) * _t, Vector2(COLS, FLOOR_ROWS) * _t), Color(UiTheme.INK, 0.25), false, 2.0))
	_world.add_child(edge)
	var mat := ColorRect.new()                    # the doorstep
	mat.color = Color(0.74, 0.7, 0.62)
	mat.position = Vector2(DOOR[0], FLOOR_TOP + FLOOR_ROWS) * _t
	mat.size = Vector2(DOOR.size(), 1) * _t
	_world.add_child(mat)


## The wall of paper panels at the back, wood along the sides and the front with the door left open.
func _lay_walls() -> void:
	var pic: Texture2D = load(ART % "wall")
	var pieces := ceili(COLS / 2.0)
	var wide := float(COLS) / pieces
	for k in pieces:
		var s := Sprite2D.new()
		s.texture = pic
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.scale = Vector2.ONE * _t * wide / pic.get_width()
		s.position = Vector2((k + 0.5) * wide * _t, FLOOR_TOP * _t - pic.get_height() * s.scale.y / 2.0 + _t * 0.04)
		var holder := Node2D.new()                # behind everything that stands
		holder.z_index = -1
		holder.add_child(s)
		_world.add_child(holder)
	var beams: Array[Rect2] = [
		Rect2(-0.3, 0.0, 0.3, FLOOR_TOP + FLOOR_ROWS + 1.3),
		Rect2(COLS, 0.0, 0.3, FLOOR_TOP + FLOOR_ROWS + 1.3),
		Rect2(0.0, FLOOR_TOP + FLOOR_ROWS, DOOR[0], 0.3),
		Rect2(DOOR[-1] + 1, FLOOR_TOP + FLOOR_ROWS, COLS - DOOR[-1] - 1, 0.3),
	]
	var wall := Node2D.new()
	wall.z_index = 2
	wall.draw.connect(func() -> void:
		for b in beams:
			var r := Rect2(b.position * _t, b.size * _t)
			wall.draw_rect(r, WOOD)
			wall.draw_rect(r, UiTheme.INK, false, maxf(2.5, _t * 0.03)))
	_world.add_child(wall)


## One piece of furniture: its picture with the middle of its foot on its squares; its base stops the feet (`DEEP`).
func _place(thing: Dictionary) -> void:
	var at: Vector2i = thing.at
	var pic: Texture2D = load(ART % thing.pic)
	var holder := Node2D.new()
	holder.position = Vector2(at.x + float(thing.blocks) / 2.0, at.y + 0.85) * _t
	var s := Sprite2D.new()
	s.texture = pic
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.scale = Vector2.ONE * _t * float(thing.wide) / pic.get_width()
	s.flip_h = thing.flip
	s.position = Vector2(0, _t * 0.12 - pic.get_height() * s.scale.y / 2.0)
	holder.add_child(s)
	_stage.add_child(holder)
	var base := Vector2(float(thing.wide) * 0.85, DEEP.get(thing.pic, 0.4))
	_solids.append(Rect2(holder.position / _t + Vector2(-base.x / 2.0, 0.12 - base.y), base))
	# A soft shadow at its foot, as outside: the pictures are seen from the front, so the foot is their lowest line.
	_shadow(holder.position + Vector2(0, _t * 0.08), float(thing.wide) * 0.95, 0.3, 0.7)


## A soft round shadow `wide` squares wide, its middle at `at`, flattened as seen from above.
func _shadow(at: Vector2, wide: float, flat := 0.36, dark := 0.55) -> Sprite2D:
	if _shadow_pic == null:
		var g := Gradient.new()
		g.set_color(0, Color(0.06, 0.04, 0.02, 0.8))
		g.set_color(1, Color(0.06, 0.04, 0.02, 0.0))
		g.add_point(0.6, Color(0.06, 0.04, 0.02, 0.55))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 128
		t.height = 128
		_shadow_pic = t
	var s := Sprite2D.new()
	s.texture = _shadow_pic
	s.position = at
	s.scale = Vector2(1.0, flat) * _t * wide / 128.0
	s.modulate.a = clampf(dark, 0.0, 1.0)
	_shadows.add_child(s)
	return s


# ---------------------------------------------------------------- walking

func _camera() -> Vector2:
	var view := get_viewport_rect().size
	var size := Vector2(COLS + 0.6, FLOOR_TOP + FLOOR_ROWS + 1.3) * _t
	var at := view / 2.0 - _player.position
	var out := Vector2.ZERO
	for axis in 2:
		out[axis] = (view[axis] - size[axis]) / 2.0 + 0.3 * _t if size[axis] <= view[axis] else clampf(at[axis], view[axis] - size[axis] + 0.3 * _t, 0.3 * _t)
	return out


func _process(delta: float) -> void:
	_world.position = _world.position.lerp(_camera(), minf(1.0, delta * 9.0))
	_player_shadow.position = _player.position
	var dir := Input.get_vector(&"world_west", &"world_east", &"world_north", &"world_south")
	if dir != Vector2.ZERO:
		_route.clear()
	elif not _route.is_empty():
		var to := _feet(_route[0]) / _t
		if _pos.distance_to(to) < 0.08:
			_route.pop_front()
		else:
			dir = (to - _pos).normalized()
	if dir == Vector2.ZERO:
		_walk_clock = 0.0
		return
	_walk(dir, delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"world_walk") and event is InputEventMouse:
		var c := Vector2i((((event as InputEventMouse).position - _world.position) / _t).floor())
		_route = _way(_player_at, c)
		get_viewport().set_input_as_handled()


## The tamer walks freely in `dir` for `delta` seconds, sliding along what stops it; out through the door it leaves.
func _walk(dir: Vector2, delta: float) -> void:
	if dir.normalized().dot(_heading) < 0.7 or _walk_clock <= 0.0:
		_player.face(dir)
		_heading = dir.normalized()
	var step := dir * SPEED * delta
	var was := _pos
	if _fits(_pos + Vector2(step.x, 0)):
		_pos.x += step.x
	if _fits(_pos + Vector2(0, step.y)):
		_pos.y += step.y
	elif step.x == 0.0:                       # stopped going up or down: slide towards the middle of the square
		var nudge := clampf(floorf(_pos.x) + 0.5 - _pos.x, -absf(step.y), absf(step.y))
		if _fits(_pos + Vector2(nudge, step.y)):
			_pos += Vector2(nudge, step.y)
	if _pos == was:
		_walk_clock = 0.0
		_route.clear()
		return
	_player_at = Vector2i(_pos.floor())
	_player.position = _pos * _t
	_walk_clock -= delta
	if _walk_clock <= 0.0:
		_player.walk(STEP_TIME)
		_walk_clock = STEP_TIME
	if _pos.y > FLOOR_TOP + FLOOR_ROWS + 0.5:
		set_process(false)
		_leave()


## The shortest way over free squares, without the first one; empty when there is none.
func _way(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not _walkable(to) or from == to:
		return out
	var came := {from: from}
	var open: Array[Vector2i] = [from]
	while not open.is_empty() and not came.has(to):
		var c: Vector2i = open.pop_front()
		for d: Vector2i in DIRS.values():
			var n := c + d
			if not came.has(n) and _walkable(n):
				came[n] = c
				open.append(n)
	if not came.has(to):
		return out
	var c := to
	while c != from:
		out.push_front(c)
		c = came[c]
	return out
