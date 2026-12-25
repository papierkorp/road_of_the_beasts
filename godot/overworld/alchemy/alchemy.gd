extends Control
## The cauldron to try (a prototype, task T87; rules in `alchemy_rules.gd`): each turn put an ingredient in or wait,
## and seal when what lies in the pot is ripe. The level of the craft can be switched to see what each adds. The herbal
## holds what was seen and found, until the game is closed; nothing is kept and nothing costs.

const CELL := 26.0
## The squares a bar has at least: as many for every ingredient, so that its length tells nothing.
const BAR := 12

## What is known of each ingredient: the cooking seen (value -> true) and its found properties. Only what was seen is
## shown; nothing is filled in.
## And the pills made, by name.
static var _known := {}
static var _pills := {}
static var _level := 1

var _brew := {}
var _fire := AlchemyRules.LOW
var _sealed := false
var _pot: Control
var _ingredients: Array[Button] = []
var _levels: Array[Button] = []
var _fire_button: Button
var _wait: Button
var _seal: Button
var _state: Label
var _result: Label
var _herbal: RichTextLabel


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.ground_rect())
	add_child(PauseMenu.new())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	margin.add_child(columns)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(300, 0)
	left.add_theme_constant_override("separation", 6)
	columns.add_child(left)
	_text(left, "Put in")
	for i in AlchemyRules.INGREDIENTS.size():
		var def: Dictionary = AlchemyRules.INGREDIENTS[i]
		_ingredients.append(_button(left, "%s · %s" % [def.name, def.element], _act.bind(i)))

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 12)
	columns.add_child(middle)
	var levels := HBoxContainer.new()
	levels.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_child(levels)
	for i in AlchemyRules.LEVELS.size():
		var b := _button(levels, "Level %d" % (i + 1), _set_level.bind(i + 1))
		b.toggle_mode = true
		_levels.append(b)
	_text(middle, "Each turn all in the pot cooks. Seal while two are ripe: a property they share becomes the pill.")
	_state = _text(middle, "")
	_pot = Control.new()
	_pot.custom_minimum_size = Vector2(600, 330)
	_pot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_pot.draw.connect(_draw_pot)
	middle.add_child(_pot)
	var acts := HBoxContainer.new()
	acts.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_child(acts)
	_fire_button = _button(acts, "", func() -> void:
		_fire = AlchemyRules.HIGH if _fire == AlchemyRules.LOW else AlchemyRules.LOW
		_refresh())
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
	_herbal.custom_minimum_size = Vector2(520, 0)
	_herbal.add_theme_font_size_override("normal_font_size", 20)
	_herbal.add_theme_font_size_override("bold_font_size", 20)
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


func _set_level(level: int) -> void:
	_level = level
	_new_brew()


func _new_brew() -> void:
	_brew = AlchemyRules.start(_level)
	_fire = AlchemyRules.LOW
	_sealed = false
	_result.text = ""
	_refresh()


func _knows(id: int) -> Dictionary:
	if not _known.has(id):
		_known[id] = {seen = {}, props = {}}
	return _known[id]


func _act(act: int) -> void:
	if _sealed or not AlchemyRules.can(_brew, act):
		return
	_brew = AlchemyRules.step(_brew, act, _fire)
	for p: Dictionary in _brew.pot:
		_knows(p.id).seen[p.cooked] = true
	_refresh()


