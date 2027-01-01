class_name CardLines
extends RefCounted
## The short form of a card, as the battle and the setup show it: one line of facts, always in the same order (AP, uses,
## when, damage, Power, push, squares), then one short line for each thing the skill does besides. The usual is left out:
## a skill acts at once unless it says “announced”; ▲ takes 1 Power from an exposed Statue; the signs are ▲ Strike, ◆ Surge, ● any other skill, ○ a passive. “Held”: cannot step in its next
## turn. The full sentences stand in `BattleTerms` and are shown by the overview and the hover of a button.

## The most characters a short line has.
const MOST := 72

## What a shape takes.
const SHAPES := {
	&"front": "square ahead", &"line2": "line of 2", &"line3": "line of 3", &"far": "2nd square ahead",
	&"reach23": "2nd and 3rd square ahead", &"reach234": "2nd to 4th square ahead", &"arc": "3×1 ahead", &"wide": "3×2 ahead", &"cross": "cross, 2 ahead",
	&"block": "3×3 ahead", &"ring": "4 around", &"ring2": "2 in all 4 directions", &"burst": "all within 2 steps",
	&"circle": "8 around", &"hammer": "square ahead and 3 behind it", &"claws": "4 diagonals", &"cup": "cup, 2 ahead",
	&"bend": "line of 3, then right", &"row": "3×1, 2 ahead", &"rows": "3×2, 2 ahead", &"legs": "4 knight's moves ahead",
	&"alllegs": "8 knight's moves", &"ray": "whole line ahead", &"wings": "2 on each side of the square ahead",
	&"span": "5×1 ahead", &"halo": "2nd square in all 4 directions", &"moon": "8 exactly 2 steps away",
	&"zigzag": "zigzag of 4, to the right", &"longzigzag": "zigzag of 6, to the right", &"spot": "one square",
	&"plus": "a square and 4 around it", &"broadside": "both sides of the next 2", &"longbroadside": "both sides of the next 3",
}

## Kinds whose `damage` is no damage but what they give or ask for.
const GIVING: Array[StringName] = [&"gnaw", &"swallow", &"aid"]

## What a kind of skill does, where the facts do not say it: `{d}` its damage, `{r}` its reach.
const KINDS := {
	&"swap": "changes places with the first monster there",
	&"cord": "hits enemies between it and its Statue or an own Copy",
	&"flood": "hits every enemy Copy on a Flow",
	&"rockburst": "breaks a Block within {r} ahead, hits 8 around it, own Copies too",
	&"turn": "waiting attacks there now face the way it faces",
	&"delay": "enemy attacks waiting there act a turn later, once",
	&"usurp": "takes over the first enemy attack waiting there; ends the turn",
	&"hold": "enemies there are held",
	&"shot": "the first monster only",
	&"throw": "throws the Copy ahead onto the free square behind itself",
	&"drive": "pushes the one ahead up to {r} and follows",
	&"shed": "moves up to {r} ahead and leaves a Block",
	&"grip": "takes the Copy there along on its steps this turn",
	&"castle": "changes places with its Statue, {r} apart at most",
	&"join": "goes beside another own Copy or its Statue",
	&"runner": "next skill goes out from its Statue or an own Copy; no rush or leap",
	&"breakoff": "breaks off the first enemy attack waiting there",
	&"blast": "its Copy falls; hits own Copies too",
	&"stand": "nothing moves it until its next turn",
	&"split": "becomes two Copies with {d} HP and {r} Movement, from next round",
	&"nourish": "every other own Copy +{d} HP, for good",
	&"stoke": "next ◆ Surge {d} size larger",
	&"barb": "next ◆ Surge while it waits: +{d} dmg to who comes into it",
	&"ebb": "next ◆ Surge: {d} free step after announcing",
	&"quills": "until its next turn: {d} dmg to enemies that come beside it",
	&"grow": "+{d} HP, for good",
	&"usher": "the nearest other own Copy goes up to {r} the way it faces",
	&"exchange": "changes places with an own Copy, wherever it stands",
	&"ward": "the next skill that hits it deals nothing",
	&"tailwind": "+{d} Movement",
	&"quicken": "+{d} Speed next round",
	&"gather": "+{d} AP next turn",
	&"toll": "moves every other Copy on the board",
	&"slip": "runs past the Copy ahead and pushes it the other way",
	&"flight": "every own Copy flies up to {r} the way it faces",
	&"wake": "runs up to {r} ahead and leaves Flows behind it",
	&"whirl": "other Copies there go a quarter turn round it, clockwise",
	&"gate": "then lays Blocks on the free squares there",
	&"swallow": "swallows an enemy Copy with {d} HP or less, 3 rounds at most",
	&"gnaw": "eats a Block there: +{d} HP",
	&"pool": "lays Flows there that run round it, clockwise",
	&"snuff": "its Copy falls; breaks off enemy attacks waiting there",
	&"burrow": "changes places with any Block on the board",
	&"walk": "its Statue goes to a free square within {r}",
}

