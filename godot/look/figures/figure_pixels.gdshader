shader_type canvas_item;
// The picture of a figure of the overworld, in pixels and set into its world: a little muted, light from above, and a
// dark line round it like that of the painted things.
#include "res://look/effects/pixels.gdshaderinc"

uniform float colour_kept = 0.85;
uniform float line_strength = 0.8;

const vec3 INK = vec3(0.13, 0.13, 0.15);

void fragment() {
	vec2 uv = pixel_uv(UV, TEXTURE_PIXEL_SIZE);
	vec4 c = texture(TEXTURE, uv);
	float line = 0.0;
	for (int i = 0; i < 8; i++) {
		float t = float(i) * 0.7854;
		line = max(line, texture(TEXTURE, uv + vec2(cos(t), sin(t)) * TEXTURE_PIXEL_SIZE).a);
	}
	vec3 col = muted(c.rgb, colour_kept) * vec3(0.98, 1.0, 1.0) * mix(1.15, 0.95, smoothstep(0.3, 0.72, UV.y));
	COLOR = vec4(mix(INK, col, c.a), max(c.a, line * line_strength));
}
