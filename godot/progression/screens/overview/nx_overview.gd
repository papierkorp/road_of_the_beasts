extends Control
## The overview: everything the battle holds, read from the content files (docs/battle/battle.md, docs/battle/tamer.md): species
## and their branches, the Kin branches, the stat branches, the special pool, blueprints and growth, every skill,
## passives and terrain, and the tamer.

const TERRAIN := [
	["Plain", "nothing"],
	["Block", "blocks steps and pushes; skills pass over it; a push or a pull moves it 1 square; a Flow carries it; an announced attack breaks it"],
	["Flow", "carries a Copy that enters 1 square its way, once per action, and again at the start of its turn · the Copy alone: no row moves, and a square not free keeps it"],
]


## What the filter can be set to with one tap, beside typing.
const KINDS: Array[String] = ["NEW SKILL", "SKILL CHANGE", "ALL SKILLS", "PASSIVE", "MASTERY", "STAT", "STATUE", "SKILL SLOT"]

var _texts: Array[RichTextLabel] = []
var _field: LineEdit
## The text a row or the title of its section must hold to be shown; empty: everything.
static var _needle := ""
static var _title := ""
## A word in capitals, as the list gives the kinds and the marks of a skill, must stand as written.
static var _exact := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	add_child(UiTheme.paper_rect())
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
			["Stages", NxContent.TAMER_STAGES], ["Kinds of node", KINDS],
			["Skill: when", ["AT ONCE", "ANNOUNCED"]], ["Skill: what", ["DAMAGE", "PUSH", "PULL", "MOVE", "TERRAIN", "SELF", "TURN", "HOLD"]], ["Skill: where", ["NEAR", "FAR", "AROUND"]]]:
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
	for page: Array in pages():
		var scroll := ScrollContainer.new()
		scroll.name = page[0]
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		tabs.add_child(scroll)
		var text := RichTextLabel.new()
		text.bbcode_enabled = true
		text.fit_content = true
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_font_size_override("normal_font_size", 17)
		text.add_theme_font_size_override("bold_font_size", 17)
		text.text = page[1]
		scroll.add_child(text)
		_texts.append(text)


func _set_filter(word: String) -> void:
	_field.text = word
	_apply(word)


func _apply(word: String) -> void:
	var made := pages(word)
	for i in _texts.size():
		_texts[i].text = made[i][1]


## Every page as [title, text in BBCode]; the tests read them too. With a `filter`, only the rows that hold it and
## the sections whose title holds it.
static func pages(filter := "") -> Array:
	_needle = filter.strip_edges()
	_exact = _needle != "" and _needle == _needle.to_upper() and _needle != _needle.to_lower()
	if not _exact:
		_needle = _needle.to_lower()
	var made: Array = [
		["Battle rules", func() -> String: return rules()],
		["Monsters", func() -> String: return _species()],
		["Kins", func() -> String: return _kins()],
		["Elements", func() -> String: return _elements()],
		["Stat branches", func() -> String: return _branches(NxContent.natures(), "A monster draws one of these when it spawns. Stats stand here and nowhere else in the fixed branches.")],
		["Special pool", func() -> String: return _pool()],
		["Growth", func() -> String: return _growth()],
		["Skills", func() -> String: return _skills()],
		["Shapes", func() -> String: return _shapes()],
		["Passives and board", func() -> String: return _rules()],
		["Tamer", func() -> String: return _tamer()],
	]
	var out := []
	for page: Array in made:
		_title = ""
		out.append([page[0], _finish((page[1] as Callable).call())])
	_needle = ""
	return out


## Drops the sections a filter left without a row.
static func _finish(text: String) -> String:
	var parts := text.split(char(1))
	var out := parts[0] if _needle == "" or parts[0].contains("[table") else ""
	for k in range(1, parts.size()):
		var title := parts[k].get_slice(char(2), 0)
		var body := parts[k].get_slice(char(2), 1)
		if _needle == "" or body.contains("[table") or _holds(title):
			out += "\n[font_size=22][color=#%s][b]%s[/b][/color][/font_size]\n%s" % [UiTheme.ACCENT.to_html(false), title, body]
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
	return NxContent.TAMER_STAGES[clampi(tier, 1, 4) - 1]


