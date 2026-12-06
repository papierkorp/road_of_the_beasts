class_name NxBoard3D
extends Node3D
## The board of the battle in 3D, in the manner of `BattleView`: an orthogonal camera that turns around
## the board, squares of painted paper, the bodies of `MonsterBody`. On the squares lie the auras (a dashed frame in
## the colour of the side), the announced attacks (hatched, with their damage) and what the skill being aimed would
## do. It draws what the screen gives it, plays the events of the battle and reports taps and the square under the
## pointer; it decides no rule.
##
## Camera: `camera_turn_left` / `camera_turn_right` turn by 90°, `camera_zoom_in` / `camera_zoom_out` zoom, a drag
## with `camera_drag` turns freely. On a touch screen one finger turns it, two fingers zoom and shift it.

signal cell_tapped(cell: Vector2i)
signal cell_hovered(cell: Vector2i)

const TILE := 0.92
const FLAT_H := 0.12
const ROCK_W := 0.84          # the model of a Rock is 1 wide and 0.8 high
const ROCK_H := 0.68
## How dark a model is laid: its stone is paler than the ink of the board and would not stand out.
const ROCK_TONE := 0.55
const PLATE_TONE := 0.6
const PLATE_RIM := 0.45
const PLATE_H := 0.6
const PLATE_MODEL_H := 0.347
const PITCH := 40.0
const ZOOM_MIN := 5.0
const ZOOM_MAX := 20.0
const TOUCH_SLACK := 16.0
const STEP_TIME := 0.2
const TILE_SHADER := "res://assets/shaders/tile.gdshader"
## The painted ground of a square: the picture and over how many squares it is laid (0: one picture per square).
const ART_TINT := Color(0.76, 0.76, 0.76)
const ART_DIR := "res://assets/board/"
const ART := {
	NxBattle.PLAIN: ["plain", 3.0],
	NxBattle.ROCK: ["plain", 3.0],
	NxBattle.THORNS: ["thorns", 2.0],
	NxBattle.SPRING: ["spring", 0.0],
	NxBattle.CURRENT_N: ["current", 0.0],
	NxBattle.SEAL: ["seal", 0.0],
}
const MUTE := Color(0.5, 0.45, 0.38)
## What lies on a square, drawn on one flat sheet: 0 a wash · 1 a dashed frame · 2 hatching with a frame.
const SHEET_SHADER := "
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 color : source_color = vec4(1.0);
uniform int mode = 0;
void fragment() {
	vec2 p = UV - 0.5;
	float d = 0.5 - max(abs(p.x), abs(p.y));
	float a = 1.0;
	if (mode == 1) {
		float along = abs(p.x) > abs(p.y) ? p.y : p.x;
		a = step(d, 0.07) * step(0.45, fract(along * 4.0 + 0.25)) + 0.1;
	} else if (mode == 2) {
		a = max(step(d, 0.06), step(0.7, fract((p.x + p.y) * 5.0)) * 0.75) + 0.3;
		a *= 0.8 + 0.2 * sin(TIME * 4.0);
	}
	ALBEDO = color.rgb;
	ALPHA = color.a * clamp(a, 0.0, 1.0);
}"

var battle: NxBattle
var camera: Camera3D
## The skill being aimed: {dirs: the squares of each direction, cells: the chosen squares, hits: unit → damage,
## moves: unit → square, falls: units}; empty when nothing is aimed.
var aim := {}
## Squares the active monster can step onto: square → {cost: AP, harm: damage it would take}.
var steps := {}
var inspected := -1

var _tiles := {}               # Vector2i -> Dictionary of nodes
var _pieces: Array[Node3D] = []
var _ghosts: Array[Node3D] = []
var _pitch := PITCH
var _pitch_target := PITCH
var _sheet: Shader
var _pivot: Node3D
var _yaw := 45.0
var _yaw_target := 45.0
var _zoom := 11.0
var _zoom_target := 11.0
var _pan := Vector3.ZERO
var _pan_target := Vector3.ZERO
var _touches := {}
var _touch_travel := 0.0
var _tap_ok := false
var _hover := Vector2i(-1, -1)
## Room the panels of the screen take at the left and right edge, in viewport units: the board is centred between.
var side_room := Vector2.ZERO


