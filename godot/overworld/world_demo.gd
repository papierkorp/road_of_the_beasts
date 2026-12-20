extends Control
## A look at an overworld seen from above, as in Pokémon: a small map to walk, with a monster that follows and
## wild monsters. It is a picture to judge the look by: no rule of the overworld lives here, and walking into a wild
## monster only says so. The map is laid out in the editor, in the child `Map` of the scene (`WorldMap`: grounds,
## styles, rises, what stands, the markers); this script reads it and builds the world at the size of the window.
## Three styles of pictures stand side by side to compare them (T73): the game's and the test sets Day and Dark.

const MENU_SCENE := "res://game/menu.tscn"
const INTERIOR_SCENE := "res://overworld/interior_demo.tscn"
## The square the tamer stands on when it comes out of a house: in front of the door it went in by.
static var _outside := Vector2i(-1, -1)
const ART := "res://assets/overworld/%s.png"
const MODEL := "res://assets/overworld/%s.glb"
## The ground rules on trial ([concept_art/overworld.md](../../docs/concept_art/overworld.md#ground-rules)): one
## oblique view at 45°, in which the figures are rendered straight from the front and stretched upright.
const VIEW_PITCH := 45.0
const VIEW_YAW := 0.0
## The size of a person's model, as a figure of so many squares: the tamer stands about 1 square high.
const PERSON_SIZE := 0.86
## A monster of the medium size as a figure of so many squares; the four sizes are shares of it.
const MONSTER_SIZE := 0.9
const SIZES := {"small": 0.6, "medium": 1.0, "large": 1.6, "huge": 2.5}
## The size of each species with a model, a draft; a species not named is medium.
const SPECIES_SIZE := {&"abysskraken": "huge", &"bloomwing": "small", &"driftwisp": "small", &"leechtide": "small",
		&"reedtoad": "small", &"gravecrawler": "large", &"kilnguard": "large", &"magmascale": "large",
		&"mistray": "large", &"mossback": "large"}
## Squares a second the tamer walks; a clip `Walk` is played for every `STEP_TIME` it walks.
const SPEED := 4.0
const RUN := 2.0                 # the speed while `world_run` is held, times `SPEED`
const FLY_SPEED := 9.0           # squares a second of the free flight (cheat menu); held `world_run`, times `RUN`
const STEP_TIME := 0.24
## How far behind the tamer, along its way, its monster walks, in squares.
const FOLLOW := 0.95
## The feet of the tamer as a box round its feet, in squares: it may stand only where all of it is free.
const FOOT := Rect2(-0.22, -0.14, 0.44, 0.2)
const STRIDE := 0.62             # squares a roaming monster covers in one stride
const STRIDE_TIME := 0.5
## Squares of the map the window shows from top to bottom.
const ROWS_SEEN := 7.0
## Tall grass: three clumps a square, `CLUMP_WIDE` squares wide and so about half as high as the tamer, their feet
## so far down the square, the ones behind first.
const CLUMP_WIDE := 0.65
const CLUMP_FEET: Array[Vector2] = [Vector2(0.27, 0.42), Vector2(0.74, 0.62), Vector2(0.42, 0.97)]
## The species shown: every one that has a paper figure, in turn.
const FALLBACK: StringName = &"cragboar"

## The looks `world_look` shows in turn: how the figures are set apart from the world (ground rule 10): not at all,
## in its light, an ink line, a stronger shadow, a pale rim, an ink line with a pale rim, and all four.
## `world_look_back` steps back.
const LOOKS: Array[Dictionary] = [
	{name = "figures as they are"},
	{name = "figures in the light of the world", light = true},
	{name = "figures with an ink line", line = 2.5},
	{name = "figures with a stronger shadow", shadow = true},
	{name = "figures with a pale rim", rim = 2.5},
	{name = "figures with an ink line and a pale rim", line = 2.0, rim = 2.0},
	{name = "figures with all four", light = true, line = 2.0, rim = 2.0, shadow = true}]
