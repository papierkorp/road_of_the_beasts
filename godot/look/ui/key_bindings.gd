class_name KeyBindings
extends VBoxContainer
## The keys of the settings (`settings_panel.tscn`): every action of the Input Map with its first two keys or mouse
## buttons, under a heading for the overworld, the battle and the rest (`GROUPS`). A press on one waits for the next key or mouse button and binds it there; the key of `pause` cancels.
## A key that another action has in the same place (`clashes`) is bound all the same, but both stand in the colour of a
## warning and a line below the list names them.
## `GameSettings` keeps what was changed; "Reset" gives an action, "Reset all keys" every action, its keys back.

signal back_pressed

## How many keys of an action are shown and can be changed.
const SLOTS := 2
## The headings and the beginnings of the names of their actions, in order; an action that fits none stands under the
## last.
const GROUPS: Array[Dictionary] = [
	{title = "Overworld", prefixes = ["world_", "inner_", "room_"]},
	{title = "Battle", prefixes = ["battle_", "camera_"]},
	{title = "General", prefixes = []},
]
## Listed under the battle, but heard in the overworld too.
const EVERYWHERE: Array[StringName] = [&"camera_zoom_in", &"camera_zoom_out", &"camera_drag"]

var _rows: VBoxContainer
## Names the keys bound twice; hidden while there are none.
var _warning: Label
## The action and slot waiting for a key, and the button that shows it.
var _waiting := &""
var _slot := -1
var _waiting_button: Button


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(640, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 8)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_rows)
	_warning = Label.new()
	_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning.add_theme_color_override("font_color", UiTheme.WARN)
	add_child(_warning)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	add_child(bar)
	var reset := Button.new()
	reset.text = "Reset all keys"
	reset.pressed.connect(func() -> void: GameSettings.reset_keys())
	bar.add_child(reset)
	var back := Button.new()
	back.text = "Back"
	back.pressed.connect(func() -> void:
		_stop()
		back_pressed.emit())
	bar.add_child(back)
	GameSettings.changed.connect(_fill)
	_fill()


func _fill() -> void:
	for c in _rows.get_children():
		c.queue_free()
	var sorted := {}
	for action in GameSettings.actions():
		sorted.get_or_add(_group_of(action), []).append(action)
	for i in GROUPS.size():
		if sorted.has(i):
			_group(GROUPS[i].title, sorted[i])
	var lines := _clash_lines()
	_warning.text = "\n".join(lines)
	_warning.visible = not lines.is_empty()


static func _group_of(action: StringName) -> int:
	for i in GROUPS.size():
		if (GROUPS[i].prefixes as Array).any(func(p: String) -> bool: return String(action).begins_with(p)):
			return i
	return GROUPS.size() - 1


## Whether both actions can be heard in the same place: those of the overworld and of the battle never meet.
static func _meet(a: StringName, b: StringName) -> bool:
	var last := GROUPS.size() - 1
	var at := last if a in EVERYWHERE else _group_of(a)
	var other := last if b in EVERYWHERE else _group_of(b)
	return at == other or at == last or other == last


static func _has_key(events: Array, key: String) -> bool:
	return events.any(func(e: InputEvent) -> bool: return UiTheme.event_text(e) == key)


## The other actions that have `key` (as `UiTheme.event_text` writes it) in the same place as `action`. Two actions that
## share it in the Input Map of the project do so on purpose and do not count.
static func clashes(action: StringName, key: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for other: StringName in GameSettings.actions():
		if other == action or not _meet(action, other) or not _has_key(InputMap.action_get_events(other), key):
			continue
		if _has_key(GameSettings.default_events(action), key) and _has_key(GameSettings.default_events(other), key):
			continue
		out.append(other)
	return out


## One line for each key bound twice, with the actions that share it.
static func _clash_lines() -> Array[String]:
	var by_key := {}
	for action: StringName in GameSettings.actions():
		for e in InputMap.action_get_events(action):
			var key := UiTheme.event_text(e)
			if key != "" and not clashes(action, key).is_empty():
				var names: Array = by_key.get_or_add(key, [])
				if not String(action).capitalize() in names:
					names.append(String(action).capitalize())
	var out: Array[String] = []
	for key: String in by_key:
		out.append("%s is bound more than once: %s" % [key, ", ".join(by_key[key])])
	return out


## A heading and the rows of its actions.
func _group(title: String, actions: Array) -> void:
	var head := Label.new()
	head.text = title
	head.add_theme_font_size_override("font_size", 26)
	head.add_theme_color_override("font_color", UiTheme.ACCENT)
	_rows.add_child(head)
	var grid := GridContainer.new()
	grid.columns = SLOTS + 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	_rows.add_child(grid)
	for action: StringName in actions:
		var name := Label.new()
		name.text = String(action).capitalize()
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(name)
		var events := InputMap.action_get_events(action).filter(func(e: InputEvent) -> bool: return UiTheme.event_text(e) != "")
		for slot in SLOTS:
			var b := Button.new()
			b.text = UiTheme.event_text(events[slot]) if slot < events.size() else "—"
			b.custom_minimum_size = Vector2(190, 48)
			b.focus_mode = Control.FOCUS_NONE
			if slot < events.size() and not clashes(action, b.text).is_empty():
				for state in ["font_color", "font_hover_color", "font_pressed_color"]:
					b.add_theme_color_override(state, UiTheme.WARN)
			b.pressed.connect(_wait.bind(action, slot, b))
			grid.add_child(b)
		var reset := Button.new()
		reset.text = "Reset"
		reset.focus_mode = Control.FOCUS_NONE
		reset.pressed.connect(func() -> void: GameSettings.reset_keys(action))
		grid.add_child(reset)


func _wait(action: StringName, slot: int, b: Button) -> void:
	_stop()
	_waiting = action
	_slot = slot
	_waiting_button = b
	b.text = "Press a key…"


func _stop() -> void:
	if _waiting != &"" and is_instance_valid(_waiting_button):
		_fill()
	_waiting = &""
	_slot = -1


## While an action waits: the next key or mouse button pressed is bound to it; the key of `pause` cancels.
func _input(event: InputEvent) -> void:
	if _waiting == &"" or not is_visible_in_tree():
		return
	var pressed: bool = (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed)
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventKey and event.is_action_pressed(&"pause"):
		_stop()
		return
	var fresh: InputEvent
	if event is InputEventKey:
		var k := InputEventKey.new()
		k.physical_keycode = (event as InputEventKey).physical_keycode
		fresh = k
	else:
		var m := InputEventMouseButton.new()
		m.button_index = (event as InputEventMouseButton).button_index
		fresh = m
	var events: Array[InputEvent] = []
	events.assign(InputMap.action_get_events(_waiting).filter(func(e: InputEvent) -> bool: return UiTheme.event_text(e) != ""))
	if _slot < events.size():
		events[_slot] = fresh
	else:
		events.append(fresh)
	var action := _waiting
	_waiting = &""
	GameSettings.set_keys(action, events)
