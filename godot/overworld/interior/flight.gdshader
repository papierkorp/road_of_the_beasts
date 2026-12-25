shader_type canvas_item;
// A flight of stairs up (`RoomStairs`): its steps go out into the dark of the opening toward the top.
#include "res://look/effects/pixels.gdshaderinc"

uniform vec4 dark : source_color = vec4(0.07, 0.07, 0.08, 1.0);
// Where it begins to grow dark and where it is gone, in shares of the picture from its top.
uniform float from = 0.62;
uniform float gone = 0.06;

void fragment() {
	vec4 c = texture(TEXTURE, pixel_uv(UV, TEXTURE_PIXEL_SIZE));
	COLOR = vec4(mix(dark.rgb, c.rgb, smoothstep(gone, from, UV.y)), c.a);
}
