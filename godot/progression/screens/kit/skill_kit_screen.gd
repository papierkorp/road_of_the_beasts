extends Control
## The kit for skills to try by hand (a prototype; its rules in `SkillKit`): the parts on the left, the finished card with
## its price and its squares in the middle, who owns which effect on the right. Changes nothing and keeps nothing.

const OWNERS := {&"kin": "A Kin's", &"element": "An Element's", &"monster": "A monster's own"}
const TITLES := {&"kind": "Kind", &"effect": "Effect", &"whom": "Whom", &"amount": "How much", &"when": "When", &"lasts": "How long",
	&"ap": "AP", &"limit": "Limit", &"damage": "Damage", &"power": "Power", &"shape": "Shape", &"from": "From"}
## The rows on the left; two parts share one where both are short.
const ROWS: Array[Array] = [[&"kind"], [&"ap", &"limit"], [&"damage", &"power"], [&"shape"], [&"from"], [&"effect"], [&"amount"], [&"whom"], [&"when"], [&"lasts"]]
## Chosen from a list; the others are tiles beside each other.
const LISTS: Array[StringName] = [&"shape", &"from", &"when", &"limit", &"whom", &"amount"]
const LEFT := 780.0
const RIGHT := 430.0
const TITLE_WIDTH := 112.0
const PLATE_HEIGHT := 270.0
const HIT := UiTheme.WARN
const EXTRA := UiTheme.ACCENT

var card := {}
var _parts: VBoxContainer
var _name: Label
var _facts: Label
var _text: Label
var _ruler: Control
var _verdict: Label
var _costs: Label
var _plate: Control
var _legend: HFlowContainer
var _hints: Label
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.ground_rect())
	add_child(PauseMenu.new())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var page := _box(margin, 12)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	page.add_child(bar)
	_button(bar, "Back", func() -> void: PauseMenu.to_main_menu(get_tree()))
	bar.add_child(UiTheme.title("Skill Kit"))
	var note := UiTheme.label("Draft to try out: nothing here is in the battle yet, nothing is kept.", 20, UiTheme.DIM)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(note)
	_button(bar, "Draw a random card", func() -> void: show_card(SkillKit.random(_rng)))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(columns)
	_parts = _box(columns, 8)
	_parts.custom_minimum_size.x = LEFT
	_make_card(columns)
	_make_tables(columns)
	_rng.randomize()
	show_card(SkillKit.basic(&"kin_stone"))


## Shows a card; what does not go together in it is put right first.
func show_card(c: Dictionary) -> void:
	card = SkillKit.fit(c)
	_fill_parts()
	_name.text = _title_of(card)
	var facts: Array[String] = ["%s %s" % [SkillKit.MARKS[card.kind], SkillKit.KINDS[card.kind]]]
	if card.ap > 0:
		facts.append("%d AP" % card.ap)
	facts.append(String(OWNERS[card.owner]) + (" (%s)" % NxContent.tree_name(card.who) if card.who != &"" else ""))
	_facts.text = "  ·  ".join(facts)
	_text.text = SkillKit.text(card)
	var over := SkillKit.points(card) - SkillKit.budget(card)
	_verdict.text = "%d of %d points: %s" % [SkillKit.points(card), SkillKit.budget(card), SkillKit.verdict(card)]
	_verdict.add_theme_color_override("font_color", UiTheme.WARN if over > 0 else (UiTheme.GOOD if over == 0 else UiTheme.TEXT))
	_costs.text = "  ·  ".join(SkillKit.costs(card).map(func(p: Array) -> String: return "%s: %d" % p))
	_hints.text = "\n".join(SkillKit.hints(card).map(func(h: String) -> String: return "• " + h))
	_fill_legend()
	_ruler.queue_redraw()
	_plate.queue_redraw()


## The name of today's skill where the card is a basic one.
func _title_of(c: Dictionary) -> String:
	if c.who != &"" and c == SkillKit.basic(c.who):
		return SkillKit.basic_skill(c.who).display_name
	return "%s %s" % [NxContent.tree_name(c.who) if c.who != &"" else "Own", SkillKit.KINDS[c.kind]]