## The nodes of a branch: from which stage, what kind of thing, what it does, what it hangs on.
static func _nodes(nodes: Array, sp: NxMonster = null) -> String:
	var names := {}
	for n: Dictionary in nodes:
		names[n.id] = n.name
	var rows: Array = []
	var sorted := nodes.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tier", 1)) < int(b.get("tier", 1)))
	for n: Dictionary in sorted:
		var star := " ★" if sp != null and n.effect == "learn" and NxContent.is_signature(sp.id, StringName(n.target)) else ""
		rows.append([_stage(int(n.get("tier", 1))), NxContent.node_kind(n), "[b]%s[/b]%s" % [n.name, star], NxContent.node_text(n) + ("" if NxBuild.price(n) == 1 else (" · costs no rise" if NxBuild.price(n) == 0 else " · costs %d rises" % NxBuild.price(n))), names.get(n.needs, "")])
	if rows.all(func(row: Array) -> bool: return row[4] == ""):      # nothing hangs on anything: no such column
		return _table(["From", "Kind", "Node", "What it does"], rows.map(func(row: Array) -> Array: return row.slice(0, 4)))
	return _table(["From", "Kind", "Node", "What it does", "Needs"], rows)


static func _species() -> String:
	var t := "A monster is a member of one Kin (its body) and one Element (its power). It has five branches: its own skill, its Kin, its Element, a stat branch and a special branch, the last two drawn when it spawns. Its own skill ★ is the only skill it starts with: an announced attack that neither pushes nor pulls. It is always with it and takes no place. At Immortal it takes one of its two own masteries: a strong skill of its own, a passive or a change to its own skill.\n"
	# the grid: Kins down, Elements across
	var grid: Array = []
	var heads: Array = [""]
	for e in NxContent.element_ids():
		heads.append(NxContent.tree_name(e))
	for k in NxContent.kin_ids():
		var row: Array = ["[b]%s[/b]" % NxContent.tree_name(k)]
		for e in NxContent.element_ids():
			var here: Array[String] = []
			for id in NxContent.species_ids():
				var sp := NxContent.species(id)
				if sp.kin == k and sp.element == e:
					here.append(sp.display_name)
			row.append(", ".join(here) if not here.is_empty() else "·")
		grid.append(row)
	t += _head("The grid") + _table(heads, grid)
	var rows: Array = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		rows.append([picture(id, 64), "[b]%s[/b]" % sp.display_name, NxContent.tree_name(sp.kin), NxContent.tree_name(sp.element), sp.hp, sp.ap, sp.tempo,
			NxContent.skill(sp.signature).display_name, " or ".join(sp.masteries.map(func(m: Dictionary) -> String: return "%s (%s)" % [m.get("name", "·"), {"learn": "skill", "trait": "passive"}.get(m.get("effect", ""), "its Statue" if m.get("effect", "") in NxContent.STATUE_EFFECTS else "its own skill changed")]))])
	t += _head("The monsters") + _table(["", "Monster", "Kin", "Element", "HP", "AP", "Tempo", "Own skill ★", "Own mastery: one of two"], rows)
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		t += _head("%s  ·  %s, %s" % [sp.display_name, NxContent.tree_name(sp.kin), NxContent.tree_name(sp.element)])
		t += picture(id, 160) + "\n"
		t += "%s ★: %s\n" % [NxContent.skill(sp.signature).display_name, NxContent.card_text(NxContent.card(sp.signature), true)]
		t += _nodes(NxContent.own_nodes(sp), sp)
	return t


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
	var t := "The Kin is the body. Its branch: the passive every member can take, its skills (from Qi Gathering, Foundation and Core) with their upgrades, one skill slot, and at Immortal its masteries, of which a monster takes one.\n"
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
	var t := "The Element is the power. Its branch: its skills (its announced attack from Qi Gathering, the others from Foundation and Core) with their upgrades, and its Statue: a trait from Foundation and two of the four paths (Stone, Host, Call, Plinth). A path is a node from Foundation and a mastery at Immortal; a Statue takes one mastery. A rise spent on the Statue is missing for the Copies, and what raises a Statue may cost 2 or 3 rises.\n"
	t += _special(NxContent.element_ids(), "Element")
	for id in NxContent.element_ids():
		t += _head("%s  ·  %s" % [NxContent.tree_name(id), _members(id)]) + "[i]%s[/i]\n" % NxContent.tree(id).special
		t += _nodes(NxContent.tree_nodes(id))
	return t


