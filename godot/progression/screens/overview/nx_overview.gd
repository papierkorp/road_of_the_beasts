extends Control
## The overview: everything the battle holds, read from the content files (docs/battle/battle.md, docs/battle/tamer.md): species
## and their branches, the Kin branches, the stat branches, the special pool, growth, every skill,
## passives and terrain, and the tamer.

## What the filter can be set to with one tap, beside typing.
const KINDS: Array[String] = ["NEW SKILL", "SKILL CHANGE", "PASSIVE", "MASTERY", "STAT", "STATUE NODE", "SKILL SLOT"]

## A page is written only when it is opened: all of them at once take seconds. `_written`: the filter each was written with.
var _texts: Array[RichTextLabel] = []
var _written: Array = []
var _tabs: TabContainer
var _filter := ""
var _field: LineEdit
## The text a row or the title of its section must hold to be shown; empty: everything.
static var _needle := ""
static var _title := ""
## A word in capitals, as the list gives the kinds and the marks of a skill, must stand as written.
static var _exact := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.ground_rect())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	margin.add_child(col)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	col.add_child(bar)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(90, 48)
	back.pressed.connect(func(): PauseMenu.to_main_menu(get_tree()))
	bar.add_child(back)
	var title := Label.new()
	title.text = "Overview"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UiTheme.ACCENT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	# the filter: a button with what there is to filter by, a field to type, a button to clear
	var pick := MenuButton.new()
	pick.text = "Filter ▾"
	pick.flat = false
	pick.custom_minimum_size = Vector2(120, 48)
	pick.tooltip_text = "Shows only the rows that hold the chosen word, and whole sections whose title holds it."
	var menu := pick.get_popup()
	var words: Array[String] = []
	for group: Array in [["Kins", NxContent.kin_ids().map(func(k: StringName) -> String: return NxContent.tree_name(k))],
			["Elements", NxContent.element_ids().map(func(k: StringName) -> String: return NxContent.tree_name(k))],
			["Monsters", NxContent.species_ids().map(func(k: StringName) -> String: return NxContent.species(k).display_name)],
			["Stages", NxContent.STAGES], ["Kinds of node", KINDS],
			["Categories", BattleTerms.CATEGORIES.values().map(func(g: Dictionary) -> String: return String(g.name).to_upper())],
			["Parts of the categories", _parts()]]:
		menu.add_separator(group[0])
		words.append("")
		for w: String in group[1]:
			menu.add_item(w)
			words.append(w)
	menu.index_pressed.connect(func(i: int): _set_filter(words[i]))
	bar.add_child(pick)
	_field = LineEdit.new()
	_field.placeholder_text = "or type a word"
	_field.custom_minimum_size = Vector2(260, 48)
	_field.text_changed.connect(func(t: String): _apply(t))
	bar.add_child(_field)
	var clear := Button.new()
	clear.text = "Show all"
	clear.custom_minimum_size = Vector2(110, 48)
	clear.pressed.connect(func(): _set_filter(""))
	bar.add_child(clear)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_stylebox_override("panel", StyleBoxEmpty.new())      # the pages lie on the paper
	col.add_child(tabs)
	_tabs = tabs
	for page: Array in _pages():
		var scroll := ScrollContainer.new()
		scroll.name = page[0]
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		tabs.add_child(scroll)
		var text := RichTextLabel.new()
		text.bbcode_enabled = true
		text.fit_content = true
		text.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS      # the pictures of the monsters are shown small
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_font_size_override("normal_font_size", 20)
		text.add_theme_font_size_override("bold_font_size", 20)
		scroll.add_child(text)
		_texts.append(text)
		_written.append(null)
	tabs.tab_changed.connect(func(_i: int) -> void: _write.call_deferred())
	_write.call_deferred()                    # once the page knows its width


func _set_filter(word: String) -> void:
	_field.text = word
	_apply(word)


func _apply(word: String) -> void:
	_filter = word
	_write()


## Writes the open page, if it does not stand there with this filter already.
func _write() -> void:
	var i := _tabs.current_tab
	if _written[i] != _filter:
		_written[i] = _filter
		_texts[i].text = _made(_pages()[i], _filter)


