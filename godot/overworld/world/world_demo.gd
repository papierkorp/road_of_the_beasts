class_name WorldDemo
extends Control
## A look at an overworld seen from above, as in Pokémon: a small map to walk, with a monster that follows and
## wild monsters. It is a picture to judge the look by: no rule of the overworld lives here. Walking into a wild
## monster starts a battle of the example team against it alone (`NxSession.start_wild`); after it the tamer stands
## where it was, and a beaten monster is gone from the map until the game is started again. The map is laid out in the editor, in the child `Map` of the scene (`WorldMap`: grounds,
## rises, what stands, the markers); this script reads it and builds the world at the size of the window.

const INTERIOR_SCENE := "res://overworld/interior/interior_demo.tscn"
## The square the tamer stands on when it comes out of a house: in front of the door it went in by.
static var _outside := Vector2i(-1, -1)
const BATTLE_SCENE := "res://battle/screen/battle.tscn"
const INNER_SCENE := "res://overworld/inner_world/inner_world.tscn"
## Where the tamer's feet stood when it left the map for a battle or the inner world (in squares, x below 0: it did
## not), and what for ("battle" or "inner"); the number of the wild monster it met, and the numbers of those beaten.
static var _left_at := Vector2(-1, -1)
static var _left_for := ""
static var _met_wild := -1
static var _beaten: Array[int] = []
const ART := "res://overworld/player/%s.png"
const MODEL := "res://overworld/player/%s.glb"
## How the tamer walks: `Walker`, as in every place of the overworld.
const FLY_SPEED := 9.0           # squares a second of the free flight (cheat menu); held `world_run`, times `Walker.RUN`
## How far behind the tamer, along its way, its monster walks, in squares.
const FOLLOW := 0.95
## Tall grass: three clumps a square, `CLUMP_WIDE` squares wide and so about half as high as the tamer, their feet
## so far down the square, the ones behind first.
const CLUMP_WIDE := 0.65
const CLUMP_FEET: Array[Vector2] = [Vector2(0.27, 0.42), Vector2(0.74, 0.62), Vector2(0.42, 0.97)]
## The species shown: every one that has a paper figure, in turn.
const FALLBACK: StringName = &"cragboar"
## The looks of the pictures: one per region of `region_width` squares from the left (`""`: the pictures of the folder itself), each with its name over it.
@export var regions: Array[String] = []
@export var region_names: Array[String] = []
@export var region_width := 19

## How wide the soft shadow under a standing thing lies, as a share of its width; a thing not named takes 0.7.
const SHADOW := {"tree": 0.6, "sign": 0.5}
## What stops the feet of a standing thing, in squares (wide, deep) round its foot: only its trunk or its base, so
## that one walks close round it and behind it. A thing not named stops 0.6 × 0.35.
const BASE := {"tree": Vector2(0.5, 0.3), "bush": Vector2(0.65, 0.35),
		"rock": Vector2(0.8, 0.45), "sign": Vector2(0.3, 0.2)}
## A thing with straight walls lies on a soft box instead, so wide a share of its width and 0.8 squares deep.
const BOX_SHADOW := {"house": 0.9, "house_large": 0.9, "shop": 0.9}
## The houses by their kind: their squares, the middle of their front row on the foot of the picture, and the
## squares of the front row that are the door.
const HOUSES := {"house": {size = Vector2i(4, 3), door = [1, 2]}, "house_large": {size = Vector2i(7, 3), door = [3]},
		"shop": {size = Vector2i(4, 3), door = [1, 2]}}
## and casts its outline, so much lower than itself and leaning so far (radians) to the right.
const CAST_HEIGHT := 0.55
const CAST_LEAN := 0.75
## How fast the map glides after the tamer (the share a second it makes up) and the pixels a second it makes at least,
## which end the glide.
const GLIDE := 9.0
const GLIDE_END := 40.0
const DIRS := Walker.DIRS

