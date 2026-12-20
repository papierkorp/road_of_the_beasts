extends SceneTree
## Compares two .glb files the way the game sees them: clips with their length and the biggest turn of a bone,
## bones, size, texture. godot --headless --path godot --script res://tools/blender/check_glb.gd -- <a.glb> <b.glb>

func _scene(path: String) -> Node:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(path, st)
	return doc.generate_scene(st)


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	for path in args:
		var s := _scene(path)
		var ap: AnimationPlayer = s.find_children("*", "AnimationPlayer", true, false)[0]
		var sk: Skeleton3D = s.find_children("*", "Skeleton3D", true, false)[0]
		var box := AABB()
		var tex := 0
		for mi: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
			box = mi.get_aabb() if box.size == Vector3.ZERO else box.merge(mi.get_aabb())
			var m := mi.get_active_material(0) as BaseMaterial3D
			if m != null and m.albedo_texture != null:
				tex += 1
		print(path.get_file(), " bones=", sk.get_bone_count(), " size=", box.size, " textured=", tex)
		for an in ap.get_animation_list():
			var a := ap.get_animation(an)
			var best := 0.0
			var who := ""
			var moving := 0
			for t in a.get_track_count():
				if a.track_get_type(t) != Animation.TYPE_ROTATION_3D:
					continue
				var q0: Quaternion = a.track_get_key_value(t, 0)
				var mx := 0.0
				for i in a.track_get_key_count(t):
					mx = maxf(mx, rad_to_deg(q0.angle_to(a.track_get_key_value(t, i))))
				if mx > 10.0:
					moving += 1
				if mx > best:
					best = mx
					who = String(a.track_get_path(t)).get_slice(":", 1)
			print("   %-8s %.2fs  moving>10deg=%d  biggest %s %d deg" % [an, a.length, moving, who, int(best)])
		s.free()
	quit()