static func _branches(ids: Array, intro: String) -> String:
	var t := intro + "\n"
	for id: StringName in ids:
		t += _head(NxContent.tree_name(id)) + _nodes(NxContent.tree_nodes(id))
	return t


static func _pool() -> String:
	var t := "The special branch of a monster opens at %s. When a monster spawns it draws nodes from this pool, as many as its talent says (%s: %d · %s: %d · %s: %d), from all of it. A node may shut out a Kin or an Element. A skill of the pool brings its upgrades. It also draws masteries of the pool (2, 2 or 3 by talent) that open at Immortal, and takes one of them.\n\n" % [
		NxContent.TAMER_STAGES[NxContent.SPECIAL_STAGE - 1], NxContent.TALENT_NAMES[0], NxContent.TALENT_NODES[0], NxContent.TALENT_NAMES[1], NxContent.TALENT_NODES[1], NxContent.TALENT_NAMES[2], NxContent.TALENT_NODES[2]]
	var rows: Array = []
	var nodes := NxContent.tree_nodes(NxContent.SPECIAL_POOL)
	nodes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tier", 1)) < int(b.get("tier", 1)))
	for n in nodes:
		var shut: Array = n.get("not_for", []).map(func(k) -> String: return NxContent.tree_name(StringName(k)))
		rows.append([_stage(int(n.get("tier", 1))), NxContent.node_kind(n), "[b]%s[/b]" % n.name, NxContent.node_text(n), ", ".join(shut)])
	return t + _table(["From", "Kind", "Node", "What it does", "Not for"], rows)


static func _growth() -> String:
	var t := "A monster and the tamer grow alike: four stages with %d steps each. A step between two stages gives 1 point (a rise for a monster); a stage opens the next tier of nodes.\n" % NxContent.TAMER_STEPS
	var rows: Array = []
	for s in 4:
		var rank := s * NxContent.TAMER_STEPS + NxContent.TAMER_STEPS - 1
		rows.append(["[b]%s[/b]" % NxContent.TAMER_STAGES[s], NxBuild.rises(rank), NxBuild.SKILL_SLOTS[s], NxBuild.TAMER_PICKS[s], NxBuild.TAMER_SLOTS[s], NxBuild.TAMER_ACTIONS[s]])
	t += _head("Stages") + _table(["Stage", "Points at its last step", "Monster: skills carried", "Tamer: skills learned", "Tamer: skills carried", "Tamer: skills used per battle"], rows)
	rows = []
	for k in 3:
		rows.append(["[b]%s[/b]" % NxContent.TALENT_NAMES[k], NxContent.TALENT_NODES[k], "+%d" % NxContent.TALENT_RISES[k], "%d of 100" % NxContent.TALENT_ODDS[k]])
	t += _head("Talent") + "Drawn per monster when it spawns and seen when it is caught.\n" + _table(["Talent", "Nodes drawn from the special pool", "Rises on top when the special branch opens", "How often"], rows)
	rows = []
	for id: StringName in NxContent.BLUEPRINTS:
		var bp: Dictionary = NxContent.BLUEPRINTS[id]
		var row: Array = ["[b]%s[/b]" % bp.name]
		for g: Array in bp.growth:
			var gives: Array[String] = []
			for j in 3:
				if g[j] > 0:
					gives.append("+%d %s" % [g[j], ["HP", "AP", "Tempo"][j]])
			row.append(", ".join(gives))
		row.append(", ".join(bp.lean.map(func(k) -> String: return NxContent.tree_name(k))))
		rows.append(row)
	t += _head("Stat blueprints") + "Drawn per monster when it spawns, more often the one its Kin leans to: what each stage adds to its stats.\n" + _table(["Blueprint", "Foundation", "Core", "Immortal", "Leans to it"], rows)
	return t


