class_name BattleTerms
extends RefCounted
## The words of the battle (docs/battle/battle.md): the shapes, what a skill or a tamer skill can do, the passives, and
## how a card is read. Whoever sends a fighter into a battle builds it with these words; which monster has which skill
## and passive is none of the battle's business.
##
## A card is a Dictionary {id, name, kind, basic, cost, damage, push, shape, way, reach, lays, hits, uses, marks, marked, announces, price}: what the
## marks on it do in `marks` (`NxMarks`), which ones they are in `marked`; a tamer card has {uses, flags} in place of the last ones.

## Squares of a shape as (forward, sideways) from the user.
const SHAPES := {
	&"front": [Vector2i(1, 0)],
	&"line2": [Vector2i(1, 0), Vector2i(2, 0)],
	&"line3": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	&"far": [Vector2i(2, 0)],
	&"reach23": [Vector2i(2, 0), Vector2i(3, 0)],
	&"reach234": [Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)],
	&"arc": [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1)],
	&"wide": [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1)],
	&"block": [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1),
		Vector2i(3, -1), Vector2i(3, 0), Vector2i(3, 1)],
	&"ring": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)],
	&"ring2": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)],
	&"burst": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"row": [Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1)],
	&"rows": [Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1), Vector2i(3, -1), Vector2i(3, 0), Vector2i(3, 1)],
	&"halo": [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)],
}
## How the shape of a basic skill grows in the one direction it has: every step holds the squares of the one before.
const GROWS := {
	&"long": {&"front": &"line2", &"line2": &"line3", &"far": &"reach23", &"reach23": &"reach234"},
	&"wide": {&"front": &"arc", &"arc": &"wide", &"wide": &"block", &"far": &"row", &"row": &"rows"},
	&"around": {&"front": &"ring", &"ring": &"ring2", &"ring2": &"burst", &"far": &"halo"},
}


## The next size of a shape in direction `way` (one that has none yet grows wide); the largest stays as it is.
static func grown(shape: StringName, way: StringName) -> StringName:
	return GROWS[way if way != &"" else &"wide"].get(shape, shape)


## Skills a Copy uses on itself: they face nowhere and take no square. What they give is in `damage`.
const SELF_KINDS: Array[StringName] = [&"grow", &"tailwind", &"quills", &"stand", &"split"]
## Skills that have no shape to show.
const NO_SHAPE: Array[StringName] = [&"move", &"dash", &"toll", &"flight", &"passive"] + SELF_KINDS + BOARD_KINDS
## Damage at once to enemies alone that takes its squares from what stands or lies on the board: the lines between its Copy and its own
## others, every Flow.
const BOARD_KINDS: Array[StringName] = [&"line", &"flood"]
## Skills that always go out from the Copy itself, whatever another skill (Strengthen of Flora) says.
const FROM_BODY: Array[StringName] = [&"move", &"dash", &"toll", &"flight"] + SELF_KINDS + BOARD_KINDS
## Tamer skills that act on an own Copy.
const TAMER_OWN: Array[StringName] = [&"nudge", &"rally", &"guard", &"trade", &"now"]
## What a shape takes, in words.
const SHAPE_NAMES := {
	&"front": "the square ahead", &"line2": "a line of 2", &"line3": "a line of 3", &"far": "the second square ahead",
	&"reach23": "the second and third square ahead", &"reach234": "the second to fourth square ahead", &"arc": "the 3 squares ahead", &"wide": "a block of 3 × 2 ahead",
	&"block": "a block of 3 × 3 ahead",
	&"ring": "the 4 squares around", &"ring2": "2 squares in all 4 directions", &"burst": "every square within 2 steps",
	&"row": "the 3 squares of the second row ahead", &"rows": "the 3 squares of the second row ahead and those of the third",
	&"halo": "the second square in all 4 directions",
}
## The short name of a shape, shown with its picture.
const SHAPE_TITLES := {
	&"front": "Jab", &"line2": "Lance", &"line3": "Pike", &"arc": "Sweep", &"wide": "Swath", &"block": "Flood",
	&"far": "Shot", &"reach23": "Volley", &"reach234": "Long Volley", &"ring": "Ring", &"ring2": "Star", &"burst": "Burst",
	&"row": "Fence", &"rows": "Deep Fence",
	&"halo": "Halo",
}
## A shape by its name and what it takes: “Sweep (the 3 squares ahead)”.
static func shape_text(shape: StringName) -> String:
	if not SHAPE_TITLES.has(shape):
		return String(shape)
	return "%s (%s)" % [SHAPE_TITLES[shape], SHAPE_NAMES[shape]]


