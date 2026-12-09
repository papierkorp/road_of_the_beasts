extends Control
## The setup of the battle: three monsters, and for each the nodes it takes in its tree
## (docs/battle.md §7). The opponent draws three species and its nodes at random.

const BATTLE_SCENE := "res://battle/nx_battle.tscn"
const MENU_SCENE := "res://game/menu.tscn"
## Three fight; the fourth waits outside and is shown with the passive Reserve.
const TEAM := 4

var _columns: HBoxContainer
var _rises: Label
var _size: Label


func _ready() -> void:
	NxSession.auto = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.paper_rect())
	for p in NxContent.problems():
		push_error("NxContent: " + p)
	var ids := NxContent.species_ids()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	while NxSession.team.size() < TEAM:
		NxSession.team.append({species = ids[NxSession.team.size() % ids.size()], nature = NxBuild.random_nature(rng), nodes = []})
	for m in NxSession.team:
		if not NxContent.natures().has(m.get("nature", &"")):
			m["nature"] = NxBuild.random_nature(rng)
		if not NxContent.BLUEPRINTS.has(m.get("blueprint", &"")):
			m["blueprint"] = NxBuild.random_blueprint(NxContent.species(m.species), rng)
		if not m.has("talent"):
			m["talent"] = NxBuild.random_talent(rng)
		if not m.has("specials"):
			m["specials"] = NxBuild.random_specials(NxContent.species(m.species), rng, m.talent)
		if not m.has("carried"):
			m["carried"] = []

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	margin.add_child(col)

	var bar := HFlowContainer.new()                # it wraps where the screen is narrow, as on a phone
	bar.add_theme_constant_override("h_separation", 12)
	bar.add_theme_constant_override("v_separation", 8)
	col.add_child(bar)
	_bar_button(bar, "Back", func(): get_tree().change_scene_to_file(MENU_SCENE))
	var title := Label.new()
	title.text = "Battle"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UiTheme.ACCENT)
	title.custom_minimum_size.x = 140
	bar.add_child(title)
	var dice := _bar_button(bar, "Random", func():
		NxSession.randomize_all(NxSession.monster_rank)
		_rebuild())
	dice.tooltip_text = "Draws the monsters, their branches, nodes and skills and the tamer anew, at the rank of the monsters."
	_bar_button(bar, "−", _change_rises.bind(-1))
	_rises = Label.new()
	bar.add_child(_rises)
	_bar_button(bar, "+", _change_rises.bind(1))
	_bar_button(bar, "−", _change_size.bind(-1, false)).tooltip_text = "One monster less on your side."
	_bar_button(bar, "+", _change_size.bind(1, false)).tooltip_text = "One monster more on your side."
	_size = Label.new()
	bar.add_child(_size)
	_bar_button(bar, "−", _change_size.bind(-1, true)).tooltip_text = "One monster less on the other side."
	_bar_button(bar, "+", _change_size.bind(1, true)).tooltip_text = "One monster more on the other side."
	var two := CheckBox.new()
	two.text = "Two players at this device"
	two.button_pressed = NxSession.hotseat
	two.toggled.connect(func(on: bool): NxSession.hotseat = on)
	bar.add_child(two)
	var wild := CheckBox.new()
	wild.text = "Wild monsters (to catch)"
	wild.tooltip_text = "The opponents have no tamer; one that falls on Seal Ground is caught."
	wild.button_pressed = NxSession.wild
	wild.toggled.connect(func(on: bool): NxSession.wild = on)
	bar.add_child(wild)
	var home := _bar_button(bar, "Home field %d" % NxSession.home, func(): pass)
	home.tooltip_text = "Wild monsters only: so many Harm Ground and Wardens more in your half of their board (0 to 2)."
	home.pressed.connect(func():
		NxSession.home = (NxSession.home + 1) % 3
		home.text = "Home field %d" % NxSession.home)
	# the statue battle, a test of other rules: what every monster of both sides brings to it
	var statues := CheckBox.new()
	statues.text = "Statue battle (test)"
	statues.tooltip_text = "Other rules: every monster has a Statue that calls Copies of it; only announced attacks hit, and the side whose last Statue falls has lost. No tamer, no auras, a board of Blocks."
	statues.button_pressed = NxSession.statues
	statues.toggled.connect(func(on: bool): NxSession.statues = on)
	bar.add_child(statues)
	var at_start := _bar_button(bar, "At start %d" % NxSession.copies_start, func(): pass)
	at_start.tooltip_text = "Statue battle: the Copies of a monster that stand at the start."
	at_start.pressed.connect(func():
		NxSession.copies_start = (NxSession.copies_start + 1) % (NxSession.copies + 1)
		at_start.text = "At start %d" % NxSession.copies_start)
	var copies := _bar_button(bar, "Copies %d" % NxSession.copies, func(): pass)
	copies.tooltip_text = "Statue battle: the Copies a monster may have at one time (1 to 4)."
	copies.pressed.connect(func():
		NxSession.copies = NxSession.copies % 4 + 1
		NxSession.copies_start = mini(NxSession.copies_start, NxSession.copies)
		copies.text = "Copies %d" % NxSession.copies
		at_start.text = "At start %d" % NxSession.copies_start)
	var rounds := _bar_button(bar, "A new Copy after %d rounds" % NxSession.copy_rounds, func(): pass)
	rounds.tooltip_text = "Statue battle: a Statue that misses a Copy calls one at the start of the round so many rounds later (1 to 4)."
	rounds.pressed.connect(func():
		NxSession.copy_rounds = NxSession.copy_rounds % 4 + 1
		rounds.text = "A new Copy after %d rounds" % NxSession.copy_rounds)
	var hits := _bar_button(bar, "Statue stands %d" % NxSession.statue_hits, func(): pass)
	hits.tooltip_text = "Statue battle: the announced attacks a Statue stands, the one that fells it counted (1 to 3)."
	hits.pressed.connect(func():
		NxSession.statue_hits = NxSession.statue_hits % 3 + 1
		hits.text = "Statue stands %d" % NxSession.statue_hits)
	var hp := _bar_button(bar, "Copies: %s" % NxBattle.COPY_HP_NAMES[NxSession.copy_hp], func(): pass)
	hp.tooltip_text = "Statue battle, to be tried: a Copy falls to one hit of an announced attack, or has HP: then an announced attack deals damage to Copies and a hit to a Statue, and a skill that acts at once deals damage to Copies. Small numbers: a third of the HP of the monster, half the damage of an announced attack."
	hp.pressed.connect(func():
		var all: Array = NxBattle.COPY_HP_NAMES.keys()
		NxSession.copy_hp = all[(all.find(NxSession.copy_hp) + 1) % all.size()]
		hp.text = "Copies: %s" % NxBattle.COPY_HP_NAMES[NxSession.copy_hp])
	var moves := CheckBox.new()
	moves.text = "Statues can be pushed (1 square)"
	moves.button_pressed = NxSession.statue_moves
	moves.toggled.connect(func(on: bool): NxSession.statue_moves = on)
	bar.add_child(moves)
	var start := _bar_button(bar, "Start the battle", func(): get_tree().change_scene_to_file(BATTLE_SCENE))
	start.custom_minimum_size.x = 240

	# the columns scroll sideways where they do not fit; on a handheld the whole of them scrolls both ways and the
	# lists inside them do not scroll on their own
	var around := ScrollContainer.new()
	around.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not UiTheme.handheld():
		around.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(around)
	_columns = HBoxContainer.new()
	_columns.add_theme_constant_override("separation", 12)
	_columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	around.add_child(_columns)
	_rebuild()


