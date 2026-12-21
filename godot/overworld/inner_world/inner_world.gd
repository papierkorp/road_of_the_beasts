class_name InnerWorld
extends Control
## The tamer's inner world, a second build (docs/inner_world/inner_world.md): land grown by pieces, grounds, arrays
## that lay zones, homes of 8 squares with a monster each, landmarks and two buildings. Everything is laid for free,
## to try the layout; nothing has an effect yet. Reached with `inner_world` (or the pause menu) from the map and from
## a house and left the same way, back to where the tamer was.
## The land the world starts with is the child `Map` of `inner_world.tscn`, laid out in the editor: its `Ground`
## (`inner_tiles.tres`, a tile per ground of `GROUNDS`) says which squares are land, `Start` the tamer's square.
## What the tamer changes is kept in `SAVE` and laid over it. The bar at the bottom chooses what is laid;
## `inner_place` lays it, `inner_remove` takes away what is under the pointer, `inner_rotate` turns a piece of land.
## Without a choice the tamer walks, as outside (`Walker`). Nobody else comes here.

const SAVE := "user://inner_world.cfg"
## The version of what is kept; an older one is not read.
const SAVE_VERSION := 2
const PERSON_MODEL := "res://overworld/player/tamer.glb"
## Pixels of a square before the whole land is scaled into view.
const T := 64.0
## Room kept free for the bar at the top and the one at the bottom, in pixels.
const BARS := 170.0
## Squares round the land kept in view, so that a piece can be laid beside it.
const MARGIN := 5
## The grounds, by the column of their tile in `Ground`: four plain ones, then one for each Kin.
const GROUNDS: Array[Dictionary] = [
	{id = "garden", name = "Garden grass", kin = &""},
	{id = "path", name = "Path", kin = &""},
	{id = "paving", name = "Paving", kin = &""},
	{id = "gravel", name = "Gravel", kin = &""},
	{id = "water", name = "Water", kin = &"kin_aquatic"},
	{id = "cliff", name = "Cliff rock", kin = &"kin_winged"},
	{id = "scree", name = "Scree", kin = &"kin_stone"},
	{id = "soil", name = "Flower soil", kin = &"kin_flora"},
	{id = "heath", name = "Heath in bloom", kin = &"kin_swarm"},
	{id = "forest", name = "Forest floor", kin = &"kin_beast"},
	{id = "sand", name = "Warm sand", kin = &"kin_scaled"},
	{id = "moss", name = "Mist moss", kin = &"kin_spirit"},
]
## The column of water in `GROUNDS`: nobody walks on it, nothing stands on it.
const WATER := 4
## The zones an array can lay: the eight Elements and two other kinds; their tint over the land.
const ZONES: Array[Dictionary] = [
	{id = "fire", name = "Fire", element = &"elem_fire", color = Color(0.95, 0.35, 0.15)},
	{id = "water", name = "Water", element = &"elem_water", color = Color(0.2, 0.45, 0.95)},
	{id = "wood", name = "Wood", element = &"elem_wood", color = Color(0.25, 0.75, 0.25)},
	{id = "earth", name = "Earth", element = &"elem_earth", color = Color(0.75, 0.55, 0.25)},
	{id = "metal", name = "Metal", element = &"elem_metal", color = Color(0.85, 0.88, 0.95)},
	{id = "wind", name = "Wind", element = &"elem_wind", color = Color(0.55, 0.9, 0.8)},
	{id = "thunder", name = "Thunder", element = &"elem_thunder", color = Color(0.75, 0.45, 0.95)},
	{id = "shadow", name = "Shadow", element = &"elem_shadow", color = Color(0.15, 0.1, 0.3)},
	{id = "time", name = "Time", element = &"", color = Color(0.95, 0.85, 0.35)},
	{id = "seclusion", name = "Seclusion", element = &"", color = Color(0.95, 0.7, 0.85)},
]
## The sides of an array's rectangle, in squares, drafts.
const ARRAY_MIN := 3
const ARRAY_MAX := 8
## The squares of a home.
const HOME_SIZE := 8
## The landmark of each Kin, 2 x 2.
const LANDMARKS: Array[Dictionary] = [
	{id = "kin_flora", name = "Ancient Spirit Tree", color = Color(0.3, 0.55, 0.25)},
	{id = "kin_winged", name = "Cliff Aerie", color = Color(0.6, 0.65, 0.75)},
	{id = "kin_stone", name = "Rock Arch", color = Color(0.5, 0.45, 0.4)},
	{id = "kin_aquatic", name = "Spring Basin", color = Color(0.3, 0.5, 0.75)},
	{id = "kin_swarm", name = "Hive Mound", color = Color(0.8, 0.65, 0.3)},
	{id = "kin_beast", name = "Den under Roots", color = Color(0.45, 0.32, 0.2)},
	{id = "kin_spirit", name = "Stone Gate Shrine", color = Color(0.7, 0.75, 0.85)},
	{id = "kin_scaled", name = "Sunning Stones", color = Color(0.8, 0.6, 0.4)},
]
## The buildings, placeholders without a function, each once.
const BUILDINGS: Array[Dictionary] = [
	{id = "furnace", name = "Alchemy Furnace", size = Vector2i(2, 2), color = Color(0.66, 0.36, 0.27)},
	{id = "forge", name = "Forge", size = Vector2i(2, 2), color = Color(0.45, 0.48, 0.55)},
]
## A piece of land: cells of CELL x CELL squares, between these many.
const PIECE_CELLS := Vector2i(4, 8)
const CELL := 2

