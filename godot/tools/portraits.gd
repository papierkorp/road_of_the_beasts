extends SceneTree
## Working pictures of the monsters: renders the body of every species (`MonsterBody`, with the sign of its
## Element) on paper and saves it as `figures/monsters/<id>.png`. A picture that is already there stays, unless the
## word `all` is given: painted pictures are not overwritten. Needs a real renderer; see tools/README.md.
# -- [all]

const PX := 384


func _initialize() -> void:
	var all := OS.get_cmdline_user_args().has("all")
	var made := 0
	for id in NxContent.species_ids():
		var path := "res://look/figures/monsters/%s.png" % String(id)
		if FileAccess.file_exists(path) and not all:
			continue
		var sp := NxContent.species(id)
		var v := SubViewport.new()
		v.size = Vector2i(PX, PX)
		v.transparent_bg = false
		v.own_world_3d = true
		v.msaa_3d = Viewport.MSAA_4X
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var env := Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = UiTheme.PAPER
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
		cam.size = 1.5
		var dir := Vector3(sin(deg_to_rad(32.0)) * cos(deg_to_rad(22.0)), sin(deg_to_rad(22.0)), cos(deg_to_rad(32.0)) * cos(deg_to_rad(22.0)))
		cam.transform = Transform3D(Basis.looking_at(-dir, Vector3.UP), Vector3(0, 0.42, 0) + dir * 20.0)
		cam.current = true
		v.add_child(cam)
		var body := MonsterBody.of_species(id, sp.look_kin as MonsterBody.Kin, sp.look_color, sp.look_body, sp.element)
		v.add_child(body)
		root.add_child(v)
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		v.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
		v.queue_free()
		made += 1
	print("portraits: %d written" % made)
	quit()
