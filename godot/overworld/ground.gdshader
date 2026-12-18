shader_type canvas_item;
// The grounds of the overworld in one pass: the base tile of its region everywhere, paths and water laid over it from
// a map of one texel per square. Where two grounds meet, the line runs unevenly: grass grows over the edge of a path,
// a wet bank and a line of foam lie round the water, the water drifts, and one region frays into the next. A rise is
// ground a step higher: under its lower edge a face of rock or earth with round corners, or stairs, a square high;
// steep sides, a shadow behind it and to its right, and shade at its foot.

uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
// The same three grounds of the second region.
uniform sampler2D grass2_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path2_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water2_tex : source_color, filter_linear_mipmap, repeat_enable;
// r: path, g: water, b: the second region; one texel per square, read between the squares so that a ground fades to the next.
uniform sampler2D map_tex : filter_linear;
// The rises, each a rectangle of squares (x, y, width, height), a rise on a rise after it; at most eight.
uniform vec4 rises[8];
uniform int rise_count = 0;
// r: stairs on the face under a rise; one texel per square, read exactly.
uniform sampler2D stairs_tex : filter_nearest;
// The picture of a face, seamless both ways, read at about the scale of the grounds; the second region's.
uniform sampler2D ledge_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ledge2_tex : source_color, filter_linear_mipmap, repeat_enable;
// The map in squares, and the squares one picture of a ground covers each way.
uniform vec2 squares = vec2(1.0);
uniform float span = 2.0;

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