## The scene left for the inner world, entered again when it is left.
static var back := "res://overworld/world/world_demo.tscn"

var _ground_layer: TileMapLayer
var _world: Node2D
var _overlay: Node2D
var _stage: Node2D
var _cursor: Node2D
var _player: Node2D
var _walker: Walker
var _pause: PauseMenu
var _note: Label
var _info: Label
var _tool_label: Label
var _offers_box: HBoxContainer
var _species_menu: PopupMenu
var _note_serial := 0
var _rng := RandomNumberGenerator.new()
## What is chosen: {kind: "" (walk) | "land" | "ground" | "array" | "home" | "landmark" | "building", id}.
var _tool := {kind = "", id = ""}
var _painting := false
## An array begun: its first corner, or (-1, -1).
var _array_from := Vector2i(-1, -1)
## The three pieces offered, each an Array of cells (Vector2i); the one chosen, and how often it is turned.
var _offers: Array = []
var _offer := -1
var _turns := 0
## Each {id, at: Vector2i (its upper left square), node}.
var _buildings: Array[Dictionary] = []
## Each {zone: id of ZONES, rect: Rect2i, nodes: its four anchors}.
var _arrays: Array[Dictionary] = []
## Each {squares: Array[Vector2i], species: StringName, node, roam: Dictionary (Roamer state) or {}}.
var _homes: Array[Dictionary] = []
## Each {kin, at: Vector2i (upper left), node}.
var _landmarks: Array[Dictionary] = []
## The home whose monster is being chosen.
var _choosing := -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()
	var paper := CanvasLayer.new()
	paper.layer = -1
	paper.add_child(UiTheme.paper_rect())
	add_child(paper)
	_world = Node2D.new()
	add_child(_world)
	var map: Node2D = $Map
	_ground_layer = map.get_node("Ground")
	map.reparent(_world, false)
	_overlay = Node2D.new()
	_overlay.draw.connect(_draw_overlay)
	_world.add_child(_overlay)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	_cursor = Node2D.new()
	_cursor.z_index = 5
	_cursor.draw.connect(_draw_cursor)
	_world.add_child(_cursor)
	_player = BodyFigure.of_model(load(PERSON_MODEL), T * WorldMeasure.PERSON_SIZE, WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
	_stage.add_child(_player)
	_load()
	_walker = Walker.new(_player, _fits)
	var start: Node2D = map.get_node_or_null("Start")
	var at := Vector2i((start.position / T).floor()) if start != null else Vector2i.ZERO
	_walker.pos = Walker.feet_of(_free_square(at))
	_player.position = _walker.pos * T
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.add_entry("Leave the inner world", _leave)
	for i in 3:
		_offers.append(_new_piece())
	_build_ui()
	_fit_view()


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var top := HBoxContainer.new()
	top.theme = theme
	top.position = Vector2(14, 12)
	top.add_theme_constant_override("separation", 12)
	ui.add_child(top)
	var leave := Button.new()
	leave.text = "Leave (%s)" % UiTheme.key_text(&"inner_world")
	leave.custom_minimum_size = Vector2(110, 48)
	leave.pressed.connect(_leave)
	top.add_child(leave)
	var menu := Button.new()
	menu.text = "Menu (%s)" % UiTheme.key_text(&"pause")
	menu.custom_minimum_size = Vector2(110, 48)
	menu.pressed.connect(_pause.open)
	top.add_child(menu)
	_tool_label = Label.new()
	_outline(_tool_label)
	top.add_child(_tool_label)
	_info = Label.new()
	_info.theme = theme
	_info.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_info.offset_left = -640
	_info.offset_right = -16
	_info.offset_top = 70
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outline(_info)
	ui.add_child(_info)
	var bottom := HBoxContainer.new()
	bottom.theme = theme
	bottom.add_theme_constant_override("separation", 10)
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -64
	bottom.offset_bottom = -10
	ui.add_child(bottom)
	_tool_button(bottom, "Walk", "", "")
	_tool_button(bottom, "Land", "land", "")
	_tool_menu(bottom, "Grounds", "ground", GROUNDS.map(func(g: Dictionary) -> Array:
		return [g.id, g.name + ("" if g.kin == &"" else "  (%s)" % _kin_name(g.kin))]))
	_tool_menu(bottom, "Arrays", "array", ZONES.map(func(z: Dictionary) -> Array: return [z.id, z.name]))
	_tool_button(bottom, "Home", "home", "")
	_tool_menu(bottom, "Landmarks", "landmark", LANDMARKS.map(func(l: Dictionary) -> Array:
		return [l.id, "%s  (%s)" % [l.name, _kin_name(l.id)]]))
	_tool_menu(bottom, "Buildings", "building", BUILDINGS.map(func(b: Dictionary) -> Array: return [b.id, b.name]))
	_offers_box = HBoxContainer.new()
	_offers_box.theme = theme
	_offers_box.add_theme_constant_override("separation", 12)
	_offers_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_offers_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_offers_box.offset_top = -170
	_offers_box.offset_bottom = -74
	ui.add_child(_offers_box)
	_note = Label.new()
	_note.theme = theme
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_note.offset_top = 76
	_note.offset_bottom = 110
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outline(_note)
	_note.visible = false
	ui.add_child(_note)
	_species_menu = PopupMenu.new()
	_species_menu.theme = theme
	_species_menu.max_size = Vector2i(760, 640)
	_species_menu.id_pressed.connect(_species_chosen)
	ui.add_child(_species_menu)
	_sync_tool()


func _tool_button(parent: Control, text: String, kind: String, id: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 48)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: _choose(kind, id))
	parent.add_child(b)


