class_name BodyFigure
extends Node2D
## A body (`MonsterBody`) shown in 2D: rendered into a picture by a small view of its own (`make_view`), its feet
## on this node. It moves under the same names as a `SheetFigure`, and the body makes the movement.
## Look only: no rule reads it.

const VIEW_PX := 384
const VIEW_UNITS := 2.1
const CAM_PITCH := 30.0
## The angle the camera stands to the side of a body, in degrees: at 0 a body that looks down the board is seen
## straight from the front. A little to the side, so that it looks the way it moves and still shows some depth.
const CAM_YAW := 6.0
const LOOK_Y := 0.6
## How far toward the front of its ground a figure in the overworld is sorted: 0 its feet, 1 the front.
const SORT_AHEAD := 0.5

var body: MonsterBody
var _sprite: Sprite2D
var _pitch := CAM_PITCH
## How much taller the picture is shown than rendered: 1 on the board; in the overworld 1 / cos(pitch) if nothing else is given, so that a
## height of one unit is as high on screen as a ground of one unit is deep.
var _stretch := 1.0
## Pixels of the picture it is rendered into, each way: in the overworld as many as it covers on screen, stretched,
## so that a large figure stays sharp.
var _px := VIEW_PX
## In the overworld (`upright`): the corners of the body's ground at rest, as (x, z) in units. The picture is sorted
## among the things of the overworld halfway between its feet and the front of this ground as the body now turns
## (`SORT_AHEAD`): a long body's front legs are seldom drawn behind grass they stand before, and it still stands in
## the grass of its own square.
var _ground := PackedVector2Array()
## Pixels on screen of one unit, and where the picture stands above the feet.
var _unit := 0.0
var _lift := 0.0


static func has_model(species: StringName) -> bool:
	return ResourceLoader.exists(MonsterBody.MODELS + String(species) + ".glb")


## The body of `species` as a figure `square` pixels large; `pitch` and `yaw` the camera's angles, `upright` to
## stretch the picture to the oblique view of the overworld, by `stretch` if it is given (1: as rendered).
static func create(species: StringName, square: float, pitch := CAM_PITCH, yaw := CAM_YAW, upright := false, stretch := 0.0) -> BodyFigure:
	var sp := NxContent.species(species)
	return of_body(MonsterBody.of_species(species, sp.look_kin as MonsterBody.Kin, sp.look_color, sp.look_body,
			sp.element), square, pitch, yaw, upright, stretch)


## The model `scene` as a figure `square` pixels large.
static func of_model(scene: PackedScene, square: float, pitch := CAM_PITCH, yaw := CAM_YAW, upright := false, stretch := 0.0) -> BodyFigure:
	return of_body(MonsterBody.of_model(scene), square, pitch, yaw, upright, stretch)


static func of_body(p_body: MonsterBody, square: float, pitch := CAM_PITCH, yaw := CAM_YAW, upright := false, stretch := 0.0) -> BodyFigure:
	var f := BodyFigure.new()
	f.body = p_body
	f.body.view_yaw = deg_to_rad(yaw)
	f._pitch = pitch
	if upright:
		f._stretch = stretch if stretch > 0.0 else 1.0 / cos(deg_to_rad(pitch))
		f._px = clampi(ceili(square * VIEW_UNITS * f._stretch), VIEW_PX, 2048)
	var view := make_view(pitch, yaw, f._px)
	view.add_child(f.body)
	f.add_child(view)
	f._sprite = Sprite2D.new()
	f._sprite.texture = view.get_texture()
	f._sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	f.add_child(f._sprite)
	f.resize(square)
	if upright:
		f._ground = _ground_of(f.body)
		f.y_sort_enabled = true
	f.set_process(upright)
	return f


func resize(square: float) -> void:
	_sprite.scale = Vector2(1.0, _stretch) * square / (_px / VIEW_UNITS)
	_unit = square
	_lift = -LOOK_Y * cos(deg_to_rad(_pitch)) * _stretch * square
	_sprite.position = Vector2(0, _lift)
	_sprite.offset = Vector2.ZERO


## The picture stands `SORT_AHEAD` of the way to the front of the body's ground and is drawn up from there, so that it
## sorts by that point.
func _process(_delta: float) -> void:
	var yaw := body.rotation.y
	var front := 0.0
	for g in _ground:
		front = maxf(front, -g.x * sin(yaw) + g.y * cos(yaw))
	var ahead := SORT_AHEAD * front * _unit * sin(deg_to_rad(_pitch)) * _stretch
	_sprite.position = Vector2(0, ahead)
	_sprite.offset = Vector2(0, (_lift - ahead) / _sprite.scale.y)


## The corners of the box round every mesh of `b` at rest, on the ground: (x, z) in the body's own units.
static func _ground_of(b: MonsterBody) -> PackedVector2Array:
	var out := PackedVector2Array()
	for mi: MeshInstance3D in b.find_children("*", "MeshInstance3D", true, false):
		if mi.get_parent() is MeshInstance3D:      # an ink line on its mesh
			continue
		var to_body := Transform3D.IDENTITY
		var n: Node3D = mi
		while n != b:
			to_body = n.transform * to_body
			n = n.get_parent()
		var box := mi.get_aabb()
		for i in 8:
			var p := to_body * box.get_endpoint(i)
			out.append(Vector2(p.x, p.z))
	return out


func face(dir: Vector2, at_once := false) -> void:
	body.face(dir, at_once)


func walk(seconds: float) -> void:
	body.walk(seconds)


func cast() -> void:
	body.cast()


## A small world of its own that renders one figure with a clear ground.
static func make_view(pitch := CAM_PITCH, yaw := CAM_YAW, px := VIEW_PX) -> SubViewport:
	var v := SubViewport.new()
	v.size = Vector2i(px, px)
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
	var dir := Vector3(sin(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)), sin(deg_to_rad(pitch)),
			cos(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)))
	cam.transform = Transform3D(Basis.looking_at(-dir, Vector3.UP), target + dir * 20.0)
	cam.current = true
	v.add_child(cam)
	return v
