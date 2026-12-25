@tool
class_name WorldThing
extends Sprite2D
## Something that stands on the map of the overworld (`WorldMap`), laid out in the editor: its picture is the
## texture, its position its foot, in squares of `WorldMap.SQUARE` pixels. What it is comes from the picture's name
## (`kind`): `tree.png` and `tree_2.png` are a tree.
## The editor shows it at its width (`wide`) with the foot of the picture a little below the foot, as the game does.

const ART := "res://overworld/map/pictures/%s.png"
## How many squares wide the picture stands for each kind; a kind not named stands 1 square wide.
const WIDE := {"tree": 2.5, "bush": 1.0, "rock": 1.4, "sign": 0.65, "house": 4.0, "smithy": 4.0, "guild_smithy": 6.0}
## The block that stands in for a building without a picture: squares deep and high.
const BLOCK := Vector2(1.9, 1.9)
const BLOCK_COLOR := Color(0.47, 0.43, 0.39)
## How far below the foot the bottom of the picture lies, in squares.
const DROP := 0.18

## What it is when its picture is not made yet: the name of that picture, which takes the block's place once it is there.
@export var what := "":
	set(value):
		what = value
		_fit()
## The room behind its door; a building without one cannot be entered.
@export_file("*.tscn") var leads_to := ""
## Squares wide; 0 takes the width of its kind (`WIDE`).
@export var wide := 0.0:
	set(value):
		wide = value
		_fit()


func _ready() -> void:
	if not texture_changed.is_connected(_fit):
		texture_changed.connect(_fit)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fit()


## What the thing is: the name of its picture without a number of a look.
func kind() -> String:
	var name := texture.resource_path.get_file().get_basename() if texture != null else what
	var parts := name.split("_")
	if parts.size() > 1 and parts[-1].is_valid_int():
		parts.remove_at(parts.size() - 1)
	return "_".join(parts)


## The squares wide it stands.
func squares_wide() -> float:
	return wide if wide > 0.0 else float(WIDE.get(kind(), 1.0))


## The foot in squares.
func foot() -> Vector2:
	return position / WorldMap.SQUARE


func _fit() -> void:
	if texture == null and what != "" and ResourceLoader.exists(ART % what):
		texture = load(ART % what)
	queue_redraw()
	if texture == null:
		scale = Vector2.ONE
		return
	var s := WorldMap.SQUARE * squares_wide() / texture.get_width()
	scale = Vector2(s, s)
	centered = true
	offset = Vector2(0, WorldMap.SQUARE * DROP / s - texture.get_height() / 2.0)


## In the editor, the block of a building without a picture.
func _draw() -> void:
	if texture != null or what == "" or not Engine.is_editor_hint():
		return
	var high := BLOCK.x + BLOCK.y * 0.577
	var r := Rect2(-squares_wide() / 2.0, DROP - high, squares_wide(), high)
	r = Rect2(r.position * WorldMap.SQUARE, r.size * WorldMap.SQUARE)
	draw_rect(r, BLOCK_COLOR)
	draw_rect(r, Color.BLACK, false, 2.0)
	draw_string(ThemeDB.fallback_font, r.position + Vector2(8, 24), what, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
