shader_type canvas_item;
// The grounds of the overworld in one pass: the base tile of its region everywhere, paths and water laid over it from
// a map of one texel per square. Where two grounds meet, the line runs unevenly: grass grows over the edge of a path,
// a wet bank and a line of foam lie round the water, and the water drifts. A rise is
// ground a step higher: a lit rim round its top, under its lower edge a face of rock or earth with round corners, or
// stairs, a square high; in the one oblique view of the overworld its sides show no face, only the edge of its top; a
// shadow to its right and a dark foot.

uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
// r: path, g: water; one texel per square, read between the squares so that a ground fades to the next.
uniform sampler2D map_tex : filter_linear;
// The rises, each a rectangle of squares (x, y, width, height), a rise on a rise after it; at most eight.
uniform vec4 rises[8];
uniform int rise_count = 0;
// 1 for a rise built of stone: its face stands on the map as a thing.
uniform int terraces[8];
// r: stairs on the face under a rise; one texel per square, read exactly.
uniform sampler2D stairs_tex : filter_nearest;
// The picture of a face, seamless both ways, read at about the scale of the grounds.
uniform sampler2D ledge_tex : source_color, filter_linear_mipmap, repeat_enable;
// The map in squares, and the squares one picture of a ground covers each way.
uniform vec2 squares = vec2(1.0);
uniform float span = 2.0;
// The paving of a city: r is its kind (1 cobbles, 2 street, 3 plaza, of 255; 0 none); one texel per square, read exactly.
uniform sampler2D paving_tex : filter_nearest;
uniform sampler2D street_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D plaza_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D cobbles_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float plaza_span = 4.0;
uniform float cobbles_span = 4.0;
// The courses of the street are half a square high and begin on the lines of the squares, so that no edge cuts one.
uniform float street_span = 6.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return 0.55 * noise(p) + 0.3 * noise(p * 2.3 + 5.1) + 0.15 * noise(p * 5.7 + 9.3);
}