## What an `aid` gives the own Copy it is aimed at (`BattleTerms.AIDS`).
const AIDS := {
	&"stoke": "an own Copy there: next ◆ Surge {d} size larger",
	&"hp": "an own Copy there: +{d} HP, for good",
	&"shield": "an own Copy there: the next skill that hits it deals nothing",
	&"pace": "an own Copy there: +{d} Movement next turn",
	&"root": "an own Copy there: nothing moves it until its next turn",
}

## What a skill does besides (`BattleTerms.ALSO`); `{n}`: its reach.
const ALSO := {
	&"fromstatue": "its next skill this turn goes out from its Statue",
	&"rise": "once it has acted: next ◆ Surge 1 size larger, does not add up",
	&"quickens": "on announcing: +10 Speed next round",
	&"shroud": "on announcing: the next skill that hits its Copy deals nothing",
	&"share": "own Copies beside its Copy get the same",
	&"flowfar": "its Flows reach 1 square further",
	&"sharper": "while it waits: +1 dmg to who comes into it",
	&"rootfast": "then nothing moves its Copy until its next turn",
	&"lead": "then the nearest other own Copy: +1 Movement next turn",
	&"tow": "takes the enemy Copy it hits along on its steps this turn",
	&"trade": "then changes places with the enemy Copy hit on the square ahead",
	&"riposte": "while it waits: 1 dmg to enemies that come into it, once a turn",
	&"sap": "on announcing: +1 HP, 2 at most",
	&"cover": "on announcing: a Block beside its Copy, side of your choice",
	&"cover2": "on announcing: Blocks on two opposite sides of its Copy",
	&"follow": "its Copy follows",
	&"toward": "the Flow carries toward its Copy",
	&"glide": "then +1 Movement",
	&"moat": "around its Statue, not its Copy",
	&"flowunder": "leaves a Flow under the target, the way it was pulled",
	&"hold": "enemies hit are held",
	&"block": "leaves Blocks on its free squares",
	&"flow": "leaves Flows toward its Copy",
	&"gather": "+2 AP in the turn it acts",
	&"rouse": "+1 AP in the turn it acts",
	&"flowon": "leaves Flows the way it faces",
	&"embers": "+1 dmg once an own Copy has fallen",
	&"held": "+1 dmg to who is held already",
	&"through": "runs through everyone, onto the last free square",
	&"onward": "runs on over who falls",
	&"back": "then runs back",
	&"veer": "after a hit on an enemy Copy: 1 free step",
	&"ward": "then the next skill that hits its Copy deals nothing",
	&"pyre": "around every own Copy, own side unhurt; then all own Copies fall",
	&"fury": "fells an enemy Copy: extra turn at the end of the round",
	&"swallow": "swallows the first enemy Copy hit with 2 HP or less, 3 rounds at most",
	&"twice": "twice a turn, the second time for 0 AP",
	&"pilfer": "steals 1 AP of the target's next turn, 1 a turn at most",
	&"flarefall": "who falls by it: 1 dmg to enemies on the 4 squares around",
	&"chain": "jumps to the nearest other enemy Copy within 2: 1 dmg",
	&"wallin": "leaves a Block behind the target, if free",
	&"both": "ahead and behind",
	&"switch": "then changes places with the nearest own Copy",
	&"early": "−1 AP while it acts first in the round, 1 at least",
	&"firm": "cannot be turned or broken off",
	&"bigger": "+1 dmg to who has more HP than its Copy",
	&"advance": "then its Copy goes to its furthest free square, straight ahead first",
	&"home": "then its Copy returns beside its Statue",
	&"reverse": "the target's waiting attack turns round",
	&"hasten": "then +10 Speed next round",
	&"undertow": "leaves a Flow under the target, toward the nearest edge",
	&"slow": "target −10 Speed next round",
	&"triumph": "takes Power from a Statue: +2 AP in that turn",
	&"late": "you choose its way only as it acts",
	&"column": "passes Blocks and own side; they do not count for its length",
	&"river": "Flows in its way bend it and do not count for its length",
	&"conduct": "runs on through everyone side by side with the target, Statues too",
	&"shrapnel": "a Block in it bursts: the 4 squares around are hit too",
	&"host": "from every own Copy at once",
	&"twin": "from its Copy and its Statue at once",
	&"lob": "on any square exactly {n} steps away",
	&"lobany": "on any square 2 to {n} steps away",
	&"geyser": "on a Flow within {n} steps",
	&"sail": "as it acts its Copy first sails ahead as far as free",
	&"stoop": "as it acts its Copy first leaps up to {n} ahead, over everything",
	&"steady": "1 size larger if its Copy has not stepped this turn",
	&"strider": "Movement pays for it before AP",
	&"omen": "stays on its squares when its Copy moves",
	&"reel": "on announcing: pulls enemy Copies in it 1 closer",
	&"clutch": "on announcing: enemy Copies in it are held",
	&"turnround": "on announcing: waiting attacks of enemies in it turn round",
	&"shake": "on announcing: pushes enemy Copies beside it 2 away",
	&"afterstep": "after announcing: 1 free step",
	&"splash": "light mark on the squares around it: 1 dmg",
	&"pincer": "+1 Power from a Statue another own Copy is on or beside",
	&"breed": "fells an enemy Copy: its Statue calls a missing Copy",
	&"breednow": "fells an enemy Copy: its Statue calls a missing one, which acts",
	&"homeward": "then back beside its Statue; the next skill that hits it deals nothing",
	&"spreads": "each use: 1 size larger for the battle",
	&"rubble": "1 dmg to enemies on the 4 squares around too",
	&"runs": "+1 dmg if it ran before it hit",
	&"unseen": "+1 dmg to who has an attack waiting that does not hold its Copy",
	&"halve": "dmg is half the target's HP, rounded up",
	&"vise": "dmg is half the target's HP, rounded up; the target is held",
	&"crossed": "on the diagonals too",
	&"cloud": "around every own Copy, enemies only",
	&"cloud2": "around every own Copy and its Statue, enemies only",
	&"patient": "−1 AP while its Copy has not stepped this turn, 1 at least",
	&"carries": "then the Flow carries the target",
	&"mire": "the target is held",
	&"giant": "+1 dmg for each HP the target has more than its Copy, 3 at most",
	&"swept": "+1 dmg to who was moved since its last turn began",
	&"wallall": "leaves Blocks on every free side of the target",
	&"chainall": "jumps to every other enemy Copy within 2: 1 dmg",
	&"closed": "+1 dmg if another side of the target is blocked",
	&"gate": "from its Statue",
	&"gate2": "from its Statue and its Copy",
	&"distant": "+1 dmg from 3 squares away on",
}