func build(p_battle: NxBattle) -> void:
	battle = p_battle
	_sheet = Shader.new()
	_sheet.code = SHEET_SHADER
	# the whole board between the panels: an orthogonal camera shows `size` world units over the viewport height
	var view := get_viewport().get_visible_rect().size
	_zoom = clampf(10.6 * view.y / maxf(200.0, view.x - side_room.x - side_room.y), 8.6, ZOOM_MAX)
	_zoom_target = _zoom
	_build_environment()
	var plate := _model("board", PLATE_TONE)      # 1 wide, its foot at 0
	plate.scale = Vector3(NxBattle.SIZE + PLATE_RIM, PLATE_H / PLATE_MODEL_H, NxBattle.SIZE + PLATE_RIM)
	plate.position.y = -PLATE_H
	add_child(plate)
	for y in NxBattle.SIZE:
		for x in NxBattle.SIZE:
			_tiles[Vector2i(x, y)] = _make_tile(Vector2i(x, y))
	refresh()


## The board flat from above, or at an angle as a 3D board.
func set_flat(on: bool, at_once := false) -> void:
	_pitch_target = 89.0 if on else PITCH
	_yaw_target = 0.0 if on else 45.0
	if at_once:
		_pitch = _pitch_target
		_yaw = _yaw_target


func _build_environment() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var back := CanvasLayer.new()          # the paper ground lies behind the board
	back.layer = -1
	back.add_child(UiTheme.paper_rect())
	add_child(back)
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.97, 0.92)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 30, 0)
	sun.light_energy = 0.36
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.55
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	_pivot = Node3D.new()
	add_child(_pivot)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = _zoom
	camera.near = 0.1
	camera.far = 120.0
	_pivot.add_child(camera)
	camera.position = Vector3(0, 34.0 * sin(deg_to_rad(PITCH)), 34.0 * cos(deg_to_rad(PITCH)))
	camera.rotation_degrees = Vector3(-PITCH, 0, 0)
	_pivot.rotation_degrees.y = _yaw
	camera.current = true


func _cell_pos(p: Vector2i) -> Vector3:
	var half := (NxBattle.SIZE - 1) / 2.0
	return Vector3(p.x - half, 0.0, p.y - half)


func _stand(p: Vector2i) -> Vector3:
	return _cell_pos(p) + Vector3(0, FLAT_H, 0)


## The square under a screen position; (-1, -1) beside the board.
func cell_at_screen(pos: Vector2) -> Vector2i:
	var from := camera.project_ray_origin(pos)
	var dir := camera.project_ray_normal(pos)
	if absf(dir.y) < 0.0001:
		return Vector2i(-1, -1)
	var hit := from + dir * ((FLAT_H - from.y) / dir.y)
	var half := (NxBattle.SIZE - 1) / 2.0
	var p := Vector2i(roundi(hit.x + half), roundi(hit.z + half))
	return p if battle.inside(p) else Vector2i(-1, -1)


# ---------------------------------------------------------------- input

