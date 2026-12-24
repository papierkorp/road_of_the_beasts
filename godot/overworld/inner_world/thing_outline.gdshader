shader_type canvas_item;
// A dark line of the same weight on screen round every placed thing, whatever the size its picture was made at:
// the rim of the thing (its opaque part) is darkened by `width` screen pixels, so the line stays inside the picture.
// The pictures of the small things are shrunk far more than those of the large ones, and so their own painted
// outlines turn finer; this line makes them one family. Not for a picture drawn from a region (the fences).

#include "res://effects/rim.gdshaderinc"
#include "res://effects/pixels.gdshaderinc"

uniform float width = 1.2;
uniform float colour_kept = 1.0;
uniform vec4 dark : source_color = vec4(0.12, 0.08, 0.06, 1.0);
uniform float strength = 0.85;

void fragment() {
	vec4 c = texture(TEXTURE, pixel_uv(UV, TEXTURE_PIXEL_SIZE));
	c.rgb = muted(c.rgb, colour_kept);
	COLOR = rim_dark(TEXTURE, UV, fwidth(UV) * width, c, dark, strength);
}
