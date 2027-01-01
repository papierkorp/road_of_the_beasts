class_name PictureRules
extends RefCounted
## The rules of the pictures of the world (map, house, inner world) and of the prompts they are made from
## (docs/concept_art/pixel_style.md; docs/concept_art/overworld.md, Ground Rules 2, 8, 14 and Sizes), as one place for the
## tools `tools/picture_check.gd` and `tools/picture_intake.gd` and the test `tests/content/test_picture_rules.gd`.
## Changes nothing.
##
## `pictures()` gives for each picture of the `FOLDERS` {file, line (the measures), why (the reasons it is not as the
## rules ask; empty when it is)}; a thing by `thing_faults`, a ground by `ground_faults`.
## `prompts()` gives for each prompt of the overworld and the inner world {file, title, missing}: the sentences
## that make the pictures one family and are not in it, and any gap left to fill in.
## The view (60°) cannot be measured: it is judged by eye in the game.

const MAP := "res://overworld/map/pictures/"
const HOUSE := "res://overworld/interior/pictures/"
const INNER := "res://overworld/inner_world/pictures/"
const FOLDERS := [MAP, HOUSE, INNER]
## Pictures of the folders that are no picture of the world.
const NOT_LOOKED_AT := ["editor_tiles"]
const PROMPT_FILES := ["overworld/meadow/outside.md", "overworld/meadow/interior.md", "inner_world/grounds.md",
		"overworld/rooms/previews.md", "overworld/rooms/smithy.md", "overworld/rooms/alchemy.md", "overworld/rooms/reception.md",
		"overworld/rooms/trade.md", "overworld/rooms/training.md",
		"overworld/meadow/buildings/outside.md", "overworld/meadow/buildings/stalls.md", "overworld/meadow/buildings/signs.md",
		"overworld/mountain/outside.md", "overworld/mountain/interior.md", "overworld/desert/outside.md", "overworld/desert/interior.md",
		"overworld/snow/outside.md", "overworld/snow/interior.md",
		"inner_world/landmarks.md", "inner_world/arrays.md", "inner_world/buildings.md", "inner_world/deco.md"]
## The sentences every prompt holds, then those of a thing that stands, of one that lies flat, of a ground, of a wall and of a whole room.
const REQUIRED := ["pixel art, fine pixels", "mid-value like an overcast day", "no characters", "no text"]
const STANDS := ["orthographic high-angle view, fixed camera 60 degrees above the horizon looking north",
	"centered with space around it", "soft daylight from the upper left", "on a plain flat uniform light",
	"no ground, no shadow on the ground, no scenery", "no black areas", "angular shapes, no thick outlines"]
const LIES := ["seen from straight above, flat", "centered with space around it", "on a plain flat uniform light", "no shadow"]
## What hangs flat on a wall of the map (a board, a banner).
const HANGS := ["seen exactly from the front like a flat elevation drawing", "centered with space around it", "on a plain flat uniform light",
	"no wall, no ground, no shadow, no scenery", "no black areas", "angular shapes, no thick outlines"]
const GROUND := ["pixel art, fine pixels", "mid-value like an overcast day", "low contrast",
	"seen from straight above, flat evenly lit", "no objects, no horizon", "fills the whole image edge to edge"]
const WALL := ["seen exactly from the front, flat, no perspective", "fills the whole image edge to edge", "no floor, no furniture"]
const ROOM := ["orthographic high-angle view, fixed camera 60 degrees above the horizon looking north", "soft daylight from the upper left",
	"no black areas", "angular shapes, no thick outlines"]