func _unhandled_input(event: InputEvent) -> void:
	if camera == null:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touches[event.index] = event.position
			if _touches.size() == 1:
				_touch_travel = 0.0
				_tap_ok = true
			else:
				_tap_ok = false
		else:
			_touches.erase(event.index)
			if _tap_ok and _touches.is_empty() and _touch_travel <= TOUCH_SLACK:      # a tap: put down and lifted
				var c := cell_at_screen(event.position)
				if c.x >= 0:
					cell_tapped.emit(c)
			_tap_ok = false
	elif event is InputEventScreenDrag:
		_touch_drag(event)
	elif event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return                                        # the mouse events the engine makes of a finger
	elif event.is_action_pressed(&"camera_zoom_in"):
		_zoom_target = clampf(_zoom_target - 0.6, ZOOM_MIN, ZOOM_MAX)
	elif event.is_action_pressed(&"camera_zoom_out"):
		_zoom_target = clampf(_zoom_target + 0.6, ZOOM_MIN, ZOOM_MAX)
	elif event is InputEventMouseMotion:
		if Input.is_action_pressed(&"camera_drag"):
			_yaw_target -= event.relative.x * 0.3
			return
		var c := cell_at_screen(event.position)
		if c != _hover:
			_hover = c
			cell_hovered.emit(c)
	elif event.is_action_pressed(&"battle_select"):
		var c := cell_at_screen(event.position)
		if c.x >= 0:
			cell_tapped.emit(c)
	elif event.is_action_pressed(&"camera_turn_left"):
		_yaw_target -= 90.0
	elif event.is_action_pressed(&"camera_turn_right"):
		_yaw_target += 90.0


## One finger turns the camera; two fingers zoom (apart, together) and shift the board (moved together).
func _touch_drag(event: InputEventScreenDrag) -> void:
	if not _touches.has(event.index):
		return
	var before: Vector2 = _touches[event.index]
	_touches[event.index] = event.position
	if _touches.size() == 1:
		_touch_travel += event.relative.length()
		if _touch_travel > TOUCH_SLACK:
			_yaw_target -= event.relative.x * 0.3
		return
	var other := before
	for i in _touches:
		if i != event.index:
			other = _touches[i]
			break
	var was := before.distance_to(other)
	var now := event.position.distance_to(other)
	if was > 1.0 and now > 1.0:
		_zoom_target = clampf(_zoom_target * was / now, ZOOM_MIN, ZOOM_MAX)
	var unit := _zoom / maxf(1.0, get_viewport().get_visible_rect().size.y)
	var move := event.relative * 0.5
	var right := _pivot.global_basis.x
	var up := -_pivot.global_basis.z
	_pan_target += -right * move.x * unit + up * move.y * unit / maxf(0.2, sin(deg_to_rad(_pitch)))
	var limit := NxBattle.SIZE * 0.5
	_pan_target.x = clampf(_pan_target.x, -limit, limit)
	_pan_target.z = clampf(_pan_target.z, -limit, limit)
	_pan_target.y = 0.0


func _process(delta: float) -> void:
	if camera == null:
		return
	var k := 1.0 - exp(-10.0 * delta)
	_yaw = lerpf(_yaw, _yaw_target, k)
	_pitch = lerpf(_pitch, _pitch_target, k)
	camera.position = Vector3(0, 34.0 * sin(deg_to_rad(_pitch)), 34.0 * cos(deg_to_rad(_pitch)))
	camera.rotation_degrees = Vector3(-_pitch, 0, 0)
	_zoom = lerpf(_zoom, _zoom_target, k)
	_pan = _pan.lerp(_pan_target, k)
	_pivot.rotation_degrees.y = _yaw
	_pivot.position = _pan
	camera.size = _zoom
	# an orthogonal camera shows `size` world units over the viewport height: centre the board between the panels
	var view := get_viewport().get_visible_rect().size
	camera.h_offset = -0.5 * _zoom * (side_room.x - side_room.y) / maxf(1.0, view.y)


# ---------------------------------------------------------------- construction

func _flat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	return m


## A flat sheet on a square, `inset` in from its edge and `lift` above it.
## A model of the board, its texture darkened by `tone`.
func _model(file: String, tone: float) -> Node3D:
	var model: Node3D = (load(ART_DIR + file + ".glb") as PackedScene).instantiate()
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var mat := mi.get_active_material(0).duplicate() as BaseMaterial3D
		mat.albedo_color = Color(tone, tone, tone)
		mi.material_override = mat
	return model


