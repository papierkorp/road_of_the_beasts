class_name BattleTerms
extends RefCounted
## The words of the battle (docs/battle/battle.md): the shapes, what a skill or a tamer skill can do, the passives, and
## how a card is read. Whoever sends a fighter into a battle builds it with these words; which monster has which skill
## and passive is none of the battle's business.
##
## A card is a Dictionary {id, name, kind, cost, damage, push, shape, reach, lays, hits, also, twists, announces, price}, `own` on the skill
## only this monster has; a tamer card has {uses, flags} in place of the last two.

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
	# of a basic skill that grows past its ladder
	&"row": [Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1)],
	&"rows": [Vector2i(2, -1), Vector2i(2, 0), Vector2i(2, 1), Vector2i(3, -1), Vector2i(3, 0), Vector2i(3, 1)],
	&"halo": [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)],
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


## The next size of a shape in direction `way` (a basic skill without one grows wide); the largest stays as it is. `ladder`: by its ladder.
static func grown(shape: StringName, way: StringName) -> StringName:
	return SHAPE_NEXT.get(shape, shape) if way == &"ladder" else GROWS[way if way != &"" else &"wide"].get(shape, shape)


## Skills a Copy uses on itself: they face nowhere and take no square. What they give is in `damage`.
const SELF_KINDS: Array[StringName] = [&"grow", &"tailwind", &"quills", &"stand", &"split", &"nourish"]
## Skills that have no shape to show.
const NO_SHAPE: Array[StringName] = [&"move", &"dash", &"tide", &"toll", &"flight", &"exchange", &"burrow", &"passive"] + SELF_KINDS + BOARD_KINDS
## Damage at once to enemies alone that takes its squares from what stands or lies on the board: the lines between its Copy and its own
## others, every Flow.
const BOARD_KINDS: Array[StringName] = [&"line", &"flood"]
## Skills that always go out from the Copy itself, whatever another skill (Take Root) says.
const FROM_BODY: Array[StringName] = [&"move", &"dash", &"tide", &"toll", &"flight", &"exchange", &"burrow"] + SELF_KINDS + BOARD_KINDS
## Skills that take a square chosen on the board in place of a direction.
const PICK_KINDS: Array[StringName] = [&"exchange", &"burrow"]
## Tamer skills that act on an own Copy.
const TAMER_OWN: Array[StringName] = [&"nudge", &"rally", &"guard", &"trade", &"now"]
## What a shape takes, in words.
const SHAPE_NAMES := {
	&"front": "the square ahead", &"line2": "a line of 2", &"line3": "a line of 3", &"far": "the second square ahead",
	&"reach23": "the second and third square ahead", &"reach234": "the second to fourth square ahead", &"arc": "the 3 squares ahead", &"wide": "a block of 3 × 2 ahead",
	&"cross": "a cross, two squares ahead", &"block": "a block of 3 × 3 ahead",
	&"ring": "the 4 squares around", &"ring2": "2 squares in all 4 directions", &"burst": "every square within 2 steps",
	&"row": "the 3 squares of the second row ahead", &"rows": "the 3 squares of the second row ahead and those of the third",
	&"halo": "the second square in all 4 directions",
}
## The short name of a shape, shown with its picture.
const SHAPE_TITLES := {
	&"front": "Jab", &"line2": "Lance", &"line3": "Pike", &"arc": "Sweep", &"wide": "Swath", &"block": "Flood",
	&"far": "Shot", &"reach23": "Volley", &"reach234": "Long Volley", &"cross": "Cross", &"ring": "Ring", &"ring2": "Star", &"burst": "Burst",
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

## What a skill may do besides: name → what the card says.
const ALSO := {
	&"fromstatue": "its next skill in this turn goes out from its Statue",
	&"lead": "then the nearest other own Copy has 1 Movement more in its next turn",
	&"glide": "then its Copy has 1 Movement more",
	&"hold": "an enemy Copy it strikes cannot step in its next turn",
	&"block": "leaves a Block on every free square it took",
	&"rouse": "its Copy has 1 AP more in the turn it acts",
	&"held": "1 more damage to who is held already",
	&"through": "strikes everyone in its way and stops on the last free square",
	&"ward": "then the next skill that strikes its Copy deals nothing",
	&"atstatue": "goes out from its Statue",
	&"atboth": "goes out from its Statue and from its Copy",
	&"atcopies": "goes out from every own Copy at once",
	&"holdround": "enemy Copies on the 4 squares around its Copy cannot step in their next turn",
	&"twice": "may be used twice in a turn, the second time for 0 AP",
	&"pilfer": "steals 1 AP of the next turn of who it strikes, 1 a turn at most",
	&"flarefall": "who falls by it hurts the enemies on the 4 squares around for 1",
	&"advance": "then its Copy stands on the furthest free square of it, straight ahead if it can",
	&"triumph": "if it takes Power from a Statue, its Copy has 2 AP more in the turn it acts",
	&"stoop": "as it acts its Copy first leaps over everything onto the furthest free square within {n} ahead",
	&"splash": "a light mark on the 4 squares around: 1 damage to a Copy, no Power from a Statue",
	&"spreads": "each time it is used it is 1 size larger for the rest of the battle",
	&"crossed": "on the diagonals too",
	&"carries": "then the Flows carry who it struck",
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


## What an attack does to enemy Copies as it is announced (`NxSkill.announces`). `always`: whichever attack its Copy announces · `brief`: in the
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
			"turn": does_.append("attacks turned round" if brief else "have their waiting attack turned round")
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


## The price of a skill: the own Copy.
static func price_text(brief := false) -> String:
	return "its Copy falls for it; needs more than %d Power" % NxBattle.FALL_POWER if brief else "its own Copy falls for it; its Statue needs more than %d Power" % NxBattle.FALL_POWER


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
	&"statuepush": ["Moving Mountain", "its pushes move own Statues too, 1 square per action"],
	&"statuepull": ["Drifting Anchor", "its pulls move own Statues too, 1 square per action"],
	&"brood": ["Brood", "a new Copy comes on the square where one of them fell, if that is free"],
	&"pursuit": ["Pursuit", "the first time in a turn that a skill at once of it moves an enemy Copy it has 1 free step"],
	&"suction": ["Suction", "an enemy Copy on the 4 squares around it pays 1 more for a step"],
	&"burstout": ["Burst Out", "when a Copy of it is given up, enemy Copies on the 4 squares around take 1 damage and everything there is pushed 2 outward"],
	&"lastcall": ["Last Call", "its Statue: when an enemy announces an attack on it, it calls a Copy it misses at once, and that Copy takes a turn at the end of the round, in which it announces nothing"],
	&"bodiless": ["Bodiless", "takes no damage from the skills of the Copies of its own side"],
	&"bloodscent": ["Blood Scent", "its skills deal double damage to a Copy that has already lost HP"],
	&"grip": ["Barbed Grip", "an enemy Copy that a skill at once of it pulls takes 1 damage"],
	&"evasive": ["Evasive", "skills that act at once deal it no damage"],
	&"steadfast": ["Steadfast", "announced attacks deal it no damage"],
	&"relentless": ["Relentless", "may use each of its skills twice in a turn"],
	&"sure": ["Surefooted", "a Flow does not carry it"],
	&"eager": ["Eager", "each of its Copies has 2 AP more in its first turn"],
	&"monolith": ["Monolith", "after a turn in which it has stepped 1 square at most it takes 2 less damage until its next turn"],
	&"hunt": ["Hunt", "when an enemy Copy falls by a skill at once of it, it has all its AP again and may use every skill again"],
	&"firstblow": ["First Blow", "when it acts first in the round it has another turn at the end of it, in which it announces nothing"],
	&"restless": ["Restless", "may use its own card twice in a turn"],
	&"overgrowth": ["Wild Growth", "its own card grows for all its Copies at once, those that come later too"],
	&"bankedheat": ["Heavy Hearth", "as it announces an attack, nothing moves it until its next turn"],
	&"kilnwall": ["Kiln Wall", "as it announces an attack, it takes 1 less damage until its next turn"],
	&"everhot": ["Furnace Heart", "the first Surge of each of its Copies is 2 sizes larger"],
	&"anchored": ["Anchored", "after a turn without a step nothing moves it until its next turn"],
	&"trample": ["Walking Crag", "a step against a Copy or a Block pushes it on 1 square"],
	&"seedflight": ["Seed Flight", "a Copy called after the start comes with 2 Movement more"],
	&"wellspring": ["Wellspring", "has 1 AP more in the first turn of each of its Copies"],
	# signature skills that are tricks, their upgrades and masteries
	&"tollspare": ["Known Bell", "Toll does not move its own side"],
	&"tollpin": ["Stunning Toll", "an enemy Copy that Toll strikes cannot step in its next turn"],
	&"flightpush": ["Shoving Pack Run", "Pack Run pushes the enemies in the way on"],
	&"flighthaste": ["Howling Pack Run", "who Pack Run moves has 20 Speed more in the next round"],
	&"relight": ["Relight", "when a Copy of it is given up, every Copy its Statue misses comes at the start of the next round"],
}
## What the marks of a basic skill say on its card (`NxMarks`), in this order: a word → its line for any skill, or for one: `strike`, `surge`,
## `push`, `pull`, `move`. {n}: how much · {s}: an s for more than one · {times}: so often a battle. A line has 72 characters at most.
const MARKS := {
	"again": "{often} a turn, each time for its AP",
	"run": "first runs up to {n} straight, until it reaches an enemy",
	"over": "runs over who stands in its way",
	"rooted": {"move": "may jump to its Statue first and go on from there", "": "with no enemy in reach: from its Statue"},
	"rooted2": "with no enemy in reach: from its Statue or an own Copy",
	"passage": "once a battle: may jump to its Statue first and go on from there",
	"join": "or goes beside another own Copy",
	"barge": "pushes who stands in its way 1 and goes on",
	"castle": "who stands in its way goes to where it began",
	"through": "goes through others",
	"vault": "goes over others and Blocks",
	"tow": "who stands behind it comes along",
	"ram": "pushes who stands ahead at the end {n}",
	"shed": "leaves a Block where it began",
	"first": "the first one only",
	"rush": "as it acts it first runs up to {n} straight, until it reaches someone",
	"throw": "throws it behind itself",
	"behind": "the pulled one lands behind it",
	"trade": {"pull": "then changes places with it", "": "changes places with who it hits"},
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
	"gain": {"surge": "+{n} AP in the turn it acts", "": "{times}: +{n} AP next turn"},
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
		if n <= 0:
			continue
		var line: Variant = MARKS[key]
		if line is Dictionary:
			line = line.get(String(c.get("basic", "")), line[""])
		if word == "flow" and c.basic == &"surge" and n > 1:
			line += " and %d further" % (n - 1)
		var times := 0 if marks.has("coverfree") and word == "cover" else int(marks.get(word + "_uses", 0))
		line = line.replace("{times}: ", "" if times == 0 else "once a battle: " if times == 1 else "%d× a battle: " % times)
		line = line.replace("{often}", "twice" if n == 1 else "%d times" % (n + 1))
		out.append(line.replace("leaves 1 Flow", "leaves a Flow").replace("{n} Block{s}", "a Block" if n == 1 else "{n} Blocks").replace("{n} Flow{s}", "a Flow" if n == 1 else "{n} Flows").replace("{n}", str(n)).replace("{s}", "" if n == 1 else "s"))
	return out


## What the second step of a mark says where it is more of the same.
const MORE := {"again": "once more a turn", "run": "runs {n} further", "step": "{n} free step more", "send": "{n} square further", "thorns": "{n} dmg more", "flow": "{n} Flow more, on the next square", "wall": "{n} Block more",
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
			"hp_uses", "gain_uses": pass
			_:
				if had.has(key) and MORE.has(key):
					out.append(MORE[key].replace("{n}", str(n)))
				else:
					words[key] = n
	if words.has("cover"):
		words.cover_uses = fx.get("cover_uses", 0)
	if words.has("hp"):
		words.hp_uses = fx.get("hp_uses", 0)
	if words.has("gain"):
		words.gain_uses = fx.get("gain_uses", 0)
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
	if c.kind == &"passive":
		return "always, no card: " + gives_text(c)
	var parts := _card_parts(c, brief)
	parts.append_array(also_texts(c))
	if not c.get("announces", {}).is_empty():
		parts.append(announce_text(c.announces))
	parts.append_array(mark_texts(c))
	if c.get("price", false):
		parts.append(price_text())
	if c.get("strike", false):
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
			parts.append("announced" if brief else "announced: acts at the start of its next turn, ends the turn")
		&"dash":
			if NxBattle.does(c, &"through"):
				parts.append("rushes up to %d squares straight" % c.reach)
			else:
				parts.append(("rush %d" % c.reach) if brief else "rushes %s straight; the first monster in the way is struck" % ("1 square" if int(c.reach) == 1 else "up to %d squares" % c.reach))
		&"move":
			hurts = false
			parts.append("at once · its own Copy goes up to %d squares straight" % c.reach)
		&"terrain":
			hurts = false
			var block: bool = c.get("lays", &"block") == &"block"
			parts.append("lays %s on %s%s" % ["a Block" if block else "a Flow the way it faces", shape, "" if block else ", under a monster too"])
		&"line": parts.append("at once · enemy Copies in a straight line between its Copy and its Statue or another own Copy")
		&"flood": parts.append("at once · every enemy Copy that stands on a Flow, wherever it is")
		&"turn": parts.append("at once · an announced attack of a monster there now faces the way this skill faces")
		&"delay": parts.append("at once · an announced attack of an enemy there acts a turn later, once")
		&"usurp": parts.append("takes over the announced attack of the first enemy there: it is its own now, announced the way this skill faces; ends the turn")
		&"hold": parts.append("at once · an enemy there cannot step in its next turn; it can still be moved")
		&"breakoff": parts.append("at once · breaks off the waiting attack of every enemy there")
		&"gate": parts.append("at once · then lays a Block there where it is free")
		&"tide": parts.append("at once · %severy Flow on the board turns the way it faces" % ("lays a Flow on the square ahead, then " if int(c.reach) > 0 else ""))
		&"exchange": parts.append("at once · changes places with an own Copy, wherever it stands")
		&"toll":
			hurts = false
			parts.append("at once · pushes every other Copy on the board %d the way it faces" % c.push)
		&"flight": parts.append("at once · every own Copy flies %s the way it faces" % ("1 square" if c.reach == 1 else "up to %d squares" % c.reach))
		&"burrow":
			hurts = false
			parts.append("at once · changes places with any Block on the board")
			if c.push > 0:
				parts.append("pushes %d all around where it comes up" % c.push)
		&"stand": parts.append("itself · nothing moves it until its next turn")
		&"split": parts.append("itself · two Copies with %d HP and %s come in its place, on its square and one beside it · they act from the next round on and do not split" % [c.damage, "no Movement" if int(c.reach) == 0 else "%d Movement" % c.reach])
		&"nourish": parts.append("itself · every other own Copy gets %d HP and keeps it" % c.damage)
		&"quills": parts.append("itself · until its next turn an enemy Copy that runs or is moved onto one of the 4 squares around it takes %d damage, once a turn" % maxi(1, c.damage))
		&"grow": parts.append("itself · it gets %d HP and keeps it" % c.damage)
		&"tailwind": parts.append("itself · %d Movement more" % c.damage)
		_: parts.append("at once")
	if not hurts or c.kind in SELF_KINDS:
		return parts
	if c.damage > 0:
		parts.append(("%d damage to Copies" if c.kind == &"surge" else "%d damage") % c.damage)
		if c.kind == &"surge":
			parts.append("takes %d Power from a Statue" % maxi(NxBattle.HIT_POWER, int(c.get("hits", 1))))
	if c.push != 0:
		parts.append(("pushes %d" if c.push > 0 else "pulls %d") % absi(int(c.push)))
	if not c.kind in NO_SHAPE:
		parts.append(shape)
	return parts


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
	if not c.get("announces", {}).is_empty():
		parts.append(announce_text(c.announces, true))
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
