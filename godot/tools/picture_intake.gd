extends SceneTree
## Brings a generated picture of one thing on a plain coloured background into the game (docs/concept_art/pixel_style.md,
## The Way of a Picture into the Game): cuts the background out, also between branches, takes its colour off the rim, and
## crops the thing, so that its foot is the lower edge. A ground and a wall are taken as they are. Then it holds the picture
## to `PictureRules`: WARN marks what is off, and such a picture does not stay in the game (the test fails on it). The
## folder and the name of the picture to write say what it is.
##
## godot --headless --path godot -s tools/picture_intake.gd -- <sent picture> <picture to write> [lift]
## `lift` brings a picture that is too dark up to the brightness a thing needs, its light and dark kept in order.

## How much of the background's colour a pixel holds (0 none, 1 as much as the background): above `OUT` it is background,
## above `RIM` and beside the background it is a mix of both.
const OUT := 0.72
const RIM := 0.25
## How far a pixel may lie from the background in brightness and still be it.
const NEAR := 0.22
## How far a colour may stray from the hue of the background, as a share of the background's colour, and still be it: red
## lacquer holds much of magenta's colour and is none.
const HUE_STRAY := 0.2
## The same for the mix along the rim, which holds some of the thing.
const RIM_STRAY := 0.45
## A shadow on the background: its hue, darker, at least so much of its colour, and joined to the background.
const SHADE := 0.4
const SHADE_STRAY := 0.16
## A patch of background shut in by the thing (between branches, in a railing) is it only when its mean colour lies this near.
const SHUT_IN_NEAR := 0.17
## Pixels round the background in which a mix is looked for.
const REACH := 3
## Patches smaller than this many pixels are remains, not the thing.
const CRUMB := 60


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("usage: -- <sent picture> <picture to write> [lift]")
		quit(1)
		return
	var img := Image.load_from_file(args[0])
	if img == null:
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var name := args[1].get_file().get_basename()
	if PictureRules.is_ground(name) or PictureRules.is_wall(name):
		_finish(img, args[1])
		return
	var w := img.get_width()
	var h := img.get_height()
	var back := _background(img)
	var key := _chroma(back)
	var share := PackedFloat32Array()
	var stray := PackedFloat32Array()
	var clear := PackedByteArray()
	share.resize(w * h)
	stray.resize(w * h)
	clear.resize(w * h)
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			var s := _chroma(c).dot(key) / key.length_squared()
			share[y * w + x] = s
			stray[y * w + x] = (_chroma(c) - key * s).length() / key.length()
			clear[y * w + x] = 1 if s > OUT and stray[y * w + x] < HUE_STRAY and absf(c.get_luminance() - back.get_luminance()) < NEAR else 0
	_clear_shade(clear, share, stray, w, h)
	_keep_shut_in(img, back, clear, w, h)
	_drop_crumbs(clear, w, h)
	var rim := 0
	var left := 0
	for y in h:
		for x in w:
			var i := y * w + x
			if clear[i] == 1:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			if share[i] <= RIM or stray[i] > RIM_STRAY or not _beside(clear, w, h, x, y):
				if share[i] > OUT and stray[i] < HUE_STRAY:
					left += 1
				continue
			var a := clampf(1.0 - share[i], 0.0, 1.0)
			var c := img.get_pixel(x, y)
			rim += 1
			if a < 0.4:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			img.set_pixel(x, y, Color(clampf((c.r - back.r * (1.0 - a)) / a, 0, 1), clampf((c.g - back.g * (1.0 - a)) / a, 0, 1),
					clampf((c.b - back.b * (1.0 - a)) / a, 0, 1), 1.0))
	var box := img.get_used_rect()
	if box.size.x < 8 or box.size.x > w - 2 or box.size.y > h - 2:
		print("WARN the background is not plain or the thing touches the edge: ", box)
	img = img.get_region(box)
	print("rim mended %d, remains of the background %d" % [rim, left])
	if left > 200:
		print("WARN much of the background's colour is left in the thing")
	_finish(img, args[1])


## Writes the picture and says how it stands to the rules.
func _finish(img: Image, path: String) -> void:
	if OS.get_cmdline_user_args().has("lift"):
		_lift(img)
	img.save_png(path)
	var seen := PictureRules.look_at(img, path)
	print("%s %s: %s  %s" % ["ok  " if seen.why.is_empty() else "WARN", seen.file, seen.line, ", ".join(seen.why)])
	quit()