func _make_sheet(parent: Node3D, mode: int, inset: float, lift: float) -> Dictionary:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(TILE - inset, TILE - inset)
	mi.mesh = pm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = _sheet
	m.set_shader_parameter("mode", mode)
	m.render_priority = int(lift * 1000.0)
	mi.material_override = m
	mi.position.y = FLAT_H + lift
	mi.visible = false
	parent.add_child(mi)
	return {node = mi, mat = m}


func _show_sheet(sheet: Dictionary, color: Variant, top: float) -> void:
	sheet.node.visible = color != null
	if color != null:
		sheet.mat.set_shader_parameter("color", color)
		sheet.node.position.y = top + sheet.mat.render_priority / 1000.0


func _make_label(parent: Node3D, size_px: int) -> Label3D:
	var l := Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.006
	l.font_size = size_px
	l.outline_size = 10
	l.modulate = UiTheme.INK
	l.outline_modulate = Color(UiTheme.PAPER_LIGHT, 0.92)
	if UiTheme.text_font() != null:
		l.font = UiTheme.text_font()
	l.no_depth_test = true
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(l)
	return l


func _make_tile(p: Vector2i) -> Dictionary:
	var root := Node3D.new()
	root.position = _cell_pos(p)
	add_child(root)
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(TILE, FLAT_H, TILE)
	body.mesh = mesh
	body.position.y = FLAT_H / 2.0
	var mat := ShaderMaterial.new()
	mat.shader = load(TILE_SHADER)
	mat.set_shader_parameter("tile", TILE)
	body.material_override = mat
	root.add_child(body)
	var dot := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.15
	cyl.bottom_radius = 0.15
	cyl.height = 0.03
	dot.mesh = cyl
	dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dot.material_override = _flat(UiTheme.OCHRE)
	dot.position.y = FLAT_H + 0.04
	dot.visible = false
	root.add_child(dot)
	var note := _make_label(root, 44)
	note.position.y = FLAT_H + 0.3
	var arrow := MeshInstance3D.new()          # the way a Current carries
	var prism := PrismMesh.new()
	prism.size = Vector3(0.42, 0.46, 0.02)
	arrow.mesh = prism
	arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arrow.material_override = _flat(Color(0.22, 0.4, 0.55))
	arrow.position.y = FLAT_H + 0.02
	arrow.visible = false
	root.add_child(arrow)
	var mark := MeshInstance3D.new()           # a marker a monster can return to
	var ring := TorusMesh.new()
	ring.inner_radius = 0.2
	ring.outer_radius = 0.27
	mark.mesh = ring
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.material_override = _flat(UiTheme.INK)
	mark.position.y = FLAT_H + 0.03
	mark.visible = false
	root.add_child(mark)
	return {
		rock = null,
		root = root, body = body, mesh = mesh, mat = mat, dot = dot, note = note, arrow = arrow, mark = mark,
		hl = _make_sheet(root, 0, 0.04, 0.012),
		aura = [_make_sheet(root, 1, 0.06, 0.016), _make_sheet(root, 1, 0.2, 0.02), _make_sheet(root, 1, 0.13, 0.018)],
		threat = [_make_sheet(root, 2, 0.02, 0.024), _make_sheet(root, 2, 0.12, 0.028)],
	}