## What a figure behind it shows through as an outline: a house or a tree.
const COVERS: Array[String] = ["house", "house_large", "shop", "tree"]
## The figure behind something: a pale line round it and a faint dark fill, so that it reads on light leaves and
## on a dark trunk alike; the line so many pixels of the figure's picture wide.
const GHOST := Color(0.08, 0.1, 0.09, 0.3)
const GHOST_LINE := Color(0.97, 0.95, 0.85, 0.95)
const GHOST_WIDTH := 3.0
## How many pictures in front of a figure its outline is cut to; more are left out.
const GHOST_COVERS := 4
## Draws the figure as an outline only where a picture in front of it is not clear: each covering picture is read
## at each point through the inverse of its transform (`to_x`, `to_y`, `to_o`) and the rectangle of its picture
## (`rect_at`, `rect_size`), and the outline takes the most covered of them.
const GHOST_SHADER := """shader_type canvas_item;
uniform vec4 tone : source_color;
uniform vec4 line : source_color;
uniform float width = 3.0;
uniform sampler2D cover_0 : filter_linear;
uniform sampler2D cover_1 : filter_linear;
uniform sampler2D cover_2 : filter_linear;
uniform sampler2D cover_3 : filter_linear;
uniform int count = 0;
uniform vec2 to_x[4];
uniform vec2 to_y[4];
uniform vec2 to_o[4];
uniform vec2 rect_at[4];    // the rectangle of each covering picture in its own coordinates
uniform vec2 rect_size[4];
uniform float flip[4];
varying vec2 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
vec2 cover_uv(int k) {
	vec2 uv = ((to_x[k] * at.x + to_y[k] * at.y + to_o[k]) - rect_at[k]) / rect_size[k];
	uv.x = mix(uv.x, 1.0 - uv.x, flip[k]);
	return uv;
}
float inside(vec2 uv) { return step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0); }
void fragment() {
	float covered = 0.0;
	vec2 uv;
	if (count > 0) { uv = cover_uv(0); covered = max(covered, texture(cover_0, clamp(uv, 0.0, 1.0)).a * inside(uv)); }
	if (count > 1) { uv = cover_uv(1); covered = max(covered, texture(cover_1, clamp(uv, 0.0, 1.0)).a * inside(uv)); }
	if (count > 2) { uv = cover_uv(2); covered = max(covered, texture(cover_2, clamp(uv, 0.0, 1.0)).a * inside(uv)); }
	if (count > 3) { uv = cover_uv(3); covered = max(covered, texture(cover_3, clamp(uv, 0.0, 1.0)).a * inside(uv)); }
	float a = texture(TEXTURE, UV).a;
	vec2 d = TEXTURE_PIXEL_SIZE * width;
	float least = min(min(texture(TEXTURE, UV + vec2(d.x, 0.0)).a, texture(TEXTURE, UV - vec2(d.x, 0.0)).a),
			min(texture(TEXTURE, UV + vec2(0.0, d.y)).a, texture(TEXTURE, UV - vec2(0.0, d.y)).a));
	float edge = clamp(a - least, 0.0, 1.0);
	vec4 c = mix(vec4(tone.rgb, tone.a * a), vec4(line.rgb, line.a * edge), step(0.5, edge));
	COLOR = vec4(c.rgb, c.a * covered);
}
"""

var _t := 96.0
var _world: Node2D
var _ground: Node2D
var _shadows: Node2D                       # every shadow, under all that stands
var _stage: Node2D
var _ghosts: Node2D                        # the outlines of figures behind a house or a tree, over everything
var _covers: Array[Dictionary] = []        # each {sprite, foot}: a picture a figure behind it shows through
var _ghost_of := {}                        # figure -> its outline
var _followers := {}                       # figure -> its shadow, which goes where it goes
var _shadow_pic: Texture2D
var _art := {}
var _map: WorldMap
var _rises: Array[Rect2i] = []
var _blocked := {}                        # square -> true: nothing walks there
var _taken := {}                          # square -> true: a thing stands there; no monster is put on it
var _solids: Array[Rect2] = []            # the bases of the standing things, in squares
var _doors := {}                          # square -> true: the door of a house's front row, entered from below
var _player: Node2D
var _walker: Walker                       # the tamer's feet and how they walk
var _pause: PauseMenu                     # Escape: continue, settings, main menu
var _trail: Array[Vector2] = []           # where the tamer's feet have been, the newest last
var _friend_walk_clock := 0.0
var _met_clock := 0.0                     # while above 0 meeting a wild monster says nothing again
var _friend: Node2D
var _friend_at := Vector2i.ZERO
## Each {node, at, home}.
var _wild: Array[Dictionary] = []
var _flying := false                      # the cheat `Free flight`: the view goes where the keys send it, the tamer stands
var _fly_at := Vector2.ZERO               # the middle of the view while flying, in squares
var _note: Label
## For the look in pixels: the pictures of the world as {sprite, full, scale, offset}, the small ones made of them, and the
## materials of the grounds.
var _pictures: Array[Dictionary] = []
var _lag := Vector2.ZERO          # how far the map is behind the tamer (`_glide`)
var _small := {}
var _ground_looks: Array[ShaderMaterial] = []
var _note_serial := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()
	var back := CanvasLayer.new()
	back.layer = -1
	back.add_child(UiTheme.paper_rect())
	add_child(back)
	_t = floorf(get_viewport_rect().size.y / WorldMeasure.ROWS_SEEN)
	_map = $Map
	_map.visible = false
	_rises = _map.rises()
	_world = Node2D.new()
	add_child(_world)
	_ground = _lay_ground()
	_world.add_child(_ground)
	_shadows = Node2D.new()
	_world.add_child(_shadows)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	_ghosts = Node2D.new()
	_world.add_child(_ghosts)
	for k in region_names.size():
		var tag := Label.new()
		tag.text = region_names[k]
		tag.position = Vector2((k * region_width + 1.0) * _t, _t * 0.15)
		tag.add_theme_font_size_override("font_size", 28)
		tag.add_theme_color_override("font_color", Color(0.95, 0.93, 0.85))
		tag.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05))
		tag.add_theme_constant_override("outline_size", 10)
		_world.add_child(tag)
	_build()
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.add_entry("Inner world (%s)" % UiTheme.key_text(&"inner_world"), _to_inner_world)
	_build_ui()
	_build_cheats()
	_show_grid()
	get_window().size_changed.connect(_show_grid)
	_world.position = _on_pixels(_camera(_player.position))
	var wander := Timer.new()
	wander.wait_time = 0.9
	wander.autostart = true
	wander.timeout.connect(_wander)
	add_child(wander)


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var bar := HBoxContainer.new()
	bar.theme = theme
	bar.position = Vector2(14, 12)
	bar.add_theme_constant_override("separation", 12)
	ui.add_child(bar)
	var leave := Button.new()
	leave.text = "Menu (%s)" % UiTheme.key_text(&"pause")
	leave.custom_minimum_size = Vector2(110, 48)
	leave.pressed.connect(_pause.open)
	bar.add_child(leave)
	var hint := Label.new()
	hint.text = "Walk: %s %s %s %s (faster with %s), or tap a square. %s / %s: look of the figures. %s: cheats" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east"), UiTheme.key_text(&"world_run"), UiTheme.key_text(&"world_look"), UiTheme.key_text(&"world_look_back"), UiTheme.key_text(&"toggle_cheats")]
	hint.add_theme_color_override("font_color", UiTheme.INK)
	hint.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
	hint.add_theme_constant_override("outline_size", 8)
	bar.add_child(hint)
	_note = Label.new()
	_note.theme = theme
	_note.visible = false
	_note.add_theme_font_size_override("font_size", 28)
	_note.add_theme_color_override("font_color", UiTheme.INK)
	var plate := StyleBoxFlat.new()
	plate.bg_color = UiTheme.PAPER_LIGHT
	plate.border_color = UiTheme.INK
	plate.set_border_width_all(3)
	plate.set_content_margin_all(18)
	_note.add_theme_stylebox_override("normal", plate)
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_note.offset_bottom = -30
	ui.add_child(_note)


