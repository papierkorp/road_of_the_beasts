class_name RoomStairs
extends Node2D
## Stairs up in a room: a flight that begins on the floor and goes on through a framed opening in the back wall, where its
## steps are lost in the dark; so it belongs to the wall and leads somewhere. Its foot is the middle of the node.
## The frame is the picture of the door of the same room (`<room>_door`), the flight `<room>_stairs`; without pictures both
## are drawn plainly.

## The height of the frame against its width; the flight fills its opening.
const FRAME_HIGH := 0.92
## Its shadow on the floor, and how far it falls at the wall against the length of the flight there.
const SHADOW := Color(0.02, 0.02, 0.04, 0.42)
const CAST := 0.45
const DARK := Color(0.07, 0.07, 0.08)


## The stairs `name`, the flight `wide` pixels wide, its foot `before` pixels before the wall.
static func of(name: String, wide: float, before: float) -> RoomStairs:
	var d := RoomStairs.new()
	var frame := Rect2()
	frame.size.x = wide / RoomDoor.OPENING.size.x
	frame.size.y = frame.size.x * FRAME_HIGH
	frame.position = Vector2(-frame.size.x / 2.0, -before - frame.size.y)
	var hole := Rect2(frame.position + RoomDoor.OPENING.position * frame.size, RoomDoor.OPENING.size * frame.size)
	hole.end.y = -before
	var door := name.trim_suffix("_stairs") + "_door"
	if ResourceLoader.exists(RoomThing.ART % door):
		var picture := RoomDoor.picture(door, frame)
		picture.show_behind_parent = true
		d.add_child(picture)
		d.draw.connect(func() -> void: d.draw_rect(hole, DARK))
	else:
		d.draw.connect(func() -> void:
			d.draw_rect(frame, RoomDoor.FRAME)
			d.draw_rect(frame, Placeholder.LINE, false, 2.0)
			d.draw_rect(hole, DARK))
	var far := before * CAST                  # it grows with the height of the steps
	var under := Node2D.new()
	under.draw.connect(func() -> void:
		var x := wide / 2.0 - 2.0
		under.draw_colored_polygon([Vector2(x, 0), Vector2(x + far, -before * 0.88), Vector2(x + far, -before), Vector2(x, -before)], SHADOW)
		under.draw_polygon([Vector2(-x, 0), Vector2(x, 0), Vector2(x + 4.0, before * 0.07), Vector2(-x + 4.0, before * 0.07)], [SHADOW, SHADOW, Color(SHADOW, 0.0), Color(SHADOW, 0.0)]))
	d.add_child(under)
	var flight := Sprite2D.new()
	var long := before + hole.size.y
	flight.texture = load(RoomThing.ART % name) if ResourceLoader.exists(RoomThing.ART % name) else Placeholder.stairs(Vector2(1.0, 1.0), 1.0, RoomThing.BLOCK_COLOR)
	flight.scale = Vector2.ONE * wide / flight.texture.get_width()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://overworld/interior/flight.gdshader")
	mat.set_shader_parameter("dark", DARK)
	Pixels.dress(flight, mat)
	flight.scale.y = long / flight.texture.get_height()
	flight.position = Vector2(0, -long / 2.0)
	d.add_child(flight)
	return d
