shader_type canvas_item;
// The grounds of the overworld in one pass: the base tile of its region everywhere, paths and water laid over it from
// a map of one texel per square. Where two grounds meet, the line runs unevenly: grass grows over the edge of a path,
// a wet bank and a line of foam lie round the water, the water drifts, and one style of pictures frays into the next. A rise is
// ground a step higher: a lit rim round its top, under its lower edge a face of rock or earth with round corners, or
// stairs, a square high; in the one oblique view of the overworld its sides show no face, only the edge of its top; a
// shadow to its right and a dark foot.

// Each ground in every style of pictures, a layer each: the game's, then the test sets Day, Dark, Ink, Painted,
// Mineral, Autumn and Bright.
uniform sampler2DArray grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray path_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray water_tex : source_color, filter_linear_mipmap, repeat_enable;
// r: path, g: water; one texel per square, read between the squares so that a ground fades to the next.
uniform sampler2D map_tex : filter_linear;
// The styles 1 to 4 (r, g, b, a) and 5 to 7 (r, g, b) of each square, read between the squares in the same way.
uniform sampler2D styles_a_tex : filter_linear;
uniform sampler2D styles_b_tex : filter_linear;
// The rises, each a rectangle of squares (x, y, width, height), a rise on a rise after it; at most eight.
uniform vec4 rises[8];
uniform int rise_count = 0;
// r: stairs on the face under a rise; one texel per square, read exactly.
uniform sampler2D stairs_tex : filter_nearest;
// The picture of a face, seamless both ways, read at about the scale of the grounds; in every style.
uniform sampler2DArray ledge_tex : source_color, filter_linear_mipmap, repeat_enable;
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

// A picture in every style, mixed by the share of each: `wa` styles 0 to 3, `wb` styles 4 to 7; a style without a
// share is not read.
vec3 styled(sampler2DArray t, vec2 uv, vec4 wa, vec4 wb) {
	vec3 c = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (wa[i] > 0.001) c += texture(t, vec3(uv, float(i))).rgb * wa[i];
	}
	for (int i = 0; i < 4; i++) {
		if (wb[i] > 0.001) c += texture(t, vec3(uv, float(i + 4))).rgb * wb[i];
	}
	return c;
}

vec3 styled_soft(sampler2DArray t, vec2 uv, float bias, vec4 wa, vec4 wb) {
	vec3 c = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (wa[i] > 0.001) c += texture(t, vec3(uv, float(i)), bias).rgb * wa[i];
	}
	for (int i = 0; i < 4; i++) {
		if (wb[i] > 0.001) c += texture(t, vec3(uv, float(i + 4)), bias).rgb * wb[i];
	}
	return c;
}

vec3 styled_mean(sampler2DArray t, vec4 wa, vec4 wb) {
	vec3 c = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (wa[i] > 0.001) c += textureLod(t, vec3(0.5, 0.5, float(i)), 10.0).rgb * wa[i];
	}
	for (int i = 0; i < 4; i++) {
		if (wb[i] > 0.001) c += textureLod(t, vec3(0.5, 0.5, float(i + 4)), 10.0).rgb * wb[i];
	}
	return c;
}

// The share of a style from its channel: a wide, frayed border.
float share(float v, float seed, vec2 at) {
	return v > 0.0 ? smoothstep(0.3, 0.7, v + (fbm(at * 1.3 + seed) - 0.5) * 0.7) : 0.0;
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
	// How much of each style: the game's takes what the test sets leave.
	vec4 sa = texture(styles_a_tex, UV);
	vec4 sb = texture(styles_b_tex, UV);
	vec4 wa = vec4(0.0, share(sa.r, 31.0, at), share(sa.g, 57.0, at), share(sa.b, 83.0, at));
	vec4 wb = vec4(share(sa.a, 109.0, at), share(sb.r, 135.0, at), share(sb.g, 161.0, at), share(sb.b, 187.0, at));
	float sum = wa.y + wa.z + wa.w + wb.x + wb.y + wb.z + wb.w;
	wa /= max(1.0, sum);
	wb /= max(1.0, sum);
	wa.x = 1.0 - min(sum, 1.0);

	vec3 col = styled(grass_tex, tuv, wa, wb);
	// The path: the grass over its edge shades the earth just inside it.
	vec3 earth = styled(path_tex, tuv, wa, wb);
	earth *= mix(0.8, 1.0, smoothstep(0.5, 0.62, p));
	col = mix(col, earth, smoothstep(0.48, 0.52, p));
	// The bank: wet earth round the water.
	vec3 wet = styled(path_tex, tuv * 1.3, wa, wb) * vec3(0.7, 0.68, 0.64);
	col = mix(col, wet, smoothstep(0.31, 0.35, w));
	// The water: two layers drifting against each other, deeper away from the bank.
	vec2 drift = vec2(TIME * 0.025, TIME * 0.01);
	vec3 water = mix(styled(water_tex, tuv + drift, wa, wb),
			styled(water_tex, tuv * 1.27 - drift * 0.7 + 0.37, wa, wb), 0.45);
	water *= mix(1.04, 0.84, smoothstep(0.5, 0.95, w));
	col = mix(col, water, smoothstep(0.46, 0.5, w));
	// Foam where water meets the bank, coming and going.
	float foam = smoothstep(0.45, 0.49, w) * (1.0 - smoothstep(0.5, 0.56, w));
	foam *= 0.5 + 0.5 * sin(TIME * 1.4 + fbm(at * 4.0) * 7.0);
	col = mix(col, vec3(0.92, 0.97, 0.98), foam * 0.65);

	// Rises, in the order of the list, so that a rise on a rise is drawn after it. A rise reads by steps of light, from
	// the top down: its top a little lighter than the ground; a lit rim of grass round its edge, hanging over the face
	// in tufts; a dark line under that rim; the face, calmer than the ground, from mid light to dark; the darkest line
	// at its foot. Its sides show no face: the overworld is seen in one oblique view, in which only what faces the
	// viewer shows its height, so a side is only the edge of the top, drawn as a thin dark line. The light comes from the
	// front left, so it shades the ground to its right and, a little, behind it. The outline wanders round the rectangle
	// of squares, and the face changes its height and its light along its length.
	for (int i = 0; i < rise_count; i++) {
		vec4 R = rises[i];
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
		vec3 strip = mix(styled_soft(ledge_tex, u1, 1.5, wa, wb),
				styled_soft(ledge_tex, u2, 1.5, wa, wb), pick);
		vec3 mean = styled_mean(ledge_tex, wa, wb);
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
