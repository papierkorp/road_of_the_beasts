class_name GrowthCard
extends CanvasLayer
## The card of one who grows (`Growth`), the one place where nodes are learned: its branches side by side, each with its
## price now and what makes it cheaper, and every node to learn. The inner world opens it by speaking to a monster, the
## setup of the battle by a button. And a list of all who grow (the Heart). `pause` closes it. `changed` after every
## change.

signal changed

## What helps one who grows now, `func(g: Dictionary) -> Dictionary` (branch → keys of `Growth.HELP`).
var fits_of := func(_g: Dictionary) -> Dictionary: return {}
## Where it lives, in words, `func(g: Dictionary) -> String`.
var place_of := func(_g: Dictionary) -> String: return ""
## Opened by the setup of the battle, to try things out: the rank is set there, and emptying a branch costs nothing.
var trying := false

var _panel: PanelContainer
var _box: VBoxContainer
## The list the card was opened from: {title, all}, or {}.
var _list := {}


func _init() -> void:
	layer = 30
	visible = false


func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(UiTheme.INK, 0.45)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.theme = UiTheme.create()
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 40)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	_panel.add_child(_box)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"inner_talk")):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	visible = false
	_list = {}


## The list `all` of those who grow; a press opens the card of one.
func open_list(title: String, all: Array) -> void:
	_list = {title = title, all = all}
	_clear()
	var bar := _bar(title)
	_button(bar, "Close (%s)" % UiTheme.key_text(&"pause"), close)
	_say("The five numbers are what a node costs now: own skill · Kin · Element · stats · special.")
	var rows := _scroll(_box)
	for g: Dictionary in all:
		var fits: Dictionary = fits_of.call(g)
		var costs := Growth.branches(g).map(func(b: String) -> String:
			return str(Growth.COST[(fits.get(b, []) as Array).size()]))
		var b := _button(rows, "%s  ·  %s  ·  %d of %d SP left  ·  %s  ·  %s" % [Growth.name_of(g), Growth.rank_name(g.rank),
				Growth.left(g), Growth.total(g), " · ".join(costs), place_of.call(g)], open.bind(g))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	visible = true


func open(g: Dictionary) -> void:
	_clear()
	var fits: Dictionary = fits_of.call(g)
	var talent := "" if Growth.is_tamer(g) else "  ·  %s" % NxContent.TALENT_NAMES[g.talent - 1]
	var bar := _bar("%s  ·  %s%s  ·  %d of %d SP left" % [Growth.name_of(g), Growth.rank_name(g.rank), talent,
			Growth.left(g), Growth.total(g)])
	# aids to try it out: in the game steps are won
	if not trying:
		var step := _button(bar, "A step up (test)", func() -> void:
			g.rank += 1
			_done(g))
		step.disabled = g.rank >= Growth.max_rank()
	_button(bar, "Start anew (test)", func() -> void:
		if not trying:
			g.rank = 0
		for b in Growth.branches(g):
			Growth.empty(g, b)
		if Growth.is_tamer(g):
			g.skills.clear()
		g.carried.clear()
		_done(g))
	if not _list.is_empty():
		_button(bar, "Back to the list", func() -> void: open_list(_list.title, _list.all))
	_button(bar, "Close (%s)" % UiTheme.key_text(&"pause"), close)
	if place_of.call(g) != "":
		_say(place_of.call(g))
	if Growth.is_tamer(g):
		_tamer_skills(g)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	_box.add_child(columns)
	for branch in Growth.branches(g):
		_branch(columns, g, branch, fits)
	visible = true


func _done(g: Dictionary) -> void:
	changed.emit()
	open(g)


## A branch as a column: its name and price, what makes it cheaper, emptying it, its nodes.
func _branch(parent: Control, g: Dictionary, branch: String, fits: Dictionary) -> void:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	parent.add_child(col)
	var helps: Array = fits.get(branch, [])
	var head := _label(col, "%s  ·  %d SP" % [Growth.branch_name(g, branch), Growth.COST[helps.size()]], 20)
	head.add_theme_color_override("font_color", UiTheme.ACCENT)
	var bond: Array = g.bonds.get(branch, [])
	for help: Array in Growth.HELP[branch]:
		var on := helps.has(help[0])
		var l := _label(col, "%s %s%s" % ["✓" if on else "○", help[1], "  (bound)" if bond.has(help[0]) else ""], 14)
		l.add_theme_color_override("font_color", UiTheme.GOOD if on else UiTheme.DIM)
	var had := Growth.learned(g, branch)
	var free := trying or helps.size() == 2
	var wipe := _button(col, "Empty: %d SP back, %s" % [had.sp, "free" if free else "costs Qi (how much is open)"], func() -> void:
		Growth.empty(g, branch)
		_done(g))
	wipe.add_theme_font_size_override("font_size", 14)
	wipe.disabled = had.count == 0
	var rows := _scroll(col)
	var tamer := Growth.is_tamer(g)
	for n in Growth.nodes(g, branch):
		if tamer and n.effect != "passive" and not g.skills.has(StringName(n.target)):
			continue
		var why := Growth.why_not(g, branch, n, fits)
		var has := why == "learned"
		var cost := Growth.price(n, helps.size())
		var what: String = NxContent.tamer_skill(StringName(n.target)).display_name + ": " if tamer and n.effect != "passive" else ""
		var line := "%s%s%s" % ["     " if String(n.needs) != "" else "", what, n.name]
		if has:
			line += "  ·  %d SP" % g.nodes[n.id]
		else:
			line += "  ·  %s%s" % ["free" if cost == 0 else "%d SP" % cost, "" if why == "" else "  (%s)" % why]
		var x := _button(rows, line, func() -> void:
			Growth.learn(g, branch, n, fits)
			_done(g))
		x.alignment = HORIZONTAL_ALIGNMENT_LEFT
		x.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		x.add_theme_font_size_override("font_size", 14)
		x.tooltip_text = "%s\n%s" % [line.strip_edges(), NxContent.tamer_node_text(n) if tamer else "%s: %s" % [NxContent.node_kind(n), NxContent.node_text(n)]]
		x.disabled = why != ""
		if has:                                    # inked through, as a chosen button
			x.add_theme_stylebox_override("disabled", x.get_theme_stylebox("pressed", "Button"))
			x.add_theme_color_override("font_disabled_color", UiTheme.PAPER_LIGHT)


## The skills the tamer may learn: free, as many as its stage allows.
func _tamer_skills(g: Dictionary) -> void:
	var most := Growth.picks(g.rank)
	_say("Skills learned: %d of %d; learning costs no SP." % [g.skills.size(), most])
	var row := HFlowContainer.new()
	_box.add_child(row)
	for id in NxContent.tamer_skill_ids():
		var s := NxContent.tamer_skill(id)
		var b := _button(row, s.display_name, func() -> void:
			Growth.learn_skill(g, id)
			_done(g))
		b.tooltip_text = BattleTerms.tamer_card_text(NxContent.tamer_card(id))
		b.disabled = g.skills.has(id) or g.skills.size() >= most or s.tier > Growth.stage(g.rank)
		if g.skills.has(id):
			b.add_theme_stylebox_override("disabled", b.get_theme_stylebox("pressed", "Button"))
			b.add_theme_color_override("font_disabled_color", UiTheme.PAPER_LIGHT)


# ---------------------------------------------------------------- parts

func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()


func _bar(title: String) -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	_box.add_child(bar)
	var l := _label(bar, title, 24)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return bar


func _say(text: String) -> void:
	_label(_box, text, 16)


func _label(parent: Control, text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 34
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _scroll(parent: Control) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(s)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	s.add_child(v)
	return v