## A button that opens a list; each entry [id, text] chooses that tool.
func _tool_menu(parent: Control, text: String, kind: String, entries: Array) -> void:
	var b := MenuButton.new()
	b.text = text + " ▾"
	b.flat = false
	b.custom_minimum_size = Vector2(0, 48)
	b.focus_mode = Control.FOCUS_NONE
	var pop := b.get_popup()
	pop.theme = theme
	for i in entries.size():
		pop.add_item(entries[i][1], i)
	pop.id_pressed.connect(func(i: int) -> void: _choose(kind, entries[i][0]))
	parent.add_child(b)


func _choose(kind: String, id: String) -> void:
	_tool = {kind = kind, id = id}
	_array_from = Vector2i(-1, -1)
	_painting = false
	if kind == "land" and _offer < 0:
		_offer = 0
	_sync_tool()


## The label of the chosen tool and the pieces offered.
func _sync_tool() -> void:
	var text := "Walk: %s %s %s %s or a click." % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"),
			UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east")]
	var place := UiTheme.key_text(&"inner_place")
	match _tool.kind:
		"land":
			text = "Land: choose a piece below; %s lays it touching the land, %s turns it." % [place, UiTheme.key_text(&"inner_rotate")]
		"ground":
			text = "Ground: %s, held, paints %s." % [place, _ground_def(_tool.id).name]
		"array":
			text = "Array of %s: %s on one corner, then on the opposite one (%d to %d squares a side)." % [
					_zone_def(_tool.id).name, place, ARRAY_MIN, ARRAY_MAX]
		"home":
			text = "Home: %s on a Kin's ground or an Element's zone marks 8 squares; on a home, choose its monster." % place
		"landmark":
			text = "Landmark: %s lays the %s on a home without one." % [place, _landmark_def(_tool.id).name]
		"building":
			text = "Building: %s lays the %s." % [place, _building_def(_tool.id).name]
	_tool_label.text = text + "  %s takes away." % UiTheme.key_text(&"inner_remove")
	for c in _offers_box.get_children():
		c.queue_free()
	_offers_box.visible = _tool.kind == "land"
	if _tool.kind == "land":
		for i in _offers.size():
			_offers_box.add_child(_offer_button(i))
	_cursor.queue_redraw()


