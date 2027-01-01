class_name NxKit
extends RefCounted
## The kit: what the battle knows, in the four parts of docs/battle/monsters.md §4, and every word of the data sorted into it. What growth brings
## has to be made of these (`tests/progression/test_kit.gd` fails for any other word). A new building block is a new rule of the battle.
##
## A line reads “what · on whom · when · how long”; two things at once are joined by “+”. What is none of this yet stands in `EXCEPTIONS`
## with what makes it one; that list may only get shorter. The shapes (`BattleTerms.SHAPES`) and the numbers are no part of it.

## The four parts: building block → in words.
## What happens.
const WHAT := {
	&"damage": "deals damage", &"squares": "more, other or chosen squares", &"power": "takes or gives Power", &"push": "pushes", &"pull": "pulls",
	&"place": "changes its place with somebody or moves it over", &"steps": "steps, free or more of them", &"run": "runs", &"leap": "leaps",
	&"over": "goes over what stands or lies in the way", &"origin": "goes out from elsewhere: the Statue, an own Copy", &"ap": "more AP",
	&"steal": "takes AP", &"cost": "costs less", &"uses": "more uses", &"turn": "another turn", &"speed": "Speed", &"hp": "HP for good",
	&"less": "less damage taken", &"cover": "no damage taken", &"spare": "the own side does no harm", &"still": "not moved", &"hold": "cannot step",
	&"attack": "turns, holds, delays or breaks off a waiting attack", &"block": "lays a Block", &"flow": "lays or turns a Flow",
	&"copy": "one Copy more or sooner", &"statue": "moves an own Statue",
}

## To whom.
const WHOM := {
	&"self": "its own Copy", &"target": "who it hits", &"first": "the first in the way or ahead", &"way": "who stands in the way",
	&"beside": "the squares around", &"enemy": "enemies, hit or not", &"ally": "other own Copies", &"all": "every other Copy",
	&"statue": "its Statue, or an own one", &"square": "squares of the board",
}

## When.
const WHEN := {
	&"use": "as the skill is used", &"announce": "as an attack is announced", &"act": "as an announced attack acts",
	&"begin": "as a round or its turn begins", &"end": "at the end of its turn, by what is left", &"rest": "in or after a turn with few steps or none",
	&"step": "as it moves", &"stand": "by where it stands", &"health": "by the HP it has", &"call": "as a Copy is called", &"fall": "as a Copy falls",
	&"fell": "as it fells a Copy", &"struck": "as it is struck", &"moved": "as it or somebody is moved", &"enter": "as an enemy comes near or leaves",
	&"always": "always", &"if": "if the target or the moment is right",
}

## How long, or how often.
const LAST := {
	&"once": "once, for this skill", &"turn": "this turn", &"next": "until or in the next turn", &"wait": "while the attack waits",
	&"round": "this round or the next", &"battle": "for good", &"few": "a counted number of times a battle",
}

## What an upgrade, a mastery, a body or an entry of the body changes by a number.
const EFFECTS := {
	&"hp": "hp self always battle", &"ap": "ap self always battle", &"movement": "steps self always battle", &"speed": "speed self always battle",
	&"power": "power statue always battle", &"copies": "copy statue always battle", &"copy_rounds": "copy statue fall battle",
	&"statue_moves": "statue statue use once", &"damage": "damage target use once", &"push": "push target use once", &"cost": "cost self use once",
	&"reach": "run self use once", &"hits": "power target use once", &"uses": "uses self use battle", &"larger": "squares self use once",
	&"shape": "squares self use once",
}

## The kinds of skills.
const KINDS := {
	&"strike": "damage target use once", &"surge": "damage target act once", &"shot": "damage first use once",
	&"dash": "run self use once + damage first use once", &"leap": "run self act once + damage first act once",
	&"jump": "leap self use once + damage beside use once", &"move": "run self use once", &"terrain": "block square use battle",
	&"tide": "flow square use battle", &"pool": "flow square use battle", &"turn": "attack target use once", &"delay": "attack target use once",
	&"breakoff": "attack target use once", &"hold": "hold target use next", &"exchange": "place ally use once", &"burrow": "place self use once",
	&"walk": "statue statue use once", &"grow": "hp self use battle", &"nourish": "hp ally use battle", &"quills": "damage enemy enter next",
	&"stand": "still self use next", &"tailwind": "steps self use turn", &"toll": "push all use once", &"flight": "steps ally use once",
	&"flood": "damage enemy use once", &"gate": "push target use once + block square use battle",
}