static func _skills() -> String:
	var where := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		where[sp.signature] = ["%s ★" % sp.display_name]
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var tree: NxTree = NxContent._trees[id]
		for k in tree.skills.size():
			where[tree.skills[k]] = where.get(tree.skills[k], []) + ["%s (%s)" % [tree.display_name, _stage(1 + k)]]
	for n in NxContent.tree_nodes(NxContent.SPECIAL_POOL):
		if n.effect == "learn":
			where[StringName(n.target)] = where.get(StringName(n.target), []) + ["Special pool"]
	var rows: Array = []
	for id in NxContent.skill_ids():
		var c := NxContent.card(id)
		var tags := NxContent.skill_tags(c)
		var ups: Array[String] = []
		for n in NxContent.skill_nodes(id, 1, true):
			ups.append("[b]%s[/b]: %s" % [n.name, NxContent.node_text(n).trim_prefix(c.name + ": ")])
		while ups.size() < 3:
			ups.append("·")
		rows.append(["[b]%s[/b]" % c.name, tags.when, " · ".join(tags.what), tags.where, NxContent.card_text(c, true), ups[0], ups[1], ups[2], ", ".join(where.get(id, ["—"]))])
	return "Every skill has up to three upgrades, the same for every monster that can learn it: the first opens with the skill, the next a stage later, the last two stages later. When, what and where are read from the card; the filter knows them.\n\n" + _table(["Skill", "When", "What", "Where", "Card", "Upgrade 1", "Upgrade 2", "Upgrade 3", "Who has it"], rows)


## A shape as a small picture: the user below, facing up; the squares it takes in cinnabar. Made of letters in
## the colour of their ground, so it needs no sign of a font.
static func shape_picture(shape: StringName) -> String:
	var cells: Array = NxContent.SHAPES[shape]
	var ahead := 1
	var back := 0
	var side := 1
	for o: Vector2i in cells:
		ahead = maxi(ahead, o.x)
		back = maxi(back, -o.x)
		side = maxi(side, absi(o.y))
	var hit := UiTheme.CINNABAR.to_html(false)
	var own := UiTheme.INK.to_html(false)
	var empty := UiTheme.INK.lerp(UiTheme.PAPER_LIGHT, 0.86).to_html(false)
	var t := ""
	for x in range(ahead, -back - 1, -1):
		for y in range(-side, side + 1):
			var col := empty
			if x == 0 and y == 0:
				col = own
			elif cells.has(Vector2i(x, y)):
				col = hit
			t += "[bgcolor=#%s][color=#%s]MM[/color][/bgcolor] " % [col, col]
		t += "\n"
	return t


## Every shape on its ladder, with the skills that have it and those that reach it by an upgrade.
static func _shapes() -> String:
	var has := {}
	var gets := {}
	for id in NxContent.skill_ids():
		var s := NxContent.skill(id)
		if not NxContent.SHAPES.has(s.shape) or s.kind in [&"dash", &"leap", &"marker", &"jump", &"gather", &"overdrive", &"wind"]:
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
			heads.append("%s: %s" % [NxContent.SHAPE_TITLES[shape], NxContent.SHAPE_NAMES[shape]])
			pictures.append(shape_picture(shape))
			base.append("[b]Has it:[/b] " + (", ".join(has.get(shape, [])) if has.has(shape) else "—"))
			later.append("[b]By an upgrade:[/b] " + (", ".join(gets.get(shape, [])) if gets.has(shape) else "—"))
		t += _table(heads, [pictures, base, later])
	return t


