extends GdUnitTestSuite
## The card shows the whole draw, even when only the first knot can be taken.


func test_choose_and_undo_on_the_same_tree() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var g := Growth.fresh(&"raincrane", rng, 1)
	var card: GrowthCard = auto_free(GrowthCard.new())
	card.trying = true
	add_child(card)
	await card.open(g)
	var name_before: String = g.tree[0].entries[0].name
	var first := _button(card, name_before)
	assert_bool(first.disabled).is_false()
	assert_bool(_button(card, g.tree[-1].entries[0].name).disabled).is_true()
	assert_bool(card._tree_scroll.get_v_scroll_bar().visible).is_false()
	first.pressed.emit()
	for i in 5:
		await get_tree().process_frame
	assert_int(g.choices.size()).is_equal(1)
	assert_bool(_button(card, "✓ " + name_before).disabled).is_true()
	_button(card, "Undo last choice").pressed.emit()
	for i in 5:
		await get_tree().process_frame
	assert_array(g.choices).is_empty()
	assert_bool(_button(card, name_before).disabled).is_false()


func _button(card: GrowthCard, text: String) -> Button:
	for b: Button in card.find_children("*", "Button", true, false):
		if b.text == text:
			return b
	return null
