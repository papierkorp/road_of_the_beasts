class_name RoomGap
extends RefCounted
## A way through a side wall of a room: a gap in the cut wall with a post at each end, behind it a short piece of floor that
## is lost in the dark. Laid out as a `RoomThing` named `<room>_gap` in `Walls`, between the two pieces of the side wall: its
## position is the middle of the wall at the south end of the gap, `deep` its length. The wall is as high as the front wall,
## so its cut top lies `HIGH` further up on screen than its foot: the piece north of a gap ends there, the piece south of it
## begins there.

## Squares the floor goes on behind the wall, and after how many of them the tamer is through.
const BEYOND := 0.85
const THROUGH := 0.4
## The height of the cut wall on screen, in squares.
const HIGH := 0.6
## A post: squares wide, deep, high; a little more than the wall.
const POST := Vector3(0.38, 0.3, 1.15)

var thing: RoomThing
## -1 in the west wall, 1 in the east wall.
var side := 1
## The floor of the way that is seen, in squares: from inside the room to where it ends, and down to the top of the wall.
var floor_rect := Rect2()


func _init(what: RoomThing, room: Rect2) -> void:
	thing = what
	side = -1 if what.foot().x < room.get_center().x else 1
	var inner := room.position.x if side < 0 else room.end.x
	var size := what.size()
	floor_rect = Rect2(inner - (size.x + BEYOND if side < 0 else 0.0), what.foot().y - size.y, size.x + BEYOND, size.y - HIGH)


## Whether a point of the feet has floor under it here: clear of the posts.
func holds(p: Vector2) -> bool:
	return floor_rect.grow_individual(0.02, -0.05, 0.02, 0.25).has_point(p)


## Whether the tamer at `p`, walking in `dir`, goes on through it.
func through(p: Vector2, dir: Vector2) -> bool:
	return dir.x * side > 0.5 and (p.x - thing.foot().x) * side > THROUGH and p.y > floor_rect.position.y and p.y < thing.foot().y


## The two posts, their node at the foot of the thing; `t` pixels a square.
func posts(t: float) -> Node2D:
	var holder := Node2D.new()
	var name := thing.what.trim_suffix("_gap") + "_post"
	for y: float in [-thing.size().y, POST.y]:
		var s := Sprite2D.new()
		s.texture = load(RoomThing.ART % name) if ResourceLoader.exists(RoomThing.ART % name) else Placeholder.thing(Vector2(POST.x, POST.y), POST.z, RoomThing.BLOCK_COLOR)
		s.scale = Vector2.ONE * t * POST.x / s.texture.get_width()
		Pixels.dress(s)
		var high := s.texture.get_height()
		s.position = Vector2(0.0, y * t - high * s.scale.y / 2.0)
		if y > 0.0:                               # the wall south of it hides all but its top
			var seen := roundf((POST.y + 0.08) * t / s.scale.y)
			s.region_enabled = true
			s.region_rect = Rect2(0, 0, s.texture.get_width(), minf(seen, high))
			s.position.y -= (high - s.region_rect.size.y) * s.scale.y / 2.0
		holder.add_child(s)
	return holder


## The dark in which the way ends, `back` its color; lies over the light of the room.
func dark(t: float, back: Color) -> Node2D:
	var n := Node2D.new()
	var clear := Color(back, 0.0)
	var r := Rect2(floor_rect.position * t, floor_rect.size * t).grow(2.0)
	var out := r.position.x if side < 0 else r.end.x
	var near := out - side * BEYOND * t
	n.draw.connect(func() -> void:
		n.draw_polygon([Vector2(near, r.position.y), Vector2(out, r.position.y), Vector2(out, r.end.y), Vector2(near, r.end.y)], [clear, back, back, clear]))
	return n
