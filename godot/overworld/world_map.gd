@tool
class_name WorldMap
extends Node2D
## The map of the overworld as it is laid out in the editor; the game reads it (`world_demo.gd`) and builds the
## world from it at its own size. Its children:
## - `Ground`, a TileMapLayer of `world_tiles.tres`: grass (also where nothing is painted), tall grass, path, water,
##   stairs; the map runs from square (0, 0) to the last painted square.
## - `Style`, a TileMapLayer: which pictures a square takes (`STYLES`): the game's (also where nothing is painted),
##   or one of the test sets Day, Dark, Ink, Painted, Mineral, Autumn, Bright; the grounds fray into each other where styles meet.
## - `Rises`: a ReferenceRect each, a rectangle of squares one step higher; a rise on a rise comes after it, at most
##   eight. Stairs (`Ground`) lie on the square below a rise's lower edge.
## - `Things`: what stands, a `WorldThing` each, its picture and its foot.
## - `Wild`: a Marker2D each, the square of a wild monster; `Start` and `Friend`, the
##   squares of the tamer and its monster.
## - `Names`: a Marker2D each, a name written on the ground (the name of the node) with its middle at the marker.
## In the editor the grounds are drawn as in the game, under the tiles (`_preview`).

## Pixels of a square in the editor.
const SQUARE := 64
const ART := "res://assets/overworld/%s.png"
const GROUND_SHADER := "res://overworld/ground.gdshader"
## Squares one picture of a ground lies over, each way.
const GROUND_SPAN := 2.0
## The styles by their tile in `Style`: the folder of their pictures in `assets/overworld/`.
const STYLES: Array[String] = ["", "day/", "dark/", "ink/", "painted/", "mineral/", "autumn/", "bright/"]
## The side in pixels every picture of a ground is brought to, so that the pictures of all styles make one array.
const GROUND_SIDE := 1024
## The grounds by the column of their tile in `Ground`.
const GROUNDS: Array[String] = [".", ":", ",", "~", "="]

## The pictures of each ground in all styles as one array each (`_ground_array`), made once.
static var _arrays := {}

var _preview: ColorRect
var _seen := PackedByteArray()
var _clock := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		_preview = ColorRect.new()
		_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_preview, false, Node.INTERNAL_MODE_FRONT)
		_refresh()


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		return
	_clock -= delta
	if _clock <= 0.0:
		_clock = 0.4
		_refresh()


## Redraws the grounds in the editor when a tile or a rise has changed.
func _refresh() -> void:
	var seen := PackedByteArray()
	for layer: TileMapLayer in [_layer("Ground"), _layer("Style")]:
		if layer != null:
			seen.append_array(layer.tile_map_data)
	for r in rises():
		seen.append_array(var_to_bytes(r))
	if seen == _seen and _preview.material != null:
		return
	_seen = seen
	_preview.material = ground_material()
	_preview.size = Vector2(size()) * SQUARE


func _layer(name: String) -> TileMapLayer:
	return get_node_or_null(name) as TileMapLayer


## The size of the map in squares: from (0, 0) to the last square painted in `Ground`.
func size() -> Vector2i:
	var g := _layer("Ground")
	if g == null:
		return Vector2i.ONE
	var r := g.get_used_rect()
	return Vector2i(maxi(r.end.x, 1), maxi(r.end.y, 1))


func inside(c: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size()).has_point(c)


## The ground of square `c`: `.` grass, `:` tall grass, `,` path, `~` water, `=` stairs.
func ground_at(c: Vector2i) -> String:
	var g := _layer("Ground")
	if g == null or g.get_cell_source_id(c) < 0:
		return "."
	return GROUNDS[clampi(g.get_cell_atlas_coords(c).x, 0, GROUNDS.size() - 1)]


## The style of square `c`, an index of `STYLES`.
func style_at(c: Vector2i) -> int:
	var s := _layer("Style")
	if s == null or s.get_cell_source_id(c) < 0:
		return 0
	return clampi(s.get_cell_atlas_coords(c).x, 0, STYLES.size() - 1)


## The rises as rectangles of squares, in the order of the children of `Rises`.
func rises() -> Array[Rect2i]:
	var out: Array[Rect2i] = []
	var holder := get_node_or_null("Rises")
	if holder == null:
		return out
	for n in holder.get_children():
		if n is Control:
			var c := n as Control
			out.append(Rect2i((c.position / SQUARE).round(), (c.size / SQUARE).round()))
	return out


func things() -> Array[WorldThing]:
	var out: Array[WorldThing] = []
	var holder := get_node_or_null("Things")
	if holder != null:
		for n in holder.get_children():
			if n is WorldThing and (n as WorldThing).texture != null:
				out.append(n)
	return out


