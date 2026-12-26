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
}
## The ladder of the shapes: the next wider shape of each, the same for every skill; a shape upgrade of a skill is one
## step on it. Every step holds the squares of the one before. Shapes without an entry are the widest.
const SHAPE_NEXT := {
	&"front": &"line2", &"line2": &"line3", &"arc": &"wide", &"wide": &"block",
	&"far": &"reach23", &"reach23": &"cross", &"ring": &"ring2", &"ring2": &"burst",
}
## Skills a Copy uses on itself: they face nowhere and take no square. What they give is in `damage`.
const SELF_KINDS: Array[StringName] = [&"gather", &"overdrive", &"wind", &"brace", &"burnout", &"bloom", &"ward", &"whet", &"tailwind", &"quicken", &"hatch"]
## Skills that have no shape to show.
const NO_SHAPE: Array[StringName] = [&"dash", &"leap", &"marker", &"jump", &"pass", &"tide", &"offer"] + SELF_KINDS
## Tamer skills that act on an own Copy.
const TAMER_OWN: Array[StringName] = [&"nudge", &"rally", &"guard", &"trade", &"now"]
## The square a cup stands around: a Flow laid in a cup carries toward it.
const CUP_CENTRE := Vector2i(2, 0)
## What a shape takes, in words.
const SHAPE_NAMES := {
	&"front": "the square ahead", &"line2": "a line of 2", &"line3": "a line of 3", &"far": "the second square ahead",
	&"reach23": "the second and third square ahead", &"arc": "the 3 squares ahead", &"wide": "a block of 3 × 2 ahead",
	&"cross": "a cross, two squares ahead", &"block": "a block of 3 × 3 ahead",
	&"ring": "the 4 squares around", &"ring2": "2 squares in all 4 directions", &"burst": "every square within 2 steps",
	&"circle": "the 8 squares around", &"hammer": "the square ahead and the 3 behind it", &"claws": "the 4 squares on the diagonals",
	&"cup": "3 sides of the second square ahead, open toward the user",
}
## The short name of a shape, shown with its picture.
const SHAPE_TITLES := {
	&"front": "Jab", &"line2": "Lance", &"line3": "Pike", &"arc": "Sweep", &"wide": "Swath", &"block": "Flood",
	&"far": "Shot", &"reach23": "Volley", &"cross": "Cross", &"ring": "Ring", &"ring2": "Star", &"burst": "Burst",
	&"circle": "Circle", &"hammer": "Hammer", &"claws": "Claws", &"cup": "Cup",
}
## A shape by its name and what it takes: “Sweep (the 3 squares ahead)”.
static func shape_text(shape: StringName) -> String:
	if not SHAPE_TITLES.has(shape):
		return String(shape)
	return "%s (%s)" % [SHAPE_TITLES[shape], SHAPE_NAMES[shape]]


## Shapes that push away from the user in every direction; all others push the way the skill faces. A square on
## a diagonal has no such direction: who stands there is struck and not moved.
const OUTWARD: Array[StringName] = [&"ring", &"ring2", &"burst", &"circle", &"claws"]

