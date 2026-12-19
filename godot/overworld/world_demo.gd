extends Control
## A look at an overworld seen from above, as in Pokémon: a small map to walk, with a monster that follows and
## wild monsters as paper figures. It is a picture to judge the look by: no rule of the overworld lives here, and
## walking into a wild monster only says so. The grounds are pictures laid by a shader (`_lay_ground`); every thing
## that stands is drawn in code until a picture of it lies in `assets/overworld/` (`ART`, the names in `_art`).
## Two regions meet on the map: the meadow and the mountains (`MOUNTAIN_FROM`).

const MENU_SCENE := "res://game/menu.tscn"
const INTERIOR_SCENE := "res://overworld/interior_demo.tscn"
## The square the tamer stands on when it comes out of a house: in front of the door it went in by.
static var _outside := Vector2i(-1, -1)
const ART := "res://assets/overworld/%s.png"
const MODEL := "res://assets/overworld/%s.glb"
## The size of a person's model, as a figure of so many squares: the tamer stands about 1.4 squares high.
const PERSON_SIZE := 1.7
const STEP_TIME := 0.24
const STRIDE := 0.62             # squares a roaming monster covers in one stride
const STRIDE_TIME := 0.5
## Squares of the map the window shows from top to bottom.
const ROWS_SEEN := 8.5
## Squares one picture of a ground lies over, each way.
const GROUND_SPAN := 2.0
## The grounds, laid by `GROUND_SHADER` from the pictures `ground_grass` (the base tile), `ground_path`, `ground_water`,
## and in the mountains `mountain_ground`, `mountain_path`, `mountain_water`.
const GROUND_SHADER := "res://overworld/ground.gdshader"
## Tall grass: two clumps a square, `CLUMP_WIDE` squares wide, their feet so far down the square, the one behind
## the other.
const CLUMP_WIDE := 1.25
const CLUMP_FEET: Array[Vector2] = [Vector2(0.3, 0.5), Vector2(0.58, 0.97)]
## The species shown: every one that has a paper figure, in turn.
const FALLBACK: StringName = &"cragboar"

## `.` grass, `:` tall grass, `,` path, `~` water, `T` tree, `o` bush, `R` rock, `=` stairs up a rise, `S` sign, `H`
## the upper left square of a house of 3 × 2 squares (the other five are `h`), `P` the player, `F` its monster, `W` a
## wild monster. Each row is meadow up to the column `MOUNTAIN_FROM` names, mountains from there on.
const MAP: Array[String] = [
	"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
	"T....T....::::::....TT........T.....T.::::.T",
	"T.........::W:::.........o........=...:W:::T",
	"T..Hhh....::::::....~~~~......R.......::::.T",
	"T..hhh.....::W:....~~~~~~..............=...T",
	"T...,..S..........~~~~~~~........~~~~..,...T",
	"T...,,,,,,,,,,,,,,,,,,~~~.......~~~~~~.,R..T",
	"T.o.....PF....,....~~,~~.........~~~~..,T..T",
	"T.............,.....~,~.......T......,,,...T",
	"TT....R.......,......,...............,.Hhh.T",
	"T....RR....T..,..::::,:::.....::.....,.hhh.T",
	"T.......=..TT.,..::::,W::....:W:.....,,,,..T",
	"T..:::::....T.,..::::,:::.....::..o..,..S..T",
	"T..::W::......,,,,,,,,,,,,,,,,,,,,,,,,.....T",
	"T..:::::..o............Hhh....T............T",
	"T.....................Shhh.......R.....T...T",
	"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
]
const MOUNTAIN_FROM: Array[int] = [28, 28, 28, 29, 29, 28, 28, 28, 28, 29, 29, 28, 28, 28, 28, 29, 29]
## The regions after the meadow: a picture `<region>_<thing>` stands in for `<thing>` on its squares, the meadow's
## picture where it has none.
const MOUNTAIN := "mountain_"
## Rises: each lifts the ground it covers one step, and rises on rises make terraces; a rise on a rise comes after it,
## at most eight. The square below a step's lower edge is its face, which nobody crosses but by stairs (`=`); its other
## edges are steep too.
const RISES: Array[Rect2i] = [Rect2i(30, 0, 13, 4), Rect2i(33, 0, 5, 2), Rect2i(6, 9, 5, 2)]
## Squares over which the grounds of one region fade into the next.
const BORDER_WIDE := 3.0
## How many squares wide a picture stands: the name of the picture, else of the thing.
## How wide the soft shadow under a standing thing lies, as a share of its width; a thing not named takes 0.7.
const SHADOW := {"tree": 0.6, "sign": 0.5}
## A thing with straight walls lies on a soft box instead, so wide a share of its width and 0.8 squares deep.
const BOX_SHADOW := {"house": 0.9}
## and casts its outline, so much lower than itself and leaning so far (radians) to the right.
const CAST_HEIGHT := 0.55
const CAST_LEAN := 0.75
## Squares wide the shadow under a figure: a person, a monster.
const SHADOW_PERSON := 0.55
const SHADOW_MONSTER := 0.8
const WIDE := {"tree": 1.9, "bush": 0.95, "rock": 1.0, "sign": 0.9, "house": 3.0, "mountain_tree": 1.35, "mountain_bush": 1.0, "mountain_rock": 0.95}
## Statues of the species that have a model, one each, in turn: they stand on plain meadow squares in rows
## `STATUE_ROWS` apart, every `STATUE_GAP` squares (`_statue_squares`). Pressing `world_interact` beside one lets
## that monster appear on a free square next to it (a second press replaces it).
const STATUE_ROWS: Array[int] = [8, 10, 12, 14, 6]
const STATUE_GAP := 2
const DIRS := {&"world_north": Vector2i(0, -1), &"world_south": Vector2i(0, 1), &"world_west": Vector2i(-1, 0), &"world_east": Vector2i(1, 0)}

