@tool
class_name WorldThing
extends Sprite2D
## Something that stands on the map of the overworld (`WorldMap`), laid out in the editor: its picture is the
## texture, its position its foot, in squares of `WorldMap.SQUARE` pixels. What it is comes from the picture's name
## (`kind`): `tree.png` and `tree_2.png` are a tree.
## The editor shows it at its width (`wide`) with the foot of the picture a little below the foot, as the game does.

const ART := "res://overworld/map/pictures/%s.png"
## How many squares wide the picture stands for each kind; a kind not named stands 1 square wide.
const WIDE := {"lantern": 0.7, "bench": 1.6, "well": 1.5, "barrels": 1.3, "quest_hall": 6.8, "scripture_pavilion": 4.6, "arena": 8.6, "tree": 2.5, "bush": 1.0, "rock": 1.4, "sign": 0.65, "house": 4.0, "smithy": 4.0, "guild_smithy": 6.6, "alchemist": 6.6, "array_hall": 6.8,
		"townhouse_narrow": 2.35, "townhouse": 3.35, "townhouse_wide": 4.5, "shop_small": 3.35, "teahouse": 4.5, "beast_house": 6.5,
		"auction_hall": 8.6, "main_hall": 10.0, "compound_gate": 4.6, "compound_wall": 1.0, "compound_wall_left": 0.554, "compound_wall_right": 0.585,
		"compound_wall_back_left": 0.519, "compound_wall_back_right": 0.5505, "compound_wall_top": 0.467,
		"stall_city": 2.2, "trading_house": 6.73, "training_hall": 6.65, "city_gate": 6.31, "city_wall": 6.038, "city_wall_top": 1.415, "city_tower": 4.0, "city_pier": 1.31, "terrace_wall": 3.0, "terrace_wall_left": 3.05, "terrace_wall_right": 3.05, "stairs_wide": 3.0, "balustrade": 2.93, "balustrade_short": 1.58, "pagoda": 4.65, "street_arch": 6.2, "bridge": 3.1, "cart": 1.9, "market_umbrella": 2.2, "hedge": 2.0, "flower_bed": 2.0, "deco_bonsai": 0.75, "statue_colossal": 3.0}