## In a look that asks for it the pictures and the grounds in pixels as large as those of the figures. Each has its own
## pixels that move with it, so that nothing jumps when the map glides.
func _show_grid() -> void:
	var look: Dictionary = BodyFigure.LOOKS[BodyFigure.look]
	var on: bool = look.grid
	var block := BodyFigure.on_screen(look.block, get_viewport())
	var soft: ShaderMaterial = null
	if look.soft:
		soft = ShaderMaterial.new()
		soft.shader = BodyFigure.PIXEL_SHADER
		soft.set_shader_parameter("hard", false)
		soft.set_shader_parameter("soft", true)
	for mat in _ground_looks:
		mat.set_shader_parameter("grid", _t / block if on and not look.soft else 0.0)
	for p in _pictures:
		var s: Sprite2D = p.sprite
		var full: Texture2D = p.full
		s.texture = _in_pixels(full, roundi(full.get_width() * p.scale / block)) if on else full
		s.scale = Vector2.ONE * (block if on else p.scale)
		s.offset = p.offset * p.scale / s.scale.x
		s.material = soft
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if look.soft else CanvasItem.TEXTURE_FILTER_NEAREST if on else CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## The picture `full` made `wide` pixels wide, kept for the next that asks.
func _in_pixels(full: Texture2D, wide: int) -> Texture2D:
	var key := [full, wide]
	if not _small.has(key):
		var img := full.get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		img.fix_alpha_edges()
		img.resize(wide, maxi(1, roundi(float(wide) * full.get_height() / full.get_width())), Image.INTERPOLATE_LANCZOS)
		_small[key] = ImageTexture.create_from_image(img)
	return _small[key]


## Keeps `s` as a picture of the world that `_show_grid` shows smooth or in pixels.
func _keep(s: Sprite2D) -> void:
	_pictures.append({sprite = s, full = s.texture, scale = s.scale.x, offset = s.offset})


# ---------------------------------------------------------------- the map

## The shadow of figure `f`, which sets it apart from the painted world (ground rule 10): darker than that of a
## thing, a little smaller, with a darker core, so that the figure stands firm on the ground.
func _firm_shadow(f: Node2D) -> void:
	var sh: Sprite2D = _followers[f]
	sh.scale *= 0.85
	sh.modulate.a = 1.0
	for k in [0.6, 0.4]:
		var core := Sprite2D.new()
		core.texture = sh.texture
		core.scale = Vector2(k, k)
		sh.add_child(core)


## How many steps up square `c` lies: the rises over it.
func _level(c: Vector2i) -> int:
	var n := 0
	for r in _rises:
		if r.has_point(Vector2i(c.x, clampi(c.y, 0, _map.size().y - 1))):
			n += 1
	return n


## Whether square `c` is a face of rock: the square above it lies higher.
func _face(c: Vector2i) -> bool:
	return _level(c + Vector2i.UP) > _level(c)


## Whether one may step from square `a` to its neighbour `b`: on the same level, or up and down stairs.
func _passes(a: Vector2i, b: Vector2i) -> bool:
	if _level(a) == _level(b):
		return true
	var foot := a if _level(a) < _level(b) else b
	return _map.ground_at(foot) == "=" and a.x == b.x and absi(_level(a) - _level(b)) == 1


## The picture of `thing` on square `c`: that of its region, else the meadow's.
## Whether nobody may stand on square `c`: off the map, water, or the face of a rise without stairs.
func _off(c: Vector2i) -> bool:
	return not _map.inside(c) or _map.ground_at(c) == "~" or (_face(c) and _map.ground_at(c) != "=")


func _feet(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.72)) * _t


