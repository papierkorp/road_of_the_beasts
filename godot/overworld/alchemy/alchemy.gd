extends Control
## The cauldron to try (a prototype, task T87; rules in `alchemy_rules.gd`): each turn put an ingredient in, stoke or
## damp the fire or wait; seal when what lies in the pot is fragrant. The herbal holds what was seen and found, until
## the game is closed; nothing is kept and nothing costs.

## What was seen of each ingredient: {low, high: the least and most cooking seen fragrant, burnt: the least seen burnt,
## props: known}. And the pills made, by name.
static var _known := {}
static var _pills := {}

var _brew := AlchemyRules.start()
var _sealed := false
var _pot: Control
var _ingredients: Array[Button] = []
var _stoke: Button
var _damp: Button
var _wait: Button
var _seal: Button
var _state: Label
var _result: Label
var _herbal: RichTextLabel
var _time := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.paper_rect())
	add_child(PauseMenu.new())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 32)
	margin.add_child(columns)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(360, 0)
	left.add_theme_constant_override("separation", 6)
	columns.add_child(left)
	_text(left, "Put in (once each, %d at most)" % AlchemyRules.POT)
	for i in AlchemyRules.INGREDIENTS.size():
		var def: Dictionary = AlchemyRules.INGREDIENTS[i]
		var fire: String = "" if def.fire == 0 else "  (fire %+d)" % def.fire
		var b := _button(left, "%s · %s%s" % [def.name, def.element, fire], _act.bind(i))
		_ingredients.append(b)

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 12)
	columns.add_child(middle)
	_text(middle, "Each act takes a turn, then everything in the pot cooks by the fire (low 1, middle 2, high 3).\nSeal while they are fragrant: a property two of them share becomes the pill.")
	_state = _text(middle, "")
	_pot = Control.new()
	_pot.custom_minimum_size = Vector2(560, 420)
	_pot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_pot.draw.connect(_draw_pot)
	middle.add_child(_pot)
	var acts := HBoxContainer.new()
	acts.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_child(acts)
	_stoke = _button(acts, "Stoke the fire", _act.bind(AlchemyRules.STOKE))
	_damp = _button(acts, "Damp the fire", _act.bind(AlchemyRules.DAMP))
	_wait = _button(acts, "Wait", _act.bind(AlchemyRules.WAIT))
	_seal = _button(acts, "Seal the cauldron", _finish)
	var more := HBoxContainer.new()
	more.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_child(more)
	_button(more, "New brew", _new_brew)
	_button(more, "Main menu", func() -> void: PauseMenu.to_main_menu(get_tree()))
	_result = _text(middle, "")

	_herbal = RichTextLabel.new()
	_herbal.bbcode_enabled = true
	_herbal.custom_minimum_size = Vector2(540, 0)
	_herbal.add_theme_font_size_override("normal_font_size", 17)
	_herbal.add_theme_font_size_override("bold_font_size", 17)
	columns.add_child(_herbal)
	_new_brew()


func _text(parent: Control, text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 46)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _new_brew() -> void:
	_brew = AlchemyRules.start()
	_sealed = false
	_result.text = ""
	_refresh()


func _act(act: int) -> void:
	if _sealed or not AlchemyRules.can(_brew, act):
		return
	_brew = AlchemyRules.step(_brew, act)
	for p: Dictionary in _brew.pot:
		var k := _knows(p.id)
		match AlchemyRules.state(p):
			0:
				k.low = mini(k.low, p.cooked)
				k.high = maxi(k.high, p.cooked)
			1:
				k.burnt = mini(k.burnt, p.cooked)
	_refresh()


func _knows(id: int) -> Dictionary:
	if not _known.has(id):
		_known[id] = {low = 99, high = 0, burnt = 99, props = {}}
	return _known[id]


func _finish() -> void:
	if _sealed or _brew.pot.size() < 2:
		return
	_sealed = true
	var pill := AlchemyRules.seal(_brew)
	var effects: Array = pill.effects
	if effects.is_empty():
		_result.text = "Ash. No two fragrant ingredients share a property."
	else:
		for p: Dictionary in _brew.pot:
			if AlchemyRules.state(p) == 0:
				for prop: String in AlchemyRules.INGREDIENTS[p.id].props:
					if effects.has(prop):
						_knows(p.id).props[prop] = true
		var bad := effects.filter(func(e: String) -> bool: return AlchemyRules.BAD.has(e))
		var name := "Pill of " + " and ".join(PackedStringArray(effects))
		var new := not _pills.has(name)
		_pills[name] = " + ".join(PackedStringArray(_brew.pot.map(func(p: Dictionary) -> String:
				return AlchemyRules.INGREDIENTS[p.id].name)))
		_result.text = "%s%s %s%s" % ["New in your herbal!\n" if new else "", pill.grade, name,
				"  (it carries something harmful)" if not bad.is_empty() else ""]
	_refresh()