## Every page as [title, text in BBCode]; the tests read them too. With a `filter`, only the rows that hold it and
## the sections whose title holds it.
static func pages(filter := "") -> Array:
	return _pages().map(func(page: Array) -> Array: return [page[0], _made(page, filter)])


static func _made(page: Array, filter: String) -> String:
	_needle = filter.strip_edges()
	_exact = _needle != "" and _needle == _needle.to_upper() and _needle != _needle.to_lower()
	if not _exact:
		_needle = _needle.to_lower()
	_title = ""
	var text := _finish((page[1] as Callable).call())
	_needle = ""
	return text


## The title of every page and what writes it.
static func _pages() -> Array:
	return [
		["Battle rules", func() -> String: return rules()],
		["Monsters", func() -> String: return _species()],
		["Kins", func() -> String: return _kins()],
		["Elements", func() -> String: return _elements()],
		["Stat branches", func() -> String: return _branches(NxContent.natures(), "A monster draws one of these when it spawns. Every monster starts alike: 1 HP, 2 AP, no Movement, 1 Speed. Each of the four stats can be trained from the first stage on, as often as the SP allow; the more of a stat, the dearer its next training, and the strengths of the branch cost least. Its masteries open at Immortal. What they cost stands under Growth.")],
		["Special pool", func() -> String: return _pool()],
		["Growth", func() -> String: return _growth()],
		["Skills", func() -> String: return _skills()],
		["Categories", func() -> String: return _categories()],
		["Shapes", func() -> String: return _shapes()],
		["Passives and board", func() -> String: return _rules()],
		["Tamer", func() -> String: return _tamer()],
	]


## Drops the sections a filter left without a row.
static func _finish(text: String) -> String:
	var parts := text.split(char(1))
	var out := parts[0] if _needle == "" or parts[0].contains("[table") else ""
	for k in range(1, parts.size()):
		var title := parts[k].get_slice(char(2), 0)
		var body := parts[k].get_slice(char(2), 1)
		if _needle == "" or body.contains("[table") or _holds(title):
			out += "\n[font_size=26][color=#%s][b]%s[/b][/color][/font_size]\n%s" % [UiTheme.ACCENT.to_html(false), title, body]
	if out.strip_edges() == "":
		out = "Nothing here holds “%s”." % _needle
	return out


static func _holds(text: String) -> bool:
	return text.contains(_needle) if _exact else text.to_lower().contains(_needle)


## The title of a section; `_finish` gives it its look.
static func _head(text: String) -> String:
	_title = text
	return char(1) + text + char(2)


static func _table(heads: Array, rows: Array) -> String:
	var shown: Array = rows
	if _needle != "" and not _holds(_title):
		shown = rows.filter(func(row: Array) -> bool: return _holds(" ".join(row.map(func(c) -> String: return str(c)))))
		if shown.is_empty():
			return ""
	var t := "[table=%d]" % heads.size()
	for h in heads:
		t += "[cell][color=#%s][b]%s[/b]   [/color][/cell]" % [UiTheme.ACCENT.to_html(false), h]
	for row: Array in shown:
		for c in row:
			t += "[cell]%s   [/cell]" % str(c)
	return t + "[/table]\n"


static func _stage(tier: int) -> String:
	return NxContent.STAGES[clampi(tier, 1, 4) - 1]


## The nodes of a branch: from which stage, what kind of thing, what it does, what it hangs on.
static func _nodes(nodes: Array, sp: NxMonster = null) -> String:
	var names := {}
	for n: Dictionary in nodes:
		names[n.id] = n.name
	var rows: Array = []
	var sorted := nodes.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tier", 1)) < int(b.get("tier", 1)))
	for n: Dictionary in sorted:
		var star := " ◉" if sp != null and n.effect == "learn" and StringName(n.target) == sp.signature else ""
		rows.append([_stage(int(n.get("tier", 1))), NxContent.node_kind(n), "[b]%s[/b]%s" % [n.name, star], _signs(NxCategory.of(n)), NxContent.node_text(n) + (" · free" if Growth.price(n) == 0 else " · %d SP, with help down to %d" % [Growth.price(n), Growth.price(n, 2)]), names.get(n.needs, "")])
	if rows.all(func(row: Array) -> bool: return row[5] == ""):      # nothing hangs on anything: no such column
		return _table(["From", "Kind", "Node", "Category", "What it does"], rows.map(func(row: Array) -> Array: return row.slice(0, 5)))
	return _table(["From", "Kind", "Node", "Category", "What it does", "Needs"], rows)


