class_name BattleTerms
extends RefCounted
## The words of the battle (docs/battle/battle.md): the shapes, what a skill or a tamer skill can do, the passives, and
## how a card is read. Whoever sends a fighter into a battle builds it with these words; which monster has which skill
## and passive is none of the battle's business.
##
## A card is a Dictionary {id, name, kind, cost, damage, push, shape, reach, lays, hits, also}, `own` on the skill only
## this monster has; a tamer card has {uses, flags} in place of the last two.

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
	&"cross": [Vector2i(2, 0), Vector2i(1, 0), Vector2i(3, 0), Vector2i(2, -1), Vector2i(2, 1)],
	&"block": [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1),
		Vector2i(3, -1), Vector2i(3, 0), Vector2i(3, 1)],
	&"ring": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)],
	&"ring2": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)],
	&"burst": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"circle": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"hammer": [Vector2i(1, 0), Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1)],
	&"claws": [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"cup": [Vector2i(3, 0), Vector2i(2, -1), Vector2i(2, 1)],
	&"bend": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(3, 1)],
	# of the hunters of Statues
	&"row": [Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1)],
	&"rows": [Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1), Vector2i(3, -1), Vector2i(3, 0), Vector2i(3, 1)],
	&"legs": [Vector2i(2, -1), Vector2i(2, 1), Vector2i(1, -2), Vector2i(1, 2)],
	&"alllegs": [Vector2i(2, -1), Vector2i(2, 1), Vector2i(1, -2), Vector2i(1, 2),
		Vector2i(-2, -1), Vector2i(-2, 1), Vector2i(-1, -2), Vector2i(-1, 2)],
	&"ray": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0)],
	&"wings": [Vector2i(1, -2), Vector2i(1, -1), Vector2i(1, 1), Vector2i(1, 2)],
	&"span": [Vector2i(1, -2), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2)],
	&"halo": [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)],
	&"moon": [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)],
	&"zigzag": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2)],
	&"longzigzag": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2), Vector2i(3, 2), Vector2i(3, 3)],
	&"spot": [Vector2i.ZERO],
	&"plus": [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)],
	&"broadside": [Vector2i(1, -1), Vector2i(1, 1), Vector2i(2, -1), Vector2i(2, 1)],
	&"longbroadside": [Vector2i(1, -1), Vector2i(1, 1), Vector2i(2, -1), Vector2i(2, 1), Vector2i(3, -1), Vector2i(3, 1)],
}
## The ladder of the shapes: the next wider shape of each, the same for every skill; a shape upgrade of a skill is one
## step on it. Every step holds the squares of the one before. Shapes without an entry are the widest.
const SHAPE_NEXT := {
	&"front": &"line2", &"line2": &"line3", &"arc": &"wide", &"wide": &"block",
	&"far": &"reach23", &"reach23": &"cross", &"ring": &"ring2", &"ring2": &"burst",
}
## How the shape of a basic skill grows in the one direction it has: every step holds the squares of the one before.
const GROWS := {
	&"long": {&"front": &"line2", &"line2": &"line3", &"far": &"reach23", &"reach23": &"reach234"},
	&"wide": {&"front": &"arc", &"arc": &"wide", &"wide": &"block", &"far": &"row", &"row": &"rows"},
	&"around": {&"front": &"ring", &"ring": &"ring2", &"ring2": &"burst", &"far": &"halo"},
}


## The next size of a shape in direction `way` (a basic skill without one grows wide); the largest stays as it is. `ladder`, and any shape
## but those of the basic skills: by its ladder.
static func grown(shape: StringName, way: StringName) -> StringName:
	if shape in BASIC_SHAPES and way != &"ladder":
		return GROWS[way if way != &"" else &"wide"].get(shape, shape)
	return SHAPE_NEXT.get(shape, SPECIAL_NEXT.get(shape, shape))


const BASIC_SHAPES: Array[StringName] = [&"front", &"line2", &"line3", &"arc", &"wide", &"block", &"ring", &"ring2", &"burst", &"far", &"reach23", &"reach234", &"row", &"rows", &"halo"]
## The larger form a special shape can have by an upgrade; no other skill climbs it.
const SPECIAL_NEXT := {
	&"claws": &"circle", &"row": &"rows", &"legs": &"alllegs", &"wings": &"span", &"halo": &"moon", &"zigzag": &"longzigzag",
	&"spot": &"plus", &"broadside": &"longbroadside",
}
## Announced attacks set on a square chosen on the board; they face nowhere.
const PICK_ALSO: Array[StringName] = [&"lob", &"lobany", &"geyser"]
## Skills a Copy uses on itself: they face nowhere and take no square. What they give is in `damage`.
const SELF_KINDS: Array[StringName] = [&"gather", &"grow", &"ward", &"tailwind", &"quicken",
	&"stoke", &"barb", &"quills", &"ebb", &"stand", &"split", &"nourish"]
## What a skill of the kind `aid` gives the own Copy it is aimed at (`also`); {d}: its `damage`.
const AIDS := {
	&"stoke": "its next Surge is {d} size larger", &"hp": "it gets {d} HP and keeps it",
	&"shield": "the next skill that strikes it deals nothing", &"pace": "it has {d} Movement more in its next turn",
	&"root": "nothing moves it until its next turn",
}
## Signature skills that are tricks and have a card (`NxBattle._trick`), and those among them without a shape.
const TRICK_BARE: Array[StringName] = [&"toll", &"slip", &"flight", &"wake"]
const TRICK_KINDS: Array[StringName] = [&"toll", &"slip", &"flight", &"wake", &"whirl", &"gate", &"swallow", &"gnaw", &"pool", &"snuff", &"burrow", &"walk"]
## Skills that have no shape to show.
const NO_SHAPE: Array[StringName] = [&"move", &"dash", &"leap", &"jump", &"tide", &"throw", &"drive", &"shed", &"castle", &"join", &"runner", &"exchange", &"usher", &"passive", &"burrow", &"walk"] + TRICK_BARE + SELF_KINDS + BOARD_KINDS
## Damage at once that takes its squares from what stands or lies on the board: the line between its Copy and its own
## others, every Flow, around the first Block ahead.
const BOARD_KINDS: Array[StringName] = [&"cord", &"flood", &"rockburst"]
## Skills that always go out from the Copy itself, whatever another skill (Runner) or passive (Roots) says.
const FROM_BODY: Array[StringName] = [&"dash", &"leap", &"jump", &"tide", &"throw", &"drive", &"shed", &"grip", &"blast", &"castle", &"join", &"runner", &"exchange", &"usher", &"burrow", &"walk", &"swallow", &"gnaw", &"pool", &"snuff", &"move"] + TRICK_BARE + SELF_KINDS + BOARD_KINDS
## Skills that take a square chosen on the board in place of a direction.
const PICK_KINDS: Array[StringName] = [&"join", &"runner", &"exchange", &"burrow", &"walk"]
## Tamer skills that act on an own Copy.
const TAMER_OWN: Array[StringName] = [&"nudge", &"rally", &"guard", &"trade", &"now"]
## The square a cup stands around: a Flow laid in a cup carries toward it.
const CUP_CENTRE := Vector2i(2, 0)
## What a shape takes, in words.
const SHAPE_NAMES := {
	&"front": "the square ahead", &"line2": "a line of 2", &"line3": "a line of 3", &"far": "the second square ahead",
	&"reach23": "the second and third square ahead", &"reach234": "the second to fourth square ahead", &"arc": "the 3 squares ahead", &"wide": "a block of 3 × 2 ahead",
	&"cross": "a cross, two squares ahead", &"block": "a block of 3 × 3 ahead",
	&"ring": "the 4 squares around", &"ring2": "2 squares in all 4 directions", &"burst": "every square within 2 steps",
	&"circle": "the 8 squares around", &"hammer": "the square ahead and the 3 behind it", &"claws": "the 4 squares on the diagonals",
	&"cup": "3 sides of the second square ahead, open toward the user", &"bend": "3 squares ahead and the one to the right of the last",
	&"row": "the 3 squares of the second row ahead", &"rows": "the 3 squares of the second row ahead and those of the third",
	&"legs": "2 ahead and 1 aside, 1 ahead and 2 aside, on both sides", &"alllegs": "2 squares one way and 1 aside, on every side",
	&"ray": "every square straight ahead", &"wings": "2 squares on each side of the square ahead", &"span": "the square ahead and 2 on each side of it",
	&"halo": "the second square in all 4 directions", &"moon": "the 8 squares exactly 2 steps away",
	&"zigzag": "ahead, right, ahead, right", &"longzigzag": "ahead, right, ahead, right, ahead, right",
	&"spot": "one square", &"plus": "one square and the 4 around it",
	&"broadside": "both sides of the next 2 squares ahead", &"longbroadside": "both sides of the next 3 squares ahead",
}
## The short name of a shape, shown with its picture.
const SHAPE_TITLES := {
	&"front": "Jab", &"line2": "Lance", &"line3": "Pike", &"arc": "Sweep", &"wide": "Swath", &"block": "Flood",
	&"far": "Shot", &"reach23": "Volley", &"reach234": "Long Volley", &"cross": "Cross", &"ring": "Ring", &"ring2": "Star", &"burst": "Burst",
	&"circle": "Circle", &"hammer": "Hammer", &"claws": "Claws", &"cup": "Cup", &"bend": "Hook",
	&"row": "Fence", &"rows": "Deep Fence", &"legs": "Feelers", &"alllegs": "Legs", &"ray": "Ray", &"wings": "Wings", &"span": "Span",
	&"halo": "Halo", &"moon": "Moon", &"zigzag": "Zigzag", &"longzigzag": "Long Zigzag", &"spot": "Spot", &"plus": "Plus",
	&"broadside": "Broadside", &"longbroadside": "Long Broadside",
}
## A shape by its name and what it takes: “Sweep (the 3 squares ahead)”.
static func shape_text(shape: StringName) -> String:
	if not SHAPE_TITLES.has(shape):
		return String(shape)
	return "%s (%s)" % [SHAPE_TITLES[shape], SHAPE_NAMES[shape]]


