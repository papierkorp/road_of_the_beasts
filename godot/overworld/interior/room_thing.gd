@tool
class_name RoomThing
extends Sprite2D
## A thing of a room (`Room`), laid out in the editor: what it is (`what`, the name of its picture in `pictures/`), its
## position the middle of its foot, in squares of `SQUARE` pixels. Without a picture yet it is a named block of its size;
## a picture of that name put into the folder takes the block's place.

## Pixels of a square in the editor.
const SQUARE := 64
const ART := "res://overworld/interior/pictures/%s.png"
## Squares wide, squares deep and squares high of each kind; the picture's own height counts once there is one. A look
## of its own (`smithy_furnace_2`) stands before the kind (`smithy_furnace`).
const SIZE := {
	"smithy_wall": Vector3(2.0, 0.1, 3.3), "smithy_front": Vector3(3.0, 0.3, 1.1), "smithy_side": Vector3(0.3, 7.0, 0.01),
	"smithy_furnace": Vector3(1.7, 0.95, 2.0), "smithy_furnace_2": Vector3(1.95, 0.95, 2.0),
	"smithy_tools": Vector3(1.4, 0.0, 0.9), "smithy_tools_2": Vector3(0.9, 0.0, 0.9), "smithy_chains": Vector3(0.9, 0.0, 1.1),
	"smithy_bellows": Vector3(0.8, 0.5, 0.6), "smithy_anvil": Vector3(0.75, 0.4, 0.4),
	"smithy_trough_side": Vector3(0.7, 1.5, 0.35), "smithy_rack": Vector3(1.2, 0.3, 0.8),
	"smithy_coal": Vector3(1.1, 0.6, 0.35), "smithy_ore": Vector3(0.6, 0.45, 0.35), "smithy_grindstone": Vector3(0.7, 0.4, 0.6),
	"smithy_door": Vector3(1.5, 0.0, 3.01), "smithy_stairs": Vector3(0.85, 0.95, 2.3), "smithy_stairs_down": Vector3(1.2, 2.47, 0.0),
	"smithy_gap": Vector3(0.3, 2.0, 0.0),
	"smithy_desk": Vector3(1.7, 0.7, 0.45), "smithy_shelf": Vector3(1.6, 0.4, 1.3), "smithy_chest": Vector3(0.8, 0.45, 0.4),
	"smithy_cushion": Vector3(0.6, 0.5, 0.1),
}
## Where the fire burns in a picture, in shares of it; the game makes the flames (`fire.gdshader`).
const FIRE := {"smithy_furnace": Rect2(0.25, 0.535, 0.5, 0.15), "smithy_furnace_2": Rect2(0.35, 0.56, 0.3, 0.215)}
## The ways on from a room, by the end of their name: where the tamer has to step, in squares from the foot, and the
## direction it walks there. The place itself is `leads_to`.
const WAYS := {
	"_door": {on = Rect2(-0.45, -0.1, 0.9, 0.4), to = Vector2i(0, -1)},
	"_stairs": {on = Rect2(-0.45, -0.6, 0.9, 0.68), to = Vector2i(0, -1)},
	"_stairs_down": {on = Rect2(-0.6, -2.6, 1.2, 0.45), to = Vector2i(0, 1)},
}
const BLOCK_COLOR := Color(0.47, 0.43, 0.39)

## The name of its picture, also of one not made yet.
@export var what := "":
	set(value):
		what = value
		_fit()
## Squares wide; 0 takes the width of its kind (`SIZE`).
@export var wide := 0.0:
	set(value):
		wide = value
		_fit()

## Squares deep; 0 takes the depth of its kind.
@export var deep := 0.0:
	set(value):
		deep = value
		_fit()
## For a door or stairs: the room it leads to, and the Marker2D there on which the tamer comes in (turned by its rotation,
## 0 looking north).
@export_file("*.tscn") var leads_to := ""
@export var arrive := "Start"


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fit()


## The size of the thing `name` in squares: wide, deep, high; zero when nothing has this name.
static func size_of(name: String) -> Vector3:
	return SIZE.get(name, SIZE.get(name.rstrip("0123456789").trim_suffix("_"), Vector3.ZERO))


## How it leads on, one of `WAYS`; empty when it does not.
func way() -> Dictionary:
	for end: String in ["_stairs_down", "_stairs", "_door"]:
		if what.ends_with(end):
			return WAYS[end]
	return {}


## Its size in squares, by `wide` and `deep` where they are set.
func size() -> Vector3:
	var s := size_of(what)
	if s == Vector3.ZERO:
		s = Vector3(1.0, 0.4, 0.5)
	return Vector3(wide if wide > 0.0 else s.x, deep if deep > 0.0 else s.y, s.z)


## Its foot in squares.
func foot() -> Vector2:
	return position / SQUARE


func _fit() -> void:
	texture = load(ART % what) if what != "" and ResourceLoader.exists(ART % what) else null
	centered = true
	if texture == null:
		scale = Vector2.ONE
		offset = Vector2.ZERO
	else:
		scale = Vector2.ONE * SQUARE * size().x / texture.get_width()
		offset = Vector2(0, -texture.get_height() / 2.0)
	queue_redraw()


## In the editor, the block of a thing without a picture.
func _draw() -> void:
	if texture != null or not Engine.is_editor_hint():
		return
	var s := size()
	var r := Rect2(-s.x / 2.0, -(s.y + s.z * 0.577), s.x, s.y + s.z * 0.577)
	r = Rect2(r.position * SQUARE, r.size * SQUARE)
	draw_rect(r, BLOCK_COLOR)
	draw_rect(r, Color.BLACK, false, 2.0)
	draw_string(ThemeDB.fallback_font, r.position + Vector2(3, 14), what, HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