## What holds a long list of a column: it scrolls on its own, but not on a handheld, where the screen scrolls as a
## whole and a list in it shows all it has.
func _list_box(col: Control) -> Control:
	var box: Control = MarginContainer.new()
	if not UiTheme.handheld():
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		box = scroll
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(box)
	return box


func _bar_button(parent: Control, text: String, action: Callable) -> Button:
	var x := Button.new()
	x.text = text
	x.custom_minimum_size = Vector2(56, 48)
	x.pressed.connect(action)
	parent.add_child(x)
	return x


func _change_size(by: int, foe: bool) -> void:
	if foe:
		NxSession.foe_size = clampi(NxSession.foe_size + by, 1, TEAM - 1)
	else:
		NxSession.team_size = clampi(NxSession.team_size + by, 1, TEAM - 1)
	_rebuild()


## A lower rank takes back what it no longer gives: nodes above its tier, then the last ones taken.
func _change_rises(by: int) -> void:
	NxSession.monster_rank = clampi(NxSession.monster_rank + by, 0, NxBuild.tamer_max_rank())
	var stage := NxBuild.tamer_stage(NxSession.monster_rank)
	for m in NxSession.team:
		var sp := NxContent.species(m.species)
		for n in NxContent.nodes(sp, m.nature, m.get("specials", [])):
			if m.nodes.has(n.id) and int(n.get("tier", 1)) > stage:
				NxBuild.drop(sp, m.nodes, n.id, m.nature, m.get("specials", []))
		while m.nodes.size() > NxBuild.rises(NxSession.monster_rank, m.get("talent", 1)):
			NxBuild.drop(sp, m.nodes, m.nodes[-1], m.nature, m.get("specials", []))
	_rebuild()


