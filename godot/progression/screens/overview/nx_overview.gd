extends Control
## The overview: everything the battle holds, read from the content files (docs/battle/battle.md, docs/battle/tamer.md): species
## and how they begin, the basic skills, what the pools of the Kins and the Elements put on them, growth, the own things,
## passives and terrain, and the tamer.

## What the filter can be set to with one tap, beside typing.
const KINDS: Array[String] = ["MARK", "UPGRADE", "CARD", "SKILL", "PASSIVE", "MASTERY", "STAT", "STATUE NODE"]
## A page with so many sections at most has a button for each, over it.
const JUMPS := 20

## A page is written only when it is opened: all of them at once take seconds. `_written`: the filter each was written with.
var _pages_of: Array[VBoxContainer] = []
var _written: Array = []
var _tabs: TabContainer
var _filter := ""
var _field: LineEdit
## The text a row or the title of its section must hold to be shown; empty: everything.
static var _needle := ""
static var _title := ""
## A word in capitals, as the list gives the kinds and the marks of a skill, must stand as written.
static var _exact := false
## Before the name of a sign in the filter.
const SIGN := "Sign: "
static var _tags := RegEx.create_from_string("\\[[^\\]]*\\]")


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
	var words: Array[String] = []             # what each entry of the list filters by
	for group: Array in [["Kins", NxContent.kin_ids().map(func(k: StringName) -> String: return NxContent.tree_name(k))],
			["Elements", NxContent.element_ids().map(func(k: StringName) -> String: return NxContent.tree_name(k))],
			["Monsters", NxContent.shown_ids().map(func(k: StringName) -> String: return NxContent.species(k).display_name)],
			["Stages", NxContent.STAGES], ["Kinds of node", KINDS],
			["Signs", BattleTerms.SIGNS.values().map(func(s: Array) -> String: return s[0])]]:
		menu.add_separator(group[0])
		words.append("")
		for w: String in group[1]:
			menu.add_item(w)
			words.append(SIGN + w if group[0] == "Signs" else w)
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
		var all := VBoxContainer.new()
		all.name = page[0]
		tabs.add_child(all)
		_pages_of.append(all)
		_written.append(null)
	tabs.tab_changed.connect(func(_i: int) -> void: _write.call_deferred())
	_write.call_deferred()                    # once the page knows its width


func _set_filter(word: String) -> void:
	_field.text = word
	_apply(word)


func _apply(word: String) -> void:
	_filter = word
	_write()


## Writes the open page, if it does not stand there with this filter already: a text for each section, and over them the buttons that
## lead to one.
func _write() -> void:
	var i := _tabs.current_tab
	if _written[i] == _filter:
		return
	_written[i] = _filter
	var all := _pages_of[i]
	for old in all.get_children():
		all.remove_child(old)
		old.queue_free()
	var jumps := HFlowContainer.new()
	jumps.add_theme_constant_override("h_separation", 6)
	jumps.add_theme_constant_override("v_separation", 6)
	all.add_child(jumps)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	all.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)
	var parts := _sections(_pages()[i], _filter)
	for part: Array in parts:
		var text := RichTextLabel.new()
		text.bbcode_enabled = true
		text.fit_content = true
		text.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS      # the pictures of the monsters are shown small
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_font_size_override("normal_font_size", 20)
		text.add_theme_font_size_override("bold_font_size", 20)
		text.text = part[1]
		col.add_child(text)
		if part[0] != "" and parts.size() <= JUMPS:
			var b := Button.new()
			b.text = String(part[0]).get_slice("  ·  ", 0)
			b.add_theme_font_size_override("font_size", 18)
			b.pressed.connect(func() -> void: scroll.scroll_vertical = int(text.position.y))
			jumps.add_child(b)


## Every page as [title, text in BBCode]; the tests read them too. With a `filter`, only the rows that hold it and
## the sections whose title holds it.
static func pages(filter := "") -> Array:
	return _pages().map(func(page: Array) -> Array: return [page[0], _made(page, filter)])


static func _made(page: Array, filter: String) -> String:
	return "\n".join(_sections(page, filter).map(func(part: Array) -> String: return part[1]))


## The sections of a page: [title, text in BBCode]; what stands before the first one has no title.
static func _sections(page: Array, filter: String) -> Array:
	_needle = filter.strip_edges()
	_exact = _needle != "" and _needle == _needle.to_upper() and _needle != _needle.to_lower()
	if not _exact and not _needle.begins_with(SIGN):
		_needle = _needle.to_lower()
	_title = ""
	var out := _finish((page[1] as Callable).call())
	_needle = ""
	return out


