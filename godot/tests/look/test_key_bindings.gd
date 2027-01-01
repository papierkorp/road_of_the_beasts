extends GdUnitTestSuite
## The warning of the settings for a key bound twice (`KeyBindings.clashes`). Works on the Input Map alone, with the keys
## of the project, and gives back what was bound before; nothing is written to the settings of the player.

var _before := {}


func before_test() -> void:
	for action: StringName in GameSettings.actions():
		_before[action] = InputMap.action_get_events(action)
		_bind(action, GameSettings.default_events(action))


func after_test() -> void:
	for action: StringName in _before:
		_bind(action, _before[action])


func _bind(action: StringName, events: Array) -> void:
	InputMap.action_erase_events(action)
	for e: InputEvent in events:
		InputMap.action_add_event(action, e)


func _first_key(action: StringName) -> String:
	return UiTheme.event_text(GameSettings.default_events(action)[0])


func test_the_keys_of_the_project_do_not_clash() -> void:
	assert_array(KeyBindings._clash_lines()).is_empty()


func test_a_key_bound_twice_in_one_place_clashes_both_ways() -> void:
	_bind(&"inner_view", GameSettings.default_events(&"inner_talk"))
	var key := _first_key(&"inner_talk")
	assert_array(KeyBindings.clashes(&"inner_view", key)).contains_exactly([&"inner_talk"])
	assert_array(KeyBindings.clashes(&"inner_talk", key)).contains_exactly([&"inner_view"])
	assert_array(KeyBindings._clash_lines()).has_size(1)


func test_overworld_and_battle_may_share_a_key() -> void:
	_bind(&"inner_view", GameSettings.default_events(&"battle_heal"))
	assert_array(KeyBindings.clashes(&"inner_view", _first_key(&"battle_heal"))).is_empty()


func test_a_key_of_everywhere_clashes_with_both() -> void:
	_bind(&"inner_view", GameSettings.default_events(&"pause"))
	assert_array(KeyBindings.clashes(&"inner_view", _first_key(&"pause"))).contains([&"pause"])
	_bind(&"battle_heal", GameSettings.default_events(&"camera_zoom_in"))
	assert_array(KeyBindings.clashes(&"battle_heal", _first_key(&"camera_zoom_in"))).contains([&"camera_zoom_in"])


func _enter(alt: bool) -> InputEventKey:
	var e: InputEventKey = GameSettings.default_events(&"toggle_fullscreen")[1].duplicate()
	e.alt_pressed = alt
	e.pressed = true
	return e


func test_alt_and_enter_change_to_fullscreen_and_enter_alone_does_not() -> void:
	assert_bool(_enter(true).is_action_pressed(&"toggle_fullscreen")).is_true()
	assert_bool(_enter(false).is_action_pressed(&"toggle_fullscreen")).is_false()


## As the settings keep it: a key held together with Alt does not become the key alone.
func test_a_kept_key_keeps_its_alt() -> void:
	GameSettings._bind(&"toggle_fullscreen", [["key", int(_enter(true).get_physical_keycode_with_modifiers())]])
	assert_str(UiTheme.key_text(&"toggle_fullscreen")).is_equal("Alt+Enter")
	assert_bool(_enter(false).is_action_pressed(&"toggle_fullscreen")).is_false()