func _rebuild() -> void:
	_rises.text = "Monsters: %s · %d rises" % [NxBuild.tamer_rank_name(NxSession.monster_rank), NxBuild.rises(NxSession.monster_rank)]
	for m in NxSession.team:                      # a talent set lower, a mastery chosen anew: what no longer fits goes
		while m.nodes.size() > NxBuild.rises(NxSession.monster_rank, m.get("talent", 1)):
			NxBuild.drop(NxContent.species(m.species), m.nodes, m.nodes[-1], m.nature, m.get("specials", []))
	for c in _columns.get_children():
		c.queue_free()
	_columns.add_child(_tamer_column())
	var bench := NxBuild.tamer_passives(NxSession.tamer_nodes).has(&"reserve")
	_size.text = "%d against %d" % [NxSession.team_size, NxSession.foe_size]
	for i in TEAM:                                # the monsters that fight, then the Reserve
		if i < NxSession.team_size or (bench and i == TEAM - 1):
			_columns.add_child(_column(i))


func _column(i: int) -> Control:
	var m: Dictionary = NxSession.team[i]
	var sp := NxContent.species(m.species)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.x = 400
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)

	if i == TEAM - 1:
		var bench := Label.new()
		bench.text = "Reserve"
		bench.add_theme_color_override("font_color", UiTheme.ACCENT)
		col.add_child(bench)
	var pick := OptionButton.new()
	var ids := NxContent.species_ids()
	for id in ids:
		pick.add_item(NxContent.species(id).display_name)
	pick.select(ids.find(m.species))
	pick.custom_minimum_size.y = 48
	pick.item_selected.connect(func(k: int):
		m.species = ids[k]
		m.nodes = []
		var rng := RandomNumberGenerator.new()          # a new monster: its stat branch and its blueprint are drawn
		rng.randomize()
		m.nature = NxBuild.random_nature(rng)
		m.blueprint = NxBuild.random_blueprint(NxContent.species(m.species), rng)
		m.talent = NxBuild.random_talent(rng)
		m.specials = NxBuild.random_specials(NxContent.species(m.species), rng, m.talent)
		m.carried = []
		_rebuild())
	col.add_child(pick)
	# the stat branch is drawn when a monster spawns; here it can be set to try each
	var natures := NxContent.natures()
	var third := OptionButton.new()
	for id in natures:
		third.add_item(NxContent.tree_name(id))
	third.select(natures.find(m.nature))
	third.custom_minimum_size.y = 44
	third.tooltip_text = "Drawn once when a monster spawns. Set here to try each."
	third.item_selected.connect(func(k: int):
		m.nature = natures[k]
		m.nodes = m.nodes.filter(func(id): return NxContent.nodes(sp, m.nature, m.specials).any(func(n): return n.id == id))
		for id in m.nodes.duplicate():                 # a node whose root went with the old branch
			var n: Dictionary = NxContent.nodes(sp, m.nature, m.specials).filter(func(x): return x.id == id)[0]
			if String(n.needs) != "" and not m.nodes.has(n.needs):
				NxBuild.drop(sp, m.nodes, id, m.nature, m.specials)
		_rebuild())
	col.add_child(third)

	var what := Label.new()
	what.text = "%s · %s" % [NxContent.tree_name(sp.kin), NxContent.tree_name(sp.element)]
	what.add_theme_color_override("font_color", UiTheme.ACCENT)
	col.add_child(what)
	var gift := OptionButton.new()
	for k in 3:
		gift.add_item("Talent: %s" % NxContent.TALENT_NAMES[k])
	gift.select(clampi(m.talent, 1, 3) - 1)
	gift.custom_minimum_size.y = 44
	gift.clip_text = true
	gift.tooltip_text = "Drawn once when a monster spawns: how many nodes it draws from the special pool and how many rises it gets on top when that branch opens. Set here to try each; the special branch is drawn anew."
	gift.item_selected.connect(func(k: int):
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		m.talent = k + 1
		m.nodes = m.nodes.filter(func(id): return not NxContent.special_nodes(m.specials).any(func(n): return n.id == id))
		m.specials = NxBuild.random_specials(sp, rng, m.talent)
		_rebuild())
	col.add_child(gift)
	var gives := Label.new()
	gives.text = "%d special nodes, +%d rises at %s" % [NxContent.TALENT_NODES[m.talent - 1], NxContent.TALENT_RISES[m.talent - 1], NxContent.TAMER_STAGES[NxContent.SPECIAL_STAGE - 1]]
	gives.add_theme_font_size_override("font_size", 14)
	gives.add_theme_color_override("font_color", UiTheme.DIM)
	col.add_child(gives)
	var prints: Array = NxContent.BLUEPRINTS.keys()
	var stats := OptionButton.new()
	for id: StringName in prints:
		stats.add_item("Blueprint: %s" % NxContent.BLUEPRINTS[id].name)
	stats.select(prints.find(m.blueprint))
	stats.custom_minimum_size.y = 44
	stats.clip_text = true
	stats.tooltip_text = "What each stage adds to its stats. Drawn once when a monster spawns, more often the one its Kin leans to. Set here to try each."
	stats.item_selected.connect(func(k: int):
		m.blueprint = prints[k]
		_rebuild())
	col.add_child(stats)
	var grows := Label.new()
	grows.text = NxContent.blueprint_text(m.blueprint)
	grows.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	grows.add_theme_font_size_override("font_size", 14)
	grows.add_theme_color_override("font_color", UiTheme.DIM)
	col.add_child(grows)
	var stage := NxBuild.tamer_stage(NxSession.monster_rank)
	var u := NxBuild.monster(m, stage, true)        # with every skill it knows
	var carried := NxBuild.loadout(m, stage)
	var slots := NxBuild.skill_slots(m, stage)
	var aura: Array = NxContent.AURAS[u.aura]
	var card := RichTextLabel.new()
	card.bbcode_enabled = true
	card.fit_content = true
	card.add_theme_font_size_override("normal_font_size", 16)
	card.add_theme_font_size_override("bold_font_size", 16)
	var t := "[b]HP[/b] %d   [b]AP[/b] %d   [b]Tempo[/b] %d\n" % [u.max_hp, u.max_ap, u.tempo]
	t += "[b]Aura · %s[/b] (%s%s): %s\n" % [aura[0], "8 squares" if u.aura_wide else "4 squares", ", stronger" if u.aura_strong else "", aura[1] + ((" Stronger: " + aura[2]) if u.aura_strong else "")]
	for id in u.traits:
		t += "[b]Passive · %s[/b]: %s\n" % [NxContent.TRAITS[id][0], NxContent.TRAITS[id][1]]
	t += "[b]Skills · its own, and %d of %d carried[/b] (it knows %d more)\n" % [carried.size(), slots, u.skills.size() - 1]
	for c in u.skills:
		var own: bool = c.id == sp.signature
		var line := "[b]%s[/b]%s: %s" % [c.name, " ★ its own, always with it" if own else "", NxContent.card_text(c)]
		t += ("● %s\n" % line) if own or carried.has(c.id) else "[color=#%s]○ %s[/color]\n" % [UiTheme.DIM.to_html(false), line]
	card.text = t.strip_edges()
	col.add_child(card)
	var carry := HFlowContainer.new()
	col.add_child(carry)
	for c in u.skills:
		var id: StringName = c.id
		if id == sp.signature:
			continue                              # its own skill takes no place
		var on: bool = carried.has(id)
		var x := _toggle(carry, c.name, on, not on and carried.size() >= slots)
		x.custom_minimum_size = Vector2(0, 36)
		x.tooltip_text = "Carried into the battle" if on else "Known, not carried"
		x.pressed.connect(func():
			if on:
				m.carried.erase(id)
			else:
				m.carried.append(id)
			_rebuild())

	var rises := NxBuild.rises(NxSession.monster_rank, m.talent)
	var left: int = rises - m.nodes.size()
	var head := Label.new()
	head.text = "Tree · %d of %d rises left" % [left, rises]
	head.add_theme_color_override("font_color", UiTheme.ACCENT)
	col.add_child(head)
	var scroll := _list_box(col)
	var tree := VBoxContainer.new()
	tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tree.add_theme_constant_override("separation", 4)
	scroll.add_child(tree)
	var nodes := NxContent.nodes(sp, m.nature, m.specials)
	var parts: Array = [["%s · its own skill" % sp.display_name, NxContent.own_nodes(sp)]]
	parts.append(["Kin: " + NxContent.tree_name(sp.kin), NxContent.tree_nodes(sp.kin, sp.skills)])
	parts.append(["Element: " + NxContent.tree_name(sp.element), NxContent.tree_nodes(sp.element, sp.skills)])
	parts.append([NxContent.tree_name(m.nature), NxContent.tree_nodes(m.nature)])
	parts.append(["Special (drawn from a pool, opens at %s)" % NxContent.TAMER_STAGES[NxContent.SPECIAL_STAGE - 1], NxContent.special_nodes(m.specials)])
	for part: Array in parts:
		var name := Label.new()
		name.text = part[0]
		name.add_theme_color_override("font_color", UiTheme.DIM)
		tree.add_child(name)
		if part[0].begins_with("Special"):
			var again := Button.new()
			again.text = "Draw the special branch anew"
			again.add_theme_font_size_override("font_size", 14)
			again.pressed.connect(func():
				var rng := RandomNumberGenerator.new()
				rng.randomize()
				m.nodes = m.nodes.filter(func(id): return not NxContent.special_nodes(m.specials).any(func(n): return n.id == id))
				m.specials = NxBuild.random_specials(sp, rng, m.talent)
				_rebuild())
			tree.add_child(again)
		var said := false
		for n: Dictionary in part[1]:
			if n.has("group") and not said:           # of the masteries of a Kin a monster takes one
				said = true
				var one := Label.new()
				one.text = "Mastery: choose one of these"
				one.add_theme_font_size_override("font_size", 14)
				one.add_theme_color_override("font_color", UiTheme.ACCENT)
				tree.add_child(one)
			if String(n.needs) == "":
				_branch(tree, sp, m, nodes, n, 0, left)
	return panel


