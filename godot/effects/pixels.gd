class_name Pixels
extends RefCounted
## The look of the overworld in pixels: every picture and figure is made of pixels of one size (`BLOCK`), which move with
## it, so that nothing crawls when the map glides (pixels.gdshader, pixels.gdshaderinc).

## The side of a pixel, in pixels of the window at its full size (1920 × 1080).
const BLOCK := 1.8

static var _small := {}


## The picture `full` made `wide` pixels wide; kept for the next that asks.
static func small(full: Texture2D, wide: int) -> Texture2D:
	var key := [full, wide]
	if not _small.has(key):
		var img := full.get_image()
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGBA8)
		img.fix_alpha_edges()
		img.resize(maxi(1, wide), maxi(1, roundi(float(wide) * full.get_height() / full.get_width())), Image.INTERPOLATE_LANCZOS)
		_small[key] = ImageTexture.create_from_image(img)
	return _small[key]


## Shows the sprite `s`, whose picture and scale are set, in pixels at the same size, with the share `colour_kept` of
## its colour, or with `material` (one that reads the picture by `pixel_uv`).
static func dress(s: Sprite2D, colour_kept := 1.0, material: Material = null) -> void:
	var before := s.scale.x
	s.texture = small(s.texture, roundi(s.texture.get_width() * before / BLOCK))
	s.scale = Vector2.ONE * BLOCK
	s.offset *= before / BLOCK
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	s.material = material if material != null else look(colour_kept)


static func look(colour_kept := 1.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://effects/pixels.gdshader")
	m.set_shader_parameter("colour_kept", colour_kept)
	return m
