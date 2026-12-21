class_name InnerWorld
extends Control
## The tamer's inner world, a first build: a piece of land the tamer lays out alone. It is reached with `inner_world`
## (or the pause menu) from the map and from a house and left the same way, back to where the tamer was.
## The land is the child `Map` of `inner_world.tscn` (`WorldMap`: its `Ground` sets the size and the grass it starts
## with, `Start` the tamer's square), laid out in the editor; what the tamer changes is kept in `SAVE` and laid over
## it. The bar at the bottom chooses what is laid: a ground (`GROUNDS`) painted square by square with `inner_place`,
## or a building (`BUILDINGS`, placeholders without a function, each once); `inner_remove` takes a building away.
## Without a choice the tamer walks, as outside (`Walker`). Nobody else comes here.

const SAVE := "user://inner_world.cfg"
const PERSON_MODEL := "res://overworld/player/tamer.glb"
## The grounds that can be laid: the column of their tile in `Ground` (`WorldMap.GROUNDS`) and their name.
const GROUNDS: Array[Dictionary] = [
	{id = "grass", tile = 0, name = "Grass"},
	{id = "path", tile = 2, name = "Path"},
	{id = "water", tile = 3, name = "Water"},
]
## The buildings, placeholders: their squares and colour, drafts.
const BUILDINGS: Array[Dictionary] = [
	{id = "upgrades", name = "Monster Upgrades", size = Vector2i(3, 2), color = Color(0.55, 0.42, 0.62)},
	{id = "cauldron", name = "Pill Cauldron", size = Vector2i(2, 2), color = Color(0.36, 0.55, 0.38)},
	{id = "forge", name = "Smithing Forge", size = Vector2i(2, 2), color = Color(0.66, 0.38, 0.27)},
]
## Room kept free for the bar at the top and the one at the bottom, in pixels.
const BARS := 150.0

## The scene left for the inner world, entered again when it is left.
static var back := "res://overworld/world/world_demo.tscn"