## The words of the basic skills (`NxMarks`): of a mark, an upgrade, a mastery of a pool.
const MARKS := {
	&"damage": "damage target use once", &"push": "push target use once",
	&"pull": "pull target use once", &"reach": "run self use once", &"shape": "squares self use once", &"bigger": "squares self use once",
	&"further": "squares self use once", &"heavy": "damage target use once + power target use once", &"along": "steps self use once",
	&"again": "uses self use turn", &"run": "run self use once", &"over": "over self use once", &"rooted": "origin self use once",
	&"passage": "leap self use few", &"join": "leap self use once", &"barge": "push way use once", &"castle": "place way use once",
	&"through": "over self use once", &"vault": "over self use once", &"tow": "pull beside use once", &"ram": "push first use once",
	&"shed": "block square use battle", &"first": "squares first use once", &"rush": "run self act once", &"throw": "place target use once",
	&"behind": "place target use once", &"trade": "place target use once", &"follow": "steps self use once",
	&"back": "steps self use once + pull target use once", &"flow": "flow square use battle", &"nail": "attack target use once",
	&"gather": "pull ally use once", &"wall": "block square use battle", &"thorns": "damage enemy enter next", &"barbs": "damage enemy enter wait",
	&"hp": "hp self use battle", &"hpshare": "hp ally use battle", &"cover": "cover self use few", &"coverfree": "uses self use battle",
	&"stoke": "squares self use next", &"haste": "speed self use round", &"hasteshare": "speed ally use round", &"gain": "ap self use next",
	&"root": "still self use next", &"anchor": "still self announce wait", &"brace": "less self announce wait", &"spare": "spare ally use once",
	&"send": "steps ally use once", &"sendall": "steps ally use once", &"step": "steps self use turn", &"stepafter": "steps self act turn",
}

## What a skill does besides.
const ALSO := {
	&"fromstatue": "origin self use turn", &"lead": "steps ally use next", &"sap": "hp self announce battle", &"glide": "steps self use turn",
	&"moat": "origin self use once", &"hold": "hold target use next", &"block": "block square use battle", &"gather": "ap self act turn",
	&"rouse": "ap self act turn", &"flowon": "flow square use battle", &"embers": "damage target fall battle", &"held": "damage target if once",
	&"through": "squares way use once", &"onward": "run self fell once", &"ward": "cover self use next", &"fury": "turn self fell round",
	&"twice": "uses self use turn", &"pilfer": "steal target use next", &"flarefall": "damage beside fell once", &"wallin": "block square use battle",
	&"both": "squares self use once", &"switch": "place ally use once", &"early": "cost self if once", &"bigger": "damage target if once",
	&"advance": "leap self use once", &"home": "leap self use once", &"reverse": "attack target use once", &"hasten": "speed self use round",
	&"undertow": "flow square use battle", &"slow": "speed target use round", &"triumph": "ap self act turn", &"host": "origin ally use once",
	&"twin": "origin self use once", &"cloud": "origin ally use once + spare ally use once", &"cloud2": "origin ally use once + spare ally use once",
	&"gate": "origin self use once", &"gate2": "origin self use once", &"lob": "squares self use once", &"lobany": "squares self use once",
	&"geyser": "squares self use once", &"sail": "run self act once", &"stoop": "leap self act once", &"steady": "squares self rest once",
	&"patient": "cost self rest once", &"strider": "cost self use once", &"omen": "attack self announce wait", &"reel": "pull enemy announce once",
	&"clutch": "hold enemy announce next", &"turnround": "attack enemy announce once", &"shake": "push beside announce once",
	&"afterstep": "steps self announce once", &"splash": "damage beside act once", &"pincer": "power target if once", &"breed": "copy statue fell once",
	&"breednow": "copy statue fell once + turn self call round", &"homeward": "leap self use once + cover self use next",
	&"spreads": "squares self use battle", &"rubble": "damage beside use once", &"runs": "damage target if once", &"unseen": "damage target if once",
	&"crossed": "squares self use once", &"carries": "push target use once", &"mire": "hold target use next", &"giant": "damage target if once",
	&"swept": "damage target if once", &"wallall": "block square use battle", &"closed": "damage target if once", &"distant": "damage target if once",
}