## What a prompt never holds: a gap to fill in, or a picture to hand over with it.
const GAPS := ["THING", "SENTENCE", "reference picture", "<", "[", "{"]
## A margin (share of the picture's width or height) above which the thing is not filling its picture.
const MARGIN_MOST := 0.06
## The fewest pixels a square is made of: a picture below it is soft. Above, the game brings every picture to pixels of
## one size (`Pixels`).
const DENSITY_LEAST := 180.0
## The same for a large building (`LARGE` squares wide or high, or more; the pieces of a city wall, cut from its gate), which no generated picture holds at that size: as many as
## the game shows of a square at 1920 × 1080 (`Pixels.BLOCK`).
const DENSITY_LEAST_LARGE := 85.0
const LARGE := 5.0
## The light comes from the upper left: a difference of left to right or top to bottom (of 100) below this is against it.
const LIGHT_AGAINST := -6.0
## The ranges of a thing, round those of the things of the map the user likes: brightness, colour (saturation), and the
## share of nearly black (below `BLACK`).
const THING_BRIGHT := Vector2(0.26, 0.62)
const THING_COLOUR := Vector2(0.04, 0.42)
const BLACK := 0.12
const BLACK_MOST := 0.2
## The ranges of a ground: brightness, colour, and how far its brightness may stray (a calm ground lets figures stand out).
const GROUND_BRIGHT := Vector2(0.3, 0.68)
const GROUND_COLOUR := Vector2(0.04, 0.42)
const GROUND_STRAY := 0.09
## How much harder the step over the edge to the next copy may be than a step inside the picture.
const SEAM_MOST := 1.6
const SEAM_STEP := 8


# ---------------------------------------------------------------- pictures

