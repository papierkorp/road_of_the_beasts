shader_type canvas_item;
// Flicker: the warm, bright parts of a picture (flame, glowing window, embers) pulse unevenly, the rest stays.
// A part counts as warm when it is red and much redder than blue; the dull brown of wood and the grey of stone do not.
#include "res://effects/rim.gdshaderinc"
#include "res://effects/pixels.gdshaderinc"

uniform float amount = 0.5; // how much brighter and darker the warm parts get
uniform float speed = 5.0;
uniform float phase = 0.0;
uniform float warm_from = 0.3; // red minus blue, from where a part flickers
uniform float width = 1.2;
uniform float colour_kept = 1.0;
uniform vec4 dark : source_color = vec4(0.12, 0.08, 0.06, 1.0);
uniform float rim_strength = 0.85;

void fragment() {
	vec4 c = texture(TEXTURE, pixel_uv(UV, TEXTURE_PIXEL_SIZE));
	float warm = smoothstep(warm_from, warm_from + 0.25, c.r - c.b) * smoothstep(0.45, 0.75, c.r);
	float t = TIME * speed + phase;
	float f = 0.5 + 0.25 * sin(t) + 0.15 * sin(t * 2.7 + 1.3) + 0.1 * sin(t * 6.1 + 4.0);
	c.rgb *= 1.0 + amount * warm * (f * 2.0 - 0.6);
	c.rgb = muted(c.rgb, colour_kept);
	COLOR = rim_dark(TEXTURE, UV, fwidth(UV) * width, c, dark, rim_strength);
}