## A node and, indented below it, the nodes that need it.
func _branch(parent: Control, sp: NxSpecies, m: Dictionary, nodes: Array[Dictionary], n: Dictionary, depth: int, left: int) -> void:
	var row := HBoxContainer.new()
	var indent := Control.new()
	indent.custom_minimum_size.x = depth * 30
	row.add_child(indent)
	var taken: bool = m.nodes.has(n.id)
	var open: bool = String(n.needs) == "" or m.nodes.has(n.needs)
	var x := Button.new()
	var tier := int(n.get("tier", 1))
	var stage := NxBuild.tamer_stage(NxSession.monster_rank)
	x.text = "%s%s · %s%s — %s%s" % ["↳ " if depth > 0 else "", NxContent.node_kind(n), n.name, "", NxContent.node_text(n, sp.aura), "" if tier <= stage else "  (from %s)" % NxContent.TAMER_STAGES[tier - 1]]
	x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	x.alignment = HORIZONTAL_ALIGNMENT_LEFT
	x.add_theme_font_size_override("font_size", 15)
	x.custom_minimum_size.y = 44
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.toggle_mode = true
	x.button_pressed = taken
	var other: bool = n.has("group") and nodes.any(func(o: Dictionary) -> bool: return o.get("group", "") == n.group and o.id != n.id and m.nodes.has(o.id))
	x.disabled = not taken and (not open or left <= 0 or tier > stage or other)
	x.pressed.connect(func():
		if taken:
			NxBuild.drop(sp, m.nodes, n.id, m.nature, m.specials)
		else:
			m.nodes.append(n.id)
		_rebuild())
	row.add_child(x)
	parent.add_child(row)
	for child in nodes:
		if String(child.needs) == String(n.id):
			_branch(parent, sp, m, nodes, child, depth + 1, left)