## Shapes that push away from the user in every direction; all others push the way the skill faces. A square on
## a diagonal has no such direction: who stands there is struck and not moved.
const OUTWARD: Array[StringName] = [&"ring", &"ring2", &"burst", &"halo"]

## What an attack does to enemy Copies as it is announced. `always`: whichever attack its Copy announces · `brief`: in the
## words of the short cards.
static func announce_text(what: Dictionary, always := false, brief := false) -> String:
	var far := int(what.get("far", 0))
	var whom := "in it" if far == 0 else "beside it" if far == 1 else "within %d in all 4 directions" % far
	if what.has("statue") and far > 0:
		whom += " and its Statue" if far == 1 else ", from its Statue too"
	var does_: Array[String] = []
	for key: String in ["pull", "push", "slow", "hold", "turn"]:
		if not what.has(key):
			continue
		match key:
			"pull": does_.append(("pulled %d" if brief else "are pulled %d closer") % what.pull)
			"push": does_.append(("pushed %d" if brief else "are pushed %d away") % what.push)
			"slow": does_.append(("−%d Speed" if brief else "have %d Speed less in the next round") % (10 * int(what.slow)))
			"hold": does_.append("held" if brief else "cannot step in their next turn")
			"turn": does_.append("attacks turned" if brief else "have their waiting attack turned round")
	if brief:
		return "on announcing: enemies %s %s" % [whom, ", ".join(does_)]
	return "as it %s, enemy Copies %s %s" % ["announces an attack" if always else "is announced", whom, " and ".join(does_)]


## What a Copy does to who fells it (`NxUnit.felled`).
static func felled_text(what: Dictionary) -> String:
	var out: Array[String] = []
	for key: String in what:
		out.append({"damage": "takes %d damage" % int(what[key]), "home": "goes back to its Statue", "onto": "comes onto the square of the fallen"}[key])
	return "who fells a Copy of it " + " and ".join(out)


## The sign a body bears on the board that does something to who fells it.
static func felled_sign(what: Dictionary) -> StringName:
	return &"strike" if what.has("damage") else &"places"


