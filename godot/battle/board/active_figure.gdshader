shader_type canvas_item;
// A line of light round the figure whose turn it is: where the picture is clear but something of it is near.

uniform vec4 line : source_color = vec4(1.0, 0.80, 0.25, 1.0);
uniform float width = 6.0;      // in points of the picture
uniform float strength = 1.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float near = 0.0;
	for (int i = 0; i < 16; i++) {
		float a = 6.2831853 * float(i) / 16.0;
		vec2 d = vec2(cos(a), sin(a)) * TEXTURE_PIXEL_SIZE;
		near = max(near, max(texture(TEXTURE, UV + d * width).a, texture(TEXTURE, UV + d * width * 0.5).a));
	}
	near = smoothstep(0.3, 0.7, near) * strength;
	float a = c.a + near * (1.0 - c.a);
	COLOR = vec4(mix(line.rgb, c.rgb, c.a / max(a, 0.001)), a);
}
