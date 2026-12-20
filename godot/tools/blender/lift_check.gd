extends SceneTree
## How much higher the hips of the clips of a new .glb are than those of the original, at five moments of each clip.
## godot --headless --path godot --script res://tools/blender/lift_check.gd -- <original.glb> <new.glb>

func _hips(path: String) -> Dictionary:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(path, st)
	var s := doc.generate_scene(st)
	root.add_child(s)
	await process_frame
	var sk: Skeleton3D = s.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = s.find_children("*", "AnimationPlayer", true, false)[0]
	var out := {}
	for clip in ap.get_animation_list():
		var ys := []
		for frac in [0.0, 0.25, 0.5, 0.75, 0.98]:
			ap.play(clip)
			ap.seek(frac * ap.current_animation_length, true)
			ap.pause()
			await process_frame
			ys.append((sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hips")).origin).y)
		out[clip] = ys
	s.queue_free()
	return out


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var a: Dictionary = await _hips(args[0])
	var b: Dictionary = await _hips(args[1])
	for clip in b:
		var d := []
		for i in 5:
			d.append(snappedf(b[clip][i] - (a[clip][i] if a.has(clip) else 0.0), 0.01))
		print("   %-8s lift at 0, 1/4, 1/2, 3/4, end: %s%s" % [clip, d, "" if a.has(clip) else "  (new clip)"])
	quit()