## A body of `MonsterBody` by the look of the species, on a disc in the colour of its side.
func _make_monster(u: NxUnit) -> Node3D:
	var root := Node3D.new()
	root.position = _stand(u.pos)
	var sp := NxContent.species(u.species)
	var kin: MonsterBody.Kin = (sp.look_kin if sp != null else 0) as MonsterBody.Kin
	var color: Color = (sp.look_color if sp != null else Color(0.6, 0.6, 0.6)).lerp(MUTE, 0.28)
	var body: MonsterBody
	if u.tree:                                # a plant in the colour of its side
		body = MonsterBody.create(MonsterBody.Kin.FLORA, UiTheme.SIDE[u.side].lerp(UiTheme.JADE, 0.5), "auto")
		body.scale = Vector3.ONE * 0.8
	elif u.side == NxBattle.NEUTRAL:          # a Thornbush
		body = MonsterBody.create(MonsterBody.Kin.FLORA, UiTheme.SIDE[u.side], "thornbush")
	elif u.sprite:                            # a small wisp in the colour of its side
		body = MonsterBody.create(MonsterBody.Kin.SPIRIT, UiTheme.SIDE[u.side].lerp(UiTheme.PAPER_LIGHT, 0.35), "wisp")
		body.scale = Vector3.ONE * 0.6
	else:
		body = MonsterBody.of_species(u.species, kin, color, sp.look_body if sp != null else "auto")
	body.name = "Body"
	body.face(Vector2(0, -1) if u.side == 0 else Vector2(0, 1), true)
	body.fell.connect(func() -> void: root.visible = false)
	root.add_child(body)
	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.36
	cyl.bottom_radius = 0.36
	cyl.height = 0.03
	disc.mesh = cyl
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.material_override = _flat(UiTheme.SIDE[u.side])
	disc.position.y = 0.02
	root.add_child(disc)
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.40
	torus.outer_radius = 0.48
	ring.mesh = torus
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.material_override = _flat(Color(0.93, 0.68, 0.16))
	ring.position.y = 0.04
	root.add_child(ring)
	var label := _make_label(root, 30)
	label.name = "Label"
	label.position.y = 1.45
	label.modulate = UiTheme.SIDE[u.side].darkened(0.35)
	var mark := _make_label(root, 46)          # what the aimed skill would do to it
	mark.name = "Mark"
	mark.position.y = 1.85
	mark.modulate = UiTheme.CINNABAR
	mark.outline_size = 14
	add_child(root)
	return root


func _body(i: int) -> MonsterBody:
	return _pieces[i].get_node("Body")


# ---------------------------------------------------------------- the events of the battle

## Plays what happened: steps and pushes one after another, blows, damage, falls. Returns the seconds it takes.
func play(events: Array[Dictionary]) -> float:
	while _pieces.size() < battle.units.size():
		_pieces.append(_make_monster(battle.units[_pieces.size()]))
	var t := 0.0
	for e in events:
		var i: int = e.unit
		match e.type:
			"use", "resolve", "announce":
				var dir := Vector2(e.to - e.from)
				var blow: bool = e.type != "announce"
				_later(t, func() -> void:
					_body(i).face(dir)
					if blow:
						_body(i).attack()
					else:
						_body(i).cast())
				t += MonsterBody.strike_time() + (0.1 if blow else 0.25)
			"move", "push":
				var from := _stand(e.from)
				var to := _stand(e.to)
				var dir := Vector2(e.to - e.from)
				var pushed: bool = e.type == "push"
				var piece := _pieces[i]
				_later(t, func() -> void:
					piece.position = from
					if pushed:
						_body(i).pushed(dir, STEP_TIME)
					else:
						_body(i).face(dir)
						_body(i).walk(STEP_TIME)
					create_tween().tween_property(piece, "position", to, STEP_TIME))
				t += STEP_TIME
			"teleport":
				var to := _stand(e.to)
				var piece := _pieces[i]
				_later(t, func() -> void:
					piece.position = to
					_body(i).healed())
				t += 0.15
			"damage":
				var at: Vector2i = e.to
				var amount: int = e.amount
				_later(t, func() -> void:
					_body(i).hit()
					_floating(at, "−%d" % amount if amount > 0 else "0", UiTheme.CINNABAR))
				t += 0.12
			"heal":
				var at: Vector2i = battle.units[i].pos
				_later(t, func() -> void:
					_body(i).healed()
					_floating(at, "+%d" % e.amount, UiTheme.JADE))
				t += 0.12
			"fall":
				_later(t, func() -> void: _body(i).defeated())
				t += 0.3
	return t