var _t := 64.0
var _map: WorldMap
var _ground_layer: TileMapLayer
var _world: Node2D
var _ground: ColorRect
var _stage: Node2D
var _cursor: Node2D
var _player: Node2D
var _walker: Walker
var _pause: PauseMenu
var _note: Label
var _note_serial := 0
## What the bar has chosen: "" (walk), a ground id or a building id.
var _tool := ""
var _tool_buttons := {}
var _painting := false
## Each {id, at: Vector2i (its upper left square), node}.
var _buildings: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper := CanvasLayer.new()
	paper.layer = -1
	paper.add_child(UiTheme.paper_rect())
	add_child(paper)
	_map = $Map
	_map.visible = false
	_ground_layer = _map.get_node("Ground")
	var n := Vector2(_map.size())
	var view := get_viewport_rect().size
	_t = floorf(minf(view.x / (n.x + 1.0), (view.y - BARS) / (n.y + 0.5)))
	_world = Node2D.new()
	_world.position = ((view - n * _t) / 2.0).floor() + Vector2(0, 10)
	add_child(_world)
	_ground = ColorRect.new()
	_ground.size = n * _t
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(_ground)
	var edge := Node2D.new()
	edge.draw.connect(func() -> void: edge.draw_rect(Rect2(Vector2.ZERO, n * _t), UiTheme.INK, false, 3.0))
	_world.add_child(edge)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	_cursor = Node2D.new()
	_cursor.z_index = 5
	_cursor.draw.connect(_draw_cursor)
	_world.add_child(_cursor)
	_load()
	_ground.material = _map.ground_material()
	_player = BodyFigure.of_model(load(PERSON_MODEL), _t * WorldMeasure.PERSON_SIZE, WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
	_stage.add_child(_player)
	_walker = Walker.new(_player, _fits)
	var start: Array[Vector2i] = _map.squares("Start")
	_walker.pos = Walker.feet_of(_free_square(start[0] if not start.is_empty() else Vector2i.ZERO))
	_player.position = _walker.pos * _t
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.add_entry("Leave the inner world", _leave)
	_build_ui()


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
	var hint := Label.new()
	hint.text = "The inner world. Choose below what to lay, then %s; %s takes a building away. Nothing chosen: walk with %s %s %s %s." % [
			UiTheme.key_text(&"inner_place"), UiTheme.key_text(&"inner_remove"), UiTheme.key_text(&"world_north"),
			UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east")]
	_outline(hint)
	top.add_child(hint)
	var bottom := HBoxContainer.new()
	bottom.theme = theme
	bottom.add_theme_constant_override("separation", 10)
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -64
	bottom.offset_bottom = -10
	ui.add_child(bottom)
	var label := Label.new()
	label.text = "Grounds:"
	_outline(label)
	bottom.add_child(label)
	for g in GROUNDS:
		_tool_button(bottom, g.id, g.name)
	var label2 := Label.new()
	label2.text = "   Buildings:"
	_outline(label2)
	bottom.add_child(label2)
	for b in BUILDINGS:
		_tool_button(bottom, b.id, b.name)
	_note = Label.new()
	_note.theme = theme
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_note.offset_top = -110
	_note.offset_bottom = -76
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outline(_note)
	_note.visible = false
	ui.add_child(_note)
	_sync_buttons()


func _tool_button(parent: Control, id: String, text: String) -> void:
	var b := Button.new()
	b.text = text
	b.toggle_mode = true
	b.custom_minimum_size = Vector2(0, 48)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void:
		_tool = "" if _tool == id else id
		_sync_buttons())
	parent.add_child(b)
	_tool_buttons[id] = b


## The buttons show the choice; a building that stands cannot be chosen again.
func _sync_buttons() -> void:
	for id: String in _tool_buttons:
		var b: Button = _tool_buttons[id]
		b.set_pressed_no_signal(id == _tool)
		b.disabled = _building_def(id) != {} and _standing(id) != {}
	_cursor.queue_redraw()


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
	get_tree().create_timer(2.2).timeout.connect(func() -> void:
		if serial == _note_serial:
			_note.visible = false)


# ---------------------------------------------------------------- input

func _process(delta: float) -> void:
	_cursor.queue_redraw()
	if _painting:
		_lay_ground(_hovered())
	var dir := _walker.wanted()
	if dir != Vector2.ZERO and _walker.walk(dir, delta):
		_player.position = _walker.pos * _t


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inner_world"):
		get_viewport().set_input_as_handled()
		_leave()
		return
	elif event.is_action_pressed(&"inner_place") and _tool != "":
		if _building_def(_tool) != {}:
			_place_building(_tool, _corner(_tool, _hovered()))
		else:
			_painting = true
	elif event.is_action_released(&"inner_place"):
		_painting = false
	elif event.is_action_pressed(&"inner_remove"):
		_remove_building(_hovered())
	elif event.is_action_pressed(&"world_walk") and event is InputEventMouse and _tool == "":
		_walker.route = Walker.way(_walker.square(), _hovered(), func(_a: Vector2i, b: Vector2i) -> bool: return _walkable(b)) if _walkable(_hovered()) else []
	else:
		return
	get_viewport().set_input_as_handled()


## The square under the pointer.
func _hovered() -> Vector2i:
	return Vector2i((_world.get_local_mouse_position() / _t).floor())


# ---------------------------------------------------------------- grounds and buildings

## Lays the chosen ground on `c`; water never under the tamer or a building.
func _lay_ground(c: Vector2i) -> void:
	var g := _ground_def(_tool)
	if g == {} or not _map.inside(c) or _ground_layer.get_cell_atlas_coords(c).x == g.tile:
		return
	if g.id == "water" and (_building_at(c) != {} or _tamer_on(Rect2i(c, Vector2i.ONE))):
		return
	_ground_layer.set_cell(c, 0, Vector2i(g.tile, 0))
	_ground.material = _map.ground_material()
	_save()


## The upper left square of building `id` with its middle under `c`.
func _corner(id: String, c: Vector2i) -> Vector2i:
	var s: Vector2i = _building_def(id).size
	return c - Vector2i((s.x - 1) / 2, s.y - 1)


## Whether building `id` may stand with its upper left square at `at`: inside, on no water, on no other building,
## not on the tamer, and not yet standing.
func _fits_building(id: String, at: Vector2i) -> bool:
	var r := Rect2i(at, _building_def(id).size)
	if not Rect2i(Vector2i.ZERO, _map.size()).encloses(r) or _tamer_on(r) or _standing(id) != {}:
		return false
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if _map.ground_at(Vector2i(x, y)) == "~" or _building_at(Vector2i(x, y)) != {}:
				return false
	return true


func _place_building(id: String, at: Vector2i, quiet := false) -> void:
	if not _fits_building(id, at):
		if not quiet:
			_say("It does not fit there.")
		return
	var b := {id = id, at = at, node = _building_node(id, at)}
	_buildings.append(b)
	_stage.add_child(b.node)
	if not quiet:
		_tool = ""
		_sync_buttons()
		_save()


func _remove_building(c: Vector2i) -> void:
	var b := _building_at(c)
	if b == {}:
		return
	b.node.queue_free()
	_buildings.erase(b)
	_sync_buttons()
	_save()


## A placeholder: a block on its squares with its name, its front wall towards the viewer; its origin at its foot,
## so that it sorts with the figures.
func _building_node(id: String, at: Vector2i) -> Node2D:
	var def := _building_def(id)
	var size := Vector2(def.size) * _t
	var wall := _t * 0.55
	var holder := Node2D.new()
	holder.position = Vector2(at.x, at.y + def.size.y) * _t
	var color: Color = def.color
	holder.draw.connect(func() -> void:
		var roof := Rect2(Vector2(0, -size.y - wall * 0.5), Vector2(size.x, size.y - wall * 0.5))
		var front := Rect2(Vector2(0, -wall), Vector2(size.x, wall))
		holder.draw_rect(Rect2(Vector2(_t * 0.08, -_t * 0.1), Vector2(size.x, _t * 0.18)), Color(0, 0, 0, 0.18))
		holder.draw_rect(front, color.darkened(0.35))
		holder.draw_rect(roof, color)
		holder.draw_rect(roof, UiTheme.INK, false, 3.0)
		holder.draw_rect(front, UiTheme.INK, false, 3.0))
	var l := Label.new()
	l.text = def.name
	l.theme = theme
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = Vector2(4, -size.y - wall * 0.5)
	l.size = Vector2(size.x - 8, size.y - wall * 0.5)
	l.add_theme_color_override("font_color", UiTheme.PAPER_LIGHT)
	l.add_theme_color_override("font_outline_color", UiTheme.INK)
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(l)
	return holder


## The frame of what would be laid under the pointer: light where it may lie, red where it may not.
func _draw_cursor() -> void:
	if _tool == "":
		return
	var c := _hovered()
	var r := Rect2i(c, Vector2i.ONE)
	var ok := _map.inside(c)
	if _building_def(_tool) != {}:
		r = Rect2i(_corner(_tool, c), _building_def(_tool).size)
		ok = _fits_building(_tool, r.position)
	var color := Color(1, 1, 0.85, 0.9) if ok else Color(0.85, 0.15, 0.1, 0.9)
	var box := Rect2(Vector2(r.position) * _t, Vector2(r.size) * _t)
	_cursor.draw_rect(box, Color(color, 0.18))
	_cursor.draw_rect(box, color, false, 4.0)


func _ground_def(id: String) -> Dictionary:
	for g in GROUNDS:
		if g.id == id:
			return g
	return {}


func _building_def(id: String) -> Dictionary:
	for b in BUILDINGS:
		if b.id == id:
			return b
	return {}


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


# ---------------------------------------------------------------- walking

## Whether square `c` is on the land, no water and under no building.
func _walkable(c: Vector2i) -> bool:
	return _map.inside(c) and _map.ground_at(c) != "~" and _building_at(c) == {}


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
	var feet := Walker.box(_walker.pos)
	return Rect2(r).intersects(feet)


## `c` if the tamer may stand on it, else the nearest square it may.
func _free_square(c: Vector2i) -> Vector2i:
	var best := c
	var dist := INF
	for y in _map.size().y:
		for x in _map.size().x:
			var s := Vector2i(x, y)
			if _walkable(s) and Vector2(s - c).length() < dist:
				dist = Vector2(s - c).length()
				best = s
	return best


# ---------------------------------------------------------------- keeping

## Lays what was kept over the land of the scene: the ground of every square, then the buildings.
func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) != OK:
		return
	var grounds: Dictionary = cfg.get_value("land", "grounds", {})
	for c: Vector2i in grounds:
		var g := _ground_def(str(grounds[c]))
		if g != {} and _map.inside(c):
			_ground_layer.set_cell(c, 0, Vector2i(g.tile, 0))
	for b: Dictionary in cfg.get_value("land", "buildings", []):
		if _building_def(str(b.get("id", ""))) != {}:
			_place_building(str(b.id), b.get("at", Vector2i.ZERO), true)


func _save() -> void:
	var grounds := {}
	for y in _map.size().y:
		for x in _map.size().x:
			var c := Vector2i(x, y)
			for g in GROUNDS:
				if g.tile == _ground_layer.get_cell_atlas_coords(c).x:
					grounds[c] = g.id
	var cfg := ConfigFile.new()
	cfg.set_value("land", "grounds", grounds)
	cfg.set_value("land", "buildings", _buildings.map(func(b: Dictionary) -> Dictionary: return {id = b.id, at = b.at}))
	cfg.save(SAVE)