## The title of every page and what writes it.
static func _pages() -> Array:
	return [
		["Battle rules", func() -> String: return rules()],
		["Basic skills", func() -> String: return _basics()],
		["Monsters", func() -> String: return _species()],
		["Kins", func() -> String: return _kins()],
		["Elements", func() -> String: return _elements()],
		["Growth", func() -> String: return _growth()],
		["Own things", func() -> String: return _own_things()],
		["Shapes", func() -> String: return _shapes()],
		["Passives and board", func() -> String: return _rules()],
		["Tamer", func() -> String: return _tamer()],
	]


## Drops the sections a filter left without a row.
static func _finish(text: String) -> Array:
	var parts := text.split(char(1))
	var out := []
	if (_needle == "" or parts[0].contains("[table")) and parts[0].strip_edges() != "":
		out.append(["", parts[0]])
	for k in range(1, parts.size()):
		var title := parts[k].get_slice(char(2), 0)
		var body := parts[k].get_slice(char(2), 1)
		if _needle == "" or body.contains("[table") or _holds(title):
			out.append([title, "[font_size=26][color=#%s][b]%s[/b][/color][/font_size]\n%s" % [UiTheme.ACCENT.to_html(false), title, body]])
	return out if not out.is_empty() else [["", "Nothing here holds “%s”." % _needle.trim_prefix(SIGN)]]


## Whether a text holds what the filter asks for. A sign is asked for by its name and stands in its picture, where no typed word looks.
static func _holds(text: String) -> bool:
	if _needle.begins_with(SIGN):
		return text.contains("tooltip=\"%s: " % _needle.trim_prefix(SIGN))
	var plain := _tags.sub(text, "", true)
	return plain.contains(_needle) if _exact else plain.to_lower().contains(_needle)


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


## The own nodes of a monster: what kind of thing, what it does.
static func _nodes(nodes: Array) -> String:
	return _table(["Kind", "Entry", "Signs", "What it does"], nodes.map(func(n: Dictionary) -> Array:
		return [NxContent.node_kind(n), "[b]%s[/b]" % n.name, SkillSigns.text(NxCategory.of(n)), NxContent.node_text(n)]))


## The four words for what a monster can do, with their signs.
static func _words() -> String:
	var what := {&"strike": "a basic Strike: it acts at once", &"surge": "a Surge: it is announced and acts at the start of the next turn of its Copy",
		&"skill": "every other card", &"passive": "no card: it always works"}
	return _table(["Word", "What it is"], what.keys().map(func(w: StringName) -> Array: return ["[b]%s[/b]" % BattleTerms.marked(w), what[w]]))


## The five bare ones, and what each Kin and each Element makes of them.
static func _basics() -> String:
	var t := _words() + "There are five basic skills, and nobody has one bare: every card bears the [b]mark[/b] of a Kin or an Element. The same basic skill can be learned twice with two marks, and an upgrade can put the mark of the other side on a card. Each card goes once a turn, unless it says otherwise.\n"
	var rows: Array = []
	for b in NxMarks.BASIC:
		var c := NxBasics.bare(b)
		rows.append(["[b]%s[/b]" % BattleTerms.skill_name(c), CardLines.text(c)])
	t += _head("The signs") + "A card shows the sign of its basic skill first and then what it does besides, an upgrade that of the skill it is for and then what it adds. It is the same in the battle, in the learning tree and here; the sign of an announced attack is red.\n" \
			+ _table(["Sign", "What it stands for"], BattleTerms.SIGNS.keys().map(func(s: StringName) -> Array: return ["%s [b]%s[/b]" % [SkillSigns.picture(s, 24), BattleTerms.SIGNS[s][0]], BattleTerms.SIGNS[s][1]]))
	t += _head("The bare ones") + _table(["Basic skill", "Card"], rows)
	for b in NxMarks.BASIC:
		rows = []
		for id in NxContent.kin_ids() + NxContent.element_ids():
			var mark: Dictionary = NxContent.tree(id).mark
			rows.append(["[b]%s[/b]" % NxContent.tree_name(id), "[b]%s %s[/b]" % [mark.name, NxBasics.bare(b).name], _first(BattleTerms.fx_text(String(b), mark.on[String(b)]))] if mark.on.has(String(b)) else [NxContent.tree_name(id), "—", "it has none"])
		t += _head("%s with a mark" % NxBasics.bare(b).name) + _table(["Kin or Element", "Card", "What the mark does"], rows)
	return t


