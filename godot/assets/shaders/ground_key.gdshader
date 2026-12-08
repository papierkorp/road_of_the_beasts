shader_type canvas_item;
// A painted ground laid into the paper of the board: the paper of the picture is cut away, so only what was
// painted lies on the board, and the picture fades out toward its rim instead of ending at the edge of a square.
// The colour of a vertex says how: round = false · alpha is how much of the picture stands at that vertex (the
// board draws a square as nine parts and lets the outer ones run out) · round = true · red is the radius of the
// part kept, in half pictures, and alpha its strength.

uniform vec3 paper = vec3(0.94, 0.90, 0.82);
uniform float low = 0.08;
uniform float high = 0.26;
uniform bool round = false;
varying vec4 lay;

void vertex() {
	lay = COLOR;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float a = smoothstep(low, high, distance(t.rgb, paper));
	if (round) {
		float d = distance(UV, vec2(0.5)) * 2.0;
		a *= lay.a * (1.0 - smoothstep(lay.r * 0.86, lay.r, d));
	} else {
		a *= smoothstep(0.0, 1.0, lay.a) * lay.r;
	}
	COLOR = vec4(t.rgb, a);
}
