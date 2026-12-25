class_name Effects
extends RefCounted
## Small reusable effects for pictures (sprites), written as shaders in this folder; no scene knows about the others.
## `material(kind, params, width)` gives a ShaderMaterial of the effect `kind` with the given parameters (the
## uniforms of its shader; `kind` itself is skipped), `width` the dark rim line in screen pixels, and a phase of its
## own, so that two things of one kind do not move in step. Every effect draws the rim line itself, so a sprite
## with an effect needs no other material.
##   wind     the top sways, the foot stays (wind_sway.gdshader); the picture needs a margin: `padded`.
##   flicker  warm, bright parts pulse (flicker.gdshader).

const SHADERS := {
	"wind": "res://look/effects/wind_sway.gdshader",
	"flicker": "res://look/effects/flicker.gdshader",
}


static func material(kind: String, params: Dictionary, width := 1.2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADERS[kind])
	m.set_shader_parameter("width", width)
	m.set_shader_parameter("phase", randf() * TAU)
	for key: String in params:
		if key != "kind":
			m.set_shader_parameter(key, params[key])
	return m


## `texture` with a transparent margin of `share` of its width on both sides, for an effect that moves pixels sideways.
## The picture is drawn the same size when the caller widens it by the ratio of the widths.
static func padded(texture: Texture2D, share: float) -> Texture2D:
	var img := texture.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var pad := int(ceil(img.get_width() * share))
	var out := Image.create(img.get_width() + 2 * pad, img.get_height(), false, Image.FORMAT_RGBA8)
	out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(pad, 0))
	out.generate_mipmaps()
	return ImageTexture.create_from_image(out)
