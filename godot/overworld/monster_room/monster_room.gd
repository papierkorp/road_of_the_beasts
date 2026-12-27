extends Control
## A room for the monsters of one Kin, to see how they walk about in the overworld: every species of the Kin with a
## model roams the floor, as a wild one does on the map (`world_demo.gd`; its sizes and strides are used here). The
## view follows the one chosen; its name stands under each. The floor and the squares the monsters start on are nodes
## of the scene `monster_room.tscn` (`Room/Floor`, `Room/Spots`), one square being `UNIT` of its units. Nothing in it
## has a rule: it is a picture to judge the models by.

## One square in the units of the scene.
const UNIT := 64.0
## Squares a monster keeps off the edge of the floor, and off another monster.
const MARGIN := 0.6
const SPACE := 0.9

## The Kin the room shows (one of `NxContent.kin_ids`); kept while the scene is left and entered again.
static var kin := &"kin_beast"

var _glide := Glide.new()
var _t := 96.0
var _scale := 1.0                          # pixels of the screen for a unit of the scene
var _room: Node2D
var _pause: PauseMenu
var _floor: ColorRect
var _shadows: Node2D
var _stage: Node2D
var _labels: Node2D
var _ring: Line2D
var _shadow_pic: Texture2D
## Each {species, node, shadow, label, heading, strides, rest, to}.
var _herd: Array[Dictionary] = []
var _selected := 0
var _rng := RandomNumberGenerator.new()
var _kin_buttons := {}                     # Kin -> its button
var _note: Label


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
	_scale = _t / UNIT
	_room = $Room
	_floor = $Room/Floor
	_floor.size *= _scale                    # the floor is drawn in pixels: the scene is not scaled, the figures are
	_shadows = Node2D.new()
	_room.add_child(_shadows)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_room.add_child(_stage)
	_labels = Node2D.new()
	_labels.z_index = 100                    # the names lie over everything
	_room.add_child(_labels)
	_ring = Line2D.new()
	_ring.closed = true
	_ring.width = 3.0
	_ring.default_color = UiTheme.CINNABAR
	for k in 24:
		_ring.add_point(Vector2.from_angle(TAU * k / 24.0) * Vector2(0.5, 0.2) * _t)
	_shadows.add_child(_ring)
	_pause = PauseMenu.new()
	add_child(_pause)
	_build_ui()
	_load_kin(kin)
	_room.position = _camera()


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var bar := HBoxContainer.new()
	bar.theme = theme
	bar.position = Vector2(14, 12)
	bar.add_theme_constant_override("separation", 8)
	ui.add_child(bar)
	var leave := Button.new()
	leave.text = "Menu (%s)" % UiTheme.key_text(&"pause")
	leave.custom_minimum_size = Vector2(110, 48)
	leave.pressed.connect(_pause.open)
	bar.add_child(leave)
	var group := ButtonGroup.new()
	for k in NxContent.kin_ids():
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_NONE         # the keys of the room must not press it
		b.custom_minimum_size = Vector2(0, 48)
		b.text = "%s (%d)" % [_kin_name(k), _species_of(k).size()]
		b.pressed.connect(_load_kin.bind(k))
		bar.add_child(b)
		_kin_buttons[k] = b
	_note = Label.new()
	_note.theme = theme
	_note.add_theme_font_size_override("font_size", 28)
	_note.add_theme_color_override("font_color", UiTheme.TEXT)
	_note.add_theme_color_override("font_outline_color", UiTheme.LACQUER)
	_note.add_theme_constant_override("outline_size", 8)
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_note.offset_bottom = -24
	ui.add_child(_note)


static func _kin_name(k: StringName) -> String:
	return String(k).trim_prefix("kin_").capitalize()


