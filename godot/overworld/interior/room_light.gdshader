shader_type canvas_item;
render_mode blend_mul;
// The one light of a room, laid over everything in it alike, floor, walls, things and figures, so that they belong
// together: a cool dusk, darker toward the corners, that turns warm and bright round each fire.

const int MOST = 4;
// The size of the room in squares, and its fires: x, y in squares from its corner, how far they reach, how strong now.
uniform vec2 size = vec2(8.0, 6.0);
uniform vec4 fires[MOST];
uniform int count = 0;
uniform vec4 dusk = vec4(0.76, 0.79, 0.86, 1.0);
uniform vec3 warm = vec3(1.0, 0.95, 0.87);
uniform float corners = 0.16;
// What belongs to the room, from (x, y) to (z, w): the room, its doorstep, its ways out; beside them lies no light.
uniform vec4 parts[8];
uniform int part_count = 0;

void fragment() {
	vec2 at = UV * size;
	float lit = 0.0;
	for (int i = 0; i < count; i++) {
		// The floor is seen at 60 degrees: a round light lies a little flat.
		float far = length((at - fires[i].xy) * vec2(1.0, 1.15)) / fires[i].z;
		lit = max(lit, fires[i].w * (1.0 - smoothstep(0.1, 1.0, far)));
	}
	vec2 side = abs(UV - 0.5) * 2.0;
	vec3 shade = dusk.rgb * (1.0 - corners * smoothstep(0.55, 1.0, max(side.x, side.y)));
	bool outside = true;
	for (int i = 0; i < part_count; i++) {
		if (at.x >= parts[i].x && at.y >= parts[i].y && at.x <= parts[i].z && at.y <= parts[i].w) {
			outside = false;
		}
	}
	COLOR = vec4(outside ? vec3(1.0) : mix(shade, warm, lit), 1.0);
}
