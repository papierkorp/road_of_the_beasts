class_name GrowthCard
extends CanvasLayer
## The card of one who grows (`Growth`), the one place where something is learned. A drawn tree shows its four stages
## side by side, including future choices. Other monsters: on the left who it is, its
## stats to raise and its two builds; on the right its slots, the skills it takes along, and below its pools side by side,
## each open or closed and what opens it. The tamer: its passives, each of its skills and the Seal on the left, on the right
## the chosen one as a tree, a column for each stage.
## The inner world opens it by speaking to a monster, the setup of the battle by a button. And the list of all who grow
## (the Heart), as cards or as a table. `pause` goes back a page, then closes. `changed` after every change.

signal changed

## What helps one who grows now, `func(g: Dictionary) -> Dictionary` (branch → keys of `Growth.HELP`).
var fits_of := func(_g: Dictionary) -> Dictionary: return {}
## Where it lives, in words, `func(g: Dictionary) -> String`.
var place_of := func(_g: Dictionary) -> String: return ""
## What else the list offers for one who grows: {text, act: func(g), able: func(g) -> bool}; the card closes first.
var visits: Array[Dictionary] = []
## Who is bound to the Heart of the World, `func() -> Dictionary` ({}: nobody); not set where there is no Heart.
var at_heart := Callable()
## Opened by the setup of the battle, to try things out: the rank is set there.
var trying := false
var spar := Callable()
var _team: Array[Dictionary] = []
var _auto_note := ""

const PICTURES := "res://look/figures/monsters/%s.png"
## The least height of a node; every node of a branch is as high as the highest of them, and all are a quarter wide.
const NODE_HIGH := 172.0
const COLUMNS := 4
const PASSIVES := &"passives"
const SEAL := &"seal"
const SHORT := {"own": "Own", "kin": "Kin", "element": "Element", "stats": "Stats", "special": "Foreign", "tamer": "All"}
## The pools of a monster in the order they stand side by side.
const POOLS: Array[String] = ["element", "kin", "own", "special"]

var _panel: PanelContainer
var _box: VBoxContainer
## The list the card was opened from: {title, all}, or {}; whether a card of it is open.
var _list := {}
var _single := false
## The part of the tamer's tree shown: PASSIVES, SEAL or the id of a skill.
var _page := PASSIVES
var _tree_scroll: ScrollContainer
var _nodes: Array[Control] = []
## The list as a table instead of cards; kept while the game runs.
static var _table := false


func _init() -> void:
	layer = 30
	visible = false


func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.03, 0.72)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.theme = UiTheme.create()
	_panel.add_theme_stylebox_override("panel", FretBox.make(UiTheme.LACQUER, UiTheme.BRONZE, 46.0, 7, 4.0))
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 14)
	_panel.add_child(_box)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") and _single and not _list.is_empty():
		get_viewport().set_input_as_handled()
		open_list(_list.title, _list.all)
	elif event.is_action_pressed(&"pause") or event.is_action_pressed(&"inner_talk"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	visible = false
	_list = {}
	_team.clear()


# ---------------------------------------------------------------- the list

## The list `all` of those who grow, as cards or as a table.
func open_list(title: String, all: Array) -> void:
	_list = {title = title, all = all}
	_single = false
	_clear()
	var bar := _row(_box, 14)
	var head := UiTheme.title(title)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(head)
	if spar.is_valid() and all.any(Growth.is_tamer):
		var start := _button(bar, "Spar · %d vs %d" % [_team.size(), _team.size()], func() -> void:
			spar.call(_team.duplicate()))
		start.disabled = _team.is_empty()
		start.tooltip_text = "Choose up to three residents. Opponents match their ranks. Return home after the battle."
	for table: bool in [false, true]:
		var b := _button(bar, "Table" if table else "Cards", func() -> void:
			_table = table
			open_list(title, all))
		b.toggle_mode = true
		b.button_pressed = table == _table
	_button(bar, "Close (%s)" % UiTheme.key_text(&"pause"), close)
	var rows := _scroll(_box)
	if _table:
		_fill_table(rows, all)
	else:
		var grid := HFlowContainer.new()
		grid.alignment = FlowContainer.ALIGNMENT_CENTER
		grid.last_wrap_alignment = FlowContainer.LAST_WRAP_ALIGNMENT_BEGIN
		grid.add_theme_constant_override("h_separation", 18)
		grid.add_theme_constant_override("v_separation", 18)
		rows.add_child(grid)
		for g: Dictionary in all:
			_small_card(grid, g)
	visible = true


func _small_card(parent: Control, g: Dictionary) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", FretBox.make(UiTheme.LACQUER_LIGHT, UiTheme.BRONZE, 20.0))
	p.custom_minimum_size.x = 424
	parent.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	p.add_child(col)
	var top := _row(col, 16)
	top.add_child(_leaf(g, 150))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(words)
	words.add_child(UiTheme.title(Growth.name_of(g), 28))
	words.add_child(UiTheme.label(_kind(g), UiTheme.SMALL, UiTheme.DIM))
	words.add_child(UiTheme.label(_standing(g), UiTheme.SMALL, UiTheme.TEXT, true))
	var fits: Dictionary = fits_of.call(g)
	words.add_child(UiTheme.label(_rises(g, fits), UiTheme.TEXT_SIZE, UiTheme.ACCENT if Growth.left(g, fits) > 0 else UiTheme.DIM))
	var place := UiTheme.label(place_of.call(g), UiTheme.SMALL, UiTheme.DIM, true)
	place.custom_minimum_size.y = 60
	place.max_lines_visible = 2
	col.add_child(place)
	var costs := _row(col, 6)
	if Growth.drawn(g):
		costs.add_child(UiTheme.label("Tree · %d / %d chosen" % [g.choices.size(), g.tree.size()], UiTheme.SMALL))
	else:
		for branch in Growth.branches(g):
			costs.add_child(_state(g, branch, fits, true))
	var acts := _row(col, 8)
	_acts(acts, g, true)


func _fill_table(parent: Control, all: Array) -> void:
	var grid := GridContainer.new()
	grid.columns = 13
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 8)
	parent.add_child(grid)
	for text: String in ["", "Name", "Kin · Element", "Stage", "Talent", "Left", "Stats", "Own", "Kin", "Element", "Foreign", "Home", ""]:
		grid.add_child(UiTheme.label(text, UiTheme.SMALL, UiTheme.ACCENT))
	for g: Dictionary in all:
		var tamer := Growth.is_tamer(g)
		var fits: Dictionary = fits_of.call(g)
		grid.add_child(_leaf(g, 72))
		grid.add_child(UiTheme.title(Growth.name_of(g), 24))
		grid.add_child(UiTheme.label("" if tamer else _kind(g), UiTheme.SMALL))
		grid.add_child(UiTheme.label(Growth.rank_of(g), UiTheme.SMALL))
		grid.add_child(UiTheme.label("" if tamer else NxContent.TALENT_NAMES[g.talent - 1], UiTheme.SMALL))
		grid.add_child(UiTheme.label("%d / %d" % [Growth.left(g, fits), Growth.total(g, fits)], UiTheme.TEXT_SIZE, UiTheme.ACCENT))
		for branch in Growth.BRANCHES:
			if Growth.drawn(g):
				grid.add_child(UiTheme.label("Tree" if branch == Growth.BRANCHES[0] else "", UiTheme.SMALL))
			elif not tamer:
				grid.add_child(_state(g, branch, fits, false))
			elif branch == Growth.BRANCHES[0]:
				grid.add_child(_state(g, Growth.TAMER_BRANCH, fits, false))
			else:
				grid.add_child(Control.new())
		var place := UiTheme.label(place_of.call(g), UiTheme.SMALL, UiTheme.DIM, true)
		place.custom_minimum_size.x = 250
		place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(place)
		_acts(_row(grid, 6), g, false)


