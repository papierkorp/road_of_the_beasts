class_name InnerSky
extends RefCounted
## The sky of an array's zone: drifting motes, each zone its own kind (flames, rain, leaves, rocks, swords, gusts,
## lightning, dark wisps, clocks, clouds), made of small textures drawn here, so no pictures are needed.

const SIZE := 64
## The solid shapes: they get a darker rim, so they stand off a bright ground.
const OUTLINED := ["flame", "leaf", "rock", "sword"]
static var _textures := {}

## What each zone's sky is: `shape` of the mote, `per_square` the motes for each square of the area, `life` in
## seconds, `size` in squares (min, max), `speed` in squares a second, `dir` and `spread` of their start, `gravity`
## in squares a second squared, `sway` a sideways pull, `spin` in degrees a second, `peak` the strongest opacity,
## `glow` whether they add light, `grow` whether they swell (else they shrink), `tint` a colour to use instead of
## the zone's, `upright` whether a mote keeps its drawn direction instead of a random turn.
const KINDS := {
	"fire": {shape = "flame", per_square = 1.0, life = 2.2, size = Vector2(0.36, 0.62), speed = 0.5, dir = Vector2(0, -1), spread = 14.0,
		gravity = Vector2(0, -0.2), peak = 1.0, shrink = true, upright = true, tint = Color(1.0, 0.55, 0.12)},
	"water": {shape = "drop", per_square = 1.3, life = 0.8, size = Vector2(0.4, 0.6), speed = 2.4, dir = Vector2(0, 1), spread = 0.0,
		peak = 0.95, upright = true, tint = Color(0.45, 0.72, 1.0)},
	"wood": {shape = "leaf", per_square = 0.9, life = 5.0, size = Vector2(0.32, 0.48), speed = 0.1, dir = Vector2(0, 1), spread = 60.0,
		gravity = Vector2(0, 0.08), spin = 50.0, sway = 0.45, peak = 1.0, tint = Color(0.3, 0.72, 0.2)},
	"earth": {shape = "rock", per_square = 0.5, life = 6.0, size = Vector2(0.2, 0.42), speed = 0.16, dir = Vector2(0, -1), spread = 4.0,
		spin = 18.0, peak = 1.0, tint = Color(0.62, 0.45, 0.28)},
	"metal": {shape = "sword", per_square = 0.35, life = 3.0, size = Vector2(0.65, 0.95), speed = 0.22, dir = Vector2(0, -1), spread = 0.0,
		peak = 1.0, upright = true, tint = Color(0.92, 0.95, 1.0)},
	"wind": {shape = "gust", per_square = 0.3, life = 1.3, size = Vector2(0.8, 1.3), speed = 2.8, dir = Vector2(1, 0), spread = 0.0,
		peak = 0.95, upright = true, tint = Color(0.9, 1.0, 0.97)},
	"thunder": {shape = "bolt", per_square = 0.22, life = 0.45, size = Vector2(0.5, 0.95), speed = 0.0, glow = true, peak = 1.0,
		flicker = true, tint = Color(0.85, 0.7, 1.0)},
	"shadow": {shape = "wisp", per_square = 0.55, life = 4.0, size = Vector2(0.75, 1.15), speed = 0.22, dir = Vector2(0, -1), spread = 10.0,
		sway = 0.3, peak = 0.9, grow = true, upright = true, tint = Color(0.14, 0.04, 0.24)},
	"time": {shape = "clock", per_square = 0.18, life = 6.0, size = Vector2(0.55, 0.85), speed = 0.0, spin = 90.0, peak = 0.95,
		tint = Color(1.0, 0.86, 0.3)},
	"seclusion": {shape = "cloud", per_square = 0.14, life = 10.0, size = Vector2(1.2, 1.8), speed = 0.1, dir = Vector2(1, 0), spread = 0.0,
		peak = 0.75, upright = true, tint = Color(1.0, 0.9, 0.95)},
}


## The sky of `zone` over the area `r`, cut off at its edge, its squares `t` pixels wide, in the zone's colour `color`.
static func make(zone: String, color: Color, r: Rect2i, t: float) -> Control:
	var k: Dictionary = KINDS.get(zone, KINDS["earth"])
	var area := float(r.size.x * r.size.y)
	var p := CPUParticles2D.new()
	var tint: Color = k.get("tint", color.lightened(0.35))
	var peak: float = k.peak
	p.position = Vector2(r.size) * t / 2.0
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
	var turned := 0.0 if k.get("upright", false) else 360.0
	p.angle_min = -turned / 2.0
	p.angle_max = turned / 2.0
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
	# Nothing of the sky shows outside its array.
	var frame := Control.new()
	frame.position = Vector2(r.position) * t
	frame.size = Vector2(r.size) * t
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.z_index = 3
	frame.add_child(p)
	return frame


static func _texture(shape: String) -> Texture2D:
	if not _textures.has(shape):
		var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
		for y in SIZE:
			for x in SIZE:
				var u := (x + 0.5) / SIZE * 2.0 - 1.0
				var v := (y + 0.5) / SIZE * 2.0 - 1.0
				var a := clampf(_alpha(shape, u, v), 0.0, 1.0)
				var shade := 1.0
				if shape in OUTLINED:
					var step := 5.0 / SIZE
					var around := minf(minf(_alpha(shape, u - step, v), _alpha(shape, u + step, v)),
							minf(_alpha(shape, u, v - step), _alpha(shape, u, v + step)))
					shade = lerpf(0.4, 1.0, clampf(around, 0.0, 1.0))
				img.set_pixel(x, y, Color(shade, shade, shade, a))
		_textures[shape] = ImageTexture.create_from_image(img)
	return _textures[shape]


