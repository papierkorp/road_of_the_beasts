class_name GrowthCard
extends CanvasLayer
## The card of one who grows (`Growth`), the one place where nodes are learned: on the left who it is and its branches,
## each with its price now and what makes it cheaper; on the right the chosen branch as a tree, a column for each stage.
## The tamer has one branch; its passives, each of its skills and the Seal stand on the left in place of branches.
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
## Opened by the setup of the battle, to try things out: the rank is set there, and trainings can be taken back.
var trying := false

const PICTURES := "res://look/figures/monsters/%s.png"
## The least height of a node; every node of a branch is as high as the highest of them, and all are a quarter wide.
const NODE_HIGH := 172.0
const COLUMNS := 4
const PASSIVES := &"passives"
const SEAL := &"seal"
const SHORT := {"own": "Own", "kin": "Kin", "element": "Element", "stats": "Stats", "special": "Special", "tamer": "All"}

var _panel: PanelContainer
var _box: VBoxContainer
## The list the card was opened from: {title, all}, or {}; whether a card of it is open.
var _list := {}
var _single := false
## The branch shown, and how far its tree is scrolled.
var _branch := ""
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
	_branch = ""


# ---------------------------------------------------------------- the list

## The list `all` of those who grow, as cards or as a table.
func open_list(title: String, all: Array) -> void:
	_list = {title = title, all = all}
	_single = false
	_branch = ""
	_clear()
	var bar := _row(_box, 14)
	var head := UiTheme.title(title)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(head)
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
	words.add_child(UiTheme.label("%d of %d SP left" % [Growth.left(g), Growth.total(g)], UiTheme.TEXT_SIZE,
			UiTheme.ACCENT if Growth.left(g) >= Growth.price({effect = "push"}, true) else UiTheme.DIM))
	var place := UiTheme.label(place_of.call(g), UiTheme.SMALL, UiTheme.DIM, true)
	place.custom_minimum_size.y = 60
	place.max_lines_visible = 2
	col.add_child(place)
	var fits: Dictionary = fits_of.call(g)
	var costs := _row(col, 6)
	for branch in Growth.branches(g):
		costs.add_child(_cost(branch, fits, true))
	var acts := _row(col, 8)
	_acts(acts, g, true)


func _fill_table(parent: Control, all: Array) -> void:
	var grid := GridContainer.new()
	grid.columns = 13
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 8)
	parent.add_child(grid)
	for text: String in ["", "Name", "Kin · Element · Stats", "Stage", "Talent", "SP left", "Own", "Kin", "Element", "Stats", "Special", "Home", ""]:
		grid.add_child(UiTheme.label(text, UiTheme.SMALL, UiTheme.ACCENT))
	for g: Dictionary in all:
		var tamer := Growth.is_tamer(g)
		var fits: Dictionary = fits_of.call(g)
		grid.add_child(_leaf(g, 72))
		grid.add_child(UiTheme.title(Growth.name_of(g), 24))
		grid.add_child(UiTheme.label("" if tamer else _kind(g), UiTheme.SMALL))
		grid.add_child(UiTheme.label(Growth.rank_name(g.rank), UiTheme.SMALL))
		grid.add_child(UiTheme.label("" if tamer else NxContent.TALENT_NAMES[g.talent - 1], UiTheme.SMALL))
		grid.add_child(UiTheme.label("%d / %d" % [Growth.left(g), Growth.total(g)], UiTheme.TEXT_SIZE, UiTheme.ACCENT))
		for branch in Growth.BRANCHES:
			if not tamer:
				grid.add_child(_cost(branch, fits, false))
			elif branch == "own":
				grid.add_child(_cost(Growth.TAMER_BRANCH, fits, false))
			else:
				grid.add_child(Control.new())
		var place := UiTheme.label(place_of.call(g), UiTheme.SMALL, UiTheme.DIM, true)
		place.custom_minimum_size.x = 250
		place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(place)
		_acts(_row(grid, 6), g, false)


## What can be done with one of the list: its tree, and the ways to it (`visits`).
func _acts(row: HBoxContainer, g: Dictionary, wide: bool) -> void:
	var tree := _button(row, "Skill tree", open.bind(g))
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