## What can be done with one of the list: its tree, and the ways to it (`visits`).
func _acts(row: HBoxContainer, g: Dictionary, wide: bool) -> void:
	if spar.is_valid() and not Growth.is_tamer(g) and _list.all.any(Growth.is_tamer):
		var index := _team.find_custom(func(member: Dictionary) -> bool: return is_same(member, g))
		var pick := _button(row, "Join" if index < 0 else "Leave", func() -> void:
			if index < 0:
				_team.append(g)
			else:
				_team.remove_at(index)
			open_list(_list.title, _list.all))
		pick.disabled = index < 0 and _team.size() >= NxSession.MAX_TEAM
		pick.tooltip_text = "Select residents for a practice battle at the Heart."
	var tree := _button(row, "Card", open.bind(g))
	if wide:
		tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for v in visits:
		var b := _button(row, v.text, func() -> void:
			close()
			v.act.call(g))
		b.disabled = not v.able.call(g)
	for b: Button in row.get_children():
		b.add_theme_font_size_override("font_size", 19)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER


## Whether a branch is open now, and how much of it is learned.
func _state(g: Dictionary, branch: String, fits: Dictionary, named: bool) -> Control:
	var closed := Growth.closed(branch, fits)
	var number := UiTheme.label("–" if closed else str(Growth.learned(g, branch)), UiTheme.TEXT_SIZE, UiTheme.DIM if closed else UiTheme.GOOD)
	number.tooltip_text = "Closed, opens with: %s" % Growth.HELP[branch][1] if closed else "Open: so many nodes learned."
	number.mouse_filter = Control.MOUSE_FILTER_STOP
	if not named:
		return number
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", -2)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var name := UiTheme.label(SHORT[branch], 16, UiTheme.DIM)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(name)
	col.add_child(number)
	return col


# ---------------------------------------------------------------- one who grows