const TALL := Color(0.36, 0.58, 0.36)
const LEAF := Color(0.2, 0.47, 0.36)
const EDGE := Color(0.98, 0.96, 0.92)          # the pale paper edge of everything that is cut out

var _t := 96.0
var _world: Node2D
var _ground: ColorRect
var _shadows: Node2D                       # every shadow, under all that stands
var _stage: Node2D
var _followers := {}                       # figure -> its shadow, which goes where it goes
var _shadow_pic: Texture2D
var _art := {}
var _blocked := {}
var _doors := {}                          # square -> true: the middle of a house's front row, entered from below                         # square -> true: nothing walks there
var _player: Node2D
var _player_at := Vector2i.ZERO
var _friend: Node2D
var _friend_at := Vector2i.ZERO
## Each {node, at, home}.
var _wild: Array[Dictionary] = []
## Each {species, at, node}: the statue's square and the monster it has called.
var _statues: Array[Dictionary] = []
var _facing := Vector2i(0, 1)
var _moving := false
var _route: Array[Vector2i] = []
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
	_world = Node2D.new()
	add_child(_world)
	_ground = _lay_ground()
	_world.add_child(_ground)
	_shadows = Node2D.new()
	_world.add_child(_shadows)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	_build()
	_build_ui()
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
	hint.text = "Walk: %s %s %s %s, or tap a square. %s at a statue: call its monster" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east"), UiTheme.key_text(&"world_interact")]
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

