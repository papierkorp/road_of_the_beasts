extends SceneTree
## Measures how much room every species takes as a figure and writes it into `FigureRoom` (figure_room.gd). To be run again when a model,
## a clip `Idle` or `Charge` or a body from code changes, or a species comes. It renders, so it needs a display:
## godot --fixed-fps 10 -s res://tools/measure_figures.gd

const OUT := "res://battle/board/figure_room.gd"
## The picture is measured in a wider view than it is shown in, so that nothing is cut off, and by so many points each way.
const UNITS := 4.0
const POINTS := 192
## From this on (of 255) a point counts as seen.
const FAINT := 50


func _initialize() -> void:
	await process_frame
	var ids := NxContent.species_ids()
	ids.sort()
	var lines: Array[String] = []
	for k in range(0, ids.size(), 8):
		var views := []
		for id: StringName in ids.slice(k, k + 8):
			var look := NxBuild.monster(Growth.fresh(id, RandomNumberGenerator.new())).look
			for dir in NxBattle.DIRS:
				for waits in [false, true]:
					var body := MonsterBody.of_look(look)
					body.view_yaw = deg_to_rad(BodyFigure.CAM_YAW)
					body.face(Vector2(dir), true)
					var view := BodyFigure.make_view(BodyFigure.CAM_PITCH, BodyFigure.CAM_YAW, POINTS * 2, UNITS)
					view.add_child(body)
					root.add_child(view)
					if waits:
						body.charge()
					views.append([id, 3 if waits else 0, view])
		for i in 8:
			await process_frame
		var room := {}                                        # id → [to a side, up, down] standing, then waiting, in units from its feet
		for i in 14:
			await process_frame
			await process_frame
			for v: Array in views:
				var r := _seen(v[2].get_texture().get_image())
				var was: Array = room.get_or_add(v[0], [0.0, -9.0, -9.0, 0.0, -9.0, -9.0])
				var now := [maxf(-r.position.x, r.end.x), -r.position.y, r.end.y]
				for part in 3:
					was[v[1] + part] = maxf(was[v[1] + part], now[part])
		for v: Array in views:
			v[2].queue_free()
		for id: StringName in room:
			lines.append("\t&\"%s\": [%.2f, %.2f, %.2f, %.2f, %.2f, %.2f]," % ([id] + room[id]))
	var old := FileAccess.get_file_as_string(OUT)
	var from := old.find("const ROOM")
	var to := old.find("\n}", from)
	FileAccess.open(OUT, FileAccess.WRITE).store_string(old.left(from) + "const ROOM := {\n" + "\n".join(lines) + old.substr(to))
	quit()


## The box of what is seen of a figure, in units from its feet, y downward.
func _seen(im: Image) -> Rect2:
	im.convert(Image.FORMAT_RGBA8)
	im.resize(POINTS, POINTS, Image.INTERPOLATE_BILINEAR)
	var d := im.get_data()
	var a := Vector2i.ONE * POINTS
	var b := Vector2i.ZERO
	for y in POINTS:
		for x in POINTS:
			if d[(y * POINTS + x) * 4 + 3] > FAINT:
				a = a.min(Vector2i(x, y))
				b = b.max(Vector2i(x + 1, y + 1))
	var feet := Vector2(0.5, 0.5 + BodyFigure.LOOK_Y * cos(deg_to_rad(BodyFigure.CAM_PITCH)) / UNITS)
	return Rect2((Vector2(a) / POINTS - feet) * UNITS, Vector2(b - a) / POINTS * UNITS)
