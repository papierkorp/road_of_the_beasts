@tool
class_name WorldThing
extends Sprite2D
## Something that stands on the map of the overworld (`WorldMap`), laid out in the editor: its picture is the
## texture, its position its foot, in squares of `WorldMap.SQUARE` pixels. What it is comes from the picture's name
## (`kind`): `tree.png`, `day/tree.png` and `tree_2.png` are a tree; a house is `house`, `house_large` or `shop`.
## The editor shows it at its width (`wide`) with the foot of the picture a little below the foot, as the game does.

## How many squares wide the picture stands for each kind; a kind not named stands 1 square wide.
const WIDE := {"tree": 2.5, "bush": 0.8, "rock": 1.0, "sign": 0.5, "house": 4.0, "house_large": 7.0, "shop": 4.0}
## How far below the foot the bottom of the picture lies, in squares.
const DROP := 0.18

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


## What the thing is: the name of its picture without the folder of its style and without a number of a look.
func kind() -> String:
	if texture == null:
		return ""
	var name := texture.resource_path.get_file().get_basename()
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
	if texture == null:
		return
	var s := WorldMap.SQUARE * squares_wide() / texture.get_width()
	scale = Vector2(s, s)
	centered = true
	offset = Vector2(0, WorldMap.SQUARE * DROP / s - texture.get_height() / 2.0)