## How wide the soft shadow under a standing thing lies, as a share of its width; a thing not named takes 0.7.
const SHADOW := {"tree": 0.6, "sign": 0.5}
## What stops the feet of a standing thing, in squares (wide, deep) round its foot: only its trunk or its base, so
## that one walks close round it and behind it. A thing not named stops 0.6 × 0.35.
const BASE := {"tree": Vector2(0.5, 0.3), "bush": Vector2(0.65, 0.35),
		"rock": Vector2(0.8, 0.45), "sign": Vector2(0.3, 0.2), "statue": Vector2(0.75, 0.45)}
## A thing with straight walls lies on a soft box instead, so wide a share of its width and 0.8 squares deep.
const BOX_SHADOW := {"house": 0.9, "house_large": 0.9, "shop": 0.9}
## The houses by their kind: their squares, the middle of their front row on the foot of the picture, and the
## squares of the front row that are the door.
const HOUSES := {"house": {size = Vector2i(4, 3), door = [1, 2]}, "house_large": {size = Vector2i(7, 3), door = [3]},
		"shop": {size = Vector2i(4, 3), door = [1, 2]}}
## and casts its outline, so much lower than itself and leaning so far (radians) to the right.
const CAST_HEIGHT := 0.55
const CAST_LEAN := 0.75
## Squares wide the shadow under a figure: a person, a monster.
const SHADOW_PERSON := 0.55
const SHADOW_MONSTER := 0.8
const DIRS := {&"world_north": Vector2i(0, -1), &"world_south": Vector2i(0, 1), &"world_west": Vector2i(-1, 0), &"world_east": Vector2i(1, 0)}

## What a figure behind it shows through as an outline: a house or a tree.
const COVERS: Array[String] = ["house", "house_large", "shop", "tree"]
## The outline of a figure behind something: so dark and so strong.
const GHOST := Color(0.08, 0.1, 0.09, 0.42)
const GHOST_SHADER := """shader_type canvas_item;
uniform vec4 tone : source_color;
uniform vec4 rect;          // where the figure is covered, in the coordinates of the canvas
varying vec2 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	float inside = step(rect.x, at.x) * step(at.x, rect.x + rect.z) * step(rect.y, at.y) * step(at.y, rect.y + rect.w);
	COLOR = vec4(tone.rgb, tone.a * texture(TEXTURE, UV).a * inside);
}
"""
const EDGE := Color(0.98, 0.96, 0.92)          # the pale paper edge of everything that is cut out

var _t := 96.0
var _world: Node2D
var _ground: ColorRect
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
static var _look := 0                     # kept while going in and out of a house
var _doors := {}                          # square -> true: the door of a house's front row, entered from below
var _player: Node2D
var _player_at := Vector2i.ZERO
var _pos := Vector2.ZERO                  # the tamer's feet, in squares
var _trail: Array[Vector2] = []           # where the tamer's feet have been, the newest last
var _walk_clock := 0.0
var _friend_walk_clock := 0.0
var _met_clock := 0.0                     # while above 0 meeting a wild monster says nothing again
var _friend: Node2D
var _friend_at := Vector2i.ZERO
## Each {node, at, home}.
var _wild: Array[Dictionary] = []
## Each {species, at, node}: the statue's square and the monster it has called. Statues of the species that have a
## model, one each, in turn, on the markers `Statues` of the map; pressing `world_interact` beside one lets that
## monster appear on a free square next to it (a second press replaces it).
var _statues: Array[Dictionary] = []
var _facing := Vector2i(0, 1)
var _route: Array[Vector2i] = []
var _flying := false                      # the cheat `Free flight`: the view goes where the keys send it, the tamer stands
var _fly_at := Vector2.ZERO               # the middle of the view while flying, in squares
var _note: Label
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
	_t = floorf(get_viewport_rect().size.y / ROWS_SEEN)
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
	_set_look(_look)
	_build_ui()
	_build_cheats()
	_world.position = _camera()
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
	leave.text = "Leave"
	leave.custom_minimum_size = Vector2(110, 48)
	leave.pressed.connect(func() -> void: get_tree().change_scene_to_file(MENU_SCENE))
	bar.add_child(leave)
	var hint := Label.new()
	hint.text = "Walk: %s %s %s %s (faster with %s), or tap a square. %s at a statue: call its monster. %s / %s: the look. %s: cheats" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east"), UiTheme.key_text(&"world_run"), UiTheme.key_text(&"world_interact"), UiTheme.key_text(&"world_look"), UiTheme.key_text(&"world_look_back"), UiTheme.key_text(&"toggle_cheats")]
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