func _refresh() -> void:
	for i in _ingredients.size():
		_ingredients[i].disabled = _sealed or not AlchemyRules.can(_brew, i)
	_stoke.disabled = _sealed or not AlchemyRules.can(_brew, AlchemyRules.STOKE)
	_damp.disabled = _sealed or not AlchemyRules.can(_brew, AlchemyRules.DAMP)
	_wait.disabled = _sealed or not AlchemyRules.can(_brew, AlchemyRules.WAIT)
	_seal.disabled = _sealed or _brew.pot.size() < 2
	_state.text = "Turn %d of %d · fire %s" % [_brew.turn, AlchemyRules.TURNS,
			["", "low", "middle", "high"][_brew.fire]]
	_book_text()
	_pot.queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_pot.queue_redraw()


func _draw_pot() -> void:
	var font := UiTheme.text_font(600)
	var mid := Vector2(280, 210)
	# the fire, higher and wider the hotter
	for i in 2 + _brew.fire * 2:
		var x: float = mid.x + (i - (1 + _brew.fire * 2) / 2.0) * 42.0
		var h: float = 30.0 + _brew.fire * 20.0 + sin(_time * 9.0 + i * 1.7) * 7.0
		var base := Vector2(x, 400)
		_pot.draw_colored_polygon(PackedVector2Array([base + Vector2(-20, 0), base + Vector2(0, -h), base + Vector2(20, 0)]),
				Color(0.86, 0.35, 0.14))
		_pot.draw_colored_polygon(PackedVector2Array([base + Vector2(-10, 0), base + Vector2(0, -h * 0.55),
				base + Vector2(10, 0)]), Color(0.98, 0.76, 0.24))
	_pot.draw_circle(mid, 165.0, UiTheme.INK)
	_pot.draw_circle(mid, 150.0, Color(0.36, 0.27, 0.19))
	for i in _brew.pot.size():
		var p: Dictionary = _brew.pot[i]
		var r := Rect2(mid.x - 115, mid.y - 110 + i * 76.0, 230, 66)
		var color: Color = {"raw": Color(0.55, 0.62, 0.5), "softening": Color(0.62, 0.66, 0.36),
				"fragrant": UiTheme.JADE, "deepening": Color(0.66, 0.45, 0.1), "burnt": Color(0.1, 0.08, 0.07)}[AlchemyRules.sign_of(p)]
		_pot.draw_rect(r, color)
		_pot.draw_rect(r, UiTheme.PAPER, false, 2.0)
		_pot.draw_string(font, r.position + Vector2(12, 27), AlchemyRules.INGREDIENTS[p.id].name, HORIZONTAL_ALIGNMENT_LEFT,
				-1, 22, Color.WHITE)
		_pot.draw_string(font, r.position + Vector2(12, 55), "%s · cooked %d" % [AlchemyRules.sign_of(p), p.cooked],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)


## The herbal as a table: each ingredient with its properties, the cooking it was seen fragrant at and burnt at.
func _book_text() -> void:
	var t := "[font_size=28]Herbal[/font_size]\n\n[table=4]"
	for head: String in ["Ingredient", "Properties", "Fragrant", "Burnt"]:
		t += _cell("[b]%s[/b]" % head, UiTheme.PAPER_SHADE)
	for i in AlchemyRules.INGREDIENTS.size():
		var def: Dictionary = AlchemyRules.INGREDIENTS[i]
		var k: Dictionary = _known.get(i, {low = 99, high = 0, burnt = 99, props = {}})
		var back: Color = UiTheme.PAPER_LIGHT if i % 2 == 0 else UiTheme.PAPER
		var props := PackedStringArray(def.props.map(func(p: String) -> String: return p if k.props.has(p) else "?"))
		var ripe: String = "–" if k.high == 0 else str(k.low) if k.low == k.high else "%d to %d" % [k.low, k.high]
		t += _cell(def.name, back) + _cell("\n".join(props), back) + _cell(ripe, back) \
				+ _cell("–" if k.burnt == 99 else "from %d" % k.burnt, back)
	t += "[/table]\n"
	if not _pills.is_empty():
		t += "\n[b]Pills made[/b]\n"
		for name: String in _pills:
			t += "%s: %s\n" % [name, _pills[name]]
	_herbal.text = t


func _cell(text: String, back: Color) -> String:
	return "[cell bg=#%s padding=8,4,8,4]%s[/cell]" % [back.to_html(false), text]
