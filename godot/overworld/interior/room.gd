class_name Room
extends Control
## A room seen from above, as the overworld is (docs/concept_art/overworld.md, Rooms): the roof off, the back wall standing,
## the side walls cut to a strip, the front wall low with a gap. It is laid out in the editor; this script reads it and shows
## it at the size of the game. Nothing in it has a rule. The scene's child `Map` holds, in squares of `RoomThing.SQUARE`:
## - `Floor`, a TileMapLayer of `room_tiles.tres`: floor, middle way, doorstep; one walks where a tile is, and out of the
##   room over the doorstep.
## - `Walls`: what is wall or hangs on it, a `RoomThing` each, in the order of the tree; it stops nobody.
## - `Things`: what stands on the floor, a `RoomThing` each; its base stops the feet.
## - `Start`: a Marker2D on the square the tamer comes in on; further ones for its other ways in, by name.
## A `RoomThing` with `leads_to` is a door (`RoomDoor`) or stairs: each room and each storey is a scene of its own, and the
## view fades from one into the next.

const WORLD_SCENE := "res://overworld/world/world_demo.tscn"
const PERSON_MODEL := "res://overworld/player/tamer.glb"
## Squares of the floor one picture of it lies over, each way.
const FLOOR_SPAN := 5.0
## The tiles of `Floor` by their column.
const FLOOR_TILE := 0
const WAY_TILE := 1
const STEP_TILE := 2
## The plain grounds of a floor without a picture, by the tile.
const FLOOR_COLORS: Array[Color] = [Color(0.31, 0.33, 0.37), Color(0.35, 0.345, 0.34), Color(0.45, 0.49, 0.5)]
## The strip of cut stone between the middle way and the floor beside it, and how wide it is in squares.
const KERB_COLOR := Color(0.44, 0.45, 0.46)
const KERB_WIDE := 0.09
## Seconds the view takes to go dark, and to come up again, between two rooms.
const FADE := 0.18
## Around the room.
const OUTSIDE := Color(0.27, 0.32, 0.34)
## Squares round the floor the view may show: the back wall above it, the cut walls beside and below it.
const ROUND := Vector4(0.23, 2.0, 0.23, 0.0)
## The light of a fire on the floor: its color and its width in squares.
const GLOW := Color(0.95, 0.5, 0.2, 0.2)
const GLOW_WIDE := 5.0

## The pictures of the floor and of the middle way, by name.
@export var floor_pictures: Array[String] = []
## The colors of its plain grounds while the pictures are missing, by the tile; empty takes `FLOOR_COLORS`.
@export var floor_tones: Array[Color] = []
## Where the doorstep leads: a room of the same building and the marker there, or, empty, out onto the map.
@export_file("*.tscn") var out_to := ""
@export var out_at := "Start"

## The marker the next room lets the tamer in at; empty for its `Start`.
static var _arrive := ""
static var _faded := false                 # whether the room comes up out of the dark