func _later(seconds: float, what: Callable) -> void:
	if seconds <= 0.0:
		what.call()
	else:
		var tw := create_tween()
		tw.tween_interval(seconds)
		tw.tween_callback(what)


## A number that rises and fades above a square.
func _floating(p: Vector2i, text: String, color: Color) -> void:
	var l := _make_label(self, 48)
	l.text = text
	l.modulate = color
	l.outline_size = 14
	if UiTheme.title_font() != null:
		l.font = UiTheme.title_font()
	var start := _cell_pos(p) + Vector3(0, FLAT_H + 1.5, 0)
	l.position = start
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", start.y + 0.8, 0.9).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)


# ---------------------------------------------------------------- what lies on the board now

func refresh() -> void:
	if battle == null:
		return
	while _pieces.size() < battle.units.size():          # a Sprite was called
		_pieces.append(_make_monster(battle.units[_pieces.size()]))
	var markers := {}
	for u in battle.units:
		if u.alive and u.marker.x >= 0:
			markers[u.marker] = UiTheme.SIDE[u.side]
	# who covers which square
	var auras := [{}, {}, {}]                  # the two sides, then what belongs to no side
	var threats := [{}, {}, {}]
	for u in battle.units:
		if not u.alive:
			continue
		for c in (battle.aura_squares(u) if u.aura != &"" else []):
			auras[u.side][c] = maxf(auras[u.side].get(c, 0.0), 0.95 if u.index == inspected else 0.6)
		if not u.pending.is_empty():
			var card: Dictionary = u.skills[u.pending.skill]
			var text := ("%d" % battle.skill_damage(u, card)) if int(card.damage) > 0 else ""
			if int(card.push) != 0:
				text += "»" if int(card.push) > 0 else "«"
			for c in battle.pending_area(u):
				threats[u.side][c] = (threats[u.side][c] + "+" + text) if threats[u.side].has(c) else text
	for bolt in battle.bolts:
		for c: Vector2i in bolt.cells:
			var text := "%d⚡" % bolt.damage
			threats[bolt.side][c] = (threats[bolt.side][c] + "+" + text) if threats[bolt.side].has(c) else text
	var aimed := {}
	for cells: Array in aim.get("dirs", []):
		for c: Vector2i in cells:
			aimed[c] = Color(UiTheme.OCHRE, 0.22)
	for c: Vector2i in aim.get("cells", []):
		aimed[c] = Color(0.93, 0.68, 0.16, 0.7)
	for p: Vector2i in _tiles:
		var t: Dictionary = _tiles[p]
		(t.root as Node3D).visible = battle.inside(p)      # a ring that fell is gone
		var ground := battle.ground(p)
		var h := FLAT_H
		if ground == NxBattle.ROCK and t.rock == null:
			var rock := _model("rock2", ROCK_TONE)
			rock.scale = Vector3.ONE * ROCK_W
			rock.position.y = FLAT_H
			rock.rotation.y = PI / 2.0 * ((p.x * 3 + p.y * 5) % 4)      # no two neighbours stand alike
			(t.root as Node3D).add_child(rock)
			t.rock = rock
		if t.rock != null:
			(t.rock as Node3D).visible = ground == NxBattle.ROCK
		var mat: ShaderMaterial = t.mat
		var wash := ART_TINT
		var current := ground >= NxBattle.CURRENT_N and ground <= NxBattle.CURRENT_W
		var art: Array = ART[NxBattle.CURRENT_N if current else ground]
		mat.set_shader_parameter("art_mode", 1 if art[1] == 0.0 else 2)
		mat.set_shader_parameter("art", load(ART_DIR + art[0] + ".png"))
		mat.set_shader_parameter("art_span", art[1])
		mat.set_shader_parameter("art_turn", ground - NxBattle.CURRENT_N if current else 0)
		if battle.edge_round() > 0 and battle.edge_round() - battle.round_no <= 1 and battle.on_edge(p):
			wash = wash.lerp(UiTheme.INK, 0.3)       # the ring that falls at the start of the next round
		var arrow: MeshInstance3D = t.arrow
		arrow.visible = current
		if arrow.visible:                        # the prism points up: laid flat it points north, then turned
			arrow.rotation = Vector3(-PI / 2.0, -PI / 2.0 * (ground - NxBattle.CURRENT_N), 0)
		var mark: MeshInstance3D = t.mark
		mark.visible = markers.has(p)
		if mark.visible:
			(mark.material_override as StandardMaterial3D).albedo_color = markers[p]
		mat.set_shader_parameter("wash", wash)
		_show_sheet(t.hl, aimed.get(p), h)
		var note := ""
		var note_color: Color = UiTheme.INK
		for side in 3:
			var col: Color = UiTheme.SIDE[side]
			_show_sheet(t.aura[side], Color(col, auras[side][p]) if auras[side].has(p) else null, h)
			if side == NxBattle.NEUTRAL:
				continue
			_show_sheet(t.threat[side], Color(col, 0.85) if threats[side].has(p) else null, h)
			if threats[side].has(p) and threats[side][p] != "":
				note += ("  " if note != "" else "") + threats[side][p]
				note_color = col.darkened(0.2)
		var dot: MeshInstance3D = t.dot
		dot.visible = steps.has(p)
		if steps.has(p):
			var harm: int = steps[p].harm
			(dot.material_override as StandardMaterial3D).albedo_color = UiTheme.CINNABAR if harm > 0 else UiTheme.OCHRE
			if harm > 0:
				note = "−%d" % harm
				note_color = UiTheme.CINNABAR
			elif steps[p].get("tempo", 0) > 0:
				note = "1 T" if steps[p].cost == 0 else "1 T + %d AP" % steps[p].cost
				note_color = UiTheme.JADE.darkened(0.2)
			elif steps[p].cost == 0:
				note = "free"
				note_color = UiTheme.JADE.darkened(0.2)
			elif steps[p].cost > 1:
				note = "%d AP" % steps[p].cost
				note_color = UiTheme.OCHRE.darkened(0.2)
		var label: Label3D = t.note
		label.text = note
		label.modulate = note_color
		label.position.y = (ROCK_H if ground == NxBattle.ROCK else h) + 0.3
	# monsters
	var hits: Dictionary = aim.get("hits", {})
	for u in battle.units:
		var piece := _pieces[u.index]
		if not u.alive:
			(piece.get_node("Label") as Label3D).text = ""
			continue
		(piece.get_node("Ring") as Node3D).visible = not battle.over and battle.active() == u
		var label: Label3D = piece.get_node("Label")
		label.text = "%s  %d/%d%s" % [u.name, u.hp, u.max_hp, "  ⚡" if not u.pending.is_empty() else ""]
		label.position.y = 0.95 if u.sprite else 1.45
		label.outline_modulate = Color(UiTheme.PAPER_LIGHT, 1.0 if u.index == inspected else 0.92)
		label.font_size = 36 if u.index == inspected else 30
		var mark: Label3D = piece.get_node("Mark")
		mark.text = ""
		if hits.has(u.index):
			mark.text = ("−%d" % hits[u.index]) + (" ✕" if u.index in aim.get("falls", []) else "")
	# where the aimed skill would move a monster
	for g in _ghosts:
		g.queue_free()
	_ghosts.clear()
	var moves: Dictionary = aim.get("moves", {})
	for i: int in moves:
		var ghost := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.3
		torus.outer_radius = 0.38
		ghost.mesh = torus
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ghost.material_override = _flat(UiTheme.INK)
		ghost.position = _stand(moves[i]) + Vector3(0, 0.05, 0)
		add_child(ghost)
		_ghosts.append(ghost)


## Puts every body where its monster stands (after the events have played).
func settle() -> void:
	for u in battle.units:
		if u.alive:
			_pieces[u.index].position = _stand(u.pos)
