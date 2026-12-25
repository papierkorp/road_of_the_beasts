// Pixels of any size on the screen: where to read a small picture so that each of its pixels is flat inside and blended
// over one pixel of the screen where two meet. `texel` is TEXTURE_PIXEL_SIZE; the picture is read with a linear filter.
vec2 pixel_uv(vec2 uv, vec2 texel) {
	vec2 p = uv / texel;
	vec2 seam = floor(p + 0.5);
	return (seam + clamp((p - seam) / max(fwidth(p), vec2(0.0001)), -0.5, 0.5)) * texel;
}

// `c` with the share `kept` of its colour.
vec3 muted(vec3 c, float kept) {
	return mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, kept);
}