func _build() -> void:
	var papers: Array[StringName] = []         # every species with a figure: the models first, then the paper figures
	var friend := FALLBACK                     # the first paper figure follows the tamer; the models are wild
	for id in NxContent.species_ids():
		if BodyFigure.has_model(id):
			papers.append(id)
	for id in NxContent.species_ids():
		if not BodyFigure.has_model(id) and ResourceLoader.exists(SheetFigure.PAPERS % String(id)):
			if papers.is_empty() or BodyFigure.has_model(papers[-1]):
				friend = id
			papers.append(id)
	if papers.is_empty():
		papers.append(FALLBACK)
	if _left_at.x >= 0 and _left_for == "battle" and NxSession.won and _met_wild >= 0 and not _beaten.has(_met_wild):
		_beaten.append(_met_wild)
	for y in _map.size().y:
		for x in _map.size().x:
			var c := Vector2i(x, y)
			if _map.ground_at(c) == ":":
				_clump(c)
			if _off(c):
				_blocked[c] = true
	for thing in _map.things():
		var kind := thing.kind()
		var foot := thing.foot()
		if HOUSES.has(kind):
			var h: Dictionary = HOUSES[kind]
			var corner := Vector2i(roundi(foot.x - h.size.x / 2.0), roundi(foot.y - 0.72) - (h.size.y - 1))
			for dy in h.size.y:
				for dx in h.size.x:
					_blocked[corner + Vector2i(dx, dy)] = true
			for dx: int in h.door:
				_doors[corner + Vector2i(dx, h.size.y - 1)] = true
		_stand(thing)
	var start: Array[Vector2i] = _map.squares("Start")
	_player = _figure("tamer", &"")
	_walker = Walker.new(_player, _fits)
	_place_player(start[0] if not start.is_empty() else Vector2i.ONE)
	var beside: Array[Vector2i] = _map.squares("Friend")
	_friend_at = beside[0] if not beside.is_empty() else _walker.square() + Vector2i.RIGHT
	_friend = _figure("", friend)
	_friend.position = _feet(_friend_at)
	_trail = [_friend.position / _t, _walker.pos]
	var next := 0
	for c in _map.squares("Wild"):
		var wild: StringName = papers[next % papers.size()]
		next += 1
		if _beaten.has(next - 1):
			continue
		var node := _figure("", wild)
		node.position = _feet(c)
		var w := Roamer.fresh(_rng)
		w.merge({node = node, at = c, home = c, roams = BodyFigure.has_model(wild), species = wild, number = next - 1})
		_wild.append(w)
	if _outside.x >= 0:                       # back from a house: in front of its door, the monster beside
		_place_player(_outside)
		_friend_at = _outside + (Vector2i.RIGHT if _free(_outside + Vector2i.RIGHT) else Vector2i.LEFT)
		_friend.position = _feet(_friend_at)
		_trail = [_friend.position / _t, _walker.pos]
		_outside = Vector2i(-1, -1)
	if _left_at.x >= 0:                       # back from a battle or the inner world: where it left, the monster beside
		_walker.pos = _left_at
		_player.position = _on_pixels(_walker.pos * _t)
		var at := _walker.square()
		_friend_at = at + (Vector2i.RIGHT if _free(at + Vector2i.RIGHT) else Vector2i.LEFT)
		_friend.position = _feet(_friend_at)
		_trail = [_friend.position / _t, _walker.pos]
		_met_clock = 1.5
		_left_at = Vector2(-1, -1)
		if _left_for == "battle":
			_say.call_deferred("The wild monster is beaten." if NxSession.won else "Back from the battle.")


func _place_player(c: Vector2i) -> void:
	_walker.pos = Walker.feet_of(c)
	_player.position = _on_pixels(_walker.pos * _t)
	_trail = [_walker.pos]


## Something that stands, as laid out on the map: its picture `wide` squares wide with its foot on its foot.
func _stand(thing: WorldThing) -> void:
	var kind := thing.kind()
	var holder := Node2D.new()
	holder.position = thing.foot() * _t
	var c := Vector2i((thing.foot() - Vector2(0.5, 0.72)).round())
	if kind not in BOX_SHADOW:
		_taken[c] = true
		var b: Vector2 = BASE.get(kind, Vector2(0.6, 0.35))
		_solids.append(Rect2(holder.position / _t + Vector2(0.06 - b.x / 2.0, 0.18 - b.y), b))
	var wide := thing.squares_wide()
	var s := Sprite2D.new()
	s.texture = thing.texture
	s.flip_h = thing.flip_h
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.scale = Vector2.ONE * _t * wide / s.texture.get_width()
	s.position = Vector2(0, _t * WorldThing.DROP - s.texture.get_height() * s.scale.y / 2.0)
	holder.add_child(s)
	_keep(s)
	if kind in COVERS:
		_covers.append({sprite = s, foot = holder.position.y + _t * WorldThing.DROP})
	_stage.add_child(holder)
	if kind in BOX_SHADOW:
		_cast(holder.position + Vector2(0, _t * WorldThing.DROP), s)
		_box_shadow(holder.position + Vector2(0, _t * 0.02), Vector2(wide * BOX_SHADOW[kind], 0.8))
	else:
		_shadow(holder.position + Vector2(0, _t * 0.12), wide * SHADOW.get(kind, 0.7))


## The tall grass on square `c`: clumps in front of the lower half of whoever stands there; it blocks nothing.
func _clump(c: Vector2i) -> void:
	var pic: Texture2D = _picture("tallgrass", _look_at(c.x))
	if pic == null:
		return
	for k in CLUMP_FEET.size():
		var s := Sprite2D.new()
		s.texture = pic
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.scale = Vector2.ONE * _t * CLUMP_WIDE * (0.9 + 0.2 * _dice(Vector2(c), 3 + k)) / pic.get_width()
		s.flip_h = _dice(Vector2(c), 7 + k) < 0.5
		s.offset = Vector2(0, -pic.get_height() / 2.0)
		s.position = (Vector2(c) + CLUMP_FEET[k] + Vector2(0.16 * (_dice(Vector2(c), 11 + k) - 0.5), 0)) * _t
		_stage.add_child(s)
		_keep(s)