func open(g: Dictionary) -> void:
	var at := _tree_scroll.scroll_vertical if is_instance_valid(_tree_scroll) and _single else 0
	_single = true
	_clear()
	var fits: Dictionary = fits_of.call(g)
	var page := _row(_box, 24)
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_side(page, g, fits)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	page.add_child(right)
	var bar := _row(right, 12)
	var tamer := Growth.is_tamer(g)
	var head := UiTheme.title(_page_name(_page) if tamer else "Learning tree" if Growth.drawn(g) else "Growth", 32)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(head)
	if Growth.drawn(g):
		var undo := _button(bar, "Undo last choice", func() -> void:
			Growth.tree_undo(g)
			_done(g))
		undo.disabled = g.choices.is_empty()
	if tamer:
		var had := Growth.learned(g, Growth.TAMER_BRANCH)
		var wipe := _button(bar, "Empty all: %d rises back" % had, func() -> void:
			Growth.empty(g, Growth.TAMER_BRANCH)
			_done(g))
		wipe.disabled = had == 0
	if not _list.is_empty():
		_button(bar, "Back to the list", func() -> void: open_list(_list.title, _list.all))
	_button(bar, "Close" if not _list.is_empty() else "Close (%s)" % UiTheme.key_text(&"pause"), close)
	if tamer:
		_tamer_skill(right, g, fits)
		_tree(right, g, fits)
	elif Growth.drawn(g):
		_drawn_tree(right, g, fits)
	else:
		_choices(right, g, fits)
	visible = true
	# the texts wrap once they know their width, and only then the nodes can be made level: not seen until then
	var tree := _tree_scroll
	tree.modulate.a = 0.0
	for k in 3:
		await get_tree().process_frame
	if not is_instance_valid(tree) or tree != _tree_scroll:
		return
	if tamer:
		_level()
	await get_tree().process_frame
	if is_instance_valid(tree):
		tree.modulate.a = 1.0
	if is_instance_valid(_tree_scroll):
		_tree_scroll.scroll_vertical = at


func _done(g: Dictionary) -> void:
	changed.emit()
	open(g)


