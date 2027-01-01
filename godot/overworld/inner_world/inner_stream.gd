class_name InnerStream
extends Node2D
## The qi vein as it is seen while walking: a stream of light in the ground, drawn by one shader (`inner_stream.gdshader`)
## over the squares it runs on. It only draws; where the vein runs comes from `InnerFengShui.look`.

## How far the colours of the Elements are taken towards the muted look of the world.
const MUTED := 0.3
const GREY := Color(0.72, 0.72, 0.62)

var _square := 64.0
var _material := ShaderMaterial.new()
var _size := Vector2i.ZERO


func setup(square: float) -> void:
	_square = square
	_material.shader = load("res://overworld/inner_world/inner_stream.gdshader")
	var tones := PackedColorArray([QiDrawing.PLAIN.lerp(GREY, MUTED)])
	for c in QiDrawing.COLORS:
		tones.append(c.lerp(GREY, MUTED).lightened(0.05))
	_material.set_shader_parameter("tones", tones)
	_material.set_shader_parameter("square_px", square)
	_material.set_shader_parameter("block", Pixels.BLOCK * 2.0)
	material = _material


## Shows the vein `vein` (`QiVeinRules.flow`).
func show_vein(vein: Dictionary) -> void:
	_size = Vector2i.ZERO
	if not vein.cells.is_empty():
		var r := Rect2i(vein.cells.keys()[0], Vector2i.ONE)
		for at: Vector2i in vein.cells:
			r = r.merge(Rect2i(at, Vector2i.ONE))
		var image := Image.create(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
		for at: Vector2i in vein.cells:
			var cell: Dictionary = vein.cells[at]
			var sides := 0
			for k in 4:
				sides += int((cell.ins as Array).has(QiVeinRules.DIRS[k])) << k
				sides += int((cell.outs as Array).has(QiVeinRules.DIRS[k])) << (k + 4)
			image.set_pixelv(at - r.position, Color8(sides, cell.element + 1, cell.strength, 255))
		position = Vector2(r.position) * _square
		_size = r.size
		_material.set_shader_parameter("cells", ImageTexture.create_from_image(image))
		_material.set_shader_parameter("cell_count", Vector2(_size))
	queue_redraw()


func _draw() -> void:
	if _size != Vector2i.ZERO:
		draw_rect(Rect2(Vector2.ZERO, Vector2(_size) * _square), Color.WHITE)
