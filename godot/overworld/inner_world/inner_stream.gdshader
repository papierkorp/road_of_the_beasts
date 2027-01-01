shader_type canvas_item;
// The qi vein of the inner world as it is seen while walking: a quiet stream of light in the ground, drawn in blocks
// of pixels like the rest of the world.

// One pixel a square: r the sides it comes in by (bits 0 to 3, in the order of QiVeinRules.DIRS) and goes out by (bits
// 4 to 7), g its Element + 1, b its strength, a 1 where a vein runs.
uniform sampler2D cells : filter_nearest, repeat_disable;
uniform vec2 cell_count;
uniform float square_px = 64.0;
// Pixels of the world a block is wide.
uniform float block = 3.6;
uniform vec4 tones[9] : source_color;

varying vec2 pos;

void vertex() {
	pos = VERTEX / square_px;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = (floor(pos * square_px / block) + 0.5) * block / square_px;
	vec2 c = floor(p);
	vec4 t = c.x < 0.0 || c.y < 0.0 || c.x >= cell_count.x || c.y >= cell_count.y ? vec4(0.0) : texelFetch(cells, ivec2(c), 0);
	if (t.a < 0.5) {
		discard;
	}
	int sides = int(t.r * 255.0 + 0.5);
	float strength = t.b * 255.0;
	vec2 f = p - c - 0.5;
	vec2 dirs[4] = {vec2(1.0, 0.0), vec2(0.0, 1.0), vec2(-1.0, 0.0), vec2(0.0, -1.0)};
	float d = length(f) + 0.04;
	float way = 0.5;       // how far along the square, from 0 where it comes in to 1 where it goes out
	for (int k = 0; k < 8; k++) {
		if ((sides >> k & 1) == 0) {
			continue;
		}
		vec2 dir = k < 4 ? -dirs[k] : dirs[k - 4];
		float along = clamp(dot(f, dir), 0.0, 0.5);
		float to = length(f - dir * along);
		if (to < d) {
			d = to;
			way = k < 4 ? 0.5 - along : 0.5 + along;
		}
	}
	d += (noise(p * 7.0) - 0.5) * 0.10;
	float wide = 0.11 + 0.013 * min(strength, 14.0);
	float flow = 0.5 + 0.5 * sin(6.2832 * (way * 1.0 - TIME * 0.45) + noise(p * 5.0) * 3.0);
	vec3 tone = tones[int(t.g * 255.0 + 0.5)].rgb;
	float halo = 1.0 - smoothstep(wide, wide + 0.16, d);
	float body = step(d, wide);
	float core = step(d, wide * 0.5);
	vec3 col = mix(tone * 0.72, tone, core);
	col = mix(col, vec3(1.0, 0.98, 0.9), core * step(0.86, flow) * 0.4);
	COLOR = vec4(col, max(halo * 0.20, body * (0.42 + 0.10 * flow) + core * 0.16));
}
