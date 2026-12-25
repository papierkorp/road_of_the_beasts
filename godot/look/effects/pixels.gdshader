shader_type canvas_item;
// A picture shown in pixels (`Pixels.dress`).
#include "res://look/effects/pixels.gdshaderinc"


varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, pixel_uv(UV, TEXTURE_PIXEL_SIZE));
	COLOR = c * tint;
}
