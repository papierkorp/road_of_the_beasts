class_name BattleHelp
extends RefCounted
## The rules of the battle in short points (docs/battle/battle.md) and the small picture of a shape: the help of the
## battle, and pages of the overview.

const TERRAIN := [
	["Plain", "open ground"],
	["Block", "an obstacle over Plain or Flow. It blocks steps and pushes. Skills reach past it. Moving it reveals the ground underneath. Flows carry a Block that is moved onto them as they carry a Copy."],
	["Flow", "carries an entering Copy along its arrow, and on from Flow to Flow until they end or something is in the way. Each Flow carries it once per action, and again at turn start, before attacks. Who cannot be carried stays where it is. It vanishes where a Statue comes to stand."],
]

## The title of the section of the signs on the board; the battle shows them drawn (`signs_grid`), the overview in words.
const SIGNS_TITLE := "Signs on the board"


## Every sign the board and its figures can show: [the name of its drawing in `NxBoard2D.draw_sample`, what it means in a line]; the
## signs of states, of who fells and of announcing come from the tables the board draws them from.
static func board_signs() -> Array:
	var out: Array = [
		[&"copy_own", "[b]Your Copy[/b] · a round disc in the blue of side one; its HP as a bar, its number at the head"],
		[&"copy_enemy", "[b]An enemy Copy[/b] · its disc has points all round, in the amber of side two"],
		[&"statue_own", "[b]A Statue[/b] · its monster in grey stone on a square plinth, its name above it while no Copy stands on it · each light diamond on the front: 1 Power"],
		[&"statue_enemy", "[b]An enemy Statue[/b] · points along the edge of its slab"],
		[&"exposed", "[b]! Exposed[/b] · red diamonds: no living Copy protects this Statue; a Strike can take Power directly"],
		[&"turn", "[b]Whose turn[/b] · gold corners round its square and gold round its HP; its figure glows"],
		[&"waits", "[b]⚡ in the tag[/b] · its announced attack acts at the start of its next turn · ⚡2: in 2 turns of it"],
	]
	for s: StringName in SkillSigns.STATES:
		out.append([StringName("state_%s" % s), "[b]%s[/b] · at the left edge of its square: %s%s" % [SkillSigns.STATES[s][0], SkillSigns.STATES[s][1], " (red)" if s == &"held" else ""]])
	out += [
		[&"thorns", "[b]A ring of points in ink[/b] · Thorns: %s" % SkillSigns.STATES[&"thorns"][1]],
		[&"barbs", "[b]A ring of points in red[/b] · Barbs on its waiting attack: %s" % BattleTerms.MARKS["barbs"]],
	]
	var fells := {BattleTerms.felled_sign({"damage": 1}): "who fells it takes damage", BattleTerms.felled_sign({"home": true}): "who fells it is moved: back to its Statue, or onto the square of the fallen"}
	for sign: StringName in fells:
		out.append([StringName("felled_%s" % sign), "[b]A red seal with the %s sign over its HP[/b] · %s, once the skill has ended; its card says what" % [BattleTerms.SIGNS[sign][0], fells[sign]]])
	out += [
		[&"outcome", "[b]Red words above a figure[/b] · while aiming: its HP or Power before → after · ✕: it falls or vanishes"],
		[&"hit", "[b]Numbers that rise[/b] · damage (red) and healing (green) as they happen"],
		[&"heavy", "[b]Hatched squares[/b] · an announced attack of that side's colour hits here: the number is its damage, » a push, « a pull"],
		[&"light", "[b]A broken frame[/b] · a light mark: %d damage to Copies only" % NxBattle.LIGHT_DAMAGE],
		[&"bolt", "[b]1⚡ on hatched squares[/b] · a tamer's Bolt hits here at the start of the linked Copy's next turn"],
		[&"dimmed", "[b]Faint hatching[/b] · another attack, dimmed while one is pointed at"],
		[&"focus", "[b]Gold frames on squares[/b] · the attack under the pointer"],
		[&"source", "[b]A gold frame round a Copy[/b] · the Copy that announced it"],
		[&"aim_cells", "[b]Gold squares[/b] · while aiming: what the skill takes"],
		[&"aim_light", "[b]Pale gold squares[/b] · while aiming: what it takes with a light mark"],
		[&"aim_dirs", "[b]Ochre squares[/b] · while aiming: what it would take facing another way"],
	]
	var words := {}
	for word: String in NxBoard2D.ANNOUNCE_SIGNS:
		words[NxBoard2D.ANNOUNCE_SIGNS[word]] = words.get(NxBoard2D.ANNOUNCE_SIGNS[word], []) + [word]
	var says := {"push": "pushes", "pull": "pulls", "hold": "holds", "slow": "slows", "turn": "turns the waiting attack of"}
	for sign: StringName in words:
		out.append([StringName("announce_%s" % words[sign][0]), "[b]A red %s sign in a corner[/b] · while aiming a Surge: as it is announced it %s the enemy Copies there" % [BattleTerms.SIGNS[sign][0], " or ".join(words[sign].map(func(w: String) -> String: return says[w]))]])
	out += [
		[&"step", "[b]An ochre dot[/b] · a square you can step onto, or where a Move can end; the words say what a step costs (M: Movement)"],
		[&"moved", "[b]A ring of ink on the ground[/b] · while aiming: where the skill moves a figure"],
		[&"start", "[b]An ochre frame, “starts here”[/b] · where the aimed skill goes out from; its arrows: where it can go"],
		[&"drift", "[b]An ochre arrow[/b] · where Flows carry who comes onto this square"],
		[&"tie", "[b]A dotted line[/b] · a Statue and its Copies, for the monster under the pointer"],
		[&"seal", "[b]A red stamp[/b] · the Seal lies here"],
		[&"edge", "[b]Dark, cracked squares[/b] · this ring falls at the start of the next round"],
		[&"block", "[b]Block[/b] · an obstacle on a stone disc"],
		[&"flow", "[b]Flow[/b] · carries along its arrow"],
	]
	return out


