shader_type canvas_item;
// A dark line of the same weight on screen round every placed thing, whatever the size its picture was made at:
// the rim of the thing (its opaque part) is darkened by `width` screen pixels, so the line stays inside the picture.
// The pictures of the small things are shrunk far more than those of the large ones, and so their own painted
// outlines turn finer; this line makes them one family. Not for a picture drawn from a region (the fences).

uniform float width = 1.2;
uniform vec4 dark : source_color = vec4(0.12, 0.08, 0.06, 1.0);
uniform float strength = 0.85;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = fwidth(UV) * width;
	float a = 1.0;
	a = min(a, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
	a = min(a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
	a = min(a, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	a = min(a, texture(TEXTURE, UV - vec2(0.0, px.y)).a);
	a = min(a, texture(TEXTURE, UV + px * 0.7).a);
	a = min(a, texture(TEXTURE, UV - px * 0.7).a);
	a = min(a, texture(TEXTURE, UV + vec2(px.x, -px.y) * 0.7).a);
	a = min(a, texture(TEXTURE, UV + vec2(-px.x, px.y) * 0.7).a);
	// beyond the edge of the picture counts as empty: the edge of the picture is the edge of the thing
	vec2 e = step(px, UV) * step(UV, vec2(1.0) - px);
	float rim = (1.0 - min(a, e.x * e.y)) * c.a;
	COLOR = vec4(mix(c.rgb, dark.rgb, rim * strength), c.a);
}
