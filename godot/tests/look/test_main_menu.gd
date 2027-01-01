extends GdUnitTestSuite
## `pause` in the main menu goes one menu back (`main_menu.gd`).

var _menu: Control


func before_test() -> void:
	_menu = auto_free(load("res://app/main_menu/main_menu.tscn").instantiate())
	add_child(_menu)


func after_test() -> void:
	_menu._show_menu(_menu._buttons)          # the menu that was open is kept for all


func _press() -> void:
	var e := InputEventAction.new()
	e.action = &"pause"
	e.pressed = true
	_menu._unhandled_input(e)


func test_it_leaves_a_submenu_and_stays_in_the_main_menu() -> void:
	for sub: Control in [_menu._battle_menu, _menu._world_menu]:
		_menu._show_menu(sub)
		_press()
		assert_bool(sub.visible).is_false()
		assert_bool(_menu._buttons.visible).is_true()
		_press()
		assert_bool(_menu._buttons.visible).is_true()


func test_it_leaves_the_keys_before_the_settings() -> void:
	_menu._show_settings()
	_menu._settings._show_keys(true)
	_press()
	assert_bool(_menu._settings.visible).is_true()
	assert_bool(_menu._settings._keys.visible).is_false()
	_press()
	assert_bool(_menu._settings.visible).is_false()
	assert_bool(_menu._buttons.visible).is_true()