## Who it is, what it has left, and its stats or the parts of the tamer's tree.
func _side(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 440
	col.add_theme_constant_override("separation", 10)
	parent.add_child(col)
	var top := _row(col, 16)
	top.add_child(_leaf(g, 160))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(words)
	words.add_child(UiTheme.title(Growth.name_of(g), 32))
	words.add_child(UiTheme.label(_kind(g), UiTheme.SMALL, UiTheme.DIM))
	words.add_child(UiTheme.label(_standing(g), UiTheme.SMALL, UiTheme.TEXT, true))
	words.add_child(UiTheme.label(_rises(g, fits), 26, UiTheme.ACCENT))
	if place_of.call(g) != "":
		col.add_child(UiTheme.label(place_of.call(g), UiTheme.SMALL, UiTheme.DIM, true))
	_heart(col, g)
	_builds(col, g, fits)
	if Growth.is_tamer(g):
		_tamer_pages(col, g, fits)
	else:
		_stats(col, g, fits)
	var room := Control.new()
	room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(room)
	# aids to try it out: in the game steps are won
	var aids := _row(col, 8)
	if not trying:
		var next := Growth.rank_of(g.merged({rank = mini(g.rank + 1, Growth.max_rank_of(g))}, true))
		var step := _button(aids, "→ " + next, func() -> void:
			g.rank += 1
			if not Growth.is_tamer(g) and not Growth.drawn(g):
				_auto_train(g, fits)
			_done(g))
		step.disabled = g.rank >= Growth.max_rank_of(g)
	_button(aids, "Reset (test)", func() -> void:
		if not trying:
			g.rank = 0
		if Growth.drawn(g):
			while not g.choices.is_empty():
				Growth.tree_undo(g)
		else:
			for b in Growth.branches(g):
				Growth.empty(g, b)
			g.carried.clear()
		_done(g))
	for b: Button in aids.get_children():
		b.add_theme_font_size_override("font_size", UiTheme.SMALL)


## Binds a monster to the Heart, which opens all its pools and gives the slot of good feng shui, or looses it again.
func _heart(parent: Control, g: Dictionary) -> void:
	if at_heart.is_null() or Growth.is_tamer(g):
		return
	var who: Dictionary = at_heart.call()
	if who.is_empty():
		_button(parent, "Bind to the Heart" if Growth.drawn(g) else "Bind to the Heart: every pool open, +%d slot" % Growth.HARMONY_MOST, func() -> void:
			g.heart = true
			_done(g))
	elif not g.get("heart", false):
		parent.add_child(UiTheme.label("The Heart holds %s" % Growth.name_of(who), UiTheme.SMALL, UiTheme.DIM, true))
	else:
		_button(parent, "Release from the Heart", func() -> void:
			Growth.loose(g)
			_done(g))


## The two builds of a monster: the one it has now, and the change to the other.
func _builds(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	if Growth.is_tamer(g):
		return
	var why := Growth.why_one_build(g, fits)
	var row := _row(parent, 8)
	for k in 2:
		var b := _button(row, "Build %d" % (k + 1), func() -> void:
			Growth.change_build(g)
			_done(g))
		b.toggle_mode = true
		b.button_pressed = k == int(g.get("build", 0))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = b.button_pressed or why != ""
		if b.button_pressed:                      # the one it has now stands out
			b.add_theme_stylebox_override("disabled", UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.GOOD))
			b.add_theme_color_override("font_disabled_color", UiTheme.TEXT)
		b.tooltip_text = "Each build makes its own choices. Change before a battle." if why == "" else "A second build %s." % why
	if why != "":
		parent.add_child(UiTheme.label("A second build %s" % why, UiTheme.SMALL, UiTheme.DIM, true))


func _stats(parent: Control, g: Dictionary, _fits: Dictionary) -> void:
	var u := NxBuild.monster(g)
	if not Growth.drawn(g):
		parent.add_child(UiTheme.title(Training.NAMES[g.get("profile", 0)], 24))
	parent.add_child(UiTheme.label("%d HP · %d AP · %d Power\n%d Movement · %d Speed" % [u.max_hp, u.max_ap, u.power, u.movement, u.speed], UiTheme.TEXT_SIZE, UiTheme.TEXT, true))
	if Growth.drawn(g):
		parent.add_child(UiTheme.title("In battle", 24))
		for c in u.skills:
			var sign := "◉ " if c.has("own") else "▲ " if c.has("strike") else "◆ " if c.has("elem") else "• "
			var skill := UiTheme.label(sign + c.name, UiTheme.TEXT_SIZE, UiTheme.TEXT, true)
			skill.mouse_filter = Control.MOUSE_FILTER_STOP
			skill.tooltip_text = BattleTerms.card_text(c)
			parent.add_child(skill)
		for id in u.traits:
			var trait_label := UiTheme.label(BattleTerms.TRAITS[id][0], UiTheme.SMALL, UiTheme.GOOD, true)
			trait_label.mouse_filter = Control.MOUSE_FILTER_STOP
			trait_label.tooltip_text = CardLines.trait_text(id)
			parent.add_child(trait_label)
		return
	parent.add_child(UiTheme.label("Lower and High · Minor\nMiddle · Training\nBreakthrough and Completion · Major", UiTheme.SMALL, UiTheme.DIM, true))
	if g.get("harmony", 0) > 0:
		_button(parent, "Flex: " + ("passive" if g.get("flex_passive", false) else "active"), func() -> void:
			g.flex_passive = not g.get("flex_passive", false)
			_done(g))
	if trying:
		var extra := int(g.get("training_extra", 0))
		_button(parent, "Training Ground · " + ["None", "Built", "Harmonious"][extra], func() -> void:
			g.training_extra = (extra + 1) % 3
			_done(g))


func _auto_train(g: Dictionary, fits: Dictionary) -> void:
	var names := Growth.auto_train(g, fits)
	if not names.is_empty():
		_auto_note = "Only one training available. Learned " + ", ".join(names)


## One column per stage. Keep the whole draw in view while inspecting an entry.
func _drawn_tree(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	var tip := UiTheme.label("Choose one entry at each knot.  ★ Talent    ⌂ Home    ✓ Learned", UiTheme.SMALL, UiTheme.DIM, true)
	parent.add_child(tip)
	var rows := _scroll(parent)
	_tree_scroll = rows.get_parent()
	var info := UiTheme.label("Point to an entry to see its effect.", UiTheme.SMALL, UiTheme.TEXT, true)
	info.custom_minimum_size.y = 92
	parent.add_child(info)
	var heads := _row(rows, 12)
	for stage in COLUMNS:
		var title := UiTheme.title(NxContent.STAGES[stage], 24)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.clip_text = true
		heads.add_child(title)
	for place in 3:
		var row := _row(rows, 12)
		for stage in COLUMNS:
			var index := stage * 3 + place
			var knot: Dictionary = g.tree[index]
			var current: bool = index == g.choices.size() and Growth.left(g, fits) > 0
			var taken: bool = index < g.choices.size()
			var panel := PanelContainer.new()
			panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var edge := UiTheme.ACCENT if current else UiTheme.GOOD if taken else Color(UiTheme.BRONZE, 0.35)
			panel.add_theme_stylebox_override("panel", UiTheme.tile(UiTheme.LACQUER_LIGHT, edge, 9.0))
			row.add_child(panel)
			var col := VBoxContainer.new()
			panel.add_child(col)
			var kind: String = {"skill": "Skill", "up": "Upgrade", "strong": "Damage", "passive": "Passive", "stat": "Body", "mastery": "Mastery"}.get(knot.kind, String(knot.kind).capitalize())
			col.add_child(UiTheme.label("%02d   %s%s" % [index + 1, kind, " · Choose" if current else ""], UiTheme.SMALL, edge if current or taken else UiTheme.DIM))
			for entry: Dictionary in knot.entries + knot.extra:
				var learned: bool = taken and g.choices[index].id == entry.id
				var locked := Growth.tree_locked(entry, fits)
				var why := Growth.tree_why(g, entry, fits) if current else ""
				var prefix := "✓ " if learned else ""
				if entry.has("mark"):
					prefix += entry.mark + " "
				var b := _button(col, prefix + entry.name, func() -> void:
					Growth.tree_take(g, entry, fits)
					_done(g))
				b.clip_text = true
				b.custom_minimum_size.y = 44
				b.add_theme_font_size_override("font_size", UiTheme.SMALL)
				b.disabled = not current or why != ""
				if learned:
					b.add_theme_stylebox_override("disabled", UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.GOOD, 6.0))
				b.add_theme_color_override("font_disabled_color", UiTheme.GOOD if learned else UiTheme.WARN if locked else UiTheme.DIM)
				var detail := _tree_detail(entry, locked, why)
				b.mouse_entered.connect(func() -> void: info.text = detail)
				b.tooltip_text = detail


func _tree_detail(entry: Dictionary, locked: bool, why: String) -> String:
	var detail := String(entry.name)
	if entry.has("home"):
		detail += " · " + ("Kin ground" if entry.home == "kin" else "Element zone") + (" (locked)" if locked else " (open)")
	elif entry.get("mark", "") == "★":
		detail += " · Foreign"
	if entry.get("on", &"") != &"":
		detail += " · " + NxContent.skill(entry.on).display_name
	if not entry.node.is_empty():
		detail += "\n" + NxContent.node_text(entry.node)
	if why != "":
		detail += "\n" + why
	return detail


func _choices(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	var rows := _scroll(parent)
	_tree_scroll = rows.get_parent()
	_tree_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_carried(rows, g)
	var resting := Growth.resting(g)
	if not _auto_note.is_empty():
		rows.add_child(UiTheme.label(_auto_note, UiTheme.SMALL, UiTheme.GOOD, true))
		_auto_note = ""
	if not resting.is_empty():
		rows.add_child(UiTheme.label("%d choices resting · restore their home requirements to use them again." % resting.size(), UiTheme.SMALL, UiTheme.WARN, true))
	if not fits.get("focus", []).is_empty():
		var focus: Array = fits.focus.map(func(b: String) -> String: return Growth.branch_name(g, b))
		rows.add_child(UiTheme.label("Home favours " + ", ".join(focus), UiTheme.SMALL, UiTheme.GOOD, true))
	var passives := Growth.passives(g)
	var passive_bar := HFlowContainer.new()
	rows.add_child(passive_bar)
	var innate := int(NxContent.skill(NxContent.species(g.species).signature).kind == &"passive")
	passive_bar.add_child(UiTheme.label("Passives %d / %d" % [passives.size() + innate, Growth.passive_limit(g) + innate], UiTheme.SMALL))
	if innate:
		passive_bar.add_child(UiTheme.label(NxContent.skill(NxContent.species(g.species).signature).display_name + " (innate)", UiTheme.SMALL))
	for n in Growth.all_nodes(g):
		if not Growth.is_passive(n) or not g.nodes.has(n.id) or resting.has(n.id):
			continue
		var on := passives.has(n.id)
		var button := _button(passive_bar, n.name, func() -> void:
			g.passives = passives.duplicate()
			if on:
				g.passives.erase(n.id)
			else:
				g.passives.append(n.id)
			_done(g))
		button.toggle_mode = true
		button.button_pressed = on
		button.disabled = not on and passives.size() >= Growth.passive_limit(g)
		button.tooltip_text = NxContent.node_text(n)
	for kind: String in ["Training", "Minor", "Major"]:
		var left := Growth.points_left(g) if kind == "Training" else Growth.remaining(g, kind == "Major")
		if left <= 0:
			continue
		rows.add_child(UiTheme.title("%s · %d left" % [kind, left], 23))
		if kind == "Minor" and Growth.specializing(g):
			rows.add_child(UiTheme.label("Specialise · choose a missing attack or an available attack upgrade alongside the usual offers.", UiTheme.SMALL, UiTheme.GOOD, true))
		var options := Growth.offers(g, kind, fits)
		if options.is_empty():
			rows.add_child(UiTheme.label("No eligible offer. Check your home, Kin ground and Element zone.", UiTheme.SMALL, UiTheme.WARN, true))
		for pair: Array in options:
			_entry(rows, g, pair[0], pair[1], fits)
	_training_pools(rows, g)
	rows.add_child(UiTheme.title("Learned · select to retrain", 23))
	for branch in Growth.BRANCHES:
		for n in Growth.nodes(g, branch):
			if g.nodes.has(n.id):
				_entry(rows, g, branch, n, fits)


## Separate the aptitude's guaranteed growth from choices and temporary bonuses.
func _training_pools(parent: Control, g: Dictionary) -> void:
	var profile := int(g.get("profile", 0))
	parent.add_child(UiTheme.title("Natural growth · " + Training.NAMES[profile], 23))
	var stages := HFlowContainer.new()
	stages.add_theme_constant_override("h_separation", 20)
	parent.add_child(stages)
	for stage in range(1, 5):
		var v := Training.base(profile, stage)
		stages.add_child(UiTheme.label("%s\n%d HP · %d AP · %d Move · %d Power" % [NxContent.STAGES[stage - 1], v[0], v[2], v[1], v[3]], UiTheme.SMALL, UiTheme.GOOD if stage == Growth.stage_of(g) else UiTheme.DIM))
	var bonus := NxContent.body_bonus(NxContent.species(g.species))
	if bonus != "":
		parent.add_child(UiTheme.label("Additional body bonus from Foundation · " + bonus, UiTheme.SMALL, UiTheme.ACCENT))
	parent.add_child(UiTheme.label("Training Ground · %d extra now. One from Foundation, a second from Core with good feng shui." % Growth.extra(g), UiTheme.SMALL, UiTheme.DIM, true))
	parent.add_child(UiTheme.label("At most %d HP · %d Movement · %d AP · %d Power, whatever gives it; at least what it started with." % [Training.MOST[0], Training.MOST[1], Training.MOST[2], Training.MOST[3]], UiTheme.SMALL, UiTheme.DIM, true))
	for trade in [false, true]:
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 14)
		parent.add_child(flow)
		flow.add_child(UiTheme.label("Two steps for one" if trade else "One step", UiTheme.SMALL, UiTheme.ACCENT))
		var seen := {}
		for n in Training.pool():
			if n.trade != trade or seen.has(n.name):
				continue
			seen[n.name] = true
			var times := Training.pool().filter(func(o: Dictionary) -> bool: return o.name == n.name and g.nodes.has(o.id)).size()
			flow.add_child(UiTheme.label(("✓%s " % ("" if times < 2 else "×%d" % times) if times > 0 else "") + n.text, UiTheme.SMALL, UiTheme.GOOD if times > 0 else UiTheme.TEXT))


## The skills the monster takes into a battle; where it knows more than it can take, a press chooses.
func _carried(parent: Control, g: Dictionary) -> void:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	parent.add_child(flow)
	var u := NxBuild.monster(g, true)
	var carried := NxBuild.loadout(g)
	flow.add_child(UiTheme.label("Active skills · up to %d" % Growth.active_limit(g), UiTheme.SMALL, UiTheme.DIM))
	for c in u.skills:
		var fixed: bool = c.has("own")
		var last := Growth.last_attack(g, carried, c.id)
		var on := fixed or carried.has(c.id)
		var b := _button(flow, c.name, func() -> void:
			g.carried = carried.duplicate()
			if on:
				g.carried.erase(c.id)
			else:
				g.carried.append(c.id)
			_done(g))
		b.toggle_mode = true
		b.button_pressed = on
		b.disabled = fixed or last or not on and carried.size() >= Growth.slots(g)
		b.tooltip_text = BattleTerms.card_text(c) + ("\nAlways with it." if fixed else ("\nIts only attack here: it carries one at least." if last else ""))
		b.add_theme_font_size_override("font_size", UiTheme.SMALL)
		if on:
			b.add_theme_stylebox_override("disabled", UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.GOOD, 6.0))
			b.add_theme_color_override("font_disabled_color", UiTheme.TEXT)


