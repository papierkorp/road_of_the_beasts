shader_type canvas_item;
// Flames of flat pixels, burning up from the lower edge of a plain rectangle, `cells` pixels large.
uniform vec2 cells = vec2(40.0, 24.0);
uniform vec4 low : source_color = vec4(0.62, 0.24, 0.12, 1.0);
uniform vec4 mid : source_color = vec4(0.86, 0.48, 0.2, 1.0);
uniform vec4 high : source_color = vec4(0.95, 0.8, 0.5, 1.0);

float grain(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(grain(i), grain(i + vec2(1.0, 0.0)), f.x), mix(grain(i + vec2(0.0, 1.0)), grain(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = (floor(UV * cells) + 0.5) / cells;
	float t = floor(TIME * 12.0) / 12.0;
	float up = 1.0 - p.y - 0.22 * pow(abs(p.x * 2.0 - 1.0), 2.0);    // the lower edge a shallow bowl
	if (up < 0.0) {
		discard;
	}
	float side = 1.0 - pow(abs(p.x * 2.0 - 1.0), 2.5);
	float x = p.x * cells.x / 7.0;
	float tongue = side * (0.3 + 1.0 * noise(vec2(x, up * 1.5 - t * 2.2)) * noise(vec2(x * 0.6 + 9.0, t * 1.3)) * 1.7);
	float in_it = 1.0 - up / max(tongue, 0.001);
	if (in_it < 0.0) {
		discard;
	}
	COLOR = in_it > 0.62 ? high : in_it > 0.3 ? mid : low;
}