## Passives of a monster: name → [shown name, what it does].
const TRAITS := {
	&"updraft": ["Updraft", "once a round, after it has announced an attack, it has 1 free step"],
	&"runfirst": ["Run-up", "its first run in a round goes up to 2 squares further"],
	&"smooth": ["Smooth", "its steps go over an own Copy in the way"],
	&"deepsoil": ["Deep Soil", "nothing moves it while it stands on its Statue"],
	&"firstspark": ["First Spark", "its first Strike or Surge in a round is 1 size larger"],
	&"breeze": ["Breeze", "each of its Copies has 1 Movement more in its first turn"],
	&"wetfeet": ["Wet Feet", "has 1 Movement more in a turn it begins on a Flow"],
	&"cairn": ["Cairn", "with every new Copy a Block comes on a free square beside its Statue"],
	&"sapling": ["Sapling", "every Copy of it after the first comes with 1 HP more"],
	&"burrs": ["Burrs", "once a round, as it announces an attack: until its next turn an enemy that comes onto a square beside it takes 1 damage"],
	&"warmup": ["Static", "has 10 Speed more"],
	&"dusk": ["Dusk", "every Copy of it after the first comes with Cover: the next skill that strikes it deals nothing"],
	&"opensky": ["Open Sky", "its steps go over who or what stands in the way, Blocks too"],
	&"ghostwalk": ["Ghost Walk", "its steps go through who stands in the way onto the square behind"],
	&"irongarden": ["Iron Garden", "its Thorns never end"],
	&"stormspeed": ["Storm Front", "has 20 Speed more in every round"],
	&"shareddark": ["Shared Dark", "the own Copies beside it get its Cover too"],
	&"rubbled": ["Rubble", "a Block its attack breaks deals 1 damage to who stands on the 4 squares around it, itself apart"],
	&"flowstep": ["Flow Step", "a normal step ignores Flows, but they still carry it at the start of its turn or when pushed"],
	&"statuepush": ["Moving Mountain", "its pushes move own Statues too, 1 square per action"],
	&"statuepull": ["Drifting Anchor", "its pulls move own Statues too, 1 square per action"],
	&"brood": ["Brood", "a new Copy comes on the square where one of them fell, if that is free"],
	&"pursuit": ["Pursuit", "the first time in a turn that a skill at once of it moves an enemy Copy it hits it has 1 free step"],
	&"suction": ["Suction", "an enemy Copy on the 4 squares around it pays 1 more for a step"],
	&"lastcall": ["Last Call", "its Statue: when an enemy announces an attack on it, it calls a Copy it misses at once, and that Copy takes a turn at the end of the round, in which it announces nothing"],
	&"bodiless": ["Bodiless", "takes no damage from the skills of the Copies of its own side"],
	&"evasive": ["Evasive", "skills that act at once deal it no damage"],
	&"relentless": ["Relentless", "may use each of its skills twice in a turn"],
	&"sure": ["Surefooted", "a Flow does not carry it"],
	&"eager": ["Eager", "each of its Copies has 2 AP more in its first turn"],
	&"hunt": ["Hunt", "when an enemy Copy falls by a skill at once of it, it has all its AP again and may use every skill again"],
	&"overgrowth": ["Wild Growth", "what its skills grow by being used, they grow for all its Copies, those that come later too"],
	&"everhot": ["Furnace Heart", "the first Surge of each of its Copies is 2 sizes larger"],
	&"trample": ["Walking Crag", "a step against a Copy or a Block pushes it on 1 square"],
	&"seedflight": ["Seed Flight", "a Copy called after the start comes with 2 Movement more"],
	&"wellspring": ["Wellspring", "has 1 AP more in the first turn of each of its Copies"],
	&"relight": ["Relight", "when a Copy of it is given up, every Copy its Statue misses comes at the start of the next round"],
}
## What the words of a mark say (`NxMarks`): a word → its line for any skill, or for one of the basic ones, "" for the rest. {n}: how much · {s}: an s for
## more than one · {times}: so often a battle. With the name of its mark before it a line has `CardLines.MOST` characters at most.
const MARKS := {
	"heavy": "+{n} AP cost, +{n} dmg, +{n} Power",
	"price": "its own Copy falls for it",
	"payhp": "costs {n} HP",
	"payap": "costs {n} AP of its next turn",
	"wait": "waits {n} turn{s} longer",
	"again": "{often} a turn, each time for its AP",
	"run": "first runs up to {n} straight, until it reaches an enemy",
	"fly": "first flies up to {n} over others, until it reaches an enemy",
	"stalk": "from behind the first enemy within 2 ahead",
	"stoop": "as it acts: leaps up to 2 ahead, over all",
	"rush": "as it acts: runs up to {n} straight, until it reaches someone",
	"rooted": {"move": "may jump to its Statue first and go on from there", "": "with no enemy in reach: from its Statue"},
	"atstatue": "from its Statue",
	"atcopies": "from every own Copy at once",
	"join": "or goes beside another own Copy",
	"mirror": "or changes places with any other own Copy",
	"burrow": "or changes places with any Block on the board",
	"barge": "pushes who stands in its way 1 and goes on",
	"castle": "who stands in its way goes to where it began",
	"through": "goes through others",
	"vault": "goes over others and Blocks",
	"tow": "who stands behind it comes along",
	"ram": "pushes who stands ahead at the end {n}",
	"shed": "leaves a Block where it began",
	"first": "the first one only",
	"throw": {"push": "throws it over others instead, {n} further", "": "throws who it hits up to {n} far, over others"},
	"behind": "who it pulls lands behind it",
	"trade": {"pull": "then changes places with it", "": "changes places with who it hits"},
	"follow": {"surge": "goes after who it pushed, else 1 ahead", "": "goes after who it pushed"},
	"back": {"pull": "goes {n} back and takes it along", "": "goes {n} back and takes who it hit ahead along"},
	"shift": "then changes places with its nearest own Copy",
	"homeward": "then it is back on its Statue, if that is free",
	"advance": "then goes to its furthest free square",
	"flow": {"move": "leaves {n} Flow{s} from where it began", "surge": "once it has acted: Flows on its squares", "pull": "leaves {n} Flow{s} under who it pulled, toward itself", "": "leaves {n} Flow{s} under who it hit, the way it faces"},
	"wake": "leaves a Flow under itself, the way it faces",
	"moat": {"surge": "on announcing: Flows lead away from it on all 4 sides", "": "then Flows lead away from it on all 4 sides"},
	"steer": "every Flow in the line ahead turns its way",
	"carries": "then the Flows carry who it hits",
	"block": "leaves Blocks on its free squares",
	"wall": {"surge": "on announcing: {n} Block{s} beside its Copy", "": "leaves {n} Block{s} beside the square it stood on"},
	"heap": {"surge": "on announcing: a Block beside its Statue", "": "then a Block beside its Statue"},
	"pen": "a Block right behind who it hits",
	"blast": "then everything beside it is pushed {n} outward",
	"eddy": "then enemies 2 away in all 4 directions are pulled {n}",
	"nail": "a waiting attack of who it hits stays on its squares",
	"delay": "a waiting attack of who it hits acts a turn later, once",
	"usurp": "takes over its target's waiting attack; ends turn",
	"turn": "who it hits: waiting attacks face its way",
	"breakoff": "breaks off waiting attacks of who it hits",
	"hold": "who it hits is held",
	"holdround": "then enemies beside it are held",
	"slow": "who it hits: −{n} Speed next round",
	"becalm": "who it hits: −1 Movement next turn",
	"pilfer": "steals 1 AP of the next turn of who it hits, 1 a turn at most",
	"flarefall": "1 dmg to enemies beside who it fells",
	"splash": "light mark on the squares around it: 1 dmg",
	"crossed": "on the diagonals too",
	"spare": "does nothing to its own side",
	"gather": "the first own Copy ahead comes up to it",
	"send": "the nearest other own Copy goes {n} the way it faces",
	"sendall": "every other own Copy goes {n} the way it faces",
	"pack": {"move": "own Copies beside it come along", "": "own Copies beside it go 1 the way it faces"},
	"thorns": "until its next turn: {n} dmg to enemies that come beside it",
	"barbs": "1 dmg to enemies that come into its squares while it waits",
	"thornshare": "own Copies beside it have Thorns {n} until their next turn",
	"hp": "{times}: +{n} HP",
	"nurse": "{times}: +{n} HP for own Copies beside it",
	"feed": "{times}: +{n} HP for every other own Copy",
	"seed": "{times}: its next Copy comes with +{n} HP",
	"cover": "{times}: the next skill that hits it deals nothing",
	"ward": "the next skill that hits it deals nothing",
	"veil": "{times}: Cover for own Copies beside it",
	"stoke": "its next Strike or Surge: {n} size{s} larger",
	"fan": "next Strike or Surge of own Copies beside it: {n} size{s} larger",
	"haste": "+{n} Speed next round",
	"spur": "own Copies beside it: +{n} Speed next round",
	"howl": "all own Copies: +{n} Speed next round",
	"gain": {"surge": "+{n} AP in the turn it acts", "": "{times}: +{n} AP next turn"},
	"root": "until its next turn: nothing moves it",
	"anchor": "nothing moves its Copy while it waits",
	"rootshare": "nothing moves own Copies beside it until their next turn",
	"brace": "until its next turn: −1 dmg taken",
	"step": {"surge": "on announcing: {n} free step{s}", "": "then {n} free step{s}"},
	"stepafter": "once it has acted: {n} free step{s}",
	"fleet": "+{n} Movement next turn",
	"lead": "nearest other own Copy: +{n} Movement next turn",
	"spreads": "every use: 1 size larger for the battle",
}
## What a mark says that makes a skill of another kind of a basic one; {r}: how far it goes.
const KIND_MARKS := {"dash": "rushes up to {r} straight through all, to the last free square", "line": "hits enemies between it and its Statue or own Copy", "flood": "hits every enemy Copy on a Flow",
	"toll": "pushes every other Copy", "flight": "every own Copy flies 2 the way it faces"}