## Passives whose sentence is longer than a line (`BattleTerms.TRAITS`); the others are shown as they are.
const TRAITS := {
	&"updraft": "once a battle, on announcing: 1 free step",
	&"runfirst": "its first run in a battle goes 2 further",
	&"smooth": "its steps go over own Copies",
	&"deepsoil": "nothing moves it while it stands on its Statue",
	&"firstspark": "its first ▲ Strike or ◆ Surge in a battle: 1 size larger",
	&"breeze": "+1 Movement in the first turn of each Copy",
	&"wetfeet": "+1 Movement in a turn it begins on a Flow",
	&"cairn": "a Block beside its Statue with every new Copy",
	&"sapling": "every Copy after the first: +1 HP",
	&"burrs": "once a battle, on announcing: 1 dmg to enemies that come beside it",
	&"warmup": "+20 Speed in round 2",
	&"dusk": "every Copy after the first: the first skill that hits it deals nothing",
	&"opensky": "its steps go over others and Blocks",
	&"ghostwalk": "its steps go through others",
	&"irongarden": "its Thorns never end",
	&"stormspeed": "+20 Speed in every round",
	&"shareddark": "own Copies beside it get its Cover too",
	&"rubbled": "a Block its attack breaks: 1 dmg on the 4 squares around",
	&"flowstep": "a normal step ignores Flows; one it starts on still carries it",
	&"aloft": "not held, not carried; steps fly over others and may go 1 further",
	&"runup": "rushes go 1 square further",
	&"flyby": "first skill at once on an enemy Copy in a turn: 1 free step",
	&"planted": "stepped 1 square at most: +1 AP next turn",
	&"roots": "once a turn a Kin skill goes out from its Statue if only that reaches",
	&"brood": "a new Copy comes where one fell, if free",
	&"pursuit": "first time a turn it moves an enemy Copy at once: 1 free step",
	&"suction": "enemy Copies beside it pay 1 more for a step",
	&"burstout": "a Copy given up: 1 dmg to enemies beside it, all there pushed 2",
	&"veilcall": "no damage in the round its Copy is called",
	&"ashes": "its Statue: a Copy falls: +1 AP for the others, or for the next one",
	&"retaliation": "its Statue: an attack announced on it: its Copies +1 AP next turn",
	&"bodyguard": "its Statue: own Copy on/beside it falls for an announced hit",
	&"splinter": "its Statue: an attack announced on it: all beside it pushed 1",
	&"farcall": "its Statue: calls within 2 steps, nearest to an enemy Statue",
	&"lastcall": "its Statue: an attack announced on it: calls a missing Copy, which acts",
	&"freshcall": "its Statue: a new Copy has +1 AP in its first turn",
	&"wrath": "its Statue: in an enemy's announced attack: its Copies +2 dmg",
	&"bodiless": "own Copies' skills do not hurt it",
	&"bloodscent": "double dmg to a Copy that has lost HP",
	&"grip": "an enemy Copy it pulls at once takes 1 dmg",
	&"juggernaut": "push and pull +1; an enemy Copy it moves at once takes 1 dmg",
	&"stubborn": "after it was moved by others: +1 AP next turn",
	&"raptor": "+1 AP for every 2 squares it moves by itself in its turn, 3 at most",
	&"stride": "a paid step may go up to 2 squares further",
	&"fixedpoint": "hits at once pin the target's waiting attack to its squares; no rush",
	&"monolith": "stepped 1 square at most: −2 dmg taken until its next turn",
	&"hunt": "fells an enemy Copy at once: all AP and all skills again",
	&"firstblow": "acts first in the round: another turn at its end, no announcing",
	&"reserve": "keeps unused AP for its next turn, 4 at most",
	&"overgrowth": "its own card grows for all its Copies, later ones too",
	&"flutter": "after announcing: 1 free step, its squares go along",
	&"petalveil": "after announcing: not moved until its next turn, next hit deals nothing",
	&"chorus": "+5 Speed for each other own Copy, as a round begins",
	&"choir": "turn begins beside another own Copy: +2 AP",
	&"supple": "after it was moved by others: +2 AP and +2 Movement next turn",
	&"flowfed": "not carried by Flows; turn begins on one: +2 AP",
	&"pearl": "turn begins on or beside its Statue: +1 AP",
	&"riptide": "first skill in a turn that moves an enemy Copy: +2 Movement",
	&"riptide2": "Riptide works with every skill of a turn",
	&"feast": "each enemy Copy it fells: +1 HP and +1 AP for good, 3 times",
	&"plate": "the first skill that hits it in a round deals nothing",
	&"plateshare": "Bronze Plate covers own Copies beside it at round start too",
	&"ringing": "who hits its plate has −2 AP next turn",
	&"slipstream": "moved 2 squares by itself in its turn: +1 AP",
	&"mistbody": "Slipstream gave it AP: no damage until its next turn",
	&"longveil": "its first step in a turn leaves a Flow, the way it went",
	&"flowspeed": "+10 Speed for each Flow as a round begins, 50 at most",
	&"mourning": "any other Copy falls: +1 HP, 3 at most",
	&"mournall": "a new Copy: +1 HP for each Copy fallen in the battle, 3 at most",
	&"carrion": "+1 AP every turn once an own Copy has fallen",
	&"carrionfeast": "Carrion counts fallen enemies too and gives 1 AP more",
	&"ironmane": "an enemy Copy beside it: −1 dmg taken",
	&"manehold": "an enemy Copy beside it: moved 1 square at most",
	&"bloodup": "turn begins beside an enemy Copy: +2 AP",
	&"pride": "Iron Mane takes off 2 and covers own Copies beside it",
	&"onrush": "each hit on it: +2 Movement and +1 AP next turn",
	&"bankedheat": "on announcing: nothing moves it until its next turn",
	&"kilnwall": "on announcing: −1 dmg taken until its next turn",
	&"everhot": "the first ◆ Surge of each Copy is 2 sizes larger",
	&"greatbear": "turn begins with 6 HP or more: another +2 AP",
	&"longsleep": "a turn without steps and skills: +1 HP, 3 at most",
	&"overgrown": "+1 HP each round after it came, 3 at most",
	&"idlemoss": "stepped 1 square at most: +1 HP, 3 at most",
	&"oldidol": "Overgrowth gave it 3 HP: +2 AP every turn",
	&"oldmoss": "a new Copy has the HP of Overgrowth since round 1",
	&"uncoil": "its announced attack has acted: +2 Movement",
	&"uncoilpush": "its announced attack has acted: all beside it pushed 1",
	&"uncoilap": "its announced attack has acted: +2 AP next turn",
	&"prowl": "steps are free with no enemy Copy within 3 squares",
	&"ambush": "turn begins with no enemy Copy within 2 squares: +2 AP",
	&"emberlarge": "with 1 HP: ◆ Surge 2 sizes larger",
	&"undying": "the first blow that would fell it leaves 1 HP, once a Copy",
	&"riverborn": "carried by a Flow: +2 AP next turn, once a turn",
	&"slickfur": "carried by a Flow: no damage until its next turn",
	&"anchored": "a turn without a step: not moved until its next turn",
	&"trample": "steps push a Copy or Block in the way 1 on",
	&"strucktree": "each hit that takes HP: +1 AP every turn, 2 at most",
	&"struckspeed": "Struck Tree gives +10 Speed next round too",
	&"strucklarge": "Struck Tree makes its ◆ Surge 1 size larger for the battle too",
	&"stillmind": "a turn without a step: +10 Speed next round",
	&"stillguard": "a turn without a step: the next skill that hits it deals nothing",
	&"insight": "a turn without a step: +2 AP next turn",
	&"stormfront": "its turn comes before all enemy Copies: +1 AP",
	&"stormeye": "Storm Front gave it AP: no damage until its next turn",
	&"deepwell": "keeps unused AP for its next turn, 2 at most",
	&"sharedwell": "other own Copies get the AP Deep Well keeps too",
	&"glide": "each unused AP becomes 1 Movement next turn",
	&"tailfeathers": "unused Movement left: +10 Speed next round",
	&"paperkite": "unused Movement takes hits in place of HP, 1 for 1",
	&"grasp": "on announcing: pulls enemy Copies within 2 in all 4 directions 1",
	&"grasp3": "Abyssal Grasp reaches 3 and pulls 2",
	&"graspap": "Abyssal Grasp pulls anyone: +1 AP next turn",
	&"grasphold": "who Abyssal Grasp pulls is held",
	&"tigerpounce": "before its attack acts it leaps 1 ahead, if free",
	&"tigerpouncefree": "its attack has acted: 3 free steps in that turn",
	&"tigerpounceover": "Tiger Pounce leaps up to 3, over others",
	&"tollpin": "enemy Copies Toll hits are held",
	&"hamstring": "Slip Past holds the enemy Copy and steals 1 AP",
	&"halfturn": "Tail Whirl goes half a turn; enemy Copies moved are held",
	&"dizzy": "Tail Whirl turns the waiting attacks of enemies too",
	&"snap": "enemy Copies that come beside it are held",
	&"snapslow": "who Lure Light holds: −10 Speed next round",
	&"jaws": "+3 dmg to who is held",
	&"drown": "enemy Copies a Flow carries take 1 dmg and are held",
	&"sandward": "after Sand Dive the next skill that hits it deals nothing",
	&"quicksand": "Sand Dive holds enemy Copies beside it",
	&"echo": "its attack acts again at the start of its next turn",
	&"flighthaste": "who Moth Flight moves: +20 Speed next round",
	&"haze": "on announcing: enemy Copies in it −1 AP next turn, 1 at most",
	&"hazegain": "it gets the AP Heat Haze takes, 3 at most",
	&"pyre": "felled by an enemy's skill: its waiting attack acts at once",
	&"blind": "◆ Surge: light mark 2 off, your choice; on announcing holds who is there",
	&"blindslow": "who Blinding Flash holds: −10 Speed next round",
	&"farfork": "its light mark may lie 3 squares from its shape",
	&"sown": "its attack has acted: a missing Copy comes on a free square of it",
	&"gatepin": "enemy Copies Gate Slam hits are held",
	&"fairyring": "while its attack waits: light mark round its Statue, 1 dmg to enemies",
	&"fairyring2": "Fairy Ring reaches 2 in all 4 directions",
	&"ringhold": "enemy Copies Fairy Ring hits are held",
	&"bewitch": "enemy Copies it changes places with are held",
	&"witchstep": "changed places with an enemy: 1 free step",
	&"witchturn": "changed places with an enemy: its waiting attack turns round",
	&"digest": "while it has somebody swallowed: +2 AP each turn",
	&"thread": "once a battle a Copy felled by an enemy is back home with 1 HP",
	&"threadhold": "Silk Thread: the attacker takes 1 dmg and is held",
	&"static": "an enemy Copy that hits it at once loses its remaining AP",
	&"staticslow": "Static Scales: −10 Speed next round too",
	&"staticdeep": "Static Scales: −1 AP next turn too",
	&"staticwide": "Static Scales guard own Copies beside it too",
	&"impale": "its waiting attack: 1 dmg to enemies that step out, once a turn",
	&"impalehold": "who its waiting attack cuts is held",
	&"larder": "each enemy Copy its attack fells: +2 AP next turn",
	&"ball": "◆ Surge: light mark 2 off, your choice; then its Copy goes there",
	&"ballpush": "Ball Lightning pushes all around where it lands 1",
	&"ballward": "after Ball Lightning: no damage until its next turn",
	&"shock": "on announcing: all beside it pushed 1",
	&"shockslow": "enemy Copies Shock Wave hits: −10 Speed next round",
	&"shockstatue": "Shock Wave pushes enemy Copies around its Statue too",
	&"relight": "after Snuff Out its missing Copies come next round",
}