func _kind(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "T"
	return MAP[c.y][c.x]


## The prefix of the region square `c` lies in: "" for the meadow.
func _region(c: Vector2i) -> String:
	var y := clampi(c.y, 0, MOUNTAIN_FROM.size() - 1)
	return MOUNTAIN if c.x >= MOUNTAIN_FROM[y] else ""


## How many steps up square `c` lies: the rises over it.
func _level(c: Vector2i) -> int:
	var n := 0
	for r in RISES:
		if r.has_point(Vector2i(c.x, clampi(c.y, 0, MAP.size() - 1))):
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
	return _kind(foot) == "=" and a.x == b.x and absi(_level(a) - _level(b)) == 1


## The picture of `thing` on square `c`: that of its region, else the meadow's.
func _art_name(c: Vector2i, thing: String) -> String:
	var own := _region(c) + thing
	return own if ResourceLoader.exists(ART % own) else thing


## The ground of a square: a wild monster stands in tall grass, everything else that stands on grass.
func _ground_of(c: Vector2i) -> String:
	var k := _kind(c)
	if k in [".", ":", ",", "~"]:
		return k
	if k == "=":
		return ","
	return ":" if k == "W" else "."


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
	var squares := _statue_squares()
	for k in mini(models.size(), squares.size()):
		_statue(squares[k], models[k])
	var next := 0
	for y in MAP.size():
		for x in MAP[y].length():
			var c := Vector2i(x, y)
			if _ground_of(c) == ":":
				_clump(c)
			if _face(c) and MAP[y][x] != "=":
				_blocked[c] = true
			match MAP[y][x]:
				"~":
					_blocked[c] = true
				"T":
					_stand(c, "tree", _draw_tree)
				"o":
					_stand(c, "bush", _draw_bush)
				"R":
					_stand(c, "rock", _draw_rock)
				"S":
					_stand(c, "sign", _draw_sign)
				"H":
					for dy in 2:
						for dx in 3:
							_blocked[c + Vector2i(dx, dy)] = true
					_doors[c + Vector2i(1, 1)] = true
					_stand(c + Vector2i(1, 1), "house", _draw_house)
				"P":
					_player_at = c
					_player = _figure("tamer", &"")
					_player.position = _feet(c)
				"F":
					_friend_at = c
					_friend = _figure("", friend)
					_friend.position = _feet(c)
				"W":
					var wild: StringName = papers[next % papers.size()]
					var node := _figure("", wild)
					next += 1
					node.position = _feet(c)
					_wild.append({node = node, at = c, home = c, roams = BodyFigure.has_model(wild),
							heading = _rng.randf() * TAU, strides = 0, rest = _rng.randf_range(0.2, 1.5)})
	if _outside.x >= 0:                       # back from a house: in front of its door, the monster beside
		_player_at = _outside
		_player.position = _feet(_outside)
		_friend_at = _outside + (Vector2i.RIGHT if _free(_outside + Vector2i.RIGHT) else Vector2i.LEFT)
		_friend.position = _feet(_friend_at)
		_outside = Vector2i(-1, -1)


## The squares the statues may take: plain meadow grass on the lowest level, left of the mountains, not next to
## the tamer's start, with a free square beside them.
func _statue_squares() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in STATUE_ROWS:
		for x in range(2, MOUNTAIN_FROM[y] - 1, STATUE_GAP):
			var c := Vector2i(x, y)
			if _kind(c) == "." and _level(c) == 0 and _kind(c + Vector2i.DOWN) == "." and absi(x - 8) + absi(y - 7) > 2:
				out.append(c)
	return out


## A statue of `species` on square `c`: a stone plinth with its name; it takes the square.
func _statue(c: Vector2i, species: StringName) -> void:
	_stand(c, "statue", _draw_statue)
	var name := Label.new()
	name.text = NxContent.species(species).display_name
	name.add_theme_font_size_override("font_size", maxi(12, int(_t * 0.17)))
	name.add_theme_color_override("font_color", UiTheme.INK)
	name.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
	name.add_theme_constant_override("outline_size", 6)
	name.size = Vector2(_t * 1.6, _t * 0.3)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.position = _feet(c) + Vector2(-_t * 0.8, _t * 0.12)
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


## Something that stands on square `c` and takes it: the picture of the `thing` in its region if there is one,
## `WIDE` squares wide with its foot on the square, else what `draw` paints.
func _stand(c: Vector2i, thing: String, draw: Callable) -> void:
	_blocked[c] = true
	var holder := Node2D.new()
	holder.position = _feet(c)
	var name := _art_name(c, thing)
	var wide: float = WIDE.get(name, WIDE.get(thing, 1.0))
	if ResourceLoader.exists(ART % name):
		var looks: Array[String] = [name]          # more looks of a thing: `<name>_2.png`, `<name>_3.png`, ...
		while ResourceLoader.exists(ART % ("%s_%d" % [name, looks.size() + 1])):
			looks.append("%s_%d" % [name, looks.size() + 1])
		var s := Sprite2D.new()
		s.texture = load(ART % looks[int(_dice(Vector2(c), 5) * looks.size()) % looks.size()])
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.scale = Vector2.ONE * _t * wide / s.texture.get_width()
		s.position = Vector2(0, _t * 0.18 - s.texture.get_height() * s.scale.y / 2.0)
		holder.add_child(s)
		if thing in BOX_SHADOW:
			_cast(holder.position + Vector2(0, _t * 0.18), s)
	else:
		holder.draw.connect(draw.bind(holder, Vector2(c)))
	_stage.add_child(holder)
	if thing in BOX_SHADOW:
		_box_shadow(holder.position + Vector2(0, _t * 0.02), Vector2(wide * BOX_SHADOW[thing], 0.8))
	else:
		_shadow(holder.position + Vector2(0, _t * 0.12), wide * SHADOW.get(thing, 0.7))


## The tall grass on square `c`: clumps in front of the lower half of whoever stands there; it blocks nothing.
func _clump(c: Vector2i) -> void:
	var name := _art_name(c, "tallgrass")
	if not ResourceLoader.exists(ART % name):
		return
	var pic: Texture2D = _picture(name)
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
		f = BodyFigure.create(species, _t * 1.15)
	elif species != &"" and ResourceLoader.exists(SheetFigure.PAPERS % String(species)):
		f = SheetFigure.of_picture(load(SheetFigure.PAPERS % String(species)), true, _t * 1.15)
	elif name != "" and ResourceLoader.exists(MODEL % name):
		f = BodyFigure.of_model(load(MODEL % name), _t * PERSON_SIZE)
	elif name != "" and ResourceLoader.exists(ART % (name + "_paper")):
		f = SheetFigure.of_picture(load(ART % (name + "_paper")), true, _t * 1.25)
	else:
		f = PaperDoll.new()
		(f as PaperDoll).square = _t
	_stage.add_child(f)
	_followers[f] = _shadow(Vector2.ZERO, SHADOW_PERSON if name != "" else SHADOW_MONSTER)
	f.face(Vector2(0, 1), true)
	return f


# ---------------------------------------------------------------- walking

func _process(delta: float) -> void:
	_world.position = _world.position.lerp(_camera(), minf(1.0, delta * 9.0))
	for f: Node2D in _followers:
		_followers[f].position = f.position
	_roam(delta)
	if _moving:
		return
	for action: StringName in DIRS:
		if Input.is_action_pressed(action):
			_route.clear()
			_step(DIRS[action])
			return
	if not _route.is_empty():
		_step(_route.pop_front() - _player_at)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"world_interact"):
		_interact()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"world_walk") and event is InputEventMouse:
		var c := Vector2i(((event as InputEventMouse).position - _world.position) / _t)
		_route = _way(_player_at, c)
		get_viewport().set_input_as_handled()


