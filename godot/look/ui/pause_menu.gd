class_name PauseMenu
extends CanvasLayer
## The one pause menu of the game, for the battle and the overworld alike: `pause` opens and closes it, and the game
## stands still while it is open. It has Continue, the entries of its screen (`add_entry`), Settings and Main menu.
## A screen makes one, adds it as a child and adds its own entries; `busy` tells it when the screen needs `pause`'s
## key itself (the battle cancels an aim with it). `to_main_menu` is the one way back to the start of the game.

## Returns true while the screen uses the key of `pause` itself; the menu then leaves the key to it.
var busy: Callable = func() -> bool: return false

var _dim: ColorRect
var _panel: PanelContainer
var _list: VBoxContainer
var _extras: VBoxContainer
var _settings: SettingsPanel


func _init() -> void:
	layer = 40
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(UiTheme.LACQUER, 0.6)
	add_child(_dim)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.theme = UiTheme.create()
	_panel.custom_minimum_size = Vector2(460, 0)
	add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	_panel.add_child(box)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 10)
	box.add_child(_list)
	var title := Label.new()
	title.text = "Paused"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_list.add_child(title)
	_button(_list, "Continue (%s)" % UiTheme.key_text(&"pause"), close)
	_extras = VBoxContainer.new()
	_extras.add_theme_constant_override("separation", 10)
	_list.add_child(_extras)
	_button(_list, "Settings", _show_settings)
	_button(_list, "Main menu", func() -> void: to_main_menu(get_tree()))
	_settings = (load("res://look/ui/settings_panel.tscn") as PackedScene).instantiate()
	_settings.with_back = true
	_settings.visible = false
	_settings.back_pressed.connect(_show_list)
	box.add_child(_settings)
	_panel.resized.connect(_center)
	get_viewport().size_changed.connect(_center)


## An entry of the screen between Continue and Settings; the menu closes before `action` runs.
func add_entry(text: String, action: Callable) -> Button:
	return _button(_extras, text, func() -> void:
		close()
		action.call())


func open() -> void:
	_show_list()
	visible = true
	get_tree().paused = true
	_center.call_deferred()


func close() -> void:
	visible = false
	get_tree().paused = false


## Leaves for the main scene of the project (`application/run/main_scene`), whatever screen is shown.
static func to_main_menu(tree: SceneTree) -> void:
	tree.paused = false
	tree.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause"):
		return
	if visible:
		if _settings.visible:
			if not _settings.leave_keys():
				_show_list()
		else:
			close()
	elif busy.call():
		return
	else:
		open()
	get_viewport().set_input_as_handled()


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(400, 62)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _show_settings() -> void:
	_list.visible = false
	_settings.visible = true
	_center.call_deferred()


func _show_list() -> void:
	_settings.visible = false
	_list.visible = true
	_center.call_deferred()


func _center() -> void:
	_panel.reset_size()
	_panel.position = ((get_viewport().get_visible_rect().size - _panel.size) / 2.0).floor()