# ---------------------------------------------------------------- the tamer

## The tamer: its rank, the skills it learned and carries, and under each skill the branch of its upgrades.
func _tamer_column() -> Control:
	var rank := NxSession.tamer_rank
	var stage := NxBuild.tamer_stage(rank)
	var taken: Array = NxSession.tamer_nodes
	var learned: Array = NxSession.tamer_skills
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 1.25
	panel.custom_minimum_size.x = 480
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	var bar := HBoxContainer.new()
	col.add_child(bar)
	var title := Label.new()
	title.text = "Tamer"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", UiTheme.ACCENT)
	title.custom_minimum_size.x = 140
	bar.add_child(title)
	_bar_button(bar, "−", _change_tamer_rank.bind(-1))
	var name := Label.new()
	name.text = " %s " % NxBuild.tamer_rank_name(rank)
	bar.add_child(name)
	_bar_button(bar, "+", _change_tamer_rank.bind(1))

	var picks := NxBuild.tamer_picks(rank)
	var slots := NxBuild.tamer_slots(rank, taken)
	while NxSession.tamer_carried.size() > slots:
		NxSession.tamer_carried.pop_back()
	var points := NxBuild.tamer_points(rank)
	var left: int = points - taken.size()
	var info := RichTextLabel.new()
	info.bbcode_enabled = true
	info.fit_content = true
	info.add_theme_font_size_override("normal_font_size", 16)
	info.add_theme_font_size_override("bold_font_size", 16)
	info.text = "A stage opens skills and the next tier of upgrades; a step between gives 1 point.\n[b]Learned %d of %d · carried %d of %d · used per battle %d (the Seal is free) · points left %d of %d[/b]" % [learned.size(), picks, NxSession.tamer_carried.size(), slots, NxBuild.tamer_actions(rank), left, points]
	col.add_child(info)

	var scroll := _list_box(col)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	var passive := Label.new()
	passive.text = "The tamer"
	passive.add_theme_font_size_override("font_size", 19)
	passive.add_theme_color_override("font_color", UiTheme.ACCENT)
	list.add_child(passive)
	for n in NxContent.tamer_branch(&""):
		_tamer_branch(list, n, 0, left, stage)
	list.add_child(HSeparator.new())
	var ids: Array[StringName] = [NxContent.SEAL]
	var rest := NxContent.tamer_skill_ids()
	rest.sort_custom(func(a: StringName, b: StringName) -> bool: return NxContent.tamer_skill(a).tier < NxContent.tamer_skill(b).tier)
	ids.append_array(rest)
	for id in ids:
		var seal := id == NxContent.SEAL
		var known: bool = seal or learned.has(id)
		var carried: bool = NxSession.tamer_carried.has(id)
		var card: Dictionary = NxBuild.tamer(taken, [id], false).skills[0]
		var row := HBoxContainer.new()
		list.add_child(row)
		var head := Label.new()
		head.text = card.name
		head.add_theme_font_size_override("font_size", 19)
		head.add_theme_color_override("font_color", UiTheme.ACCENT if known else UiTheme.DIM)
		head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(head)
		if seal:
			var always := Label.new()
			always.text = "always with you"
			always.add_theme_color_override("font_color", UiTheme.DIM)
			row.add_child(always)
		else:
			var from: int = NxContent.tamer_skill(id).tier
			var learn := _toggle(row, "Learned" if known else ("Learn" if from <= stage else "from " + NxContent.TAMER_STAGES[from - 1]), known, not known and (learned.size() >= picks or from > stage))
			learn.custom_minimum_size.x = 96 if from <= stage else 170
			learn.pressed.connect(func():
				if known:
					learned.erase(id)
					NxSession.tamer_carried.erase(id)
					for n in NxContent.tamer_branch(id):
						taken.erase(n.id)
				else:
					learned.append(id)
					if NxSession.tamer_carried.size() < slots:      # a new skill is carried while there is room
						NxSession.tamer_carried.append(id)
				_rebuild())
			if known:
				var carry := _toggle(row, "Carried" if carried else "Carry", carried, not carried and NxSession.tamer_carried.size() >= slots)
				carry.pressed.connect(func():
					if carried:
						NxSession.tamer_carried.erase(id)
					else:
						NxSession.tamer_carried.append(id)
					_rebuild())
		var text := Label.new()
		text.text = NxContent.tamer_card_text(card)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_theme_font_size_override("font_size", 15)
		if not known:
			text.add_theme_color_override("font_color", UiTheme.DIM)
		list.add_child(text)
		for n in NxContent.tamer_branch(id):             # shown for a skill not learned too, to be read
			if String(n.needs) == "":
				_tamer_branch(list, n, 0, left if known else 0, stage)
		list.add_child(HSeparator.new())
	return panel