static func _species() -> String:
	var t := "A monster is a member of one Kin (its body) and one Element (its power). It has five branches: its own skill, its Kin, its Element, a stat branch and a special branch, the last two drawn when it spawns. It starts with three things: the first skill of its Kin, which moves others; the announced attack of its Element ◆; and its own skill ◉, which hunts Statues or Copies, makes it more than others in a stat, or is a trick. The attack and its own skill are always with it and take no place. At Immortal it takes one mastery, of any of its branches; two of them are its own.\n"
	# the grid: Kins down, Elements across
	var grid: Array = []
	var heads: Array = [""]
	for e in NxContent.element_ids():
		heads.append(NxContent.tree_name(e))
	for k in NxContent.kin_ids().filter(func(x: StringName) -> bool: return not NxContent.tree(x).apart):
		var row: Array = ["[b]%s[/b]" % NxContent.tree_name(k)]
		for e in NxContent.element_ids():
			var here: Array[String] = []
			for id in NxContent.species_ids():
				var sp := NxContent.species(id)
				if sp.kin == k and sp.element == e:
					here.append(sp.display_name)
			row.append(", ".join(here) if not here.is_empty() else "·")
		grid.append(row)
	t += _head("The grid") + _table(heads, grid) + "The Void has no Element: %s.\n" % ", ".join(NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).element == &"").map(func(id: StringName) -> String: return NxContent.species(id).display_name))
	var rows: Array = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		rows.append([picture(id, 64), "[b]%s[/b]" % sp.display_name, NxContent.tree_name(sp.kin), _element(sp),
			NxContent.skill(sp.signature).display_name, " or ".join(sp.masteries.map(func(m: Dictionary) -> String: return "%s (%s)" % [m.get("name", "·"), {"learn": "skill", "trait": "passive"}.get(m.get("effect", ""), "its Statue" if m.get("effect", "") in NxContent.STATUE_EFFECTS else "its own skill changed")]))])
	t += _head("The monsters") + _table(["", "Monster", "Kin", "Element", "Own skill ◉", "Own masteries"], rows)
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		t += _head("%s  ·  %s, %s" % [sp.display_name, NxContent.tree_name(sp.kin), _element(sp)])
		t += picture(id, 160) + "\n"
		t += "Copies · %s\n" % NxContent.company_text(sp)
		t += "%s ◉: %s\n" % [NxContent.skill(sp.signature).display_name, BattleTerms.card_text(NxContent.card(sp.signature), true)]
		t += _nodes(NxContent.own_nodes(sp), sp)
	return t


static func _element(sp: NxMonster) -> String:
	return NxContent.tree_name(sp.element) if sp.element != &"" else "no Element"


## The picture of a species as a tag for a text, `px` high; nothing if it has none (`figures/monsters/<id>.png`).
static func picture(id: StringName, px: int) -> String:
	var path := "res://look/figures/monsters/%s.png" % String(id)
	return "[img=%dx%d]%s[/img]" % [px, px, path] if ResourceLoader.exists(path) else ""


static func _members(branch: StringName) -> String:
	var who: Array[String] = []
	for s in NxContent.species_ids():
		if NxContent.species(s).trees.has(branch):
			who.append(NxContent.species(s).display_name)
	return ", ".join(who) if not who.is_empty() else "no monster yet"


static func _kins() -> String:
	var t := "The Kin is the body: it moves itself and others and deals no damage. Its branch: the passive every member can take, two skills of position and one no other Kin has (the first known from the start, the others from Foundation and Core) with their upgrades, and at Immortal one skill slot and three masteries: for its first skill, its special one or its passive.\n"
	t += _special(NxContent.kin_ids(), "Kin")
	for id in NxContent.kin_ids():
		t += _head("%s  ·  %s" % [NxContent.tree_name(id), _members(id)]) + "[i]%s[/i]\n" % NxContent.tree(id).special + _nodes(NxContent.tree_nodes(id))
	return t


