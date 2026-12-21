class_name CheatMenu
extends CanvasLayer
## A small panel in the top right corner with switches and buttons for testing, opened and closed with `toggle_cheats`. A screen
## makes one, adds its switches with `add_switch` and reads what they do from the callback. It is closed at first.

var _list: VBoxContainer
var _panel: PanelContainer


func _init() -> void:
	layer = 50
	visible = false


func _ready() -> void:
	_panel = PanelContainer.new()
	_panel.theme = UiTheme.create()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.position = Vector2(-14, 12)
	add_child(_panel)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	_panel.add_child(_list)
	var title := Label.new()
	title.text = "Cheats (%s)" % UiTheme.key_text(&"toggle_cheats")
	_list.add_child(title)


## A switch with its text; `on_toggle` is called with the new state. Returns the switch, so that a screen can set it.
func add_switch(text: String, on_toggle: Callable) -> CheckButton:
	var box := CheckButton.new()
	box.text = text
	box.focus_mode = Control.FOCUS_NONE           # the keys of the game must not press it
	box.toggled.connect(on_toggle)
	_list.add_child(box)
	return box


## A button with its text, for something done once.
func add_button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_press)
	_list.add_child(b)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_cheats"):
		visible = not visible
		get_viewport().set_input_as_handled()