## What a signature skill that is always there gives, by its key (`BattleTerms.GIVES`).
const GIVES := {"hp": "%+d HP", "ap": "%+d AP", "movement": "%+d Movement", "speed": "%+d Speed", "copies": "%+d Copy at one time",
	"copy_rounds": "a missing Copy comes %d round sooner", "power": "%+d Power"}


static func trait_text(id: StringName) -> String:
	return TRAITS.get(id, BattleTerms.TRAITS[id][1])


## The one line of facts.
static func facts(c: Dictionary) -> String:
	if c.kind == &"passive":
		return "always"
	var parts: Array[String] = ["%d AP" % c.cost]
	var uses := int(c.get("uses", 0))
	if uses > 0:
		parts.append("once a battle" if uses == 1 else "%d× a battle" % uses)
	var waits: bool = c.kind in [&"surge", &"leap"]
	if waits:
		parts.append("announced")
	if c.kind in [&"dash", &"leap"]:
		parts.append("rush %d" % c.reach)
	elif c.kind == &"jump":
		parts.append("leap %d" % c.reach)
	if int(c.damage) > 0 and not c.kind in BattleTerms.SELF_KINDS and not c.kind in GIVING:
		if not c.get("also", &"") in [&"halve", &"vise"]:      # their line says it
			parts.append("%d dmg" % c.damage)
		if waits:
			parts.append("%d Power" % maxi(NxBattle.HIT_POWER, int(c.get("hits", 1))))
	if int(c.get("push", 0)) != 0:
		parts.append(("push %d" if c.push > 0 else "pull %d") % absi(c.push))
	if c.kind == &"move":
		parts.append("up to %d straight" % c.reach)
	if not c.kind in BattleTerms.NO_SHAPE:
		parts.append(SHAPES[c.shape])
	return " · ".join(parts)