## The passives.
const TRAITS := {
	&"updraft": "steps self announce few", &"runfirst": "run self use few", &"smooth": "over self step battle", &"deepsoil": "still self stand battle",
	&"firstspark": "squares self use few", &"breeze": "steps self call turn", &"wetfeet": "steps self stand turn", &"cairn": "block square call battle",
	&"sapling": "hp self call battle", &"burrs": "damage enemy enter few", &"warmup": "speed self begin round", &"dusk": "cover self call next",
	&"opensky": "over self step battle", &"ghostwalk": "over self step battle", &"irongarden": "damage enemy enter battle",
	&"stormspeed": "speed self always battle", &"shareddark": "cover ally use next", &"rubbled": "damage beside act once",
	&"flowstep": "over self step battle", &"statuepush": "statue statue use once", &"statuepull": "statue statue use once",
	&"heavy": "still self always battle", &"braced": "cover self announce wait", &"planted": "ap self rest next", &"brood": "place self call once",
	&"pursuit": "steps self use turn", &"suction": "steps enemy stand battle", &"burstout": "damage beside fall once + push beside fall once",
	&"veil": "cover self begin round", &"veilcall": "cover self call round", &"ashes": "ap ally fall next",
	&"lastcall": "copy statue announce once + turn self call round", &"bodiless": "spare self always battle", &"bloodscent": "damage target if once",
	&"grip": "damage target use once", &"juggernaut": "push target use once + damage target use once", &"stubborn": "ap self moved next",
	&"raptor": "ap self step turn", &"evasive": "cover self struck battle", &"steadfast": "cover self struck battle",
	&"relentless": "uses self use turn", &"stride": "steps self step battle", &"sure": "still self always battle", &"eager": "ap self call turn",
	&"monolith": "less self rest next", &"hunt": "ap self fell turn + uses self fell turn", &"firstblow": "turn self begin round",
	&"reserve": "ap self end next", &"restless": "uses self use turn", &"overgrowth": "squares ally use battle", &"flutter": "steps self announce once",
	&"flutter2": "steps self announce once", &"petalveil": "still self announce next + cover self announce next", &"chorus": "speed self stand round",
	&"choir": "ap self stand turn", &"supple": "ap self moved next + steps self moved next",
	&"flowfed": "still self always battle + ap self stand turn", &"bouldered": "still self stand battle", &"boulderskin": "less self stand battle",
	&"pearl": "ap self stand turn", &"pearl2": "ap self stand turn", &"clamshut": "cover self stand battle", &"firststep": "steps self step turn",
	&"firststep2": "steps self step turn", &"riptide": "steps self use turn", &"riptide2": "steps self use turn",
	&"feast": "hp self fell battle + ap self fell battle", &"plate": "cover self begin round", &"plateshare": "cover ally begin round",
	&"ringing": "steal enemy struck next", &"slipstream": "ap self step turn", &"slipstream2": "ap self step turn", &"mistbody": "cover self step next",
	&"dowry": "hp self call battle", &"longveil": "flow square step battle", &"flowspeed": "speed self begin round",
	&"nightbloom": "ap self begin battle", &"nightdrift": "steps self begin battle", &"earlydusk": "ap self begin battle",
	&"mourning": "hp self fall battle", &"wake": "ap self fall next", &"mournall": "hp self call battle", &"carrion": "ap self fall battle",
	&"carrion2": "ap self fall battle", &"carrionfeast": "ap self fall battle", &"ironmane": "less self stand battle",
	&"manehold": "still self stand battle", &"bloodup": "ap self stand turn", &"pride": "less self stand battle + less ally stand battle",
	&"ironskin": "less self always battle", &"onrush": "steps self struck next + ap self struck next", &"bankedheat": "still self announce next",
	&"kilnwall": "less self announce next", &"everhot": "squares self act few", &"strongback": "ap self health turn",
	&"bearstand": "still self health battle", &"greatbear": "ap self health turn", &"longsleep": "hp self rest battle",
	&"overgrown": "hp self begin battle", &"idlemoss": "hp self rest battle", &"oldidol": "ap self begin battle", &"oldmoss": "hp self call battle",
	&"uncoil": "steps self act battle", &"uncoilpush": "push beside act once", &"uncoilap": "ap self act turn", &"prowl": "steps self stand battle",
	&"prowlnear": "steps self stand battle", &"ambush": "ap self stand turn", &"lastember": "steps self health turn",
	&"emberspeed": "speed self health round", &"emberlarge": "squares self health battle", &"undying": "less self struck few",
	&"slide": "steps self moved turn", &"longslide": "flow self moved battle", &"rapids": "flow enemy moved battle", &"riverborn": "ap self moved next",
	&"slickfur": "cover self moved next", &"anchored": "still self rest next", &"trample": "push way step once", &"seedflight": "steps self call turn",
	&"strucktree": "ap self struck battle", &"struckspeed": "speed self struck round", &"strucklarge": "squares self struck battle",
	&"stillmind": "speed self rest round", &"stillguard": "cover self rest next", &"insight": "ap self rest next", &"stormfront": "ap self begin turn",
	&"stormwing": "steps self begin turn", &"stormeye": "cover self begin next", &"deepwell": "ap self end next", &"wellspring": "ap self call turn",
	&"wellhp": "hp self end battle", &"sharedwell": "ap ally end next", &"glide": "steps self end next", &"tailfeathers": "speed self end round",
	&"grasp": "pull enemy announce once", &"grasp3": "pull enemy announce once", &"graspap": "ap self announce next",
	&"grasphold": "hold enemy announce next", &"tigerpounce": "leap self act once", &"tigerpounce2": "leap self act once",
	&"tigerpouncefree": "steps self act turn", &"tigerpounceover": "leap self act once", &"tollspare": "spare ally use once",
	&"tollpin": "hold enemy use next", &"slipstep": "steps self use turn", &"hamstring": "hold target use next + steal target use next",
	&"halfturn": "place target use once + hold target use next", &"dizzy": "attack target use once", &"snap": "hold enemy enter next",
	&"snapwide": "hold enemy enter next", &"snapslow": "speed enemy enter round", &"jaws": "damage target if once",
	&"drown": "damage enemy moved once + hold enemy moved next", &"sandward": "cover self use next", &"quicksand": "hold beside use next",
	&"echowide": "squares self act once", &"flightpush": "push way use once", &"flighthaste": "speed ally use round",
	&"sownall": "copy statue use once", &"gatepin": "hold target use next", &"fairyring2": "squares self act once", &"ringhold": "hold enemy act next",
	&"bewitch": "hold target use next", &"witchstep": "steps self use turn", &"witchsteal": "steal target use next",
	&"witchturn": "attack target use once", &"digest": "ap self begin turn", &"threadap": "ap self struck next", &"thread2": "uses self struck few",
	&"threadhold": "damage enemy struck once + hold enemy struck next", &"static": "steal enemy struck turn", &"staticslow": "speed enemy struck round",
	&"staticdeep": "steal enemy struck next", &"staticwide": "steal enemy struck turn", &"impale": "damage enemy enter wait",
	&"impalehold": "hold enemy enter next", &"larder": "ap self fell next", &"ballpush": "push beside act once", &"ballward": "cover self act next",
	&"gnawap": "ap self use turn", &"mound": "copy statue use once", &"shock": "push beside announce once", &"shock2": "push beside announce once",
	&"shockslow": "speed enemy announce round", &"shockstatue": "push beside announce once", &"twopools": "flow square use battle",
	&"relight": "copy statue fall round", &"haze": "steal enemy announce next", &"hazewide": "squares self announce once",
	&"hazegain": "ap self announce next", &"pyrewide": "squares self fall once", &"blindslow": "speed enemy announce round",
	&"blindall": "hold enemy announce next", &"farfork": "squares self act once", &"sown": "copy statue act once", &"sownap": "ap self call turn",
}

