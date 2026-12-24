shader_type canvas_item;
// The picture of a figure set into the world: hard edges in a look of pixels, and with `world` the muted, cooler
// colours of the pictures round it, light from above, shade below, and a dark line round it like theirs.

uniform bool hard = true;
uniform float world = 0.0;
// The width of the line in pixels of the picture.
uniform float line = 1.0;

const vec3 INK = vec3(0.13, 0.13, 0.15);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float a = hard ? step(0.5, c.a) : c.a;
	float round_it = 0.0;
	for (int i = 0; i < 8; i++) {
		float t = float(i) * 0.7854;
		float b = texture(TEXTURE, UV + vec2(cos(t), sin(t)) * line * TEXTURE_PIXEL_SIZE).a;
		round_it = max(round_it, hard ? step(0.5, b) : b);
	}
	vec3 grey = vec3(dot(c.rgb, vec3(0.3, 0.59, 0.11)));
	vec3 set_in = mix(grey, c.rgb, 0.85) * vec3(0.98, 1.0, 1.0);
	set_in *= mix(1.15, 0.95, smoothstep(0.3, 0.72, UV.y));
	vec3 col = mix(c.rgb, mix(INK, set_in, a), world);
	COLOR = vec4(col, mix(a, max(a, round_it * 0.8), world));
}
