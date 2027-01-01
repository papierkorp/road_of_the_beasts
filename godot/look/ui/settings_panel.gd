class_name SettingsPanel
extends VBoxContainer
## Fullscreen, window size, volume and the keys (`KeyBindings`, shown instead of the rest), in the main menu and the
## pause menu (`settings_panel.tscn`, its nodes are laid out in the editor). A handheld has no window: its two rows are
## left out.

signal back_pressed

## Shows the button `Back`, which emits `back_pressed`.
@export var with_back := false

@onready var _fullscreen: CheckButton = %Fullscreen
@onready var _size_row: HBoxContainer = %SizeRow
@onready var _size: OptionButton = %Size
@onready var _difficulty: OptionButton = %Difficulty
@onready var _volume: HSlider = %Volume
@onready var _back: Button = %Back
@onready var _keys_button: Button = %KeysButton
@onready var _keys: KeyBindings = %Keys


func _ready() -> void:
	_fullscreen.text = "Fullscreen (%s)" % ", ".join(InputMap.action_get_events(&"toggle_fullscreen").map(UiTheme.event_text))
	_fullscreen.toggled.connect(func(on: bool): GameSettings.set_fullscreen(on))
	_fullscreen.visible = not UiTheme.handheld()
	_size_row.visible = not UiTheme.handheld()
	for s in GameSettings.SIZES:
		_size.add_item("%d × %d" % [s.x, s.y])
	_size.item_selected.connect(func(i: int): GameSettings.set_size_index(i))
	for level in ["Easy", "Normal", "Hard"]:
		_difficulty.add_item(level)
	_difficulty.set_item_tooltip(0, "One monster skill a turn, no tamer. Often misses its best turn.")
	_difficulty.set_item_tooltip(1, "Up to two skills a turn, one of them by the tamer at most. Sometimes misses its best turn.")
	_difficulty.set_item_tooltip(2, "Plans the full turn with the tamer, thinks of your answer and misses nothing.")
	_difficulty.item_selected.connect(GameSettings.set_difficulty)
	_volume.value_changed.connect(func(v: float): GameSettings.set_volume(v))
	_back.visible = with_back
	_back.pressed.connect(func(): back_pressed.emit())
	_keys_button.pressed.connect(_show_keys.bind(true))
	_keys.back_pressed.connect(_show_keys.bind(false))
	visibility_changed.connect(func(): if not visible: _show_keys(false))
	GameSettings.changed.connect(_sync)
	_sync()


func _sync() -> void:
	_fullscreen.set_pressed_no_signal(GameSettings.fullscreen)
	_difficulty.select(GameSettings.difficulty)
	_size.select(GameSettings.size_index)
	_volume.set_value_no_signal(GameSettings.volume)


## Goes from the keys back to the other rows; false where they were not shown.
func leave_keys() -> bool:
	if not _keys.visible:
		return false
	_show_keys(false)
	return true


## Shows the keys instead of the other rows, or the other rows again.
func _show_keys(on: bool) -> void:
	for c in get_children():
		if c is Control and c != _keys:
			(c as Control).visible = not on and (c != _back or with_back) and not (UiTheme.handheld() and (c == _fullscreen or c == _size_row))
	_keys.visible = on
