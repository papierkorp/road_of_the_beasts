extends Control
## The overview: everything the battle holds, read from the content files (docs/battle/battle.md, docs/battle/tamer.md): species
## and what their trees are drawn from, the Kins, the Elements, the foreign entries, growth, every skill,
## passives and terrain, and the tamer.

## What the filter can be set to with one tap, beside typing.
const KINDS: Array[String] = ["TECHNIQUE", "UPGRADE", "PASSIVE", "MASTERY", "STAT", "STATUE NODE"]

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
		["Foreign entries", func() -> String: return _pool()],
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


## The nodes of a pool: at which knot of a tree they can stand, what kind of thing, what it does.
static func _nodes(nodes: Array) -> String:
	var knots := NxDrawnTree.KNOTS.keys()
	var names := {}
	for n: Dictionary in nodes:
		names[n.id] = n.name
	var rows: Array = nodes.map(func(n: Dictionary) -> Array:
		return [NxDrawnTree.knot_of(n), NxContent.node_kind(n), "[b]%s[/b]" % n.name, _signs(NxCategory.of(n)), NxContent.node_text(n) + (" · or %s" % names[n.either] if n.has("either") else "")])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return knots.find(a[0]) < knots.find(b[0]))
	return _table(["Knot", "Kind", "Node", "Category", "What it does"], rows.map(func(row: Array) -> Array: return [NxDrawnTree.KNOTS[row[0]]] + row.slice(1)))


## The four words for what a monster can do, with their signs.
static func _words() -> String:
	var what := {&"strike": "the attack at once of its Kin", &"surge": "the announced attack of its Element: it acts at the start of the next turn of its Copy",
		&"technique": "every other card: those of Kin and Element, and a signature skill with a card; one that is announced says so",
		&"nature": "a signature skill without a card: it always works"}
	return _table(["Word", "What it is"], what.keys().map(func(w: StringName) -> Array: return ["[b]%s[/b]" % BattleTerms.marked(w), what[w]]))


static func _species() -> String:
	var t := _words() + "A monster is a member of one Kin (its body) and one Element (its power). It normally has one Statue and one Copy. From the start it has the ▲ Strike of its Kin, which hurts Copies at once, the ◆ Surge of its Element, which is announced and hits Statues, and its signature skill, a ● Technique or a ○ Nature. A Strike takes 1 Power from an exposed Statue with no living Copy. Everything else it chooses in a tree of its own (page “Growth”); below stands what that tree can hold.\n"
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
		rows.append([picture(id, 64), "[b]%s[/b]" % sp.display_name, NxContent.tree_name(sp.kin), _element(sp), " + ".join(NxContent.innate(sp).map(func(a: StringName) -> String: return NxContent.skill(a).display_name)), sp.speed,
			BattleTerms.skill_name(NxContent.own_card(sp)), " or ".join(sp.masteries.map(func(m: Dictionary) -> String: return m.name)), " or ".join(sp.ways.map(func(w: Dictionary) -> String: return w.name))])
	t += _head("The monsters") + _table(["", "Monster", "Kin", "Element", "From the start", "Speed", "Signature skill", "Mastery (one of)", "Ways to play it"], rows)
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		t += _head("%s  ·  %s, %s" % [sp.display_name, NxContent.tree_name(sp.kin), _element(sp)])
		t += picture(id, 160) + "\n"
		t += NxContent.body_text(sp) + "\n"
		var body := NxContent.body_bonus(sp)
		if body != "":
			t += "Body bonus from Foundation · " + body + "\n"
		t += "Signature skill%s [b]%s[/b]: %s\n" % [", its Surge" if NxContent.attack(sp) == sp.signature else "", BattleTerms.skill_name(NxContent.own_card(sp)), BattleTerms.card_text(NxContent.own_card(sp), true)]
		for w: Dictionary in sp.ways:
			t += "[b]%s[/b]: %s\n" % [w.name, w.text]
		t += _nodes(NxContent.own_nodes(sp))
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
	var t := "The Kin is the body: its ▲ Strike hurts at once (2 AP, %d damage to a Copy, 1 Power to an exposed Statue), its ● Techniques move, each Kin in its own way, and deal no damage. Its pool also offers upgrades of the Strike and a passive.\n" % NxBattle.BLOW
	t += _special(NxContent.kin_ids(), "Kin")
	for id in NxContent.kin_ids():
		t += _head("%s  ·  %s" % [NxContent.tree_name(id), _members(id)]) + "[i]%s[/i]\n" % NxContent.tree(id).special
		if _needle == "" or _holds(_title):
			t += "▲ Strike [b]%s[/b]: %s\n" % [NxContent.skill(NxContent.tree(id).strike).display_name, BattleTerms.card_text(NxContent.card(NxContent.tree(id).strike), true)]
		t += _nodes(NxContent.tree_nodes(id))
	return t