## What sets each branch of `ids` apart, as one table at the head of a page.
static func _special(ids: Array, what: String) -> String:
	var rows: Array = []
	for id: StringName in ids:
		rows.append(["[b]%s[/b]" % NxContent.tree_name(id), NxContent.tree(id).special])
	return _head("What sets each %s apart" % what) + _table([what, "What is special about it"], rows)


static func _elements() -> String:
	var t := "The Element is the power. Its branch: its announced attack, known from the start, with its larger shapes; two more skills (from Qi Gathering and Core) that make the attack stronger or safer, hinder the other side or give back AP, Movement or Speed, and deal no damage; and its Statue: a trait from Foundation and two of the four paths (Stone, Host, Call, Plinth). A path is a node from Foundation and a mastery at Immortal. What is spent on the Statue is missing for the Copies, and what raises a Statue may cost 40 or 60 SP.\n"
	t += _special(NxContent.element_ids(), "Element")
	for id in NxContent.element_ids():
		t += _head("%s  ·  %s" % [NxContent.tree_name(id), _members(id)]) + "[i]%s[/i]\n" % NxContent.tree(id).special
		t += _nodes(NxContent.tree_nodes(id))
	return t


static func _branches(ids: Array, intro: String) -> String:
	var t := intro + "\n"
	for id: StringName in ids:
		t += _head(NxContent.tree_name(id)) + (NxContent.growth_text(id) + "\n" if NxContent.natures().has(id) else "") + _nodes(NxContent.tree_nodes(id).filter(func(n: Dictionary) -> bool: return not n.get("training", false)))
	return t


static func _pool() -> String:
	var t := "The special branch of a monster opens at %s. When a monster spawns it draws nodes from this pool, as many as its talent says (%s: %d · %s: %d · %s: %d), out of the own skills of other monsters. They are weaker here: without upgrades and masteries, and with a smaller leap in a stat.\n\n" % [
		NxContent.STAGES[NxContent.SPECIAL_STAGE - 1], NxContent.TALENT_NAMES[0], NxContent.TALENT_NODES[0], NxContent.TALENT_NAMES[1], NxContent.TALENT_NODES[1], NxContent.TALENT_NAMES[2], NxContent.TALENT_NODES[2]]
	var rows: Array = []
	var nodes := NxContent.tree_nodes(NxContent.SPECIAL_POOL)
	nodes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tier", 1)) < int(b.get("tier", 1)))
	for n in nodes:
		var whose := NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).signature == StringName(n.target))
		rows.append([_stage(int(n.get("tier", 1))), NxContent.node_kind(n), "[b]%s[/b]" % n.name, _signs(NxCategory.of(n)), NxContent.node_text(n), ", ".join(whose.map(func(id: StringName) -> String: return NxContent.species(id).display_name))])
	return t + _table(["From", "Kind", "Node", "Category", "What it does", "Own skill of"], rows)