var _t := 96.0
var _world: Node2D
var _shadows: Node2D
var _stage: Node2D
var _shadow_pic: Texture2D
var _solids: Array[Rect2] = []            # the bases of the things, in squares
var _player: Node2D
var _player_shadow: Sprite2D
var _walker: Walker                       # the tamer's feet and how they walk, as outside
var _floor: TileMapLayer
var _area: Rect2                           # what the view may show, in squares
var _glows: Array[Sprite2D] = []
var _clock := 0.0
var _pause: PauseMenu
var _glide := Glide.new()
var _ways: Array[RoomThing] = []
var _doors := {}                           # RoomThing -> RoomDoor
var _dark: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := CanvasLayer.new()
	back.layer = -1
	var plain := ColorRect.new()
	plain.color = OUTSIDE
	plain.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.add_child(plain)
	add_child(back)
	_t = floorf(get_viewport_rect().size.y / WorldMeasure.ROWS_SEEN)
	_world = Node2D.new()
	add_child(_world)
	_floor = $Map/Floor
	$Map.visible = false                      # the plan; the room is built from it
	var used := Rect2(_floor.get_used_rect())
	_area = used.grow_individual(ROUND.x, ROUND.y, ROUND.z, ROUND.w)
	_lay_floor()
	_shadows = Node2D.new()
	_world.add_child(_shadows)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	for n in $Map/Walls.get_children():
		var part := n as RoomThing
		var holder: Node2D
		if part.what.ends_with("_door"):
			holder = RoomDoor.of(part.what, Vector2(part.size().x, part.size().z * Placeholder.FRONT) * _t)
			_doors[part] = holder
		else:
			holder = _picture_of(part)
		if part.leads_to != "":
			_ways.append(part)
		if part.what.ends_with("_stairs_down"):     # one goes round the opening
			_solids.append(Rect2(part.foot() - Vector2(part.size().x / 2.0, part.size().y - 0.5), Vector2(part.size().x, part.size().y - 0.5)))
		elif part.what.ends_with("_stairs"):        # and onto the flight from its foot alone
			for side: float in [-1.0, 1.0]:
				_solids.append(Rect2(part.foot() + Vector2(side * part.size().x / 2.0 - 0.04, -part.size().y), Vector2(0.08, part.size().y - 0.1)))
		_area = _area.expand(Vector2(_area.position.x, part.foot().y))
		holder.position = part.foot() * _t
		_world.add_child(holder)
	_world.move_child(_shadows, -1)
	_world.move_child(_stage, -1)
	for n in $Map/Things.get_children():
		_place(n as RoomThing)
	_player = BodyFigure.of_model(load(PERSON_MODEL), _t * WorldMeasure.PERSON_SIZE, WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
	_stage.add_child(_player)
	_player_shadow = _shadow(Vector2.ZERO, 0.55, 0.36, 0.7)
	_walker = Walker.new(_player, _fits)
	var at: Marker2D = $Map.get_node_or_null(_arrive if _arrive != "" else "Start")
	if at == null:
		at = $Map/Start
	_arrive = ""
	_walker.pos = at.position / RoomThing.SQUARE
	_player.position = Glide.on_pixels(_walker.pos * _t, get_viewport())
	_player.face(Vector2.UP.rotated(at.rotation), true)
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.add_entry("Inner world (%s)" % UiTheme.key_text(&"inner_world"), _to_inner_world)
	_build_ui()
	var over := CanvasLayer.new()
	add_child(over)
	_dark = ColorRect.new()
	_dark.color = Color.BLACK
	_dark.modulate.a = 1.0 if _faded else 0.0
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.add_child(_dark)
	if _faded:
		create_tween().tween_property(_dark, "modulate:a", 0.0, FADE)
	_faded = false
	_world.position = Glide.on_pixels(_camera(_player.position), get_viewport())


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
	var menu := Button.new()
	menu.text = "Menu (%s)" % UiTheme.key_text(&"pause")
	menu.custom_minimum_size = Vector2(110, 48)
	menu.pressed.connect(_pause.open)
	bar.add_child(menu)
	var hint := Label.new()
	hint.text = "Walk: %s %s %s %s (faster with %s)" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east"), UiTheme.key_text(&"world_run")]
	hint.add_theme_color_override("font_color", UiTheme.INK)
	hint.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
	hint.add_theme_constant_override("outline_size", 8)
	bar.add_child(hint)


## On into the room `scene`, in at its marker `at`.
func _go(scene: String, at: String) -> void:
	set_process(false)
	_arrive = at
	_faded = true
	var t := create_tween()
	t.tween_property(_dark, "modulate:a", 1.0, FADE)
	t.tween_callback(func() -> void: get_tree().change_scene_to_file(scene))


func _leave() -> void:
	get_tree().change_scene_to_file(WORLD_SCENE)


# ---------------------------------------------------------------- the room

func _tile_at(c: Vector2i) -> int:
	return _floor.get_cell_atlas_coords(c).x


## Whether the tamer's feet have room at `p`: on the floor, clear of the base of every thing (one it already stands in
## does not hold it).
func _fits(p: Vector2) -> bool:
	var feet := Walker.box(p)
	for corner: Vector2 in [feet.position, Vector2(feet.end.x, feet.position.y), Vector2(feet.position.x, feet.end.y), feet.end]:
		if _tile_at(Vector2i(corner.floor())) < 0:
			return false
	var now := Walker.box(_walker.pos)
	for b in _solids:
		if b.intersects(feet) and not b.intersects(now):
			return false
	return true


## Each kind of tile in one node: its picture running on over all its squares, or a plain ground.
func _lay_floor() -> void:
	for tile in FLOOR_COLORS.size():
		var path := RoomThing.ART % floor_pictures[tile] if tile < floor_pictures.size() else ""
		var full: Texture2D = load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Placeholder.ground(floor_tones[tile] if tile < floor_tones.size() else FLOOR_COLORS[tile]))
		var tex := Pixels.small(full, roundi(_t * FLOOR_SPAN / Pixels.BLOCK))
		var part := Node2D.new()
		part.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		part.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		part.material = Pixels.look()
		part.draw.connect(func() -> void:
			for c in _floor.get_used_cells():
				if _tile_at(c) == tile:
					part.draw_texture_rect_region(tex, Rect2(Vector2(c) * _t, Vector2.ONE * _t),
							Rect2(Vector2(c) / FLOOR_SPAN * tex.get_size(), tex.get_size() / FLOOR_SPAN)))
		_world.add_child(part)
	var kerb := Node2D.new()
	kerb.draw.connect(func() -> void:
		for c in _floor.get_used_cells():
			for side: int in [0, 1]:
				if _tile_at(c) == WAY_TILE and _tile_at(c + Vector2i(side * 2 - 1, 0)) == FLOOR_TILE:
					var r := Rect2((c.x + side - KERB_WIDE / 2.0) * _t, c.y * _t, KERB_WIDE * _t, _t)
					kerb.draw_rect(r, KERB_COLOR)
					for x in [r.position.x, r.end.x]:
						kerb.draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), KERB_COLOR.darkened(0.45), Pixels.BLOCK * 1.5)
					kerb.draw_line(r.position, r.position + Vector2(r.size.x, 0), KERB_COLOR.darkened(0.35), Pixels.BLOCK))
	_world.add_child(kerb)


