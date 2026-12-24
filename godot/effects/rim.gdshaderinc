// A dark line round the opaque part of a picture, the same width on screen whatever the size the picture was made at:
// the rim of the thing is darkened by `px` (a share of the picture, from fwidth(UV) times the width in screen pixels),
// so the line stays inside the picture. Shared by the shaders of this folder and by thing_outline.gdshader.
// `c` is the colour of the pixel at `uv` (already changed by the effect); `tex` is looked at for the rim.
vec4 rim_dark(sampler2D tex, vec2 uv, vec2 px, vec4 c, vec4 dark, float strength) {
	float a = 1.0;
	a = min(a, texture(tex, uv + vec2(px.x, 0.0)).a);
	a = min(a, texture(tex, uv - vec2(px.x, 0.0)).a);
	a = min(a, texture(tex, uv + vec2(0.0, px.y)).a);
	a = min(a, texture(tex, uv - vec2(0.0, px.y)).a);
	a = min(a, texture(tex, uv + px * 0.7).a);
	a = min(a, texture(tex, uv - px * 0.7).a);
	a = min(a, texture(tex, uv + vec2(px.x, -px.y) * 0.7).a);
	a = min(a, texture(tex, uv + vec2(-px.x, px.y) * 0.7).a);
	// beyond the edge of the picture counts as empty: the edge of the picture is the edge of the thing
	vec2 e = step(px, uv) * step(uv, vec2(1.0) - px);
	float rim = (1.0 - min(a, e.x * e.y)) * c.a;
	return vec4(mix(c.rgb, dark.rgb, rim * strength), c.a);
}
