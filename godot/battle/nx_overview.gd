extends Control
## The overview: everything the battle holds, read from the content files (docs/battle.md, docs/tamer.md): species
## and their branches, the Kin branches, the stat branches, the special pool, blueprints and growth, every skill,
## auras, passives and terrain, and the tamer.

const MENU_SCENE := "res://game/menu.tscn"
const TERRAIN := [
	["Plain", "nothing"],
	["Rock", "blocks steps and pushes; skills pass over it"],
	["Thorns", "1 damage to a monster that enters"],
	["Spring", "heals 1 HP at the start of the turn of the monster standing on it"],
	["Current", "carries a monster that enters 1 square its way, once per action, and again at the start of its turn"],
	["Seal Ground", "laid by the tamer: a wild monster that falls on it is caught"],
]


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
	back.pressed.connect(func(): get_tree().change_scene_to_file(MENU_SCENE))
	bar.add_child(back)
	var title := Label.new()
	title.text = "Overview"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UiTheme.ACCENT)
	bar.add_child(title)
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


## Every page as [title, text in BBCode]; the tests read them too.
static func pages() -> Array:
	return [
		["Species", _species()],
		["Kin branches", _branches(NxContent.kin_ids(), "A species has the branch of its Kin: a passive, the skills of the Kin's family, a slot and a few stats.")],
		["Stat branches", _branches(NxContent.natures(), "A monster draws one of these when it spawns.")],
		["Special pool", _pool()],
		["Growth", _growth()],
		["Skills", _skills()],
		["Auras and board", _rules()],
		["Tamer", _tamer()],
	]


static func _head(text: String) -> String:
	return "\n[font_size=22][color=#%s][b]%s[/b][/color][/font_size]\n" % [UiTheme.ACCENT.to_html(false), text]


static func _table(heads: Array, rows: Array) -> String:
	var t := "[table=%d]" % heads.size()
	for h in heads:
		t += "[cell][color=#%s][b]%s[/b]   [/color][/cell]" % [UiTheme.ACCENT.to_html(false), h]
	for row: Array in rows:
		for c in row:
			t += "[cell]%s   [/cell]" % str(c)
	return t + "[/table]\n"


static func _stage(tier: int) -> String:
	return NxContent.TAMER_STAGES[clampi(tier, 1, 4) - 1]


## The nodes of a branch: from which stage, what kind of thing, what it does, what it hangs on.
static func _nodes(nodes: Array, sp: NxSpecies = null) -> String:
	var names := {}
	for n: Dictionary in nodes:
		names[n.id] = n.name
	var rows: Array = []
	var sorted := nodes.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tier", 1)) < int(b.get("tier", 1)))
	for n: Dictionary in sorted:
		var star := " ★" if sp != null and n.effect == "learn" and NxContent.is_signature(sp.id, StringName(n.target)) else ""
		rows.append([_stage(int(n.get("tier", 1))), NxContent.node_kind(n), "[b]%s[/b]%s" % [n.name, star], NxContent.node_text(n), names.get(n.needs, "")])
	return _table(["From", "Kind", "Node", "What it does", "Needs"], rows)


static func _species() -> String:
	var t := "Every monster has four branches: that of its species (below), that of its Kin, a stat branch and a special branch drawn from the pool. ★ marks the skill no other species learns.\n"
	var rows: Array = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var aura: Array = NxContent.AURAS[sp.aura]
		var own := NxContent.skill(sp.signature)
		rows.append(["[b]%s[/b]" % sp.display_name, ", ".join(sp.trees.map(func(k: StringName) -> String: return NxContent.tree_name(k))), sp.hp, sp.ap, sp.tempo, "%s: %s" % [aura[0], aura[1]],
			", ".join(sp.skills.map(func(s: StringName) -> String: return NxContent.skill(s).display_name)), own.display_name if own != null else ""])
	t += _table(["Species", "Kin", "HP", "AP", "Tempo", "Aura", "Starts with", "Own skill ★"], rows)
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		t += _head(sp.display_name) + _nodes(sp.nodes, sp)
	return t


static func _branches(ids: Array, intro: String) -> String:
	var t := intro + "\n"
	for id: StringName in ids:
		var who: Array[String] = []
		for s in NxContent.species_ids():
			if NxContent.species(s).trees.has(id):
				who.append(NxContent.species(s).display_name)
		t += _head(NxContent.tree_name(id) + ("  ·  " + ", ".join(who) if not who.is_empty() else "")) + _nodes(NxContent.tree_nodes(id))
	return t