## What sets each branch of `ids` apart, as one table at the head of a page.
static func _special(ids: Array, what: String) -> String:
	var rows: Array = []
	for id: StringName in ids:
		rows.append(["[b]%s[/b]" % NxContent.tree_name(id), NxContent.tree(id).special])
	return _head("What sets each %s apart" % what) + _table([what, "What is special about it"], rows)


static func _elements() -> String:
	var t := "The Element is the power. Its ◆ Surge is announced and hits any Statue; a Strike only an exposed one. Each Element has one effect of its own: its Surge brings it, and its two ● Techniques bring more of it. Its pool also offers upgrades of the Surge and a trait for its Statue.\n"
	t += _special(NxContent.element_ids(), "Element")
	for id in NxContent.element_ids():
		t += _head("%s  ·  %s" % [NxContent.tree_name(id), _members(id)]) + "[i]%s[/i]\n" % NxContent.tree(id).special
		if _needle == "" or _holds(_title):
			t += "◆ Surge [b]%s[/b]: %s\n" % [NxContent.skill(NxContent.tree(id).skills[0]).display_name, BattleTerms.card_text(NxContent.card(NxContent.tree(id).skills[0]), true)]
		t += _nodes(NxContent.tree_nodes(id))
	return t


static func _pool() -> String:
	var t := "A monster can take one foreign entry. Its talent says how many stand at each of its two skill knots, ★ (%s: none · %s: 1 · %s: 2), out of the signature skills of other monsters that have a card. They are weaker here: without upgrades and masteries, and with 1 damage at once.\n\n" % NxContent.TALENT_NAMES
	var rows: Array = []
	for n in NxContent.tree_nodes(NxContent.SPECIAL_POOL).filter(func(node: Dictionary) -> bool: return node.effect == "learn"):
		var whose := NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).signature == StringName(n.target))
		rows.append([NxContent.node_kind(n), "[b]%s[/b]" % n.name, _signs(NxCategory.of(n)), NxContent.node_text(n), ", ".join(whose.map(func(id: StringName) -> String: return NxContent.species(id).display_name))])
	return t + _table(["Kind", "Entry", "Category", "What it does", "Signature skill of"], rows)


static func _growth() -> String:
	var t := _head("The tree of a monster") + "Every monster has a tree of its own, drawn once when it spawns and seen whole from the start. It begins with its ▲ Strike, its ◆ Surge and its signature skill (the Void has Stasis in place of a Surge). Each of its %d ranks is one choice, knot by knot; everything chosen counts in battle.\n" % Growth.MAX_RANK
	var rows: Array = []
	for s in 4:
		rows.append([NxContent.STAGES[s]] + NxDrawnTree.ORDER.slice(s * NxContent.STEPS, (s + 1) * NxContent.STEPS).map(func(kind: String) -> String: return NxDrawnTree.KNOTS[kind]))
	t += _table(["Stage", "First knot", "Second knot", "Third knot"], rows)
	t += "Each knot offers two entries that never do the same, and what the talent (★) or the home (⌂) adds. An upgrade knot sets the Strike against the Surge or the signature skill; the first of Core and of Immortal also hold an upgrade (●) of a Technique, open to who has chosen that. The heavy upgrade of the Surge (1 AP more) is offered from Core on. A signature skill that is a passive turns the first passive knot into an upgrade. The Void has no Element and so fewer entries: one at a skill knot, and none for a home.\n"
	t += _head("The body") + "A body knot offers two different stats. A step is %s, %s, %s or %s. Nothing goes above %d HP, %d Movement, %d AP and %d Power, whatever gives it.\n" % (range(4).map(NxStats.step_text) + NxStats.MOST)
	rows = []
	for s in 4:
		var v := NxStats.natural(s + 1)
		rows.append([NxContent.STAGES[s], v[0], v[1], v[2], v[3]])
	t += _head("Natural growth") + "The same for all, before choices and the bonus of a body.\n" + _table(["Stage"] + NxStats.LABELS, rows)
	t += _head("At home") + "⌂ entries open with %s, one whose wishes are met; what was chosen there stays. So does a second build, another set of choices in the same tree. The Heart gives all of it to the one monster bound to it.\n" % Growth.HOME
	rows = []
	for k in 3:
		rows.append(["[b]%s[/b]" % NxContent.TALENT_NAMES[k], k + 2, "%d of 100" % NxContent.TALENT_ODDS[k]])
	t += _head("Talent") + "Drawn per monster when it spawns and seen when it is caught.\n" + _table(["Talent", "Entries at each skill knot, all but two ★", "How often"], rows)
	rows = []
	for s in 4:
		rows.append([NxContent.STAGES[s], Growth.TAMER_RISES * NxContent.TAMER_STEPS * (s + 1), Growth.TAMER_SLOTS[s], Growth.TAMER_ACTIONS[s]])
	return t + _head("Tamer") + "Every step gives a rise. A Meditation Pavilion gives one more, with good feng shui two.\n" + _table(["Through", "Rises", "Carried", "Uses"], rows)


