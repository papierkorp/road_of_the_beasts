class_name InnerSky
extends RefCounted
## The sky of an array's zone: drifting motes, each zone its own kind (embers, mist, pollen, dust, glints, leaves,
## flickers, fireflies, a shimmer, petals), made of small textures drawn here, so no pictures are needed.

const SIZE := 64
static var _textures := {}

## What each zone's sky is: `shape` of the mote, `per_square` the motes for each square of the area, `life` in
## seconds, `size` in squares (min, max), `speed` in squares a second, `dir` and `spread` of their start, `gravity`
## in squares a second squared, `sway` a sideways pull, `spin` in degrees a second, `peak` the strongest opacity,
## `glow` whether they add light, `grow` whether they swell (else they shrink), `tint` a colour to use instead of
## the zone's, `ramp` the opacity over a life.
const KINDS := {
	"fire": {shape = "dot", per_square = 1.4, life = 3.0, size = Vector2(0.07, 0.14), speed = 0.3, dir = Vector2(0, -1), spread = 35.0,
		gravity = Vector2(0, -0.25), glow = true, peak = 1.0, shrink = true},
	"water": {shape = "mist", per_square = 0.35, life = 9.0, size = Vector2(0.9, 1.6), speed = 0.06, dir = Vector2(1, 0), spread = 180.0,
		peak = 0.28},
	"wood": {shape = "dot", per_square = 1.0, life = 6.0, size = Vector2(0.05, 0.09), speed = 0.12, dir = Vector2(0, -1), spread = 180.0,
		sway = 0.25, peak = 0.9, tint = Color(0.85, 0.95, 0.35)},
	"earth": {shape = "dot", per_square = 1.2, life = 7.0, size = Vector2(0.04, 0.08), speed = 0.07, dir = Vector2(1, 0), spread = 180.0,
		gravity = Vector2(0.05, 0.03), peak = 0.75, tint = Color(0.82, 0.68, 0.45)},
	"metal": {shape = "star", per_square = 0.5, life = 1.4, size = Vector2(0.18, 0.34), speed = 0.0, spin = 40.0, glow = true, peak = 1.0,
		pulse = true, tint = Color(0.9, 0.95, 1.0)},
	"wind": {shape = "leaf", per_square = 0.45, life = 3.2, size = Vector2(0.14, 0.22), speed = 1.2, dir = Vector2(1, 0.12), spread = 8.0,
		spin = 220.0, peak = 1.0, sway = 0.8},
	"thunder": {shape = "bolt", per_square = 0.22, life = 0.45, size = Vector2(0.5, 0.95), speed = 0.0, glow = true, peak = 1.0,
		flicker = true, tint = Color(0.85, 0.7, 1.0)},
	"shadow": {shape = "dot", per_square = 0.5, life = 5.0, size = Vector2(0.1, 0.17), speed = 0.18, dir = Vector2(0, -1), spread = 180.0,
		glow = true, peak = 1.0, sway = 0.5, flicker = true, tint = Color(0.85, 1.0, 0.45)},
	"time": {shape = "ring", per_square = 0.3, life = 3.5, size = Vector2(0.35, 0.65), speed = 0.0, glow = true, peak = 0.8, grow = true},
	"seclusion": {shape = "petal", per_square = 0.5, life = 6.0, size = Vector2(0.11, 0.17), speed = 0.05, dir = Vector2(0, 1), spread = 40.0,
		gravity = Vector2(0.03, 0.22), spin = 70.0, sway = 0.5, peak = 1.0},
}


