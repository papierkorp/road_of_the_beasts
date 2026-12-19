shader_type canvas_item;
// The edge round a figure's picture, for the trial of the looks in the overworld: an ink line `inner_px` pixels of
// the picture wide, and a pale rim `outer_px` wide outside it. Either at 0 is not drawn.

uniform vec4 inner_color : source_color = vec4(0.08, 0.06, 0.05, 1.0);
uniform float inner_px = 0.0;
uniform vec4 outer_color : source_color = vec4(0.98, 0.96, 0.9, 1.0);
uniform float outer_px = 0.0;

float reach(sampler2D tex, vec2 uv, vec2 step) {
	float a = 0.0;
	for (int i = 0; i < 16; i++) {
		float t = float(i) * 6.2831853 / 16.0;
		vec2 d = vec2(cos(t), sin(t)) * step;
		a = max(a, texture(tex, uv + d).a);
		a = max(a, texture(tex, uv + d * 0.5).a);
	}
	return a;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float a1 = inner_px > 0.0 ? reach(TEXTURE, UV, TEXTURE_PIXEL_SIZE * inner_px) : 0.0;
	float a2 = outer_px > 0.0 ? reach(TEXTURE, UV, TEXTURE_PIXEL_SIZE * (inner_px + outer_px)) : 0.0;
	vec3 edge = mix(outer_color.rgb, inner_color.rgb, a1);
	float ea = max(a1, a2);
	COLOR = vec4(mix(edge, c.rgb, c.a), max(c.a, ea));
}