static func _first(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


static func _species() -> String:
	var t := "A monster is a member of one Kin and one Element. It normally has one Statue and one Copy. It begins with three things: its [b]own thing[/b], which no other monster has; its [b]first attack[/b], a Strike or a Surge with the mark of its Kin or its Element; and a [b]second basic skill[/b] by chance, with the mark of the other side. Everything else it chooses in a tree of its own (page “Growth”), out of the pools of its Kin and its Element.\n"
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
	for id in NxContent.shown_ids():
		var sp := NxContent.species(id)
		var own := NxContent.own_card(sp)
		rows.append([picture(id, 64), "[b]%s[/b]" % sp.display_name, NxContent.tree_name(sp.kin), _element(sp), sp.speed, BattleTerms.skill_name(_first_attack(sp)),
			"—" if own.is_empty() else BattleTerms.skill_name(own), "—" if sp.masteries.is_empty() else sp.masteries[0].name])
	t += _head("The monsters") + _table(["", "Monster", "Kin", "Element", "Speed", "First attack", "Own thing", "Own mastery"], rows)
	for id in NxContent.shown_ids():
		var sp := NxContent.species(id)
		t += _head("%s  ·  %s, %s" % [sp.display_name, NxContent.tree_name(sp.kin), _element(sp)])
		t += picture(id, 160) + "\n"
		t += NxContent.body_text(sp) + "\n"
		var body := NxContent.body_bonus(sp)
		if body != "":
			t += "Body bonus from Foundation · " + body + "\n"
		if NxContent.own_skill(sp) != null:
			t += "Own thing [b]%s[/b]: %s\n" % [BattleTerms.skill_name(NxContent.own_card(sp)), BattleTerms.card_text(NxContent.own_card(sp), true)]
		t += "First attack [b]%s[/b]: %s\n" % [BattleTerms.skill_name(_first_attack(sp)), BattleTerms.card_text(_first_attack(sp), true)]
		var start := NxBasics.sides(sp)
		t += "And one of: %s\n" % ", ".join(NxBasics.offered(start[1]).filter(func(b: StringName) -> bool: return b != sp.first).map(func(b: StringName) -> String: return NxBasics.card(b, start[1]).name))
		t += _nodes(NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id != NxContent.MASTERY_IDS[1]))
	return t


static func _first_attack(sp: NxMonster) -> Dictionary:
	return NxBasics.card(sp.first, NxBasics.sides(sp)[0])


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
	return "The Kin is the body: it says who stands where. " + POOL + _special(NxContent.kin_ids(), "Kin") + _pools(NxContent.kin_ids())


const POOL := "What it holds goes onto the basic skills: the [b]mark[/b] that its cards bear when they are learned and that an upgrade puts on a card of the other side; the [b]second step[/b] (II) for cards that bore the mark when learned; and other [b]upgrades[/b], for a card of either side. Besides it has passives, two masteries, and some a card of their own. The Speed is that of the monster, and only an upgrade brings it: a card learned with its mark does not.\n"


## Every pool of `ids` whole, in one table: its mark on each basic skill, the second step, the other upgrades, its card, its passives and its
## masteries.
static func _pools(ids: Array) -> String:
	var t := ""
	for id: StringName in ids:
		var p := NxContent.tree(id)
		t += _head("%s  ·  %s" % [p.display_name, p.mark.name]) + "[i]%s[/i]\nMonsters: %s\n" % [p.special, _members(id)]
		var on := func(up: Dictionary, b: StringName) -> String: return _first(BattleTerms.fx_text(String(b), up.on[String(b)], p.mark.on.get(String(b), {}) if up.name == p.second.name else {}))
		var rows: Array = []
		for up in NxBasics.upgrades_of(id):
			for same: Array in _alike(up, on):
				var adds := BattleTerms.joined([], NxBasics.categories(up.on[String(same[1][0])]))
				rows.append(["MARK" if up.name == p.mark.name else "UPGRADE", "[b]%s[/b]" % up.name, BattleTerms.speed_text(NxBasics.speed(up)).trim_suffix(" Speed"),
						"  ".join(same[1].map(func(b: StringName) -> String: return SkillSigns.text(NxBasics.bare(b).category) + NxBasics.bare(b).name)), SkillSigns.text(adds), same[0]])
		for sk in p.cards:
			rows.append(["CARD", "[b]%s[/b]" % NxContent.skill(sk).display_name, "", "", SkillSigns.text(NxContent.skill(sk).category), BattleTerms.card_text(NxContent.card(sk), true)])
		for word in p.passives:
			rows.append(["PASSIVE", "[b]%s[/b]" % BattleTerms.TRAITS[word][0], "", "", SkillSigns.text(NxCategory.of(NxContent.trait_node(word))), _first(BattleTerms.TRAITS[word][1])])
		for m in p.masteries:
			rows.append(["MASTERY", "[b]%s[/b]" % m.name, "", "", SkillSigns.text(NxCategory.of(NxBasics.mastery_node(id, m))), _first(m.text)])
		t += _table(["Kind", "Entry", "Speed", "For", "Adds", "What it does"], rows)
	return t