## What it does besides, a line each.
static func extras(c: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if c.kind == &"passive":
		for key: String in c.get("gives", {}):
			out.append(trait_text(StringName(c.gives[key])) if key == "trait" else GIVES[key] % c.gives[key])
		return out
	if KINDS.has(c.kind):
		out.append(_filled(KINDS[c.kind], c))
	elif c.kind == &"aid":
		out.append(_filled(AIDS[c.also], c))
	match c.kind:
		&"terrain":
			out.append("lays Blocks" if c.get("lays", &"block") == &"block" else ("lays Flows" if c.get("also", &"") == &"toward" else ("lays Flows toward the square between them" if c.shape == &"cup" else "lays Flows the way it faces")))
			if int(c.damage) > 0:
				out.append("dmg to enemies that stand there")
		&"jump":
			if int(c.damage) > 0:
				out.append("hits Copies on the 4 squares around where it lands, own ones too")
		&"tide": out.append("%surns every Flow the way it faces" % ("lays a Flow ahead, then t" if int(c.reach) > 0 else "t"))
		&"grip", &"runner":
			if int(c.reach) > 0:
				out.append("%+d Movement this turn" % c.reach)
		&"stand":
			if int(c.damage) > 0:
				out.append("−1 dmg taken until then")
		&"split": out.append("needs more than %d Power" % NxBattle.FALL_POWER)
		&"ward":
			if int(c.damage) > 0:
				out.append("%+d AP next turn" % c.damage)
	for word: StringName in [c.get("also", &"")] + c.get("twists", []):
		if ALSO.has(word):
			out.append(String(ALSO[word]).replace("{n}", str(int(c.reach))))
	out.append_array(BattleTerms.mark_texts(c))
	if int(c.get("speed", 0)) != 0:
		out.append(("%+d Speed" % c.speed).replace("-", "−"))
	return out


static func _filled(text: String, c: Dictionary) -> String:
	return text.replace("{d} size", "{d} size" if int(c.damage) == 1 else "{d} sizes").replace("{d}", str(int(c.damage))).replace("{r}", str(int(c.reach)))


## The whole card: the facts, and under them what it does besides.
static func text(c: Dictionary) -> String:
	return "\n   + ".join([facts(c)] + extras(c))