## The species of the Kin `k` that have a model, by name.
static func _species_of(k: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id in NxContent.species_ids():
		if NxContent.species(id).kin == k and BodyFigure.has_model(id):
			out.append(id)
	out.sort_custom(func(a: StringName, b: StringName) -> bool:
		return NxContent.species(a).display_name < NxContent.species(b).display_name)
	return out


## Empties the room and puts the species of the Kin `k` into it, on the squares of `Room/Spots`.
func _load_kin(k: StringName) -> void:
	kin = k
	(_kin_buttons[k] as Button).set_pressed_no_signal(true)
	for w in _herd:
		w.node.queue_free()
		w.shadow.queue_free()
		w.label.queue_free()
	_herd.clear()
	var spots: Array[Vector2] = []
	for m: Marker2D in $Room/Spots.get_children():
		spots.append(m.position * _scale)
	var rect := _walkable()
	var species := _species_of(k)
	for i in species.size():
		var id := species[i]
		var f := BodyFigure.create(NxContent.look(id), _t * WorldMeasure.MONSTER_SIZE * WorldMeasure.SIZES[WorldMeasure.SPECIES_SIZE.get(id, "medium")],
				WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
		_stage.add_child(f)
		f.position = _clamp_in(spots[i % spots.size()] + Vector2(floorf(float(i) / spots.size()), 0) * _t * 0.7, rect)
		f.face(Vector2(0, 1), true)
		var shadow := _shadow(WorldMeasure.SHADOW_MONSTER * WorldMeasure.SIZES[WorldMeasure.SPECIES_SIZE.get(id, "medium")])
		_shadows.add_child(shadow)
		var label := Label.new()
		label.text = NxContent.species(id).display_name
		label.add_theme_font_size_override("font_size", maxi(12, int(_t * 0.17)))
		label.add_theme_color_override("font_color", UiTheme.INK)
		label.add_theme_color_override("font_outline_color", UiTheme.PAPER_LIGHT)
		label.add_theme_constant_override("outline_size", 6)
		label.size = Vector2(_t * 1.8, _t * 0.3)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_labels.add_child(label)
		var w := Roamer.fresh(_rng)
		w.merge({species = id, node = f, shadow = shadow, label = label, to = f.position})
		_herd.append(w)
	_select(0)
	_room.position = _camera()


## The floor the feet may stand on, in pixels of the room.
func _walkable() -> Rect2:
	return Rect2(Vector2.ONE * MARGIN * _t, _floor.size - Vector2.ONE * 2.0 * MARGIN * _t)


func _clamp_in(p: Vector2, rect: Rect2) -> Vector2:
	return p.clamp(rect.position, rect.end)


func _select(i: int) -> void:
	if _herd.is_empty():
		_note.text = "No model for the Kin %s yet." % _kin_name(kin)
		_ring.visible = false
		return
	_selected = posmod(i, _herd.size())
	var sp := NxContent.species(_herd[_selected].species)
	_note.text = "%s · %s · %d of %d  (%s / %s: the next)" % [sp.display_name, String(sp.element).trim_prefix("elem_").capitalize(),
			_selected + 1, _herd.size(), UiTheme.key_text(&"world_west"), UiTheme.key_text(&"world_east")]
	_ring.visible = true


## A soft shadow `wide` squares wide.
func _shadow(wide: float) -> Sprite2D:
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
	s.scale = Vector2(1.0, 0.36) * _t * wide / 128.0
	return s


func _process(delta: float) -> void:
	_room.position = _glide.follow(_camera(), _camera(), delta, get_viewport())
	for w in _herd:
		w.shadow.position = w.node.position
		w.label.position = w.node.position + Vector2(-_t * 0.9, _t * 0.1)
	if not _herd.is_empty():
		_ring.position = _herd[_selected].node.position
	_roam(delta)


## The view keeps the chosen monster in the middle, inside the floor.
func _camera() -> Vector2:
	var view := get_viewport_rect().size
	if _herd.is_empty():
		return Vector2.ZERO
	var at := view / 2.0 - (_herd[_selected].node.position as Vector2)
	return Vector2(clampf(at.x, minf(0.0, view.x - _floor.size.x), 0.0), clampf(at.y, minf(0.0, view.y - _floor.size.y), 0.0))


## As on the map (`Roamer`); a stride that would leave the floor or meet another monster turns it aside.
func _roam(delta: float) -> void:
	var rect := _walkable()
	for w in _herd:
		Roamer.roam(w, delta, _rng, _t, func(p: Vector2, me: Dictionary) -> bool: return rect.has_point(p) and _apart(me, p))


## Whether the monster `w` keeps its distance from every other one at `p`.
func _apart(w: Dictionary, p: Vector2) -> bool:
	for o in _herd:
		if not is_same(o, w) and (o.to as Vector2).distance_to(p) < SPACE * _t:
			return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	if _herd.is_empty():
		return
	if event.is_action_pressed(&"world_east"):
		_select(_selected + 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"world_west"):
		_select(_selected - 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"room_pick") and event is InputEventMouse:
		var at := (event as InputEventMouse).position - _room.position
		var best := -1
		var near := _t * 0.9
		for k in _herd.size():
			var d := (_herd[k].node.position + Vector2(0, -_t * 0.4) as Vector2).distance_to(at)
			if d < near:
				near = d
				best = k
		if best >= 0:
			_select(best)
			get_viewport().set_input_as_handled()