static func _pool() -> String:
	var t := "The special branch of a monster: %d nodes drawn from this pool when it spawns. A node may shut out a Kin.\n\n" % NxContent.SPECIAL_COUNT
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
		for s in sp.skills:
			where[s] = where.get(s, []) + [sp.display_name]
		for n in sp.nodes:
			if n.effect == "learn":
				where[StringName(n.target)] = where.get(StringName(n.target), []) + [sp.display_name + " (node)"]
	for id in NxContent.kin_ids():
		for n in NxContent.tree_nodes(id):
			if n.effect == "learn":
				where[StringName(n.target)] = where.get(StringName(n.target), []) + [NxContent.tree_name(id)]
	for n in NxContent.tree_nodes(NxContent.SPECIAL_POOL):
		if n.effect == "learn":
			where[StringName(n.target)] = where.get(StringName(n.target), []) + ["Special pool"]
	var rows: Array = []
	for id in NxContent.skill_ids():
		var c := NxContent.card(id)
		var kind: String = {&"strike": "at once", &"surge": "announced", &"dash": "rush", &"leap": "announced rush", &"terrain": "terrain", &"marker": "marker", &"summon": "Sprite", &"swap": "swap", &"gather": "self", &"overdrive": "self"}.get(c.kind, String(c.kind))
		rows.append(["[b]%s[/b]" % c.name, kind, NxContent.card_text(c, true), ", ".join(where.get(id, ["—"]))])
	return "Every skill of a monster as its card reads before any node changes it.\n\n" + _table(["Skill", "Kind", "Card", "Who has it"], rows)


static func _rules() -> String:
	var t := _head("Auras")
	var rows: Array = []
	for id: StringName in NxContent.AURAS:
		var who: Array[String] = []
		for s in NxContent.species_ids():
			if NxContent.species(s).aura == id:
				who.append(NxContent.species(s).display_name)
		rows.append(["[b]%s[/b]" % NxContent.AURAS[id][0], NxContent.AURAS[id][1], ", ".join(who)])
	t += _table(["Aura", "What it does", "Species"], rows)
	rows = []
	for id: StringName in NxContent.TRAITS:
		rows.append(["[b]%s[/b]" % NxContent.TRAITS[id][0], NxContent.TRAITS[id][1]])
	t += _head("Passives") + _table(["Passive", "What it does"], rows)
	rows = []
	for r: Array in TERRAIN:
		rows.append(["[b]%s[/b]" % r[0], r[1]])
	t += _head("Terrain") + _table(["Terrain", "What it does"], rows)
	t += _head("Tree of Life") + "Every side has one, with %d HP and no turn. Only announced attacks hurt it; it can be pushed and pulled. When it falls, every monster of its side takes %d damage; it stands again %d rounds later.\n" % [NxBattle.TREE_HP, NxBattle.TREE_HARM, NxBattle.TREE_ROUNDS]
	return t


static func _tamer() -> String:
	var t := "A tamer skill is used in the turn of an own monster and costs no AP. The Seal is always with the tamer and does not count as a use.\n"
	var rows: Array = []
	for n in NxContent.tamer_branch(&""):
		rows.append([_stage(int(n.tier)), "[b]%s[/b]" % n.name, NxContent.tamer_node_text(n)])
	t += _head("Passives of the tamer") + _table(["From", "Passive", "What it does"], rows)
	var ids: Array[StringName] = [NxContent.SEAL]
	var rest := NxContent.tamer_skill_ids()
	rest.sort_custom(func(a: StringName, b: StringName) -> bool: return NxContent.tamer_skill(a).tier < NxContent.tamer_skill(b).tier)
	ids.append_array(rest)
	for id in ids:
		var card := NxContent.tamer_card(id)
		t += _head("%s  ·  %s" % [card.name, "always with the tamer" if id == NxContent.SEAL else "from " + _stage(NxContent.tamer_skill(id).tier)])
		t += NxContent.tamer_card_text(card) + "\n"
		rows = []
		var names := {}
		for n in NxContent.tamer_branch(id):
			names[n.id] = n.name
		for n in NxContent.tamer_branch(id):
			rows.append([_stage(int(n.tier)), "[b]%s[/b]" % n.name, NxContent.tamer_node_text(n), names.get(n.needs, "")])
		t += _table(["From", "Upgrade", "What it does", "Needs"], rows)
	return t
