@tool
class_name WorldMap
extends Node2D
## The map of the overworld as it is laid out in the editor; the game reads it (`world_demo.gd`) and builds the
## world from it at its own size. Its children:
## - `Ground`, a TileMapLayer of `world_tiles.tres`: grass (also where nothing is painted), tall grass, path, water,
##   stairs; the map runs from square (0, 0) to the last painted square.
## - `Rises`: a ReferenceRect each, a rectangle of squares one step higher; a rise on a rise comes after it, at most
##   eight. Stairs (`Ground`) lie on the square below a rise's lower edge.
## - `Things`: what stands, a `WorldThing` each, its picture and its foot.
## - `Wild`: a Marker2D each, the square of a wild monster; `Start` and `Friend`, the
##   squares of the tamer and its monster.
## In the editor the grounds are drawn as in the game, under the tiles (`_preview`).

## Pixels of a square in the editor.
const SQUARE := 64
const ART := "res://overworld/map/pictures/%s.png"
## The pictures of a look (a folder of its own beside the others); a picture it does not have is taken from the others.
const ART_LOOK := "res://overworld/map/pictures/%s/%s.png"
const GROUND_SHADER := "res://overworld/map/ground.gdshader"
## Squares one picture of a ground lies over, each way.
const GROUND_SPAN := 2.0
## Squares one picture of a ground lies over in a look of pixel art, whose pictures have far more pixels.
const LOOK_SPAN := {"style_1": 5.0, "style_2": 5.0}
## The grounds by the column of their tile in `Ground`.
const GROUNDS: Array[String] = [".", ":", ",", "~", "="]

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
	var ground := _layer("Ground")
	if ground != null:
		seen.append_array(ground.tile_map_data)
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


## The picture `name` of `overworld/map/pictures/` in the look `from` (`""`: the folder itself), or null.
static func picture(name: String, from := "") -> Texture2D:
	if from != "" and ResourceLoader.exists(ART_LOOK % [from, name]):
		return load(ART_LOOK % [from, name])
	return load(ART % name) if ResourceLoader.exists(ART % name) else null


## The grounds of the whole map for `GROUND_SHADER`: the picture of each ground, and maps of one pixel per square,
## from which the shader lays them and makes every transition. The material does not depend on the size it is drawn at.
func ground_material(from := "") -> ShaderMaterial:
	var n := size()
	var map := Image.create_empty(n.x, n.y, false, Image.FORMAT_RGBA8)
	var stairs := Image.create_empty(n.x, n.y, false, Image.FORMAT_RGBA8)
	for y in n.y:
		for x in n.x:
			var k := ground_at(Vector2i(x, y))
			map.set_pixel(x, y, Color(1.0 if k in [",", "="] else 0.0, 1.0 if k == "~" else 0.0, 0.0))
			stairs.set_pixel(x, y, Color(1.0 if k == "=" else 0.0, 0.0, 0.0))
	var mat := ShaderMaterial.new()
	mat.shader = load(GROUND_SHADER)
	for part in ["grass", "path", "water"]:
		mat.set_shader_parameter(part + "_tex", picture("ground_" + part, from))
	mat.set_shader_parameter("ledge_tex", picture("ledge", from))
	mat.set_shader_parameter("map_tex", ImageTexture.create_from_image(map))
	mat.set_shader_parameter("stairs_tex", ImageTexture.create_from_image(stairs))
	var list := rises()
	var packed := PackedVector4Array()                       # the shader takes at most eight
	for r in list:
		packed.append(Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	packed.resize(8)
	mat.set_shader_parameter("rises", packed)
	mat.set_shader_parameter("rise_count", mini(list.size(), 8))
	mat.set_shader_parameter("squares", Vector2(n))
	mat.set_shader_parameter("span", float(LOOK_SPAN.get(from, GROUND_SPAN)))
	return mat