## One thing a pool offers: what kind of thing, its name, what it does, and what it waits for. An upgrade with more than
## one skill to go on has a button for each.
func _entry(parent: Control, g: Dictionary, branch: String, n: Dictionary, fits: Dictionary) -> void:
	var why := Growth.why_not(g, branch, n, fits)
	var has := why == "learned"
	var on: Array[String] = []
	if why == "":
		on = Growth.cards_for(g, n)
	var box := UiTheme.tile(UiTheme.LACQUER.lightened(0.03), Color(UiTheme.BRONZE, 0.25), 9.0)
	if has:
		box = UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.GOOD, 9.0)
	elif why == "":
		box = UiTheme.tile(UiTheme.LACQUER_LIGHT.lightened(0.08), UiTheme.ACCENT, 9.0)
	var able := has and not Growth.closed(branch, fits) or on.size() == 1
	var col := _press_tile(parent, box, able, func() -> void:
		if has:
			Growth.forget(g, branch, n.id)
		else:
			Growth.learn(g, branch, n, fits, on[0])
			if branch == "stats":
				_auto_train(g, fits)
		_done(g))
	var bright := UiTheme.TEXT if has or why == "" else UiTheme.DIM
	col.add_child(UiTheme.label(NxContent.node_kind(n), 15, UiTheme.ACCENT if has or why == "" else UiTheme.DIM))
	col.add_child(UiTheme.label(("✓ " if has else "") + n.name, UiTheme.TEXT_SIZE, bright, true))
	col.add_child(UiTheme.label(NxContent.node_text(n), UiTheme.SMALL, bright, true))
	if has:
		if Growth.resting(g).has(n.id):
			col.add_child(UiTheme.label("Resting · check home and prerequisites", UiTheme.SMALL, UiTheme.WARN, true))
		if String(g.nodes[n.id]) != "":
			col.add_child(UiTheme.label("on %s" % NxContent.skill(StringName(g.nodes[n.id])).display_name, UiTheme.SMALL, UiTheme.GOOD, true))
	elif why != "":
		if not Growth.closed(branch, fits):   # that stands at the head of the pool
			col.add_child(UiTheme.label(why, UiTheme.SMALL, UiTheme.WARN, true))
	elif on.size() == 1 and on[0] != "":
		col.add_child(UiTheme.label("on %s" % NxContent.skill(StringName(on[0])).display_name, UiTheme.SMALL, UiTheme.ACCENT, true))
	elif on.size() > 1:
		var flow := HFlowContainer.new()
		col.add_child(flow)
		for card in on:
			_button(flow, "on %s" % NxContent.skill(StringName(card)).display_name, func() -> void:
				Growth.learn(g, branch, n, fits, card)
				_done(g)).add_theme_font_size_override("font_size", UiTheme.SMALL)


