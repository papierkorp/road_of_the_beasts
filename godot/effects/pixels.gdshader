shader_type canvas_item;
// A picture shown in pixels (`Pixels.dress`).
#include "res://effects/pixels.gdshaderinc"

uniform float colour_kept = 1.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, pixel_uv(UV, TEXTURE_PIXEL_SIZE));
	COLOR = vec4(muted(c.rgb, colour_kept), c.a) * tint;
}