## What `fx`, the words of a mark, does on a basic skill, in a few words.
static func fx_text(basic: String, fx: Dictionary) -> String:
	var out: Array[String] = []
	for key: String in fx:
		var n := int(fx[key]) if fx[key] is int else 0
		match key:
			"damage": out.append(("%+d dmg" % n).replace("-", "−"))
			"hits": out.append("%+d Power" % n)
			"cost": out.append(("%+d AP cost" % n).replace("-", "−"))
			"uses":
				if fx.has("kind"):
					out.append("once a battle" if n == 1 else "%d times a battle" % n)
				else:
					out.append("once more a battle" if n == 1 else "%d times more a battle" % n)
			"push": out.append("pushes %d%s" % [n, " further" if basic == "push" else ""])
			"pull": out.append("pulls %d%s" % [n, " further" if basic == "pull" else ""])
			"reach":
				if not fx.has("kind") and not fx.has("stoop"):
					out.append("%d further" % n)
			"shape": out.append({"long": "1 square longer", "wide": "also left and right", "around": "on all 4 sides"}[fx[key]])
			"bigger": out.append("%d size%s larger" % [n, "" if n == 1 else "s"])
			"further": out.append("reaches %d further" % n)
			"kind": out.append(KIND_MARKS[fx[key]].replace("{r}", str(int(fx.get("reach", 0)))))
			"announces": out.append(announce_text(fx[key], false, true))
			_:
				if MARKS.has(key):
					out.append(_line(key, basic, n, int(fx.get(key + "_uses", 0))))
	return " · ".join(_merged(out))


