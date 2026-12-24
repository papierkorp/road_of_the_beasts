shader_type canvas_item;
// Everything drawn before it on one grid of pixels `block` pixels of the screen wide, each the mean of what it covers.

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform int block = 2;

void fragment() {
	ivec2 from = ivec2(FRAGCOORD.xy) / block * block;
	ivec2 last = textureSize(screen, 0) - 1;
	vec3 sum = vec3(0.0);
	for (int y = 0; y < block; y++) {
		for (int x = 0; x < block; x++) {
			sum += texelFetch(screen, min(from + ivec2(x, y), last), 0).rgb;
		}
	}
	COLOR = vec4(sum / float(block * block), 1.0);
}