## The price of a branch now: jade when it is cheaper.
func _cost(branch: String, fits: Dictionary, named: bool) -> Control:
	var cheaper := Growth.helped(branch, fits)
	var closed := Growth.closed(branch, fits)
	var color: Color = UiTheme.GOOD if cheaper else UiTheme.DIM
	var number := UiTheme.label("–" if closed else Growth.price_text(true) if cheaper else "full", UiTheme.TEXT_SIZE, color)
	number.tooltip_text = "Closed, opens with: %s" % Growth.HELP[branch][0][1] if closed else "What the home takes off the price of every node of this branch."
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
	if not Growth.branches(g).has(_branch):
		_branch = Growth.branches(g)[0]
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
	var head := UiTheme.title(_page_name(_page) if tamer else Growth.branch_name(g, _branch), 32)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(head)
	var had := Growth.learned(g, _branch)
	var wipe := _button(bar, ("Empty all: %d SP back" if tamer else "Empty the branch: %d SP back") % had.sp, func() -> void:
		Growth.empty(g, _branch)
		_done(g))
	wipe.disabled = had.count == 0 or Growth.closed(_branch, fits)
	if Growth.closed(_branch, fits):
		wipe.tooltip_text = "A closed branch can be neither learned nor emptied."
	if not _list.is_empty():
		_button(bar, "Back to the list", func() -> void: open_list(_list.title, _list.all))
	_button(bar, "Close" if not _list.is_empty() else "Close (%s)" % UiTheme.key_text(&"pause"), close)
	if tamer:
		_tamer_skill(right, g)
	elif _branch in ["own", "kin", "element"] and (_branch != "element" or NxContent.attack(NxContent.species(g.species)) != &""):      # the skill of the branch it knows from the start
		var sp := NxContent.species(g.species)
		var id := {own = sp.signature, kin = NxContent.first_skill(sp), element = NxContent.attack(sp)}[_branch] as StringName
		right.add_child(UiTheme.label("%s, known from the start: %s" % [NxContent.skill(id).display_name, BattleTerms.card_text(NxContent.card(id))], UiTheme.TEXT_SIZE, UiTheme.TEXT, true))
		_categories(right, NxContent.skill(id).category)
	elif _branch == "stats":
		right.add_child(UiTheme.label("Every stat can be trained from the start, as often as the SP allow; the more it has of a stat, the dearer the next training. This branch trains %s cheaply." % " and ".join(NxContent.tree(g.nature).strengths.map(func(s: StringName) -> String: return NxContent.STATS[s].word)), UiTheme.TEXT_SIZE, UiTheme.TEXT, true))
		_training(right, g, fits)
	_tree(right, g, fits)
	visible = true
	# the texts wrap once they know their width, and only then the nodes can be made level: not seen until then
	var tree := _tree_scroll
	tree.modulate.a = 0.0
	for k in 3:
		await get_tree().process_frame
	if not is_instance_valid(tree) or tree != _tree_scroll:
		return
	_level()
	await get_tree().process_frame
	if is_instance_valid(tree):
		tree.modulate.a = 1.0
	if is_instance_valid(_tree_scroll):
		_tree_scroll.scroll_vertical = at


func _done(g: Dictionary) -> void:
	changed.emit()
	open(g)


## Who it is, its skill points, and its branches to choose from.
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
	words.add_child(UiTheme.label("%d of %d SP left" % [Growth.left(g), Growth.total(g)], 26, UiTheme.ACCENT))
	if place_of.call(g) != "":
		col.add_child(UiTheme.label(place_of.call(g), UiTheme.SMALL, UiTheme.DIM, true))
	_heart(col, g)
	_builds(col, g, fits)
	if Growth.is_tamer(g):
		_tamer_pages(col, g, fits)
	else:
		for branch in Growth.branches(g):
			if not Growth.nodes(g, branch).is_empty():      # the Void has no Element
				_branch_tile(col, g, branch, fits)
	var room := Control.new()
	room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(room)
	# aids to try it out: in the game steps are won
	var aids := _row(col, 8)
	if not trying:
		var step := _button(aids, "A step up (test)", func() -> void:
			g.rank += 1
			_done(g))
		step.disabled = g.rank >= Growth.max_rank()
	_button(aids, "Start anew (test)", func() -> void:
		if not trying:
			g.rank = 0
		for b in Growth.branches(g):
			Growth.empty(g, b)
		if Growth.is_tamer(g):
			g.skills.clear()
		g.carried.clear()
		_done(g))
	for b: Button in aids.get_children():
		b.add_theme_font_size_override("font_size", UiTheme.SMALL)


