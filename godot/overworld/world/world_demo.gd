class_name WorldDemo
extends Control
## A look at an overworld seen from above, as in Pokémon: a small map to walk, with a monster that follows and
## wild monsters. It is a picture to judge the look by: no rule of the overworld lives here. Walking into a wild
## monster starts a battle of the example team against it alone (`NxSession.start_wild`); after it the tamer stands
## where it was, and a beaten monster is gone from the map until the game is started again. The map is laid out in the editor, in the child `Map` of the scene (`WorldMap`: grounds,
## rises, what stands, the markers); this script reads it and builds the world at the size of the window.

## The square the tamer stands on when it comes out of a house, in front of the door it went in by, or from another map.
static var _outside := Vector2i(-1, -1)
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

## How wide the soft shadow under a standing thing lies, as a share of its width; a thing not named takes 0.7.
const SHADOW := {"tree": 0.6, "sign": 0.5}
## What stops the feet of a standing thing, in squares (wide, deep) round its foot: only its trunk or its base, so
## that one walks close round it and behind it. A thing not named stops 0.6 × 0.35.
const BASE := {"tree": Vector2(0.5, 0.3), "bush": Vector2(0.65, 0.35),
		"rock": Vector2(0.8, 0.45), "sign": Vector2(0.3, 0.2)}
## A building (`WorldThing.BUILDINGS`) darkens the ground along the lower edge of its picture instead, so deep (squares),
const CONTACT := 0.16
## and casts its outline, so much lower than itself and leaning so far (radians) to the right.
const CAST_HEIGHT := 0.55
const CAST_LEAN := 0.75
const DIRS := Walker.DIRS

## The figure behind something: a pale line round it and a faint dark fill, so that it reads on light leaves and
## on a dark trunk alike; the line so many pixels of the figure's picture wide.
const GHOST := Color(0.08, 0.1, 0.09, 0.3)
const GHOST_LINE := Color(0.97, 0.95, 0.85, 0.95)
const GHOST_WIDTH := 3.0
## How many pictures in front of a figure its outline is cut to; more are left out.
const GHOST_COVERS := 4
## So many squares round a figure the pictures count as near it (`_near_covers`); more than it moves within a square.
const GHOST_REACH := 2.0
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
var _covers: Array[Dictionary] = []        # each {sprite, foot, rect}: a picture a figure behind it shows through, and where on the map it lies
var _near := {}                            # figure -> {at, covers}: those of `_covers` near the square it stands on
var _ghost_of := {}                        # figure -> its outline
var _followers := {}                       # figure -> its shadow, which goes where it goes
var _shadow_pic: Texture2D
var _contacts := {}                        # the pictures of `_contact`, by what they are made from: a city has many alike
var _ghost_shader: Shader
var _map: WorldMap
var _rises: Array[Rect2i] = []
var _blocked := {}                        # square -> true: nothing walks there
var _taken := {}                          # square -> true: a thing stands there; no monster is put on it
# By the squares they lie on, so that a step asks only what is near:
var _solids := {}                         # the bases of the standing things, each a `Rect2` in squares
var _floors := {}                         # buildings one walks on: {area, walk}: feet in `area` only where `walk` is
var _doors := {}                          # square -> the scene behind it: the door of a house's front row, entered from below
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
var _glide := Glide.new()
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
	_build()
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.add_entry("Inner world (%s)" % UiTheme.key_text(&"inner_world"), _to_inner_world)
	_build_ui()
	_build_cheats()
	_world.position = Glide.on_pixels(_camera(_player.position), get_viewport())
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
	hint.text = "Walk: %s %s %s %s (faster with %s). %s: cheats" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east"), UiTheme.key_text(&"world_run"), UiTheme.key_text(&"toggle_cheats")]
	hint.add_theme_color_override("font_color", UiTheme.TEXT)
	hint.add_theme_color_override("font_outline_color", UiTheme.LACQUER)
	hint.add_theme_constant_override("outline_size", 8)
	bar.add_child(hint)
	_note = Label.new()
	_note.theme = theme
	_note.visible = false
	_note.add_theme_font_size_override("font_size", 28)
	_note.add_theme_stylebox_override("normal", UiTheme.board())
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_note.offset_bottom = -30
	ui.add_child(_note)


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
		if WorldThing.BUILDINGS.has(kind):
			var h: Dictionary = WorldThing.BUILDINGS[kind]
			if h.has("walk"):
				_lay_floor(foot + Vector2(0, WorldThing.DROP), h)
				_stand(thing)
				continue
			var corner := Vector2i(roundi(foot.x - h.size.x / 2.0), roundi(foot.y - 0.72) - (h.size.y - 1))
			for dy in h.size.y:
				for dx in h.size.x:
					_blocked[corner + Vector2i(dx, dy)] = true
			for dx: int in h.door:
				if thing.leads_to != "":
					_doors[corner + Vector2i(dx, h.size.y - 1)] = thing.leads_to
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
		_player.position = Glide.on_pixels(_walker.pos * _t, get_viewport())
		var at := _walker.square()
		_friend_at = at + (Vector2i.RIGHT if _free(at + Vector2i.RIGHT) else Vector2i.LEFT)
		_friend.position = _feet(_friend_at)
		_trail = [_friend.position / _t, _walker.pos]
		_met_clock = 1.5
		_left_at = Vector2(-1, -1)
		if _left_for == "battle":
			_say.call_deferred("The wild monster is beaten." if NxSession.won else "Back from the battle.")