func _toggle(parent: Control, text: String, on: bool, off: bool) -> Button:
	var x := Button.new()
	x.text = text
	x.toggle_mode = true
	x.button_pressed = on
	x.disabled = off
	x.custom_minimum_size = Vector2(96, 40)
	x.add_theme_font_size_override("font_size", 15)
	parent.add_child(x)
	return x


func _tamer_branch(parent: Control, n: Dictionary, depth: int, left: int, stage: int) -> void:
	var taken: Array = NxSession.tamer_nodes
	var row := HBoxContainer.new()
	var indent := Control.new()
	indent.custom_minimum_size.x = 14 + depth * 26
	row.add_child(indent)
	var has: bool = taken.has(n.id)
	var open: bool = String(n.needs) == "" or taken.has(n.needs)
	var tier := int(n.tier)
	var x := Button.new()
	x.text = "%s%s — %s%s" % ["↳ " if depth > 0 else "", n.name, NxContent.tamer_node_text(n), "" if tier <= stage else "  (from %s)" % NxContent.TAMER_STAGES[tier - 1]]
	x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	x.alignment = HORIZONTAL_ALIGNMENT_LEFT
	x.add_theme_font_size_override("font_size", 15)
	x.custom_minimum_size.y = 40
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.toggle_mode = true
	x.button_pressed = has
	x.disabled = not has and (not open or left <= 0 or tier > stage)
	x.pressed.connect(func():
		if has:
			NxBuild.drop_tamer_node(taken, n.id)
		else:
			taken.append(n.id)
		_rebuild())
	row.add_child(x)
	parent.add_child(row)
	for child in NxContent.tamer_branch(StringName(n.target)):
		if String(child.needs) == String(n.id):
			_tamer_branch(parent, child, depth + 1, left, stage)