# --- the parts -------------------------------------------------------------------------------------------------------

func _fill_parts() -> void:
	for old in _parts.get_children():
		_parts.remove_child(old)
		old.queue_free()                                   # one of them may be the button that was just pressed
	var row := _row("For whom")
	for owner_id: StringName in OWNERS:
		_tile(row, OWNERS[owner_id], card.owner == owner_id, "", _take_owner.bind(owner_id))
	var ids := SkillKit.pools(card.owner)
	if not ids.is_empty():
		var found: Array[Dictionary] = []
		for id in ids:
			found.append({value = id, text = NxContent.tree_name(id), why = ""})
		_list(row, found, card.who, func(id: StringName) -> void: show_card(SkillKit.basic(id)))
	for parts: Array in ROWS:
		row = _row(TITLES[parts[0]])
		for part: StringName in parts:
			if part != parts[0]:
				row.add_child(_side_title(TITLES[part]))
			var found := SkillKit.options(part, card)
			if part == &"effect":
				_effects(row, found)
			elif found.size() == 1:
				var only := UiTheme.label("Nothing to choose" if found[0].value is StringName and found[0].value == SkillKit.NONE and part == &"when" else found[0].text, 20, UiTheme.DIM)
				only.custom_minimum_size.y = 44
				only.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				row.add_child(only)
			elif part in LISTS:
				_list(row, found, card[part], _take.bind(part))
			else:
				for o in found:
					_tile(row, o.text, card[part] == o.value, o.why, _take.bind(o.value, part))


func _take(value: Variant, part: StringName) -> void:
	var c := card.duplicate()
	c[part] = value
	show_card(c)


func _take_owner(id: StringName) -> void:
	var ids := SkillKit.pools(id)
	show_card(SkillKit.monster_card(SkillKit.MONSTER_ONLY.size() - 1) if ids.is_empty() else SkillKit.basic(ids[0]))