## What a skill may do besides: name → what the card says.
const ALSO := {
	&"hold": "an enemy Copy it strikes cannot step in its next turn",
	&"block": "leaves a Block on every free square it took",
	&"flow": "leaves a Flow toward its Copy on the squares it took",
	&"gather": "its Copy has 1 AP more in the turn it acts",
	&"flowon": "leaves a Flow the way it faces on the squares it took",
	&"waiting": "2 more damage to who has an attack waiting",
	&"embers": "1 more damage for each own Copy that has fallen in this battle, 2 at most",
	&"rend": "2 more damage to who has lost HP",
	&"crush": "1 more damage to who was pulled in this turn",
	&"held": "1 damage to who was held before",
	&"doom": "its own Copy falls once it has acted",
	&"through": "strikes everyone in its way and stops on the last free square",
	&"onward": "runs on over who falls",
	&"back": "then runs back to where it began",
	&"ward": "then the next skill that strikes its Copy deals nothing",
	&"oath": "the first time in a battle: while it waits its Statue takes no hit",
	&"behind": "then its Copy stands behind the first it struck, if that square is free",
	&"mask": "changes places with the first enemy Copy struck that has an attack waiting, and turns that attack round",
	&"pyre": "around every own Copy and hurts nobody of its own side; then all own Copies fall",
	&"quickest": "one step wider while no Copy on the board is faster",
	&"fury": "if it fells an enemy Copy, its Copy has an extra turn at the end of the round",
	&"grows": "each time it is announced it is one step wider for the rest of the battle",
	&"swallow": "swallows the first enemy Copy struck that has 2 HP or less: it comes back when its Copy falls, after 3 rounds at the latest",
	&"twice": "may be used twice in a turn, the second time for 0 AP",
	&"slide": "pushes the Blocks in it 1 on and does not break them",
	&"pilfer": "steals 1 AP of the next turn of who it strikes, 1 a turn at most",
	&"grudge": "if its Copy is felled while it waits, who felled it takes 2 damage",
	&"flarefall": "who falls by it hurts the enemies on the 4 squares around for 1",
	&"undertow": "leaves a Flow under who it strikes, toward the nearest edge",
	&"either": "goes out from its Statue if it would hold no enemy from its own square",
	&"shatter": "1 more damage for each Block it breaks, 2 at most",
	&"corner": "1 more damage to who stands beside a Block, a Statue or the edge",
	&"windup": "its Copy has 1 Movement more as it is announced",
	&"momentum": "1 more damage if its Copy stepped 2 squares or more in the turn it was announced",
	&"chain": "jumps on to the nearest other enemy Copy within 2 squares of who it struck, for 1 damage",
	&"kindle": "as it is announced, an own Copy beside its Copy falls for it: then it is one step wider",
	&"recoil": "its own Copy takes 1 damage once it has acted",
	&"tideborne": "one step wider while its Copy stands on a Flow",
	&"wet": "1 more damage to who stands on a Flow",
	&"ripe": "1 more damage for each turn its Copy had without it, 2 at most",
	&"wallin": "leaves a Block behind who it strikes, if that square is free",
	&"both": "acts ahead of its Copy and behind it",
	&"pure": "no passive and no skill lessens its damage",
	&"switch": "then its Copy changes places with the nearest own Copy",
	&"leech": "steals 1 Movement from every Copy it strikes that has any left",
	&"early": "costs 1 AP less while its Copy acts first in the round, never less than 1",
	&"outpace": "1 more damage to who is slower than its Copy",
	&"rekindle": "then every Copy its Statue misses comes at the start of the next round",
	&"drift": "its Copy is carried 1 square the way it faces just before it acts",
	&"harvest": "its Copy has 1 Movement more for each enemy Copy it strikes",
	&"firm": "nothing turns it or breaks it off",
	&"bigger": "1 more damage to who has more HP than its Copy",
	&"advance": "then its Copy stands on the furthest free square of it",
	&"home": "then its Copy returns to the first free square beside its Statue",
	&"reverse": "the waiting attack of who it strikes faces the other way",
	&"hasten": "then its Copy has 10 Speed more in the next round",
	&"slow": "who it strikes has 10 Speed less in the next round",
	&"triumph": "if it hits a Statue, its Copy has 2 AP more in the turn it acts",
	&"glide": "after it is announced its Copy may take 1 free step, and the squares go with it",
	&"late": "faces the way its side says as it acts, not before; until then all four ways are marked",
	&"traps": "leaves a trap on every free square it took: the first enemy Copy that comes onto it takes 1 damage",
	&"dugin": "while it waits, its Copy takes 1 less damage and is not moved more than 1 square",
}