## No building block today: table → word → what makes it one. `NxKit.used` knows who has it.
const EXCEPTIONS := {
	KINDS = {
		&"slip": "runs past somebody and pushes it the other way",
		&"whirl": "moves others round itself, off every straight line",
		&"cord": "its squares are the line between two own bodies",
		&"rockburst": "its squares lie around a Block it breaks",
		&"gnaw": "takes a Block off the board for HP",
		&"swallow": "takes a Copy off the board for a time",
		&"usurp": "makes the waiting attack of an enemy its own",
		&"blast": "the own Copy falls as the price",
		&"snuff": "the own Copy falls as the price",
		&"split": "one Copy becomes two other ones",
	},
	MARKS = {
		&"ride": "a run a Flow bends and does not end",
	},
	ALSO = {
		&"chain": "goes on from the one struck to another",
		&"chainall": "goes on from the one struck to all others",
		&"late": "its way is chosen only as it acts",
		&"column": "passes Blocks and the own side on its way",
		&"river": "a Flow bends its squares",
		&"conduct": "its squares go on through everyone in a row",
		&"shrapnel": "a Block in its squares makes more of them",
		&"halve": "damage counted from the HP of the target",
		&"vise": "damage counted from the HP of the target",
		&"swallow": "takes a Copy off the board for a time",
	},
	TRAITS = {
		&"aloft": "four things in one",
		&"sting": "who fells it falls too, whatever HP it has",
		&"paperkite": "Movement stands in for HP",
		&"thread": "a Copy that falls comes back",
		&"echo": "an attack that has acted waits again",
		&"echo2": "an attack that has acted waits again",
		&"pyre": "a waiting attack acts out of its turn",
		&"fairyring": "a second set of squares, of another kind",
		&"ball": "a second set of squares, of another kind",
		&"blind": "a second set of squares, of another kind",
	},
}
const TABLES := {EFFECTS = EFFECTS, KINDS = KINDS, MARKS = MARKS, ALSO = ALSO, TRAITS = TRAITS}