## The thing as the game shows it, its foot at the middle of the node: its picture, or a block with its name.
func _picture_of(thing: RoomThing) -> Node2D:
	var holder := Node2D.new()
	var size := thing.size()
	var s := Sprite2D.new()
	if thing.texture != null:
		s.texture = thing.texture
	elif thing.what.contains("_stairs"):
		s.texture = Placeholder.stairs(Vector2(size.x, size.y), size.z, RoomThing.BLOCK_COLOR)
	else:
		s.texture = Placeholder.thing(Vector2(size.x, size.y), size.z, RoomThing.BLOCK_COLOR)
	s.scale = Vector2.ONE * _t * size.x / s.texture.get_width()
	Pixels.dress(s)
	s.flip_h = thing.flip_h
	var shown := Vector2(s.texture.get_size()) * s.scale
	s.position = Vector2(0, -shown.y / 2.0)
	holder.add_child(s)
	if thing.texture == null and size.x > 0.5 and not thing.what.contains("_stairs"):
		Placeholder.name_it(holder, s, thing.what.get_slice("_", 1).capitalize(), _t)
	if thing.texture != null and RoomThing.FIRE.has(thing.what):
		var at: Rect2 = RoomThing.FIRE[thing.what]
		var fire := ColorRect.new()
		fire.position = Vector2(-shown.x / 2.0, -shown.y) + at.position * shown
		fire.size = at.size * shown
		fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://overworld/interior/fire.gdshader")
		mat.set_shader_parameter("cells", (fire.size / (Pixels.BLOCK * 1.5)).round())
		fire.material = mat
		holder.add_child(fire)
	return holder


