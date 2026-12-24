shader_type canvas_item;
// Wind: the top of a picture sways from side to side, the foot stays. Plants, banners, hanging things.
// Needs a transparent margin at both sides of the picture for the swing (`Effects.padded`); the shift is made
// per pixel, so the picture needs no mesh. `stiff` is how much of the height from the top moves: the lower part
// stays (a jar holding a lotus: 0.4). The rim line of `rim.gdshaderinc` follows the moving shape.
#include "res://effects/rim.gdshaderinc"
#include "res://effects/pixels.gdshaderinc"

uniform float strength = 0.02; // the swing at the top, a share of the picture's width
uniform float speed = 1.2; // swings a second, about
uniform float phase = 0.0; // set apart for each thing, so that they do not move in step
uniform float stiff = 0.5;
uniform float width = 1.2;
uniform float colour_kept = 1.0;
uniform vec4 dark : source_color = vec4(0.12, 0.08, 0.06, 1.0);
uniform float rim_strength = 0.85;

void fragment() {
	float top = clamp(1.0 - UV.y / stiff, 0.0, 1.0);
	float t = TIME * speed + phase;
	float sway = (sin(t) + 0.45 * sin(t * 2.3 + 1.7)) * strength * top * top;
	vec2 uv = UV - vec2(sway, 0.0);
	vec4 c = texture(TEXTURE, pixel_uv(uv, TEXTURE_PIXEL_SIZE));
	c.rgb = muted(c.rgb, colour_kept);
	COLOR = rim_dark(TEXTURE, uv, fwidth(UV) * width, c, dark, rim_strength);
}