# ---------------------------------------------------------------- the map

## Look `k` of `LOOKS`: how the figures are set apart.
func _set_look(k: int) -> void:
	_look = k
	for f: Node2D in _followers:
		_style(f)


## The figure `f` and its shadow in the look of now.
func _style(f: Node2D) -> void:
	var look: Dictionary = LOOKS[_look]
	if f is BodyFigure:
		(f as BodyFigure).set_look(look.get("light", false), look.get("line", 0.0), look.get("rim", 0.0))
	var sh: Sprite2D = _followers[f]
	if not sh.has_meta("base"):
		sh.set_meta("base", Vector3(sh.scale.x, sh.scale.y, sh.modulate.a))
	var base: Vector3 = sh.get_meta("base")
	var strong: bool = look.get("shadow", false)
	sh.scale = Vector2(base.x, base.y) * (0.85 if strong else 1.0)
	sh.modulate.a = 1.0 if strong else base.z
	if strong and sh.get_child_count() == 0:          # a darker core, so that the figure stands firm on the ground
		var core := Sprite2D.new()
		core.texture = sh.texture
		core.scale = Vector2(0.6, 0.6)
		sh.add_child(core)
		var core2 := Sprite2D.new()
		core2.texture = sh.texture
		core2.scale = Vector2(0.4, 0.4)
		sh.add_child(core2)
	for n in sh.get_children():
		(n as CanvasItem).visible = strong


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
	var models: Array[StringName] = []
	for id in NxContent.species_ids():
		if BodyFigure.has_model(id):
			models.append(id)
	var squares := _map.squares("Statues")
	for k in mini(models.size(), squares.size()):
		_statue(squares[k], models[k])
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
	_place_player(start[0] if not start.is_empty() else Vector2i.ONE)
	var beside: Array[Vector2i] = _map.squares("Friend")
	_friend_at = beside[0] if not beside.is_empty() else _player_at + Vector2i.RIGHT
	_friend = _figure("", friend)
	_friend.position = _feet(_friend_at)
	_trail = [_friend.position / _t, _pos]
	var next := 0
	for c in _map.squares("Wild"):
		var wild: StringName = papers[next % papers.size()]
		var node := _figure("", wild)
		next += 1
		node.position = _feet(c)
		_wild.append({node = node, at = c, home = c, roams = BodyFigure.has_model(wild),
				heading = _rng.randf() * TAU, strides = 0, rest = _rng.randf_range(0.2, 1.5)})
	if _outside.x >= 0:                       # back from a house: in front of its door, the monster beside
		_place_player(_outside)
		_friend_at = _outside + (Vector2i.RIGHT if _free(_outside + Vector2i.RIGHT) else Vector2i.LEFT)
		_friend.position = _feet(_friend_at)
		_trail = [_friend.position / _t, _pos]
		_outside = Vector2i(-1, -1)


func _place_player(c: Vector2i) -> void:
	_player_at = c
	_pos = _feet(c) / _t
	_player.position = _pos * _t
	_trail = [_pos]


## A statue of `species` on square `c`: a stone plinth with its name; it takes the square.
func _statue(c: Vector2i, species: StringName) -> void:
	_stand_drawn(c, _draw_statue)
	var name := Label.new()
	name.text = NxContent.species(species).display_name
	name.add_theme_font_size_override("font_size", maxi(12, int(_t * 0.17)))
	name.add_theme_color_override("font_color", UiTheme.INK)
	name.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
	name.add_theme_constant_override("outline_size", 6)
	name.size = Vector2(_t * 1.6, _t * 0.3)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.position = _feet(c) + Vector2(-_t * 0.8, _t * 0.12)
	name.z_index = 100                         # above every tree and roof: the name is always readable
	_stage.add_child(name)
	_statues.append({species = species, at = c, node = null})