func _finish() -> void:
	if _sealed or _brew.pot.size() < 2:
		return
	_sealed = true
	var effects := AlchemyRules.seal(_brew)
	if effects.is_empty():
		_result.text = "Ash. No two ripe ingredients share a property."
	else:
		for p: Dictionary in _brew.pot:
			if AlchemyRules.state(p.id, p.cooked) == 0:
				for prop: String in AlchemyRules.props(p.id, _brew.level):
					if effects.has(prop):
						_knows(p.id).props[prop] = true
		var harm := effects.filter(func(e: String) -> bool: return AlchemyRules.BAD.has(e))
		var name := "Pill of " + " and ".join(PackedStringArray(effects))
		var new := not _pills.has(name)
		_pills[name] = " + ".join(PackedStringArray(_brew.pot.map(func(p: Dictionary) -> String:
				return AlchemyRules.INGREDIENTS[p.id].name)))
		_result.text = "%s%s%s" % ["New in your herbal!
" if new else "", name,
				"
It carries something harmful." if not harm.is_empty() else ""]
	_refresh()


func _refresh() -> void:
	var rule: Dictionary = AlchemyRules.LEVELS[_level - 1]
	for i in _ingredients.size():
		_ingredients[i].visible = i < rule.ingredients
		_ingredients[i].disabled = _sealed or not AlchemyRules.can(_brew, i)
	for i in _levels.size():
		_levels[i].button_pressed = i == _level - 1
	_fire_button.visible = _level >= 2
	_fire_button.text = "Fire: %s" % ("high (2)" if _fire == AlchemyRules.HIGH else "low (1)")
	_fire_button.disabled = _sealed
	_wait.disabled = _sealed or not AlchemyRules.can(_brew, AlchemyRules.WAIT)
	_seal.disabled = _sealed or _brew.pot.size() < 2
	_state.text = "Level %d: %s\nTurn %d of %d · %d places in the pot" % [_level, rule.note, _brew.turn, AlchemyRules.TURNS,
			rule.pot]
	_book_text()
	_pot.queue_redraw()


## Each ingredient in the pot as a bar of its cooking: green where ripe, black where burnt, `?` where not yet known.
func _draw_pot() -> void:
	var font := UiTheme.text_font(600)
	var places: int = AlchemyRules.LEVELS[_level - 1].pot
	for i in places:
		var top := i * 108.0
		var box := Rect2(0, top, 600, 98)
		_pot.draw_rect(box, UiTheme.PAPER_SHADE)
		_pot.draw_rect(box, UiTheme.INK_SOFT, false, 2.0)
		if i >= _brew.pot.size():
			_pot.draw_string(font, Vector2(16, top + 56), "empty", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiTheme.INK_SOFT)
			continue
		var p: Dictionary = _brew.pot[i]
		var k := _knows(p.id)
		var now := AlchemyRules.state(p.id, p.cooked)
		_pot.draw_string(font, Vector2(16, top + 32), AlchemyRules.INGREDIENTS[p.id].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
				UiTheme.INK)
		_pot.draw_string(font, Vector2(340, top + 32), ["raw", "RIPE", "burnt"][now + 1], HORIZONTAL_ALIGNMENT_RIGHT, 244, 22,
				[UiTheme.INK_SOFT, UiTheme.JADE, UiTheme.CINNABAR][now + 1])
		var cells := maxi(BAR, p.cooked)
		var wide := minf(CELL, 568.0 / cells)
		for c in range(1, cells + 1):
			var r := Rect2(16.0 + (c - 1) * wide, top + 50, wide - 3, CELL)
			var known: bool = k.seen.has(c)
			var color: Color = UiTheme.PAPER_LIGHT
			if known:
				color = [Color(0.72, 0.68, 0.56), UiTheme.JADE, Color(0.16, 0.12, 0.1)][AlchemyRules.state(p.id, c) + 1]
			_pot.draw_rect(r, color)
			_pot.draw_rect(r, UiTheme.INK_SOFT, false, 1.0)
			if not known:
				_pot.draw_string(font, r.position + Vector2(0, 19), "?", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 16, UiTheme.INK_SOFT)
			if c == p.cooked:
				_pot.draw_rect(r.grow(3), UiTheme.CINNABAR, false, 4.0)


## The herbal as a table: each ingredient of the level with its properties and the turns it is ripe.
func _book_text() -> void:
	var t := "[font_size=28]Herbal[/font_size]\n\n[table=3]"
	for head: String in ["Ingredient", "Properties", "Ripe at"]:
		t += _cell("[b]%s[/b]" % head, UiTheme.JADE_DEEP)
	for i in AlchemyRules.LEVELS[_level - 1].ingredients:
		var def: Dictionary = AlchemyRules.INGREDIENTS[i]
		var k: Dictionary = _known.get(i, {seen = {}, props = {}})
		var back: Color = UiTheme.LACQUER_LIGHT if i % 2 == 0 else UiTheme.LACQUER
		var all := AlchemyRules.props(i, _level)
		var props := PackedStringArray()
		for n in all.size():
			props.append(all[n] if n == 0 or k.props.has(all[n]) else "?")
		t += _cell(def.name, back) + _cell(", ".join(props), back) \
				+ _cell(_ripe_seen(i, k.seen), back)
	t += "[/table]\n"
	if not _pills.is_empty():
		t += "\n[b]Pills made[/b]\n"
		for name: String in _pills:
			t += "%s: %s\n" % [name, _pills[name]]
	_herbal.text = t


## The ripe turns of ingredient `id` as far as seen: "?" at an end that is not yet known to be one.
func _ripe_seen(id: int, seen: Dictionary) -> String:
	var ripe := seen.keys().filter(func(c: int) -> bool: return AlchemyRules.state(id, c) == 0)
	if ripe.is_empty():
		return "?"
	ripe.sort()
	var low: int = ripe.front()
	var high: int = ripe.back()
	# an end is known when the turn beyond it was seen not ripe
	var from := str(low) if low == 1 or seen.has(low - 1) else "? – %d" % low
	var to_known := seen.has(high + 1)
	if low == high:
		return from if to_known else "%s – ?" % from
	return "%s – %d%s" % [from, high, "" if to_known else " – ?"]


func _cell(text: String, back: Color) -> String:
	return "[cell bg=#%s padding=8,4,8,4]%s[/cell]" % [back.to_html(false), text]
