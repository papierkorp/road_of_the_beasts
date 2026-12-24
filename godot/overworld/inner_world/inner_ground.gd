class_name InnerGround
extends Node2D
## The ground of the inner world, drawn by one shader (`inner_ground.gdshader`) over the land: the ground of every
## square from its picture, with an uneven line where one ground grows over another and over the edge of the land,
## and moving water. It only draws; what lies where is the `TileMapLayer` of the inner world, read by `refresh`.

## Pixels each picture is made of before they go into the array.
const PICTURE_PX := 1024
## The ring of squares round the land that is drawn, so that the land can grow over the void a little.
const RING := 1

var _square := 64.0
var _material := ShaderMaterial.new()
var _bounds := Rect2i()
var _image: Image
var _texture: ImageTexture
## Ground ids in the order of the array, and the index of each.
var _index := {}
var _water := -1


## `grounds`: [{id, picture, priority, water, span, as_painted}] in the order of the ground tile's columns.
func setup(grounds: Array, square: float) -> void:
	_square = square
	var shader := load("res://overworld/inner_world/inner_ground.gdshader") as Shader
	_material.shader = shader
	var images: Array[Image] = []
	var priorities := PackedFloat32Array()
	priorities.resize(16)
	var spans := PackedFloat32Array()
	spans.resize(16)
	var painted := PackedFloat32Array()
	painted.resize(16)
	for i in grounds.size():
		var g: Dictionary = grounds[i]
		var img := (load(g.picture) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGBA8)
		if img.get_width() != PICTURE_PX or img.get_height() != PICTURE_PX:
			img.resize(PICTURE_PX, PICTURE_PX, Image.INTERPOLATE_LANCZOS)
		img.generate_mipmaps()
		images.append(img)
		priorities[i] = g.priority
		spans[i] = g.span
		painted[i] = 1.0 if g.as_painted else 0.0
		_index[g.id] = i
		if g.water:
			_water = i
	var layers := Texture2DArray.new()
	layers.create_from_images(images)
	_material.set_shader_parameter("grounds", layers)
	_material.set_shader_parameter("priority", priorities)
	_material.set_shader_parameter("span", spans)
	_material.set_shader_parameter("as_painted", painted)
	_material.set_shader_parameter("water_index", float(_water))
	_material.set_shader_parameter("square_px", square)
	material = _material
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


## Reads every square of `layer` again (after land was laid).
func refresh(layer: TileMapLayer) -> void:
	var used := layer.get_used_rect().grow(RING)
	_bounds = used
	_image = Image.create(used.size.x, used.size.y, false, Image.FORMAT_RGBA8)
	for c in layer.get_used_cells():
		_set_pixel(c, layer.get_cell_atlas_coords(c).x)
	_texture = ImageTexture.create_from_image(_image)
	_material.set_shader_parameter("cells", _texture)
	_material.set_shader_parameter("cell_origin", Vector2(used.position))
	_material.set_shader_parameter("cell_count", Vector2(used.size))
	queue_redraw()


## One square got another ground.
func set_ground(c: Vector2i, ground: int) -> void:
	if _image == null or not _bounds.has_point(c):
		return
	_set_pixel(c, ground)
	_texture.update(_image)


func _set_pixel(c: Vector2i, ground: int) -> void:
	var at := c - _bounds.position
	if at.x >= 0 and at.y >= 0 and at.x < _image.get_width() and at.y < _image.get_height():
		_image.set_pixel(at.x, at.y, Color(ground / 255.0, 0.0, 0.0, 1.0))


func _draw() -> void:
	if _image != null:
		draw_rect(Rect2(Vector2(_bounds.position) * _square, Vector2(_bounds.size) * _square), Color.WHITE)
