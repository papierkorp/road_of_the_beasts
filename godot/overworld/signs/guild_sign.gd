@tool
class_name GuildSign
extends Sprite2D
## A sign that hangs on a building of the map: a child of its `WorldThing`, moved by hand in the editor. The texture is
## what hangs there (`sign_board`, `sign_banner`, empty), `emblem` the white shape of a guild, a sect or a city laid on
## it in `color`. The game shows both as one picture (`picture`).

## Where on the board or the banner the emblem lies, in shares of its picture.
const FACE := {"sign_board": Rect2(0.25, 0.34, 0.5, 0.52), "sign_board_2": Rect2(0.22, 0.34, 0.56, 0.5),
		"sign_banner": Rect2(0.18, 0.15, 0.64, 0.5), "sign_banner_2": Rect2(0.18, 0.15, 0.64, 0.5)}

@export var emblem: Texture2D:
	set(value):
		emblem = value
		queue_redraw()
@export var color := Color(0.74, 0.58, 0.35):
	set(value):
		color = value
		queue_redraw()
## Squares wide it hangs.
@export var wide := 1.0:
	set(value):
		wide = value
		_fit()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if not texture_changed.is_connected(_fit):
		texture_changed.connect(_fit)
	_fit()


## The size does not follow the scale of the building's picture.
func _fit() -> void:
	if texture == null:
		return
	var over := get_parent() as Node2D
	scale = Vector2.ONE * WorldMap.SQUARE * wide / texture.get_width() / (over.scale.x if over != null else 1.0)
	queue_redraw()


## The emblem's place on the picture of what hangs, in its pixels: as large as `FACE` holds, in its middle.
func _place() -> Rect2:
	var size := texture.get_size()
	var face: Rect2 = FACE.get(texture.resource_path.get_file().get_basename(), Rect2(0.2, 0.2, 0.6, 0.6))
	face = Rect2(face.position * size, face.size * size)
	var e := emblem.get_size()
	e *= minf(face.size.x / e.x, face.size.y / e.y)
	return Rect2(face.get_center() - e / 2.0, e)


func _draw() -> void:
	if texture != null and emblem != null:
		var r := _place()
		draw_texture_rect(emblem, Rect2(r.position - texture.get_size() / 2.0, r.size), false, color)


## The board or banner with its emblem, as one picture.
func picture() -> Texture2D:
	if texture == null or emblem == null:
		return texture
	var out := _image(texture)
	var on := _image(emblem)
	var r := Rect2i(_place())
	on.resize(maxi(1, r.size.x), maxi(1, r.size.y), Image.INTERPOLATE_BILINEAR)
	for y in on.get_height():
		for x in on.get_width():
			var c := color
			c.a *= on.get_pixel(x, y).a
			var at := r.position + Vector2i(x, y)
			out.set_pixelv(at, out.get_pixelv(at).blend(c))
	return ImageTexture.create_from_image(out)


static func _image(t: Texture2D) -> Image:
	var img := t.get_image()
	if img.is_compressed():
		img.decompress()
	img.clear_mipmaps()
	img.convert(Image.FORMAT_RGBA8)
	return img