static func _rules() -> String:
	var rows: Array = []
	for id: StringName in NxContent.TRAITS:
		rows.append(["[b]%s[/b]" % NxContent.TRAITS[id][0], NxContent.TRAITS[id][1]])
	var t := _head("Passives") + _table(["Passive", "What it does"], rows)
	rows = []
	for r: Array in TERRAIN:
		rows.append(["[b]%s[/b]" % r[0], r[1]])
	t += _head("Terrain") + _table(["Terrain", "What it does"], rows)
	t += _head("What lies on a board") + "%d Blocks and %d Flows on 7 × 7, %d and %d on 5 × 5, each on a square drawn for it alone, anywhere. The board has no sides.\n" % [NxBattle.BLOCKS, NxBattle.FLOWS, NxBattle.SMALL_BOARD, NxBattle.SMALL_BOARD]
	t += _head("The edge falls") + "At the start of round %d and then every %d rounds the outermost ring of the board falls, with all that stands on it, Statues too: 7 × 7 becomes 5 × 5, then 3 × 3, then one square. No battle lasts longer than round %d.\n" % [NxBattle.EDGE_FIRST, NxBattle.EDGE_EVERY, NxBattle.EDGE_FIRST + 2 * NxBattle.EDGE_EVERY]
	return t


## Every rule of the battle in short points (docs/battle/battle.md); the battle shows it as its help.
static func rules() -> String:
	var parts: Array = [
		["The aim", [
			"Every monster has a [b]Statue[/b] · lost: the last Statue of a side has fallen",
			"A Statue has no turn · it calls [b]Copies[/b] of its monster, and the Copies fight",
			"Nothing is rolled · nothing is hidden · the board shows what will happen",
		]],
		["Statue and Copies", [
			"A Statue is never moved, but by the Plinth of its own side · it has no HP: it stands the announced attacks its monster gives it (1 at first)",
			"[b]The Element[/b] of a monster gives its Statue a trait and two of four paths, each a chain that ends in a mastery: Stone (more hits) · Host (more Copies) · Call (Copies sooner) · Plinth (a Statue its own side can push and pull) · a node says its price",
			"A Copy has [b]HP[/b], [b]AP[/b] and [b]Tempo[/b], the skills its monster carries and its passives",
			"A monster says: how many Copies at one time (2 at first) · how many at the start (1) · after how many rounds the missing ones come (2)",
			"Before round 1 the Statues are set by hand, on any free Plain square · the slowest monster's first, the fastest's last",
			"A Copy comes at the start of a round, beside its Statue: north, west, south, east, the first free square · none while all four are taken",
			"When a Statue falls its Copies stay and no more come",
		]],
		["Damage", [
			"Skills alone hurt · nothing else does: no push, no ground",
			"[b]A skill at once[/b]: its damage to Copies · nothing to a Statue",
			"[b]An announced attack[/b]: its damage to Copies and [b]one hit to a Statue[/b] · it acts at the start of its Copy's next turn: one turn to answer it",
			"A skill hits everyone in its squares, the own side too",
			"A Copy at 0 HP falls · its Statue calls every Copy it misses when its rounds are over",
		]],
		["Round and turn", [
			"A round: every Copy one turn, by Tempo · a tie: side one first; inside a side the earlier monster, then the earlier Copy",
			"Start of a turn, in order: its announced attack acts → a Bolt strikes → a Flow carries it → it gets its AP",
			"In a turn, in any order: step · skill · end the turn",
			"An extra turn (Overdrive, Last Call) comes at the end of the round · nothing is announced in it",
			"Four directions, never diagonal",
		]],
		["Steps", [
			"Onto a free neighbouring square",
			"Costs 1 Tempo while any is left, then 1 AP",
			"The order of the round stays that of the Tempo at the start",
		]],
		["Skills", [
			"Cost: the AP on the card · each skill once per turn · faces one of four directions",
			"[b]Strike[/b] · at once · damage and a push or pull on everyone in its shape",
			"[b]Announced attack[/b] · start of its Copy's next turn · announcing ends the turn",
			"[b]Rush[/b] · at once · runs straight, enters every square · strikes and pushes the first in its way, then stops",
			"[b]Announced rush[/b] · a rush that strikes hard, a turn later · breaks the Blocks on its way",
			"[b]Terrain[/b] · at once · Plain squares become a Block or a Flow",
			"[b]Marker[/b] · first use marks the own square · next use returns there, once",
			"[b]Swap[/b] · changes places with the first Copy in its shape",
			"[b]Leap over[/b] · lands on the furthest free square, over Copies and Blocks",
			"[b]Turn[/b] · announced attacks in its shape now face its way, an ally's too",
			"[b]Hold[/b] · an enemy cannot step in its next turn · of three turns at most one is held",
			"[b]Self[/b] · for its own Copy: AP in its next turn, its Tempo full again, or two turns in the next round",
		]],
		["The announced attack", [
			"Its squares are marked with its damage until it acts",
			"Belongs to its Copy, not to the squares: moves with it, keeps its direction",
			"Push its Copy and the attack moves",
			"Breaks every Block in its squares, before anyone is moved",
			"Lapses when its Copy falls",
			"Nothing else hits a Statue but the falling edge",
		]],
		["Push and pull", [
			"Push: away from the user · around the user: outward · pull: toward the user",
			"[b]A push moves the whole row[/b]: what stands in the way is pushed on, and what stands behind it",
			"The edge, a Block, a Statue and a Copy held by Guard end a row · nothing hurts",
			"A pull moves no row: what stands between blocks",
			"A Block in the squares of a push or pull moves too: always 1 square",
			"Order inside a skill: damage → the fallen leave → the others move, the furthest first",
		]],
		["The board", [
			"7 × 7 · one against one: 5 × 5 · no sides",
			"A square: one terrain · at most one occupant: a Statue or a Copy",
		] + TERRAIN.map(func(r: Array) -> String: return "[b]%s[/b]: %s" % [r[0], r[1]])],
		["The edge falls", [
			"Start of round %d, then every %d rounds: the outermost ring falls with all on it, Statues too" % [NxBattle.EDGE_FIRST, NxBattle.EDGE_EVERY],
			"The ring is marked the round before",
			"7 × 7 → 5 × 5 → 3 × 3 → one square · no battle outlasts round %d" % (NxBattle.EDGE_FIRST + 2 * NxBattle.EDGE_EVERY),
		]],
		["The tamer", [
			"A tamer skill: in the turn of an own Copy · costs no AP · a few per battle",
			"Bolt: announced · strikes the Copies on its squares at the start of a turn · a Statue takes no hit",
			"Guard: a Copy takes no damage until its next turn · by its upgrade it is not pushed or pulled either · Bodyguard still lets it fall",
			"Quick Hand: in an enemy's turn, after its start, before its first action",
			"Against a wild monster: the Seal, once a battle · its Copy falls on it, or its Statue falls while its Copy stands on it: caught",
		]],
	]
	var t := ""
	for part: Array in parts:
		t += _head(part[0])
		for line: String in part[1]:
			t += "  •  %s\n" % line
	return t


static func _tamer() -> String:
	var t := "A tamer skill is used in the turn of an own Copy and costs no AP.\n"
	var rows: Array = []
	for n in NxContent.tamer_branch(&""):
		rows.append([_stage(int(n.tier)), "[b]%s[/b]" % n.name, NxContent.tamer_node_text(n)])
	t += _head("Passives of the tamer") + _table(["From", "Passive", "What it does"], rows)
	var ids := NxContent.tamer_skill_ids()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return NxContent.tamer_skill(a).tier < NxContent.tamer_skill(b).tier)
	for id in ids:
		var card := NxContent.tamer_card(id)
		t += _head("%s  ·  %s" % [card.name, "from " + _stage(NxContent.tamer_skill(id).tier)])
		t += NxContent.tamer_card_text(card) + "\n"
		rows = []
		var names := {}
		for n in NxContent.tamer_branch(id):
			names[n.id] = n.name
		for n in NxContent.tamer_branch(id):
			rows.append([_stage(int(n.tier)), "[b]%s[/b]" % n.name, NxContent.tamer_node_text(n), names.get(n.needs, "")])
		t += _table(["From", "Upgrade", "What it does", "Needs"], rows)
	return t