## Lifts the dark parts, step by step, until the thing is as bright as the rules ask and not too much of it is black.
## The dull parts take the hue of the thing's lit side, as the cast of a deep shadow would show once it is lifted.
func _lift(img: Image) -> void:
	var lit := Vector3.ZERO
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0 and c.v > 0.3 and c.s < 0.5:
				lit += Vector3(c.r, c.g, c.b)
	lit /= maxf(0.001, maxf(lit.x, maxf(lit.y, lit.z)))
	var ground := PictureRules.is_ground(OS.get_cmdline_user_args()[1].get_file().get_basename())
	var least := PictureRules.GROUND_BRIGHT.x if ground else PictureRules.THING_BRIGHT.x
	for step in 12:
		var m := PictureRules.measure(img)
		if m.bright >= least + 0.01 and m.black <= PictureRules.BLACK_MOST:
			print("lifted in %d steps" % step)
			return
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a == 0.0 or c.v == 0.0:
					continue
				var part := Vector3(c.r, c.g, c.b) / c.v
				if c.s < 0.5 and not ground:
					part = part.lerp(lit, 0.25)
				part *= pow(c.v, 0.92)
				img.set_pixel(x, y, Color(part.x, part.y, part.z, c.a))


## The colour of the background: the middle one of the pixels along the four edges.
func _background(img: Image) -> Color:
	var parts: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
	for k in range(0, img.get_width(), 3):
		for at: Vector2i in [Vector2i(k, 2), Vector2i(k, img.get_height() - 3)]:
			var c := img.get_pixelv(at)
			for p in 3:
				parts[p].append(c[p])
	for p in 3:
		parts[p].sort()
	var mid := parts[0].size() / 2
	return Color(parts[0][mid], parts[1][mid], parts[2][mid])


## A colour without its grey.
func _chroma(c: Color) -> Vector3:
	var grey := (c.r + c.g + c.b) / 3.0
	return Vector3(c.r - grey, c.g - grey, c.b - grey)


func _beside(clear: PackedByteArray, w: int, h: int, x: int, y: int) -> bool:
	for dy in range(-REACH, REACH + 1):
		for dx in range(-REACH, REACH + 1):
			var at := Vector2i(x + dx, y + dy)
			if at.x >= 0 and at.y >= 0 and at.x < w and at.y < h and clear[at.y * w + at.x] == 1:
				return true
	return false


## Makes shadows that lie on the background, joined to it, background too.
func _clear_shade(clear: PackedByteArray, share: PackedFloat32Array, stray: PackedFloat32Array, w: int, h: int) -> void:
	var open := PackedInt32Array()
	for i in w * h:
		if clear[i] == 1:
			open.append(i)
	var k := 0
	while k < open.size():
		var i := open[k]
		k += 1
		for n: int in [i - 1 if i % w > 0 else -1, i + 1 if i % w < w - 1 else -1, i - w, i + w]:
			if n >= 0 and n < w * h and clear[n] == 0 and share[n] > SHADE and stray[n] < SHADE_STRAY:
				clear[n] = 1
				open.append(n)


## Gives back to the thing the patches shut in by it whose mean colour is not the background's: a lantern, a red post.
func _keep_shut_in(img: Image, back: Color, clear: PackedByteArray, w: int, h: int) -> void:
	var seen := PackedByteArray()
	seen.resize(w * h)
	for start in w * h:
		if clear[start] == 0 or seen[start] == 1:
			continue
		var patch := PackedInt32Array([start])
		seen[start] = 1
		var open := false
		var sum := Vector3.ZERO
		var k := 0
		while k < patch.size():
			var i := patch[k]
			k += 1
			var x := i % w
			var y := i / w
			open = open or x == 0 or y == 0 or x == w - 1 or y == h - 1
			var c := img.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b)
			for n: int in [i - 1 if x > 0 else -1, i + 1 if x < w - 1 else -1, i - w, i + w]:
				if n >= 0 and n < w * h and clear[n] == 1 and seen[n] == 0:
					seen[n] = 1
					patch.append(n)
		if not open and (sum / patch.size()).distance_to(Vector3(back.r, back.g, back.b)) > SHUT_IN_NEAR:
			for i in patch:
				clear[i] = 0


## Makes patches of the thing smaller than `CRUMB` background.
func _drop_crumbs(clear: PackedByteArray, w: int, h: int) -> void:
	var seen := PackedByteArray()
	seen.resize(w * h)
	for start in w * h:
		if clear[start] == 1 or seen[start] == 1:
			continue
		var patch := PackedInt32Array([start])
		seen[start] = 1
		var k := 0
		while k < patch.size():
			var i := patch[k]
			k += 1
			for n: int in [i - 1 if i % w > 0 else -1, i + 1 if i % w < w - 1 else -1, i - w, i + w]:
				if n >= 0 and n < w * h and clear[n] == 0 and seen[n] == 0:
					seen[n] = 1
					patch.append(n)
		if patch.size() < CRUMB:
			for i in patch:
				clear[i] = 1
