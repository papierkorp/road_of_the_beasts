@tool
extends Control
## Start menu (`main_menu.tscn`, laid out in the editor): the main menu, with a submenu for the battles (the battle with
## its setup, one with everything drawn at random, one the AI plays alone, one on the show board) and one for the
## overworld (the map, the monster rooms, the inner world, the smithing,
## alchemy, array, qi vein and qi garden prototypes), the overview of the content, the skill kit to try, settings, quit. Only one menu is shown.

const SETUP_SCENE := "res://progression/screens/setup/setup.tscn"
const OVERVIEW_SCENE := "res://progression/screens/overview/overview.tscn"
const SKILL_KIT_SCENE := "res://progression/screens/kit/skill_kit.tscn"
const WORLD_SCENE := "res://overworld/world/world_demo.tscn"
const ROOM_SCENE := "res://overworld/monster_room/monster_room.tscn"
const INNER_SCENE := "res://overworld/inner_world/inner_world.tscn"
const SMITHING_SCENE := "res://overworld/smithing/smithing.tscn"
const ALCHEMY_SCENE := "res://overworld/alchemy/alchemy.tscn"
const ARRAYS_SCENE := "res://overworld/arrays/arrays.tscn"
const MENU_SCENE := "res://app/main_menu/main_menu.tscn"

## The submenu that was open when the menu was left, so that coming back to it lands there: "battle", "world" or "".
static var _open := ""

@onready var _buttons: VBoxContainer = %MainMenu
@onready var _battle_menu: VBoxContainer = %BattleMenu
@onready var _world_menu: VBoxContainer = %WorldMenu
@onready var _settings: SettingsPanel = %Settings


func _ready() -> void:
	theme = UiTheme.create()
	if Engine.is_editor_hint():                # in the editor only the look of the scene is shown, no menu is switched
		return
	%BattleButton.pressed.connect(_show_menu.bind(_battle_menu))
	%OverworldButton.pressed.connect(_show_menu.bind(_world_menu))
	%OverviewButton.pressed.connect(func(): get_tree().change_scene_to_file(OVERVIEW_SCENE))
	%SkillKitButton.pressed.connect(func(): get_tree().change_scene_to_file(SKILL_KIT_SCENE))
	%SettingsButton.pressed.connect(_show_settings)
	%QuitButton.pressed.connect(func(): get_tree().quit())
	%SetupButton.pressed.connect(func():
		get_tree().change_scene_to_file(SETUP_SCENE))
	%RandomButton.pressed.connect(func():
		NxSession.team_size = NxSession.MAX_TEAM
		NxSession.foe_size = NxSession.MAX_TEAM
		NxSession.randomize_all()
		NxSession.hotseat = false
		NxSession.start(get_tree()))
	%AutoButton.pressed.connect(func():
		NxSession.randomize_all()
		NxSession.start(get_tree(), true))
	%ShowBoardButton.pressed.connect(func():
		NxSession.randomize_all()
		NxSession.show_board(get_tree()))
	%WildButton.pressed.connect(func():                   # a wild monster drawn at random, to try catching
		var ids := NxContent.species_ids()
		NxSession.start_wild(get_tree(), ids[randi() % ids.size()], MENU_SCENE))
	%BattleBackButton.pressed.connect(_show_menu.bind(_buttons))
	%LookButton.pressed.connect(func(): get_tree().change_scene_to_file(WORLD_SCENE))
	%RoomsButton.pressed.connect(func(): get_tree().change_scene_to_file(ROOM_SCENE))
	%InnerWorldButton.pressed.connect(func():
		InnerWorld.back = MENU_SCENE
		InnerWorld.random_seed = 0
		get_tree().change_scene_to_file(INNER_SCENE))
	%SmithingButton.pressed.connect(func(): get_tree().change_scene_to_file(SMITHING_SCENE))
	%AlchemyButton.pressed.connect(func(): get_tree().change_scene_to_file(ALCHEMY_SCENE))
	%ArraysButton.pressed.connect(func(): get_tree().change_scene_to_file(ARRAYS_SCENE))
	%WorldBackButton.pressed.connect(_show_menu.bind(_buttons))
	_settings.back_pressed.connect(_show_menu.bind(_buttons))
	_show_menu(_battle_menu if _open == "battle" else _world_menu if _open == "world" else _buttons)


## `pause` goes one menu back; in the main menu it does nothing. An open list and a key that is being bound take it before.
func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not event.is_action_pressed(&"pause") or _buttons.visible:
		return
	get_viewport().set_input_as_handled()
	if not (_settings.visible and _settings.leave_keys()):
		_show_menu(_buttons)


func _show_settings() -> void:
	_show_menu(null)
	_settings.visible = true


## Shows one menu (the main one or a submenu) and hides the others; `null` hides them all.
func _show_menu(menu: VBoxContainer) -> void:
	_open = "battle" if menu == _battle_menu else "world" if menu == _world_menu else ""
	for m: VBoxContainer in [_buttons, _battle_menu, _world_menu]:
		m.visible = m == menu
	_settings.visible = false