## Whoever stands beside a statue and presses the key: the one it faces, else any next to it.
func _interact() -> void:
	var pick := -1
	for k in _statues.size():
		var d: Vector2i = _statues[k].at - _player_at
		if d == _facing:
			pick = k
			break
		if pick < 0 and absi(d.x) + absi(d.y) == 1:
			pick = k
	if pick < 0:
		return
	var s: Dictionary = _statues[pick]
	if s.node != null:
		for k in _wild.size():
			if is_same(_wild[k].node, s.node):
				_wild.remove_at(k)
				break
		if _ghost_of.has(s.node):
			_ghost_of[s.node].queue_free()
			_ghost_of.erase(s.node)
		_followers[s.node].queue_free()
		_followers.erase(s.node)
		s.node.queue_free()
		s.node = null
	for d: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
		var c: Vector2i = s.at + d
		if not _free(c) or c == _player_at or c == _friend_at or _level(c) != _level(s.at):
			continue
		var node := _figure("", s.species)
		node.position = _feet(c)
		_wild.append({node = node, at = c, home = c, roams = true,
				heading = _rng.randf() * TAU, strides = 0, rest = _rng.randf_range(0.2, 1.5)})
		s.node = node
		_say("%s appears." % NxContent.species(s.species).display_name)
		return
	_say("No room beside the statue.")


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
	if kind in COVERS:
		_covers.append({sprite = s, foot = holder.position.y + _t * WorldThing.DROP})
	_stage.add_child(holder)
	if kind in BOX_SHADOW:
		_cast(holder.position + Vector2(0, _t * WorldThing.DROP), s)
		_box_shadow(holder.position + Vector2(0, _t * 0.02), Vector2(wide * BOX_SHADOW[kind], 0.8))
	else:
		_shadow(holder.position + Vector2(0, _t * 0.12), wide * SHADOW.get(kind, 0.7))


## Something drawn in code that stands on square `c` and takes it.
func _stand_drawn(c: Vector2i, draw: Callable) -> void:
	var holder := Node2D.new()
	holder.position = _feet(c)
	_taken[c] = true
	var b := Vector2(0.75, 0.45)
	_solids.append(Rect2(holder.position / _t + Vector2(0.06 - b.x / 2.0, 0.18 - b.y), b))
	holder.draw.connect(draw.bind(holder, Vector2(c)))
	_stage.add_child(holder)
	_shadow(holder.position + Vector2(0, _t * 0.12), 0.7)


## The tall grass on square `c`: clumps in front of the lower half of whoever stands there; it blocks nothing.
func _clump(c: Vector2i) -> void:
	var pic: Texture2D = _picture("tallgrass", _map.style_at(c))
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