## Binds a monster to the Heart, which opens and cheapens all its branches, or looses it again.
func _heart(parent: Control, g: Dictionary) -> void:
	if at_heart.is_null() or Growth.is_tamer(g):
		return
	var who: Dictionary = at_heart.call()
	if who.is_empty():
		_button(parent, "Bind to the Heart: every branch open, −%d %%" % Growth.HELP_OFF, func() -> void:
			g.heart = true
			_done(g))
	elif not g.get("heart", false):
		parent.add_child(UiTheme.label("The Heart holds %s" % Growth.name_of(who), UiTheme.SMALL, UiTheme.DIM, true))
	else:
		_button(parent, "Release from the Heart", func() -> void:
			var ask := ConfirmationDialog.new()
			ask.theme = _panel.theme
			ask.title = "Release from the Heart"
			ask.dialog_text = "%s forgets everything it has learned, in both builds. All skill points come back." % Growth.name_of(g)
			ask.ok_button_text = "Release"
			ask.confirmed.connect(func() -> void:
				Growth.loose(g)
				ask.queue_free()
				_done(g))
			ask.canceled.connect(ask.queue_free)
			add_child(ask)
			ask.popup_centered())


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
		b.tooltip_text = "Each build spends the same skill points in its own way; change before a battle." if why == "" else "A second build %s." % why
	if why != "":
		parent.add_child(UiTheme.label("A second build %s" % why, UiTheme.SMALL, UiTheme.DIM, true))