## The basic skills an upgrade is for, those together where it does the same: [what, basic skills].
static func _alike(up: Dictionary, on: Callable) -> Array:
	var out := {}
	for b in NxMarks.BASIC:
		if up.on.has(String(b)):
			out.get_or_add(on.call(up, b), []).append(b)
	return out.keys().map(func(what: String) -> Array: return [what, out[what]])


## What sets each branch of `ids` apart, as one table at the head of a page.
static func _special(ids: Array, what: String) -> String:
	var rows: Array = []
	for id: StringName in ids:
		rows.append(["[b]%s[/b]" % NxContent.tree_name(id), NxContent.tree(id).special])
	return _head("What sets each %s apart" % what) + _table([what, "What is special about it"], rows)


static func _elements() -> String:
	return "The Element is the power: it says what the effect is. " + POOL + _special(NxContent.element_ids(), "Element") + _pools(NxContent.element_ids())


static func _growth() -> String:
	var t := _head("The tree of a monster") + "Every monster has a tree of its own, drawn once when it spawns and seen whole from the start. Each of its %d ranks is one choice, knot by knot; everything chosen counts in battle. It comes to seven cards at most, and one more by a mastery that teaches one.\n" % Growth.MAX_RANK
	var rows: Array = []
	for s in 4:
		rows.append([NxContent.STAGES[s]] + NxDrawnTree.ORDER.slice(s * NxContent.STEPS, (s + 1) * NxContent.STEPS).map(func(kind: String) -> String: return NxDrawnTree.KNOTS[kind]))
	t += _table(["Stage", "First knot", "Second knot", "Third knot"], rows)
	t += _table(["Knot", "What stands there"], [
		["[b]Skill[/b]", "two entries, more by talent (★): basic skills with the mark of its Kin or its Element, their other cards, their passives. Never the same basic skill twice, never two passives; of the passives at most %d are taken" % Growth.PASSIVES],
		["[b]Body[/b]", "two entries that favour different stats"],
		["[b]Upgrade[/b]", "two for the cards it begins with, open to all; and of one earlier skill knot one for each entry (●), open to who has chosen that entry. Five at most: where the knot is full, an entry of the talent goes without and says so"],
		["[b]Mastery[/b]", "its own one and one of its Kin or its Element, more by talent"]])
	t += "The upgrades of a card: the second step of its mark, the mark of the other side, and the other upgrades of both. None does what the card has already. Those that are heavy (1 AP more) come from Core on. The Void has no Element and so fewer entries, and none for a home.\n"
	t += _head("The body") + "A body knot offers two entries that favour different stats, mostly trades. Nothing goes above %d HP, %d Movement, %d AP and %d Power, whatever gives it, and no entry leaves less than %d HP, %d Movement, %d AP or %d Power. A choice before can shut one of the two (×), never both: what would not give or take all it says cannot be taken. The numbers are drafts.\n" % (NxStats.MOST + NxStats.FLOOR)
	rows = []
	for kind: String in NxStats.KIND_TEXT:
		rows.append(["[b]%s[/b]" % NxStats.KIND_TEXT[kind], "\n".join(NxStats.BODY.filter(func(e: Dictionary) -> bool: return e.kind == kind).map(func(e: Dictionary) -> String:
			var two := NxStats.body_texts(e)
			return "[color=#%s]%s[/color]" % [UiTheme.GOOD.to_html(false), two[0]] + ("" if two[1] == "" else "  [color=#%s]%s[/color]" % [UiTheme.WARN.to_html(false), two[1]])))])
	t += _table(["How it gives", "Entries"], rows) + "A limit stands in about %d of 100 trees, at the last body knot, once at most.\n" % NxStats.LIMIT_TREES
	rows = []
	for s in 4:
		var v := NxStats.natural(s + 1)
		rows.append([NxContent.STAGES[s], v[0], v[1], v[2], v[3]])
	t += _head("Natural growth") + "The same for all, before choices and the bonus of a body. The start of 2 HP and 2 Power is a trial.\n" + _table(["Stage"] + NxStats.LABELS, rows)
	t += _head("Speed") + "Every species has its own Speed, and the upgrades of its cards change it, each by −3 to +3 and many not at all. It is no choice of its own: what makes an attack heavy slows, what sets somebody in motion quickens.\n" \
			+ _table(["An upgrade that gives", "Speed"], [["a heavy attack: dearer, stronger, more Power", "−3"], ["1 damage more", "−2"], ["a larger shape", "−1"], ["a push, a pull, a step or a run, or 1 square more of it", "+1"],
			["a cheaper card, or something for the next turn: AP, Speed, a larger attack", "+2"], ["a leap: over Blocks, to its Statue, beside an own Copy", "+3"], ["everything else, and the marks that widen or lengthen", "0"]])
	t += _head("At home") + "⌂ entries open with %s, one whose wishes are met, and so does a second build, another set of choices in the same tree. The Heart gives both to the one monster bound to it. A monster that holds a ⌂ entry and has neither any more loses all its choices and chooses anew.\n" % Growth.HOME
	rows = []
	for k in 3:
		rows.append(["[b]%s[/b]" % NxContent.TALENT_NAMES[k], k + 2, "%d of 100" % NxContent.TALENT_ODDS[k]])
	t += _head("Talent") + "Drawn per monster when it spawns and seen when it is caught.\n" + _table(["Talent", "Entries at a skill knot and the mastery, as far as its pools go", "How often"], rows)
	rows = []
	for s in 4:
		rows.append([NxContent.STAGES[s], Growth.TAMER_RISES * NxContent.TAMER_STEPS * (s + 1), Growth.TAMER_SLOTS[s], Growth.TAMER_ACTIONS[s]])
	return t + _head("Tamer") + "Every step gives a rise. A Meditation Pavilion gives one more, with good feng shui two.\n" + _table(["Through", "Rises", "Carried", "Uses"], rows)


