shader_type canvas_item;
// A fire of flat pixels on a plain rectangle `cells` pixels large: balls of flame rise from the coals at the lower edge,
// shrink and run into each other, so that tongues form and tear off; a few sparks, and a haze of light on what is behind.
uniform vec2 cells = vec2(40.0, 24.0);
uniform vec4 low : source_color = vec4(0.55, 0.17, 0.09, 0.8);
uniform vec4 mid : source_color = vec4(0.8, 0.33, 0.12, 0.95);
uniform vec4 high : source_color = vec4(0.92, 0.58, 0.24, 1.0);
uniform vec4 core : source_color = vec4(0.97, 0.83, 0.55, 1.0);

const int BALLS = 22;
const int SPARKS = 4;

float dice(float n) {
	return fract(sin(n * 78.233) * 43758.5453);
}

void fragment() {
	vec2 cell = floor(UV * cells) + 0.5;
	float wide = cells.x / cells.y;
	vec2 p = vec2((cell.x / cells.x - 0.5) * wide, 1.0 - cell.y / cells.y);    // the height is 1, the middle of the coals 0
	float t = floor(TIME * 15.0) / 15.0;
	float heat = 0.0;
	for (int i = 0; i < BALLS; i++) {
		float n = float(i) + 1.0;
		float turn = t * (0.75 + 0.6 * dice(n)) + dice(n + 40.0) * 9.0;
		float life = fract(turn);
		float again = n + floor(turn) * 17.0;                                  // each ball starts somewhere else
		float from = (dice(again) + dice(again + 3.0) - 1.0) * wide * 0.42;    // more of them in the middle
		float tall = (0.5 + 0.45 * dice(again + 7.0)) * (1.0 - 1.1 * abs(from) / wide);
		vec2 at = vec2(from * (1.0 - 0.45 * life) + 0.05 * sin(t * 4.0 + n * 2.1 + life * 5.0) * life, 0.07 + life * tall);
		float r = 0.105 * (1.0 - life) * smoothstep(0.0, 0.12, life) + 0.012;
		vec2 d = (p - at) * vec2(1.25, 0.5);
		heat += r * r / (dot(d, d) + 0.0008);
	}
	heat *= clamp(wide / 2.3, 0.45, 1.0);                                      // as many balls in a narrow fire lie closer
	heat *= smoothstep(-0.02, 0.1, p.y + 0.05 * sin(p.x * 23.0)) * smoothstep(0.5, 0.36, abs(p.x) / wide);
	vec4 c = heat > 4.2 ? core : heat > 2.1 ? high : heat > 1.1 ? mid : heat > 0.68 ? low : vec4(0.0);
	for (int i = 0; i < SPARKS; i++) {
		float n = float(i) + 60.0;
		float turn = t * (0.35 + 0.3 * dice(n)) + dice(n + 5.0);
		float life = fract(turn);
		vec2 at = vec2((dice(n + floor(turn)) - 0.5) * wide * 0.5 + 0.06 * sin(life * 9.0 + n), life);
		vec2 off = abs(p - at) * cells.y;
		if (max(off.x, off.y) < 0.5 && life < 0.92) {
			c = high;
		}
	}
	vec2 q = vec2(p.x / wide * 2.0, (p.y - 0.35) / 0.65);
	float haze = max(0.0, 1.0 - dot(q, q)) * (0.3 + 0.05 * sin(t * 7.0) + 0.04 * sin(t * 17.0));
	COLOR = c.a > 0.0 ? c : vec4(mid.rgb, haze);
}