static func _growth() -> String:
	var t := "A monster and the tamer grow alike, by skill points (SP): four stages with %d steps each. A monster starts with %d SP; a step between two stages gives %d SP; a stage opens the next tier of nodes and gives a monster %d.\n" % [NxContent.STEPS, Growth.SP_START, Growth.SP_STEP, Growth.SP_STAGE]
	var rows: Array = []
	for s in 4:
		var rank := s * NxContent.STEPS + NxContent.STEPS - 1
		rows.append(["[b]%s[/b]" % NxContent.STAGES[s], Growth.SP_START + Growth.SP_STEP * Growth.steps(rank) + Growth.SP_STAGE * s, Growth.SP_STEP * Growth.steps(rank), Growth.SKILL_SLOTS[s], Growth.TAMER_PICKS[s], Growth.TAMER_SLOTS[s], Growth.TAMER_ACTIONS[s]])
	t += _head("Stages") + _table(["Stage", "SP of a monster at its last step", "SP of the tamer", "Monster: skills carried", "Tamer: skills learned", "Tamer: skills carried", "Tamer: skills used per battle"], rows)
	rows = []
	var names := {own = "Its own skill", kin = "Kin", element = "Element", stats = "Stat branch", special = "Special branch", tamer = "Tamer: skills and passives"}
	for branch: String in Growth.HELP:
		var tamer := branch == Growth.TAMER_BRANCH
		rows.append(["[b]%s[/b]" % names[branch], "always open" if tamer else Growth.HELP[branch][0][1], Growth.HELP[branch][-1][1]])
	t += _head("What a node costs") + "One of three prices: %d SP (normal: a skill, an upgrade, a passive), %d (strong: a skill slot, Brood, a Copy more at one time, Copies sooner), %d (greatest: a hit more). At home the first thing opens a branch, the second takes %d in 100 off its prices; a closed branch can be neither learned nor emptied, but what a monster learned in the wild stays. One monster can be bound to the Heart of the World: that opens every branch and makes it cheaper; loosed again, it forgets everything. A branch learned at home is bound to what helped it: when that is gone, the branch is emptied and its SP come back. A mastery opens at Immortal and is free; a monster has %d, of all its branches together.\n" % (Growth.PRICES + ([Growth.HELP_OFF, Growth.MASTERIES] as Array[int])) + _table(["Branch", "Opens it", "Makes it cheaper"], rows)
	rows = []
	for k in 3:
		rows.append(["[b]%s[/b]" % NxContent.TALENT_NAMES[k], NxContent.TALENT_NODES[k], "+%d" % NxContent.TALENT_SP[k], "%d of 100" % NxContent.TALENT_ODDS[k]])
	t += _head("Talent") + "Drawn per monster when it spawns and seen when it is caught.\n" + _table(["Talent", "Nodes drawn from the special pool", "SP on top when the special branch opens", "How often"], rows)
	rows = []
	for id in NxContent.natures():
		var row: Array = ["[b]%s[/b]" % NxContent.tree_name(id)]
		for stat: StringName in NxContent.STATS:
			var cost := NxContent.stat_cost(id, stat)
			var text := ("%d, then %d more each time" % [cost[0], cost[1]]) if cost[2] == 1 else ("%d, and %d more after every %d" % cost)
			row.append("[b]%s[/b]" % text if NxContent.tree(id).strengths.has(stat) else text)
		rows.append(row)
	t += _head("Training the stats") + "Every monster starts with %s, and trains each stat as often as its SP allow, from the first stage on: a training gives 1. A stat can be trained up to: %s. In SP, the strengths of a stat branch in bold; a Gifted monster has a first step in its first strength for nothing, a Blessed one in every strength.\n" % [", ".join(NxContent.STATS.values().map(func(s: Dictionary) -> String: return "%d %s" % [s.start, s.word])), ", ".join(NxContent.STATS.values().map(func(s: Dictionary) -> String: return ("%s %d" % [s.word, s.most[0]]) if s.most[0] == s.most[1] else ("%s %d as a strength, else %d" % [s.word, s.most[0], s.most[1]])))] + _table(["Stat branch", "HP", "AP", "Movement", "Speed"], rows)
	return t


static func _skills() -> String:
	var where := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		where[sp.signature] = ["%s ◉" % sp.display_name]
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var tree: NxTree = NxContent._trees[id]
		for k in tree.skills.size():
			where[tree.skills[k]] = where.get(tree.skills[k], []) + ["%s (%s)" % [tree.display_name, _stage(1 + k)]]
	for n in NxContent.tree_nodes(NxContent.SPECIAL_POOL):
		if n.effect in ["learn", "gift"]:
			where[StringName(n.target)] = where.get(StringName(n.target), []) + ["Special pool"]
	var rows: Array = []
	for id in NxContent.skill_ids():
		var c := NxContent.card(id)
		var ups: Array[String] = []
		for n in NxContent.skill_nodes(id, 1, true):
			ups.append("[b]%s[/b]: %s" % [n.name, NxContent.node_text(n).trim_prefix(c.name + ": ")])
		while ups.size() < 3:
			ups.append("·")
		rows.append(["[b]%s[/b]" % c.name, _signs(c.category), BattleTerms.card_text(c, true), ups[0], ups[1], ups[2], ", ".join(where.get(id, ["—"]))])
	return "Every skill has up to three upgrades, the same for every monster that can learn it: the first opens with the skill, the next a stage later, the last two stages later.\n\n" + _table(["Skill", "Category", "Card", "Upgrade 1", "Upgrade 2", "Upgrade 3", "Who has it"], rows)


## The categories of a node with their signs, the group in capitals so that the filter finds it and not the word.
static func _signs(all: Array) -> String:
	return ", ".join(all.map(func(c: StringName) -> String:
		return "[img=20x20]%s[/img] %s" % [UiTheme.ICONS % BattleTerms.category_icon(c), _category(c)]))


