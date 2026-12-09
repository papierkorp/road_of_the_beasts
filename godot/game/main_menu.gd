extends Control
## Start menu: the battle with its setup, a battle with everything drawn at random, a battle the AI plays alone, a battle on the show board,
## the overview of the content, settings, quit.

const SETUP_SCENE := "res://battle/nx_setup.tscn"
const BATTLE_SCENE := "res://battle/nx_battle.tscn"
const OVERVIEW_SCENE := "res://battle/nx_overview.tscn"

var _buttons: VBoxContainer
var _settings: SettingsPanel


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()

	var bg := ColorRect.new()
	bg.color = UiTheme.BG
	bg.material = UiTheme.paper_material()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	center.add_child(col)

	# the name in the title font, signed with a cinnabar seal
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 22)
	col.add_child(head)
	var title := Label.new()
	title.text = "Road of the Beasts"
	title.add_theme_font_size_override("font_size", 84)
	title.add_theme_color_override("font_color", UiTheme.INK)
	if UiTheme.title_font() != null:
		title.add_theme_font_override("font", UiTheme.title_font())
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(title)
	head.add_child(UiTheme.icon_rect("seal", 78, UiTheme.CINNABAR))
	var sub := Label.new()
	sub.text = "Battle prototype"
	sub.add_theme_color_override("font_color", UiTheme.DIM)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)
	col.add_child(Control.new())

	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 10)
	col.add_child(_buttons)
	_add_button("Battle", func():
		NxSession.showcase = false
		get_tree().change_scene_to_file(SETUP_SCENE)).tooltip_text = "Choose the monsters, their trees and the tamer, then fight."
	_add_button("Random Battle", _random_battle.bind(false)).tooltip_text = "Monsters, trees, skills, tamer and rank are drawn at random; you play at once."
	_add_button("Auto Battle", _random_battle.bind(true)).tooltip_text = "Everything is drawn at random and the AI plays both sides: a battle to watch."
	_add_button("Statue Battle (test)", _random_battle.bind(false, false, true)).tooltip_text = "A test of other rules: every monster has a Statue that calls Copies of it; only announced attacks hit, and the side whose last Statue falls has lost."
	_add_button("Statue Auto Battle (test)", _random_battle.bind(true, false, true)).tooltip_text = "The statue battle, played by the AI on both sides."
	_add_button("Show Board", _random_battle.bind(false, true)).tooltip_text = "A battle on a board that holds every ground and everything that stands, in every look, once."
	_add_button("Overview", func(): get_tree().change_scene_to_file(OVERVIEW_SCENE))
	_add_button("Settings", _show_settings)
	_add_button("Quit", func(): get_tree().quit())

	_settings = SettingsPanel.new(true)
	_settings.visible = false
	_settings.back_pressed.connect(_show_buttons)
	col.add_child(_settings)


func _add_button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 60)
	b.pressed.connect(action)
	_buttons.add_child(b)
	return b


func _random_battle(auto: bool, showcase := false, statues := false) -> void:
	NxSession.randomize_all()
	NxSession.showcase = showcase
	NxSession.statues = statues
	if showcase:
		NxSession.team_size = 3
		NxSession.foe_size = 3
	NxSession.hotseat = false
	NxSession.wild = false
	NxSession.auto = auto
	get_tree().change_scene_to_file(BATTLE_SCENE)


func _show_settings() -> void:
	_buttons.visible = false
	_settings.visible = true


func _show_buttons() -> void:
	_settings.visible = false
	_buttons.visible = true
