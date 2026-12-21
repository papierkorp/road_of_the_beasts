class_name KeyBindings
extends VBoxContainer
## The keys of the settings (`settings_panel.tscn`): every action of the Input Map with its first two keys or mouse
## buttons. A press on one waits for the next key or mouse button and binds it there; the key of `pause` cancels.
## `GameSettings` keeps what was changed; "Reset" gives an action, "Reset all keys" every action, its keys back.

signal back_pressed

## How many keys of an action are shown and can be changed.
const SLOTS := 2

var _rows: GridContainer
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
	_rows = GridContainer.new()
	_rows.columns = SLOTS + 2
	_rows.add_theme_constant_override("h_separation", 8)
	_rows.add_theme_constant_override("v_separation", 6)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_rows)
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
	for action in GameSettings.actions():
		var name := Label.new()
		name.text = String(action).capitalize()
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_rows.add_child(name)
		var events := InputMap.action_get_events(action).filter(func(e: InputEvent) -> bool: return UiTheme.event_text(e) != "")
		for slot in SLOTS:
			var b := Button.new()
			b.text = UiTheme.event_text(events[slot]) if slot < events.size() else "—"
			b.custom_minimum_size = Vector2(150, 40)
			b.focus_mode = Control.FOCUS_NONE
			b.pressed.connect(_wait.bind(action, slot, b))
			_rows.add_child(b)
		var reset := Button.new()
		reset.text = "Reset"
		reset.focus_mode = Control.FOCUS_NONE
		reset.pressed.connect(func() -> void: GameSettings.reset_keys(action))
		_rows.add_child(reset)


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