// The distance from `p` to the box from `lo` to `hi`, negative inside.
float sd_box(vec2 p, vec2 lo, vec2 hi) {
	vec2 d = abs(p - (lo + hi) * 0.5) - (hi - lo) * 0.5;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

// The width of a kerb in squares, and the course of the street's picture it is cut from (its upper and lower edge, in
// squares from the top of the picture, joints included).
const float KERB = 0.25;
const vec2 COURSE = vec2(0.5, 1.0);
// The kerb of the plaza, a whole course; the plaza lies a little higher than the street, which is a little darker.
const float PLAZA_KERB = 0.5;
const vec3 STREET_TONE = vec3(0.88, 0.87, 0.86);

// The paving of square `c`; beyond the map that of its edge.
int paving(ivec2 c) {
	return int(round(texelFetch(paving_tex, clamp(c, ivec2(0), ivec2(squares) - 1), 0).r * 255.0));
}

void fragment() {
	vec2 at = UV * squares;
	vec2 tuv = at / span;
	vec4 m = texture(map_tex, UV);
	float p = m.r + (fbm(at * 3.0) - 0.5) * 0.4;
	float w = m.g + (fbm(at * 2.2 + 17.0) - 0.5) * 0.3;
	vec3 col = texture(grass_tex, tuv).rgb;
	// The path: the grass over its edge shades the earth just inside it.
	vec3 earth = texture(path_tex, tuv).rgb;
	earth *= mix(0.8, 1.0, smoothstep(0.5, 0.62, p));
	col = mix(col, earth, smoothstep(0.48, 0.52, p));
	// The bank: wet earth round the water.
	vec3 wet = texture(path_tex, tuv * 1.3).rgb * vec3(0.7, 0.68, 0.64);
	col = mix(col, wet, smoothstep(0.31, 0.35, w));
	// The water: two layers drifting against each other, deeper away from the bank.
	vec2 drift = vec2(TIME * 0.025, TIME * 0.01);
	vec3 water = mix(texture(water_tex, tuv + drift).rgb,
			texture(water_tex, tuv * 1.27 - drift * 0.7 + 0.37).rgb, 0.45);
	water *= mix(1.04, 0.84, smoothstep(0.5, 0.95, w));
	col = mix(col, water, smoothstep(0.46, 0.5, w));
	// Foam where water meets the bank, coming and going.
	float foam = smoothstep(0.45, 0.49, w) * (1.0 - smoothstep(0.5, 0.56, w));
	foam *= 0.5 + 0.5 * sin(TIME * 1.4 + fbm(at * 4.0) * 7.0);
	col = mix(col, vec3(0.92, 0.97, 0.98), foam * 0.65);

	// The paving: straight along the squares, with a kerb of cut stone toward open ground and between two kinds, there on the
	// plaza's side. The kerb is a course of the street's own picture, so that it has its pixels, its light and its wear.
	vec2 suv = at / street_span;
	vec3 street = texture(street_tex, suv).rgb;
	vec3 plaza = texture(plaza_tex, at / plaza_span).rgb;
	vec3 cobbles = texture(cobbles_tex, at / cobbles_span).rgb * (0.88 + 0.24 * fbm(at * 0.7 + 40.0));      // its pattern is short: light and dark wander over it
	int kind = paving(ivec2(floor(at)));
	if (kind > 0) {
		vec2 f = fract(at);
		float across = 1.0;                        // how far to the nearest edge
		bool upright = false;                      // that edge runs up and down
		bool far_side = false;                     // it lies right or below
		int edge_kind = 0;                         // and what lies beyond it
		for (int dy = -1; dy <= 1; dy++) {
			for (int dx = -1; dx <= 1; dx++) {
				if (dx == 0 && dy == 0) {
					continue;
				}
				int beside = paving(ivec2(floor(at)) + ivec2(dx, dy));
				if (beside >= kind || (beside == 1 && kind == 2 && dx != 0)) {      // the slabs run out into the cobbles at its sides
					continue;
				}
				float gx = dx < 0 ? f.x : (dx > 0 ? 1.0 - f.x : 0.0);
				float gy = dy < 0 ? f.y : (dy > 0 ? 1.0 - f.y : 0.0);
				if (max(gx, gy) < across) {
					edge_kind = beside;
					across = max(gx, gy);
					upright = gx > gy;
					far_side = upright ? dx > 0 : dy > 0;
				}
			}
		}
		float kerb = kind == 3 ? PLAZA_KERB : KERB;
		bool to_grass = across < 1.0 && edge_kind == 0;
		col = kind == 1 ? cobbles : (kind == 2 ? street * STREET_TONE : plaza);
		vec2 step_x = dFdx(suv);
		vec2 step_y = dFdy(suv);
		if (across < kerb) {
			// Cobbles have no kerb. Down the strip from its upper (left) edge: the upper half of a course, then its lower half.
			float down = far_side ? kerb - across : across;
			float row = down < kerb * 0.5 ? COURSE.x + down : COURSE.y - (kerb - down);
			vec2 on = vec2((upright ? at.y : at.x) + 0.4, row) / street_span;
			if (kind > 1) {
				col = textureGrad(street_tex, on, step_x, step_y).rgb * 1.1;
			}
			// Grass grows over the kerb in tufts, so that a paving does not end as if cut with a knife.
			if (to_grass) {
				float over = kind == 1 ? (fbm(at * 4.0 + 3.0) - 0.3) * 0.6 : (fbm(at * 5.0 + 3.0) - 0.42) * 0.55;
				col = mix(col, texture(grass_tex, tuv).rgb, 1.0 - smoothstep(over - 0.012, over + 0.012, across));
			}
		}
	}
	// Where a street passes a lane of cobbles, its slabs run out into them, each course a different length.
	if (kind == 1) {
		ivec2 cell = ivec2(floor(at));
		float course = floor(at.y * 2.0);
		for (int side = -1; side <= 1; side += 2) {
			if (paving(cell + ivec2(side, 0)) != 2) {
				continue;
			}
			float off = side < 0 ? fract(at.x) : 1.0 - fract(at.x);
			float len = 0.12 + 0.3 * mod(course, 2.0) + 0.38 * hash(vec2(course, float(cell.x)));
			if (off < len) {
				col = street * STREET_TONE * mix(0.5, 1.0, smoothstep(0.015, 0.05, len - off));
			} else {
				col *= mix(0.7, 1.0, smoothstep(0.0, 0.07, off - len));
			}
		}
	}
	// What lies higher shades the ground to its right and below it: the plaza the street, any paving the grass.
	ivec2 here = ivec2(floor(at));
	vec2 into = fract(at);
	int above = paving(here + ivec2(0, -1));
	if (above > max(kind, 1)) {
		col *= mix(kind > 0 ? 0.55 : 0.86, 1.0, smoothstep(0.0, 0.17, into.y));
	}
	int before = paving(here + ivec2(-1, 0));
	if (before > max(kind, 1) && !(kind == 1 && before == 2)) {
		col *= mix(kind > 0 ? 0.7 : 0.88, 1.0, smoothstep(0.0, 0.12, into.x));
	}

	// Rises, in the order of the list, so that a rise on a rise is drawn after it. A rise reads by steps of light, from
	// the top down: its top a little lighter than the ground; a lit rim of grass round its edge, hanging over the face
	// in tufts; a dark line under that rim; the face, calmer than the ground, from mid light to dark; the darkest line
	// at its foot. Its sides show no face: the overworld is seen in one oblique view, in which only what faces the
	// viewer shows its height, so a side is only the edge of the top, drawn as a thin dark line. The light comes from the
	// front left, so it shades the ground to its right and, a little, behind it. The outline wanders round the rectangle
	// of squares, and the face changes its height and its light along its length.
	for (int i = 0; i < rise_count; i++) {
		vec4 R = rises[i];
		if (terraces[i] == 1) {
			// A terrace: straight, a course of cut stone along the sides and the back of its top, its shadow to its right and
			// at its foot. The face below is a thing that covers the row under it.
			vec2 lo = R.xy;
			vec2 hi = R.xy + R.zw;
			float low = hi.y + 1.06;                   // the foot of its face
			if (at.x > lo.x && at.x < hi.x && at.y > lo.y && at.y < hi.y) {
				float side = min(at.x - lo.x, hi.x - at.x);
				float back = at.y - lo.y;
				if (min(side, back) < KERB) {
					bool up = side < back;
					bool right = up && hi.x - at.x < at.x - lo.x;
					float down = up ? (right ? KERB - side : side) : back;
					float row = down < KERB * 0.5 ? COURSE.x + down : COURSE.y - (KERB - down);
					col = textureGrad(street_tex, vec2((up ? at.y : at.x) + 0.4, row) / street_span, dFdx(suv), dFdy(suv)).rgb * 1.25;
				} else {
					col *= 1.05;
				}
			} else {
				float cast = sd_box(at, vec2(lo.x + 0.2, lo.y + 0.1), vec2(hi.x + 0.45, low - 0.15));
				col *= mix(1.0, 0.62, 1.0 - smoothstep(-0.03, 0.05, cast));
				float under = at.y - low;
				if (at.x > lo.x && at.x < hi.x && under > 0.0) {
					col *= 1.0 - 0.5 * (1.0 - smoothstep(0.0, 0.16, under));
				}
				float by_edge = min(abs(at.x - lo.x), abs(at.x - hi.x));
				if (at.y > lo.y && at.y < low) {
					col *= 1.0 - 0.6 * (1.0 - smoothstep(0.015, 0.04, by_edge));
				}
			}
			continue;
		}
		float seed = float(i) * 13.7;
		float x0 = R.x + (fbm(vec2(seed + 1.0, at.y * 1.4)) - 0.5) * 0.4;
		float x1 = R.x + R.z + (fbm(vec2(seed + 5.0, at.y * 1.4)) - 0.5) * 0.4;
		float y0 = R.y + (fbm(vec2(at.x * 1.2, seed + 2.0)) - 0.5) * 0.4;
		float y1 = R.y + R.w + (fbm(vec2(at.x * 0.8, seed + 6.0)) - 0.5) * 0.3;
		float top = 0.05 + (fbm(vec2(at.x * 2.5, 8.2 + seed)) - 0.5) * 0.08;
		float tufts = pow(max(noise(vec2(at.x * 16.0, seed)) - 0.4, 0.0) / 0.6, 1.4) * 0.07;
		float tp = top + tufts;                    // the lower edge of the rim, under the edge of the top
		float to_end = min(at.x - x0, x1 - at.x);
		float foot = 0.8 + (fbm(vec2(at.x * 0.6, 1.7 + seed)) - 0.5) * 0.3 + (fbm(vec2(at.x * 3.0, 9.1)) - 0.5) * 0.06
				- 0.3 * pow(1.0 - smoothstep(0.0, 0.6, to_end), 2.0);
		float bottom = y1 + foot;
		float in_x = smoothstep(x0 - 0.02, x0 + 0.02, at.x) * (1.0 - smoothstep(x1 - 0.02, x1 + 0.02, at.x));
		float in_y = smoothstep(y0 - 0.02, y0 + 0.02, at.y) * (1.0 - smoothstep(bottom - 0.012, bottom + 0.012, at.y));
		float outside = 1.0 - in_x * in_y;

		// Its shadow to its right and a little behind it, on the ground outside it.
		float sh = sd_box(at, vec2(x0 + 0.2, y0 - 0.05), vec2(x1 + 0.3, bottom - 0.25));
		col *= mix(1.0, 0.66, (1.0 - smoothstep(-0.05, 0.12, sh)) * outside);
		// The shade at its foot: a dark line, then softer.
		float below = at.y - bottom;
		col *= 1.0 - step(0.0, below) * in_x * (0.45 * (1.0 - smoothstep(0.0, 0.05, below)) + 0.25 * (1.0 - smoothstep(0.0, 0.3, below)));
		// The edge of each side: a thin dark line on the ground beside the top.
		float by_side = min(abs(at.x - x0), abs(at.x - x1));
		float along = smoothstep(y0 - 0.02, y0 + 0.02, at.y) * (1.0 - smoothstep(bottom - 0.02, bottom + 0.02, at.y));
		col *= 1.0 - 0.4 * (1.0 - smoothstep(0.015, 0.05, by_side)) * along;

		// The top, lighter, with its lit rim.
		float on_top = smoothstep(x0 - 0.02, x0 + 0.02, at.x) * (1.0 - smoothstep(x1 - 0.02, x1 + 0.02, at.x))
				* smoothstep(y0 - 0.02, y0 + 0.02, at.y) * (1.0 - smoothstep(y1 + tp - 0.01, y1 + tp + 0.01, at.y));
		float edge = min(min(at.x - x0, x1 - at.x), min(at.y - y0, y1 + tp - at.y));
		float rim = 1.0 - smoothstep(0.02, 0.14, edge);
		col *= 1.0 + on_top * (0.07 + 0.16 * rim);
		col = mix(col, mix(vec3(dot(col, vec3(0.3, 0.59, 0.11))), col, 0.8) * vec3(1.03, 1.02, 0.94), on_top * rim);

		// The face: the picture read softly and with half its contrast, so that it stays calmer than the
		// ground, lit at the top and dark at the foot.
		float fy = at.y - y1;
		vec2 u1 = at * 0.5;
		vec2 u2 = at * 0.37 + 0.37;
		float pick = smoothstep(0.4, 0.6, fbm(vec2(at.x * 0.7, 4.0)));
		vec3 strip = mix(texture(ledge_tex, u1, 1.5).rgb,
				texture(ledge_tex, u2, 1.5).rgb, pick);
		vec3 mean = textureLod(ledge_tex, vec2(0.5), 10.0).rgb;
		strip = mix(mean, strip, 0.5);
		if (at.x >= x0 && at.x <= x1 && fy > 0.0 && fy < 1.2) {
			float v = clamp((fy - tp) / (foot - tp), 0.0, 1.0);
			float mask = smoothstep(tp - 0.01, tp + 0.01, fy) * (1.0 - smoothstep(foot - 0.012, foot + 0.012, fy));
			vec3 face = strip * mix(1.12, 0.5, pow(v, 0.9)) * (0.88 + 0.24 * fbm(vec2(at.x * 1.3, seed + 11.0)));
			// The dark line under the rim.
			face *= mix(0.35, 1.0, smoothstep(0.0, 0.06, fy - tp));
			face *= mix(1.08, 1.0, smoothstep(0.0, 0.3, at.x - x0)) * mix(0.7, 1.0, smoothstep(0.0, 0.45, x1 - at.x));
			vec2 f = fract(at);
			float stairs = texelFetch(stairs_tex, ivec2(floor(vec2(at.x, R.y + R.w + 0.5))), 0).r;
			float wide = abs(f.x - 0.5);
			if (stairs > 0.5 && wide < 0.3) {
				// Stairs: four even steps cut into the face, each tread worn to earth and lit, each riser in shade,
				// darker where they meet the face.
				float k = fract(clamp((fy - 0.05) / 0.77, 0.0, 1.0) * 4.0);
				face = (k < 0.7 ? mix(strip, earth, 0.65) * (1.2 - 0.12 * k) : mix(strip, earth, 0.3) * 0.6);
				face *= mix(0.6, 1.0, smoothstep(0.0, 0.06, 0.3 - wide));
				mask = smoothstep(0.04, 0.06, fy) * (1.0 - smoothstep(0.81, 0.83, fy));
			}
			col = mix(col, face, mask);
		}
	}

	COLOR = vec4(col, 1.0);
}