func _camera() -> Vector2:
	var view := get_viewport_rect().size
	var size := Vector2(MAP[0].length(), MAP.size()) * _t
	var at := view / 2.0 - _player.position
	return Vector2(clampf(at.x, minf(0.0, view.x - size.x), 0.0), clampf(at.y, minf(0.0, view.y - size.y), 0.0))


func _wild_at(c: Vector2i) -> int:
	for k in _wild.size():
		if _wild[k].at == c:
			return k
	return -1


func _free(c: Vector2i) -> bool:
	return not _blocked.has(c) and _wild_at(c) < 0


func _step(d: Vector2i) -> void:
	var to := _player_at + d
	if _doors.has(to) and d == Vector2i.UP:
		_outside = _player_at
		get_tree().change_scene_to_file(INTERIOR_SCENE)
		return
	_facing = d
	_player.face(Vector2(d))
	var met := _wild_at(to)
	if met >= 0:
		_route.clear()
		var w: Dictionary = _wild[met]
		w.node.face(Vector2(-d))
		w.node.cast()
		_say("A wild monster! Here the battle would begin.")
		_moving = true
		get_tree().create_timer(0.5).timeout.connect(func() -> void: _moving = false)
		return
	if not _free(to) or not _passes(_player_at, to):
		_route.clear()
		return
	_moving = true
	_move(_friend, _friend_at, _player_at)
	_friend_at = _player_at
	_move(_player, _player_at, to)
	_player_at = to
	get_tree().create_timer(STEP_TIME).timeout.connect(func() -> void: _moving = false)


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
			if not came.has(n) and not _blocked.has(n) and _kind(n) != "T" and _passes(c, n):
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
		if _blocked.has(under) or _level(under) != level or _kind(under) == "=":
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

func _picture(name: String) -> Texture2D:
	if not _art.has(name):
		_art[name] = load(ART % name) if ResourceLoader.exists(ART % name) else null
	return _art[name]


## A number between 0 and 1 that belongs to a square and stays.
func _dice(c: Vector2, k: int) -> float:
	return fposmod(sin(c.x * 12.9898 + c.y * 78.233 + k * 37.719) * 43758.5453, 1.0)