## The sky of `zone` over the area `r`, its squares `t` pixels wide, in the zone's colour `color`.
static func make(zone: String, color: Color, r: Rect2i, t: float) -> CPUParticles2D:
	var k: Dictionary = KINDS.get(zone, KINDS["earth"])
	var area := float(r.size.x * r.size.y)
	var p := CPUParticles2D.new()
	var tint: Color = k.get("tint", color.lightened(0.35))
	var peak: float = k.peak
	p.position = (Vector2(r.position) + Vector2(r.size) / 2.0) * t
	p.z_index = 3
	p.local_coords = true
	p.texture = _texture(k.shape)
	p.amount = maxi(6, int(area * k.per_square))
	p.lifetime = k.life
	p.preprocess = k.life
	p.randomness = 0.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(r.size) * t / 2.0
	p.direction = k.get("dir", Vector2.RIGHT)
	p.spread = k.get("spread", 180.0)
	p.initial_velocity_min = k.speed * t * 0.5
	p.initial_velocity_max = k.speed * t
	p.gravity = k.get("gravity", Vector2.ZERO) * t
	p.tangential_accel_min = -k.get("sway", 0.0) * t
	p.tangential_accel_max = k.get("sway", 0.0) * t
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.angular_velocity_min = -k.get("spin", 0.0)
	p.angular_velocity_max = k.get("spin", 0.0)
	p.scale_amount_min = k.size.x * t / SIZE
	p.scale_amount_max = k.size.y * t / SIZE
	var curve := Curve.new()
	if k.get("grow", false):
		curve.add_point(Vector2(0.0, 0.3))
		curve.add_point(Vector2(1.0, 1.0))
	elif k.get("pulse", false):
		curve.add_point(Vector2(0.0, 0.0))
		curve.add_point(Vector2(0.5, 1.0))
		curve.add_point(Vector2(1.0, 0.0))
	elif k.get("shrink", false):
		curve.add_point(Vector2(0.0, 1.0))
		curve.add_point(Vector2(1.0, 0.2))
	else:
		curve.add_point(Vector2(0.0, 1.0))
		curve.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = curve
	var fade := Gradient.new()
	if k.get("flicker", false):
		fade.offsets = PackedFloat32Array([0.0, 0.15, 0.3, 0.5, 0.7, 0.85, 1.0])
		fade.colors = PackedColorArray([Color(tint, 0.0), Color(tint, peak), Color(tint, peak * 0.15), Color(tint, peak),
			Color(tint, peak * 0.2), Color(tint, peak * 0.9), Color(tint, 0.0)])
	else:
		fade.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
		fade.colors = PackedColorArray([Color(tint, 0.0), Color(tint, peak), Color(tint, peak), Color(tint, 0.0)])
	p.color_ramp = fade
	if k.get("glow", false):
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		p.material = m
	return p


static func _texture(shape: String) -> Texture2D:
	if not _textures.has(shape):
		var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
		for y in SIZE:
			for x in SIZE:
				var u := (x + 0.5) / SIZE * 2.0 - 1.0
				var v := (y + 0.5) / SIZE * 2.0 - 1.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(_alpha(shape, u, v), 0.0, 1.0)))
		_textures[shape] = ImageTexture.create_from_image(img)
	return _textures[shape]


## The opacity of a mote's shape at (u, v), both from -1 to 1.
static func _alpha(shape: String, u: float, v: float) -> float:
	var r := sqrt(u * u + v * v)
	match shape:
		"dot":
			return pow(clampf(1.0 - r, 0.0, 1.0), 1.6) * 1.4
		"mist":
			return pow(clampf(1.0 - r, 0.0, 1.0), 1.2)
		"star":
			var arm := maxf(exp(-absf(u) * 14.0) * (1.0 - absf(v)), exp(-absf(v) * 14.0) * (1.0 - absf(u)))
			return maxf(arm, pow(clampf(1.0 - r * 2.2, 0.0, 1.0), 1.5))
		"leaf":
			var half := 0.42 * (1.0 - u * u) * (1.0 if u < 0.0 else 0.85)
			var body := smoothstep(half, half - 0.06, absf(v))
			var rib := 1.0 - 0.35 * smoothstep(0.05, 0.0, absf(v))
			return body * rib * smoothstep(1.0, 0.92, absf(u))
		"petal":
			var half := 0.5 * pow(sin(PI * (u + 1.0) / 2.0), 0.7) * (1.0 - 0.3 * u)
			return smoothstep(half, half - 0.08, absf(v)) * (1.0 if absf(u) < 0.98 else 0.0)
		"bolt":
			var pts := [Vector2(0.2, -1.0), Vector2(-0.15, -0.45), Vector2(0.18, -0.1), Vector2(-0.22, 0.4), Vector2(0.05, 1.0)]
			var d := 9.0
			for i in pts.size() - 1:
				d = minf(d, _segment_distance(Vector2(u, v), pts[i], pts[i + 1]))
			return maxf(smoothstep(0.1, 0.0, d), 0.35 * smoothstep(0.35, 0.0, d))
		"ring":
			var q := (r - 0.8) / 0.1
			return exp(-q * q) * smoothstep(1.0, 0.9, r)
	return 0.0


static func _segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)