## What one monster alone has, and the cards of the pools that are no basic skill.
static func _own_things() -> String:
	var rows: Array = []
	for id in NxContent.shown_ids():
		var sp := NxContent.species(id)
		var c := NxContent.own_card(sp)
		if c.is_empty():
			continue
		rows.append(["[b]%s[/b]" % c.name, BattleTerms.marked(BattleTerms.skill_word(c)), sp.display_name, SkillSigns.text(c.category), BattleTerms.card_text(c, true)])
	var t := "What a monster begins with and no other has, where it has such a thing: a card or a passive. Its upgrades and its mastery stand with the monster.\n" + _head("The own things") + _table(["Name", "Word", "Whose", "Signs", "What it does"], rows)
	rows = []
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var p := NxContent.tree(id)
		for sk: StringName in p.cards + p.masteries.filter(func(m: Dictionary) -> bool: return m.get("effect", "") == "learn").map(func(m: Dictionary) -> StringName: return StringName(m.value)):
			var c := NxContent.card(sk)
			rows.append(["[b]%s[/b]" % c.name, "%s%s" % [p.display_name, "" if sk in p.cards else ", by a mastery"], SkillSigns.text(c.category), BattleTerms.card_text(c, true)])
	return t + _head("Cards of a Kin or an Element") + _table(["Name", "Whose", "Signs", "What it does"], rows)


## Shape → the names of the cards that reach it by upgrades or a mastery: the basic skills in the directions of the pools, and own things.
static func _upgraded_shapes() -> Dictionary:
	var out := {}
	for b in NxMarks.BASIC:
		for way: StringName in BattleTerms.GROWS:
			var some := (NxContent.kin_ids() + NxContent.element_ids()).any(func(id: StringName) -> bool: return NxBasics.upgrades_of(id).any(func(up: Dictionary) -> bool: return up.on.get(String(b), {}).get("shape", "") == String(way)))
			var at := NxContent.skill(b).shape
			while some and BattleTerms.GROWS[way].has(at):
				at = BattleTerms.GROWS[way][at]
				out.get_or_add(at, []).append(NxContent.skill(b).display_name)
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var own := NxContent.own_card(sp)
		if own.get("kind", &"passive") == &"passive":
			continue
		var nodes := NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id != NxContent.MASTERY_IDS[1]).map(NxDrawnTree._entry.bind("own", sp.signature))
		for taken: Array in nodes.map(func(e: Dictionary) -> Array: return [e]) + [nodes]:
			var c: Dictionary = NxBuild.unit(sp, 1, taken).skills[0]
			if c.shape != own.shape and not out.get_or_add(c.shape, []).has(c.name):
				out[c.shape].append(c.name)
	return out


