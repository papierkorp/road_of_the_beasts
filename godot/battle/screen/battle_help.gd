class_name BattleHelp
extends RefCounted
## The rules of the battle in short points (docs/battle/battle.md) and the small picture of a shape: the help of the
## battle, and pages of the overview.

const TERRAIN := [
	["Plain", "open ground"],
	["Block", "an obstacle over Plain or Flow. It blocks steps and pushes. Skills reach past it. Moving it reveals the ground underneath. A Block moved onto a Flow slides one more square if free."],
	["Flow", "carries an entering Copy one square along the arrow, once per action. It carries again at turn start, before attacks. A blocked exit stops it. It vanishes where a Statue comes to stand."],
]


static func rules() -> Array:
	return [
		["Your first battle", [
			"Destroy the enemy's last [b]Statue[/b] to win. Your Statues call [b]Copies[/b] to fight for them.",
			"Step with Movement, then AP. Spend AP on cards, each once a turn. End your turn when ready.",
			"[b]◆ Surge[/b] · an announced attack: mark squares and end your turn. Hit Copies and Statues there at the start of your next turn. Announcing it ends your turn.",
			"Step out of danger, push an enemy into the marks or push the attacker to move its attack. Allies can be hit too.",
			"[b]▲ Strike[/b] · hit Copies immediately. Each fallen Copy normally costs its Statue %d Power." % NxBattle.FALL_POWER,
			"[b]! Exposed[/b] · no living Copy protects this Statue. A Strike can now take %d Power directly. At zero Power the Statue falls." % NxBattle.EXPOSED_POWER,
			"[b]● Skill[/b] · every other card. [b]○ Passive[/b] · no card: it always works.",
		]],
		["Statues and Copies", [
			"A new monster starts with 1 Power. Growth sets its starting Power for each battle. Statues take no turns.",
			"Before round 1 place Statues on free Plain, slowest first. Passage swaps a Spirit Copy with its Statue. Wandering Pearl lets allies move their Statue one square per action.",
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
			"Start with 2 HP, 2 AP and 1 Movement before growth. Step onto a free neighbour in four directions. Spend 1 Movement per step, then 1 AP per step.",
			"Unused AP and Movement expire at turn end. Movement gained outside your turn counts next turn.",
		]],
		["Damage and protection", [
			"▲ Strike: the basic attack at once. ◆ Surge: the basic attack that is announced. ● Skill: every other card; one that is announced says so.",
			"Only ▲ can take Power directly at once. A swallowed Copy is still alive and protects its Statue.",
			"A Copy protects against a simultaneous hit even if it falls. A rush that continues past it checks protection again when it reaches the Statue.",
			"Split pays for the original Copy when it splits. Losing the resulting Copies costs no further Power.",
			"An announced attack takes the Power on its card. A light mark deals 1 damage to Copies only. Pushes and ground alone deal no damage.",
			"Aim to see HP and Power before → after. ✕ means the figure falls or vanishes. Announced attacks assume nobody intervenes.",
		]],
		["Skills", [
			"Five basic skills: Strike, Surge, Push, Pull and Move. What a monster has of them bears the [b]mark[/b] of its Kin or its Element, and both may be on one card.",
			"Kins · Beast, Charging: goes along with whom it moves. Winged, Flitting: a free step after it. Scaled, Running: runs there first. Stone, Shoving: pushes. Flora, Rooted: from its Statue too. Spirit, Trading: changes places. Swarm, Sending: moves another own Copy. Aquatic, Dragging: pulls closer.",
			"Elements · Fire, Wide: more squares. Wind, Reaching: further squares. Water, Flowing: leaves Flows. Earth, Walling: leaves a Block. Wood, Growing: HP. Metal, Thorned: hurts who comes near. Thunder, Quick: twice a turn. Shadow, Covered: the next hit deals nothing.",
			"Cost: the AP on the card · each card once a turn, unless it says otherwise · faces one of four directions",
			"[b]At once[/b] · damage, a push or a pull on everyone in its shape",
			"[b]Announced[/b] · acts at the start of its Copy's next turn · announcing ends the turn",
			"[b]Rush[/b] · at once · runs straight, enters every square · strikes and pushes the first in its way, then stops",
			"[b]Announced rush[/b] · a rush that strikes hard, a turn later · breaks the Blocks on its way",
			"[b]Terrain[/b] · at once · Plain squares become a Block or a Flow",
			"[b]Throw[/b] · who is ahead lands behind the user, if that square is free",
			"[b]Drive[/b] · pushes who is ahead square by square and follows",
			"[b]Drag[/b] · takes hold of who is ahead: it comes along on every step of this turn",
			"[b]Swap[/b] · changes places with the first movable Copy in its shape",
			"[b]Leap over[/b] · lands on the furthest free square, over all obstacles",
			"[b]Join[/b] · move beside an allied Copy or your Statue",
			"[b]Turn[/b] · announced attacks in its shape now face its way, an ally's too",
			"[b]Reading a card[/b] · first the facts: AP, when, dmg, Power, push, squares · under them what it does besides · without “announced” it acts at once · held: cannot step in its next turn · a bare “−2 Speed”: while its monster carries the skill · the full sentences: the pointer on its button, or the overview",
			"[b]Hold[/b] · an enemy cannot step in its next turn · of three turns at most one is held",
			"[b]Self[/b] · for its own Copy: AP, Movement, Speed, cover, an immovable stance or something for its next Surge",
			"[b]For an own Copy[/b] · the one on the square it is aimed at gets it",
			"[b]Once a battle[/b] · counted for all Copies of a monster together",
			"[b]Given up[/b] · a skill that gives up its Copy: it falls as any other, and its Statue calls the next one",
			"Speed changed by a skill counts in the next round alone, up or down by at most 20 · every species has its own Speed · hastened, an announced attack may act before the other side has another turn",
			"Stolen AP and Movement are missing next turn. Only AP theft is capped at 1 per turn.",
		]],
		["The announced attack", [
			"Its squares are marked with its damage until it acts",
			"Hover over a Copy or marked square to highlight the attack and its source. Other marks: arrows where it will leave Flows, light marks of some own skills as a broken frame",
			"Delay postpones an enemy attack one turn. Break off cancels it. Take over makes it yours and ends your turn.",
			"A Flow under its Copy carries it first: the marks show where the attack will act",
			"Belongs to its Copy, not to the squares: moves with it, keeps its direction",
			"Push its Copy and the attack moves",
			"Before movement, clears uncovered Flows and breaks Blocks in its main area. Light marks do neither.",
			"Lapses when its Copy falls",
		]],
		["Push and pull", [
			"Push: away from the user · around the user: outward · pull: toward the user",
			"[b]A push moves the whole row[/b]: what stands in the way is pushed on, and what stands behind it",
			"If the edge, a Block or an immovable figure stops the row, nobody advances that step. Roots and upgraded Guard can hold a Copy.",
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
			"Guard: a Copy takes no damage until its next turn · by its upgrade it is not pushed or pulled either · Bodyguard still lets it fall",
			"Quick Hand: in an enemy's turn, after its start, before its first action",
			"Against a wild monster: the Seal, once a battle · its Copy falls on it, or its Statue falls while its Copy stands on it: caught",
		]],
	]


static func rules_text(section := -1) -> String:
	var t := ""
	var parts := rules()
	for part: Array in (parts if section < 0 else [parts[section]]):
		t += "\n[font_size=26][color=#%s][b]%s[/b][/color][/font_size]\n" % [UiTheme.ACCENT.to_html(false), part[0]]
		for line: String in part[1]:
			t += "  •  %s\n" % line
	return t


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
