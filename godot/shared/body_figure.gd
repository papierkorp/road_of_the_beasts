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
const EDGE_SHADER := "res://shared/figure_edge.gdshader"

var body: MonsterBody
var _sprite: Sprite2D
var _pitch := CAM_PITCH
## How much taller the picture is shown than rendered: 1 on the board; in the overworld 1 / cos(pitch), so that a
## height of one unit is as high on screen as a ground of one unit is deep.
var _stretch := 1.0
## Pixels of the picture it is rendered into, each way: in the overworld as many as it covers on screen, stretched,
## so that a large figure stays sharp.
var _px := VIEW_PX


static func has_model(species: StringName) -> bool:
	return ResourceLoader.exists(MonsterBody.MODELS + String(species) + ".glb")


## The body of `species` as a figure `square` pixels large; `pitch` and `yaw` the camera's angles, `upright` to
## stretch the picture to the oblique view of the overworld.
static func create(species: StringName, square: float, pitch := CAM_PITCH, yaw := CAM_YAW, upright := false) -> BodyFigure:
	var sp := NxContent.species(species)
	return of_body(MonsterBody.of_species(species, sp.look_kin as MonsterBody.Kin, sp.look_color, sp.look_body,
			sp.element, sp.look_strike), square, pitch, yaw, upright)


## The model `scene` as a figure `square` pixels large.
static func of_model(scene: PackedScene, square: float, pitch := CAM_PITCH, yaw := CAM_YAW, upright := false) -> BodyFigure:
	return of_body(MonsterBody.of_model(scene), square, pitch, yaw, upright)


static func of_body(p_body: MonsterBody, square: float, pitch := CAM_PITCH, yaw := CAM_YAW, upright := false) -> BodyFigure:
	var f := BodyFigure.new()
	f.body = p_body
	f.body.view_yaw = deg_to_rad(yaw)
	f._pitch = pitch
	f._stretch = 1.0 / cos(deg_to_rad(pitch)) if upright else 1.0
	if upright:
		f._px = clampi(ceili(square * VIEW_UNITS * f._stretch), VIEW_PX, 2048)
	var view := make_view(pitch, yaw, f._px)
	view.add_child(f.body)
	f.add_child(view)
	f._sprite = Sprite2D.new()
	f._sprite.texture = view.get_texture()
	f._sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	f.add_child(f._sprite)
	f.resize(square)
	return f


func resize(square: float) -> void:
	_sprite.scale = Vector2(1.0, _stretch) * square / (_px / VIEW_UNITS)
	_sprite.position = Vector2(0, -LOOK_Y * cos(deg_to_rad(_pitch)) * _stretch * square)


## For the trial of the looks in the overworld: `world_light` lights the figure brighter and warmer, as the painted
## world is lit, with a rim of light from the upper left behind it; `line` and `rim` draw an ink line and a pale rim
## round its picture, so many pixels on screen wide (0: none).
func set_look(world_light: bool, line: float, rim: float) -> void:
	var view: SubViewport = null
	for n in get_children():
		if n is SubViewport:
			view = n
	if view != null:
		for n in view.get_children():
			if n is WorldEnvironment:
				(n as WorldEnvironment).environment.ambient_light_energy = 0.85 if world_light else 0.6
			elif n is DirectionalLight3D and n.name == &"Sun":
				(n as DirectionalLight3D).light_energy = 0.8 if world_light else 0.45
			elif n is DirectionalLight3D and n.name == &"Rim":
				n.visible = world_light
	if line <= 0.0 and rim <= 0.0:
		_sprite.material = null
		return
	var mat := ShaderMaterial.new()
	mat.shader = load(EDGE_SHADER)
	var per_px := 1.0 / maxf(_sprite.scale.x, 0.0001)
	mat.set_shader_parameter("inner_px", line * per_px)
	mat.set_shader_parameter("outer_px", rim * per_px)
	_sprite.material = mat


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
	sun.name = "Sun"
	v.add_child(sun)
	var rim := DirectionalLight3D.new()        # off but in the trial of the looks (`set_look`)
	rim.name = "Rim"
	rim.rotation_degrees = Vector3(-35, -135, 0)
	rim.light_energy = 1.1
	rim.light_color = Color(1.0, 0.95, 0.85)
	rim.visible = false
	v.add_child(rim)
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