static func _category(c: StringName) -> String:
	var words := BattleTerms.category_text(c)
	return words.get_slice(" · ", 0).to_upper() + " · " + words.get_slice(" · ", 1)


## Every category as the filter takes it.
static func _parts() -> Array:
	var out := []
	for group: StringName in BattleTerms.CATEGORIES:
		for part: StringName in BattleTerms.CATEGORIES[group].parts:
			out.append(_category(StringName("%s/%s" % [group, part])))
	return out


## Every node there is by its category, and how the Kins, the Elements and the own skills spread over them.
static func _categories() -> String:
	var t := "Every skill and every node has a category: what it adds. “A push costs 1 AP less” adds AP and is Tempo. A second one stands beside it where a node does two things. The nodes of the monsters come first, those of the tamer stand by themselves at the end.\n"
	var groups := BattleTerms.CATEGORIES.keys()
	var heads: Array = ["Main category"] + groups.map(func(g: StringName) -> String: return BattleTerms.CATEGORIES[g].name)
	var rows: Array = []
	for id in NxContent.kin_ids() + NxContent.element_ids():
		rows.append(["[b]%s[/b]" % NxContent.tree_name(id)] + _spread(NxContent.tree_nodes(id).map(NxCategory.of)))
	t += _head("Nodes of the Kins and the Elements") + _table(heads, rows)
	rows = []
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var its := NxContent.species_ids().filter(func(s: StringName) -> bool: return NxContent.species(s).trees.has(id))
		rows.append(["[b]%s[/b]" % NxContent.tree_name(id)] + _spread(its.map(func(s: StringName) -> Array: return NxContent.skill(NxContent.species(s).signature).category)))
	t += _head("Own skills of their monsters") + _table(heads, rows)
	var by := {}
	var tamer: Array = []
	for row in NxCategory.everything():
		if row[2]:
			tamer.append(row)
			continue
		by.get_or_add(NxCategory.of(row[0])[0], []).append(row)
	for group: StringName in groups:
		for part: StringName in BattleTerms.CATEGORIES[group].parts:
			var c := StringName("%s/%s" % [group, part])
			var its: Array = by.get(c, [])
			its.sort_custom(func(a: Array, b: Array) -> bool: return [a[0].effect, a[0].name] < [b[0].effect, b[0].name])
			t += _head("%s  ·  %d nodes" % [_category(c), its.size()]) + _table(["Node", "Who has it", "What it does", "Also"], its.map(func(row: Array) -> Array:
				return ["[b]%s[/b]" % row[0].name, row[1], NxCategory.text(row), _signs(NxCategory.of(row[0]).slice(1))]))
	var all := BattleTerms.CATEGORIES.keys()
	tamer.sort_custom(func(a: Array, b: Array) -> bool:
		return [all.find(NxCategory.group(NxCategory.of(a[0])[0])), a[0].name] < [all.find(NxCategory.group(NxCategory.of(b[0])[0])), b[0].name])
	t += _head("Tamer  ·  %d nodes" % tamer.size()) + _table(["Node", "Category", "What it does"], tamer.map(func(row: Array) -> Array:
		return ["[b]%s[/b]" % row[0].name, _signs(NxCategory.of(row[0])), NxCategory.text(row)]))
	return t


## How many of `all` (the categories of a node each) have each group as their main one.
static func _spread(all: Array) -> Array:
	return BattleTerms.CATEGORIES.keys().map(func(g: StringName) -> String:
		var many := all.filter(func(its: Array) -> bool: return NxCategory.group(its[0]) == g).size()
		return str(many) if many > 0 else "·")


