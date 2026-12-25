@tool
class_name FretBox
extends StyleBox
## A frame of the world of cultivators: a lacquered board with two lines of bronze and a fret (the meander of old
## bronzes) in each corner. Drawn from squares of `unit` pixels, as everything of the world is pixels of one size.

@export var fill := Color(0.11, 0.125, 0.11)
@export var line := Color(0.66, 0.54, 0.32)
## 0: without the frets, the plain double line.
@export var fret := 7
@export var unit := 2.0

## A corner of the fret, the upper left one: a spiral that runs in from the frame.
const SPIRAL: Array[String] = [
	"#######",
	"#......",
	"#.####.",
	"#.#..#.",
	"#.#.##.",
	"#.#....",
	"#.####.",
]


static func make(p_fill: Color, p_line: Color, margin: float, p_fret := 7, p_unit := 2.0) -> FretBox:
	var b := FretBox.new()
	b.fill = p_fill
	b.line = p_line
	b.fret = p_fret
	b.unit = p_unit
	b.set_content_margin_all(margin)
	return b


func _draw(to: RID, rect: Rect2) -> void:
	var rs := RenderingServer
	rs.canvas_item_add_rect(to, Rect2(rect.position + Vector2(0, 4), rect.size), Color(0, 0, 0, 0.25))
	rs.canvas_item_add_rect(to, rect, line.darkened(0.55))
	rs.canvas_item_add_rect(to, rect.grow(-unit), fill)
	var inner := rect.grow(-unit * 3.0)
	if inner.size.x < unit * 4.0 or inner.size.y < unit * 4.0:
		return
	var cut := unit * (fret + 1) if fret > 0 else 0.0
	var dim := Color(line, line.a * 0.75)
	for y: float in [inner.position.y, inner.end.y - unit]:
		rs.canvas_item_add_rect(to, Rect2(inner.position.x + cut, y, inner.size.x - cut * 2.0, unit), dim)
	for x: float in [inner.position.x, inner.end.x - unit]:
		rs.canvas_item_add_rect(to, Rect2(x, inner.position.y + cut, unit, inner.size.y - cut * 2.0), dim)
	if fret == 0:
		return
	for y in SPIRAL.size():
		for x in SPIRAL[y].length():
			if SPIRAL[y][x] != "#":
				continue
			for right: bool in [false, true]:
				for low: bool in [false, true]:
					var at := Vector2(inner.end.x - unit * (x + 1) if right else inner.position.x + unit * x,
							inner.end.y - unit * (y + 1) if low else inner.position.y + unit * y)
					rs.canvas_item_add_rect(to, Rect2(at, Vector2(unit, unit)), line)
