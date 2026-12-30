class_name BattleHelp
extends RefCounted
## The rules of the battle in short points (docs/battle/battle.md) and the small picture of a shape: the help of the
## battle, and pages of the overview.

const TERRAIN := [
	["Plain", "nothing"],
	["Block", "blocks steps and pushes; skills pass over it; a push or a pull moves it 1 square; a Flow carries it; an announced attack breaks it"],
	["Flow", "carries a Copy that enters 1 square its way, once per action, and again at the start of its turn, before its announced attack acts · the Copy alone: no row moves, and a square not free keeps it · announced attacks clear Flows"],
]


## Every rule in short points: [title, lines] each.
static func rules() -> Array:
	return [
		["The aim", [
			"Every monster has a [b]Statue[/b] with [b]Power[/b] · lost: two Statues down in Random Battle · setup can require all three",
			"Announce attacks on a Statue, or fell its Copies and follow up with a Strike",
			"A Statue has no turn · it calls a [b]Copy[/b] of its monster, and the Copy fights",
			"Nothing is rolled · nothing is hidden · the board shows what will happen",
		]],
		["Statue and Copies", [
			"[b]Power[/b] · an announced attack takes %d from the Statue, or as much as its card says · an own Copy that falls takes %d · at 0 the Statue falls and its Copies vanish unless they have Last Stand" % [NxBattle.HIT_POWER, NxBattle.FALL_POWER],
			"A Statue is never moved; only a Copy of a Spirit can change places with its own (Passage)",
			"[b]The Element[/b] of a monster has something for its Statue",
			"A Copy has [b]HP[/b], [b]AP[/b], [b]Movement[/b] and [b]Speed[/b], the skills its monster carries and its passives",
			"A Statue has one Copy at a time · one that fell comes again after 2 rounds · a few monsters can learn to have two",
			"Before round 1 the Statues are set by hand, on any free Plain square · the slowest monster's first, the fastest's last",
			"A Copy comes at the start of a round, beside its Statue: north, west, south, east, the first free square · none while all four are taken",
					]],
		["Damage", [
			"Skills and what they leave behind hurt · no push and no edge of a Block does",
			"Damage comes from the [b]Strike[/b] of a Kin ▲, the announced attack of an Element ◆ and some own skills ◉ · the other skills of Kins and Elements deal none",
			"[b]A Strike or an own attack at once[/b]: %d damage to a Copy, more by its upgrades · what else hurts at once deals %d" % [NxBattle.BLOW, NxBattle.AT_ONCE_MOST],
			"[b]! Exposed[/b] · a Statue without a living Copy loses %d Power directly to a Kin Strike ▲ · other instant attacks cannot hit it · a Copy felled by the same Strike still protects it" % NxBattle.EXPOSED_POWER,
			"[b]A light mark[/b] (Fire, Thunder): 1 damage to a Copy, no Power from a Statue",
			"[b]An announced attack[/b]: its damage to Copies and [b]%d Power from a Statue[/b], more where its card says so · it acts at the start of its Copy's next turn: one turn to answer it" % NxBattle.HIT_POWER,
			"A skill hits everyone in its squares, the own side too",
			"A Copy at 0 HP falls · its Statue calls every Copy it misses when its rounds are over",
		]],
		["Round and turn", [
			"A round: every Copy one turn, the highest Speed first · a tie: side one first; inside a side the earlier monster, then the earlier Copy",
			"Start of a turn, in order: a Flow carries it → its announced attack acts → a Bolt strikes → it gets its AP and its Movement",
			"In a turn, in any order: step · skill · end the turn",
			"An extra turn (Last Call) comes at the end of the round · nothing is announced in it",
			"Four directions, never diagonal",
		]],
		["Steps", [
			"Onto a free neighbouring square",
			"Costs 1 Movement while any is left, then 1 AP · Movement is new in every turn, and what is left of it is lost",
		]],
		["Skills", [
			"Cost: the AP on the card · each skill once per turn · faces one of four directions",
			"[b]At once[/b] · damage, a push or a pull on everyone in its shape",
			"[b]Announced attack[/b] · start of its Copy's next turn · announcing ends the turn",
			"[b]Rush[/b] · at once · runs straight, enters every square · strikes and pushes the first in its way, then stops",
			"[b]Announced rush[/b] · a rush that strikes hard, a turn later · breaks the Blocks on its way",
			"[b]Terrain[/b] · at once · Plain squares become a Block or a Flow",
			"[b]Throw[/b] · who is ahead lands behind the user, if that square is free",
			"[b]Drive[/b] · pushes who is ahead square by square and follows",
			"[b]Drag[/b] · takes hold of who is ahead: it comes along on every step of this turn",
			"[b]Swap[/b] · changes places with the first Copy in its shape",
			"[b]Leap over[/b] · lands on the furthest free square, over Copies and Blocks",
			"[b]Turn[/b] · announced attacks in its shape now face its way, an ally's too",
			"[b]Hold[/b] · an enemy cannot step in its next turn · of three turns at most one is held",
			"[b]Self[/b] · for its own Copy: AP, Movement, Speed, cover, or something for the next attack of its Element",
			"[b]Once a battle[/b] · counted for all Copies of a monster together",
			"[b]Given up[/b] · a skill that gives up its Copy: it falls as any other, and its Statue calls the next one",
			"Speed changed by a skill counts in the next round alone, 20 at most · every species has its own Speed · hastened, an announced attack may act before the other side has another turn",
			"Stolen AP are missing in the next turn, 1 a turn at most · stolen Movement too",
		]],
		["The announced attack", [
			"Its squares are marked with its damage until it acts",
			"Hover over a Copy or marked square to highlight the attack and its source. Other marks: light marks as a broken frame, arrows where it will leave Flows",
			"Every Element has its own, ◆ · its own skill ◉ may be one more",
			"A Flow under its Copy carries it first: the marks show where the attack will act",
			"Belongs to its Copy, not to the squares: moves with it, keeps its direction",
			"Push its Copy and the attack moves",
			"Breaks every Block in its squares, before anyone is moved",
			"Lapses when its Copy falls",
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
			"A tamer skill: in the turn of an own Copy, from round 2 on · costs no AP · a few per battle, Stillness counts as two",
			"Bolt: announced · strikes the Copies on its squares at the start of a turn · a Statue loses nothing",
			"Guard: a Copy takes no damage until its next turn · by its upgrade it is not pushed or pulled either · Bodyguard still lets it fall",
			"Quick Hand: in an enemy's turn, after its start, before its first action",
			"Against a wild monster: the Seal, once a battle · its Copy falls on it, or its Statue falls while its Copy stands on it: caught",
		]],
	]


static func rules_text() -> String:
	var t := ""
	for part: Array in rules():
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
