@tool
class_name WorldThing
extends Sprite2D
## Something that stands on the map of the overworld (`WorldMap`), laid out in the editor: its picture is the
## texture, its position its foot, in squares of `WorldMap.SQUARE` pixels. What it is comes from the picture's name
## (`kind`): `tree.png` and `tree_2.png` are a tree.
## The editor shows it at its width (`wide`) with the foot of the picture a little below the foot, as the game does.

const ART := "res://overworld/map/pictures/%s.png"
## How many squares wide the picture stands for each kind; a kind not named stands 1 square wide.
const WIDE := {"tree": 2.5, "bush": 1.0, "rock": 1.4, "sign": 0.65, "house": 4.0, "smithy": 4.0, "guild_smithy": 6.6, "alchemist": 6.6, "array_hall": 6.8,
		"townhouse_narrow": 2.35, "townhouse": 3.35, "townhouse_wide": 4.5, "shop_small": 3.35, "teahouse": 4.5, "beast_house": 6.5,
		"auction_hall": 8.6, "main_hall": 10.0, "compound_gate": 4.6, "compound_wall": 1.0, "compound_wall_left": 0.554, "compound_wall_right": 0.585,
		"compound_wall_back_left": 0.519, "compound_wall_back_right": 0.5505, "compound_wall_top": 0.467}
## The buildings by their kind: the squares they stop, the middle of their front row on the foot of the picture, and the
## squares of the front row that are the door. `base`: so far (in squares) above the foot of the picture stand the walls or
## the terrace, when stairs or things stand before them; the shadow lies there. `open`: the door squares are free from front
## to back (a gate one walks through). `front`: so deep one walks on the building's own stairs and floor, a figure there
## stands before it. `walk`: where (rectangles in squares, from the middle of the foot of the picture), up the stairs to the
## door; such a building stops `size` squares from its foot backward, all but these. `flat`: seen from above only, without
## a shadow.
const BUILDINGS := {"house": {size = Vector2i(4, 3), door = [1, 2]}, "smithy": {size = Vector2i(4, 3), door = [1, 2]},
		"guild_smithy": {size = Vector2i(6, 3), door = [2, 3]},
		"alchemist": {size = Vector2(6.5, 3.2), door = [], base = 0.1, front = 0.72,
			walk = [Rect2(-0.66, -0.7, 1.32, 1.0), Rect2(-3.15, -0.7, 4.55, 0.42)]},
		"array_hall": {size = Vector2(6.2, 3.9), door = [], base = 1.5, front = 1.5,      # its round court lies on the ground, four pillars on it
			walk = [Rect2(-3.4, -1.5, 1.44, 0.4), Rect2(-1.66, -1.5, 3.32, 0.4), Rect2(1.96, -1.5, 1.44, 0.4),
				Rect2(-3.4, -1.1, 2.4, 0.7), Rect2(-0.7, -1.1, 1.4, 0.7), Rect2(1.0, -1.1, 2.4, 0.7), Rect2(-3.4, -0.42, 6.8, 0.72)]},
		"townhouse_narrow": {size = Vector2i(2, 2), door = [0, 1]}, "townhouse": {size = Vector2i(3, 2), door = [1]},
		"townhouse_wide": {size = Vector2i(4, 2), door = [1, 2]}, "shop_small": {size = Vector2i(3, 2), door = [2]},
		"teahouse": {size = Vector2i(4, 2), door = [1, 2], base = 0.15}, "beast_house": {size = Vector2i(6, 3), door = [2, 3]},
		"auction_hall": {size = Vector2(8.1, 4.0), door = [], base = 0.52, front = 1.5,
			walk = [Rect2(-2.8, -1.2, 5.6, 1.5), Rect2(-3.9, -1.2, 7.8, 0.45), Rect2(-0.85, -1.5, 1.7, 1.0)]},
		"main_hall": {size = Vector2(10.0, 5.85), door = [], base = 1.2, front = 3.25,
			walk = [Rect2(-0.72, -3.25, 1.44, 3.55)]},
		"compound_gate": {size = Vector2i(5, 2), door = [2], open = true, front = 0.4, base = 0.3},
		"compound_wall": {size = Vector2i(1, 1), door = []}, "compound_wall_left": {size = Vector2i(1, 1), door = []},
		"compound_wall_right": {size = Vector2i(1, 1), door = []},
		"compound_wall_back_left": {size = Vector2i(1, 1), door = []}, "compound_wall_back_right": {size = Vector2i(1, 1), door = []},
		 "compound_wall_top": {size = Vector2i(1, 1), door = [], flat = true}}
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
	return kind_of(texture.resource_path.get_file().get_basename() if texture != null else what)


## The kind of the picture `name`: the name without the number of a look.
static func kind_of(name: String) -> String:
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