## Shapes that push away from the user in every direction; all others push the way the skill faces. A square on
## a diagonal has no such direction: who stands there is struck and not moved.
const OUTWARD: Array[StringName] = [&"ring", &"ring2", &"burst", &"circle", &"claws", &"alllegs", &"halo", &"moon"]

## What a skill may do besides: name → what the card says.
const ALSO := {
	&"fromstatue": "its next skill in this turn goes out from its Statue",
	&"rise": "once it has acted, the next Surge of its Copy is 1 size larger; this does not add up",
	&"quickens": "as it is announced its Copy gets 10 Speed for the next round",
	&"shroud": "as it is announced its Copy is covered: the next skill that strikes it deals nothing",
	&"share": "what it gives its Copy, the own Copies beside it get too",
	&"flowfar": "its Flows reach 1 square further than its shape",
	&"sharper": "who runs or is moved into it while it waits takes 1 more damage",
	&"rootfast": "then nothing moves its Copy until its next turn",
	&"lead": "then the nearest other own Copy has 1 Movement more in its next turn",
	&"tow": "takes hold of the first enemy Copy it strikes: it comes along on every step of this turn",
	&"trade": "then its Copy changes places with the enemy Copy it struck on the square ahead",
	&"riposte": "while it waits, an enemy Copy that runs or is moved into its squares takes 1 damage, once a turn",
	&"sap": "as it is announced its Copy gets 1 HP and keeps it, 2 at most",
	&"cover": "as it is announced it lays a Block on a side of its Copy you choose",
	&"cover2": "as it is announced it lays a Block on a side of its Copy you choose, and one on the side across",
	&"follow": "its Copy follows",
	&"toward": "the Flow carries toward its Copy",
	&"glide": "then its Copy has 1 Movement more",
	&"moat": "around its Statue, not its Copy",
	&"flowunder": "leaves a Flow under who it pulled, the way it was pulled",
	&"hold": "an enemy Copy it strikes cannot step in its next turn",
	&"block": "leaves a Block on every free square it took",
	&"flow": "leaves a Flow toward its Copy on the squares it took",
	&"gather": "its Copy has 2 AP more in the turn it acts",
	&"rouse": "its Copy has 1 AP more in the turn it acts",
	&"flowon": "leaves a Flow the way it faces on the squares it took",
	&"embers": "1 more damage once an own Copy has fallen in this battle",
	&"held": "1 more damage to who is held already",
	&"through": "strikes everyone in its way and stops on the last free square",
	&"onward": "runs on over who falls",
	&"back": "then runs back to where it began",
	&"veer": "after it has struck an enemy Copy it has 1 free step",
	&"ward": "then the next skill that strikes its Copy deals nothing",
	&"pyre": "around every own Copy and hurts nobody of its own side; then all own Copies fall",
	&"fury": "if it fells an enemy Copy, its Copy has an extra turn at the end of the round",
	&"swallow": "swallows the first enemy Copy struck that has 2 HP or less: it comes back when its Copy falls, after 3 rounds at the latest",
	&"twice": "may be used twice in a turn, the second time for 0 AP",
	&"pilfer": "steals 1 AP of the next turn of who it strikes, 1 a turn at most",
	&"flarefall": "who falls by it hurts the enemies on the 4 squares around for 1",
	&"chain": "jumps on to the nearest other enemy Copy within 2 squares of who it struck, for 1 damage",
	&"wallin": "leaves a Block behind who it strikes, if that square is free",
	&"both": "acts ahead of its Copy and behind it",
	&"switch": "then its Copy changes places with the nearest own Copy",
	&"early": "costs 1 AP less while its Copy acts first in the round, never less than 1",
	&"firm": "nothing turns it or breaks it off",
	&"bigger": "1 more damage to who has more HP than its Copy",
	&"advance": "then its Copy stands on the furthest free square of it, straight ahead if it can",
	&"home": "then its Copy returns to the first free square beside its Statue",
	&"reverse": "the waiting attack of who it strikes faces the other way",
	&"hasten": "then its Copy has 10 Speed more in the next round",
	&"undertow": "leaves a Flow under who it strikes, toward the nearest edge",
	&"slow": "who it strikes has 10 Speed less in the next round",
	&"triumph": "if it takes Power from a Statue, its Copy has 2 AP more in the turn it acts",
	&"late": "faces the way its side says as it acts, not before; until then all four ways are marked",
	&"column": "passes Blocks and its own side, unhurt, and only then takes its squares",
	&"river": "a Flow in its way sends it on the way it carries, and takes nothing off its length",
	&"conduct": "runs on through everyone who stands side by side with who it strikes, Statues too",
	&"shrapnel": "a Block in it bursts and strikes the 4 squares around it too",
	&"host": "goes out from every own Copy at once",
	&"twin": "goes out from its Copy and from its Statue at once",
	&"lob": "on any square exactly {n} steps away",
	&"lobany": "on any square 2 to {n} steps away",
	&"geyser": "on a Flow you choose, {n} steps away at most",
	&"sail": "as it acts its Copy first sails between them, as far as the way is free",
	&"stoop": "as it acts its Copy first leaps over everything onto the furthest free square within {n} ahead",
	&"steady": "1 size larger if its Copy has not stepped in the turn it is announced",
	&"strider": "Movement pays for it before AP, as for a step",
	&"omen": "stays on its squares, wherever its Copy goes",
	&"reel": "as it is announced it pulls every enemy Copy in it 1 closer",
	&"clutch": "as it is announced, enemy Copies in it cannot step in their next turn",
	&"turnround": "as it is announced, the waiting attack of every enemy Copy in it turns round",
	&"shake": "as it is announced it pushes every enemy Copy beside its Copy 2 away",
	&"afterstep": "after it is announced its Copy may take 1 free step, and the squares go with it",
	&"splash": "a light mark on the 4 squares around: 1 damage to a Copy, no Power from a Statue",
	&"pincer": "takes 1 Power more from a Statue that another own Copy stands on or beside",
	&"breed": "if it fells an enemy Copy, its Statue calls a Copy it misses at once",
	&"breednow": "if it fells an enemy Copy, its Statue calls a Copy it misses at once, and that one takes a turn at the end of the round, in which it announces nothing",
	&"homeward": "then its Copy returns to the first free square beside its Statue, and the next skill that strikes it deals nothing",
	&"spreads": "each time it is used it is 1 size larger for the rest of the battle",
	&"rubble": "enemies on the 4 squares around the one it falls on take 1 damage too",
	&"runs": "1 more damage if it ran before it struck",
	&"unseen": "1 more damage to who has an attack waiting that does not hold its Copy",
	&"halve": "half the HP its target has left in place of 1 damage, rounded up",
	&"vise": "half the HP its target has left in place of 1 damage, rounded up, and its target cannot step in its next turn",
	&"crossed": "on the diagonals too",
	&"cloud": "around every own Copy, and it hurts enemies alone",
	&"cloud2": "around every own Copy and its Statue, and it hurts enemies alone",
	&"patient": "costs 1 AP less while its Copy has not stepped in this turn, never less than 1",
	&"carries": "then the Flow carries who it struck",
	&"mire": "who it strikes cannot step in its next turn",
	&"giant": "1 more damage for each HP the target has more than its Copy, 3 at most",
	&"swept": "1 more damage to who was pushed, pulled or carried since its last turn began",
	&"wallall": "leaves a Block on every free side of who it strikes",
	&"chainall": "jumps on to every other enemy Copy within 2 squares of who it struck, for 1 damage",
	&"closed": "1 more damage if another side of the target is closed by the edge, a Block or a Copy",
	&"gate": "goes out from its Statue",
	&"gate2": "goes out from its Statue and from its Copy",
	&"distant": "1 more damage if the target is 3 squares away or more",
}

