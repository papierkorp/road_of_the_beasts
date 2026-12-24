shader_type canvas_item;
// The picture of a figure as pixel art: hard edges, and if asked for fewer steps of each colour.

uniform float steps = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	c.a = step(0.5, c.a);
	if (steps > 0.0) {
		c.rgb = floor(c.rgb * steps + 0.5) / steps;
	}
	COLOR = c;
}