## Passives of a monster: name → [shown name, what it does]. The first of a Kin, its masteries, and some of the pool.
const TRAITS := {
	&"heavy": ["Heavy", "is never moved more than 1 square and takes 1 less damage from skills that act at once"],
	&"braced": ["Braced", "while its own announced attack waits: takes 1 less damage from skills and is not moved more than 1 square"],
	&"aloft": ["Aloft", "cannot be held, a Flow does not carry it, and a step it pays for carries one square further, if it wants"],
	&"runup": ["Run-up", "its rushes go 1 square further, those at once and the announced ones"],
	&"flyby": ["Fly-by", "after its first strike at once on an enemy Copy in a turn it has 1 free step"],
	&"planted": ["Rooted Weight", "after a turn in which it has stepped 1 square at most it has 1 AP more in its next turn"],
	&"roots": ["Roots", "once a turn a skill of its Kin that would strike no enemy Copy from its own square goes out from its Statue, if it strikes one from there"],
	&"brood": ["Brood", "its Statue may have 1 more Copy at one time, and a new Copy comes on the square where one fell; no Copy of it ever has more than 2 HP"],
	&"pursuit": ["Pursuit", "after a skill at once has pushed an enemy Copy, one step the same way is free"],
	&"drag": ["Drag", "who it has pulled comes along behind it on its next step in the turn, from a square beside it"],
	&"imp_fire": ["Wildfire", "its skills at once: when an enemy Copy falls by them, the enemies on the 4 squares around it take 1 damage"],
	&"imp_water": ["Wake", "its skills at once: they leave a Flow under who they strike, the way they face"],
	&"imp_wood": ["Lifeblood", "its skills at once: the first that strikes an enemy Copy in a turn gives 1 AP in its next turn"],
	&"imp_earth": ["Rubble", "its skills at once: they leave a Block where an enemy Copy stood that they moved"],
	&"imp_metal": ["Riposte", "while an announced attack of it waits: an enemy Copy that runs or is moved into its squares takes 1 damage, once a turn"],
	&"imp_wind": ["Gale Force", "its skills at once: they push and pull 1 square further"],
	&"imp_shadow": ["Leech", "its skills at once: they steal 1 Movement from who has any left"],
	&"imp_thunder": ["Static", "its skills at once: who they strike has 10 Speed less in the next round"],
	&"ashes": ["Ashes", "its Statue: when an own Copy falls, the others have 1 AP more in their next turn"],
	&"retaliation": ["Retaliation", "its Statue: when an enemy announces an attack on it, its Copies have 1 AP more in their next turn"],
	&"bodyguard": ["Bodyguard", "its Statue: an own Copy beside it falls in place of a hit"],
	&"splinter": ["Splinter", "its Statue: when an enemy announces an attack on it, everything on the 4 squares around it is pushed 1 outward"],
	&"farcall": ["Far Call", "its Statue: a Copy comes on the free square within 2 steps that lies nearest to an enemy Statue"],
	&"lastcall": ["Last Call", "its Statue: when an enemy announces an attack on it, it calls a Copy it misses at once, and that Copy takes a turn at the end of the round, in which it announces nothing"],
	&"freshcall": ["Fresh Call", "its Statue: a new Copy has 1 AP more in its first turn"],
	&"wrath": ["Wrath", "its Statue: while an enemy's announced attack holds it, its Copies deal 2 more damage"],
	&"bodiless": ["Bodiless", "takes no damage from the skills of the Copies of its own side, and a step carries it through who stands in the way onto the square behind"],
	&"bloodscent": ["Blood Scent", "its skills deal 1 more damage to a Copy that has already lost HP"],
	&"grip": ["Barbed Grip", "an enemy Copy it pulls with a skill takes 1 damage"],
	&"packleader": ["Pack Leader", "allies on the 4 squares around it deal 1 more damage with skills that act at once"],
	&"juggernaut": ["Juggernaut", "its skills push and pull 1 square further"],
	&"stubborn": ["Stubborn", "after it was pushed, pulled or carried, it has 1 AP more in its next turn"],
	&"raptor": ["Raptor", "its rushes deal 2 more damage"],
	&"evasive": ["Evasive", "takes 1 less damage from skills that act at once"],
	&"steadfast": ["Steadfast", "takes 1 less damage from announced attacks"],
	&"fierce": ["Fierce", "deals 1 more damage with skills that act at once"],
	&"relentless": ["Relentless", "may use each of its skills twice in a turn"],
	&"stride": ["Long Stride", "a step it pays for carries one square further, if it wants"],
	&"sure": ["Surefooted", "a Flow does not carry it"],
	&"eager": ["Eager", "has 1 AP more in round 1"],
	&"fixedpoint": ["Fixed Point", "who its skills at once strike: its waiting attack stays on the squares it holds, wherever its Copy goes; a rush is not held"],
	&"trample": ["Trample", "its rushes run on over who falls by them"],
	&"skydance": ["Sky Dance", "has 1 free step after every strike at once on an enemy Copy, not after the first of a turn alone"],
	&"monolith": ["Monolith", "after a turn in which it has stepped 1 square at most it takes 1 less damage until its next turn"],
	&"deeproots": ["Deep Roots", "Roots works for every skill of its Kin in a turn, not once"],
	&"haunt": ["Haunt", "a step carries it through who stands in the way, and an enemy Copy it walks through takes 1 damage"],
	&"sting": ["Last Sting", "an enemy Copy whose skill fells it takes 1 damage"],
	&"hunt": ["Hunt", "when an enemy Copy falls by a skill at once of it, it has 1 AP more in this turn"],
	&"deadweight": ["Dead Weight", "who comes along by Drag cannot step in its next turn"],
	&"firstblow": ["First Blow", "its skills at once deal 1 more damage while it acts first in the round"],
	&"reserve": ["Reserve", "1 AP it has left at the end of its turn is there in its next one"],
}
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
	&"bond": ["Bond", "Every hit an announced attack deals an own Statue gives one more use of a tamer skill in this battle."],
	&"opening": ["Opening Hand", "In round 1 you may use tamer skills that act on your own Copies."],
	&"quick": ["Quick Hand", "Once per battle you may use a tamer skill in an enemy's turn, after its start and before its first action; it counts as a use."],
	&"seal_wide": ["Wide Seal", "Against a wild monster: the Seal takes 5 squares, one and the 4 around it, instead of 1."],
	&"seal_long": ["Lasting Seal", "Against a wild monster: the Seal lies a turn longer, until its Copy has had two more turns."],
	&"seal_twice": ["Second Seal", "Against a wild monster: the Seal may be laid twice a battle."],
}

