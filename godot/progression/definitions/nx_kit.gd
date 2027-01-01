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
	&"price": "the own Copy falls for it", &"line": "its squares are the line between two own bodies",
}

## To whom.
const WHOM := {
	&"self": "its own Copy", &"target": "who it hits", &"first": "the first in the way or ahead", &"way": "who stands in the way",
	&"beside": "the squares around", &"enemy": "enemies, hit or not", &"ally": "other own Copies", &"all": "every other Copy",
	&"statue": "its Statue, or an own one", &"square": "squares of the board", &"feller": "who fells it",
}

## When.
const WHEN := {
	&"use": "as the skill is used", &"announce": "as an attack is announced", &"act": "as an announced attack acts",
	&"begin": "as a round or its turn begins", &"rest": "in or after a turn with few steps or none",
	&"step": "as it moves", &"stand": "by where it stands", &"call": "as a Copy is called", &"fall": "as a Copy falls",
	&"fell": "as it fells a Copy", &"struck": "as it is struck", &"enter": "as an enemy comes near or leaves",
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
	&"damage": "damage target use once", &"push": "push target use once", &"cost": "cost self use once",
	&"reach": "run self use once", &"hits": "power target use once", &"uses": "uses self use battle", &"larger": "squares self use once",
	&"shape": "squares self use once", &"price": "price self use once",
}

## What an attack does as it is announced (`NxSkill.announces`), or whom it does it to.
const ANNOUNCES := {
	&"pull": "pull enemy announce once", &"push": "push enemy announce once", &"hold": "hold enemy announce next",
	&"slow": "speed enemy announce round", &"turn": "attack enemy announce once", &"far": "squares self announce once",
	&"statue": "origin self announce once",
}

## What a Copy does to who fells it (`NxUnit.felled`).
const FELLED := {
	&"damage": "damage feller fall once", &"home": "place feller fall once", &"onto": "place feller fall once",
}

## The kinds of skills.
const KINDS := {
	&"strike": "damage target use once", &"surge": "damage target act once",
	&"dash": "run self use once + damage first use once",
	&"move": "run self use once", &"terrain": "block square use battle",
	&"tide": "flow square use battle", &"turn": "attack target use once", &"delay": "attack target use once",
	&"breakoff": "attack target use once", &"hold": "hold target use next", &"exchange": "place ally use once", &"burrow": "place self use once",
	&"grow": "hp self use battle", &"nourish": "hp ally use battle", &"quills": "damage enemy enter next",
	&"stand": "still self use next", &"tailwind": "steps self use turn", &"toll": "push all use once", &"flight": "steps ally use once",
	&"flood": "damage enemy use once", &"gate": "push target use once + block square use battle",
	&"line": "damage enemy use once + line self use once", &"split": "copy self use battle",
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
	&"fromstatue": "origin self use turn", &"lead": "steps ally use next", &"glide": "steps self use turn",
	&"hold": "hold target use next", &"holdround": "hold beside use next", &"block": "block square use battle",
	&"atstatue": "origin self use once", &"atboth": "origin self use once", &"atcopies": "origin ally use once",
	&"rouse": "ap self act turn", &"held": "damage target if once",
	&"through": "squares way use once", &"ward": "cover self use next",
	&"twice": "uses self use turn", &"pilfer": "steal target use next", &"flarefall": "damage beside fell once",
	&"advance": "leap self use once",
	&"triumph": "ap self act turn",
	&"stoop": "leap self act once",
	&"splash": "damage beside act once",
	&"spreads": "squares self use battle",
	&"crossed": "squares self use once", &"carries": "push target use once",
}

## The passives.
const TRAITS := {
	&"updraft": "steps self announce few", &"runfirst": "run self use few", &"smooth": "over self step battle", &"deepsoil": "still self stand battle",
	&"firstspark": "squares self use few", &"breeze": "steps self call turn", &"wetfeet": "steps self stand turn", &"cairn": "block square call battle",
	&"sapling": "hp self call battle", &"burrs": "damage enemy enter few", &"warmup": "speed self begin round", &"dusk": "cover self call next",
	&"opensky": "over self step battle", &"ghostwalk": "over self step battle", &"irongarden": "damage enemy enter battle",
	&"stormspeed": "speed self always battle", &"shareddark": "cover ally use next", &"rubbled": "damage beside act once",
	&"flowstep": "over self step battle", &"statuepush": "statue statue use once", &"statuepull": "statue statue use once",
	&"brood": "place self call once",
	&"pursuit": "steps self use turn", &"suction": "steps enemy stand battle", &"burstout": "damage beside fall once + push beside fall once",
	&"lastcall": "copy statue announce once + turn self call round", &"bodiless": "spare self always battle", &"bloodscent": "damage target if once",
	&"grip": "damage target use once",
	&"evasive": "cover self struck battle", &"steadfast": "cover self struck battle",
	&"relentless": "uses self use turn", &"sure": "still self always battle", &"eager": "ap self call turn",
	&"monolith": "less self rest next", &"hunt": "ap self fell turn + uses self fell turn", &"firstblow": "turn self begin round",
	&"restless": "uses self use turn", &"overgrowth": "squares ally use battle",
	&"bankedheat": "still self announce next",
	&"kilnwall": "less self announce next", &"everhot": "squares self act few",
	&"anchored": "still self rest next", &"trample": "push way step once", &"seedflight": "steps self call turn",
	&"wellspring": "ap self call turn",
	&"tollspare": "spare ally use once",
	&"tollpin": "hold enemy use next",
	&"flightpush": "push way use once", &"flighthaste": "speed ally use round",
	&"relight": "copy statue fall round",
}

## No building block today: table → word → what makes it one. `NxKit.used` knows who has it.
const EXCEPTIONS := {
	KINDS = {
		&"usurp": "makes the waiting attack of an enemy its own",
	},
}
const TABLES := {EFFECTS = EFFECTS, ANNOUNCES = ANNOUNCES, FELLED = FELLED, KINDS = KINDS, MARKS = MARKS, ALSO = ALSO, TRAITS = TRAITS}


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
	var out := {EFFECTS = {}, ANNOUNCES = {}, FELLED = {}, KINDS = {}, MARKS = {}, ALSO = {}, TRAITS = {}}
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
		if sp.signature != &"":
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
	if s.price:
		_add(out, "EFFECTS", &"price", whose)
	_part(out, {effect = "announce", value = s.announces}, whose)
	for key: String in s.gives:
		_part(out, {effect = key, value = s.gives[key]}, whose)
	for up: Dictionary in s.upgrades:
		_part(out, up, whose)


static func _part(out: Dictionary, part: Dictionary, whose: String) -> void:
	match String(part.effect):
		"learn": _skill(out, StringName(part.value), whose)
		"trait": _add(out, "TRAITS", part.value, whose)
		"also", "twist": _add(out, "ALSO", part.value, whose)
		"announce", "felled":
			for key: String in part.value:
				_add(out, "ANNOUNCES" if part.effect == "announce" else "FELLED", key, whose)
		_: _add(out, "EFFECTS", part.effect, whose)


static func _add(out: Dictionary, table: String, word: StringName, whose: String) -> void:
	var its: Array = out[table].get_or_add(StringName(word), [])
	if not its.has(whose):
		its.append(whose)
