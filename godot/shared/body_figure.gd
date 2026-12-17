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

var body: MonsterBody
var _sprite: Sprite2D


static func has_model(species: StringName) -> bool:
	return ResourceLoader.exists(MonsterBody.MODELS + String(species) + ".glb")


## The body of `species` as a figure `square` pixels large.
static func create(species: StringName, square: float) -> BodyFigure:
	var sp := NxContent.species(species)
	return of_body(MonsterBody.of_species(species, sp.look_kin as MonsterBody.Kin, sp.look_color, sp.look_body,
			sp.element, sp.look_strike), square)


## The model `scene` as a figure `square` pixels large.
static func of_model(scene: PackedScene, square: float) -> BodyFigure:
	return of_body(MonsterBody.of_model(scene), square)


static func of_body(p_body: MonsterBody, square: float) -> BodyFigure:
	var f := BodyFigure.new()
	f.body = p_body
	f.body.view_yaw = deg_to_rad(CAM_YAW)
	var view := make_view()
	view.add_child(f.body)
	f.add_child(view)
	f._sprite = Sprite2D.new()
	f._sprite.texture = view.get_texture()
	f._sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	f.add_child(f._sprite)
	f.resize(square)
	return f


func resize(square: float) -> void:
	_sprite.scale = Vector2.ONE * square / (VIEW_PX / VIEW_UNITS)
	_sprite.position = Vector2(0, -LOOK_Y * cos(deg_to_rad(CAM_PITCH)) * square)


func face(dir: Vector2, at_once := false) -> void:
	body.face(dir, at_once)


func walk(seconds: float) -> void:
	body.walk(seconds)


func cast() -> void:
	body.cast()


## A small world of its own that renders one figure with a clear ground.
static func make_view() -> SubViewport:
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