## A button showing piece `i` of the offer.
func _offer_button(i: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(110, 90)
	b.focus_mode = Control.FOCUS_NONE
	b.toggle_mode = true
	b.button_pressed = i == _offer
	b.pressed.connect(func() -> void:
		_offer = i
		_turns = 0
		_sync_tool())
	var cells: Array = _offers[i]
	b.draw.connect(func() -> void:
		var r := _cells_rect(cells)
		var u := minf(minf(80.0 / r.size.x, 70.0 / r.size.y), 18.0)
		var o := (b.size - Vector2(r.size) * u) / 2.0
		for c: Vector2i in cells:
			var box := Rect2(o + Vector2(c - r.position) * u, Vector2(u, u))
			b.draw_rect(box, Color(0.55, 0.72, 0.40))
			b.draw_rect(box, UiTheme.INK, false, 2.0))
	return b


func _outline(l: Label) -> void:
	l.add_theme_color_override("font_color", UiTheme.INK)
	l.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
	l.add_theme_constant_override("outline_size", 8)


func _leave() -> void:
	_save()
	get_tree().change_scene_to_file(back)


func _say(text: String) -> void:
	_note.text = text
	_note.visible = true
	_note_serial += 1
	var serial := _note_serial
	get_tree().create_timer(2.4).timeout.connect(func() -> void:
		if serial == _note_serial:
			_note.visible = false)


## Scales the land, with room round it, into the view between the bars.
func _fit_view() -> void:
	var r := _ground_layer.get_used_rect().grow(MARGIN)
	var view := get_viewport_rect().size
	var s := minf(minf(view.x / (r.size.x * T), (view.y - BARS) / (r.size.y * T)), 1.2)
	_world.scale = Vector2(s, s)
	_world.position = ((view - Vector2(r.size) * T * s) / 2.0).floor() + Vector2(0, 8) - Vector2(r.position) * T * s
	_overlay.queue_redraw()


# ---------------------------------------------------------------- input

func _process(delta: float) -> void:
	_cursor.queue_redraw()
	_info.text = _info_at(_hovered())
	if _painting:
		_lay_ground(_hovered())
	var dir := _walker.wanted()
	if dir != Vector2.ZERO and _walker.walk(dir, delta):
		_player.position = _walker.pos * T
	for h in _homes:
		if not h.roam.is_empty():
			Roamer.roam(h.roam, delta, _rng, T, func(p: Vector2, _w: Dictionary) -> bool: return _roomy(h, p))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inner_world"):
		get_viewport().set_input_as_handled()
		_leave()
		return
	elif event.is_action_pressed(&"inner_rotate") and _tool.kind == "land":
		_turns = (_turns + 1) % 4
	elif event.is_action_pressed(&"inner_place") and _tool.kind != "":
		_place(_hovered())
	elif event.is_action_released(&"inner_place"):
		_painting = false
	elif event.is_action_pressed(&"inner_remove"):
		_remove(_hovered())
	elif event.is_action_pressed(&"world_walk") and event is InputEventMouse and _tool.kind == "":
		_walker.route = Walker.way(_walker.square(), _hovered(), func(_a: Vector2i, b: Vector2i) -> bool: return _walkable(b)) if _walkable(_hovered()) else []
	else:
		return
	get_viewport().set_input_as_handled()


## The square under the pointer.
func _hovered() -> Vector2i:
	return Vector2i((_world.get_local_mouse_position() / T).floor())


func _place(c: Vector2i) -> void:
	match _tool.kind:
		"land":
			_lay_piece(c)
		"ground":
			_painting = true
		"array":
			if _array_from.x < 0 or _array_from == c:
				if _is_land(c):
					_array_from = c
			else:
				_lay_array(_tool.id, _span(_array_from, c), false)
				_array_from = Vector2i(-1, -1)
		"home":
			var at := _home_at(c)
			if at >= 0:
				_open_species(at)
			else:
				_lay_home(c)
		"landmark":
			_lay_landmark(_tool.id, c, false)
		"building":
			_place_building(_tool.id, _corner(_tool.id, c))


## Takes away what is under `c`: a building, a landmark, an array by an anchor, a home.
func _remove(c: Vector2i) -> void:
	var b := _building_at(c)
	if b != {}:
		b.node.queue_free()
		_buildings.erase(b)
	elif _landmark_at(c) >= 0:
		var i := _landmark_at(c)
		_landmarks[i].node.queue_free()
		_landmarks.remove_at(i)
	elif _anchor_at(c) >= 0:
		var i := _anchor_at(c)
		for n: Node in _arrays[i].nodes:
			n.queue_free()
		_arrays.remove_at(i)
	elif _home_at(c) >= 0:
		var i := _home_at(c)
		var landmark := _landmark_of(i)
		if landmark >= 0:
			_landmarks[landmark].node.queue_free()
			_landmarks.remove_at(landmark)
		if _homes[i].node != null:
			_homes[i].node.queue_free()
		_homes.remove_at(i)
	else:
		return
	_overlay.queue_redraw()
	_save()


## The rectangle of squares from `a` to `b`, both in it.
func _span(a: Vector2i, b: Vector2i) -> Rect2i:
	return Rect2i(a, Vector2i.ONE).merge(Rect2i(b, Vector2i.ONE))


# ---------------------------------------------------------------- land

## A piece of PIECE_CELLS cells grown at random, its cells from (0, 0).
func _new_piece() -> Array:
	var n := _rng.randi_range(PIECE_CELLS.x, PIECE_CELLS.y)
	var cells: Array[Vector2i] = [Vector2i.ZERO]
	while cells.size() < n:
		var from: Vector2i = cells[_rng.randi() % cells.size()]
		var to: Vector2i = from + Walker.DIRS[_rng.randi() % 4]
		if not cells.has(to):
			cells.append(to)
	var r := _cells_rect(cells)
	return cells.map(func(c: Vector2i) -> Vector2i: return c - r.position)


func _cells_rect(cells: Array) -> Rect2i:
	var r := Rect2i(cells[0], Vector2i.ONE)
	for c: Vector2i in cells:
		r = r.merge(Rect2i(c, Vector2i.ONE))
	return r


## The squares the chosen piece, turned, would cover with its middle under square `c`; cells lie on a grid of CELL.
func _piece_squares(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _offer < 0:
		return out
	var cells: Array = _offers[_offer]
	var turned: Array = cells.map(func(p: Vector2i) -> Vector2i:
		var q := p
		for t in _turns:
			q = Vector2i(-q.y, q.x)
		return q)
	var r := _cells_rect(turned)
	var at := Vector2i(floori(c.x / float(CELL)), floori(c.y / float(CELL))) - r.position - r.size / 2
	for p: Vector2i in turned:
		var base: Vector2i = (p + at) * CELL
		for dy in CELL:
			for dx in CELL:
				out.append(base + Vector2i(dx, dy))
	return out


## Whether the squares may become land: none is land yet, and one touches the land by an edge.
func _piece_fits(squares: Array[Vector2i]) -> bool:
	var touches := false
	for s in squares:
		if _is_land(s):
			return false
		for d in Walker.DIRS:
			if _is_land(s + d):
				touches = true
	return touches


func _lay_piece(c: Vector2i) -> void:
	var squares := _piece_squares(c)
	if not _piece_fits(squares):
		_say("A piece must touch the land and lie on none of it.")
		return
	for s in squares:
		_ground_layer.set_cell(s, 0, Vector2i(0, 0))
	_offers[_offer] = _new_piece()
	_turns = 0
	_fit_view()
	_sync_tool()
	_save()


func _is_land(c: Vector2i) -> bool:
	return _ground_layer.get_cell_source_id(c) != -1


## The index of the ground on `c` in GROUNDS, -1 where there is no land.
func _ground_index(c: Vector2i) -> int:
	return _ground_layer.get_cell_atlas_coords(c).x if _is_land(c) else -1


## The Kin whose ground lies on `c`, or empty.
func _kin_on(c: Vector2i) -> StringName:
	var g := _ground_index(c)
	return GROUNDS[g].kin if g >= 0 else &""


## Lays the chosen ground on `c`: not under a home, nor water under what stands or the tamer.
func _lay_ground(c: Vector2i) -> void:
	var g := _ground_def(_tool.id)
	if g == {} or not _is_land(c) or _ground_index(c) == GROUNDS.find(g) or _home_at(c) >= 0:
		return
	if GROUNDS.find(g) == WATER and (_blocked(c) or _tamer_on(Rect2i(c, Vector2i.ONE))):
		return
	_ground_layer.set_cell(c, 0, Vector2i(GROUNDS.find(g), 0))
	_save()


# ---------------------------------------------------------------- arrays and zones

## Lays an array of `zone` over `r`, its anchors on the four corners.
func _lay_array(zone: String, r: Rect2i, quiet: bool) -> void:
	var why := _array_fault(r)
	if why != "":
		if not quiet:
			_say(why)
		return
	var a := {zone = zone, rect = r, nodes = []}
	for c in _corners(r):
		var n := _block_node(Vector2i.ONE, (_zone_def(zone).color as Color).lerp(UiTheme.INK, 0.25), "", c, 0.45)
		a.nodes.append(n)
		_stage.add_child(n)
	_arrays.append(a)
	_overlay.queue_redraw()
	if not quiet:
		_save()


## Why an array cannot lie over `r`, or "".
func _array_fault(r: Rect2i) -> String:
	if mini(r.size.x, r.size.y) < ARRAY_MIN or maxi(r.size.x, r.size.y) > ARRAY_MAX:
		return "An array spans %d to %d squares a side." % [ARRAY_MIN, ARRAY_MAX]
	for a in _arrays:
		if (a.rect as Rect2i).intersects(r):
			return "The zones of two arrays never overlap."
	for c in _corners(r):
		if not _is_land(c) or _blocked(c) or _home_at(c) >= 0 or _ground_index(c) == WATER or _tamer_on(Rect2i(c, Vector2i.ONE)):
			return "An anchor needs a free square of land, outside a home and the water."
	return ""


func _corners(r: Rect2i) -> Array[Vector2i]:
	return [r.position, Vector2i(r.end.x - 1, r.position.y), r.end - Vector2i.ONE, Vector2i(r.position.x, r.end.y - 1)]


## The id of the zone over `c`, or "".
func _zone_at(c: Vector2i) -> String:
	for a in _arrays:
		if (a.rect as Rect2i).has_point(c) and _is_land(c):
			return a.zone
	return ""


func _anchor_at(c: Vector2i) -> int:
	for i in _arrays.size():
		if _corners(_arrays[i].rect).has(c):
			return i
	return -1


# ---------------------------------------------------------------- homes

## The squares of a home that would be marked from `c`: 8 connected free squares of the ground of one Kin and the
## zone of one Element; else of the ground alone; else of the zone alone. Empty where none fits.
func _home_from(c: Vector2i) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	if not _is_land(c) or _blocked(c) or _home_at(c) >= 0:
		return none
	var kin := _kin_on(c)
	var zone := _zone_at(c)
	var element: StringName = _zone_def(zone).element if zone != "" else &""
	var tries: Array[Callable] = []
	if kin != &"" and element != &"":
		tries.append(func(s: Vector2i) -> bool: return _kin_on(s) == kin and _zone_at(s) == zone)
	if kin != &"":
		tries.append(func(s: Vector2i) -> bool: return _kin_on(s) == kin)
	if element != &"":
		tries.append(func(s: Vector2i) -> bool: return _zone_at(s) == zone)
	for ok in tries:
		var found := _gather(c, ok)
		if found.size() == HOME_SIZE:
			return found
	return none


## Up to HOME_SIZE free squares from `c` outward, each touching one before it by an edge and passing `ok`.
func _gather(c: Vector2i, ok: Callable) -> Array[Vector2i]:
	var out: Array[Vector2i] = [c]
	var head := 0
	while head < out.size() and out.size() < HOME_SIZE:
		var s := out[head]
		head += 1
		for d in Walker.DIRS:
			var n := s + d
			if out.size() < HOME_SIZE and not out.has(n) and _is_land(n) and not _blocked(n) and _home_at(n) < 0 and ok.call(n):
				out.append(n)
	return out


func _lay_home(c: Vector2i) -> void:
	var squares := _home_from(c)
	if squares.is_empty():
		_say("A home needs 8 connected free squares of a Kin's ground or of an Element's zone.")
		return
	_homes.append({squares = squares, species = &"", node = null, roam = {}})
	_overlay.queue_redraw()
	_save()
	_open_species(_homes.size() - 1)


func _home_at(c: Vector2i) -> int:
	for i in _homes.size():
		if (_homes[i].squares as Array).has(c):
			return i
	return -1


## The Kin of a home's ground, if all its squares lie on it; else empty.
func _home_kin(h: Dictionary) -> StringName:
	var kin := _kin_on(h.squares[0])
	for s: Vector2i in h.squares:
		if _kin_on(s) != kin:
			return &""
	return kin


## The Element zone of a home, if all its squares lie in it; else "".
func _home_zone(h: Dictionary) -> String:
	var zone := _zone_at(h.squares[0])
	for s: Vector2i in h.squares:
		if _zone_at(s) != zone:
			return ""
	return zone if zone != "" and _zone_def(zone).element != &"" else ""


## The landmark standing on home `i`, or -1.
func _landmark_of(i: int) -> int:
	for n in _landmarks.size():
		if _landmark_home(Rect2i(_landmarks[n].at, Vector2i(2, 2))) == i:
			return n
	return -1


## Opens the list of every species for home `i`, those it fits first.
func _open_species(i: int) -> void:
	_choosing = i
	var h := _homes[i]
	var kin := _home_kin(h)
	var zone := _home_zone(h)
	var element: StringName = _zone_def(zone).element if zone != "" else &""
	var rows: Array = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		rows.append([int(sp.kin == kin) + int(sp.element == element), sp.display_name, sp])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	_species_menu.clear()
	_species_menu.add_item("(empty)", 0)
	for n in rows.size():
		var sp: NxMonster = rows[n][2]
		var marks := ("Kin ✓  " if sp.kin == kin else "") + ("Element ✓" if sp.element == element else "")
		_species_menu.add_item("%s  (%s, %s)  %s" % [sp.display_name, _kin_name(sp.kin), _kin_name(sp.element), marks], n + 1)
		_species_menu.set_item_metadata(n + 1, sp.id)
	_species_menu.position = Vector2i(get_viewport().get_mouse_position()) + Vector2i(12, 12)
	_species_menu.reset_size()
	_species_menu.popup()


func _species_chosen(id: int) -> void:
	if _choosing < 0 or _choosing >= _homes.size():
		return
	var species: StringName = &"" if id == 0 else _species_menu.get_item_metadata(_species_menu.get_item_index(id))
	_set_monster(_homes[_choosing], species)
	_save()


## Lets `species` live in home `h`, on one of its free squares.
func _set_monster(h: Dictionary, species: StringName) -> void:
	if h.node != null:
		h.node.queue_free()
	h.node = null
	h.roam = {}
	h.species = species
	if species == &"":
		return
	var f: Node2D
	var size: float = WorldMeasure.SIZES[WorldMeasure.SPECIES_SIZE.get(species, "medium")]
	if BodyFigure.has_model(species):
		f = BodyFigure.create(species, T * WorldMeasure.MONSTER_SIZE * size, WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
	elif ResourceLoader.exists(SheetFigure.PAPERS % String(species)):
		f = SheetFigure.of_picture(load(SheetFigure.PAPERS % String(species)), true, T * 1.15)
	else:
		f = _block_node(Vector2i.ONE, Color(0.9, 0.85, 0.7), NxContent.species(species).display_name.left(4), Vector2i.ZERO, 0.6)
	_stage.add_child(f)
	var free := _home_free(h)
	var middle: Vector2i = free[free.size() / 2] if not free.is_empty() else h.squares[0]
	f.position = Walker.feet_of(middle) * T
	if f.has_method("face"):
		f.face(Vector2(0, 1), true)
	h.node = f
	if f is BodyFigure:
		h.roam = Roamer.fresh(_rng)
		h.roam.node = f


## The squares of a home not under a landmark.
func _home_free(h: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for s: Vector2i in h.squares:
		if _landmark_at(s) < 0:
			out.append(s)
	return out


## Whether a monster of home `h` may stand at the point `p` (pixels): on a free square of its home.
func _roomy(h: Dictionary, p: Vector2) -> bool:
	var c := Vector2i((p / T).floor())
	return (h.squares as Array).has(c) and _landmark_at(c) < 0


# ---------------------------------------------------------------- landmarks

## Lays the landmark of `kin` with its upper left square at `at`: on squares of exactly one home without one.
func _lay_landmark(kin: String, at: Vector2i, quiet: bool) -> void:
	if not _landmark_ok(at):
		if not quiet:
			_say("A landmark stands on one home without one, on free squares.")
		return
	var home := _landmark_home(Rect2i(at, Vector2i(2, 2)))
	var def := _landmark_def(kin)
	var node := _block_node(Vector2i(2, 2), def.color, def.name, at, 0.7)
	_stage.add_child(node)
	_landmarks.append({kin = kin, at = at, node = node})
	var h: Dictionary = _homes[home]
	if h.node != null and not _roomy(h, h.node.position):
		var free := _home_free(h)
		if not free.is_empty():
			h.node.position = Walker.feet_of(free[0]) * T
	if not quiet:
		_save()


func _landmark_ok(at: Vector2i) -> bool:
	var r := Rect2i(at, Vector2i(2, 2))
	var home := _landmark_home(r)
	if home < 0 or _landmark_of(home) >= 0:
		return false
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			if not _is_land(c) or _blocked(c) or (_home_at(c) >= 0 and _home_at(c) != home) or _tamer_on(Rect2i(c, Vector2i.ONE)):
				return false
	return true


## The one home whose squares rectangle `r` covers, -1 if none or more than one.
func _landmark_home(r: Rect2i) -> int:
	var found := -1
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var i := _home_at(Vector2i(x, y))
			if i >= 0:
				if found >= 0 and found != i:
					return -1
				found = i
	return found


func _landmark_at(c: Vector2i) -> int:
	for i in _landmarks.size():
		if Rect2i(_landmarks[i].at, Vector2i(2, 2)).has_point(c):
			return i
	return -1


# ---------------------------------------------------------------- buildings

## The upper left square of building `id` with its middle under `c`.
func _corner(id: String, c: Vector2i) -> Vector2i:
	var s: Vector2i = _building_def(id).size
	return c - Vector2i((s.x - 1) / 2, s.y - 1)


## Whether building `id` may stand with its upper left square at `at`: on land, on no water, no home, nothing else,
## not on the tamer, and not yet standing.
func _fits_building(id: String, at: Vector2i) -> bool:
	var r := Rect2i(at, _building_def(id).size)
	if _tamer_on(r) or _standing(id) != {}:
		return false
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			if not _is_land(c) or _ground_index(c) == WATER or _blocked(c) or _home_at(c) >= 0:
				return false
	return true


func _place_building(id: String, at: Vector2i, quiet := false) -> void:
	if not _fits_building(id, at):
		if not quiet:
			_say("It does not fit there.")
		return
	var def := _building_def(id)
	var b := {id = id, at = at, node = _block_node(def.size, def.color, def.name, at, 0.55)}
	_buildings.append(b)
	_stage.add_child(b.node)
	if not quiet:
		_save()


## A placeholder block over `size` squares from `at`, with a text, its front wall `wall` squares high; its origin at
## its foot, so that it sorts with the figures.
func _block_node(size: Vector2i, color: Color, text: String, at: Vector2i, wall: float) -> Node2D:
	var px := Vector2(size) * T
	var w := T * wall
	var holder := Node2D.new()
	holder.position = Vector2(at.x, at.y + size.y) * T
	holder.draw.connect(func() -> void:
		var roof := Rect2(Vector2(0, -px.y - w * 0.5), Vector2(px.x, px.y - w * 0.5))
		var front := Rect2(Vector2(0, -w), Vector2(px.x, w))
		holder.draw_rect(Rect2(Vector2(T * 0.08, -T * 0.1), Vector2(px.x, T * 0.18)), Color(0, 0, 0, 0.18))
		holder.draw_rect(front, color.darkened(0.35))
		holder.draw_rect(roof, color)
		holder.draw_rect(roof, UiTheme.INK, false, 3.0)
		holder.draw_rect(front, UiTheme.INK, false, 3.0))
	if text != "":
		var l := Label.new()
		l.text = text
		l.theme = theme
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.position = Vector2(4, -px.y - w * 0.5)
		l.size = Vector2(px.x - 8, px.y - w * 0.5)
		l.add_theme_color_override("font_color", UiTheme.PAPER_LIGHT)
		l.add_theme_color_override("font_outline_color", UiTheme.INK)
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_font_size_override("font_size", 18)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(l)
	return holder


func _standing(id: String) -> Dictionary:
	for b in _buildings:
		if b.id == id:
			return b
	return {}


func _building_at(c: Vector2i) -> Dictionary:
	for b in _buildings:
		if Rect2i(b.at, _building_def(b.id).size).has_point(c):
			return b
	return {}


## Whether something stands on `c`: a building, a landmark or an anchor.
func _blocked(c: Vector2i) -> bool:
	return _building_at(c) != {} or _landmark_at(c) >= 0 or _anchor_at(c) >= 0


# ---------------------------------------------------------------- drawing

## The zones, the homes and the edge of the land, over the grounds.
func _draw_overlay() -> void:
	for a in _arrays:
		var color: Color = _zone_def(a.zone).color
		var r: Rect2i = a.rect
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if _is_land(Vector2i(x, y)):
					_overlay.draw_rect(Rect2(Vector2(x, y) * T, Vector2(T, T)), Color(color, 0.3))
		_overlay.draw_rect(Rect2(Vector2(r.position) * T, Vector2(r.size) * T).grow(-3), Color(color.darkened(0.3), 0.9), false, 4.0)
	for h in _homes:
		_draw_edge(_overlay, h.squares, Color(UiTheme.INK, 0.85), 5.0)
	_draw_edge(_overlay, _ground_layer.get_used_cells(), UiTheme.INK, 3.0)


## The outer edge of a set of squares, drawn on `on`.
func _draw_edge(on: Node2D, squares: Array, color: Color, width: float) -> void:
	var inside := {}
	for s: Vector2i in squares:
		inside[s] = true
	for s: Vector2i in squares:
		for d in Walker.DIRS:
			if not inside.has(s + d):
				var a := (Vector2(s) + Vector2(maxi(d.x, 0), maxi(d.y, 0))) * T
				var b := a + (Vector2(0, T) if d.x != 0 else Vector2(T, 0))
				on.draw_line(a, b, color, width)


## What would be laid under the pointer: light where it may lie, red where it may not.
func _draw_cursor() -> void:
	var c := _hovered()
	var squares: Array[Vector2i] = []
	var ok := false
	match _tool.kind:
		"":
			return
		"land":
			squares = _piece_squares(c)
			ok = _piece_fits(squares)
		"ground":
			squares = [c]
			ok = _is_land(c) and _home_at(c) < 0
		"array":
			var r := Rect2i(c, Vector2i.ONE) if _array_from.x < 0 else _span(_array_from, c)
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					squares.append(Vector2i(x, y))
			ok = _is_land(c) if _array_from.x < 0 else _array_fault(r) == ""
		"home":
			if _home_at(c) >= 0:
				squares.assign(_homes[_home_at(c)].squares)
				ok = true
			else:
				squares = _home_from(c)
				ok = not squares.is_empty()
				if squares.is_empty():
					squares = [c]
		"landmark":
			for y in 2:
				for x in 2:
					squares.append(c + Vector2i(x, y))
			ok = _landmark_ok(c)
		"building":
			var at := _corner(_tool.id, c)
			var size: Vector2i = _building_def(_tool.id).size
			for y in size.y:
				for x in size.x:
					squares.append(at + Vector2i(x, y))
			ok = _fits_building(_tool.id, at)
	var color := Color(1, 1, 0.85, 0.9) if ok else Color(0.85, 0.15, 0.1, 0.9)
	for s in squares:
		_cursor.draw_rect(Rect2(Vector2(s) * T, Vector2(T, T)), Color(color, 0.22))
	_draw_edge(_cursor, squares, color, 4.0)


## What lies on `c`, in words: its ground, its zone, and the home there with how its monster fits.
func _info_at(c: Vector2i) -> String:
	if not _is_land(c):
		return ""
	var g: Dictionary = GROUNDS[_ground_index(c)]
	var text: String = g.name + ("" if g.kin == &"" else " (%s)" % _kin_name(g.kin))
	var zone := _zone_at(c)
	text += "  ·  " + ("%s zone" % _zone_def(zone).name if zone != "" else "no zone")
	var i := _home_at(c)
	if i < 0:
		return text
	var h := _homes[i]
	var kin := _home_kin(h)
	var hz := _home_zone(h)
	text += "\nA home: " + ("%s ground" % _kin_name(kin) if kin != &"" else "no Kin") + ", " + (
			"%s zone" % _zone_def(hz).name if hz != "" else "no Element")
	var l := _landmark_of(i)
	if l >= 0:
		text += "; %s%s" % [_landmark_def(_landmarks[l].kin).name, " ✓" if StringName(_landmarks[l].kin) == kin else ""]
	if h.species == &"":
		return text + "\nNo monster yet."
	var sp := NxContent.species(h.species)
	var element: StringName = _zone_def(hz).element if hz != "" else &""
	return text + "\n%s (%s, %s): Kin %s, Element %s" % [sp.display_name, _kin_name(sp.kin), _kin_name(sp.element),
			"✓" if sp.kin == kin else "✗", "✓" if sp.element == element else "✗"]


# ---------------------------------------------------------------- walking

## Whether the tamer may stand on square `c`: land, no water, nothing standing.
func _walkable(c: Vector2i) -> bool:
	return _is_land(c) and _ground_index(c) != WATER and not _blocked(c)


## Whether the tamer's feet have room at `p`: every square under them walkable.
func _fits(p: Vector2) -> bool:
	var feet := Walker.box(p)
	for corner: Vector2 in [feet.position, Vector2(feet.end.x, feet.position.y), feet.end, Vector2(feet.position.x, feet.end.y)]:
		if not _walkable(Vector2i(corner.floor())):
			return false
	return true


func _tamer_on(r: Rect2i) -> bool:
	if _walker == null:
		return false
	return Rect2(r).intersects(Walker.box(_walker.pos))


## `c` if the tamer may stand on it, else the nearest square it may.
func _free_square(c: Vector2i) -> Vector2i:
	var best := c
	var dist := INF
	for s in _ground_layer.get_used_cells():
		if _walkable(s) and Vector2(s - c).length() < dist:
			dist = Vector2(s - c).length()
			best = s
	return best


# ---------------------------------------------------------------- names

func _kin_name(id: StringName) -> String:
	var t := NxContent.tree(id)
	return t.display_name if t != null else String(id)


func _ground_def(id: String) -> Dictionary:
	for g in GROUNDS:
		if g.id == id:
			return g
	return {}


func _zone_def(id: String) -> Dictionary:
	for z in ZONES:
		if z.id == id:
			return z
	return {}


func _landmark_def(id: String) -> Dictionary:
	for l in LANDMARKS:
		if l.id == id:
			return l
	return {}


func _building_def(id: String) -> Dictionary:
	for b in BUILDINGS:
		if b.id == id:
			return b
	return {}


# ---------------------------------------------------------------- keeping

## Lays what was kept over the land of the scene: the land and its grounds, the arrays, the homes, the landmarks,
## the monsters, the buildings.
func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) != OK or cfg.get_value("land", "version", 0) != SAVE_VERSION:
		return
	var grounds: Dictionary = cfg.get_value("land", "grounds", {})
	if not grounds.is_empty():
		_ground_layer.clear()
	for c: Vector2i in grounds:
		var g := _ground_def(str(grounds[c]))
		if g != {}:
			_ground_layer.set_cell(c, 0, Vector2i(GROUNDS.find(g), 0))
	for a: Dictionary in cfg.get_value("land", "arrays", []):
		if _zone_def(str(a.get("zone", ""))) != {}:
			_lay_array(str(a.zone), a.get("rect", Rect2i()), true)
	for h: Dictionary in cfg.get_value("land", "homes", []):
		var squares: Array[Vector2i] = []
		squares.assign(h.get("squares", []))
		if squares.size() == HOME_SIZE:
			_homes.append({squares = squares, species = &"", node = null, roam = {}})
	for l: Dictionary in cfg.get_value("land", "landmarks", []):
		if _landmark_def(str(l.get("kin", ""))) != {}:
			_lay_landmark(str(l.kin), l.get("at", Vector2i.ZERO), true)
	var monsters: Array = cfg.get_value("land", "monsters", [])
	for i in mini(monsters.size(), _homes.size()):
		if str(monsters[i]) != "" and NxContent.species(StringName(monsters[i])) != null:
			_set_monster(_homes[i], StringName(monsters[i]))
	for b: Dictionary in cfg.get_value("land", "buildings", []):
		if _building_def(str(b.get("id", ""))) != {}:
			_place_building(str(b.id), b.get("at", Vector2i.ZERO), true)
	_overlay.queue_redraw()


func _save() -> void:
	var grounds := {}
	for c in _ground_layer.get_used_cells():
		grounds[c] = GROUNDS[_ground_index(c)].id
	var cfg := ConfigFile.new()
	cfg.set_value("land", "version", SAVE_VERSION)
	cfg.set_value("land", "grounds", grounds)
	cfg.set_value("land", "arrays", _arrays.map(func(a: Dictionary) -> Dictionary: return {zone = a.zone, rect = a.rect}))
	cfg.set_value("land", "homes", _homes.map(func(h: Dictionary) -> Dictionary: return {squares = h.squares}))
	cfg.set_value("land", "monsters", _homes.map(func(h: Dictionary) -> String: return String(h.species)))
	cfg.set_value("land", "landmarks", _landmarks.map(func(l: Dictionary) -> Dictionary: return {kin = l.kin, at = l.at}))
	cfg.set_value("land", "buildings", _buildings.map(func(b: Dictionary) -> Dictionary: return {id = b.id, at = b.at}))
	cfg.save(SAVE)