## The names written on the ground: each {text, at}, `at` in squares.
func names() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var holder := get_node_or_null("Names")
	if holder != null:
		for n in holder.get_children():
			if n is Node2D:
				out.append({text = String(n.name), at = (n as Node2D).position / SQUARE})
	return out


## The squares of the markers under `name`, or of the marker `name` itself.
func squares(name: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var n := get_node_or_null(name)
	if n == null:
		return out
	var markers: Array[Node] = n.get_children()
	if n is Marker2D:
		markers = [n]
	for m in markers:
		if m is Node2D:
			out.append(Vector2i(((m as Node2D).position / SQUARE).floor()))
	return out


## The path of the picture `name` in style `style`, else the game's; "" if there is none.
static func picture_path(name: String, style: int) -> String:
	var own := ART % (STYLES[style] + name)
	if ResourceLoader.exists(own):
		return own
	return ART % name if ResourceLoader.exists(ART % name) else ""


static func picture(name: String, style: int) -> Texture2D:
	var path := picture_path(name, style)
	return load(path) if path != "" else null


## The grounds of the whole map for `GROUND_SHADER`: the pictures of each ground in all styles as an array, and maps
## of one pixel per square, from which the shader lays them and makes every transition. The material does not depend
## on the size it is drawn at.
func ground_material() -> ShaderMaterial:
	var n := size()
	var map := Image.create_empty(n.x, n.y, false, Image.FORMAT_RGBA8)
	var styles_a := Image.create_empty(n.x, n.y, false, Image.FORMAT_RGBA8)   # styles 1 to 4, one channel each
	var styles_b := Image.create_empty(n.x, n.y, false, Image.FORMAT_RGBA8)   # styles 5 to 7
	var stairs := Image.create_empty(n.x, n.y, false, Image.FORMAT_RGBA8)
	for y in n.y:
		for x in n.x:
			var c := Vector2i(x, y)
			var k := ground_at(c)
			var s := style_at(c)
			map.set_pixel(x, y, Color(1.0 if k in [",", "="] else 0.0, 1.0 if k == "~" else 0.0, 0.0))
			var a := Color(0, 0, 0, 0)
			var b := Color(0, 0, 0, 0)
			if s >= 1 and s <= 4:
				a[s - 1] = 1.0
			elif s >= 5:
				b[s - 5] = 1.0
			styles_a.set_pixel(x, y, a)
			styles_b.set_pixel(x, y, b)
			stairs.set_pixel(x, y, Color(1.0 if k == "=" else 0.0, 0.0, 0.0))
	var mat := ShaderMaterial.new()
	mat.shader = load(GROUND_SHADER)
	for part in ["grass", "path", "water"]:
		mat.set_shader_parameter(part + "_tex", _ground_array("ground_" + part))
	mat.set_shader_parameter("ledge_tex", _ground_array("ledge"))
	mat.set_shader_parameter("map_tex", ImageTexture.create_from_image(map))
	mat.set_shader_parameter("styles_a_tex", ImageTexture.create_from_image(styles_a))
	mat.set_shader_parameter("styles_b_tex", ImageTexture.create_from_image(styles_b))
	mat.set_shader_parameter("stairs_tex", ImageTexture.create_from_image(stairs))
	var list := rises()
	var packed := PackedVector4Array()                       # the shader takes at most eight
	for r in list:
		packed.append(Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	packed.resize(8)
	mat.set_shader_parameter("rises", packed)
	mat.set_shader_parameter("rise_count", mini(list.size(), 8))
	mat.set_shader_parameter("squares", Vector2(n))
	mat.set_shader_parameter("span", GROUND_SPAN)
	return mat


## The picture `name` in every style, a layer each in the order of `STYLES` (a style without it takes the game's),
## each brought to `GROUND_SIDE` with its mipmaps.
static func _ground_array(name: String) -> Texture2DArray:
	if _arrays.has(name):
		return _arrays[name]
	var images: Array[Image] = []
	for s in STYLES.size():
		var tex := picture(name, s)
		var img := tex.get_image() if tex != null else Image.create_empty(4, 4, false, Image.FORMAT_RGBA8)
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGBA8)
		if img.get_size() != Vector2i(GROUND_SIDE, GROUND_SIDE):
			img.resize(GROUND_SIDE, GROUND_SIDE, Image.INTERPOLATE_BILINEAR)
		img.generate_mipmaps()
		images.append(img)
	var array := Texture2DArray.new()
	array.create_from_images(images)
	_arrays[name] = array
	return array