## A figure: the model of a species, else its paper figure; or the model `name` in `overworld/player/`, else its
## paper figure `<name>_paper`; without any a figure painted in code.
func _figure(name: String, species: StringName) -> Node2D:
	var f: Node2D
	if species != &"" and BodyFigure.has_model(species):
		f = BodyFigure.create(species, _t * WorldMeasure.MONSTER_SIZE * WorldMeasure.SIZES[WorldMeasure.SPECIES_SIZE.get(species, "medium")], WorldMeasure.VIEW_PITCH,
				WorldMeasure.VIEW_YAW, true)
	elif species != &"" and ResourceLoader.exists(SheetFigure.PAPERS % String(species)):
		f = SheetFigure.of_picture(load(SheetFigure.PAPERS % String(species)), true, _t * 1.15)
	elif name != "" and ResourceLoader.exists(MODEL % name):
		f = BodyFigure.of_model(load(MODEL % name), _t * WorldMeasure.PERSON_SIZE, WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
	elif name != "" and ResourceLoader.exists(ART % (name + "_paper")):
		f = SheetFigure.of_picture(load(ART % (name + "_paper")), true, _t * 1.25)
	else:
		f = PaperDoll.new()
		(f as PaperDoll).square = _t
	_stage.add_child(f)
	var size: float = WorldMeasure.SIZES[WorldMeasure.SPECIES_SIZE.get(species, "medium")] if species != &"" else 1.0
	_followers[f] = _shadow(Vector2.ZERO, WorldMeasure.SHADOW_PERSON if name != "" else WorldMeasure.SHADOW_MONSTER * size)
	_firm_shadow(f)
	f.face(Vector2(0, 1), true)
	return f


# ---------------------------------------------------------------- cheats

func _build_cheats() -> void:
	var cheats := CheatMenu.new()
	add_child(cheats)
	cheats.add_switch("Free flight", _set_flying)


## Switches the free flight: the view leaves the tamer, who stands still, and comes back to him when it ends.
func _set_flying(on: bool) -> void:
	_flying = on
	_walker.route.clear()
	_fly_at = _walker.pos
	_say("Free flight: %s %s %s %s, faster with %s" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east"), UiTheme.key_text(&"world_run")] if on else "Free flight ends.")


## The view of the free flight moves, kept inside the map.
func _fly(delta: float) -> void:
	var dir := Input.get_vector(&"world_west", &"world_east", &"world_north", &"world_south")
	var speed := FLY_SPEED * (Walker.RUN if Input.is_action_pressed(&"world_run") else 1.0)
	_fly_at = (_fly_at + dir * speed * delta).clamp(Vector2.ZERO, Vector2(_map.size()))


# ---------------------------------------------------------------- walking

func _process(delta: float) -> void:
	if _flying:
		_fly(delta)
		_world.position = _on_pixels(_camera(_fly_at * _t))
		for f: Node2D in _followers:
			_followers[f].position = f.position
		_roam(delta)
		_show_ghosts()
		return
	_met_clock -= delta
	var dir := _walker.wanted()
	var was := _camera(_walker.pos * _t)
	if dir != Vector2.ZERO:
		_walk(dir, delta)
	_glide(was, delta)
	_follow(delta)
	_roam(delta)
	for f: Node2D in _followers:
		_followers[f].position = f.position
	_show_ghosts()


func _unhandled_input(event: InputEvent) -> void:
	var back := event.is_action_pressed(&"world_look_back", false, true)
	if back or event.is_action_pressed(&"world_look", false, true):
		get_viewport().set_input_as_handled()
		_next_look(-1 if back else 1)
		return
	if _flying:
		return
	if event.is_action_pressed(&"world_walk") and event is InputEventMouse:
		var c := Vector2i((((event as InputEventMouse).position - _world.position) / _t).floor())
		_walker.route = _way(_walker.square(), c)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"inner_world"):
		get_viewport().set_input_as_handled()
		_to_inner_world()


## The figures in the next look of `BodyFigure.LOOKS`, or the one before; the other places keep it.
func _next_look(step: int) -> void:
	BodyFigure.look = posmod(BodyFigure.look + step, BodyFigure.LOOKS.size())
	get_tree().call_group(BodyFigure.LOOK_GROUP, &"show_look")
	_show_grid()
	_say("Figures %d of %d: %s" % [BodyFigure.look + 1, BodyFigure.LOOKS.size(), BodyFigure.LOOKS[BodyFigure.look].name])


## Into the inner world; it comes back to where the tamer stands.
func _to_inner_world() -> void:
	_left_at = _walker.pos
	_left_for = "inner"
	InnerWorld.back = scene_file_path
	get_tree().change_scene_to_file(INNER_SCENE)


## `at` on a whole pixel of the screen: the tamer and the map stand on these, so that they move together and stop at once.
func _on_pixels(at: Vector2) -> Vector2:
	var scale_now := get_viewport().get_screen_transform().get_scale().x
	return (at * scale_now).round() / scale_now


## The map glides after the tamer and comes to rest: `_lag` is how far it is behind, `was` where it belonged before the
## step. Only the lag is eased and it is rounded by itself, so that the tamer does not judder while it walks evenly.
func _glide(was: Vector2, delta: float) -> void:
	_lag += was - _camera(_walker.pos * _t)
	_lag = _lag.lerp(Vector2.ZERO, 1.0 - exp(-GLIDE * delta)).move_toward(Vector2.ZERO, GLIDE_END * delta)
	_world.position = _on_pixels(_camera(_player.position)) + _on_pixels(_lag)


## Where the map belongs, `eye` (a point of the map) in the middle of the window as far as the map reaches.
func _camera(eye: Vector2) -> Vector2:
	var view := get_viewport_rect().size
	var size := Vector2(_map.size()) * _t
	var at := view / 2.0 - eye
	return Vector2(clampf(at.x, minf(0.0, view.x - size.x), 0.0), clampf(at.y, minf(0.0, view.y - size.y), 0.0))


func _wild_at(c: Vector2i) -> int:
	for k in _wild.size():
		if _wild[k].at == c:
			return k
	return -1


func _free(c: Vector2i) -> bool:
	return not _blocked.has(c) and not _taken.has(c) and _wild_at(c) < 0


## Every figure with a model that stands behind a house or a tree shows through it as a faint outline.
func _show_ghosts() -> void:
	var figures: Array[Node2D] = [_player, _friend]
	for w in _wild:
		figures.append(w.node)
	for f in figures:
		if not f is BodyFigure:
			continue
		var pic: Sprite2D = (f as BodyFigure)._sprite
		var box := pic.get_global_transform() * pic.get_rect()
		var covers: Array[Sprite2D] = []
		for c in _covers:
			if f.position.y + pic.position.y < c.foot and covers.size() < GHOST_COVERS:   # the picture sorts at its own point
				var r: Rect2 = c.sprite.get_global_transform() * c.sprite.get_rect()
				if r.intersects(box):
					covers.append(c.sprite)
		if not _ghost_of.has(f):
			var g := Sprite2D.new()
			var mat := ShaderMaterial.new()
			if not _art.has("ghost"):
				var sh := Shader.new()
				sh.code = GHOST_SHADER
				_art["ghost"] = sh
			mat.shader = _art["ghost"]
			mat.set_shader_parameter("tone", GHOST)
			mat.set_shader_parameter("line", GHOST_LINE)
			mat.set_shader_parameter("width", GHOST_WIDTH)
			g.material = mat
			g.texture = pic.texture
			_ghosts.add_child(g)
			_ghost_of[f] = g
		var ghost: Sprite2D = _ghost_of[f]
		ghost.visible = not covers.is_empty()
		if ghost.visible:
			ghost.global_transform = pic.get_global_transform()
			ghost.offset = pic.offset
			var mat := ghost.material as ShaderMaterial
			var to_x := PackedVector2Array()
			var to_y := PackedVector2Array()
			var to_o := PackedVector2Array()
			var rect_at := PackedVector2Array()
			var rect_size := PackedVector2Array()
			var flips := PackedFloat32Array()
			for k in GHOST_COVERS:
				var cover: Sprite2D = covers[mini(k, covers.size() - 1)]
				var inv := cover.get_global_transform().affine_inverse()
				var rect := cover.get_rect()
				mat.set_shader_parameter("cover_%d" % k, cover.texture)
				to_x.append(inv.x)
				to_y.append(inv.y)
				to_o.append(inv.origin)
				rect_at.append(rect.position)
				rect_size.append(rect.size)
				flips.append(1.0 if cover.flip_h else 0.0)
			mat.set_shader_parameter("count", covers.size())
			mat.set_shader_parameter("to_x", to_x)
			mat.set_shader_parameter("to_y", to_y)
			mat.set_shader_parameter("to_o", to_o)
			mat.set_shader_parameter("rect_at", rect_at)
			mat.set_shader_parameter("rect_size", rect_size)
			mat.set_shader_parameter("flip", flips)


## The tamer walks in `dir` for `delta` seconds (`Walker`): through a door into its house, into a wild monster, or
## as far as its feet find room, round the corners of stairs.
func _walk(dir: Vector2, delta: float) -> void:
	var pos := _walker.pos
	var step := _walker.stride(dir, delta)
	if step.y < 0.0 and _doors.has(Vector2i((pos + Vector2(0, Walker.FOOT.position.y + step.y)).floor())):
		_outside = _walker.square()
		get_tree().change_scene_to_file(INTERIOR_SCENE)
		return
	for w in _wild:
		var at: Vector2 = w.node.position / _t
		if at.distance_to(pos + step) < 0.55 and at.distance_to(pos + step) < at.distance_to(pos):
			_walker.route.clear()
			if _met_clock <= 0.0:
				w.node.face(pos - at)
				w.node.cast()
				_say("A wild %s!" % NxContent.species(w.species).display_name)
				_met_clock = 99.0              # nothing else is met while the battle comes
				_left_at = pos
				_left_for = "battle"
				_met_wild = w.number
				NxSession.start_wild(w.species, scene_file_path)
				get_tree().create_timer(0.8).timeout.connect(func() -> void:
					get_tree().change_scene_to_file(BATTLE_SCENE))
			return
	if not _walker.walk(dir, delta):
		return
	_player.position = _on_pixels(_walker.pos * _t)
	if _trail.is_empty() or _trail[-1].distance_to(_walker.pos) > 0.04:
		_trail.append(_walker.pos)


## Whether the tamer's feet have room at `p`: every square under them free and on its level, or a step of the
## stairs from the square it stands on.
func _fits(p: Vector2) -> bool:
	var here := _walker.square()
	var foot := Walker.FOOT
	for corner: Vector2 in [foot.position, foot.position + Vector2(foot.size.x, 0), foot.end,
			foot.position + Vector2(0, foot.size.y)]:
		var c := Vector2i((p + corner).floor())
		if c == here:
			continue
		if _blocked.has(c) or not _map.inside(c):
			return false
		if _level(c) != _level(here) and not (absi(c.x - here.x) + absi(c.y - here.y) == 1 and _passes(here, c)):
			return false
	var feet := Walker.box(p)
	var now := Walker.box(_walker.pos)
	for b in _solids:
		if b.intersects(feet) and not b.intersects(now):
			return false
	return true


## The tamer's monster walks behind it along the way it went, `FOLLOW` squares back.
func _follow(delta: float) -> void:
	var left := FOLLOW
	var k := _trail.size() - 1
	while k > 0 and left > _trail[k].distance_to(_trail[k - 1]):
		left -= _trail[k].distance_to(_trail[k - 1])
		k -= 1
	if k <= 0:
		return
	var to := _trail[k].lerp(_trail[k - 1], left / maxf(_trail[k].distance_to(_trail[k - 1]), 0.001))
	_trail = _trail.slice(k - 1)
	var from := _friend.position / _t
	if from.distance_to(to) < 0.005:
		_friend_walk_clock = 0.0
		return
	_friend.face(to - from)
	_friend.position = to * _t
	_friend_at = Vector2i(to.floor())
	_friend_walk_clock -= delta
	if _friend_walk_clock <= 0.0:
		_friend.walk(Walker.STEP_TIME)
		_friend_walk_clock = Walker.STEP_TIME


func _move(node: Node2D, from: Vector2i, to: Vector2i) -> void:
	if from == to:
		return
	node.face(Vector2(to - from))
	node.walk(Walker.STEP_TIME)
	create_tween().tween_property(node, "position", _feet(to), Walker.STEP_TIME)


## The shortest way over free squares to `to` (`Walker.way`).
func _way(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if _blocked.has(to):
		return []
	return Walker.way(from, to, func(a: Vector2i, b: Vector2i) -> bool:
		return not _blocked.has(b) and not _taken.has(b) and _map.inside(b) and _passes(a, b))


## Now and then a wild paper figure takes a step, never far from where it lives. A model roams (`_roam`).
func _wander() -> void:
	for w in _wild:
		if w.roams or _rng.randf() > 0.45:
			continue
		var d: Vector2i = DIRS[_rng.randi_range(0, 3)]
		var to: Vector2i = w.at + d
		if not _free(to) or not _passes(w.at, to) or to == _walker.square() or to == _friend_at or absi(to.x - w.home.x) > 2 or absi(to.y - w.home.y) > 1:
			continue
		_move(w.node, w.at, to)
		w.at = to


## A wild model roams the map (`Roamer`); `at` is the square its feet are on: there the tamer meets it.
func _roam(delta: float) -> void:
	for w in _wild:
		if w.roams and Roamer.roam(w, delta, _rng, _t, _room_at):
			w.at = Vector2i((w.to / _t).floor())


## Whether the roaming monster `w` has room to stand with its feet at `p`: nothing that blocks under its body, and
## neither the tamer, its monster nor another wild one on that square.
func _room_at(p: Vector2, w: Dictionary) -> bool:
	var level := _level(w.at)
	for off: Vector2 in [Vector2(-0.32, 0), Vector2(0.32, 0), Vector2(0, -0.3), Vector2(0, 0.2)]:
		var under := Vector2i(((p + off * _t) / _t).floor())
		if _blocked.has(under) or _taken.has(under) or _level(under) != level or _map.ground_at(under) == "=":
			return false
	var c := Vector2i((p / _t).floor())
	if c == _walker.square() or c == _friend_at:
		return false
	for other in _wild:
		if not is_same(other, w) and other.at == c:
			return false
	return true


func _say(text: String) -> void:
	_note.text = text
	_note.visible = true
	_note_serial += 1
	var serial := _note_serial
	get_tree().create_timer(2.6).timeout.connect(func() -> void:
		if serial == _note_serial:
			_note.visible = false)


# ---------------------------------------------------------------- painting

## The picture `name` of `overworld/map/pictures/`, or null.
func _picture(name: String, from := "") -> Texture2D:
	var key := from + "/" + name
	if not _art.has(key):
		_art[key] = WorldMap.picture(name, from)
	return _art[key]


## The look of the region that square column `x` lies in.
func _look_at(x: int) -> String:
	if regions.is_empty():
		return ""
	return regions[clampi(x / region_width, 0, regions.size() - 1)]


## A number between 0 and 1 that belongs to a square and stays.
func _dice(c: Vector2, k: int) -> float:
	return fposmod(sin(c.x * 12.9898 + c.y * 78.233 + k * 37.719) * 43758.5453, 1.0)


## The grounds of the whole map as one rectangle, drawn by the shader of the map (`WorldMap.ground_material`).
func _lay_ground() -> Node2D:
	var holder := Node2D.new()
	var size := Vector2(_map.size()) * _t
	var looks: Array[String] = regions if not regions.is_empty() else [""]
	for k in looks.size():
		# every region its own ground of its look: the whole map drawn with it, cut to the region
		var from := k * region_width * _t
		var width := size.x - from if k == looks.size() - 1 else region_width * _t
		var clip := Control.new()
		clip.clip_contents = true
		clip.position = Vector2(from, 0.0)
		clip.size = Vector2(width, size.y)
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var g := ColorRect.new()
		g.material = _map.ground_material(looks[k])
		_ground_looks.append(g.material)
		g.position = Vector2(-from, 0.0)
		g.size = size
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.add_child(g)
		holder.add_child(clip)
	return holder


## A soft round shadow `wide` squares wide, its middle at `at`, flattened as seen from above.
func _shadow(at: Vector2, wide: float) -> Sprite2D:
	if _shadow_pic == null:
		var g := Gradient.new()
		g.set_color(0, Color(0.04, 0.06, 0.03, 0.62))
		g.set_color(1, Color(0.04, 0.06, 0.03, 0.0))
		g.add_point(0.6, Color(0.04, 0.06, 0.03, 0.42))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 128
		t.height = 128
		_shadow_pic = t
	var s := Sprite2D.new()
	s.texture = _shadow_pic
	s.position = at
	s.scale = Vector2(1.0, 0.36) * _t * wide / 128.0
	_shadows.add_child(s)
	return s


## A soft box of shadow `size` squares, its middle at `at`: the ground darkens where straight walls stand on it.
func _box_shadow(at: Vector2, size: Vector2) -> Sprite2D:
	var px := Vector2i(size * 48.0)
	var soft := 0.3 * 48.0                     # squares over which its edge fades, in pixels
	var img := Image.create_empty(px.x, px.y, false, Image.FORMAT_RGBA8)
	for y in px.y:
		for x in px.x:
			var d := Vector2(absf(x + 0.5 - px.x / 2.0), absf(y + 0.5 - px.y / 2.0)) - (Vector2(px) / 2.0 - Vector2.ONE * soft)
			var out := Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length() + minf(maxf(d.x, d.y), 0.0)
			var a := 1.0 - smoothstep(-soft, soft, out)
			img.set_pixel(x, y, Color(0.04, 0.06, 0.03, 0.6 * a))
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(img)
	s.position = at
	s.scale = Vector2.ONE * _t / 48.0
	_shadows.add_child(s)
	return s


## The shadow the picture of `s` casts with its foot at `foot`: its outline laid back and to the right, as by a sun
## low on the upper left; the picture itself hides the part behind it.
func _cast(foot: Vector2, s: Sprite2D) -> void:
	var lean := Node2D.new()
	lean.position = foot
	lean.scale = Vector2(1.0, CAST_HEIGHT)
	lean.skew = CAST_LEAN
	var c := Sprite2D.new()
	c.texture = s.texture
	c.texture_filter = s.texture_filter
	c.scale = s.scale
	c.offset = Vector2(0, -s.texture.get_height() / 2.0)
	c.modulate = Color(0.0, 0.0, 0.0, 0.32)
	lean.add_child(c)
	_keep(c)
	_shadows.add_child(lean)


## The tamer while it has no picture: a small figure cut from paper, with the movements a paper figure has.
class PaperDoll:
	extends Node2D

	var square := 96.0
	var _back := false
	var _flip := 1.0
	var _body: Node2D
	var _tween: Tween

	func _init() -> void:
		_body = Node2D.new()
		_body.draw.connect(_paint)
		add_child(_body)

	func face(dir: Vector2, _at_once := false) -> void:
		_back = dir.y < 0.0
		if dir.x != 0.0:
			_flip = signf(dir.x)
		_body.scale.x = _flip
		_body.queue_redraw()

	func walk(seconds: float) -> void:
		if _tween != null:
			_tween.kill()
		_body.position = Vector2.ZERO
		_tween = create_tween()
		_tween.tween_property(_body, "position:y", -square * 0.14, seconds * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tween.tween_property(_body, "position:y", 0.0, seconds * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	func cast() -> void:
		pass

	func _shape(points: PackedVector2Array, colour: Color, pass_no: int) -> void:
		var closed := points.duplicate()
		closed.append(points[0])
		if pass_no == 0:
			_body.draw_polyline(closed, Color(0.98, 0.96, 0.92), square * 0.13, true)
			_body.draw_colored_polygon(points, Color(0.98, 0.96, 0.92))
		else:
			_body.draw_colored_polygon(points, colour)
			_body.draw_polyline(closed, UiTheme.INK, maxf(2.5, square * 0.03), true)

	func _paint() -> void:
		var t := square
		var head := PackedVector2Array()
		for i in 14:
			head.append(Vector2(cos(TAU * i / 14.0), sin(TAU * i / 14.0)) * t * 0.15 + Vector2(0, -t * 0.72))
		for pass_no in 2:
			_shape(PackedVector2Array([Vector2(-t * 0.2, 0), Vector2(-t * 0.14, -t * 0.6), Vector2(t * 0.14, -t * 0.6), Vector2(t * 0.24, 0)]), UiTheme.SIDE[0], pass_no)
			_shape(head, Color(0.2, 0.18, 0.16) if _back else Color(0.9, 0.75, 0.6), pass_no)
			_shape(PackedVector2Array([Vector2(-t * 0.34, -t * 0.78), Vector2(0, -t * 1.02), Vector2(t * 0.34, -t * 0.78)]), Color(0.8, 0.66, 0.36), pass_no)
		if not _back:
			_body.draw_line(Vector2(-t * 0.02, -t * 0.6), Vector2(t * 0.06, -t * 0.05), UiTheme.PAPER_LIGHT, t * 0.05, true)
			_body.draw_circle(Vector2(t * 0.06, -t * 0.72), t * 0.022, UiTheme.INK)