static func pictures() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for folder: String in FOLDERS:
		if not DirAccess.dir_exists_absolute(folder):
			continue
		var names := DirAccess.get_files_at(folder)
		names.sort()
		for f in names:
			if not f.ends_with(".png") or NOT_LOOKED_AT.has(f.get_basename()):
				continue
			var img := (ResourceLoader.load(folder + f, "", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D).get_image()   # as on the disk: the map brings those in use to its own size
			out.append(look_at(img, folder + f))
	return out


## The measures and faults of `img`, meant for the file `path` (its folder and name say what it is).
static func look_at(img: Image, path: String) -> Dictionary:
	var name := path.get_file().get_basename()
	if img.is_compressed():
		img.decompress()
	img.clear_mipmaps()
	img.convert(Image.FORMAT_RGBA8)
	var out := {file = name, line = "", why = PackedStringArray()}
	if is_ground(name):
		_look_at_ground(img, out)
	elif is_wall(name):
		_judge_colours(measure(img), out)
	else:
		_look_at_thing(img, wide_of(path), out)
	return out


## The wall of a room (`<room>_wall`, `_wall_2`): a flat piece edge to edge, held to the ranges of the colours alone. The
## wall of a compound, a city or a terrace stands on the map: a thing.
static func is_wall(name: String) -> bool:
	return name.contains("_wall") and not name.begins_with("compound_") and not name.begins_with("city_") and not name.begins_with("terrace_")


static func is_ground(name: String) -> bool:
	return name == "ledge" or name.begins_with("ground_") or name.begins_with("inner_") or name.contains("_floor")


static func _look_at_thing(img: Image, wide: float, out: Dictionary) -> void:
	var m := measure(img)
	if m.box.size.x <= 0:
		out.why.append("empty")
		return
	var size := Vector2(img.get_size())
	var box := Rect2(m.box)
	var margin := maxf(maxf(box.position.x, size.x - box.end.x) / size.x, maxf(box.position.y, size.y - box.end.y) / size.y)
	if margin > MARGIN_MOST:
		out.why.append("margin %.0f%%" % (margin * 100.0))
	if wide <= 0.0:
		out.why.append("no place in the game by this name")
	elif size.x / wide < (DENSITY_LEAST_LARGE if maxf(wide, wide * size.y / size.x) >= LARGE or out.file.begins_with("city_") else DENSITY_LEAST):
		out.why.append("only %.0f pixels a square" % (size.x / wide))
	if m.light.x < LIGHT_AGAINST and not out.file.begins_with("compound_wall"):   # a piece cut from a wall
		out.why.append("lit from the right")
	if m.light.y < LIGHT_AGAINST and not WorldThing.BUILDINGS.has(WorldThing.kind_of(out.file)):   # dark tiles over pale plaster and stone say nothing of the light
		out.why.append("lit from below")
	_judge_colours(m, out)
	out.line = "%4dx%-4d margin %.2f | %.2f squares wide, %4.0f pixels a square | light %5.1f %5.1f | %s" % [
			img.get_width(), img.get_height(), margin, wide, size.x / maxf(wide, 0.01), m.light.x, m.light.y, out.line]


static func _judge_colours(m: Dictionary, out: Dictionary) -> void:
	_in_range(m.bright, THING_BRIGHT, "too dark", "too bright", out)
	_in_range(m.colour, THING_COLOUR, "without colour", "too colourful", out)
	if m.black > BLACK_MOST:
		out.why.append("%.0f%% nearly black" % (m.black * 100.0))
	out.line = "bright %.2f colour %.2f black %.2f" % [m.bright, m.colour, m.black]


static func _look_at_ground(img: Image, out: Dictionary) -> void:
	var m := measure(img)
	_in_range(m.bright, GROUND_BRIGHT, "too dark", "too bright", out)
	_in_range(m.colour, GROUND_COLOUR, "without colour", "too colourful", out)
	if m.stray > GROUND_STRAY:
		out.why.append("restless (%.2f)" % m.stray)
	if m.box.size != img.get_size():
		out.why.append("not filled edge to edge")
	var seam := _seam(img)
	if seam > SEAM_MOST:
		out.why.append("a seam between copies (%.1f)" % seam)
	out.line = "%4dx%-4d ground | bright %.2f colour %.2f stray %.3f seam %.1f" % [img.get_width(), img.get_height(), m.bright,
			m.colour, m.stray, seam]


static func _in_range(value: float, r: Vector2, below: String, above: String, out: Dictionary) -> void:
	if value < r.x or value > r.y:
		out.why.append("%s (%.2f)" % [below if value < r.x else above, value])


## The opaque box, the mean brightness, its stray, the mean colour, the share of nearly black, the light (left less right,
## top less bottom, of 100), read from the picture made smaller.
static func measure(full: Image) -> Dictionary:
	var box := full.get_used_rect()
	var out := {box = box, bright = 0.0, stray = 0.0, colour = 0.0, black = 0.0, light = Vector2.ZERO}
	if box.size.x <= 0:
		return out
	var img := full.get_region(box)
	var share := minf(1.0, 256.0 / maxi(box.size.x, box.size.y))
	img.resize(maxi(1, roundi(box.size.x * share)), maxi(1, roundi(box.size.y * share)), Image.INTERPOLATE_BILINEAR)
	var w := img.get_width()
	var h := img.get_height()
	var n := 0
	var squares := 0.0
	var side := PackedFloat32Array([0, 0, 0, 0])
	var count := PackedInt32Array([0, 0, 0, 0])
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var l := c.get_luminance()
			n += 1
			out.bright += l
			squares += l * l
			out.colour += c.s
			out.black += 1.0 if l < BLACK else 0.0
			var parts: Array[bool] = [x * 3 < w, x * 3 >= w * 2, y * 3 < h, y * 3 >= h * 2]
			for k in 4:
				if parts[k]:
					side[k] += l
					count[k] += 1
	if n == 0:
		return out
	for key: String in ["bright", "colour", "black"]:
		out[key] /= n
	out.stray = sqrt(maxf(0.0, squares / n - out.bright * out.bright))
	for k in 4:
		side[k] /= maxi(1, count[k])
	out.light = Vector2(side[0] - side[1], side[2] - side[3]) * 100.0
	return out


## The step of brightness from the last column to the first and the last row to the first, against the mean step inside over
## `SEAM_STEP` pixels (a painted pixel is several wide); the harder of the two ways.
static func _seam(img: Image) -> float:
	var worst := 0.0
	var w := img.get_width()
	var h := img.get_height()
	for way in 2:
		var over := 0.0
		var inside := 0.0
		var long := h if way == 0 else w
		var across := w if way == 0 else h
		for k in long:
			var mid := (k * 7) % (across - SEAM_STEP)
			var at := func(i: int) -> float: return img.get_pixel(i if way == 0 else k, k if way == 0 else i).get_luminance()
			over += absf(at.call(across - 1) - at.call(0))
			inside += absf(at.call(mid + SEAM_STEP) - at.call(mid))
		worst = maxf(worst, over / maxf(inside, 0.001))
	return worst


## How many squares wide the game shows the picture `path`; 0 when nothing there has this name.
static func wide_of(path: String) -> float:
	var name := path.get_file().get_basename()
	if path.contains("/map/"):
		return _map_wide(name)
	if path.contains("/interior/"):
		if name.ends_with("_leaf"):             # it fills the opening of its door
			return RoomThing.size_of(name.trim_suffix("_leaf")).x * RoomDoor.OPENING.size.x
		return RoomThing.size_of(name).x
	return _inner_wide(name)


static func _map_wide(name: String) -> float:
	var kind := WorldThing.kind_of(name)
	return float(WorldThing.WIDE.get(kind, 0.5 if kind == "tallgrass" else 0.0))


static func _inner_wide(name: String) -> float:
	var consts: Dictionary = (load("res://overworld/inner_world/inner_world.gd") as GDScript).get_script_constant_map()
	if name == "array_anchor":
		return 0.55                               # prompts are there, nothing lays one now
	if name.begins_with("deco_fence"):
		return consts.FENCE_WIDE
	var id := name.get_slice("_", 0)
	id = name.trim_prefix(id + "_")
	if name.begins_with("landmark_"):
		return 2.0 if consts.LANDMARKS.any(func(l: Dictionary) -> bool: return l.id == "kin_" + id) else 0.0
	for d: Dictionary in (consts.DECO if name.begins_with("deco_") else consts.BUILDINGS + consts.FLOWING):
		if d.id == ("forge" if id == "furnace" else id):
			return d.get("wide", float(d.size.x))
	return 0.0


# ---------------------------------------------------------------- prompts

static func prompts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var root := ProjectSettings.globalize_path("res://").path_join("../docs/concept_art/")
	for file: String in PROMPT_FILES:
		var f := FileAccess.open(root + file, FileAccess.READ)
		if f == null:
			out.append({file = file, title = "not found", missing = PackedStringArray(["the file"])})
			continue
		var title := ""
		var in_block := false
		var block := ""
		for line in f.get_as_text().split("\n"):
			if not in_block and line.begins_with("#"):
				title = line.lstrip("# ").strip_edges()
			if line.strip_edges() == "```text":
				in_block = true
				block = ""
			elif in_block and line.strip_edges() == "```":
				in_block = false
				out.append({file = file, title = title, missing = _missing(block)})
			elif in_block:
				block += line + " "
	return out


## The sentences the prompt `block` lacks for its kind, and the gaps it holds.
static func _missing(block: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var asked: Array = REQUIRED + STANDS
	if block.begins_with("a seamless tileable ground texture"):
		asked = GROUND
	elif block.begins_with("a complete furnished room"):
		asked = REQUIRED + ROOM
	elif block.contains("piece of the back wall"):
		asked = REQUIRED + WALL
	elif block.contains("like a flat elevation drawing"):
		asked = REQUIRED + HANGS
	elif block.contains("seen from straight above"):
		asked = REQUIRED + LIES
	for s: String in asked:
		if not block.contains(s):
			out.append(s)
	for s: String in GAPS:
		if block.contains(s):
			out.append("not allowed: " + s)
	return out