## The training of the four stats: a tile for each, what it is now, what the next training gives and costs.
func _training(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	var u := NxBuild.monster(g)
	var now := {&"hp": u.max_hp, &"ap": u.max_ap, &"movement": u.movement, &"speed": u.speed}
	var row := _row(parent, 12)
	for stat: StringName in NxContent.STATS:
		var s: Dictionary = NxContent.STATS[stat]
		var strong := NxContent.tree(g.nature).strengths.has(stat)
		var box := PanelContainer.new()
		box.add_theme_stylebox_override("panel", UiTheme.tile(UiTheme.LACQUER_LIGHT.lightened(0.05), UiTheme.ACCENT if strong else Color(UiTheme.BRONZE, 0.35), 12.0))
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(box)
		var col := VBoxContainer.new()
		box.add_child(col)
		col.add_child(UiTheme.label(s.word + (" · strength" if strong else ""), UiTheme.TEXT_SIZE, UiTheme.ACCENT if strong else UiTheme.TEXT))
		col.add_child(UiTheme.title(str(now[stat]), 40))
		var known := Growth.nodes(g, "stats").filter(func(n: Dictionary) -> bool: return n.effect == String(stat) and n.get("training", false) and g.nodes.has(n.id))
		col.add_child(UiTheme.label("trained %d times" % known.size(), UiTheme.SMALL, UiTheme.DIM))
		if stat == &"hp" and NxBattle.copy_hp(u) != u.max_hp:
			col.add_child(UiTheme.label("its Copies have %d" % NxBattle.copy_hp(u), UiTheme.SMALL, UiTheme.DIM))
		for times: int in ([1, 10] if int(s.row) > 1 else [1]):      # Speed grows in small steps: ten at once, too
			var next := Growth.next_trainings(g, stat, times)
			var cost := Growth.price_of(next, Growth.helped("stats", fits))
			var acts := _row(col, 6)
			var train := _button(acts, "–" if next.is_empty() else "+%d · %d SP" % [next.size(), cost], func() -> void:
				for n: Dictionary in next:
					Growth.learn(g, "stats", n, fits)
				_done(g))
			train.disabled = next.is_empty() or cost > Growth.left(g)
			train.tooltip_text = "as far as it goes" if next.is_empty() else ("too few SP" if train.disabled else "")
			train.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if trying:                            # to try things out trainings can be taken back
				var less := _button(acts, "−" if times == 1 else "−%d" % times, func() -> void:
					for n: Dictionary in known.slice(-times):
						g.nodes.erase(n.id)
					_done(g))
				less.disabled = known.is_empty()


## A branch to choose: its name, its price now, what is learned, what opens it and what makes it cheaper.
func _branch_tile(parent: Control, g: Dictionary, branch: String, fits: Dictionary) -> void:
	var helps: Array = fits.get(branch, [])
	var chosen := branch == _branch
	var col := _press_tile(parent, UiTheme.tile(UiTheme.LACQUER_LIGHT.lightened(0.08) if chosen else UiTheme.LACQUER_LIGHT,
			UiTheme.ACCENT if chosen else Color(UiTheme.BRONZE, 0.35), 10.0, 3 if chosen else 2), true, func() -> void:
		_branch = branch
		if is_instance_valid(_tree_scroll):
			_tree_scroll.scroll_vertical = 0
		open(g))
	var head := _row(col, 8)
	var name := UiTheme.label(Growth.branch_name(g, branch), UiTheme.TEXT_SIZE, UiTheme.ACCENT if chosen else UiTheme.TEXT)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name)
	head.add_child(UiTheme.label("%d learned" % Growth.learned(g, branch).count, UiTheme.SMALL, UiTheme.DIM))
	var price := Growth.helped(branch, fits)
	if Growth.closed(branch, fits):
		head.add_child(UiTheme.label("closed", UiTheme.TEXT_SIZE, UiTheme.WARN))
	else:
		head.add_child(UiTheme.label(Growth.price_text(price), UiTheme.TEXT_SIZE, UiTheme.GOOD if price else UiTheme.TEXT))
	if g.get("heart", false):
		return
	var bond: Array = g.bonds.get(branch, [])
	for help: Array in Growth.HELP[branch]:
		var on := helps.has(help[0])
		col.add_child(UiTheme.label("%s %s%s" % ["✓" if on else "○", help[1], "  (bound)" if bond.has(help[0]) else ""], UiTheme.SMALL,
				UiTheme.GOOD if on else UiTheme.DIM))


