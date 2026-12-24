class_name PictureRules
extends RefCounted
## The rules of the pictures of the inner world and of the prompts they are made from (docs/concept_art/overworld.md,
## Ground Rules 2, 8, 10, 14 and Sizes), as one place for the tool `tools/picture_check.gd` and the test
## `tests/content/test_picture_rules.gd`. Changes nothing.
##
## `pictures()` gives for each picture of `overworld/inner_world/pictures/` (buildings, decorations, landmarks, the array
## anchor) {file, line (the measures), why (the reasons it is not as the rules ask; empty when it is)}: its margins round the
## opaque part, the gap between its foot and the lower edge, the texels a square is made of, the light (the left and the top
## are the lighter), the outline (is the rim darker than the inside), the saturation.
## `prompts()` gives for each prompt of the meadow, the house and the inner world (docs/concept_art/pixel_style.md) {file,
## title, missing}: the sentences that make the pictures one family and are not in it, and any gap left to fill in.

const PICTURES := "res://overworld/inner_world/pictures/"
const PROMPT_FILES := ["overworld/meadow/outside.md", "overworld/meadow/interior.md", "inner_world/grounds.md",
		"inner_world/landmarks.md", "inner_world/arrays.md", "inner_world/buildings.md", "inner_world/deco.md"]
## The sentences every prompt holds, then those of a thing that stands, of one that lies flat, of a ground and of a wall.
const REQUIRED := ["pixel art, fine pixels", "mid-value like an overcast day", "no characters", "no text"]
const STANDS := ["orthographic high-angle view, fixed camera 60 degrees above the horizon looking north",
	"centered with space around it", "soft daylight from the upper left", "on a plain flat uniform light",
	"no ground, no shadow on the ground, no scenery", "no black areas", "angular shapes, no thick outlines"]
const LIES := ["seen from straight above, flat", "centered with space around it", "on a plain flat uniform light", "no shadow"]
const GROUND := ["pixel art, fine pixels", "mid-value like an overcast day", "low contrast",
	"seen from straight above, flat evenly lit", "no objects, no horizon", "fills the whole image edge to edge"]
const WALL := ["seen exactly from the front, flat, no perspective", "fills the whole image edge to edge", "no floor, no furniture"]
## What a prompt never holds: a gap to fill in, or a picture to hand over with it.
const GAPS := ["THING", "SENTENCE", "reference picture", "<", "[", "{"]
## A margin (share of the picture's width or height) above which the thing is not filling its picture.
const MARGIN_MOST := 0.06
## The texels a square is made of: a picture far above this is shrunk so much that its outline and its detail turn
## finer than those of the things beside it, one far below is soft.
const DENSITY_LEAST := 180.0
const DENSITY_MOST := 600.0
## A foot gap (squares) above which the thing floats over the lower edge of its picture.
const FOOT_MOST := 0.03
## The light: the lighter side is the left and the top; a difference (of 100) below this against it is a warning.
const LIGHT_AGAINST := -3.0
## The rim of an outlined thing is darker than its inside by at least this share.
const OUTLINE_LEAST := 0.12


# ---------------------------------------------------------------- pictures