## A figure: the model of a species, else its paper figure; or the model `name` in `assets/overworld/`, else its
## paper figure `<name>_paper`; without any a figure painted in code.
func _figure(name: String, species: StringName) -> Node2D:
	var f: Node2D
	if species != &"" and BodyFigure.has_model(species):
		f = BodyFigure.create(species, _t * MONSTER_SIZE * SIZES[SPECIES_SIZE.get(species, "medium")], VIEW_PITCH,
				VIEW_YAW, true)
	elif species != &"" and ResourceLoader.exists(SheetFigure.PAPERS % String(species)):
		f = SheetFigure.of_picture(load(SheetFigure.PAPERS % String(species)), true, _t * 1.15)
	elif name != "" and ResourceLoader.exists(MODEL % name):
		f = BodyFigure.of_model(load(MODEL % name), _t * PERSON_SIZE, VIEW_PITCH, VIEW_YAW, true)
	elif name != "" and ResourceLoader.exists(ART % (name + "_paper")):
		f = SheetFigure.of_picture(load(ART % (name + "_paper")), true, _t * 1.25)
	else:
		f = PaperDoll.new()
		(f as PaperDoll).square = _t
	_stage.add_child(f)
	var size: float = SIZES[SPECIES_SIZE.get(species, "medium")] if species != &"" else 1.0
	_followers[f] = _shadow(Vector2.ZERO, SHADOW_PERSON if name != "" else SHADOW_MONSTER * size)
	_style(f)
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
	_route.clear()
	_fly_at = _pos
	_say("Free flight: %s %s %s %s, faster with %s" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east"), UiTheme.key_text(&"world_run")] if on else "Free flight ends.")


## The view of the free flight moves, kept inside the map.
func _fly(delta: float) -> void:
	var dir := Input.get_vector(&"world_west", &"world_east", &"world_north", &"world_south")
	var speed := FLY_SPEED * (RUN if Input.is_action_pressed(&"world_run") else 1.0)
	_fly_at = (_fly_at + dir * speed * delta).clamp(Vector2.ZERO, Vector2(_map.size()))


# ---------------------------------------------------------------- walking

func _process(delta: float) -> void:
	_world.position = _world.position.lerp(_camera(), minf(1.0, delta * 9.0))
	if _flying:
		_fly(delta)
		for f: Node2D in _followers:
			_followers[f].position = f.position
		_roam(delta)
		_show_ghosts()
		return
	for f: Node2D in _followers:
		_followers[f].position = f.position
	_roam(delta)
	_show_ghosts()
	_met_clock -= delta
	var dir := Input.get_vector(&"world_west", &"world_east", &"world_north", &"world_south")
	if dir != Vector2.ZERO:
		_route.clear()
	elif not _route.is_empty():
		var to := _feet(_route[0]) / _t
		if _pos.distance_to(to) < 0.08:
			_route.pop_front()
		else:
			dir = (to - _pos).normalized()
	if dir == Vector2.ZERO:
		_walk_clock = 0.0
	else:
		_walk(dir, delta)
	_follow(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"world_look_back") or event.is_action_pressed(&"world_look"):
		var back := event.is_action_pressed(&"world_look_back")
		_set_look((_look + (LOOKS.size() - 1 if back else 1)) % LOOKS.size())
		_say("Look %d of %d: %s" % [_look + 1, LOOKS.size(), LOOKS[_look].name])
		get_viewport().set_input_as_handled()
		return
	if _flying:
		return
	if event.is_action_pressed(&"world_interact"):
		_interact()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"world_walk") and event is InputEventMouse:
		var c := Vector2i((((event as InputEventMouse).position - _world.position) / _t).floor())
		_route = _way(_player_at, c)
		get_viewport().set_input_as_handled()


func _camera() -> Vector2:
	var view := get_viewport_rect().size
	var size := Vector2(_map.size()) * _t
	var at := view / 2.0 - (_fly_at * _t if _flying else _player.position)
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
		var cover := Rect2()
		for c in _covers:
			if f.position.y < c.foot:
				var r: Rect2 = c.sprite.get_global_transform() * c.sprite.get_rect()
				if r.intersects(box):
					cover = r.intersection(box)
					break
		if not _ghost_of.has(f):
			var g := Sprite2D.new()
			var mat := ShaderMaterial.new()
			if not _art.has("ghost"):
				var sh := Shader.new()
				sh.code = GHOST_SHADER
				_art["ghost"] = sh
			mat.shader = _art["ghost"]
			mat.set_shader_parameter("tone", GHOST)
			g.material = mat
			g.texture = pic.texture
			_ghosts.add_child(g)
			_ghost_of[f] = g
		var ghost: Sprite2D = _ghost_of[f]
		ghost.visible = cover.size != Vector2.ZERO
		if ghost.visible:
			ghost.global_transform = pic.get_global_transform()
			(ghost.material as ShaderMaterial).set_shader_parameter("rect", Vector4(cover.position.x, cover.position.y, cover.size.x, cover.size.y))