## The signs of the board as the board draws them, each beside its line; `size`: a square in pixels.
static func signs_grid(size := 92) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 8)
	for sign: Array in board_signs():
		var square := Control.new()
		square.custom_minimum_size = Vector2.ONE * size
		square.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		square.draw.connect(func() -> void: NxBoard2D.draw_sample(square, sign[0], Rect2(Vector2.ZERO, square.size)))
		grid.add_child(square)
		var line := RichTextLabel.new()
		line.bbcode_enabled = true
		line.fit_content = true
		line.scroll_active = false
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_theme_font_size_override("normal_font_size", 20)
		line.add_theme_font_size_override("bold_font_size", 20)
		line.text = sign[1]
		grid.add_child(line)
	return grid


static func rules() -> Array:
	return [
		["Your first battle", [
			"Destroy the enemy's last [b]Statue[/b] to win. Your Statues call [b]Copies[/b] to fight for them.",
			"Step with Movement, then AP. Spend AP on cards, each once a turn unless it says otherwise. End your turn when ready.",
			"[b]◆ Surge[/b] · an announced attack: mark squares and end your turn. Hit Copies and Statues there at the start of your next turn. Announcing it ends your turn.",
			"Step out of danger, push an enemy into the marks or push the attacker to move its attack. Allies can be hit too.",
			"[b]▲ Strike[/b] · hit Copies immediately. Each fallen Copy normally costs its Statue %d Power." % NxBattle.FALL_POWER,
			"[b]! Exposed[/b] · no living Copy protects this Statue. A Strike can now take %d Power directly. At zero Power the Statue falls." % NxBattle.EXPOSED_POWER,
			"[b]● Skill[/b] · every other card. [b]○ Passive[/b] · no card: it always works.",
		]],
		["Statues and Copies", [
			"Most monsters start with 1 Power: their Statue falls with their first Copy. Some species start with 2 Power and 1 HP; growing can give more. Statues take no turns.",
			"Before round 1 place Statues on free Plain, slowest first. Nothing moves a Statue; only masteries do, one square per action and for the own side alone: Moving Mountain, Drifting Anchor.",
			"A Copy at 0 HP falls. Normally a fall in round 3 means a return at the start of round 5. Check the Statue for the next attempt.",
			"All missing Copies try to return together. A Copy comes on its Statue. If a Copy stands there, try beside it: north, west, south, east in order. If blocked, retry each round.",
			"[b]A Copy may stand on a Statue[/b], its own or the enemy's. An attack on that square hits both; a Strike takes Power only from an exposed Statue. A push moves the Copy alone.",
			"No Block or Flow lies under a Statue. A rush passes over a Statue it cannot strike.",
			"A fallen Statue takes its Copies and their attacks with it. Losing both sides' last Statues together is a draw.",
		]],
		["Round and turn", [
			"Round start: the edge falls if due, then missing Copies due back arrive.",
			"Each Copy acts once, highest Speed first. Ties: side one, then team order, then earlier Copy. Last Call adds a turn at the end without announcements.",
			"Turn start: Flow → announced attack → linked Bolt → AP and Movement.",
			"Most start with 2 HP, 2 AP and 1 Movement before growth. Step onto a free neighbour in four directions. Spend 1 Movement per step, then 1 AP per step.",
			"Unused AP and Movement expire at turn end. Movement gained outside your turn counts next turn.",
		]],
		["Damage and protection", [
			"▲ Strike: the basic attack at once. ◆ Surge: the basic attack that is announced. ● Skill: every other card; one that is announced says so.",
			"Only ▲ can take Power directly at once.",
			"A Copy protects against a simultaneous hit even if it falls. A rush that continues past it checks protection again when it reaches the Statue.",
			"Split pays for the original Copy when it splits. Losing the resulting Copies costs no further Power.",
			"An announced attack takes the Power on its card. A light mark deals 1 damage to Copies only. Pushes and ground alone deal no damage.",
			"What the signs on the board and at the figures mean: [b]" + SIGNS_TITLE + "[/b], the last section.",
			"Aiming shows HP and Power before → after. Announced attacks assume nobody intervenes.",
		]],
		["Skills", [
			"Basic skills: Strike, Surge, Push, Pull and Move for everybody; Swap, Place and Strengthen for some. Only [b]marks[/b] change one: each says by its name what it does, %d at most on a card." % NxMarks.MAX_MARKS,
			"Marks · of a Kin, of an Element, of everybody, and of some monsters alone: the colour of the name tells which. Hover over a monster to read them.",
			"Cost: the AP on the card · each card once a turn, unless it says otherwise · faces one of four directions",
			"[b]At once[/b] · damage, a push or a pull on everyone in its shape",
			"[b]Announced[/b] · acts at the start of its Copy's next turn · announcing ends the turn",
			"[b]Rush[/b] · at once · runs straight through everyone in its way and strikes them, then stands on the last free square",
			"[b]Terrain[/b] · at once · Plain squares become a Block or a Flow",
			"[b]Price[/b] · some marks cost more than AP: the own Copy once the skill has acted (its Statue needs more than %d Power), 1 HP, never the last, or 1 AP of the next turn" % NxBattle.FALL_POWER,
			"[b]Who fells it[/b] · a figure with a red seal over its HP does something to the Copy that fells it, once the skill has ended: its card says what",
			"[b]Turn[/b] · announced attacks in its shape now face its way, an ally's too",
			"[b]Reading a card[/b] · first the facts: AP, when, dmg, Power, push, squares · under them what it does besides · without “announced” it acts at once · held: cannot step in its next turn · “−2 Speed”: what the marks on this card change on the Speed of its monster · the full sentences: the pointer on its button, or the overview",
			"[b]Hold[/b] · an enemy cannot step in its next turn · of three turns at most one is held",
			"[b]Self[/b] · for its own Copy: AP, Movement, Speed, cover, an immovable stance or something for its next Surge",
			"[b]Once a battle[/b] · counted for all Copies of a monster together",
			"Speed changed by a skill counts in the next round alone, up or down by at most 20 · every species has its own Speed, and marks change it · hastened, an announced attack may act before the other side has another turn",
			"AP stolen or paid are missing next turn, 1 at most; Movement too.",
		]],
		["The announced attack", [
			"Its squares are marked with its damage until it acts",
			"⚡2 at a figure: its attack acts in 2 turns of it. Until then it may step and use other cards, but announce no second attack",
			"A mark may make a Surge wait a turn longer: it acts at the start of the turn after the next one; in the turn between its Copy announces nothing",
			"A light mark has a broken frame. Delay postpones an enemy attack one turn. Break off cancels it. Take over makes it yours and ends your turn.",
			"A Flow under its Copy carries it first: the marks show where the attack will act",
			"Belongs to its Copy, not to the squares: moves with it, keeps its direction",
			"Push its Copy and the attack moves",
			"Before movement, clears uncovered Flows and breaks Blocks in its main area. Light marks do neither.",
			"Lapses when its Copy falls",
		]],
		["Push and pull", [
			"Push: away from the user · around the user: outward · pull: toward the user",
			"[b]A push moves the whole row[/b]: what stands in the way is pushed on, and what stands behind it",
			"If the edge, a Block or an immovable figure stops the row, nobody advances that step. Some skills and upgraded Guard can hold a Copy.",
			"A pull moves no row: what stands between blocks",
			"A Block in the squares of a push or pull moves too: 1 square if free. Around the user, diagonal targets are hit but stay put.",
			"Order inside a skill: damage → the fallen leave → the others move, the furthest first",
		]],
		["The board", [
			"7 × 7 · one against one: 5 × 5 · no sides",
			"Plain or Flow underfoot. A square holds one Block, or one Copy, one Statue or both.",
		] + TERRAIN.map(func(r: Array) -> String: return "[b]%s[/b]: %s" % [r[0], r[1]])],
		["The edge falls", [
			"Start of round %d, then every %d rounds: the outermost ring falls with all on it, Statues too" % [NxBattle.EDGE_FIRST, NxBattle.EDGE_EVERY],
			"The ring is marked the round before",
			"7 × 7 → 5 × 5 → 3 × 3 → one square. Duels start at 5 × 5 and shrink twice.",
		]],
		["The tamer", [
			"A tamer skill: in the turn of an own Copy, from round 2 on · costs no AP · a few per battle, Stillness counts as two",
			"Bolt hits Copies only, once at the start of the linked Copy’s next turn. It lapses if that Copy falls.",
			"Guard: a Copy takes no damage until its next turn · by its upgrade it is not pushed or pulled either",
			"Quick Hand: in an enemy's turn, after its start, before its first action",
			"Against a wild monster: the Seal, once a battle · its Copy falls on it, or its Statue falls while its Copy stands on it: caught",
		]],
		[SIGNS_TITLE, board_signs().map(func(s: Array) -> String: return s[1])],
	]