func _row(title: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_parts.add_child(row)
	var l := _side_title(title)
	l.custom_minimum_size.x = TITLE_WIDTH
	row.add_child(l)
	return row


func _side_title(title: String) -> Label:
	var l := UiTheme.label(title, 21, UiTheme.ACCENT)
	l.custom_minimum_size.y = 44
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	return l


func _tile(parent: Control, text: String, chosen: bool, why: String, action: Callable) -> Button:
	var b := _button(parent, text, action)
	b.toggle_mode = true
	b.set_pressed_no_signal(chosen)
	b.disabled = why != ""
	b.tooltip_text = _upper(why)
	return b


func _list(parent: Control, found: Array[Dictionary], chosen: Variant, action: Callable) -> void:
	var o := OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	o.custom_minimum_size = Vector2(0, 44)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.clip_text = true
	o.fit_to_longest_item = false
	_slim(o)
	parent.add_child(o)
	for k in found.size():
		var may: bool = found[k].why == ""
		o.add_item(found[k].text if may else "%s   – %s" % [found[k].text, found[k].why])
		o.set_item_disabled(k, not may)
		if may and found[k].value == chosen:
			o.select(k)
	o.get_popup().max_size = Vector2i(1100, 900)
	o.item_selected.connect(func(k: int) -> void: action.call(found[k].value))


## The effects as tiles, with whose they are under the name.
func _effects(parent: Control, found: Array[Dictionary]) -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(grid)
	for o in found:
		var b := _tile(grid, "", card.effect == o.value, o.why, _take.bind(o.value, &"effect"))
		b.custom_minimum_size = Vector2(0, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lines := _box(b, -4)
		lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lines.alignment = BoxContainer.ALIGNMENT_CENTER
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ink := UiTheme.LACQUER if b.button_pressed else UiTheme.TEXT
		if b.disabled:
			ink = Color(UiTheme.DIM, 0.75)
		var whose := ", ".join(SkillKit.owners_of(o.value))
		if o.value == SkillKit.NONE:
			whose = "the Rush is it" if card.who == &"kin_scaled" else ("needs one" if o.why != "" else "plain")
		for line: Array in [[o.text, 20], [whose, 16]]:
			var l := UiTheme.label(line[0], line[1], ink)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lines.add_child(l)


# --- the card --------------------------------------------------------------------------------------------------------

func _make_card(columns: Control) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(panel)
	var col := _box(panel, 8)
	_name = UiTheme.title("", 32)
	col.add_child(_name)
	_facts = UiTheme.label("", 21, UiTheme.DIM)
	col.add_child(_facts)
	_text = UiTheme.label("", 24, UiTheme.TEXT, true)
	_text.custom_minimum_size.y = 140
	col.add_child(_text)
	_plate = Control.new()
	_plate.custom_minimum_size = Vector2(0, PLATE_HEIGHT)
	_plate.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_plate.draw.connect(_draw_plate)
	col.add_child(_plate)
	_legend = HFlowContainer.new()
	_legend.alignment = FlowContainer.ALIGNMENT_CENTER
	_legend.add_theme_constant_override("h_separation", 18)
	col.add_child(_legend)
	col.add_child(HSeparator.new())
	_verdict = UiTheme.label("", 24)
	col.add_child(_verdict)
	_ruler = Control.new()
	_ruler.custom_minimum_size.y = 24
	_ruler.draw.connect(_draw_ruler)
	col.add_child(_ruler)
	_costs = UiTheme.label("", 20, UiTheme.TEXT, true)
	col.add_child(_costs)
	_hints = UiTheme.label("", 19, UiTheme.DIM, true)
	col.add_child(_hints)


## A box for every point of the budget, filled as far as the card uses it; what is above stands in red behind it.
func _draw_ruler() -> void:
	var used := SkillKit.points(card)
	var most := SkillKit.budget(card)
	for k in maxi(used, most):
		var r := Rect2(k * 40.0 + (10.0 if k >= most else 0.0), 0, 34, 20)
		if k < used:
			_ruler.draw_rect(r, UiTheme.GOOD if k < most else UiTheme.WARN)
		_ruler.draw_rect(r, UiTheme.BRONZE, false, 2.0)


## The squares of the card, its Copy facing up. The place it goes out from is the middle of the shape.
func _draw_plate() -> void:
	var hit := SkillKit.squares(card.shape)
	var more := SkillKit.more_squares(card)
	var user := Vector2i.ZERO                             # where the Copy stands, seen from the middle of the shape
	if String(card.from).begins_with("square"):
		user = Vector2i(-String(card.from).right(1).to_int(), 0)
	var low := Vector2i(-1, -2).min(user)
	var high := Vector2i(2, 2)
	for o: Vector2i in hit + more:
		low = low.min(o)
		high = high.max(o)
	var wide := maxi(absi(low.y), high.y)
	var count := Vector2i(wide * 2 + 1, high.x - low.x + 1)
	var cell := minf(64.0, minf(_plate.size.x / count.x, _plate.size.y / count.y))
	var start := (_plate.size - Vector2(count) * cell) / 2.0
	for x in range(low.x, high.x + 1):
		for y in range(-wide, wide + 1):
			var o := Vector2i(x, y)
			var r := Rect2(start + Vector2(y + wide, high.x - x) * cell, Vector2(cell, cell)).grow(-2.0)
			_plate.draw_rect(r, UiTheme.LACQUER.lerp(UiTheme.TEXT, 0.12))
			if hit.has(o):
				_plate.draw_rect(r, HIT)
			elif more.has(o):
				_plate.draw_rect(r, Color(EXTRA, 0.35))
				_plate.draw_rect(r.grow(-2.0), EXTRA, false, 3.0)
			if o == user:
				_draw_user(r, card.from == &"statue")
			elif o == SkillKit.landing(card.shape) and o != Vector2i.ZERO:
				_plate.draw_arc(r.get_center(), cell * 0.28, 0, TAU, 32, UiTheme.TEXT, 3.0, true)


## A Copy as a disc with an arrow the way it faces; a Statue, which faces nowhere, as a square.
func _draw_user(r: Rect2, statue: bool) -> void:
	var c := r.get_center()
	var s := r.size.x
	if statue:
		_plate.draw_rect(r.grow(-s * 0.2), UiTheme.TEXT)
		return
	_plate.draw_circle(c, s * 0.36, UiTheme.TEXT, true, -1.0, true)
	_plate.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s * 0.28), c + Vector2(s * 0.2, s * 0.1), c + Vector2(-s * 0.2, s * 0.1)]), UiTheme.JADE_DEEP)