## A building one walks on (`walk`), the foot of its picture at `foot`: its ground stops the feet but for its stairs and
## floor, and no monster is put on it.
func _lay_floor(foot: Vector2, h: Dictionary) -> void:
	var area := Rect2(foot - Vector2(h.size.x / 2.0, h.size.y), h.size)
	var floors: Array[Rect2] = []
	for r: Rect2 in h.walk:
		floors.append(Rect2(r.position + foot, r.size))
	var floor_of := {area = area, walk = floors}
	for c in _squares_of(area):
		_floors.get_or_add(c, []).append(floor_of)
		_taken[c] = true


func _squares_of(area: Rect2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(floori(area.position.y), ceili(area.end.y)):
		for x in range(floori(area.position.x), ceili(area.end.x)):
			out.append(Vector2i(x, y))
	return out


func _place_player(c: Vector2i) -> void:
	_walker.pos = Walker.feet_of(c)
	_player.position = Glide.on_pixels(_walker.pos * _t, get_viewport())
	_trail = [_walker.pos]


## Something that stands, as laid out on the map: its picture `wide` squares wide with its foot on its foot.
func _stand(thing: WorldThing) -> void:
	var kind := thing.kind()
	var holder := Node2D.new()
	var front: float = WorldThing.BUILDINGS.get(kind, {}).get("front", 0.0) * _t   # it sorts so far behind its foot
	holder.position = thing.foot() * _t - Vector2(0, front)
	var c := Vector2i((thing.foot() - Vector2(0.5, 0.72)).round())
	var building := WorldThing.BUILDINGS.has(kind)
	if not building:
		_taken[c] = true
		var b: Vector2 = BASE.get(kind, Vector2(0.6, 0.35))
		var base := Rect2(holder.position / _t + Vector2(0.06 - b.x / 2.0, 0.18 - b.y), b)
		for on in _squares_of(base):
			_solids.get_or_add(on, []).append(base)
	var wide := thing.squares_wide()
	var s := Sprite2D.new()
	s.texture = thing.texture if thing.texture != null else Placeholder.thing(Vector2(wide, WorldThing.BLOCK.x), WorldThing.BLOCK.y, WorldThing.BLOCK_COLOR)
	s.flip_h = thing.flip_h
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.scale = Vector2.ONE * _t * wide / s.texture.get_width()
	s.position = Vector2(0, front + _t * WorldThing.DROP - s.texture.get_height() * s.scale.y / 2.0)
	Pixels.dress(s)
	holder.add_child(s)
	if thing.texture == null:
		if building:                          # the door of the block, where one goes in
			var door := ColorRect.new()
			door.color = Placeholder.LINE
			door.size = Vector2(0.9, 0.85) * _t
			door.position = Vector2(-0.45, WorldThing.DROP - 0.87) * _t
			holder.add_child(door)
		Placeholder.name_it(holder, s, kind.capitalize(), _t)
	for n in thing.get_children():
		if n is GuildSign:
			_hang(n, thing, holder, front)
	if (building and not WorldThing.BUILDINGS[kind].get("low", false)) or kind == "tree":            # a figure behind it shows through as an outline
		_covers.append({sprite = s, foot = holder.position.y + _t * WorldThing.DROP, rect = holder.transform * s.transform * s.get_rect()})
	_stage.add_child(holder)
	if building:
		if WorldThing.BUILDINGS[kind].get("flat", false):
			return
		var base: float = WorldThing.BUILDINGS[kind].get("base", 0.0)
		var at := holder.position + Vector2(0, front + _t * WorldThing.DROP)                 # the foot of the picture
		if WorldThing.BUILDINGS[kind].has("round"):
			_shadow(at - Vector2(0, 0.13 * _t), WorldThing.BUILDINGS[kind].round)
			return
		_cast(at, s, base * _t)
		_contact(at, s, (base + 0.25) * _t)
	else:
		_shadow(holder.position + Vector2(0, _t * 0.12), wide * SHADOW.get(kind, 0.7))


## The sign `g` of the building `thing`, where the editor shows it, with a small shadow on the wall behind.
func _hang(g: GuildSign, thing: WorldThing, holder: Node2D, front: float) -> void:
	if g.texture == null:
		return
	var s := Sprite2D.new()
	s.texture = g.picture()
	s.scale = Vector2.ONE * _t * g.wide / s.texture.get_width()
	s.position = g.position * thing.scale / WorldMap.SQUARE * _t + Vector2(0, front)
	s.modulate = g.modulate
	Pixels.dress(s)
	var behind := Sprite2D.new()
	behind.texture = s.texture
	behind.texture_filter = s.texture_filter
	behind.material = s.material
	behind.scale = s.scale
	behind.position = s.position + Vector2(0.05, 0.05) * _t
	behind.modulate = Color(0.0, 0.0, 0.0, 0.35)
	holder.add_child(behind)
	holder.add_child(s)


## The tall grass on square `c`: clumps in front of the lower half of whoever stands there; it blocks nothing.
func _clump(c: Vector2i) -> void:
	var pic: Texture2D = WorldMap.picture("tallgrass")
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
		Pixels.dress(s)
		_stage.add_child(s)


## A figure: the model of a species, else its paper figure; or the model `name` in `overworld/player/`, else its
## paper figure `<name>_paper`; without any a figure painted in code.
func _figure(name: String, species: StringName) -> Node2D:
	var f: Node2D
	if species != &"" and BodyFigure.has_model(species):
		f = BodyFigure.create(NxContent.look(species), _t * WorldMeasure.MONSTER_SIZE * WorldMeasure.SIZES[WorldMeasure.SPECIES_SIZE.get(species, "medium")], WorldMeasure.VIEW_PITCH,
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
		_world.position = Glide.on_pixels(_camera(_fly_at * _t), get_viewport())
		for f: Node2D in _followers:
			_followers[f].position = f.position
		_roam(delta)
		_show_ghosts()
		return
	_met_clock -= delta
	var dir := _walker.wanted()
	if dir != Vector2.ZERO:
		_walk(dir, delta)
		if not is_inside_tree():          # it went through a door: this place is left
			return
	_world.position = _glide.follow(_camera(_walker.pos * _t), _camera(_player.position), delta, get_viewport())
	_follow(delta)
	_roam(delta)
	for f: Node2D in _followers:
		_followers[f].position = f.position
	_show_ghosts()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inner_world"):
		get_viewport().set_input_as_handled()
		_to_inner_world()


## Into the inner world; it comes back to where the tamer stands.
func _to_inner_world() -> void:
	_left_at = _walker.pos
	_left_for = "inner"
	InnerWorld.back = scene_file_path
	get_tree().change_scene_to_file(INNER_SCENE)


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


## The pictures in front of figure `f`, whose own picture is `pic`, that overlap it; at most `GHOST_COVERS`.
func _covers_of(f: Node2D, pic: Sprite2D) -> Array[Sprite2D]:
	var box := f.transform * pic.transform * pic.get_rect()
	var out: Array[Sprite2D] = []
	for c in _near_covers(f, box):
		if f.position.y + pic.position.y < c.foot and c.rect.intersects(box):   # the picture sorts at its own point
			out.append(c.sprite)
			if out.size() == GHOST_COVERS:
				break
	return out


## Those of `_covers` near figure `f`, whose picture lies at `box`; looked for anew only when it comes to another square,
## since the map has hundreds.
func _near_covers(f: Node2D, box: Rect2) -> Array[Dictionary]:
	var at := Vector2i((f.position / _t).floor())
	if not _near.has(f) or _near[f].at != at:
		var reach := box.grow(GHOST_REACH * _t)
		_near[f] = {at = at, covers = _covers.filter(func(c: Dictionary) -> bool: return reach.intersects(c.rect))}
	return _near[f].covers


## Every figure with a model that stands behind a house or a tree shows through it as a faint outline.
func _show_ghosts() -> void:
	var figures: Array[Node2D] = [_player, _friend]
	for w in _wild:
		figures.append(w.node)
	for f in figures:
		if not f is BodyFigure:
			continue
		var pic: Sprite2D = (f as BodyFigure)._sprite
		if not (f as BodyFigure).seen:
			if _ghost_of.has(f):
				_ghost_of[f].visible = false
			continue
		var covers := _covers_of(f, pic)
		if not _ghost_of.has(f):
			var g := Sprite2D.new()
			var mat := ShaderMaterial.new()
			if _ghost_shader == null:
				var sh := Shader.new()
				sh.code = GHOST_SHADER
				_ghost_shader = sh
			mat.shader = _ghost_shader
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
	var door := Vector2i((pos + Vector2(0, Walker.FOOT.position.y + step.y)).floor())
	if step.y < 0.0 and _doors.has(door):
		_outside = _walker.square()
		Room.world = scene_file_path
		get_tree().change_scene_to_file(_doors[door])
		return
	for w in _wild:
		var at: Vector2 = w.node.position / _t
		if at.distance_to(pos + step) < 0.55 and at.distance_to(pos + step) < at.distance_to(pos):
			if _met_clock <= 0.0:
				w.node.face(pos - at)
				w.node.cast()
				_say("A wild %s!" % NxContent.species(w.species).display_name)
				_met_clock = 99.0              # nothing else is met while the battle comes
				_left_at = pos
				_left_for = "battle"
				_met_wild = w.number
				get_tree().create_timer(0.8).timeout.connect(func() -> void:
					NxSession.start_wild(get_tree(), w.species, scene_file_path))
			return
	if not _walker.walk(dir, delta):
		return
	_player.position = Glide.on_pixels(_walker.pos * _t, get_viewport())
	if _trail.is_empty() or _trail[-1].distance_to(_walker.pos) > 0.04:
		_trail.append(_walker.pos)
	for e in _map.exits():
		if e.leads_to != "" and e.area().has_point(_walker.pos):
			_outside = e.arrive
			get_tree().change_scene_to_file(e.leads_to)
			return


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
	for corner: Vector2 in [foot.position, foot.position + Vector2(foot.size.x, 0), foot.end, foot.position + Vector2(0, foot.size.y),
			foot.position + Vector2(foot.size.x / 2.0, 0), foot.end - Vector2(foot.size.x / 2.0, 0)]:   # a pillar is narrower than the feet
		for f: Dictionary in _floors.get(Vector2i((p + corner).floor()), []):
			if f.area.has_point(p + corner) and not f.walk.any(func(r: Rect2) -> bool: return r.has_point(p + corner)):
				return false
	var feet := Walker.box(p)
	var now := Walker.box(_walker.pos)
	for on in _squares_of(feet):
		for b: Rect2 in _solids.get(on, []):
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

## A number between 0 and 1 that belongs to a square and stays.
func _dice(c: Vector2, k: int) -> float:
	return fposmod(sin(c.x * 12.9898 + c.y * 78.233 + k * 37.719) * 43758.5453, 1.0)


## The grounds of the whole map as one rectangle, drawn by the shader of the map (`WorldMap.ground_material`).
func _lay_ground() -> Node2D:
	var holder := Node2D.new()
	var g := ColorRect.new()
	g.material = _map.ground_material()
	g.size = Vector2(_map.size()) * _t
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(g)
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


## The ground darkens along the lower edge of the picture of `s`, whose foot is at `foot`: under every wall, step and
## thing that stands on it, as far as it ends within `high` above the foot (what ends higher is a roof).
func _contact(foot: Vector2, s: Sprite2D, high: float) -> void:
	var px := s.scale.x
	var w := s.texture.get_width()
	var h := s.texture.get_height()
	var deep := maxi(2, roundi(CONTACT * _t / px))
	var up := mini(h, roundi(high / px))
	var made := [s.texture, deep, up]
	if _contacts.has(made):
		_lay_contact(foot, s, _contacts[made], up)
		return
	var img := s.texture.get_image()
	var out := Image.create_empty(w + deep, up + deep, false, Image.FORMAT_RGBA8)
	for x in w:
		for y in range(h - 1, h - 1 - up, -1):
			if img.get_pixel(x, y).a < 0.5:
				continue
			for k in range(-1, deep):
				var at := Vector2i(x + maxi(k, 0) / 2, y - (h - up) + 1 + k)           # a little to the right: the light comes from the left
				if at.y >= 0 and at.y < out.get_height():
					var a := 0.62 * (1.0 - float(maxi(k, 0)) / deep)
					out.set_pixelv(at, Color(0.04, 0.05, 0.03, maxf(a, out.get_pixelv(at).a)))
			break
	_contacts[made] = ImageTexture.create_from_image(out)
	_lay_contact(foot, s, _contacts[made], up)


func _lay_contact(foot: Vector2, s: Sprite2D, dark: Texture2D, up: int) -> void:
	var px := s.scale.x
	var w := s.texture.get_width()
	var c := Sprite2D.new()
	c.texture = dark
	c.centered = false
	c.scale = s.scale
	c.position = foot - Vector2(w * px / 2.0, up * px)
	_shadows.add_child(c)


## The shadow the picture of `s` casts, its foot at `foot`: its outline laid back and to the right from the foot of its
## walls, `base` above, as by a sun low on the upper left; the picture itself hides the part behind it.
func _cast(foot: Vector2, s: Sprite2D, base: float) -> void:
	var lean := Node2D.new()
	lean.position = foot - Vector2(0, base)
	lean.scale = Vector2(1.0, CAST_HEIGHT)
	lean.skew = CAST_LEAN
	var c := Sprite2D.new()
	c.texture = s.texture
	c.texture_filter = s.texture_filter
	c.scale = s.scale
	var high := s.texture.get_height() - roundf(base / s.scale.y)
	c.region_enabled = true
	c.region_rect = Rect2(0, 0, s.texture.get_width(), high)
	c.offset = Vector2(0, -high / 2.0)
	c.modulate = Color(0.0, 0.0, 0.0, 0.32)
	c.material = s.material
	lean.add_child(c)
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