## The chosen branch: a row for each chain of nodes, a column for each stage, the masteries below.
func _tree(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	var tamer := Growth.is_tamer(g)
	var all := Growth.nodes(g, _branch).filter(func(n: Dictionary) -> bool:
		return not n.get("training", false) and (not tamer or _page_of(n) == _page))
	var plain := all.filter(func(n: Dictionary) -> bool: return not n.get("mastery", false))
	# only the stages that have nodes here, so that these are as wide as they can be
	var tiers := range(1, 5).filter(func(t: int) -> bool: return plain.any(func(n: Dictionary) -> bool: return int(n.get("tier", 1)) == t))
	var heads := _row(parent, 12)
	heads.visible = not tiers.is_empty()
	for t: int in tiers:
		var k := t - 1
		var open_now := Growth.stage(g.rank) > k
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
	# the chains: what hangs on one another shares a row, single nodes share the first
	var chains := {"": []}
	var root_of := {}
	for n: Dictionary in plain:
		var key := ""
		if root_of.has(n.needs):
			key = root_of[n.needs]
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
	var masteries := all.filter(func(n: Dictionary) -> bool: return n.get("mastery", false))
	if masteries.is_empty():
		return
	rows.add_child(UiTheme.title("Mastery: a monster has one, of all its branches", 26))
	var last := _row(rows, 12)
	for n: Dictionary in masteries:
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.custom_minimum_size.x = 10
		last.add_child(cell)
		_node(cell, g, n, fits)
	_fill_row(last, masteries.size())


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


## A node: its name, its price or that it is learned, what it does, and what it waits for.
func _node(parent: Control, g: Dictionary, n: Dictionary, fits: Dictionary) -> void:
	var tamer := Growth.is_tamer(g)
	var why := Growth.why_not(g, _branch, n, fits)
	var has := why == "learned"
	var cost := Growth.price(n, Growth.helped(_branch, fits))
	var box := UiTheme.tile(UiTheme.LACQUER.lightened(0.03), Color(UiTheme.BRONZE, 0.25), 11.0)
	if has:
		box = UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.GOOD, 11.0)
	elif why == "":
		box = UiTheme.tile(UiTheme.LACQUER_LIGHT.lightened(0.08), UiTheme.ACCENT, 11.0)
	var col := _press_tile(parent, box, why == "", func() -> void:
		Growth.learn(g, _branch, n, fits)
		_done(g))
	_nodes.append(col.get_parent_control())
	var head := _row(col, 8)
	var name := UiTheme.label(n.name, UiTheme.TEXT_SIZE, UiTheme.TEXT if has or why == "" else UiTheme.DIM, true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name)
	var paid := "✓" if has else "free" if cost == 0 else "%d SP" % cost
	var tag := UiTheme.label(paid, UiTheme.TEXT_SIZE, UiTheme.GOOD if has else UiTheme.ACCENT if why == "" else UiTheme.DIM)
	tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head.add_child(tag)
	_categories(col, NxCategory.of(n))
	col.add_child(UiTheme.label(NxContent.tamer_node_text(n) if tamer else NxContent.node_text(n), UiTheme.SMALL,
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


## What the tamer pays now, and its passives, skills and Seal to choose from.
func _tamer_pages(parent: Control, g: Dictionary, fits: Dictionary) -> void:
	var on := Growth.helped(Growth.TAMER_BRANCH, fits)
	parent.add_child(UiTheme.label("%s %s: %s" % ["✓" if on else "○", Growth.HELP[Growth.TAMER_BRANCH][0][1], Growth.price_text(on)],
			UiTheme.SMALL, UiTheme.GOOD if on else UiTheme.DIM))
	parent.add_child(UiTheme.label("Skills learned: %d of %d" % [g.skills.size(), Growth.picks(g.rank)]))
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
			state = "from %s" % NxContent.STAGES[tier - 1] if tier > Growth.stage(g.rank) else "not learned"
		elif skill:
			state = "✓  " + state
		row.add_child(UiTheme.label(state, UiTheme.SMALL, UiTheme.GOOD if known and (skill or had > 0) else UiTheme.DIM))


## What the chosen skill does with what is learned of it, and the button that learns it: free, as many as the stage allows.
func _tamer_skill(parent: Control, g: Dictionary) -> void:
	if _page == PASSIVES or _page == SEAL:
		parent.add_child(UiTheme.label("Learned once; they take no slot in a battle." if _page == PASSIVES else "Laid on the ground to catch a wild monster. Every tamer has it.", UiTheme.TEXT_SIZE, UiTheme.TEXT, true))
		return
	parent.add_child(UiTheme.label(BattleTerms.tamer_card_text(NxBuild.tamer_card(g, _page)), UiTheme.TEXT_SIZE, UiTheme.TEXT, true))
	_categories(parent, NxContent.tamer_skill(_page).category)
	if g.skills.has(_page):
		return
	var tier := NxContent.tamer_skill(_page).tier
	var why := ""
	if tier > Growth.stage(g.rank):
		why = "from %s" % NxContent.STAGES[tier - 1]
	elif g.skills.size() >= Growth.picks(g.rank):
		why = "no more skills at this stage"
	var b := _button(parent, "Learn this skill (free)" if why == "" else "Learn this skill: %s" % why, func() -> void:
		Growth.learn_skill(g, _page)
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


func _kind(g: Dictionary) -> String:
	if Growth.is_tamer(g):
		return "The one who tames"
	var sp := NxContent.species(g.species)
	return " · ".join(sp.trees.map(func(id: StringName) -> String: return NxContent.tree_name(id)) + [_nature(g)])


## Its stat branch in one word.
func _nature(g: Dictionary) -> String:
	return NxContent.tree_name(g.nature).trim_prefix("Stat branch: ")


func _standing(g: Dictionary) -> String:
	return Growth.rank_name(g.rank) + ("" if Growth.is_tamer(g) else " · %s" % NxContent.TALENT_NAMES[g.talent - 1])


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
