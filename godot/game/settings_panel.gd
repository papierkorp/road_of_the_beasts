class_name SettingsPanel
extends VBoxContainer
## Fullscreen, window size and volume, in the main menu (`settings_panel.tscn`, its nodes are laid out in the editor).
## A handheld has no window: its two rows are left out.

signal back_pressed

## Shows the button `Back`, which emits `back_pressed`.
@export var with_back := false

@onready var _fullscreen: CheckButton = %Fullscreen
@onready var _size_row: HBoxContainer = %SizeRow
@onready var _size: OptionButton = %Size
@onready var _volume: HSlider = %Volume
@onready var _back: Button = %Back


func _ready() -> void:
	_fullscreen.text = "Fullscreen (%s)" % UiTheme.key_text(&"toggle_fullscreen")
	_fullscreen.toggled.connect(func(on: bool): GameSettings.set_fullscreen(on))
	_fullscreen.visible = not UiTheme.handheld()
	_size_row.visible = not UiTheme.handheld()
	for s in GameSettings.SIZES:
		_size.add_item("%d × %d" % [s.x, s.y])
	_size.item_selected.connect(func(i: int): GameSettings.set_size_index(i))
	_volume.value_changed.connect(func(v: float): GameSettings.set_volume(v))
	_back.visible = with_back
	_back.pressed.connect(func(): back_pressed.emit())
	GameSettings.changed.connect(_sync)
	_sync()


func _sync() -> void:
	_fullscreen.set_pressed_no_signal(GameSettings.fullscreen)
	_size.select(GameSettings.size_index)
	_volume.set_value_no_signal(GameSettings.volume)
