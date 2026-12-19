shader_type canvas_item;
// The edge round a figure's picture, for the trial of the looks in the overworld: an ink line `inner_px` pixels of
// the picture wide, and a pale rim `outer_px` wide outside it. Either at 0 is not drawn.

uniform vec4 inner_color : source_color = vec4(0.08, 0.06, 0.05, 1.0);
uniform float inner_px = 0.0;
uniform vec4 outer_color : source_color = vec4(0.98, 0.96, 0.9, 1.0);
uniform float outer_px = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 s1 = TEXTURE_PIXEL_SIZE * inner_px;
	vec2 s2 = TEXTURE_PIXEL_SIZE * (inner_px + outer_px);
	float a1 = 0.0;
	float a2 = 0.0;
	for (int i = 0; i < 16; i++) {
		float t = float(i) * 6.2831853 / 16.0;
		vec2 d = vec2(cos(t), sin(t));
		if (inner_px > 0.0) {
			a1 = max(a1, max(texture(TEXTURE, UV + d * s1).a, texture(TEXTURE, UV + d * s1 * 0.5).a));
		}
		if (outer_px > 0.0) {
			a2 = max(a2, max(texture(TEXTURE, UV + d * s2).a, texture(TEXTURE, UV + d * s2 * 0.5).a));
		}
	}
	vec3 edge = mix(outer_color.rgb, inner_color.rgb, a1);
	COLOR = vec4(mix(edge, c.rgb, c.a), max(c.a, max(a1, a2)));
}