## The rules in BBCode, one section or all (`section` < 0). `drawn`: the signs on the board are shown drawn below the text (`signs_grid`),
## so their section gives its title alone.
static func rules_text(section := -1, drawn := false) -> String:
	var t := ""
	var parts := rules()
	for part: Array in (parts if section < 0 else [parts[section]]):
		t += "\n[font_size=26][color=#%s][b]%s[/b][/color][/font_size]\n" % [UiTheme.ACCENT.to_html(false), part[0]]
		if drawn and part[0] == SIGNS_TITLE:
			continue
		for line: String in part[1]:
			t += "  •  %s\n" % line
	return t


## Whether the signs on the board belong below `rules_text(section)`: the last section, and all of them.
static func shows_signs(section: int) -> bool:
	return section < 0 or rules()[section][0] == SIGNS_TITLE


## A shape as a small picture: the user below, facing up; the squares it takes in cinnabar. Made of letters in
## the colour of their ground, so it needs no sign of a font.
static func shape_picture(shape: StringName) -> String:
	var cells: Array = BattleTerms.SHAPES[shape]
	var ahead := 1
	var back := 0
	var side := 1
	for o: Vector2i in cells:
		ahead = maxi(ahead, o.x)
		back = maxi(back, -o.x)
		side = maxi(side, absi(o.y))
	var hit := UiTheme.WARN.to_html(false)
	var own := UiTheme.TEXT.to_html(false)
	var empty := UiTheme.LACQUER.lerp(UiTheme.TEXT, 0.16).to_html(false)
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