## The buildings by their kind: the squares they stop, the middle of their front row on the foot of the picture, and the
## squares of the front row that are the door. `base`: so far (in squares) above the foot of the picture stand the walls or
## the terrace, when stairs or things stand before them; the shadow lies there. `front`: so deep one walks on the building's own stairs and floor, a figure there
## stands before it. `walk`: where (rectangles in squares, from the middle of the foot of the picture), up the stairs to the
## door; such a building stops `size` squares from its foot backward, all but these. `flat`: seen from above only or part of
## the ground, without a shadow. `round`: a soft round shadow so wide in place of the cast one, for a slender thing whose
## foot is turned. `low`: whoever stands behind it is seen over it, so that it needs no outline.
const BUILDINGS := {"house": {size = Vector2i(4, 3), door = [1, 2]}, "smithy": {size = Vector2i(4, 3), door = [1, 2]},
		"guild_smithy": {size = Vector2i(6, 3), door = [2, 3]},
		"alchemist": {size = Vector2(5.9, 3.3), door = [], base = 0.28, front = 0.65,
			walk = [Rect2(-0.7, -0.64, 1.4, 0.94)]},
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
		"compound_gate": {size = Vector2(4.6, 1.2), door = [], front = 0.4, base = 0.3, walk = [Rect2(-0.55, -1.5, 1.1, 1.8)]},      # one walks through it
		"compound_wall": {size = Vector2i(1, 1), door = []}, "compound_wall_left": {size = Vector2i(1, 1), door = []},
		"compound_wall_right": {size = Vector2i(1, 1), door = []},
		"compound_wall_back_left": {size = Vector2i(1, 1), door = []}, "compound_wall_back_right": {size = Vector2i(1, 1), door = []},
		 "compound_wall_top": {size = Vector2i(1, 1), door = [], flat = true},
		"stall_city": {size = Vector2(2.0, 0.9), door = [], walk = []},
		"trading_house": {size = Vector2(6.1, 3.1), door = [], base = 0.14, front = 0.62, walk = [Rect2(-0.7, -0.62, 1.4, 0.92)]},
		"training_hall": {size = Vector2(6.0, 3.3), door = [], base = 0.33, front = 0.95, walk = [Rect2(-0.72, -0.95, 1.44, 1.25)]},
		"city_gate": {size = Vector2(6.3, 2.79), door = [], base = 0.41, front = 0.7,      # through its arch; its wall stands back behind the doors
			walk = [Rect2(-0.72, -3.0, 1.44, 3.3), Rect2(-3.2, -0.41, 1.48, 0.7), Rect2(1.72, -0.41, 1.48, 0.7)]},
		"city_wall": {size = Vector2(6.04, 1.7), door = [], walk = []}, "city_wall_top": {size = Vector2(1.4, 6.04), door = [], flat = true, walk = []},
		"city_tower": {size = Vector2(3.7, 3.7), door = [], walk = []}, "city_pier": {size = Vector2(1.2, 2.0), door = [], walk = []},
		"terrace_wall": {size = Vector2.ZERO, door = [], flat = true, front = 1.2, walk = []},      # the face under a terrace; the rise itself stops the feet
		"terrace_wall_left": {size = Vector2.ZERO, door = [], flat = true, front = 1.2, walk = []},
		"terrace_wall_right": {size = Vector2.ZERO, door = [], flat = true, front = 1.2, walk = []},
		"stairs_wide": {size = Vector2(3.0, 2.0), door = [], flat = true, front = 2.03, walk = [Rect2(-1.2, -2.1, 2.4, 2.4)]},
		"balustrade": {size = Vector2(2.9, 0.25), door = [], low = true, walk = []},
		"balustrade_short": {size = Vector2(1.5, 0.25), door = [], low = true, walk = []},
		"quest_hall": {size = Vector2(6.1, 3.1), door = [], base = 0.2, front = 0.7, walk = [Rect2(-0.72, -0.7, 1.44, 1.0)]},
		"scripture_pavilion": {size = Vector2(4.0, 3.0), door = [], base = 0.3, front = 0.7, walk = [Rect2(-0.72, -0.7, 1.44, 1.0)]},
		"arena": {size = Vector2(8.0, 6.0), door = [], base = 1.4, front = 6.4,      # one walks up its stairs onto the platform and the ring
			walk = [Rect2(-0.9, -1.45, 1.8, 1.75), Rect2(-3.9, -6.4, 7.8, 5.0)]},
		"lantern": {size = Vector2(0.45, 0.35), door = [], round = 0.8, walk = []}, "bench": {size = Vector2(1.5, 0.5), door = [], walk = []},
		"well": {size = Vector2(1.2, 0.8), door = [], walk = []}, "barrels": {size = Vector2(1.2, 0.6), door = [], walk = []},
		"street_arch": {size = Vector2(5.2, 0.5), door = [],      # one walks through its three openings
			walk = [Rect2(-2.09, -0.5, 0.75, 0.8), Rect2(-0.86, -0.5, 1.72, 0.8), Rect2(1.34, -0.5, 0.75, 0.8)]},
		"bridge": {size = Vector2(3.1, 6.7), door = [], flat = true, front = 6.7, walk = [Rect2(-1.24, -7.0, 2.48, 7.3)]},      # the squares under it are street, not water
		"cart": {size = Vector2(1.5, 0.55), door = [], walk = []}, "market_umbrella": {size = Vector2(1.6, 0.6), door = [], walk = []},
		"hedge": {size = Vector2(1.98, 0.5), door = [], low = true, walk = []}, "flower_bed": {size = Vector2(1.95, 1.15), door = [], walk = []},
		"deco_bonsai": {size = Vector2(0.55, 0.35), door = [], walk = []},
		"pagoda": {size = Vector2(4.0, 3.4), door = [], base = 0.15, front = 0.75,
			walk = [Rect2(-0.47, -0.75, 0.94, 1.05), Rect2(-0.75, -0.74, 1.5, 0.32),      # its eight-sided base leaves the front corners free
				Rect2(-2.1, -0.65, 0.45, 0.95), Rect2(-1.65, -0.43, 0.35, 0.73), Rect2(-1.3, -0.25, 0.4, 0.55),
				Rect2(1.65, -0.65, 0.45, 0.95), Rect2(1.3, -0.43, 0.35, 0.73), Rect2(0.9, -0.25, 0.4, 0.55)]},
		"statue_colossal": {size = Vector2(3.0, 2.4), door = [], walk = []}}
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