## The chosen part of the tamer's tree: a row for each chain of nodes, a column for each stage.
func _tree(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	var plain := NxContent.tamer_nodes().filter(func(n: Dictionary) -> bool: return _page_of(n) == _page)
	# only the stages that have nodes here, so that these are as wide as they can be
	var tiers := range(1, 5).filter(func(t: int) -> bool: return plain.any(func(n: Dictionary) -> bool: return int(n.get("tier", 1)) == t))
	var heads := _row(parent, 12)
	heads.visible = not tiers.is_empty()
	for t: int in tiers:
		var k := t - 1
		var open_now := Growth.stage_of(g) > k
		var l := UiTheme.label(NxContent.STAGES[k] + ("" if open_now else " (closed)"), UiTheme.TEXT_SIZE, UiTheme.ACCENT if open_now else UiTheme.DIM)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 10
		heads.add_child(l)
	_fill_row(heads, tiers.size())
	var rows := _scroll(parent)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree_scroll = rows.get_parent()
	_tree_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_nodes.clear()
	rows.add_theme_constant_override("separation", 14)
	# the chains: what hangs on one another, and the two of an either-or, share a row; single nodes share the first
	var chains := {"": []}
	var root_of := {}
	for n: Dictionary in plain:
		var key := ""
		if root_of.has(n.needs):
			key = root_of[n.needs]
		elif root_of.has(n.get("either", "")):
			key = root_of[n.either]
		elif n.has("either"):
			key = n.id
		elif plain.any(func(o: Dictionary) -> bool: return o.needs == n.id):
			key = n.id
		root_of[n.id] = key
		chains.get_or_add(key, []).append(n)
	for key: String in chains:
		if chains[key].is_empty():
			continue
		var row := _row(rows, 12)
		for tier: int in tiers:
			var cell := VBoxContainer.new()
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.custom_minimum_size.x = 10
			cell.add_theme_constant_override("separation", 8)
			row.add_child(cell)
			for n: Dictionary in chains[key]:
				if int(n.get("tier", 1)) == tier:
					_node(cell, g, n, fits)
		_fill_row(row, tiers.size())


## Empty cells up to COLUMNS, so that a node is as wide in every row.
func _fill_row(row: Control, have: int) -> void:
	for k in range(have, COLUMNS):
		var cell := Control.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.custom_minimum_size.x = 10
		row.add_child(cell)


## Makes every node as high as the highest, once their texts know how wide they are.
func _level() -> void:
	var high := NODE_HIGH
	for box in _nodes:
		high = maxf(high, box.get_combined_minimum_size().y)
	for box in _nodes:
		box.custom_minimum_size.y = high


## A node of the tamer: its name, that it is learned, what it does, and what it waits for.
func _node(parent: Control, g: Dictionary, n: Dictionary, fits: Dictionary) -> void:
	var why := Growth.why_not(g, Growth.TAMER_BRANCH, n, fits)
	var has := why == "learned"
	var box := UiTheme.tile(UiTheme.LACQUER.lightened(0.03), Color(UiTheme.BRONZE, 0.25), 11.0)
	if has:
		box = UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.GOOD, 11.0)
	elif why == "":
		box = UiTheme.tile(UiTheme.LACQUER_LIGHT.lightened(0.08), UiTheme.ACCENT, 11.0)
	var col := _press_tile(parent, box, why == "", func() -> void:
		Growth.learn(g, Growth.TAMER_BRANCH, n, fits)
		_done(g))
	_nodes.append(col.get_parent_control())
	var head := _row(col, 8)
	var name := UiTheme.label(n.name, UiTheme.TEXT_SIZE, UiTheme.TEXT if has or why == "" else UiTheme.DIM, true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name)
	var tag := UiTheme.label("✓" if has else "either-or" if n.has("either") else "", UiTheme.TEXT_SIZE, UiTheme.GOOD if has else UiTheme.ACCENT if why == "" else UiTheme.DIM)
	tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head.add_child(tag)
	_categories(col, NxCategory.of(n))
	col.add_child(UiTheme.label(NxContent.tamer_node_text(n), UiTheme.SMALL,
			UiTheme.TEXT if has or why == "" else UiTheme.DIM, true))
	if why != "" and not has:
		col.add_child(UiTheme.label(why, UiTheme.SMALL, UiTheme.WARN, true))