## A lower rank takes back what it no longer gives: upgrades above its tier or its points, skills and slots.
func _change_tamer_rank(by: int) -> void:
	NxSession.tamer_rank = clampi(NxSession.tamer_rank + by, 0, NxBuild.tamer_max_rank())
	var rank := NxSession.tamer_rank
	var taken: Array = NxSession.tamer_nodes
	var late := NxSession.tamer_skills.filter(func(id: StringName) -> bool: return NxContent.tamer_skill(id).tier > NxBuild.tamer_stage(rank))
	while not late.is_empty() or NxSession.tamer_skills.size() > NxBuild.tamer_picks(rank):
		var gone: StringName = late.pop_back() if not late.is_empty() else NxSession.tamer_skills[-1]
		NxSession.tamer_skills.erase(gone)
		NxSession.tamer_carried.erase(gone)
		for n in NxContent.tamer_branch(gone):
			taken.erase(n.id)
	while NxSession.tamer_carried.size() > NxBuild.tamer_slots(rank, taken):
		NxSession.tamer_carried.pop_back()
	for n in NxContent.tamer_nodes():
		if taken.has(n.id) and int(n.tier) > NxBuild.tamer_stage(rank):
			NxBuild.drop_tamer_node(taken, n.id)
	while taken.size() > NxBuild.tamer_points(rank):
		NxBuild.drop_tamer_node(taken, taken[-1])
	_rebuild()