## The grounds of the whole map as one rectangle: `GROUND_SHADER` lays the base tile, paths and water from a map
## of one pixel per square and makes every transition.
func _lay_ground() -> ColorRect:
	var size := Vector2i(MAP[0].length(), MAP.size())
	var map := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var stairs := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var k := _ground_of(Vector2i(x, y))
			var far := clampf((x - MOUNTAIN_FROM[y] + 0.5) / BORDER_WIDE + 0.5, 0.0, 1.0)
			map.set_pixel(x, y, Color(1.0 if k == "," else 0.0, 1.0 if k == "~" else 0.0, far))
			stairs.set_pixel(x, y, Color(1.0 if _kind(Vector2i(x, y)) == "=" else 0.0, 0.0, 0.0))
	var mat := ShaderMaterial.new()
	mat.shader = load(GROUND_SHADER)
	mat.set_shader_parameter("grass_tex", _picture("ground_grass"))
	mat.set_shader_parameter("path_tex", _picture("ground_path"))
	mat.set_shader_parameter("water_tex", _picture("ground_water"))
	for part in ["grass", "path", "water"]:                 # the mountains: their own grounds, else the meadow's
		var own: String = MOUNTAIN + ("ground" if part == "grass" else part)
		mat.set_shader_parameter(part + "2_tex", _picture(own) if _picture(own) != null else _picture("ground_" + part))
	mat.set_shader_parameter("map_tex", ImageTexture.create_from_image(map))
	mat.set_shader_parameter("stairs_tex", ImageTexture.create_from_image(stairs))
	var rises := PackedVector4Array()                       # the shader takes at most eight
	for r in RISES:
		rises.append(Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	rises.resize(8)
	mat.set_shader_parameter("rises", rises)
	mat.set_shader_parameter("rise_count", RISES.size())
	var ledge := _picture("ledge") if _picture("ledge") != null else _picture(MOUNTAIN + "ledge")
	mat.set_shader_parameter("ledge_tex", ledge)
	mat.set_shader_parameter("ledge2_tex", _picture(MOUNTAIN + "ledge") if _picture(MOUNTAIN + "ledge") != null else ledge)
	mat.set_shader_parameter("squares", Vector2(size))
	mat.set_shader_parameter("span", GROUND_SPAN)
	var g := ColorRect.new()
	g.material = mat
	g.size = Vector2(size) * _t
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


func _blob(centre: Vector2, r: Vector2, seed: Vector2, bumps := 9) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in bumps * 3:
		var a := TAU * i / (bumps * 3)
		var wob := 1.0 + 0.1 * sin(a * bumps + _dice(seed, 3) * TAU) + 0.05 * _dice(seed, i)
		pts.append(centre + Vector2(cos(a) * r.x, sin(a) * r.y) * wob)
	return pts


func _draw_tree(n: Node2D, seed: Vector2) -> void:
	var t := _t
	var h := 1.0 + 0.2 * _dice(seed, 1)
	_cut(n, PackedVector2Array([Vector2(-t * 0.1, 0.1 * t), Vector2(-t * 0.07, -t * 0.6), Vector2(t * 0.07, -t * 0.6), Vector2(t * 0.1, 0.1 * t)]), Color(0.42, 0.29, 0.2))
	_cut(n, _blob(Vector2(0, -t * 0.95 * h), Vector2(t * 0.62, t * 0.66 * h), seed), LEAF.lerp(TALL, _dice(seed, 2) * 0.6))
	_cut(n, _blob(Vector2(-t * 0.12, -t * 1.12 * h), Vector2(t * 0.3, t * 0.26), seed + Vector2(3, 1), 6), LEAF.lightened(0.18), false)


func _draw_bush(n: Node2D, seed: Vector2) -> void:
	_cut(n, _blob(Vector2(0, -_t * 0.22), Vector2(_t * 0.4, _t * 0.3), seed, 7), TALL)
	for i in 3:
		n.draw_circle(Vector2((_dice(seed, i) - 0.5) * _t * 0.5, -_t * (0.15 + 0.2 * _dice(seed, i + 4))), _t * 0.035, UiTheme.CINNABAR)


func _draw_rock(n: Node2D, seed: Vector2) -> void:
	var t := _t
	_cut(n, PackedVector2Array([Vector2(-t * 0.42, t * 0.1), Vector2(-t * 0.36, -t * 0.3), Vector2(-t * 0.1, -t * 0.52), Vector2(t * 0.26, -t * 0.42), Vector2(t * 0.44, -t * 0.08), Vector2(t * 0.38, t * 0.1)]), Color(0.56, 0.54, 0.5))
	n.draw_polyline(PackedVector2Array([Vector2(-t * 0.1, -t * 0.52), Vector2(-t * 0.02, -t * 0.2), Vector2(t * 0.2, -t * 0.05)]), Color(UiTheme.INK, 0.6), 2.0, true)


func _draw_statue(n: Node2D, _seed: Vector2) -> void:
	var t := _t
	_cut(n, PackedVector2Array([Vector2(-t * 0.36, t * 0.12), Vector2(-t * 0.3, -t * 0.16), Vector2(t * 0.3, -t * 0.16), Vector2(t * 0.36, t * 0.12)]), Color(0.6, 0.58, 0.54))
	_cut(n, PackedVector2Array([Vector2(-t * 0.26, -t * 0.16), Vector2(-t * 0.24, -t * 0.62), Vector2(t * 0.24, -t * 0.62), Vector2(t * 0.26, -t * 0.16)]), Color(0.72, 0.7, 0.66))
	n.draw_circle(Vector2(0, -t * 0.4), t * 0.1, UiTheme.CINNABAR)
	n.draw_arc(Vector2(0, -t * 0.4), t * 0.1, 0.0, TAU, 20, UiTheme.INK, 2.5, true)


func _draw_sign(n: Node2D, _seed: Vector2) -> void:
	var t := _t
	_cut(n, PackedVector2Array([Vector2(-t * 0.04, t * 0.1), Vector2(-t * 0.04, -t * 0.3), Vector2(t * 0.04, -t * 0.3), Vector2(t * 0.04, t * 0.1)]), Color(0.42, 0.29, 0.2))
	_cut(n, PackedVector2Array([Vector2(-t * 0.3, -t * 0.28), Vector2(-t * 0.3, -t * 0.62), Vector2(t * 0.3, -t * 0.62), Vector2(t * 0.3, -t * 0.28)]), Color(0.78, 0.62, 0.38))
	for i in 2:
		n.draw_line(Vector2(-t * 0.2, -t * (0.52 - 0.12 * i)), Vector2(t * 0.2, -t * (0.52 - 0.12 * i)), UiTheme.INK, 2.5, true)


## A house of 3 × 2 squares; its node stands on the middle of its front row.
func _draw_house(n: Node2D, _seed: Vector2) -> void:
	var t := _t
	var w := t * 1.38
	_cut(n, PackedVector2Array([Vector2(-w, t * 0.22), Vector2(-w, -t * 0.95), Vector2(w, -t * 0.95), Vector2(w, t * 0.22)]), Color(0.9, 0.85, 0.74))
	_cut(n, PackedVector2Array([Vector2(-w - t * 0.22, -t * 0.82), Vector2(-w + t * 0.25, -t * 1.75), Vector2(w - t * 0.25, -t * 1.75), Vector2(w + t * 0.22, -t * 0.82)]), UiTheme.CINNABAR.darkened(0.1))
	for i in 5:
		var y := -t * (0.98 + 0.16 * i)
		var k := (y + t * 0.82) / (-t * 0.93)
		n.draw_line(Vector2(-w - t * 0.22 + (t * 0.47) * k, y), Vector2(w + t * 0.22 - (t * 0.47) * k, y), Color(UiTheme.INK, 0.45), 2.0, true)
	_cut(n, PackedVector2Array([Vector2(-t * 0.22, t * 0.22), Vector2(-t * 0.22, -t * 0.5), Vector2(t * 0.22, -t * 0.5), Vector2(t * 0.22, t * 0.22)]), Color(0.36, 0.25, 0.18), false)
	for side: float in [-1.0, 1.0]:
		var c := Vector2(side * t * 0.82, -t * 0.4)
		_cut(n, PackedVector2Array([c + Vector2(-t * 0.2, t * 0.18), c + Vector2(-t * 0.2, -t * 0.18), c + Vector2(t * 0.2, -t * 0.18), c + Vector2(t * 0.2, t * 0.18)]), Color(0.95, 0.83, 0.5), false)
		n.draw_line(c + Vector2(0, -t * 0.18), c + Vector2(0, t * 0.18), UiTheme.INK, 2.0, true)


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
