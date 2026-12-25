class_name Placeholder
extends RefCounted
## What stands in for a picture not made yet, so that a place shows the size of a thing and nothing of an earlier look:
## a plain muted block in the view of the world (60°: a large top over a short front), or a plain ground.

## Pixels a square of the drawn picture has.
const SQUARE := 96
## How high a square of height shows on screen against a square of ground, at 60° above the horizon.
const FRONT := 0.577
## How much of its colour a placeholder keeps.
const COLOUR_KEPT := 0.7
const LINE := Color(0.16, 0.17, 0.17)
## Pixels of a plain ground, each way.
const GROUND := 256

static var _things := {}


## A block `size` squares wide and deep and `high` squares high.
static func thing(size: Vector2, high: float, color: Color) -> Texture2D:
	var key := [size, high, color]
	if not _things.has(key):
		var c := _muted(color)
		var w := maxi(8, roundi(size.x * SQUARE))
		var top := maxi(4, roundi(size.y * SQUARE))
		var front := maxi(4, roundi(high * FRONT * SQUARE))
		var img := Image.create(w, top + front, false, Image.FORMAT_RGBA8)
		img.fill(LINE)
		img.fill_rect(Rect2i(2, 2, w - 4, top - 3), c.lightened(0.12))
		img.fill_rect(Rect2i(2, top + 1, w - 4, front - 3), c.darkened(0.25))
		_things[key] = ImageTexture.create_from_image(img)
	return _things[key]


## A flight of stairs `size` squares wide and deep, rising northward to `high` squares; or, with `high` 0, the opening in
## a floor through which a flight goes down southward into the dark.
static func stairs(size: Vector2, high: float, color: Color) -> Texture2D:
	var key := ["stairs", size, high, color]
	if not _things.has(key):
		var c := _muted(color)
		var w := roundi(size.x * SQUARE)
		var h := roundi((size.y + high * FRONT) * SQUARE)
		var steps := roundi(size.y * 4.5)
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		img.fill(LINE)
		for k in steps:
			var from := roundi(float(k) / steps * h)
			var to := roundi(float(k + 1) / steps * h)
			var deep := float(k) / steps                # 0 at the north end
			var tone := c.lightened(0.2 * (1.0 - deep)) if high > 0.0 else c.darkened(0.15 + 0.8 * deep)
			var tread := roundi((to - from) * (size.y / (size.y + high * FRONT) if high > 0.0 else 0.6))
			img.fill_rect(Rect2i(5, from, w - 10, tread), tone)
			img.fill_rect(Rect2i(5, from + tread, w - 10, to - from - tread - 1), tone.darkened(0.35))
		for x in [0, w - 6]:                           # the strings beside the steps
			img.fill_rect(Rect2i(x + 1, 1, 4, h - 2), c.lightened(0.1))
		_things[key] = ImageTexture.create_from_image(img)
	return _things[key]


## Writes on `sprite`, a placeholder hanging in `holder`, what it stands for; `square` pixels a square.
static func name_it(holder: Node2D, sprite: Sprite2D, text: String, square: float) -> void:
	var size := sprite.get_rect().size * sprite.scale
	var middle := sprite.position + sprite.get_rect().get_center() * sprite.scale
	var l := Label.new()
	l.text = text
	l.theme = UiTheme.create()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", UiTheme.PAPER_LIGHT)
	l.add_theme_color_override("font_outline_color", UiTheme.INK)
	l.add_theme_constant_override("outline_size", roundi(0.07 * square))
	l.add_theme_font_size_override("font_size", roundi((0.26 if size.x > 1.9 * square else 0.16) * square))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size = Vector2(maxf(size.x, 1.2 * square), size.y)
	l.position = middle - l.size / 2.0
	holder.add_child(l)


## A ground of one colour with a faint grain.
static func ground(color: Color) -> Image:
	var c := _muted(color)
	var tones: Array[Color] = [c.darkened(0.03), c, c, c.lightened(0.025)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bytes := PackedByteArray()
	bytes.resize(GROUND * GROUND * 4)
	for i in GROUND * GROUND:
		bytes.encode_u32(i * 4, tones[rng.randi() % tones.size()].to_abgr32())
	return Image.create_from_data(GROUND, GROUND, false, Image.FORMAT_RGBA8, bytes)


static func _muted(color: Color) -> Color:
	var l := color.get_luminance()
	return Color(l, l, l).lerp(color, COLOUR_KEPT)
