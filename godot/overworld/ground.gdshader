shader_type canvas_item;
// The grounds of the overworld in one pass: the base tile of its region everywhere, paths and water laid over it from
// a map of one texel per square. Where two grounds meet, the line runs unevenly: grass grows over the edge of a path,
// a wet bank and a line of foam lie round the water, the water drifts, and one region frays into the next. A rise is
// ground a step higher: a rim of rock round its top, and under its lower edge a face of rock, or stairs, a square high.

uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
// The same three grounds of the second region.
uniform sampler2D grass2_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path2_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water2_tex : source_color, filter_linear_mipmap, repeat_enable;
// r: path, g: water, b: the second region; one texel per square, read between the squares so that a ground fades to the next.
uniform sampler2D map_tex : filter_linear;
// r: the steps up a square lies, a quarter each; g: a face of rock (the square above lies higher); b: stairs on that
// face; one texel per square, read exactly.
uniform sampler2D height_tex : filter_nearest;
// A strip of rock face, a square high, that runs on left and right without a seam; the second region's.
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

vec4 rise(ivec2 sq) {
	return texelFetch(height_tex, clamp(sq, ivec2(0), textureSize(height_tex, 0) - 1), 0);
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

	// Rises.
	ivec2 sq = ivec2(floor(at));
	vec2 f = fract(at);
	vec4 h = rise(sq);
	vec3 rock = mix(texture(ledge_tex, at.yx * 0.8).rgb, texture(ledge2_tex, at.yx * 0.8).rgb, r);
	float wob = (fbm(at * 3.0 + 3.0) - 0.5) * 0.22;
	float up = rise(sq + ivec2(0, -1)).r, west = rise(sq + ivec2(-1, 0)).r, east = rise(sq + ivec2(1, 0)).r;
	col *= 1.0 + h.r * 0.24;
	if (h.g < 0.5 && up < h.r - 0.1) {
		// The upper edge of a step: a lit lip of rock.
		col = mix(col, rock * 1.2, 1.0 - smoothstep(0.08, 0.1, f.y + wob * 0.5));
	}
	if (h.g > 0.5) {
		// The face: rock from under the grass of the edge down to an uneven foot, lit at the top, dark at the foot.
		float top = 0.1 + (fbm(vec2(at.x * 2.5, 8.2)) - 0.5) * 0.3;
		float foot = 0.84 + (fbm(vec2(at.x * 1.8, 1.7)) - 0.5) * 0.3;
		float v = clamp((f.y - top) / (foot - top), 0.0, 1.0);
		float mask = smoothstep(top - 0.01, top + 0.01, f.y) * (1.0 - smoothstep(foot - 0.012, foot + 0.012, f.y));
		float left = 0.16 + (fbm(vec2(2.0, at.y * 3.0)) - 0.5) * 0.3;
		float right = 0.84 + (fbm(vec2(7.0, at.y * 3.0)) - 0.5) * 0.3;
		float end_shade = 1.0;
		float across = 1.0;                    // 0 beyond the ends of the face
		if (rise(sq + ivec2(-1, 0)).g < 0.5 || west != h.r) across *= smoothstep(left - 0.01, left + 0.01, f.x);
		if (rise(sq + ivec2(1, 0)).g < 0.5 || east != h.r) {
			across *= 1.0 - smoothstep(right - 0.01, right + 0.01, f.x);
			end_shade = mix(1.0, 0.6, smoothstep(right - 0.35, right, f.x));
		}
		// Two readings of the strip at different widths, so that it does not repeat square by square.
		mask *= across;
		vec2 u1 = vec2(at.x * 0.42, v);
		vec2 u2 = vec2(at.x * 0.29 + 0.37, v);
		float pick = smoothstep(0.4, 0.6, fbm(vec2(at.x * 0.7, 4.0)));
		vec3 face = mix(mix(texture(ledge_tex, u1).rgb, texture(ledge_tex, u2).rgb, pick),
				mix(texture(ledge2_tex, u1).rgb, texture(ledge2_tex, u2).rgb, pick), r);
		face *= mix(1.25, 0.55, pow(v, 0.8)) * end_shade;
		if (h.b > 0.5 && abs(f.x - 0.5) < 0.32) {
			// Stairs: four steps of earth cut into the face, each tread lit and each riser in shade.
			float k = fract(clamp((f.y - 0.04) / 0.92, 0.0, 1.0) * 4.0);
			face = earth * 1.15 * (k < 0.7 ? 1.0 - 0.08 * k : 0.6);
			face *= 1.0 - 0.5 * (1.0 - smoothstep(0.0, 0.05, 0.32 - abs(f.x - 0.5)));
			mask = max(mask, 1.0 - smoothstep(0.95, 0.97, f.y));
		}
		// The grass of the rise over the face, its shadow just under it, and the shade at the foot.
		col *= mix(1.0, f.y < top ? (1.0 + up * 0.24) / (1.0 + h.r * 0.24) : mix(0.5, 0.8, smoothstep(foot, 1.0, f.y)), across);
		col = mix(col, face, mask);
	}
	{
		// The steep sides of a higher step beside this square: lit on its left, in shade on its right with its shadow
		// beyond; and the shade under a face.
		if (east > h.r + 0.1 && rise(sq + ivec2(1, 0)).g < 0.5) {
			float side = 0.78 + wob;
			col = mix(col, rock * mix(0.85, 1.15, smoothstep(side, 1.0, f.x)), smoothstep(side - 0.01, side + 0.01, f.x));
		}
		if (west > h.r + 0.1 && rise(sq + ivec2(-1, 0)).g < 0.5) {
			float side = 0.2 + wob;
			col *= mix(0.55, 1.0, smoothstep(side, side + 0.45, f.x));
			col = mix(col, rock * mix(0.45, 0.7, smoothstep(0.0, side, f.x)), 1.0 - smoothstep(side - 0.01, side + 0.01, f.x));
		}
		if (h.g < 0.5 && rise(sq + ivec2(0, -1)).g > 0.5 && rise(sq + ivec2(0, -1)).r == h.r) col *= mix(0.8, 1.0, smoothstep(0.0, 0.35, f.y));
	}

	COLOR = vec4(col, 1.0);
}
