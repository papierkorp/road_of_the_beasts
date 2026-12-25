class_name RoomDoor
extends Node2D
## A door in the back wall of a room: a frame with a dark opening and one leaf, hung on the left, which swings open when the
## tamer comes near. Its foot is the middle of the node. Without pictures it is drawn plainly; `<name>.png` is the frame with
## its empty opening, `<name>_leaf.png` the leaf, fitted to the opening.

## Where the opening lies in the frame, in shares of it.
const OPENING := Rect2(0.278, 0.234, 0.446, 0.738)
const NEAR := 1.25               # squares
const TIME := 0.22
const FRAME := Color(0.33, 0.26, 0.2)
const LEAF := Color(0.45, 0.35, 0.26)
const DARK := Color(0.1, 0.1, 0.11)
## How wide a leaf still shows when it stands open.
const OPEN := 0.16

var _leaf: Node2D
var _open := 0.0
var _wanted := 0.0


## The door `name`, `size` pixels large on screen.
static func of(name: String, size: Vector2) -> RoomDoor:
	var d := RoomDoor.new()
	var frame := Rect2(-size.x / 2.0, -size.y, size.x, size.y)
	var hole := Rect2(frame.position + OPENING.position * size, OPENING.size * size)
	var framed := ResourceLoader.exists(RoomThing.ART % name)
	if framed:
		var shown := picture(name, frame)
		shown.show_behind_parent = true
		d.add_child(shown)
	d.draw.connect(func() -> void:
		if not framed:
			d.draw_rect(frame, FRAME)
			d.draw_rect(frame, Placeholder.LINE, false, 2.0)
		d.draw_rect(hole, DARK)
		d.draw_rect(Rect2(hole.position + Vector2(0, hole.size.y * 0.8), Vector2(hole.size.x, hole.size.y * 0.2)), DARK.lightened(0.12)))
	var leaf := Node2D.new()
	leaf.position = Vector2(hole.position.x, hole.end.y)      # its hinge
	var r := Rect2(0.0, -hole.size.y, hole.size.x, hole.size.y)
	if ResourceLoader.exists(RoomThing.ART % (name + "_leaf")):
		leaf.add_child(picture(name + "_leaf", r))
	else:
		leaf.draw.connect(func() -> void:
			leaf.draw_rect(r, LEAF)
			for k in 5:
				leaf.draw_line(Vector2(r.size.x * k / 5.0, r.position.y), Vector2(r.size.x * k / 5.0, 0), LEAF.darkened(0.35), 2.0)
			leaf.draw_rect(r, Placeholder.LINE, false, 2.5)
			leaf.draw_circle(Vector2(r.size.x * 0.86, r.position.y * 0.45), r.size.x * 0.05, Color(0.62, 0.55, 0.4)))
	d.add_child(leaf)
	d._leaf = leaf
	return d


## The picture `name` stretched to fill `r`.
static func picture(name: String, r: Rect2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(RoomThing.ART % name)
	s.scale = Vector2.ONE * r.size.x / s.texture.get_width()
	Pixels.dress(s)
	s.scale.y = r.size.y / s.texture.get_height()
	s.position = r.get_center()
	return s


## Tells the door how many squares away the tamer stands.
func see(distance: float) -> void:
	_wanted = 1.0 if distance < NEAR else 0.0


func _process(delta: float) -> void:
	if _open == _wanted:
		return
	_open = move_toward(_open, _wanted, delta / TIME)
	_leaf.scale.x = lerpf(1.0, OPEN, smoothstep(0.0, 1.0, _open))