## What a skill is, for reading and for filtering: when it acts (AT ONCE, ANNOUNCED), what it does (DAMAGE, PUSH,
## PULL, MOVE, TERRAIN, SELF, TURN, HOLD; several may hold) and where (NEAR: the squares next to it, FAR,
## AROUND, SELF). Made from the fields of the card; nothing is written down for it.
static func skill_tags(c: Dictionary) -> Dictionary:
	var what: Array[String] = []
	if int(c.damage) > 0 and not c.kind in SELF_KINDS:
		what.append("DAMAGE")
	if int(c.push) > 0:
		what.append("PUSH")
	elif int(c.push) < 0:
		what.append("PULL")
	match c.kind:
		&"dash", &"leap", &"marker", &"swap", &"jump", &"pass": what.append("MOVE")
		&"terrain", &"tide": what.append("TERRAIN")
		&"turn", &"delay", &"usurp": what.append("TURN")
		&"hold": what.append("HOLD")
	if c.kind in SELF_KINDS:
		what.append("SELF")
	var where := "FAR"
	if c.kind in SELF_KINDS or c.kind == &"marker":
		where = "SELF"
	elif c.kind in [&"dash", &"leap", &"jump", &"pass", &"tide"]:
		where = "FAR"
	elif c.shape in [&"front", &"arc"]:
		where = "NEAR"
	elif c.shape in OUTWARD:
		where = "AROUND"
	match c.get("also", &""):
		&"hold": what.append("HOLD")
		&"block", &"flow", &"flowon", &"undertow", &"wallin", &"traps": what.append("TERRAIN")
		&"drift", &"advance", &"home", &"switch", &"glide", &"behind": what.append("MOVE")
		&"gather": what.append("SELF")
	return {when = "ANNOUNCED" if c.kind in [&"surge", &"leap"] else "AT ONCE", what = what, where = where}