## Every shape on its ladder, with the skills that have it and those that reach it by an upgrade.
static func _shapes() -> String:
	var has := {}
	var gets := {}
	for id in NxContent.skill_ids():
		var s := NxContent.skill(id)
		if not BattleTerms.SHAPES.has(s.shape) or s.kind in BattleTerms.NO_SHAPE:
			continue
		has[s.shape] = has.get(s.shape, []) + [s.display_name]
		for up: Dictionary in s.upgrades:
			if up.effect == "shape":
				gets[StringName(up.value)] = gets.get(StringName(up.value), []) + [s.display_name]
	var t := "A skill faces one of the four directions and takes the squares of its shape. The dark square is the user, looking up; the red squares are taken. [b]A shape upgrade is always one step to the right on the ladder of its shape,[/b] and every step holds the squares of the one before. There are twelve shapes in four families of three, and a fifth family of special shapes that stand on no ladder. A skill that takes the squares around its user pushes outward; who stands on a diagonal is struck and not moved.\n"
	for ladder: Array in NxContent.SHAPE_LADDERS:
		t += _head(ladder[0])
		var heads: Array = []
		var pictures: Array = []
		var base: Array = []
		var later: Array = []
		for shape: StringName in ladder[1]:
			heads.append("%s: %s" % [BattleTerms.SHAPE_TITLES[shape], BattleTerms.SHAPE_NAMES[shape]])
			pictures.append(BattleHelp.shape_picture(shape))
			base.append("[b]Has it:[/b] " + (", ".join(has.get(shape, [])) if has.has(shape) else "—"))
			later.append("[b]By an upgrade:[/b] " + (", ".join(gets.get(shape, [])) if gets.has(shape) else "—"))
		t += _table(heads, [pictures, base, later])
	return t


static func _rules() -> String:
	var rows: Array = []
	for id: StringName in BattleTerms.TRAITS:
		rows.append(["[b]%s[/b]" % BattleTerms.TRAITS[id][0], _signs(NxCategory.of({effect = "trait", target = String(id)})), BattleTerms.TRAITS[id][1]])
	var t := _head("Passives") + _table(["Passive", "Category", "What it does"], rows)
	rows = []
	for r: Array in BattleHelp.TERRAIN:
		rows.append(["[b]%s[/b]" % r[0], r[1]])
	t += _head("Terrain") + _table(["Terrain", "What it does"], rows)
	t += _head("What lies on a board") + "%d Blocks and %d Flows on 7 × 7, %d and %d on 5 × 5, each on a square drawn for it alone, anywhere. The board has no sides.\n" % [NxBattle.BLOCKS, NxBattle.FLOWS, NxBattle.SMALL_BOARD, NxBattle.SMALL_BOARD]
	t += _head("The edge falls") + "At the start of round %d and then every %d rounds the outermost ring of the board falls, with all that stands on it, Statues too: 7 × 7 becomes 5 × 5, then 3 × 3, then one square. No battle lasts longer than round %d.\n" % [NxBattle.EDGE_FIRST, NxBattle.EDGE_EVERY, NxBattle.EDGE_FIRST + 2 * NxBattle.EDGE_EVERY]
	return t


## Every rule of the battle in short points, as the battle shows it (`BattleHelp`).
static func rules() -> String:
	var t := ""
	for part: Array in BattleHelp.rules():
		t += _head(part[0])
		for line: String in part[1]:
			t += "  •  %s\n" % line
	return t


static func _tamer() -> String:
	var t := "A tamer skill is used in the turn of an own Copy and costs no AP.\n"
	var rows: Array = []
	for n in NxContent.tamer_branch(&""):
		rows.append([_stage(int(n.tier)), "[b]%s[/b]" % n.name, _signs(NxCategory.of(n)), NxContent.tamer_node_text(n)])
	t += _head("Passives of the tamer") + _table(["From", "Passive", "Category", "What it does"], rows)
	var ids := NxContent.tamer_skill_ids()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return NxContent.tamer_skill(a).tier < NxContent.tamer_skill(b).tier)
	for id in ids:
		var card := NxContent.tamer_card(id)
		t += _head("%s  ·  %s" % [card.name, "from " + _stage(NxContent.tamer_skill(id).tier)])
		t += "%s: %s\n" % [_signs(card.category), BattleTerms.tamer_card_text(card)]
		rows = []
		var names := {}
		for n in NxContent.tamer_branch(id):
			names[n.id] = n.name
		for n in NxContent.tamer_branch(id):
			rows.append([_stage(int(n.tier)), "[b]%s[/b]" % n.name, _signs(NxCategory.of(n)), NxContent.tamer_node_text(n), names.get(n.needs, "")])
		t += _table(["From", "Upgrade", "Category", "What it does", "Needs"], rows)
	return t