## The tamer walks freely in `dir` for `delta` seconds: through a door into its house, into a wild monster, or
## as far as its feet find room, sliding along what stops it and round the corners of stairs.
func _walk(dir: Vector2, delta: float) -> void:
	var main := Vector2i(int(signf(dir.x)), 0) if absf(dir.x) > absf(dir.y) else Vector2i(0, int(signf(dir.y)))
	if main != _facing or _walk_clock <= 0.0:
		_player.face(dir)
	_facing = main
	var run := RUN if Input.is_action_pressed(&"world_run") else 1.0
	var step := dir * SPEED * run * delta
	if step.y < 0.0 and _doors.has(Vector2i((_pos + Vector2(0, FOOT.position.y + step.y)).floor())):
		_outside = _player_at
		get_tree().change_scene_to_file(INTERIOR_SCENE)
		return
	for w in _wild:
		var at: Vector2 = w.node.position / _t
		if at.distance_to(_pos + step) < 0.55 and at.distance_to(_pos + step) < at.distance_to(_pos):
			_route.clear()
			if _met_clock <= 0.0:
				w.node.face(_pos - at)
				w.node.cast()
				_say("A wild monster! Here the battle would begin.")
				_met_clock = 1.5
			return
	var was := _pos
	if _fits(_pos + Vector2(step.x, 0)):
		_pos.x += step.x
	if _fits(_pos + Vector2(0, step.y)):
		_pos.y += step.y
	elif step.x == 0.0:                       # stopped going up or down: slide towards the middle of the square
		var mid := floorf(_pos.x) + 0.5
		var nudge := clampf(mid - _pos.x, -absf(step.y), absf(step.y))
		if _fits(_pos + Vector2(nudge, step.y)):
			_pos += Vector2(nudge, step.y)
	if _pos == was:
		_walk_clock = 0.0
		return
	_player_at = Vector2i(_pos.floor())
	_player.position = _pos * _t
	_walk_clock -= delta
	if _walk_clock <= 0.0:
		_player.walk(STEP_TIME / run)
		_walk_clock = STEP_TIME / run
	if _trail.is_empty() or _trail[-1].distance_to(_pos) > 0.04:
		_trail.append(_pos)


## Whether the tamer's feet have room at `p`: every square under them free and on its level, or a step of the
## stairs from the square it stands on.
func _fits(p: Vector2) -> bool:
	var here := _player_at
	for corner: Vector2 in [FOOT.position, FOOT.position + Vector2(FOOT.size.x, 0), FOOT.end,
			FOOT.position + Vector2(0, FOOT.size.y)]:
		var c := Vector2i((p + corner).floor())
		if c == here:
			continue
		if _blocked.has(c) or not _map.inside(c):
			return false
		if _level(c) != _level(here) and not (absi(c.x - here.x) + absi(c.y - here.y) == 1 and _passes(here, c)):
			return false
	var feet := Rect2(p + FOOT.position, FOOT.size)
	var now := Rect2(_pos + FOOT.position, FOOT.size)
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
		_friend.walk(STEP_TIME)
		_friend_walk_clock = STEP_TIME


func _move(node: Node2D, from: Vector2i, to: Vector2i) -> void:
	if from == to:
		return
	node.face(Vector2(to - from))
	node.walk(STEP_TIME)
	create_tween().tween_property(node, "position", _feet(to), STEP_TIME)