## One line that says everything a skill does.
static func card_text(c: Dictionary, brief := false) -> String:
	var parts: Array[String] = ["%d AP" % c.cost]
	var shape: String = shape_text(c.shape)
	match c.kind:
		&"strike":
			parts.append("at once")
		&"surge":
			parts.append("announced" if brief else "announced: acts at the start of its next turn, ends the turn")
			if int(c.get("hits", 1)) > 1:
				parts.append("%d hits to a Statue" % c.hits)
		&"dash":
			parts.append(("rush %d" % c.reach) if brief else "rushes up to %d squares straight; the first monster in the way is struck" % c.reach)
		&"leap":
			parts.append(("announced rush %d" % c.reach) if brief else "announced: at the start of its next turn it rushes up to %d squares straight and strikes the first monster in the way; ends the turn" % c.reach)
		&"terrain":
			if c.get("lays", &"block") == &"trap":
				parts.append("lays a trap on every free square of %s: the first enemy Copy that comes onto it takes %d damage" % [shape, c.damage])
				return " · ".join(parts)
			var what: String = "a Block" if c.get("lays", &"block") == &"block" else "a Flow the way it faces"
			parts.append("lays %s on %s" % [what, shape])
			if c.damage > 0:
				parts.append("%d damage to an enemy that stands there" % c.damage)
			return " · ".join(parts)
		&"marker":
			var around := (" and pushes %d all around" % c.push) if c.push > 0 else ""
			if c.damage > 0:
				around += " and deals %d damage to the enemies around it" % c.damage
			parts.append("marks its square; used again it returns there%s" % around if brief else "the first use marks the square it stands on; the next one brings it back there, once%s" % around)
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
			if c.push > 0:
				parts.append("pushes %d all around where it lands" % c.push)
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
			if ALSO.has(c.get("also", &"")):
				parts.append(ALSO[c.also])
			return " · ".join(parts)
		&"offer":
			parts.append("at once · fells the own Copy ahead · %d damage to the enemies on the 4 squares around it" % c.damage)
			return " · ".join(parts)
		&"pass":
			parts.append("at once · changes places with the nearest own Copy, whose waiting attack goes with it")
			return " · ".join(parts)
		&"tide":
			parts.append("at once · every Flow on the board turns the way it faces")
			return " · ".join(parts)
		&"brace":
			parts.append("itself · takes 1 less damage until its next turn · %d AP more in that turn" % c.damage)
			return " · ".join(parts)
		&"burnout":
			parts.append("itself · %d AP more now; its Copy falls at the end of its next turn" % c.damage)
			return " · ".join(parts)
		&"bloom":
			parts.append("itself · its own skill is %s wider for the rest of the battle (a rush 1 further; where there is no wider shape 1 more damage)" % ("one step" if c.damage == 1 else "%d steps" % c.damage))
			return " · ".join(parts)
		&"ward":
			parts.append("itself · the next skill that strikes it deals nothing%s" % (" · %d AP more in its next turn" % c.damage if c.damage > 0 else ""))
			return " · ".join(parts)
		&"whet":
			parts.append("itself · its next announced attack deals %d more damage · 1 AP more in its next turn" % c.damage)
			return " · ".join(parts)
		&"tailwind":
			parts.append("itself · %d Movement more" % c.damage)
			return " · ".join(parts)
		&"quicken":
			parts.append("itself · %d Speed more in the next round" % c.damage)
			return " · ".join(parts)
		&"hatch":
			parts.append("fells itself · every Copy its Statue misses comes at the start of the next round")
			return " · ".join(parts)
		&"gather":
			parts.append("at once · %d AP more in its next turn" % c.damage)
			return " · ".join(parts)
		&"wind":
			parts.append("ends the turn · its Movement is full again")
			if c.damage > 0:
				parts.append("%d AP more in its next turn" % c.damage)
			return " · ".join(parts)
		&"overdrive":
			parts.append("ends the turn · two turns in the next round, the second after every monster has had one; nothing is announced in the second")
			if c.damage > 0:
				parts.append("%d AP more in the first of them" % c.damage)
			return " · ".join(parts)
	if c.damage > 0:
		parts.append("%d damage" % c.damage)
	if c.push > 0:
		parts.append("pushes %d" % c.push)
	elif c.push < 0:
		parts.append("pulls %d" % -c.push)
	if c.kind != &"dash" and c.kind != &"leap":
		parts.append(shape)
	if ALSO.has(c.get("also", &"")):
		parts.append(ALSO[c.also])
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
		&"now": text = "%s at once%s, on Copies only: a Statue takes no hit." % ["Every announced attack of your Copies acts" if flags.has(&"all") else "The announced attack of an own Copy acts", (", with %d more damage" % c.damage) if c.damage > 0 else ""]
		&"break": text = "Breaks off %s%s." % ["every announced attack of the enemies" if flags.has(&"all") else "the announced attack of an enemy", (" and deals %d damage to its Copy" % c.damage) if c.damage > 0 else ""]
		&"bolt": text = "Announced: %d damage to every Copy on %s; a Statue takes no hit, at the start of the next turn of the Copy in whose turn it is called." % [c.damage, where]
		&"guard": text = "%s no damage until its next turn begins." % ("An own Copy takes" if c.shape == &"single" else "An own Copy and the own ones around it take")
		&"trade": text = "Two of your Copies change places."
		&"still": text = "Takes two uses. An enemy Copy sits out its next turn."
	for f in flags:
		if TAMER_FLAGS.has(f) and f != &"all":
			text += " " + TAMER_FLAGS[f]
	if int(c.get("uses", 1)) > 1:
		text += " %d times per battle." % c.uses
	return text