## What a skill does besides in words; `n`: its reach, where the words name it.
static func also_text(word: StringName, n := 0) -> String:
	return String(ALSO[word]).replace("{n}", str(n))


## Everything a card does besides: by itself and by what its upgrades have added (`twists`).
static func also_texts(c: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for word: StringName in [c.get("also", &"")] + c.get("twists", []):
		if ALSO.has(word):
			var text := also_text(word, int(c.reach))
			out.append(text.replace("1 more damage", "1 damage") if int(c.damage) == 0 else text)      # without that it deals none
	return out


## Passives of a monster: name → [shown name, what it does]. The first of a Kin, its masteries, and some of the pool.
const TRAITS := {
	&"updraft": ["Updraft", "once a battle, after it has announced an attack, it has 1 free step"],
	&"runfirst": ["Run-up", "its first run in a battle goes up to 2 squares further"],
	&"smooth": ["Smooth", "its steps go over an own Copy in the way"],
	&"deepsoil": ["Deep Soil", "nothing moves it while it stands on its Statue"],
	&"firstspark": ["First Spark", "the first Strike or Surge of its first Copy is 1 size larger"],
	&"breeze": ["Breeze", "each of its Copies has 1 Movement more in its first turn"],
	&"wetfeet": ["Wet Feet", "has 1 Movement more in a turn it begins on a Flow"],
	&"cairn": ["Cairn", "with every new Copy a Block comes on a free square beside its Statue"],
	&"sapling": ["Sapling", "every Copy of it after the first comes with 1 HP more"],
	&"burrs": ["Burrs", "once a battle, as it announces an attack: until its next turn an enemy that comes onto a square beside it takes 1 damage"],
	&"warmup": ["Static", "has 20 Speed more in round 2"],
	&"dusk": ["Dusk", "every Copy of it after the first comes with Cover: the next skill that strikes it deals nothing"],
	&"opensky": ["Open Sky", "its steps go over who or what stands in the way, Blocks too"],
	&"ghostwalk": ["Ghost Walk", "its steps go through who stands in the way onto the square behind"],
	&"irongarden": ["Iron Garden", "its Thorns never end"],
	&"stormspeed": ["Storm Front", "has 20 Speed more in every round"],
	&"shareddark": ["Shared Dark", "the own Copies beside it get its Cover too"],
	&"rubbled": ["Rubble", "a Block its attack breaks deals 1 damage to who stands on the 4 squares around it, itself apart"],
	&"flowstep": ["Flow Step", "a normal step ignores Flows, but they still carry it at the start of its turn or when pushed"],
	&"heavy": ["Heavy", "nothing moves it: no push, no pull, no Flow"],
	&"braced": ["Braced", "while its own announced attack waits, nothing deals it damage"],
	&"aloft": ["Aloft", "cannot be held, a Flow does not carry it, a step it pays for carries one square further, if it wants, and its steps go over who stands in the way"],
	&"runup": ["Run-up", "its rushes go 1 square further, those at once and the announced ones"],
	&"flyby": ["Fly-by", "after its first skill at once on an enemy Copy in a turn it has 1 free step"],
	&"planted": ["Rooted Weight", "after a turn in which it has stepped 1 square at most it has 1 AP more in its next turn"],
	&"roots": ["Roots", "once a turn a Kin skill with no enemy in reach goes out from its Statue if it reaches an enemy Copy or, with a Strike, an exposed Statue"],
	&"brood": ["Brood", "a new Copy comes on the square where one of them fell, if that is free"],
	&"pursuit": ["Pursuit", "the first time in a turn that a skill at once of it moves an enemy Copy it has 1 free step"],
	&"suction": ["Suction", "an enemy Copy on the 4 squares around it pays 1 more for a step"],
	&"burstout": ["Burst Out", "when a Copy of it is given up, enemy Copies on the 4 squares around take 1 damage and everything there is pushed 2 outward"],
	&"veil": ["Veil", "its Copies take no damage in round 1; they can be moved"],
	&"veilcall": ["Late Veil", "a Copy of it takes no damage in the round it is called in"],
	&"ashes": ["Ashes", "its Statue: when its Copy falls, every other own Copy has 1 AP more in its next turn; without another the next it calls has it"],
	&"retaliation": ["Retaliation", "its Statue: when an enemy announces an attack on it, its Copies have 1 AP more in their next turn, however many attacks it is"],
	&"bodyguard": ["Bodyguard", "its Statue: an own Copy on it or beside it falls in place of the Power an announced attack would take"],
	&"splinter": ["Splinter", "its Statue: when an enemy announces an attack on it, everything on the 4 squares around it is pushed 1 outward"],
	&"farcall": ["Far Call", "its Statue: a Copy comes on the free square within 2 steps that lies nearest to an enemy Statue"],
	&"lastcall": ["Last Call", "its Statue: when an enemy announces an attack on it, it calls a Copy it misses at once, and that Copy takes a turn at the end of the round, in which it announces nothing"],
	&"freshcall": ["Fresh Call", "its Statue: a new Copy has 1 AP more in its first turn"],
	&"wrath": ["Wrath", "its Statue: while an enemy's announced attack holds it, its Copies deal 2 more damage"],
	&"bodiless": ["Bodiless", "takes no damage from the skills of the Copies of its own side"],
	&"bloodscent": ["Blood Scent", "its skills deal double damage to a Copy that has already lost HP"],
	&"grip": ["Barbed Grip", "an enemy Copy that a skill at once of it pulls takes 1 damage"],
	&"juggernaut": ["Juggernaut", "its skills push and pull 1 square further; an enemy Copy that one at once moves takes 1 damage"],
	&"stubborn": ["Stubborn", "after it was pushed, pulled or carried, it has 1 AP more in its next turn"],
	&"raptor": ["Raptor", "every 2 squares it moves by itself in its turn, by steps or in a run, give it 1 AP, 3 at most"],
	&"evasive": ["Evasive", "skills that act at once deal it no damage"],
	&"steadfast": ["Steadfast", "announced attacks deal it no damage"],
	&"relentless": ["Relentless", "may use each of its skills twice in a turn"],
	&"stride": ["Long Stride", "a step it pays for carries up to two squares further, if it wants"],
	&"sure": ["Surefooted", "a Flow does not carry it"],
	&"eager": ["Eager", "each of its Copies has 2 AP more in its first turn"],
	&"fixedpoint": ["Fixed Point", "who its skills at once strike: its waiting attack stays on the squares it holds, wherever its Copy goes; a rush is not held"],
	&"monolith": ["Monolith", "after a turn in which it has stepped 1 square at most it takes 2 less damage until its next turn"],
	&"sting": ["Last Sting", "an enemy Copy whose skill fells it falls with it"],
	&"hunt": ["Hunt", "when an enemy Copy falls by a skill at once of it, it has all its AP again and may use every skill again"],
	&"firstblow": ["First Blow", "when it acts first in the round it has another turn at the end of it, in which it announces nothing"],
	&"reserve": ["Reserve", "AP it has left at the end of its turn are there in its next one, 4 at most"],
	&"restless": ["Restless", "may use its own card twice in a turn"],
	&"overgrowth": ["Wild Growth", "its own card grows for all its Copies at once, those that come later too"],
	&"flutter": ["Flutter", "after it has announced an attack it has 1 free step, and the squares go with it"],
	&"flutter2": ["Long Flutter", "Flutter gives 2 free steps"],
	&"petalveil": ["Petal Veil", "after it has announced an attack, nothing moves it until its next turn and the next skill that strikes it deals nothing"],
	&"chorus": ["Loud Chorus", "has 5 Speed more for each other own Copy on the board, as a round begins"],
	&"choir": ["Close Choir", "has 2 AP more in a turn that begins beside another own Copy"],
	&"supple": ["Supple", "after it was pushed, pulled or carried, it has 2 AP and 2 Movement more in its next turn"],
	&"flowfed": ["Flow Fed", "a Flow does not carry it, and it has 2 AP more in a turn it begins on one"],
	&"bouldered": ["Boulder Shell", "nothing moves it while it stands beside a Block"],
	&"boulderskin": ["Boulder Skin", "takes 1 less damage while it stands beside a Block"],
	&"pearl": ["Pearl Bed", "has 1 AP more in a turn that begins on or beside its Statue"],
	&"pearl2": ["Wide Pearl Bed", "for Pearl Bed 2 squares from its Statue are near enough"],
	&"clamshut": ["Shut Tight", "takes no damage on or beside its Statue"],
	&"firststep": ["First Breeze", "its first step in a turn is free"],
	&"firststep2": ["Second Breeze", "its second step in a turn is free too"],
	&"riptide": ["Riptide", "the first skill in a turn with which it moves an enemy Copy gives it 2 Movement"],
	&"riptide2": ["Endless Riptide", "Riptide works with every skill of a turn, not the first alone"],
	&"feast": ["Feast", "has 1 HP and 1 AP more for good for each enemy Copy it fells, three times at most"],
	&"plate": ["Bronze Plate", "the first skill that strikes it in a round deals nothing"],
	&"plateshare": ["Shared Plate", "Bronze Plate covers the own Copies beside it at the start of the round too"],
	&"ringing": ["Ringing Bronze", "an enemy whose blow its plate has taken has 2 AP less in its next turn"],
	&"slipstream": ["Slipstream", "has 1 AP more once it has moved 2 squares by itself in its turn, by steps or in a run"],
	&"slipstream2": ["Long Slipstream", "Slipstream gives another AP after 4 squares"],
	&"mistbody": ["Mist Body", "once Slipstream has given it AP it takes no damage until its next turn"],
	&"dowry": ["Dowry", "comes with 1 HP more for each Flow on the board, 3 at most"],
	&"longveil": ["Long Veil", "its first step in a turn leaves a Flow behind it, the way it went"],
	&"flowspeed": ["Fast Water", "has 10 Speed more for each Flow on the board as a round begins, 50 at most"],
	&"nightbloom": ["Night Bloom", "has 1 AP more in every turn from round 3 on"],
	&"nightdrift": ["Night Air", "Night Bloom gives 1 Movement in every turn too"],
	&"earlydusk": ["Early Dusk", "Night Bloom begins in round 2 and gives 2 AP"],
	&"mourning": ["Mourning", "has 1 HP more each time another Copy falls, of whichever side, 3 at most"],
	&"wake": ["Wake", "Mourning gives 1 AP in its next turn too"],
	&"mournall": ["Long Memory", "a new Copy has 1 HP more for each Copy that has fallen in this battle, 3 at most"],
	&"carrion": ["Carrion", "has 1 AP more in every turn once an own Copy has fallen in this battle"],
	&"carrion2": ["Rich Carrion", "Carrion gives 2 AP once two Copies have fallen"],
	&"carrionfeast": ["Carrion Feast", "enemy Copies that have fallen count for Carrion too, and it gives 1 AP more once enough have"],
	&"ironmane": ["Iron Mane", "takes 1 less damage while an enemy Copy stands beside it"],
	&"manehold": ["Bristling Mane", "is not moved more than 1 square while an enemy Copy stands beside it"],
	&"bloodup": ["Blood Up", "has 2 AP more in a turn that begins beside an enemy Copy"],
	&"pride": ["Pride", "Iron Mane takes 2 off a blow, and works for the own Copies beside it too"],
	&"ironskin": ["Iron Scales", "no blow takes more than 1 HP from it"],
	&"onrush": ["Onrush", "has 2 Movement and 1 AP more in its next turn for each blow"],
	&"bankedheat": ["Heavy Hearth", "as it announces an attack, nothing moves it until its next turn"],
	&"kilnwall": ["Kiln Wall", "as it announces an attack, it takes 1 less damage until its next turn"],
	&"everhot": ["Furnace Heart", "the first Surge of each of its Copies is 2 sizes larger"],
	&"strongback": ["Bear Strength", "has 1 AP more in a turn it begins with 3 HP or more"],
	&"bearstand": ["Broad Back", "is not moved more than 1 square while it has 3 HP or more"],
	&"greatbear": ["Great Bear", "has another 2 AP in a turn it begins with 6 HP or more"],
	&"longsleep": ["Long Sleep", "has 1 HP more after a turn in which it neither steps nor uses a skill, three times at most"],
	&"overgrown": ["Overgrowth", "has 1 HP more in each round after the one it came in, 3 at most"],
	&"idlemoss": ["Patient Moss", "has 1 HP more after a turn in which it has stepped 1 square at most, 3 at most"],
	&"oldidol": ["Old Idol", "has 2 AP more in every turn once Overgrowth has given it 3 HP"],
	&"oldmoss": ["Old Moss", "a new Copy comes with the HP that Overgrowth would have given it since round 1"],
	&"uncoil": ["Uncoiling", "has 2 Movement more each time its announced attack has acted"],
	&"uncoilpush": ["Sudden Uncoiling", "when its announced attack has acted, everything on the 4 squares around it is pushed 1 outward"],
	&"uncoilap": ["Spring Coil", "has 2 AP more in the turn after its announced attack has acted"],
	&"prowl": ["Unseen", "its steps are free while no enemy Copy stands within 3 squares"],
	&"prowlnear": ["Deep Shadow", "Unseen ends only with an enemy Copy within 2 squares"],
	&"ambush": ["Ambush", "has 2 AP more in a turn that begins with no enemy Copy within 2 squares"],
	&"lastember": ["Last Ember", "has 2 Movement more in a turn it begins with 1 HP"],
	&"emberspeed": ["Flaring Ember", "has 10 Speed more in a round it begins with 1 HP"],
	&"emberlarge": ["Funeral Fire", "its Surge is 2 sizes larger while it has 1 HP"],
	&"undying": ["Undying Coals", "the first blow that would fell it leaves it 1 HP, once for each Copy"],
	&"slide": ["Water Slide", "has 1 Movement more each time a Flow carries it"],
	&"longslide": ["Long Slide", "a Flow carries it 2 squares"],
	&"riverborn": ["River Born", "has 2 AP more in its next turn after a Flow has carried it, once a turn"],
	&"slickfur": ["Slick Fur", "after a Flow has carried it, it takes no damage until its next turn"],
	&"anchored": ["Anchored", "after a turn without a step nothing moves it until its next turn"],
	&"trample": ["Walking Crag", "a step against a Copy or a Block pushes it on 1 square"],
	&"seedflight": ["Seed Flight", "a Copy called after the start comes with 2 Movement more"],
	&"strucktree": ["Struck Tree", "has 1 AP more in every turn for each blow that took HP from it, 2 at most"],
	&"struckspeed": ["Live Wood", "a blow that gives it AP gives it 10 Speed in the next round too"],
	&"strucklarge": ["Forked Crown", "a blow that gives it AP makes its Surge 1 size larger for the battle too"],
	&"stillmind": ["Still Mind", "has 10 Speed more in the round after a turn without a step"],
	&"stillguard": ["Empty Mind", "after a turn without a step the next skill that strikes it deals nothing"],
	&"insight": ["Sudden Insight", "has 2 AP more in the turn after one without a step"],
	&"stormfront": ["Storm Front", "has 1 AP more in a turn that comes before those of all enemy Copies in the round"],
	&"stormwing": ["Tail Storm", "Storm Front gives 1 Movement too"],
	&"stormeye": ["Eye of the Storm", "when Storm Front gives it AP, it takes no damage until its next turn"],
	&"deepwell": ["Deep Well", "AP it has left at the end of its turn are there in its next one, 2 at most"],
	&"wellspring": ["Wellspring", "has 1 AP more in the first turn of each of its Copies"],
	&"wellhp": ["Swelling Water", "has 1 HP more each time Deep Well keeps AP, 3 at most"],
	&"sharedwell": ["Shared Well", "the other own Copies have the AP that Deep Well keeps in their next turn too"],
	&"glide": ["Gale Glide", "each AP it has left at the end of its turn becomes 1 Movement in its next turn"],
	&"tailfeathers": ["Gathered Wind", "has 10 Speed more in a round after a turn in which it left Movement unused"],
	&"paperkite": ["Spread Skin", "Movement it left unused in its turn stands in for HP: a blow takes 1 of it in place of each"],
	# signature skills that are tricks, their upgrades and masteries
	&"grasp": ["Abyssal Grasp", "as it announces an attack, every enemy Copy on 2 squares in all 4 directions is pulled 1 toward it"],
	&"grasp3": ["Long Arms", "Abyssal Grasp reaches 3 squares in all 4 directions and pulls 2"],
	&"graspap": ["Dark Feast", "if Abyssal Grasp pulls anyone, it has 1 AP more in its next turn"],
	&"grasphold": ["Crushing Arms", "who Abyssal Grasp pulls cannot step in its next turn"],
	&"tigerpounce": ["Tiger Pounce", "just before its attack acts it leaps 1 square the way it faces, if that is free"],
	&"tigerpounce2": ["Far Spring", "Tiger Pounce leaps up to 2 squares"],
	&"tigerpouncefree": ["Fresh Prey", "after its attack has acted, three steps in that turn are free"],
	&"tigerpounceover": ["Over Their Heads", "Tiger Pounce leaps up to 3 squares, over who stands in the way"],
	&"tollspare": ["Known Bell", "Toll does not move its own side"],
	&"tollpin": ["Stunning Toll", "an enemy Copy that Toll strikes cannot step in its next turn"],
	&"slipstep": ["Light Paws", "after Slip Past one step is free"],
	&"hamstring": ["Hamstring", "an enemy Copy it slips past cannot step in its next turn, and it steals 1 AP of that turn"],
	&"halfturn": ["Full Swing", "Tail Whirl carries half a turn round, to the other side, and an enemy Copy it moves cannot step in its next turn"],
	&"dizzy": ["Dizzying Tail", "the waiting attack of an enemy that Tail Whirl moves turns with it"],
	&"snap": ["Lure Light", "an enemy Copy that comes onto one of the 4 squares around it cannot step in its next turn"],
	&"snapwide": ["Bright Lure", "Lure Light works on the 8 squares around it"],
	&"snapslow": ["Cold Light", "who Lure Light holds has 10 Speed less in the next round"],
	&"jaws": ["Waiting Jaws", "its skills deal 3 more damage to who cannot step"],
	&"drown": ["Drowning Pond", "an enemy Copy that a Flow carries takes 1 damage and cannot step in its next turn"],
	&"sandward": ["Sand Coat", "after Sand Dive the next skill that strikes its Copy deals nothing"],
	&"quicksand": ["Quicksand", "enemy Copies on the 4 squares around where Sand Dive comes up cannot step in their next turn"],
	&"echo": ["Echo", "once its attack has acted it waits a second time, while its Copy has its turn, and acts again at the start of the next one"],
	&"echowide": ["Rising Echo", "the echo is 1 size larger"],
	&"echo2": ["Twice Echoed", "its attack echoes twice"],
	&"flightpush": ["Beating Wings", "Moth Flight pushes the enemies in the way on"],
	&"flighthaste": ["Swift Dusk", "who Moth Flight moves has 20 Speed more in the next round"],
	&"haze": ["Heat Haze", "as it announces an attack, every enemy Copy in its squares has 1 AP less in its next turn, 1 a turn at most"],
	&"hazewide": ["Wide Haze", "Heat Haze takes the squares of the next larger shape too"],
	&"hazegain": ["Drinking Flame", "what Heat Haze takes, its Copy has more in its next turn, 3 AP at most"],
	&"pyre": ["Ember Pyre", "when an enemy’s skill fells it while its attack waits, that attack acts at once"],
	&"pyrewide": ["Bright Pyre", "an attack that acts by Ember Pyre is 1 size larger"],
	&"blind": ["Blinding Flash", "its Surge has a light mark on a second square you choose, 2 squares from its shape at most: 1 damage to a Copy; as it announces, an enemy Copy there cannot step in its next turn"],
	&"blindslow": ["Dazed", "who Blinding Flash holds has 10 Speed less in the next round"],
	&"blindall": ["White Sky", "Blinding Flash works in all squares of its Surge"],
	&"farfork": ["Far Fork", "the light mark of its Surge may lie 3 squares from its shape"],
	&"sown": ["Wind Sown", "once its attack has acted, its Statue calls a missing Copy onto a free square the attack took"],
	&"sownap": ["Strong Seed", "a Copy called by Wind Sown has 1 AP more in its first turn"],
	&"sownall": ["Many Seeds", "Wind Sown calls every missing Copy"],
	&"gatepin": ["Shut Out", "an enemy Copy that Gate Slam strikes cannot step in its next turn"],
	&"fairyring": ["Fairy Ring", "while its attack waits, the 4 squares around its Statue are a light mark too: 1 damage to an enemy Copy"],
	&"fairyring2": ["Wide Fairy Ring", "Fairy Ring takes 2 squares in all 4 directions around its Statue"],
	&"ringhold": ["Sleeping Spores", "an enemy Copy that Fairy Ring strikes cannot step in its next turn"],
	&"bewitch": ["Bewitch", "an enemy Copy it changes places with cannot step in its next turn"],
	&"witchstep": ["Fox Steps", "after it has changed places with an enemy, one step is free"],
	&"witchsteal": ["Sly Paws", "Bewitch steals 1 AP of the next turn too"],
	&"witchturn": ["Fox Mask", "the waiting attack of an enemy it changes places with turns round"],
	&"digest": ["Digest", "while it has somebody swallowed, it has 2 AP more in each turn"],
	&"thread": ["Silk Thread", "once a battle, a Copy that would fall to an enemy’s skill is back beside its Statue with 1 HP"],
	&"threadap": ["Taut Thread", "who Silk Thread saves has 1 AP more in its next turn"],
	&"thread2": ["Second Thread", "Silk Thread saves twice a battle"],
	&"threadhold": ["Web Anchor", "whose skill Silk Thread saves from takes 1 damage and cannot step in its next turn"],
	&"static": ["Static Scales", "an enemy Copy whose skill at once strikes it loses the AP it has left"],
	&"staticslow": ["Numbing Scales", "who Static Scales strikes back at has 10 Speed less in the next round"],
	&"staticdeep": ["Deep Shock", "who Static Scales strikes back at has 1 AP less in its next turn too"],
	&"staticwide": ["Live Field", "Static Scales guard the own Copies on the 4 squares around it too"],
	&"impale": ["Impale", "an enemy Copy that steps out of the squares of its waiting attack is cut like one that runs in: 1 damage, once a turn"],
	&"impalehold": ["Barbed Thorns", "who is cut by its waiting attack cannot step in its next turn"],
	&"larder": ["Butcher Bird", "for each enemy Copy its attack fells it has 2 AP more in its next turn"],
	&"ball": ["Ball Lightning", "its Surge has a light mark on a second square you choose, 2 squares from its shape at most: 1 damage to a Copy; once it has acted, its Copy stands there, if that is free"],
	&"ballpush": ["Thunderclap", "where Ball Lightning lands, everything on the 4 squares around is pushed 1 outward"],
	&"ballward": ["Bright Core", "after Ball Lightning its Copy takes no damage until its next turn"],
	&"gnawap": ["Hungry Jaws", "a Block it eats gives 1 AP in this turn too"],
	&"mound": ["Burrow Brood", "where it eats a Block, its Statue calls a missing Copy"],
	&"shock": ["Shock Wave", "as it announces an attack, everything on the 4 squares around it is pushed 1 outward"],
	&"shock2": ["Heavy Beat", "Shock Wave pushes 2"],
	&"shockslow": ["Deafening Beat", "enemy Copies that Shock Wave strikes have 10 Speed less in the next round"],
	&"shockstatue": ["Answering Drum", "Shock Wave pushes the enemy Copies around its Statue too"],
	&"rapids": ["Rapids", "a Flow carries enemy Copies 1 square further"],
	&"twopools": ["Second Well", "Whirlpool lies around its Statue too"],
	&"relight": ["Relight", "after Snuff Out every Copy its Statue misses comes at the start of the next round"],
}
## What the marks of a basic skill say on its card (`NxMarks`), in this order: a word → its line for any skill, or for one: `strike`, `surge`,
## `push`, `pull`, `move`. {n}: how much · {s}: an s for more than one · {times}: so often a battle. A line has 72 characters at most.
const MARKS := {
	"relay": "once more this turn, from another own Copy, for its AP again",
	"again": "twice a turn, each time for its AP",
	"run": "first runs up to {n} straight, until it reaches an enemy",
	"over": "runs over who stands in its way",
	"rooted": {"move": "may begin at its Statue", "": "from its Statue, if it reaches no enemy from its own square"},
	"rooted2": "from its Statue or an own Copy, if it reaches no enemy from its square",
	"passage": "once a battle it may begin at its Statue",
	"join": "or goes beside another own Copy",
	"barge": "pushes who stands in its way 1 and goes on",
	"castle": "who stands in its way goes to where it began",
	"through": "goes through others",
	"vault": "goes over others and Blocks",
	"ride": "a Flow on its way carries it and does not end it",
	"tow": "who stands behind it comes along",
	"ram": "pushes who stands ahead at the end {n}",
	"shed": "leaves a Block where it began",
	"first": "the first one only",
	"rush": "as it acts it first runs up to {n} straight, until it reaches someone",
	"throw": "throws it behind itself",
	"behind": "the pulled one lands behind it",
	"trade": {"pull": "then changes places with it", "surge": "changes places with the first it hits", "": "changes places with who it hits"},
	"follow": {"surge": "goes after who it pushed, or 1 ahead if nobody is there", "": "goes after who it pushed"},
	"back": "goes {n} back and takes the pulled one along",
	"flow": {"move": "leaves {n} Flow{s} from where it began", "surge": "once it has acted: Flows on its squares", "pull": "leaves {n} Flow{s} under who it pulled, toward itself", "": "leaves {n} Flow{s} under who it hit, the way it faces"},
	"nail": "a waiting attack of who it hits stays on its squares",
	"gather": "the first own Copy ahead comes up to it",
	"wall": {"surge": "on announcing: {n} Block{s} beside its Copy", "": "leaves {n} Block{s} beside the square it stood on"},
	"thorns": "until its next turn: {n} dmg to enemies that come beside it",
	"barbs": "1 dmg to enemies that come into its squares while it waits",
	"hp": "{times}: +{n} HP for its Copy",
	"hpshare": "own Copies beside it get that HP too",
	"cover": "{times}: the next skill that hits it deals nothing",
	"stoke": "its next Strike or Surge: {n} size{s} larger",
	"haste": "+{n} Speed next round",
	"hasteshare": "own Copies beside it get that Speed too",
	"gain": {"surge": "+{n} AP in the turn it acts", "": "+{n} AP next turn"},
	"root": "nothing moves it until its next turn",
	"anchor": "nothing moves its Copy while it waits",
	"brace": "−1 dmg taken while it waits",
	"spare": "does not hurt its own side",
	"send": "the nearest other own Copy goes {n} the way it faces",
	"sendall": "every other own Copy goes {n} the way it faces",
	"step": {"surge": "on announcing: {n} free step{s}", "": "then {n} free step{s}"},
	"stepafter": "once it has acted: {n} free step{s}",
}


## The lines the marks of a card have, one each.
static func mark_texts(c: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var marks: Dictionary = c.get("marks", {})
	for word: String in MARKS:
		var n := int(marks.get(word, 0))
		var key := word
		match word:
			"rooted2": n = 0                    # the second step of `rooted`
			"rooted":
				if n > 1 and c.basic != &"move":
					key = "rooted2"
			"over": n = mini(n, int(marks.get("run", 0)))
			"hpshare": n = mini(n, int(marks.get("hp", 0)))
			"hasteshare": n = mini(n, int(marks.get("haste", 0)))
			"send": n = 0 if marks.has("sendall") else n
			"sendall": n = int(marks.get("send", 0)) if n > 0 else 0
			"relay": n = 0 if marks.has("again") else n
		if n <= 0:
			continue
		var line: Variant = MARKS[key]
		if line is Dictionary:
			line = line.get(String(c.get("basic", "")), line[""])
		if word == "flow" and c.basic == &"surge" and n > 1:
			line += " and %d further" % (n - 1)
		var times := 0 if marks.has("coverfree") and word == "cover" else int(marks.get(word + "_uses", 0))
		line = line.replace("{times}: ", "" if times == 0 else "once a battle: " if times == 1 else "%d× a battle: " % times)
		out.append(line.replace("leaves 1 Flow", "leaves a Flow").replace("{n} Block{s}", "a Block" if n == 1 else "{n} Blocks").replace("{n} Flow{s}", "a Flow" if n == 1 else "{n} Flows").replace("{n}", str(n)).replace("{s}", "" if n == 1 else "s"))
	return out


## What the second step of a mark says where it is more of the same.
const MORE := {"run": "runs {n} further", "step": "{n} free step more", "send": "{n} square further", "thorns": "{n} dmg more", "flow": "{n} Flow more, on the next square", "wall": "{n} Block more",
	"stoke": "{n} size more", "ram": "pushes {n} further", "rooted": "or from another own Copy", "back": "goes {n} further back"}


## What `fx` changes on a basic skill (`NxMarks.put`), in words; `had`: what the card has of the same mark.
static func fx_text(basic: String, fx: Dictionary, had := {}) -> String:
	var out: Array[String] = []
	var words := {}
	for key: String in fx:
		var n := int(fx[key]) if key != "shape" else 0
		match key:
			"damage": out.append("%d damage more" % n)
			"heavy": out.append("%d AP and %d damage more, and takes %d Power more" % [n, n, n])
			"push":
				if n > 0:
					out.append("pushes %d further" % n if basic == "push" or had.has("push") else "pushes %d" % n)
			"pull": out.append("pulls %d further" % n if basic == "pull" or had.has("pull") else "pulls %d" % n)
			"reach": out.append("%d square further" % n)
			"shape": out.append({"long": "1 square further", "wide": "also the squares left and right", "around": "on all 4 sides"}[fx[key]])
			"cover_uses":
				if not fx.has("cover"):
					out.append("its Cover once more a battle")
			"hp_uses": pass
			_:
				if had.has(key) and MORE.has(key):
					out.append(MORE[key].replace("{n}", str(n)))
				else:
					words[key] = n
	if words.has("cover"):
		words.cover_uses = fx.get("cover_uses", 0)
	if words.has("hp"):
		words.hp_uses = fx.get("hp_uses", 0)
	for word: String in {"hpshare": "hp", "hasteshare": "haste", "over": "run"}:
		if words.has(word) and not words.has({"hpshare": "hp", "hasteshare": "haste", "over": "run"}[word]):
			out.append(MARKS[word])
			words.erase(word)
	out.append_array(mark_texts({basic = StringName(basic), marks = words}))
	return " · ".join(out.filter(func(line: String) -> bool: return line != ""))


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

## What a skill or a node is for, by what it adds: group → its name and its parts. A category is “group/part”; its sign is
## `look/ui/icons/category_<group>.svg`. Which one a node has: `NxCategory`.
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

## A category in words: “Attack · at once”.
static func category_text(category: StringName) -> String:
	var its: Dictionary = CATEGORIES[StringName(String(category).get_slice("/", 0))]
	return "%s · %s" % [its.name, its.parts[StringName(String(category).get_slice("/", 1))]]


## The name of the sign of a category among the icons (`UiTheme.icon`).
static func category_icon(category: StringName) -> String:
	if category in [&"others/push", &"others/pull"]:
		return "category_" + String(category).get_slice("/", 1)
	return "category_%s" % String(category).get_slice("/", 0)


## Include indirect Power loss and Copies lost with their Statue.
static func aim_outcome(before: NxUnit, after: NxUnit) -> String:
	if after.alive and before.hp == after.hp:
		return ""
	var stat := "Power" if before.statue else "HP"
	return "%s %d→%d%s" % [stat, before.hp, after.hp if after.alive else 0, "" if after.alive else " ✕"]


## The four words for a skill and their signs: the two basic attacks, every other card, and what is no card. A signature skill can be
## announced too without being a Surge, and says so.
const WORDS := {&"strike": ["▲", "Strike"], &"surge": ["◆", "Surge"], &"skill": ["●", "Skill"], &"passive": ["○", "Passive"]}


static func skill_word(card: Dictionary) -> StringName:
	if card.get("strike", false):
		return &"strike"
	if card.get("elem", false):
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
	var text := _card_text(c, brief)
	if c.get("strike", false):
		text += " · −%d Power on a Statue without a Copy" % NxBattle.EXPOSED_POWER
	if (c.kind in SELF_KINDS or c.kind in PICK_KINDS) and ALSO.has(c.get("also", &"")) and not text.contains(ALSO[c.also]):
		text += " · " + ALSO[c.also]
	if int(c.get("speed", 0)) != 0:
		text += " · %+d Speed while its monster carries it" % c.speed
	return text


static func _card_text(c: Dictionary, brief: bool) -> String:
	if c.kind == &"passive":
		return "always, no card: " + gives_text(c)
	var parts: Array[String] = ["%d AP" % c.cost]
	if int(c.get("uses", 0)) > 0:
		parts.append("once a battle" if int(c.uses) == 1 else "%d times a battle" % c.uses)
	var shape: String = shape_text(c.shape)
	match c.kind:
		&"strike":
			parts.append("at once")
		&"surge":
			parts.append("announced" if brief else "announced: acts at the start of its next turn, ends the turn")
		&"dash":
			if c.get("also", &"") == &"through":
				parts.append("rushes up to %d squares straight through everyone in its way, onto the last free square" % c.reach)
				if c.damage > 0:
					parts.append("%d damage to each" % c.damage)
				parts.append_array(also_texts(c.merged({also = &""}, true)))
				return " · ".join(parts)
			parts.append(("rush %d" % c.reach) if brief else "rushes %s straight; the first monster in the way is struck" % ("1 square" if int(c.reach) == 1 else "up to %d squares" % c.reach))
		&"leap":
			parts.append(("announced rush %d" % c.reach) if brief else "announced: at the start of its next turn it rushes up to %d squares straight and strikes the first monster in the way; ends the turn" % c.reach)
		&"move":
			parts.append("at once · its own Copy goes up to %d squares straight" % c.reach)
			parts.append_array(mark_texts(c))
			return " · ".join(parts)
		&"terrain":
			var what: String = "a Block" if c.get("lays", &"block") == &"block" else ("a Flow toward its Copy" if c.get("also", &"") == &"toward" else "a Flow the way it faces")
			parts.append("lays %s on %s%s%s" % [what, shape, " around its Statue" if c.get("also", &"") == &"moat" else "", "" if c.get("lays", &"block") == &"block" else ", under a monster too"])
			if c.damage > 0:
				parts.append("%d damage to an enemy that stands there" % c.damage)
			if c.get("also", &"") == &"rubble":
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"swap":
			parts.append("at once · changes places with the first monster on %s" % shape)
			if c.damage > 0:
				parts.append("%d damage to an enemy it changes with" % c.damage)
			if c.push > 0:
				parts.append("then pushes it %d" % c.push)
			return " · ".join(parts)
		&"jump":
			parts.append("at once · leaps over everything onto the furthest free square within %d ahead" % c.reach)
			if c.damage > 0:
				parts.append("%d damage to every Copy on the 4 squares around where it lands, own ones too" % c.damage)
			if c.push > 0:
				parts.append("pushes %d all around where it lands" % c.push)
			return " · ".join(parts)
		&"cord":
			parts.append("at once · %d damage to every enemy Copy in a straight line between its Copy and its Statue or another own Copy" % c.damage)
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"flood":
			parts.append("at once · %d damage to every enemy Copy that stands on a Flow, wherever it is" % c.damage)
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"rockburst":
			parts.append("at once · breaks the first Block within %d squares ahead: %d damage to every other Copy on the 8 squares around it, own ones too" % [c.reach, c.damage])
			if c.push > 0:
				parts.append("pushes %d away from it" % c.push)
			return " · ".join(parts)
		&"turn":
			parts.append("at once · an announced attack of a monster on %s now faces the way this skill faces" % shape)
			if c.damage > 0:
				parts.append("%d damage" % c.damage)
			if c.push > 0:
				parts.append("pushes %d" % c.push)
			return " · ".join(parts)
		&"delay":
			parts.append("at once · an announced attack of an enemy on %s acts a turn later, once" % shape)
			if c.damage > 0:
				parts.append("%d damage" % c.damage)
			return " · ".join(parts)
		&"usurp":
			parts.append("takes over the announced attack of the first enemy on %s: it is its own now, announced the way this skill faces; ends the turn" % shape)
			return " · ".join(parts)
		&"hold":
			parts.append("at once · an enemy on %s cannot step in its next turn; it can still be moved" % shape)
			if c.damage > 0:
				parts.append("%d damage" % c.damage)
			if c.push > 0:
				parts.append("pushes %d" % c.push)
			parts.append_array(also_texts(c))
			return " · ".join(parts)
		&"tide":
			parts.append("at once · %severy Flow on the board turns the way it faces" % ("lays a Flow on the square ahead, then " if int(c.reach) > 0 else ""))
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"shot":
			parts.append("at once · the first monster on %s alone" % shape)
			if c.damage > 0:
				parts.append("%d damage" % c.damage)
			if c.push != 0:
				parts.append(("pushes it %d" if c.push > 0 else "pulls it %d") % absi(c.push))
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"throw":
			parts.append("at once · throws the Copy ahead over itself onto the square behind it, if that is free")
			if c.push > 0:
				parts.append("then pushes it on %d" % c.push)
			return " · ".join(parts)
		&"drive":
			parts.append("at once · pushes who is ahead square by square and follows, up to %d squares" % c.reach)
			return " · ".join(parts)
		&"shed":
			parts.append("at once · moves %d straight ahead and leaves a Block where it stood" % c.reach if int(c.reach) == 1 else "at once · moves up to %d straight ahead and leaves a Block where it stood" % c.reach)
			return " · ".join(parts)
		&"grip":
			parts.append("at once · takes hold of the Copy on %s: it comes along on every step of this turn" % shape)
			if c.reach > 0:
				parts.append("%d Movement more in this turn" % c.reach)
			return " · ".join(parts)
		&"aid":
			parts.append("at once · an own Copy on %s: %s" % [shape, aid_text(c)])
			return " · ".join(parts)
		&"usher":
			parts.append("at once · the nearest other own Copy goes up to %d squares the way it faces" % c.reach)
			return " · ".join(parts)
		&"exchange":
			parts.append("at once · changes places with an own Copy, wherever it stands")
			return " · ".join(parts)
		&"castle":
			parts.append("at once · its Copy and its Statue change places, %s" % "%d squares apart at most" % c.reach)
			return " · ".join(parts)
		&"join":
			parts.append("at once · goes to a free square beside another own Copy or its own Statue")
			if c.push > 0:
				parts.append("pushes %d all around there" % c.push)
			return " · ".join(parts)
		&"runner":
			parts.append("at once · its next skill in this turn goes out from its Statue or another own Copy; no rush, leap or throw")
			if c.reach > 0:
				parts.append("%d Movement more in this turn" % c.reach)
			return " · ".join(parts)
		&"breakoff":
			parts.append("at once · breaks off the waiting attack of the first enemy on %s" % shape)
			return " · ".join(parts)
		&"blast":
			parts.append("at once · gives up its own Copy · %d damage to every Copy on %s, own ones too" % [c.damage, shape])
			return " · ".join(parts)
		&"stand":
			parts.append("itself · nothing moves it until its next turn")
			if c.damage > 0:
				parts.append("it takes 1 less damage until then")
			return " · ".join(parts)
		&"split":
			parts.append("itself · needs more than %d Power · gives up its Copy for two with %d HP and %s, on its square and one beside it · they act from the next round on and do not split" % [NxBattle.FALL_POWER, c.damage, "no Movement" if int(c.reach) == 0 else "%d Movement" % c.reach])
			return " · ".join(parts)
		&"nourish":
			parts.append("itself · every other own Copy gets %d HP and keeps it" % c.damage)
			return " · ".join(parts)
		&"stoke":
			parts.append("itself · its next Surge is %s larger" % ("1 size" if c.damage == 1 else "%d sizes" % c.damage))
			return " · ".join(parts)
		&"barb":
			parts.append("itself · who runs or is moved into its next Surge while it waits takes %d more damage" % c.damage)
			return " · ".join(parts)
		&"quills":
			parts.append("itself · until its next turn an enemy Copy that runs or is moved onto one of the 4 squares around it takes %d damage, once a turn" % maxi(1, c.damage))
			return " · ".join(parts)
		&"ebb":
			parts.append("itself · after its next Surge is announced it may take %d free step%s, and the squares go with it" % [c.damage, "" if c.damage == 1 else "s"])
			return " · ".join(parts)
		&"grow":
			parts.append("itself · it gets %d HP and keeps it" % c.damage)
			return " · ".join(parts)
		&"ward":
			parts.append("itself · the next skill that strikes it deals nothing%s" % (" · %d AP more in its next turn" % c.damage if c.damage > 0 else ""))
			return " · ".join(parts)
		&"tailwind":
			parts.append("itself · %d Movement more" % c.damage)
			return " · ".join(parts)
		&"quicken":
			parts.append("itself · %d Speed more in the next round" % c.damage)
			return " · ".join(parts)
		&"gather":
			parts.append("at once · %d AP more in its next turn" % c.damage)
			return " · ".join(parts)
		&"toll":
			parts.append("at once · pushes every other Copy on the board %d the way it faces" % c.push)
			return " · ".join(parts)
		&"slip":
			parts.append("at once · runs past the Copy ahead onto the free square behind it and pushes it %d the other way" % c.push)
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"flight":
			parts.append("at once · every own Copy flies %s the way it faces" % ("1 square" if c.reach == 1 else "up to %d squares" % c.reach))
			return " · ".join(parts)
		&"wake":
			parts.append("at once · runs up to %d squares straight and leaves a Flow the way it ran on every square it left" % c.reach)
			if c.push > 0:
				parts.append("pushes who stands ahead of it then %d" % c.push)
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"whirl":
			parts.append("at once · every other Copy on %s goes a quarter turn round it, clockwise" % shape)
			return " · ".join(parts)
		&"gate":
			parts.append("at once · pushes who stands on %s %d and lays a Block where it is free then" % [shape, c.push])
			return " · ".join(parts)
		&"swallow":
			parts.append("at once · swallows an enemy Copy with %d HP or less on %s: it comes back when its own Copy falls, after 3 rounds at the latest" % [c.damage, shape])
			return " · ".join(parts)
		&"gnaw":
			parts.append("at once · eats a Block on %s: %d HP more" % [shape, c.damage])
			return " · ".join(parts)
		&"pool":
			parts.append("at once · lays Flows on %s that run round it clockwise, under a Copy too" % shape)
			return " · ".join(parts)
		&"snuff":
			parts.append("at once · gives up its Copy and breaks off the waiting attack of every enemy on %s" % shape)
			return " · ".join(parts)
		&"burrow":
			parts.append("at once · changes places with any Block on the board")
			if c.push > 0:
				parts.append("pushes %d all around where it comes up" % c.push)
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"walk":
			parts.append("at once · its Statue goes to a free square %s" % ("beside it" if int(c.reach) == 1 else "within %d steps" % c.reach))
			if c.push > 0:
				parts.append("pushes %d all around there" % c.push)
			return " · ".join(parts)
	if c.damage > 0:
		if c.kind in [&"surge", &"leap"]:
			parts.append("%d damage to Copies" % c.damage)
			parts.append("takes %d Power from a Statue" % maxi(NxBattle.HIT_POWER, int(c.get("hits", 1))))
		else:
			parts.append("%d damage" % c.damage)
	if c.push > 0:
		parts.append("pushes %d" % c.push)
	elif c.push < 0:
		parts.append("pulls %d" % -c.push)
	if c.kind != &"dash" and c.kind != &"leap":
		parts.append(shape)
	parts.append_array(also_texts(c))
	parts.append_array(mark_texts(c))
	return " · ".join(parts)


## What a skill of the kind `aid` gives, in words.
static func aid_text(c: Dictionary) -> String:
	return String(AIDS[c.also]).replace("{d}", str(int(c.damage))).replace("size ", "size " if int(c.damage) == 1 else "sizes ")


## What a stat or something for its Statue is called on the card of a body.
const GIVES := {"hp": "%d HP more", "ap": "%d AP more", "movement": "%d Movement more", "speed": "%d Speed more", "copies": "%d more Copy at one time",
	"copy_rounds": "a missing Copy comes %d round sooner", "power": "its Statue has %d Power more"}


## What a signature skill that is always there gives: stats, passives and what its Statue has by it.
static func gives_text(c: Dictionary) -> String:
	var parts: Array[String] = []
	for key: String in c.get("gives", {}):
		if key == "trait":
			parts.append(TRAITS[StringName(c.gives[key])][1])
		else:
			parts.append(GIVES[key] % c.gives[key])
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
