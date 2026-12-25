shader_type canvas_item;
// The ground of the inner world: every square of land shows its ground's picture (in the array `grounds`,
// `span` squares a picture); the line between two grounds wanders evenly to both sides of the edge of their squares, so
// that each keeps its size (`priority` only says on which side of the line a ground lies), as does the edge of the land; water moves and has a foam line where land meets it.

uniform sampler2DArray grounds : filter_linear_mipmap, repeat_enable;
// One pixel a square: r the index of the ground (as index / 255), a 1 where there is land.
uniform sampler2D cells : filter_nearest, repeat_disable;
uniform vec2 cell_origin;
uniform vec2 cell_count;
uniform float square_px = 64.0;
uniform float water_index = 4.0;
uniform float priority[16];
// Squares a picture of the ground covers each way.
uniform float span = 5.0;

// How soft the line between two grounds is, in squares, and that of a shore.
const float EDGE = 0.03;
const float SHORE = 0.14;
// How far the line between two grounds may wander, in squares: half of it to either side at most.
const float WANDER = 0.34;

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

// x: the index of the ground, y: 1 for land, 0 for none.
vec2 cell(vec2 c) {
	vec2 q = c - cell_origin;
	if (q.x < 0.0 || q.y < 0.0 || q.x >= cell_count.x || q.y >= cell_count.y) {
		return vec2(0.0, 0.0);
	}
	vec4 t = texelFetch(cells, ivec2(q), 0);
	return vec2(floor(t.r * 255.0 + 0.5), t.a);
}

vec3 ground_color(float idx, vec2 p, float lod) {
	vec2 uv = p / span;
	lod = max(0.0, lod - log2(span / 2.0));
	if (idx == water_index) {
		vec2 flow = vec2(TIME * 0.010, TIME * 0.007);
		vec2 wob = vec2(sin(p.y * 5.0 + TIME * 0.9), cos(p.x * 4.0 + TIME * 0.7)) * 0.006;
		vec3 a = textureLod(grounds, vec3(uv + flow + wob, idx), lod).rgb;
		vec3 b = textureLod(grounds, vec3(uv * 1.37 - flow * 1.6 - wob, idx), lod).rgb;
		return mix(a, b, 0.5);
	}
	return textureLod(grounds, vec3(uv, idx), lod).rgb;
}

void fragment() {
	vec2 p = pos;
	vec2 cc = floor(p);
	vec2 f = p - cc;
	float lod = max(0.0, log2(max(length(dFdx(p * 0.5)), length(dFdy(p * 0.5))) * 1024.0));
	float n = noise(p * 3.1) * 0.6 + noise(p * 9.0 + 7.0) * 0.4;
	vec2 own = cell(cc);
	float alpha = own.y;
	vec3 col = vec3(0.0);
	if (own.y > 0.5) {
		col = ground_color(own.x, p, lod);
	}
	float foam = 0.0;
	float to_land = 9.0;
	float to_void = 9.0;
	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			if (dx == 0 && dy == 0) {
				continue;
			}
			vec2 lo = vec2(float(dx), float(dy));
			vec2 nb = cell(cc + lo);
			float d = length(max(max(lo - f, f - (lo + vec2(1.0))), vec2(0.0)));
			if (nb.y < 0.5) {
				to_void = min(to_void, d);
				continue;
			}
			to_land = min(to_land, d);
			if (own.y > 0.5 && nb.x == own.x) {
				continue;
			}
			// The higher ground gives way where the lower one gains, by the same line.
			float line = (n - 0.5) * WANDER;
			float reach = own.y < 0.5 ? 1.0 - d : (priority[int(nb.x)] > priority[int(own.x)] ? line : -line);
			bool shore = own.x == water_index || nb.x == water_index;
			float soft = 0.5 * (shore ? SHORE : EDGE);
			float w = own.y < 0.5 ? reach : 1.0 - smoothstep(reach - soft, reach + soft, d);
			if (own.y > 0.5 && shore) {
				foam = max(foam, 4.0 * w * (1.0 - w));
			}
			if (w <= 0.0) {
				continue;
			}
			vec3 g = ground_color(nb.x, p, lod);
			if (own.y < 0.5) {
				if (w > alpha) {
					col = g;
					alpha = w;
				}
			} else {
				col = mix(col, g, w);
			}
		}
	}
	// The edge of the land wanders to both sides of the squares, so that no straight line is left.
	float out_by = own.y > 0.5 ? -to_void : to_land;
	float edge = (n - 0.5) * WANDER;
	alpha = 1.0 - smoothstep(edge - EDGE, edge, out_by);
	if (foam > 0.0) {
		float wave = 0.5 + 0.5 * sin(p.x * 9.0 + p.y * 7.0 + TIME * 1.4 + n * 6.0);
		col = mix(col, vec3(0.88, 0.96, 1.0), foam * (0.18 + 0.3 * wave));
	}
	COLOR = vec4(col, alpha);
}