## The opacity of a mote's shape at (u, v), both from -1 to 1.
static func _alpha(shape: String, u: float, v: float) -> float:
	var r := sqrt(u * u + v * v)
	match shape:
		"flame":
			# Round below, a bent tip above.
			var h := (v + 1.0) / 2.0
			var half := 0.55 * sin(PI * pow(h, 1.5)) if h < 0.999 else 0.0
			var bend := 0.25 * pow(1.0 - h, 2.0) * sin(h * 7.0)
			return smoothstep(half, half - 0.12, absf(u - bend))
		"drop":
			var h := (v + 1.0) / 2.0
			var half := 0.2 * sqrt(maxf(0.0, 1.0 - pow((h - 0.8) / 0.2, 2.0))) if h > 0.8 else 0.2 * h / 0.8
			return smoothstep(half, half - 0.08, absf(u)) * (0.35 + 0.65 * h)
		"leaf":
			var half := 0.42 * (1.0 - u * u) * (1.0 if u < 0.0 else 0.85)
			var body := smoothstep(half, half - 0.06, absf(v))
			var rib := 1.0 - 0.35 * smoothstep(0.05, 0.0, absf(v))
			return body * rib * smoothstep(1.0, 0.92, absf(u))
		"rock":
			return _polygon_alpha(Vector2(u, v), [Vector2(-0.9, 0.1), Vector2(-0.45, -0.7), Vector2(0.35, -0.8),
				Vector2(0.95, -0.1), Vector2(0.55, 0.7), Vector2(-0.35, 0.8)])
		"sword":
			# Point up: blade, guard, grip.
			return _polygon_alpha(Vector2(u, v), [Vector2(0.0, -1.0), Vector2(0.11, -0.72), Vector2(0.11, 0.42),
				Vector2(0.34, 0.42), Vector2(0.34, 0.56), Vector2(0.07, 0.56), Vector2(0.07, 0.98), Vector2(-0.07, 0.98),
				Vector2(-0.07, 0.56), Vector2(-0.34, 0.56), Vector2(-0.34, 0.42), Vector2(-0.11, 0.42), Vector2(-0.11, -0.72)])
		"gust":
			# A long streak that curls up at its front.
			var curl := Vector2(0.62, -0.2)
			var p := Vector2(u, v)
			var d := _segment_distance(p, Vector2(-0.95, 0.05), Vector2(0.62, 0.05))
			var around := p - curl
			if not (around.x < 0.0 and around.y > 0.0):
				d = minf(d, absf(around.length() - 0.25))
			return smoothstep(0.075, 0.02, d) * clampf((u + 1.0) / 0.9, 0.0, 1.0)
		"bolt":
			var pts := [Vector2(0.2, -1.0), Vector2(-0.15, -0.45), Vector2(0.18, -0.1), Vector2(-0.22, 0.4), Vector2(0.05, 1.0)]
			var d := 9.0
			for i in pts.size() - 1:
				d = minf(d, _segment_distance(Vector2(u, v), pts[i], pts[i + 1]))
			return maxf(smoothstep(0.1, 0.0, d), 0.35 * smoothstep(0.35, 0.0, d))
		"wisp":
			# A dark head with a waving tail below.
			var head := smoothstep(0.42, 0.18, Vector2(u, v + 0.35).length())
			var h := clampf((v + 0.35) / 1.3, 0.0, 1.0)
			var tail := smoothstep(0.34 * (1.0 - h), 0.1 * (1.0 - h), absf(u - 0.28 * sin(h * 6.0))) if v > -0.35 and h < 0.95 else 0.0
			return maxf(head, tail * (1.0 - h * 0.5))
		"clock":
			var rim := smoothstep(0.09, 0.04, absf(r - 0.86))
			var long_hand := smoothstep(0.08, 0.04, _segment_distance(Vector2(u, v), Vector2.ZERO, Vector2(0.0, -0.66)))
			var short_hand := smoothstep(0.1, 0.05, _segment_distance(Vector2(u, v), Vector2.ZERO, Vector2(0.42, 0.0)))
			return maxf(rim, maxf(long_hand, short_hand))
		"cloud":
			var best := 0.0
			for c: Vector3 in [Vector3(-0.5, 0.12, 0.34), Vector3(-0.12, -0.1, 0.46), Vector3(0.34, 0.02, 0.4), Vector3(0.66, 0.18, 0.24)]:
				best = maxf(best, smoothstep(c.z, c.z - 0.1, Vector2(u - c.x, v - c.y).length()))
			return best * smoothstep(0.42, 0.3, v)
	return 0.0


## Full inside the polygon `pts`, with a soft edge of one pixel or two.
static func _polygon_alpha(p: Vector2, pts: Array) -> float:
	var d := 9.0
	for i in pts.size():
		d = minf(d, _segment_distance(p, pts[i], pts[(i + 1) % pts.size()]))
	var inside := Geometry2D.is_point_in_polygon(p, PackedVector2Array(pts))
	return clampf(0.5 + (d if inside else -d) * SIZE / 4.0, 0.0, 1.0)


static func _segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)
