shader_type canvas_item;
// Turns the picture of a figure to stone: its light and shadow in one grey, the grain of rough stone in it. A Statue on the
// board is drawn with it, so that nobody takes it for a Copy.

uniform vec3 deep : source_color = vec3(0.17, 0.18, 0.19);
uniform vec3 high : source_color = vec3(0.80, 0.80, 0.77);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float light = dot(c.rgb, vec3(0.299, 0.587, 0.114)) / max(c.a, 0.001);
	vec2 cell = floor(UV / TEXTURE_PIXEL_SIZE / 5.0);
	float grain = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453) * 0.12 - 0.06;
	COLOR = vec4(mix(deep, high, clamp(0.12 + light * 0.95 + grain, 0.0, 1.0)), c.a);
}
