shader_type canvas_item;
// The grounds of the overworld in one pass: the base tile of its region everywhere, paths and water laid over it from
// a map of one texel per square. Where two grounds meet, the line runs unevenly: grass grows over the edge of a path,
// a wet bank and a line of foam lie round the water, the water drifts, and one region frays into the next.

uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
// The same three grounds of the second region.
uniform sampler2D grass2_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path2_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water2_tex : source_color, filter_linear_mipmap, repeat_enable;
// r: path, g: water, b: the second region; one texel per square, read between the squares so that a ground fades to the next.
uniform sampler2D map_tex : filter_linear;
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

	COLOR = vec4(col, 1.0);
}