static func pictures() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var world: GDScript = load("res://overworld/inner_world/inner_world.gd")
	var consts: Dictionary = world.get_script_constant_map()
	var names := DirAccess.get_files_at(PICTURES)
	names.sort()
	for f in names:
		if not f.ends_with(".png") or not (f.begins_with("building_") or f.begins_with("deco_") or f.begins_with("landmark_") or f.begins_with("array_")):
			continue
		var wide := _wide_of(f, consts)
		var img := (load(PICTURES + f) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		var w0 := img.get_width()
		var h0 := img.get_height()
		img.resize(maxi(1, w0 / 2), maxi(1, h0 / 2), Image.INTERPOLATE_BILINEAR)
		var w := img.get_width()
		var h := img.get_height()
		var x0 := w
		var x1 := -1
		var y0 := h
		var y1 := -1
		for y in h:
			for x in w:
				if img.get_pixel(x, y).a > 0.1:
					x0 = mini(x0, x)
					x1 = maxi(x1, x)
					y0 = mini(y0, y)
					y1 = maxi(y1, y)
		if x1 < 0:
			out.append({file = f.trim_suffix(".png"), line = "", why = PackedStringArray(["empty"])})
			continue
		var ml := float(x0) / w
		var mr := float(w - 1 - x1) / w
		var mt := float(y0) / h
		var mb := float(h - 1 - y1) / h
		var per_texel := wide / w0 if wide > 0.0 else 0.0
		var foot := mb * h0 * per_texel
		var cw := float(x1 - x0 + 1) / w * w0 * per_texel
		var ch := float(y1 - y0 + 1) / h * h0 * per_texel
		var lum_l := 0.0
		var n_l := 0
		var lum_r := 0.0
		var n_r := 0
		var lum_t := 0.0
		var n_t := 0
		var lum_b := 0.0
		var n_b := 0
		var sat := 0.0
		var n_all := 0
		var rim := 0.0
		var n_rim := 0
		var inner := 0.0
		var n_inner := 0
		var third_x := maxf(1.0, (x1 - x0 + 1) / 3.0)
		var third_y := maxf(1.0, (y1 - y0 + 1) / 3.0)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var c := img.get_pixel(x, y)
				if c.a < 0.5:
					continue
				var l := c.get_luminance()
				n_all += 1
				sat += c.s
				if x < x0 + third_x:
					lum_l += l
					n_l += 1
				elif x > x1 - third_x:
					lum_r += l
					n_r += 1
				if y < y0 + third_y:
					lum_t += l
					n_t += 1
				elif y > y1 - third_y:
					lum_b += l
					n_b += 1
				var edge := false
				for d in [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2)]:
					var px: int = x + d.x
					var py: int = y + d.y
					if px < 0 or py < 0 or px >= w or py >= h or img.get_pixel(px, py).a < 0.3:
						edge = true
						break
				if edge:
					rim += l
					n_rim += 1
				else:
					inner += l
					n_inner += 1
		var light_x := (lum_l / maxi(1, n_l) - lum_r / maxi(1, n_r)) * 100.0
		var light_y := (lum_t / maxi(1, n_t) - lum_b / maxi(1, n_b)) * 100.0
		var dark := 1.0 - (rim / maxi(1, n_rim)) / maxf(0.001, inner / maxi(1, n_inner))
		var why: PackedStringArray = []
		var worst := maxf(maxf(ml, mr), maxf(mt, mb))
		if worst > MARGIN_MOST:
			why.append("margin %.0f%%" % (worst * 100.0))
		if per_texel > 0.0 and (1.0 / per_texel < DENSITY_LEAST or 1.0 / per_texel > DENSITY_MOST):
			why.append("density %.0f tex/sq" % (1.0 / per_texel))
		if foot > FOOT_MOST:
			why.append("foot gap %.2f sq" % foot)
		if light_x < LIGHT_AGAINST:
			why.append("lit from the right")
		if dark < OUTLINE_LEAST:
			why.append("no dark rim")
		var line := "%4dx%-4d m %2.0f %2.0f %2.0f %2.0f | foot %.2f | wide %.2f | %4.0f tex/sq | %.2f x %.2f | light %5.1f %5.1f | rim %.2f | sat %.2f" % [w0, h0, ml * 100, mr * 100, mt * 100, mb * 100,
				foot, wide, (1.0 / per_texel) if per_texel > 0.0 else 0.0, cw, ch, light_x, light_y, dark, sat / maxi(1, n_all)]
		out.append({file = f.trim_suffix(".png"), line = line, why = why})
	return out



## How many squares wide the picture `file` is shown: as the game lays it (`wide` of its entry, else its footprint).
static func _wide_of(file: String, consts: Dictionary) -> float:
	var base := file.trim_suffix(".png")
	if base == "array_anchor":
		return consts.ANCHOR_WIDE
	if base.begins_with("landmark_"):
		return 2.0
	if base.begins_with("deco_fence"):
		return consts.FENCE_WIDE
	var list: Array = consts.DECO if base.begins_with("deco_") else consts.BUILDINGS
	var id := base.trim_prefix("deco_").trim_prefix("building_")
	if id == "furnace":
		id = "forge"
	for d: Dictionary in list:
		if d.id == id:
			return d.get("wide", float(d.size.x)) if d.get("wide", 0.0) > 0.0 else float(d.size.x)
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
	elif block.contains("piece of the back wall"):
		asked = REQUIRED + WALL
	elif block.contains("seen from straight above"):
		asked = REQUIRED + LIES
	for s: String in asked:
		if not block.contains(s):
			out.append(s)
	for s: String in GAPS:
		if block.contains(s):
			out.append("not allowed: " + s)
	return out