void fragment() {
	vec2 at = UV * squares;
	vec2 tuv = at / span;
	vec4 m = texture(map_tex, UV);
	float p = m.r + (fbm(at * 3.0) - 0.5) * 0.4;
	float w = m.g + (fbm(at * 2.2 + 17.0) - 0.5) * 0.3;
	// How much of the second region: a wide, frayed border.
	float r = smoothstep(0.3, 0.7, m.b + (fbm(at * 1.3 + 31.0) - 0.5) * 0.7);

	vec3 col = mix(texture(grass_tex, tuv).rgb, texture(grass2_tex, tuv).rgb, r);
	// The path: the grass over its edge shades the earth just inside it.
	vec3 earth = mix(texture(path_tex, tuv).rgb, texture(path2_tex, tuv).rgb, r);
	earth *= mix(0.8, 1.0, smoothstep(0.5, 0.62, p));
	col = mix(col, earth, smoothstep(0.48, 0.52, p));
	// The bank: wet earth round the water.
	vec3 wet = mix(texture(path_tex, tuv * 1.3).rgb, texture(path2_tex, tuv * 1.3).rgb, r) * vec3(0.7, 0.68, 0.64);
	col = mix(col, wet, smoothstep(0.31, 0.35, w));
	// The water: two layers drifting against each other, deeper away from the bank.
	vec2 drift = vec2(TIME * 0.025, TIME * 0.01);
	vec3 water = mix(texture(water_tex, tuv + drift).rgb, texture(water_tex, tuv * 1.27 - drift * 0.7 + 0.37).rgb, 0.45);
	vec3 water2 = mix(texture(water2_tex, tuv + drift).rgb, texture(water2_tex, tuv * 1.27 - drift * 0.7 + 0.37).rgb, 0.45);
	water = mix(water, water2, r) * mix(1.04, 0.84, smoothstep(0.5, 0.95, w));
	col = mix(col, water, smoothstep(0.46, 0.5, w));
	// Foam where water meets the bank, coming and going.
	float foam = smoothstep(0.45, 0.49, w) * (1.0 - smoothstep(0.5, 0.56, w));
	foam *= 0.5 + 0.5 * sin(TIME * 1.4 + fbm(at * 4.0) * 7.0);
	col = mix(col, vec3(0.92, 0.97, 0.98), foam * 0.65);

	// Rises, in the order of the list, so that a rise on a rise is drawn after it. The light comes from the front left:
	// a face is lit, a step shades the ground behind it and to its right, and its foot sits in its own shade. The
	// outline wanders round the rectangle of squares, and the face changes its height and its light along its length.
	for (int i = 0; i < rise_count; i++) {
		vec4 R = rises[i];
		float seed = float(i) * 13.7;
		float x0 = R.x + (fbm(vec2(seed + 1.0, at.y * 1.4)) - 0.5) * 0.4;
		float x1 = R.x + R.z + (fbm(vec2(seed + 5.0, at.y * 1.4)) - 0.5) * 0.4;
		float y0 = R.y + (fbm(vec2(at.x * 1.2, seed + 2.0)) - 0.5) * 0.4;
		float y1 = R.y + R.w + (fbm(vec2(at.x * 0.8, seed + 6.0)) - 0.5) * 0.3;
		// The lower edge: grass of the top hanging over the face in tufts; an uneven foot, lower and higher along the
		// face, that rises at the ends, which rounds the corners.
		float top = 0.06 + (fbm(vec2(at.x * 2.5, 8.2 + seed)) - 0.5) * 0.12;
		float tufts = pow(max(noise(vec2(at.x * 18.0, seed)) - 0.45, 0.0) / 0.55, 1.5) * 0.07;
		float to_end = min(at.x - x0, x1 - at.x);
		float foot = 0.8 + (fbm(vec2(at.x * 0.6, 1.7 + seed)) - 0.5) * 0.35 + (fbm(vec2(at.x * 3.0, 9.1)) - 0.5) * 0.08
				- 0.35 * pow(1.0 - smoothstep(0.0, 0.6, to_end), 2.0);
		float side = 0.18 + (fbm(vec2(seed + 3.0, at.y * 3.0)) - 0.5) * 0.1;
		float bottom = y1 + foot;
		float in_x = smoothstep(x0 - side - 0.03, x0 - side + 0.03, at.x) * (1.0 - smoothstep(x1 + side - 0.03, x1 + side + 0.03, at.x));
		float in_y = smoothstep(y0 - 0.03, y0 + 0.03, at.y) * (1.0 - smoothstep(bottom - 0.012, bottom + 0.012, at.y));

		// Its shadow behind it and to its right, on the ground outside it.
		float sh = sd_box(at, vec2(x0 + 0.15, y0 - 0.03), vec2(x1 + side + 0.3, bottom - 0.3));
		col *= mix(1.0, 0.8, (1.0 - smoothstep(-0.06, 0.1, sh)) * (1.0 - in_x * in_y));
		// The shade at its foot, in front.
		float below = at.y - bottom;
		col *= 1.0 - 0.4 * step(0.0, below) * (1.0 - smoothstep(0.0, 0.3, below)) * in_x;

		// The top: a little lighter.
		float on_top = smoothstep(x0 - 0.03, x0 + 0.03, at.x) * (1.0 - smoothstep(x1 - 0.03, x1 + 0.03, at.x))
				* smoothstep(y0 - 0.04, y0 + 0.04, at.y) * step(at.y, y1 + top + tufts);
		col *= 1.0 + on_top * 0.05;
		// The steep sides, seen almost edge on: grass, lit on the left, in shade on the right.
		float west = (1.0 - smoothstep(x0 - 0.03, x0 + 0.03, at.x)) * in_x * in_y;
		col = mix(col, col * 1.07, west);
		float east = smoothstep(x1 - 0.03, x1 + 0.03, at.x) * in_x * in_y;
		col = mix(col, col * mix(0.68, 0.8, clamp((at.x - x1) / side, 0.0, 1.0)), east);

		// The face: the strip of rock or earth from under the grass of the top down to the foot, lit at the top,
		// darker at the foot, the overhanging grass shading it just under itself, lighter and darker where it
		// bulges and recedes, its left end turning to the light and its right end into shade; its colour drawn a
		// little toward the grey of the ground.
		float fy = at.y - y1;
		if (at.x >= x0 && at.x <= x1 && fy > 0.0 && fy < 1.2) {
			float tp = top + tufts;
			float v = clamp((fy - top) / (foot - top), 0.0, 1.0);
			float mask = smoothstep(0.04, 0.06, fy) * (1.0 - smoothstep(0.81, 0.83, fy));
			// Two readings of the picture at about the scale of the grounds, so that it does not repeat.
			vec2 u1 = at * 0.5;
			vec2 u2 = at * 0.37 + 0.37;
			float pick = smoothstep(0.4, 0.6, fbm(vec2(at.x * 0.7, 4.0)));
			vec3 strip = mix(mix(texture(ledge_tex, u1).rgb, texture(ledge_tex, u2).rgb, pick),
					mix(texture(ledge2_tex, u1).rgb, texture(ledge2_tex, u2).rgb, pick), r);
			strip = mix(vec3(dot(strip, vec3(0.3, 0.59, 0.11))), strip, 0.85);
			vec3 face = strip * mix(1.2, 0.62, pow(v, 0.8)) * (0.82 + 0.36 * fbm(vec2(at.x * 1.3, seed + 11.0)));
			face *= mix(0.55, 1.0, smoothstep(0.0, 0.08, fy - tp));
			face *= mix(1.12, 1.0, smoothstep(0.0, 0.3, at.x - x0)) * mix(0.62, 1.0, smoothstep(0.0, 0.45, x1 - at.x));
			vec2 f = fract(at);
			float stairs = texelFetch(stairs_tex, ivec2(floor(vec2(at.x, R.y + R.w + 0.5))), 0).r;
			float wide = abs(f.x - 0.5);
			if (stairs > 0.5 && wide < 0.3) {
				// Stairs: four even steps cut into the face, each tread worn to earth and
				// lit, each riser in shade, darker where they meet the face.
				float k = fract(clamp((fy - 0.05) / 0.77, 0.0, 1.0) * 4.0);
				face = (k < 0.7 ? mix(strip, earth, 0.65) * (1.2 - 0.12 * k) : mix(strip, earth, 0.3) * 0.62);
				face *= mix(0.7, 1.0, smoothstep(0.0, 0.06, 0.3 - wide));
				mask = smoothstep(0.04, 0.06, fy) * (1.0 - smoothstep(0.81, 0.83, fy));
			}
			col = mix(col, face, mask);
		}
	}

	COLOR = vec4(col, 1.0);
}
