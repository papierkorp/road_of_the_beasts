extends Node
## Window, audio and display settings and the keys the player changed, persisted to user://settings.cfg.
## `toggle_fullscreen` toggles fullscreen anywhere.
## On a phone or tablet there is no window: the game always fills the screen.

signal changed

const PATH := "user://settings.cfg"
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]

var difficulty := 1
var fullscreen := false
var size_index := 1
var volume := 0.8          # 0..1, master bus
## The keys and mouse buttons of every action the player changed, by action: each ["key", physical keycode with its
## modifiers such as Alt] or ["mouse", button index]. The other actions keep those of the Input Map (`project.godot`).
var keys := {}
## What `actions` returns, read once: the project settings do not change while the game runs.
var _actions: Array[StringName] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS    # keep working while the game is paused
	_load()
	for action: StringName in keys:
		_bind(action, keys[action])
	apply()


func apply() -> void:
	var win := get_window()
	if fullscreen or UiTheme.handheld():
		win.mode = Window.MODE_FULLSCREEN
	else:
		win.mode = Window.MODE_WINDOWED
		win.size = SIZES[size_index]
		var screen := DisplayServer.window_get_current_screen()
		var area := DisplayServer.screen_get_size(screen)
		win.position = DisplayServer.screen_get_position(screen) + Vector2i((Vector2(area - win.size) / 2.0).floor())
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	changed.emit()


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	apply()
	_save()


func set_size_index(i: int) -> void:
	size_index = clampi(i, 0, SIZES.size() - 1)
	apply()
	_save()


func set_difficulty(level: int) -> void:
	difficulty = clampi(level, 0, 2)
	_save()
	changed.emit()


func set_volume(v: float) -> void:
	volume = clampf(v, 0.0, 1.0)
	apply()
	_save()


## Every action of the game the player may bind, in the order of the Input Map (those of the engine, `ui_…`, left out).
func actions() -> Array[StringName]:
	if not _actions.is_empty():
		return _actions
	for p in ProjectSettings.get_property_list():
		var name: String = p.name
		if name.begins_with("input/") and not name.begins_with("input/ui_"):
			_actions.append(StringName(name.trim_prefix("input/")))
	return _actions


## The keys and mouse buttons of `action` in the Input Map of the project, whatever the player changed.
func default_events(action: StringName) -> Array:
	return (ProjectSettings.get_setting("input/" + action, {}) as Dictionary).get("events", [])


## Binds `events` (keys and mouse buttons) to `action` and keeps them.
func set_keys(action: StringName, events: Array[InputEvent]) -> void:
	var list := []
	for e in events:
		if e is InputEventKey:
			list.append(["key", int((e as InputEventKey).get_physical_keycode_with_modifiers())])
		elif e is InputEventMouseButton:
			list.append(["mouse", int((e as InputEventMouseButton).button_index)])
	keys[action] = list
	_bind(action, list)
	_save()
	changed.emit()


## Gives `action` back its keys of the Input Map; every action with `action` empty.
func reset_keys(action: StringName = &"") -> void:
	for a: StringName in (actions() if action == &"" else [action]):
		keys.erase(a)
		InputMap.action_erase_events(a)
		for e: InputEvent in default_events(a):
			InputMap.action_add_event(a, e)
	_save()
	changed.emit()


func _bind(action: StringName, list: Array) -> void:
	if not InputMap.has_action(action):
		return
	var events: Array[InputEvent] = []
	for item: Array in list:
		if item.size() != 2:
			continue
		if item[0] == "key":
			var k := InputEventKey.new()
			var code := int(item[1])
			k.physical_keycode = (code & KEY_CODE_MASK) as Key
			k.alt_pressed = code & KEY_MASK_ALT != 0
			k.shift_pressed = code & KEY_MASK_SHIFT != 0
			k.ctrl_pressed = code & KEY_MASK_CTRL != 0
			k.meta_pressed = code & KEY_MASK_META != 0
			events.append(k)
		elif item[0] == "mouse":
			var m := InputEventMouseButton.new()
			m.button_index = int(item[1]) as MouseButton
			events.append(m)
	InputMap.action_erase_events(action)
	for e in events:
		InputMap.action_add_event(action, e)


## Before every button and scene: Alt+Enter must not press what has the focus or confirm in the battle.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_fullscreen") and not UiTheme.handheld():
		get_viewport().set_input_as_handled()
		set_fullscreen(not fullscreen)


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	difficulty = clampi(int(cfg.get_value("battle", "difficulty", difficulty)), 0, 2)
	fullscreen = cfg.get_value("window", "fullscreen", fullscreen)
	size_index = clampi(int(cfg.get_value("window", "size_index", size_index)), 0, SIZES.size() - 1)
	volume = clampf(float(cfg.get_value("audio", "volume", volume)), 0.0, 1.0)
	for action in cfg.get_section_keys("keys") if cfg.has_section("keys") else []:
		keys[StringName(action)] = cfg.get_value("keys", action, [])


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("battle", "difficulty", difficulty)
	cfg.set_value("window", "fullscreen", fullscreen)
	cfg.set_value("window", "size_index", size_index)
	cfg.set_value("audio", "volume", volume)
	for action: StringName in keys:
		cfg.set_value("keys", String(action), keys[action])
	cfg.save(PATH)