func _fill_legend() -> void:
	for old in _legend.get_children():
		_legend.remove_child(old)
		old.queue_free()
	_mark(UiTheme.TEXT, "its Statue" if card.from == &"statue" else ("each own Copy, facing up" if card.from == &"every" else "its Copy, facing up"))
	if card.shape == SkillKit.NONE:
		_legend.add_child(UiTheme.label("no squares", 19, UiTheme.DIM))
		return
	_mark(HIT, "its squares" if card.damage == 0 or SkillKit.runs(card.shape) else "strikes")
	if not SkillKit.more_squares(card).is_empty():
		_mark(EXTRA, "light mark" if card.effect == &"light" else "with the Rise")
	if card.from == &"two":
		_legend.add_child(UiTheme.label("the same around its Statue", 19, UiTheme.DIM))
	if SkillKit.landing(card.shape) != Vector2i.ZERO:
		_legend.add_child(UiTheme.label("○ where it lands", 19, UiTheme.DIM))


func _mark(color: Color, text: String) -> void:
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 6)
	var dot := ColorRect.new()
	dot.color = color
	dot.custom_minimum_size = Vector2(18, 18)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pair.add_child(dot)
	pair.add_child(UiTheme.label(text, 19, UiTheme.DIM))
	_legend.add_child(pair)


# --- who has what ----------------------------------------------------------------------------------------------------

func _make_tables(columns: Control) -> void:
	var col := _box(columns, 3)
	col.custom_minimum_size.x = RIGHT
	col.add_child(UiTheme.title("Who has what (draft)", 26))
	col.add_child(UiTheme.label("A row loads its basic card.", 19, UiTheme.DIM))
	for part: Array in [["Elements, on their Surge", &"element"], ["Kins, on their Strike", &"kin"]]:
		col.add_child(UiTheme.label(part[0], 21, UiTheme.ACCENT))
		for id in SkillKit.pools(part[1]):
			_line(col, NxContent.tree_name(id), SkillKit.POOLS[id].short, func() -> void: show_card(SkillKit.basic(id)))
	col.add_child(UiTheme.label("Monsters alone", 21, UiTheme.ACCENT))
	for i in SkillKit.MONSTER_ONLY.size():
		_line(col, SkillKit.MONSTER_ONLY[i].name, SkillKit.MONSTER_ONLY[i].short, func() -> void: show_card(SkillKit.monster_card(i)))


func _line(parent: Control, name_text: String, what: String, action: Callable) -> void:
	var b := _button(parent, "", action)
	b.custom_minimum_size = Vector2(0, 33)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10
	b.add_child(row)
	for part: Array in [[name_text, UiTheme.TEXT, 112], [what, UiTheme.TEXT, 0]]:
		var l := UiTheme.label(part[0], 20, part[1])
		l.custom_minimum_size.x = part[2]
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(l)


# --- small things ----------------------------------------------------------------------------------------------------

func _box(parent: Node, gap: int) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	parent.add_child(b)
	return b


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	_slim(b)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


## Less air inside a tile than the look gives it, so that all parts stand on one screen.
func _slim(b: Button) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var s: StyleBox = theme.get_stylebox(state, "Button").duplicate()
		s.set_content_margin_all(6.0)
		s.content_margin_left = 10.0
		s.content_margin_right = 10.0
		b.add_theme_stylebox_override(state, s)


func _upper(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)