## The word of a mark without what only counts it or asks for it (`NxMarks.put`).
static func mark_word(key: String) -> StringName:
	for before in ["more_", "least_", "if_hp_"]:
		key = key.trim_prefix(before)
	return StringName(key.trim_suffix("_uses"))


## The lines of a word, as lists of four building blocks; [] for an exception and for a word that is not known.
static func lines(table: String, word: StringName) -> Array:
	return Array(String(TABLES[table].get(word, "")).split(" + ", false)).map(func(line: String) -> PackedStringArray: return line.split(" "))


## Every word the data use: table → word → who has it.
static func used() -> Dictionary:
	var out := {EFFECTS = {}, KINDS = {}, MARKS = {}, ALSO = {}, TRAITS = {}}
	for basic in NxMarks.BASIC:
		_skill(out, basic, "every pool")
	for e in NxStats.BODY:
		for key: String in e.gives:
			_add(out, "EFFECTS", key, "the body")
	for word in NxDrawnTree.FOR_ALL:
		_add(out, "TRAITS", word, "every pool")
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var t := NxContent.tree(id)
		for up: Dictionary in NxBasics.upgrades_of(id) + t.masteries:
			for fx: Dictionary in up.get("on", {}).values():
				for key: String in fx:
					_add(out, "MARKS", mark_word(key), t.display_name)
			if up.has("effect"):
				_part(out, up, t.display_name)
		for word in t.passives:
			_add(out, "TRAITS", word, t.display_name)
		for sk in t.cards:
			_skill(out, sk, t.display_name)
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		_skill(out, sp.signature, sp.display_name)
		for m: Dictionary in sp.masteries:
			for part: Dictionary in [m] + m.get("more", []):
				_part(out, part, sp.display_name)
	return out


static func _skill(out: Dictionary, id: StringName, whose: String) -> void:
	var s := NxContent.skill(id)
	if s.kind != &"passive":
		_add(out, "KINDS", s.kind, whose)
	for word: StringName in [s.also] + s.twists:
		if word != &"":
			_add(out, "ALSO", word, whose)
	for key: String in s.gives:
		_part(out, {effect = key, value = s.gives[key]}, whose)
	for up: Dictionary in s.upgrades:
		_part(out, up, whose)


static func _part(out: Dictionary, part: Dictionary, whose: String) -> void:
	match String(part.effect):
		"learn": _skill(out, StringName(part.value), whose)
		"trait": _add(out, "TRAITS", part.value, whose)
		"also", "twist": _add(out, "ALSO", part.value, whose)
		_: _add(out, "EFFECTS", part.effect, whose)


static func _add(out: Dictionary, table: String, word: StringName, whose: String) -> void:
	var its: Array = out[table].get_or_add(StringName(word), [])
	if not its.has(whose):
		its.append(whose)