## What a node or a skill is for: the sign and the words of each of its categories.
func _categories(parent: Control, all: Array[StringName]) -> void:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 14)
	flow.add_theme_constant_override("v_separation", 0)
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(flow)
	for c in all:
		var one := _row(flow, 6)
		one.mouse_filter = Control.MOUSE_FILTER_IGNORE
		one.add_child(UiTheme.icon_rect(BattleTerms.category_icon(c), 18, UiTheme.ACCENT))
		one.add_child(UiTheme.label(BattleTerms.category_text(c), UiTheme.SMALL, UiTheme.ACCENT))


# ---------------------------------------------------------------- the tamer

## The parts of the tamer's tree: the passives, the skills in the order of the stages that open them, the Seal.
static func pages() -> Array[StringName]:
	var skills := NxContent.tamer_skill_ids()
	skills.sort_custom(func(a: StringName, b: StringName) -> bool:
		var x := NxContent.tamer_skill(a)
		var y := NxContent.tamer_skill(b)
		return x.tier < y.tier or x.tier == y.tier and x.display_name < y.display_name)
	var out: Array[StringName] = [PASSIVES]
	out.append_array(skills)
	out.append(SEAL)
	return out


static func _page_of(n: Dictionary) -> StringName:
	if n.effect != "passive":
		return StringName(n.target)
	return SEAL if String(n.value).begins_with("seal") else PASSIVES