static func _skills() -> String:
	var where := {}
	var words := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		where[sp.signature] = ["%s (signature skill)" % sp.display_name]
		if NxContent.attack(sp) == sp.signature:
			words[sp.signature] = &"surge"
			where[sp.signature] = ["%s (signature skill, its Surge, with the effect of %s)" % [sp.display_name, _element(sp)]]
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var tree: NxTree = NxContent._trees[id]
		for k in tree.skills.size():
			var attack := k == 0 and String(id).begins_with("elem_")
			if attack:
				words[tree.skills[k]] = &"surge"
			where[tree.skills[k]] = where.get(tree.skills[k], []) + ["%s (%s)" % [tree.display_name, "its Surge" if attack else ("from the start" if k == 0 and tree.apart else "learned")]]
		if tree.strike != &"":
			words[tree.strike] = &"strike"
			where[tree.strike] = ["%s (its Strike)" % tree.display_name]
	for n in NxContent.tree_nodes(NxContent.SPECIAL_POOL):
		if n.effect == "learn":
			where[StringName(n.target)] = where.get(StringName(n.target), []) + ["Foreign entries"]
	var rows: Array = []
	for id in NxContent.skill_ids():
		var c := NxContent.card(id)
		rows.append(["[b]%s[/b]" % c.name, BattleTerms.marked(words.get(id, BattleTerms.skill_word(c))), _signs(c.category), BattleTerms.card_text(c, true), ", ".join(where.get(id, ["—"]))])
	return _table(["Skill", "Word", "Category", "Card", "Who has it"], rows)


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


## Every node there is by its category, and how the Kins, the Elements and the signature skills spread over them.
static func _categories() -> String:
	var t := "Every skill and every node has a category: what it adds. “A push costs 1 AP less” adds AP and is Tempo. A second one stands beside it where a node does two things. The nodes of the monsters come first, those of the tamer stand by themselves at the end.\n"
	var groups := BattleTerms.CATEGORIES.keys()
	var heads: Array = ["Main category"] + groups.map(func(g: StringName) -> String: return BattleTerms.CATEGORIES[g].name)
	var rows: Array = []
	for id in NxContent.kin_ids() + NxContent.element_ids():
		rows.append(["[b]%s[/b]" % NxContent.tree_name(id)] + _spread(NxContent.tree_nodes(id).map(NxCategory.of)))
	t += _head("Pools of the Kins and the Elements") + _table(heads, rows)
	rows = []
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var its := NxContent.species_ids().filter(func(s: StringName) -> bool: return NxContent.species(s).trees.has(id))
		rows.append(["[b]%s[/b]" % NxContent.tree_name(id)] + _spread(its.map(func(s: StringName) -> Array: return NxContent.skill(NxContent.species(s).signature).category)))
	t += _head("Signature skills of their monsters") + _table(heads, rows)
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


## Shape → the names of the skills that reach it by an upgrade or a mastery some tree can offer.
static func _upgraded_shapes() -> Dictionary:
	var out := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var start := NxBuild.unit(sp)
		var pool := NxDrawnTree._pools(sp)
		# each upgrade alone, all together, and each mastery on top
		for taken: Array in pool.up.map(func(e: Dictionary) -> Array: return [e]) + pool.mastery.map(func(e: Dictionary) -> Array: return pool.up + [e]) + [pool.up]:
			var u := NxBuild.unit(sp, 1, taken)
			for i in start.skills.size():
				var c: Dictionary = u.skills[i]
				if c.shape != start.skills[i].shape:
					var names: Array = out.get_or_add(c.shape, [])
					if not names.has(c.name):
						names.append(c.name)
	for id in NxContent.kin_ids() + NxContent.element_ids():
		for n in NxContent.tree_nodes(id):
			if n.has("needs") and n.effect == "shape":
				out.get_or_add(StringName(n.value), []).append(NxContent.skill(StringName(n.target)).display_name)
	return out


## Every shape on its ladder, with the skills that have it and those that reach it by an upgrade.
static func _shapes() -> String:
	var has := {}
	var gets := _upgraded_shapes()
	for id in NxContent.skill_ids():
		var s := NxContent.skill(id)
		if not BattleTerms.SHAPES.has(s.shape) or s.kind in BattleTerms.NO_SHAPE:
			continue
		has[s.shape] = has.get(s.shape, []) + [s.display_name]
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
