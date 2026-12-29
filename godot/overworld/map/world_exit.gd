@tool
class_name WorldExit
extends ReferenceRect
## A way out of a map of the overworld (`WorldMap`, under its node `Exits`), laid out in the editor: whoever steps into the
## rectangle goes on in the map `leads_to`, on its square `arrive`.

@export_file("*.tscn") var leads_to := ""
## The square of the other map one comes out on; not inside an exit of that map.
@export var arrive := Vector2i.ZERO


## The rectangle in squares.
func area() -> Rect2:
	return Rect2(position / WorldMap.SQUARE, size / WorldMap.SQUARE)