## The shortest way over free squares, without the first one; empty when there is none.
func _way(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _blocked.has(to) or from == to:
		return out
	var came := {from: from}
	var open: Array[Vector2i] = [from]
	while not open.is_empty() and not came.has(to):
		var c: Vector2i = open.pop_front()
		for d: Vector2i in DIRS.values():
			var n := c + d
			if not came.has(n) and not _blocked.has(n) and not _taken.has(n) and _map.inside(n) and _passes(c, n):
				came[n] = c
				open.append(n)
	if not came.has(to):
		return out
	var c := to
	while c != from:
		out.push_front(c)
		c = came[c]
	return out


## Now and then a wild paper figure takes a step, never far from where it lives. A model roams (`_roam`).
func _wander() -> void:
	for w in _wild:
		if w.roams or _rng.randf() > 0.45:
			continue
		var d: Vector2i = DIRS.values()[_rng.randi_range(0, 3)]
		var to: Vector2i = w.at + d
		if not _free(to) or not _passes(w.at, to) or to == _player_at or to == _friend_at or absi(to.x - w.home.x) > 2 or absi(to.y - w.home.y) > 1:
			continue
		_move(w.node, w.at, to)
		w.at = to


## A wild model walks freely over the map, not from square to square: a few strides in a row, each a little off
## the way of the last, then it rests and goes on another way. A stride that would end where something stands
## turns it aside. `at` is the square its feet are on: there the tamer meets it.
func _roam(delta: float) -> void:
	for w in _wild:
		if not w.roams:
			continue
		w.rest -= delta
		if w.rest > 0.0:
			continue
		if w.strides <= 0:
			w.strides = _rng.randi_range(2, 5)
			w.heading += _rng.randf_range(-1.8, 1.8)
			w.rest = _rng.randf_range(0.7, 2.4)
			continue
		w.strides -= 1
		var from: Vector2 = w.node.position
		var to := from
		var found := false
		for attempt in 6:
			to = from + Vector2.from_angle(w.heading) * _t * STRIDE
			if _room_at(to, w):
				found = true
				break
			w.heading += _rng.randf_range(0.9, 2.2) * (1.0 if _rng.randf() < 0.5 else -1.0)
		if not found:
			w.rest = 0.6
			continue
		w.heading += _rng.randf_range(-0.45, 0.45)
		w.node.face(to - from)
		w.node.walk(STRIDE_TIME)
		var even: bool = w.node.body.walks_evenly()      # its strides flow into one another, without a halt between
		var move := create_tween().tween_property(w.node, "position", to, STRIDE_TIME)
		if not even:
			move.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		w.at = Vector2i((to / _t).floor())
		w.rest = STRIDE_TIME + (0.0 if even else _rng.randf_range(0.0, 0.22))


## Whether the roaming monster `w` has room to stand with its feet at `p`: nothing that blocks under its body, and
## neither the tamer, its monster nor another wild one on that square.
func _room_at(p: Vector2, w: Dictionary) -> bool:
	var level := _level(w.at)
	for off: Vector2 in [Vector2(-0.32, 0), Vector2(0.32, 0), Vector2(0, -0.3), Vector2(0, 0.2)]:
		var under := Vector2i(((p + off * _t) / _t).floor())
		if _blocked.has(under) or _taken.has(under) or _level(under) != level or _map.ground_at(under) == "=":
			return false
	var c := Vector2i((p / _t).floor())
	if c == _player_at or c == _friend_at:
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

## The picture `name` in the style `style` of the map, else the game's.
func _picture(name: String, style := 0) -> Texture2D:
	var key := "%s@%d" % [name, style]
	if not _art.has(key):
		_art[key] = WorldMap.picture(name, style)
	return _art[key]


## A number between 0 and 1 that belongs to a square and stays.
func _dice(c: Vector2, k: int) -> float:
	return fposmod(sin(c.x * 12.9898 + c.y * 78.233 + k * 37.719) * 43758.5453, 1.0)


## The grounds of the whole map as one rectangle, drawn by the shader of the map (`WorldMap.ground_material`).
func _lay_ground() -> ColorRect:
	var g := ColorRect.new()
	g.material = _map.ground_material()
	g.size = Vector2(_map.size()) * _t
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g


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
	_shadows.add_child(lean)


## A shape cut from paper: its pale edge, its colour, its ink line.
func _cut(n: Node2D, points: PackedVector2Array, colour: Color, edge := true) -> void:
	if edge:
		var closed := points.duplicate()
		closed.append(points[0])
		n.draw_polyline(closed, EDGE, _t * 0.13, true)
	n.draw_colored_polygon(points, colour)
	var line := points.duplicate()
	line.append(points[0])
	n.draw_polyline(line, UiTheme.INK, maxf(2.5, _t * 0.03), true)


func _draw_statue(n: Node2D, _seed: Vector2) -> void:
	var t := _t
	_cut(n, PackedVector2Array([Vector2(-t * 0.36, t * 0.12), Vector2(-t * 0.3, -t * 0.16), Vector2(t * 0.3, -t * 0.16), Vector2(t * 0.36, t * 0.12)]), Color(0.6, 0.58, 0.54))
	_cut(n, PackedVector2Array([Vector2(-t * 0.26, -t * 0.16), Vector2(-t * 0.24, -t * 0.62), Vector2(t * 0.24, -t * 0.62), Vector2(t * 0.26, -t * 0.16)]), Color(0.72, 0.7, 0.66))
	n.draw_circle(Vector2(0, -t * 0.4), t * 0.1, UiTheme.CINNABAR)
	n.draw_arc(Vector2(0, -t * 0.4), t * 0.1, 0.0, TAU, 20, UiTheme.INK, 2.5, true)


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