## Parts that begin alike (“until its next turn: ”) said once: “until its next turn: nothing moves it, −1 dmg taken”.
static func _merged(parts: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for p in parts:
		var head := p.get_slice(": ", 0) + ": " if p.contains(": ") else ""
		var k := out.find_custom(func(o: String) -> bool: return head != "" and o.begins_with(head))
		if k >= 0:
			out[k] += ", " + p.trim_prefix(head)
		else:
			out.append(p)
	return out


static func _line(word: String, basic: String, n: int, times: int) -> String:
	var line: Variant = MARKS[word]
	if line is Dictionary:
		line = line.get(basic, line[""])
	line = line.replace("{times}: ", "" if times == 0 else "once a battle: " if times == 1 else "%d× a battle: " % times)
	line = line.replace("{often}", "twice" if n == 1 else "%d times" % (n + 1))
	return line.replace("{n} Block{s}", "a Block" if n == 1 else "{n} Blocks").replace("{n} Flow{s}", "a Flow" if n == 1 else "{n} Flows").replace("{n}", str(n)).replace("{s}", "" if n == 1 else "s")


## What a tamer skill takes, in words.
const TAMER_WHERE := {&"single": "a square", &"plus": "a square and the 4 around it", &"square": "a square and the 8 around it"}
## What an upgrade of a tamer skill adds that is no number.
const TAMER_FLAGS := {
	&"fresh": "The Copy may use its skills again in this turn.",
	&"again": "When its turn ends, the Copy takes another turn at once; not when it ends by announcing.",
	&"all": "Acts on every announced attack it could be aimed at.",
	&"firm": "The guarded Copy is not pushed or pulled either.",
	&"any": "The second Copy may be an enemy.",
	&"hush": "Its announced attack lapses with the turn.",
}
## What the tamer has beside its skills, bought with the same points: name → [shown name, what it does].
const TAMER_PASSIVES := {
	&"first": ["First Move", "Your Copies have 10 more Speed."],
	&"head": ["Head Start", "Your Copies have 1 AP more in round 1."],
	&"slot": ["Extra Slot", "You carry one more skill into a battle."],
	&"bond": ["Bond", "Every announced attack that takes Power from an own Statue gives one more use of a tamer skill in this battle."],
	&"opening": ["Opening Hand", "In round 1 you may use tamer skills that act on your own Copies."],
	&"quick": ["Quick Hand", "Once per battle you may use a tamer skill in an enemy's turn, after its start and before its first action; it counts as a use."],
	&"seal_wide": ["Wide Seal", "Against a wild monster: the Seal takes 5 squares, one and the 4 around it, instead of 1."],
	&"seal_long": ["Lasting Seal", "Against a wild monster: the Seal lies a turn longer, until its Copy has had two more turns."],
	&"seal_twice": ["Second Seal", "Against a wild monster: the Seal may be laid twice a battle."],
}

## What a skill or a node is for, by what it adds: group → its name and its parts. A category is “group/part”; the player sees its sign
## (`sign_of`). Which one a node has: `NxCategory`.
const CATEGORIES := {
	&"attack": {name = "Attack", parts = {&"announced": "announced", &"at_once": "at once", &"damage": "more damage", &"larger": "larger shape"}},
	&"tempo": {name = "Tempo", parts = {&"ap": "more AP", &"cheaper": "cheaper", &"uses": "more uses", &"speed": "Speed"}},
	&"protection": {name = "Protection", parts = {&"immune": "no damage", &"less": "less damage", &"unmoved": "not moved", &"hp": "more HP"}},
	&"movement": {name = "Movement", parts = {&"steps": "steps", &"runs": "runs", &"leaps": "leaps"}},
	&"others": {name = "Moving others", parts = {&"push": "push", &"pull": "pull", &"places": "change of places"}},
	&"statue": {name = "Statue and Copies", parts = {&"copies": "more Copies", &"sooner": "Copies sooner", &"guard": "a safer Statue"}},
	&"hindering": {name = "Hindering", parts = {&"hold": "hold", &"steal": "steal AP", &"slow": "slow", &"attacks": "waiting attacks"}},
	&"terrain": {name = "Terrain", parts = {&"block": "Block", &"flow": "Flow"}},
}

## The signs of the game, in the order of their legend: the five basic skills first, then what one does besides. Sign → what it is called
## and what it stands for; the picture is `look/ui/icons/category_<sign>.svg`.
const SIGNS := {
	&"strike": ["Strike", "an attack at once"],
	&"surge": ["Surge", "an announced attack"],
	&"push": ["Push", "moves others away"],
	&"pull": ["Pull", "moves others closer"],
	&"movement": ["Move", "steps, runs, leaps"],
	&"stronger": ["Stronger", "more damage or squares"],
	&"tempo": ["Tempo", "AP, Speed, more uses"],
	&"protection": ["Protection", "HP, less or no damage"],
	&"places": ["Places", "changes of place"],
	&"hindering": ["Hindering", "holds, slows, steals AP"],
	&"terrain": ["Terrain", "Blocks and Flows"],
	&"statue": ["Statue", "more or sooner Copies"],
}
## The categories whose sign is not that of their group.
const SIGN_OF := {&"attack/at_once": &"strike", &"attack/announced": &"surge", &"attack/damage": &"stronger", &"attack/larger": &"stronger",
		&"others/push": &"push", &"others/pull": &"pull", &"others/places": &"places"}
## So many signs a card shows at most.
const MOST_SIGNS := 2


static func sign_of(category: StringName) -> StringName:
	return SIGN_OF.get(category, StringName(String(category).get_slice("/", 0)))


## A category in words: “Tempo · more AP”.
static func category_text(category: StringName) -> String:
	var its: Dictionary = CATEGORIES[StringName(String(category).get_slice("/", 0))]
	var part: String = its.parts[StringName(String(category).get_slice("/", 1))]
	var name: String = SIGNS[sign_of(category)][0]
	return name if part == name.to_lower() else "%s · %s" % [name, part]


## A sign in words, as its tooltip and the legend say it.
static func sign_text(sign: StringName) -> String:
	return "%s: %s" % SIGNS[sign]


## The name of the picture of a sign (`UiTheme.icon`).
static func sign_icon(sign: StringName) -> String:
	return "category_%s" % sign


## `first` and behind it what `more` has whose sign is not there yet, `most` together. What only makes it stronger comes last.
static func joined(first: Array, more: Array, most := MOST_SIGNS) -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(first)
	var late := more.filter(func(c: StringName) -> bool: return sign_of(c) == &"stronger")
	for c: StringName in more.filter(func(c: StringName) -> bool: return sign_of(c) != &"stronger") + late:
		if out.size() < most and not out.any(func(o: StringName) -> bool: return sign_of(o) == sign_of(c)):
			out.append(c)
	return out


## The Speed an upgrade or a card brings, “+2 Speed”; "" for none.
static func speed_text(n: int) -> String:
	return "" if n == 0 else ("%+d Speed" % n).replace("-", "−")


## Include indirect Power loss and Copies lost with their Statue.
static func aim_outcome(before: NxUnit, after: NxUnit) -> String:
	if after.alive and before.hp == after.hp:
		return ""
	var stat := "Power" if before.statue else "HP"
	return "%s %d→%d%s" % [stat, before.hp, after.hp if after.alive else 0, "" if after.alive else " ✕"]


## The four words for a skill and their signs: the two attacks, every other card, and what is no card.
const WORDS := {&"strike": ["▲", "Strike"], &"surge": ["◆", "Surge"], &"skill": ["●", "Skill"], &"passive": ["○", "Passive"]}


static func skill_word(card: Dictionary) -> StringName:
	if card.get("basic", &"") == &"strike":
		return &"strike"
	if card.get("kind", &"") == &"surge":
		return &"surge"
	return &"passive" if card.get("kind", &"") == &"passive" else &"skill"


static func skill_mark(card: Dictionary) -> String:
	return WORDS[skill_word(card)][0]


## Sign and word: “◆ Surge”.
static func marked(word: StringName) -> String:
	return " ".join(WORDS[word])


static func skill_name(card: Dictionary) -> String:
	return skill_mark(card) + " " + card.name


## One line that says everything a skill does.
static func card_text(c: Dictionary, brief := false) -> String:
	if c.kind == &"passive":
		return "always, no card: " + gives_text(c)
	var parts := _card_parts(c, brief)
	for its: Dictionary in c.marked:
		parts.append("%s: %s" % [its.name, its.text])
	if c.price:
		parts.append("its Statue needs more than %d Power for it" % NxBattle.FALL_POWER)
	if c.basic == &"strike":
		parts.append("−%d Power on a Statue without a Copy" % NxBattle.EXPOSED_POWER)
	if int(c.get("speed", 0)) != 0:
		parts.append("%s for its monster" % speed_text(c.speed))
	return " · ".join(parts)


## What its kind, its squares and its numbers say.
static func _card_parts(c: Dictionary, brief: bool) -> Array[String]:
	var parts: Array[String] = ["%d AP" % c.cost]
	if int(c.get("uses", 0)) > 0:
		parts.append("once a battle" if int(c.uses) == 1 else "%d times a battle" % c.uses)
	var shape: String = shape_text(c.shape)
	var hurts := true                          # its damage and its push are said at the end, with its shape
	match c.kind:
		&"surge":
			var turns := 1 + NxMarks.has(c, "wait")
			parts.append("announced" if brief else "announced: acts at the start of %s, ends the turn" % ("its next turn" if turns == 1 else "the turn after its next one"))
		&"dash": parts.append("at once · %d squares" % c.reach)
		&"move":
			hurts = false
			parts.append("at once · its own Copy goes up to %d squares straight" % c.reach)
		&"terrain":
			hurts = false
			var block: bool = c.lays == &"block"
			parts.append("lays %s on %s%s" % ["a Block" if block else "a Flow the way it faces", shape, "" if block else ", under a monster too"])
		&"toll":
			hurts = false
			parts.append("at once · everywhere · pushes %d the way it faces" % c.push)
		&"flight": parts.append("at once · up to %d squares" % c.reach)
		&"stand": parts.append("itself · nothing moves it until its next turn, and its next skill in this turn goes out from its Statue")
		&"split": parts.append("itself · two Copies with %d HP and %s come in its place, on its square and one beside it · they act from the next round on and do not split" % [c.damage, "no Movement" if int(c.reach) == 0 else "%d Movement" % c.reach])
		&"quills": parts.append("itself · until its next turn an enemy Copy that runs or is moved onto one of the 4 squares around it takes %d damage, once a turn" % maxi(1, c.damage))
		&"grow": parts.append("itself · it gets %d HP and keeps it" % c.damage)
		&"tailwind": parts.append("itself · %d Movement more" % c.damage)
		_: parts.append("at once · changes places with the first other Copy there" if c.basic == &"swap" else "at once")
	if not hurts or c.kind in SELF_KINDS:
		return parts
	if c.damage > 0:
		parts.append(("%d damage to Copies" if c.kind == &"surge" else "%d damage") % c.damage)
		if c.kind == &"surge":
			parts.append("takes %d Power from a Statue" % maxi(NxBattle.HIT_POWER, int(c.hits)))
	if c.push != 0:
		parts.append(("pushes %d" if c.push > 0 else "pulls %d") % absi(int(c.push)))
	if not c.kind in NO_SHAPE:
		parts.append(shape)
	return parts


## What a stat or something for its Statue is called on the card of a body.
const GIVES := {"hp": "%d HP more", "ap": "%d AP more", "movement": "%d Movement more", "speed": "%d Speed more", "copies": "%d more Copy at one time",
	"copy_rounds": "a missing Copy comes %d round sooner", "power": "its Statue has %d Power more"}


## What a skill that is no card gives: stats, passives and what its Statue has by it.
static func gives_text(c: Dictionary) -> String:
	var parts: Array[String] = []
	for key: String in c.gives:
		parts.append(TRAITS[StringName(c.gives[key])][1] if key == "trait" else GIVES[key] % c.gives[key])
	return " · ".join(parts)


static func tamer_card_text(c: Dictionary) -> String:
	var where: String = TAMER_WHERE.get(c.shape, "a square")
	var flags: Array = c.get("flags", [])
	var text := String(c.kind)
	match c.kind:
		&"terrain":
			text = "Raises a Block on %s, where it is free." % where
			if c.damage > 0:
				text += " %d damage to every Copy next to it." % c.damage
		&"nudge":
			text = "Moves any Copy %d square%s the way you choose; what stands in its way is pushed on." % [c.push, "" if c.push == 1 else "s"]
		&"rally": text = "The Copy whose turn it is gets %d AP." % c.damage
		&"now": text = "%s at once%s, on Copies only: a Statue loses no Power." % ["Every announced attack of your Copies acts" if flags.has(&"all") else "The announced attack of an own Copy acts", (", with %d more damage" % c.damage) if c.damage > 0 else ""]
		&"break": text = "Breaks off %s%s." % ["every announced attack of the enemies" if flags.has(&"all") else "the announced attack of an enemy", (" and deals %d damage to its Copy" % c.damage) if c.damage > 0 else ""]
		&"bolt": text = "At the start of the linked Copy’s next turn, deal %d damage to Copies on %s. Bolt lapses if that Copy falls." % [c.damage, where]
		&"guard": text = "%s no damage until its next turn begins." % ("An own Copy takes" if c.shape == &"single" else "An own Copy and the own ones around it take")
		&"trade": text = "Two of your Copies change places."
		&"still": text = "Takes two uses. An enemy Copy sits out its next turn."
	for f in flags:
		if TAMER_FLAGS.has(f) and f != &"all":
			text += " " + TAMER_FLAGS[f]
	if int(c.get("uses", 1)) > 1:
		text += " %d times per battle." % c.uses
	return text