## Every shape on its ladder, with the skills that have it and those that reach it by an upgrade.
static func _shapes() -> String:
	var has := {}
	var gets := _upgraded_shapes()
	for id: StringName in NxMarks.BASIC + _in_use():
		var s := NxContent.skill(id)
		if not BattleTerms.SHAPES.has(s.shape) or s.kind in BattleTerms.NO_SHAPE:
			continue
		has[s.shape] = has.get(s.shape, []) + [s.display_name]
	var t := "A skill faces one of the four directions and takes the squares of its shape. The dark square is the user, looking up; the red squares are taken. Every step to the right holds the squares of the one before. A basic skill grows [b]long[/b] (Ahead; a Pull from Far), [b]wide[/b] (from the square ahead to Broad; a Pull along the Fence) or [b]around[/b] (from the square ahead to Around; a Pull to the Halo), and keeps the direction it took first. A skill that takes the squares around its user pushes outward; who stands on a diagonal is struck and not moved.\n"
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


## The own things and the cards of the pools.
static func _in_use() -> Array[StringName]:
	var out: Array[StringName] = []
	for id in NxContent.shown_ids():
		if NxContent.species(id).signature != &"":
			out.append(NxContent.species(id).signature)
	for id in NxContent.kin_ids() + NxContent.element_ids():
		out.append_array(NxContent.tree(id).cards)
		out.append_array(NxContent.tree(id).masteries.filter(func(m: Dictionary) -> bool: return m.get("effect", "") == "learn").map(func(m: Dictionary) -> StringName: return StringName(m.value)))
	return out


## Every passive a monster can have.
static func _passives() -> Array:
	var out := {}
	for id in NxDrawnTree.FOR_ALL:
		out[id] = true
	for id in NxContent.kin_ids() + NxContent.element_ids():
		for n in NxBasics.nodes(id):
			if n.effect == "trait":
				out[StringName(n.target)] = true
		for m in NxContent.tree(id).masteries:
			if m.get("effect", "") == "trait":
				out[StringName(m.value)] = true
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		out[StringName(NxContent.own_card(sp).get("gives", {}).get("trait", ""))] = true
		for n in NxContent.own_nodes(sp):
			for part: Dictionary in [n] + n.get("more", []):
				if part.effect == "trait":
					out[StringName(part.target)] = true
	return BattleTerms.TRAITS.keys().filter(func(id: StringName) -> bool: return out.has(id))


static func _rules() -> String:
	var rows: Array = []
	for id: StringName in _passives():
		rows.append(["[b]%s[/b]" % BattleTerms.TRAITS[id][0], SkillSigns.text(NxCategory.of({effect = "trait", target = String(id)})), BattleTerms.TRAITS[id][1]])
	var t := _head("Passives") + _table(["Passive", "Signs", "What it does"], rows)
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
		rows.append([_stage(int(n.tier)), "[b]%s[/b]" % n.name, SkillSigns.text(NxCategory.of(n)), NxContent.tamer_node_text(n)])
	t += _head("Passives of the tamer") + _table(["From", "Passive", "Signs", "What it does"], rows)
	var ids := NxContent.tamer_skill_ids()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return NxContent.tamer_skill(a).tier < NxContent.tamer_skill(b).tier)
	for id in ids:
		var card := NxContent.tamer_card(id)
		t += _head("%s  ·  %s" % [card.name, "from " + _stage(NxContent.tamer_skill(id).tier)])
		t += "%s %s\n" % [SkillSigns.text(card.category), BattleTerms.tamer_card_text(card)]
		rows = []
		var names := {}
		for n in NxContent.tamer_branch(id):
			names[n.id] = n.name
		for n in NxContent.tamer_branch(id):
			rows.append([_stage(maxi(int(n.tier), NxContent.tamer_skill(id).tier)), "[b]%s[/b]" % n.name, SkillSigns.text(NxCategory.of(n)), NxContent.tamer_node_text(n), names.get(n.needs, "")])
		t += _table(["From", "Upgrade", "Signs", "What it does", "Needs"], rows)
	return t
