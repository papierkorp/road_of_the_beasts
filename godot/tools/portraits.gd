extends SceneTree
## Working pictures of the monsters: renders the body of every species (`MonsterBody`, with the sign of its
## Element) on paper and saves it as `figures/monsters/<id>.png`, cut so that every body fills its picture. A picture
## that is already there stays, unless the word `all` is given, or `models`: then every species with a 3D model is
## rendered anew. Needs a real renderer; see tools/README.md.
# -- [all | models]

const PX := 512
## Rendered larger than it is kept, with room for wings and tails; the share of the picture left free on each side.
const RENDER_PX := 1536
const RENDER_UNITS := 3.0
const FREE := 0.06


func _initialize() -> void:
	var all := OS.get_cmdline_user_args().has("all")
	var models := OS.get_cmdline_user_args().has("models")
	var made := 0
	for id in NxContent.species_ids():
		var path := "res://look/figures/monsters/%s.png" % String(id)
		if FileAccess.file_exists(path) and not all and not (models and BodyFigure.has_model(id)):
			continue
		var sp := NxContent.species(id)
		var v := SubViewport.new()
		v.size = Vector2i(RENDER_PX, RENDER_PX)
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
		v.add_child(sun)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = RENDER_UNITS
		var dir := Vector3(sin(deg_to_rad(32.0)) * cos(deg_to_rad(22.0)), sin(deg_to_rad(22.0)), cos(deg_to_rad(32.0)) * cos(deg_to_rad(22.0)))
		cam.transform = Transform3D(Basis.looking_at(-dir, Vector3.UP), Vector3(0, 0.42, 0) + dir * 20.0)
		cam.current = true
		v.add_child(cam)
		var body := MonsterBody.of_look(NxContent.look(id))
		v.add_child(body)
		root.add_child(v)
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		_cut(v.get_texture().get_image()).save_png(ProjectSettings.globalize_path(path))
		v.queue_free()
		made += 1
	print("portraits: %d written" % made)
	quit()


## The body alone, as large as it fits a square of PX, in the middle of paper.
func _cut(image: Image) -> Image:
	var used := image.get_used_rect()
	var body := image.get_region(used)
	body.convert(Image.FORMAT_RGBA8)
	var scale := PX * (1.0 - 2.0 * FREE) / maxi(used.size.x, used.size.y)
	body.resize(maxi(1, roundi(used.size.x * scale)), maxi(1, roundi(used.size.y * scale)), Image.INTERPOLATE_LANCZOS)
	var out := Image.create_empty(PX, PX, false, Image.FORMAT_RGBA8)
	out.fill(UiTheme.PAPER)
	out.blend_rect(body, Rect2i(Vector2i.ZERO, body.get_size()), (Vector2i(PX, PX) - body.get_size()) / 2)
	return out