## A thing that stands: its base stops the feet, a soft shadow lies at its foot, a fire lights the floor before it.
func _place(thing: RoomThing) -> void:
	var holder := _picture_of(thing)
	var size := thing.size()
	holder.position = thing.foot() * _t
	_stage.add_child(holder)
	_solids.append(Rect2(thing.foot() - Vector2(size.x * 0.45, size.y), Vector2(size.x * 0.9, size.y)))
	_shadow(holder.position - Vector2(0, _t * 0.05), size.x * 1.1, 0.3, 0.7)
	if thing.texture != null and RoomThing.FIRE.has(thing.what):
		var glow := _shadow(holder.position + Vector2(0, _t * 0.35), GLOW_WIDE, 0.6)
		glow.texture = _soft(GLOW)
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		glow.material = mat
		_glows.append(glow)


## A soft round shadow `wide` squares wide, its middle at `at`, flattened as seen from above.
func _shadow(at: Vector2, wide: float, flat := 0.36, dark := 0.55) -> Sprite2D:
	if _shadow_pic == null:
		_shadow_pic = _soft(Color(0.06, 0.04, 0.02, 0.8))
	var s := Sprite2D.new()
	s.texture = _shadow_pic
	s.position = at
	s.scale = Vector2(1.0, flat) * _t * wide / 128.0
	s.modulate.a = clampf(dark, 0.0, 1.0)
	_shadows.add_child(s)
	return s


## A round spot of `color`, fading to its rim.
func _soft(color: Color) -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, color)
	g.set_color(1, Color(color, 0.0))
	g.add_point(0.6, Color(color, color.a * 0.6))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t


# ---------------------------------------------------------------- walking

func _camera(eye: Vector2) -> Vector2:
	var view := get_viewport_rect().size
	var size := _area.size * _t
	var from := _area.position * _t
	var at := view / 2.0 - eye
	var out := Vector2.ZERO
	for axis in 2:
		out[axis] = (view[axis] - size[axis]) / 2.0 - from[axis] if size[axis] <= view[axis] else clampf(at[axis], view[axis] - size[axis] - from[axis], -from[axis])
	return out


func _process(delta: float) -> void:
	_clock += delta
	for glow in _glows:                       # the light flickers with the fire
		glow.modulate.a = 0.82 + 0.1 * sin(_clock * 5.0) + 0.08 * sin(_clock * 13.0 + 1.3)
	var dir := _walker.wanted()
	if dir != Vector2.ZERO:
		_walk(dir, delta)
		if not is_inside_tree():          # it went through a door: this place is left
			return
	_player_shadow.position = _player.position
	for part: RoomThing in _doors:
		_doors[part].see(part.foot().distance_to(_walker.pos))
	_world.position = _glide.follow(_camera(_walker.pos * _t), _camera(_player.position), delta, get_viewport())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inner_world"):
		get_viewport().set_input_as_handled()
		_to_inner_world()


## Into the inner world; it comes back into the room, at the door.
func _to_inner_world() -> void:
	InnerWorld.back = scene_file_path
	get_tree().change_scene_to_file("res://overworld/inner_world/inner_world.tscn")


## The tamer walks in `dir` for `delta` seconds (`Walker`); through a door, over stairs or over the doorstep it goes on.
func _walk(dir: Vector2, delta: float) -> void:
	for part in _ways:
		var way := part.way()
		if not way.is_empty() and Vector2(way.to).dot(dir) > 0.5 and Rect2(part.foot() + way.on.position, way.on.size).has_point(_walker.pos + Walker.FOOT.position * Vector2(0, 1)):
			_go(part.leads_to, part.arrive)
			return
	if not _walker.walk(dir, delta):
		return
	_player.position = Glide.on_pixels(_walker.pos * _t, get_viewport())
	if _tile_at(_walker.square()) == STEP_TILE and _walker.pos.y > floorf(_walker.pos.y) + 0.6:
		if out_to != "":
			_go(out_to, out_at)
		else:
			set_process(false)
			_leave()