func _page_name(page: StringName) -> String:
	match page:
		PASSIVES: return "Passives"
		SEAL: return "Seal"
	return NxContent.tamer_skill(page).display_name


## Its passives, skills and Seal to choose from.
func _tamer_pages(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	if fits.has("harmony"):
		parent.add_child(UiTheme.label("%s a Meditation Pavilion stands: +1 rise, with good feng shui +2" % ("✓" if fits.harmony > 0 else "○"),
				UiTheme.SMALL, UiTheme.GOOD if fits.harmony > 0 else UiTheme.DIM, true))
	parent.add_child(UiTheme.label("Skills learned: %d" % g.skills.size()))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	parent.add_child(list)
	for page in pages():
		var chosen := page == _page
		var skill := page != PASSIVES and page != SEAL
		var known: bool = not skill or g.skills.has(page)
		var col := _press_tile(list, UiTheme.tile(UiTheme.LACQUER_LIGHT.lightened(0.08) if chosen else UiTheme.LACQUER_LIGHT,
				UiTheme.ACCENT if chosen else Color(UiTheme.BRONZE, 0.35), 7.0, 3 if chosen else 2), true, func() -> void:
			_page = page
			if is_instance_valid(_tree_scroll):
				_tree_scroll.scroll_vertical = 0
			open(g))
		var row := _row(col, 8)
		var name := UiTheme.label(_page_name(page), UiTheme.TEXT_SIZE, UiTheme.ACCENT if chosen else UiTheme.TEXT if known else UiTheme.DIM)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		var its := NxContent.tamer_nodes().filter(func(n: Dictionary) -> bool: return _page_of(n) == page)
		var had := its.filter(func(n: Dictionary) -> bool: return g.nodes.has(n.id)).size()
		var tier := NxContent.tamer_skill(page).tier if skill else 1
		var state := "%d of %d" % [had, its.size()]
		if not known:
			state = "from %s" % NxContent.STAGES[tier - 1] if tier > Growth.stage_of(g) else "not learned"
		elif skill:
			state = "✓  " + state
		row.add_child(UiTheme.label(state, UiTheme.SMALL, UiTheme.GOOD if known and (skill or had > 0) else UiTheme.DIM))


## What the chosen skill does with what is learned of it, and the button that learns it: a rise, as every node.
func _tamer_skill(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	if _page == PASSIVES or _page == SEAL:
		parent.add_child(UiTheme.label("Learned once; they take no slot in a battle." if _page == PASSIVES else "Laid on the ground to catch a wild monster. Every tamer has it.", UiTheme.TEXT_SIZE, UiTheme.TEXT, true))
		return
	parent.add_child(UiTheme.label(BattleTerms.tamer_card_text(NxBuild.tamer_card(g, _page)), UiTheme.TEXT_SIZE, UiTheme.TEXT, true))
	_categories(parent, NxContent.tamer_skill(_page).category)
	if g.skills.has(_page):
		return
	var why := Growth.why_no_skill(g, _page, fits)
	var b := _button(parent, "Learn this skill" if why == "" else "Learn this skill: %s" % why, func() -> void:
		Growth.learn_skill(g, _page, fits)
		_done(g))
	b.disabled = why != ""
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


# ---------------------------------------------------------------- parts

func _leaf(g: Dictionary, size: float) -> Control:
	var path := PICTURES % String(g.get("species", ""))
	if ResourceLoader.exists(path):
		return UiTheme.leaf(load(path), size)
	var sign := UiTheme.leaf(UiTheme.icon("tamer"), size)
	(sign.get_child(0) as Control).modulate = UiTheme.LACQUER
	return sign


## What it has left: rises of the tamer; slots and points of a monster.
func _rises(g: Dictionary, fits: Dictionary) -> String:
	if Growth.drawn(g):
		return "%d choices left" % Growth.left(g, fits)
	if Growth.is_tamer(g):
		return "%d of %d rises left" % [Growth.left(g, fits), Growth.total(g, fits)]
	return "%d Minor · %d Major · %d Training" % [Growth.remaining(g, false), Growth.remaining(g, true), Growth.points_left(g)]


func _kind(g: Dictionary) -> String:
	if Growth.is_tamer(g):
		return "The one who tames"
	var sp := NxContent.species(g.species)
	return " · ".join(sp.trees.map(func(id: StringName) -> String: return NxContent.tree_name(id)))


func _standing(g: Dictionary) -> String:
	return Growth.rank_of(g) + ("" if Growth.is_tamer(g) else " · %s" % NxContent.TALENT_NAMES[g.talent - 1])


func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()


func _row(parent: Control, gap: int) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", gap)
	parent.add_child(r)
	return r


## A tile that can be pressed and grows with what is written in it; returns the column to write in.
func _press_tile(parent: Control, box: StyleBox, able: bool, action: Callable) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box)
	parent.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	p.add_child(col)
	if able:
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.mouse_entered.connect(func() -> void: p.modulate = Color(1.18, 1.18, 1.18))
		p.mouse_exited.connect(func() -> void: p.modulate = Color.WHITE)
		p.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.is_action_pressed(&"inner_place"):
				p.accept_event()
				action.call())
	return col


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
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
	v.add_theme_constant_override("separation", 6)
	s.add_child(v)
	return v
