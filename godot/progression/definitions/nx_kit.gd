class_name NxKit
extends RefCounted
## The kit: what the battle knows, in the four parts of docs/battle/monsters.md §4, and every word of the data sorted into it. What growth brings
## has to be made of these (`tests/progression/test_kit.gd` fails for any other word). A new building block is a new rule of the battle.
##
## A line reads “what · on whom · when · how long”; two things at once are joined by “+”. What is none of this stands in no table, and the test
## fails. The shapes (`BattleTerms.SHAPES`) and the numbers are no part of it.

## The four parts: building block → in words.
## What happens.
const WHAT := {
	&"damage": "deals damage", &"squares": "more, other or chosen squares", &"power": "takes or gives Power", &"push": "pushes", &"pull": "pulls",
	&"place": "changes its place with somebody or moves it over", &"steps": "steps, free or more of them", &"run": "runs", &"leap": "leaps",
	&"over": "goes over what stands or lies in the way", &"origin": "goes out from elsewhere: the Statue, an own Copy", &"ap": "more AP",
	&"steal": "takes AP", &"cost": "costs less", &"uses": "more uses", &"turn": "another turn", &"speed": "Speed", &"hp": "HP for good",
	&"less": "less damage taken", &"cover": "no damage taken", &"spare": "the own side does no harm", &"still": "not moved", &"hold": "cannot step",
	&"attack": "turns, holds, delays, breaks off or takes over a waiting attack", &"block": "lays a Block", &"flow": "lays or turns a Flow",
	&"copy": "one Copy more or sooner", &"statue": "moves an own Statue",
	&"price": "what it costs beside AP: the own Copy, HP, an AP of the next turn", &"line": "its squares are the line between two own bodies",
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
	&"step": "as it moves", &"stand": "by where it stands", &"call": "as a Copy is called", &"fall": "as a Copy falls",
	&"fell": "as it fells a Copy", &"struck": "as it is struck", &"enter": "as an enemy comes near or leaves",
	&"always": "always",
}

## How long, or how often.
const LAST := {
	&"once": "once, for this skill", &"turn": "this turn", &"next": "until or in the next turn", &"wait": "while the attack waits",
	&"round": "this round or the next", &"battle": "for good", &"few": "a counted number of times a battle",
}

## What a mastery, a passive of its own or an entry of the body changes by a number.
const EFFECTS := {
	&"hp": "hp self always battle", &"ap": "ap self always battle", &"movement": "steps self always battle", &"speed": "speed self always battle",
	&"power": "power statue always battle", &"copies": "copy statue always battle", &"copy_rounds": "copy statue fall battle",
}

## What an attack does as it is announced (`BattleTerms.announce_text`), or whom it does it to.
const ANNOUNCES := {
	&"pull": "pull enemy announce once", &"push": "push enemy announce once", &"hold": "hold beside announce next",
	&"slow": "speed enemy announce round", &"turn": "attack enemy announce once", &"far": "squares self announce once",
	&"statue": "origin self announce once",
}

## What a Copy does to who fells it (`NxUnit.felled`).
const FELLED := {
	&"damage": "damage feller fall once", &"home": "place feller fall once", &"onto": "place feller fall once",
}

## The kinds of skills: of the basic ones, of Split, and those a mark makes of a basic one.
const KINDS := {
	&"strike": "damage target use once", &"surge": "damage target act once", &"move": "run self use once", &"terrain": "block square use battle",
	&"grow": "hp self use battle", &"quills": "damage enemy enter next", &"stand": "still self use next + origin self use turn", &"tailwind": "steps self use turn",
	&"split": "copy self use battle",
	&"dash": "run self use once + damage way use once", &"line": "damage enemy use once + line self use once", &"flood": "damage enemy use once",
	&"toll": "push all use once", &"flight": "steps ally use once",
}

## The words of the marks (`NxMarks`).
const MARKS := {
	&"damage": "damage target use once", &"hits": "power target use once", &"cost": "cost self use once", &"uses": "uses self use battle",
	&"price": "price self use once", &"payhp": "price self use once", &"payap": "price self use next", &"wait": "attack self announce wait",
	&"push": "push target use once", &"pull": "pull target use once", &"reach": "run self use once", &"shape": "squares self use once", &"bigger": "squares self use once",
	&"further": "squares self use once", &"heavy": "damage target use once + power target use once", &"along": "steps self use once",
	&"again": "uses self use turn", &"run": "run self use once", &"over": "over self use once",
	&"rush": "run self act once", &"stoop": "leap self act once", &"stalk": "leap first use once",
	&"rooted": "origin self use once", &"atstatue": "origin self use once", &"atcopies": "origin ally use once",
	&"join": "leap ally use once", &"mirror": "place ally use once", &"burrow": "place self use once + block square use battle",
	&"barge": "push way use once", &"castle": "place way use once", &"through": "over self use once", &"vault": "over self use once",
	&"tow": "pull beside use once", &"ram": "push first use once", &"shed": "block square use battle",
	&"first": "squares first use once", &"throw": "place target use once + over target use once", &"behind": "place target use once", &"trade": "place target use once",
	&"shift": "place ally use once", &"homeward": "leap statue use once", &"advance": "leap self use once",
	&"follow": "steps self use once", &"back": "steps self use once + pull target use once",
	&"flow": "flow square use battle", &"wake": "flow square use battle", &"moat": "flow beside use battle", &"steer": "flow square use battle", &"carries": "push target use once",
	&"wall": "block square use battle", &"heap": "block square use battle", &"pen": "block square use battle", &"block": "block square use battle",
	&"blast": "push beside use once", &"eddy": "pull enemy use once",
	&"nail": "attack target use once", &"delay": "attack target use once", &"usurp": "attack target use once", &"turn": "attack target use once", &"breakoff": "attack target use once",
	&"hold": "hold target use next", &"holdround": "hold beside use next", &"slow": "speed target use round", &"becalm": "steps target use next", &"pilfer": "steal target use next",
	&"splash": "damage beside act once", &"crossed": "squares self use once", &"spare": "spare ally use once",
	&"gather": "pull ally use once", &"send": "steps ally use once", &"leadall": "steps ally use next",
	&"thorns": "damage enemy enter next", &"barbs": "damage enemy enter wait", &"thornshare": "damage enemy enter next",
	&"hp": "hp self use battle", &"nurse": "hp ally use battle", &"feed": "hp ally use battle", &"seed": "hp ally call battle",
	&"cover": "cover self use next", &"coverfree": "uses self use battle", &"veil": "cover ally use next",
	&"stoke": "squares self use next", &"fan": "squares ally use next", &"spreads": "squares self use battle",
	&"haste": "speed self use round", &"spur": "speed ally use round", &"howl": "speed ally use round", &"gain": "ap self use next",
	&"root": "still self use next", &"rootshare": "still ally use next", &"anchor": "still self announce wait", &"brace": "less self use next",
	&"step": "steps self use turn", &"stepafter": "steps self act turn", &"fleet": "steps self use next", &"lead": "steps ally use next", &"strafe": "run self use once + over self use once", &"trample": "push beside step once",
}

## The passives.
const TRAITS := {
	&"updraft": "steps self announce round", &"runfirst": "run self use round", &"smooth": "over self step battle", &"deepsoil": "still self stand battle",
	&"firstspark": "squares self use round", &"breeze": "steps self call turn", &"wetfeet": "steps self stand turn", &"cairn": "block square call battle",
	&"sapling": "hp self call battle", &"burrs": "damage enemy enter round", &"warmup": "speed self always battle", &"dusk": "cover self call next",
	&"opensky": "over self step battle", &"ghostwalk": "over self step battle", &"irongarden": "damage enemy enter battle",
	&"stormspeed": "speed self always battle", &"shareddark": "cover ally use next", &"rubbled": "damage beside act once",
	&"flowstep": "over self step battle", &"statuepush": "statue statue use once", &"statuepull": "statue statue use once",
	&"brood": "place self call once",
	&"pursuit": "steps self use turn", &"suction": "steps enemy stand battle",
	&"lastcall": "copy statue announce once + turn self call round", &"bodiless": "spare self always battle",
	&"evasive": "cover self struck battle",
	&"relentless": "uses self use turn", &"sure": "still self always battle", &"surefoot": "less self struck round", &"eager": "ap self call turn",
	&"hunt": "ap self fell turn + uses self fell turn",
	 &"overgrowth": "squares ally use battle",
	 &"everhot": "squares self act few",
	&"trample": "push way step once", &"seedflight": "steps self call turn",
	&"wellspring": "ap self call turn",

	&"relight": "copy statue fall round",
}

const TABLES := {EFFECTS = EFFECTS, ANNOUNCES = ANNOUNCES, FELLED = FELLED, KINDS = KINDS, MARKS = MARKS, TRAITS = TRAITS}

## Whose a row of the kit is (docs/battle/monsters.md §4, drafts): the row that tells an effect apart, “what on-whom how-long”, or with its
## “when” between where that tells it apart (it counts first) → a Kin or an Element (the id of its pool), `general`, `reserved` for the
## pools of single species, or `free`: what the basic skills of everybody do anyway. A Kin or an Element uses only its own rows, general
## and free ones; the own pool of a species those of its Kin and its Element, general, free and reserved ones. The Void is left out.
const OWNER := {
	"damage target once": &"free", "push target once": &"free", "pull target once": &"free", "squares self once": &"free",
	"squares first once": &"free", "run self once": &"free",
	"ap self battle": &"general", "hp self always battle": &"general", "steps self battle": &"general", "speed self always battle": &"general",
	"power statue battle": &"general", "power target once": &"general", "cost self once": &"general", "price self once": &"general",
	"price self next": &"general", "uses self battle": &"general",
	"pull beside once": &"kin_aquatic", "pull enemy once": &"kin_aquatic", "steps enemy battle": &"kin_aquatic",
	"steps self once": &"kin_beast", "push way once": &"kin_beast", "push beside step once": &"kin_beast",
	"origin self once": &"kin_flora", "leap statue once": &"kin_flora", "still ally next": &"kin_flora", "still self next": &"kin_flora",
	"still self wait": &"kin_flora", "still self battle": &"kin_flora", "copy statue fall battle": &"kin_flora",
	"run self round": &"kin_scaled", "run self act once": &"kin_scaled",
	"place ally once": &"kin_spirit", "place way once": &"kin_spirit", "spare ally once": &"kin_spirit", "spare self battle": &"kin_spirit",
	"push first once": &"kin_stone", "over target once": &"kin_stone", "attack self wait": &"kin_stone", "less self next": &"kin_stone",
	"less self round": &"kin_stone",
	"copy self battle": &"kin_swarm", "pull ally once": &"kin_swarm", "steps ally once": &"kin_swarm", "place self call once": &"kin_swarm",
	"leap ally once": &"kin_swarm", "uses self turn": &"kin_swarm",
	"steps self turn": &"kin_winged", "steps self round": &"kin_winged", "over self once": &"kin_winged", "over self battle": &"kin_winged",
	"block square battle": &"elem_earth", "damage beside act once": &"elem_earth", "place self use once": &"elem_earth",
	"squares self next": &"elem_fire", "squares ally next": &"elem_fire", "push beside once": &"elem_fire", "squares self round": &"elem_fire",
	"squares self few": &"elem_fire",
	"damage enemy next": &"elem_metal", "damage enemy wait": &"elem_metal", "damage enemy round": &"elem_metal", "damage enemy battle": &"elem_metal",
	"cover self next": &"elem_shadow", "cover ally next": &"elem_shadow", "leap first once": &"elem_shadow", "steal target next": &"elem_shadow",
	"ap self next": &"elem_thunder", "speed self round": &"elem_thunder", "speed ally round": &"elem_thunder",
	"flow square battle": &"elem_water", "flow beside battle": &"elem_water", "steps self stand turn": &"elem_water",
	"steps self next": &"elem_wind", "steps ally next": &"elem_wind", "steps target next": &"elem_wind", "steps self call turn": &"elem_wind",
	"hp self use battle": &"elem_wood", "hp self call battle": &"elem_wood", "hp ally battle": &"elem_wood",
	"ap self turn": &"reserved", "attack enemy once": &"reserved", "attack target once": &"reserved", "copy statue always battle": &"reserved",
	"copy statue round": &"reserved", "copy statue once": &"reserved", "damage enemy once": &"reserved", "damage feller once": &"reserved",
	"damage way once": &"reserved", "hold beside next": &"reserved", "hold target next": &"reserved", "hold enemy wait": &"reserved",
	"line self once": &"reserved", "origin ally once": &"reserved", "origin self announce once": &"reserved", "place feller once": &"reserved",
	"push all once": &"reserved", "push enemy once": &"reserved", "pull enemy announce once": &"reserved", "speed enemy round": &"reserved",
	"speed target round": &"reserved", "squares self announce once": &"reserved", "squares self battle": &"reserved",
	"squares ally battle": &"reserved", "turn self round": &"reserved", "leap self once": &"reserved", "push way step once": &"reserved",
	"cover self battle": &"reserved", "cover self round": &"reserved",
}

## Rows that more pools use today than their owner: row → who else may use it (all who may, where it has no owner), until it is decided
## (a working list, not the aim).
const SHARED := {
	"uses self turn": [&"duskviper", &"galehound", &"gatelion", &"raincrane", &"bladesoul", &"thundereel"],
	"over self once": [&"kin_scaled", &"kin_spirit"], "over self battle": [&"general", &"kin_scaled", &"kin_spirit"],
	"place target once": [&"kin_spirit", &"kin_scaled", &"kin_stone"], "statue statue once": [&"kin_aquatic", &"kin_stone"],
	"steps self turn": [&"kin_beast"], "steps self call turn": [&"ashbloom", &"reedtoad"], "steps ally once": [&"galehound"],
	"spare ally once": [&"bellwarden"], "speed ally round": [&"galehound"], "hp ally battle": [&"leechtide"],
	"block square battle": [&"tombgate"], "origin self once": [&"tombgate"], "damage beside act once": [&"sparkflies"],
	"push beside once": [&"dunecrawler"], "copy statue fall battle": [&"reedtoad"],
}


## The owner of a line of four building blocks, as `OWNER` has it; &"" where it has none.
static func owner_of(line: PackedStringArray) -> StringName:
	return OWNER.get("%s %s %s %s" % [line[0], line[1], line[2], line[3]], OWNER.get("%s %s %s" % [line[0], line[1], line[3]], &""))


## Who else may use that line for now (`SHARED`).
static func sharing(line: PackedStringArray) -> Array:
	var key := "%s %s %s %s" % [line[0], line[1], line[2], line[3]]
	if not OWNER.has(key) and not SHARED.has(key):
		key = "%s %s %s" % [line[0], line[1], line[3]]
	return SHARED.get(key, [])


## The word of a mark without what only counts it or asks for it (`NxMarks.put`).
static func mark_word(key: String) -> StringName:
	for before in ["more_", "least_"]:
		key = key.trim_prefix(before)
	return StringName(key.trim_suffix("_uses"))


## The lines of a word, as lists of four building blocks; [] for a word that is not known.
static func lines(table: String, word: StringName) -> Array:
	return Array(String(TABLES[table].get(word, "")).split(" + ", false)).map(func(line: String) -> PackedStringArray: return line.split(" "))


## Every word the data use: table → word → who has it.
static func used() -> Dictionary:
	var out := {}
	for table: String in TABLES:
		out[table] = {}
	for id in NxBasics.all_basics():
		_skill(out, id, "the basic skills")
	for e in NxStats.BODY:
		for key: String in e.gives:
			_add(out, "EFFECTS", key, "the body")
	for id in NxContent.pool_ids():
		_marks(out, NxContent.tree(id).marks + NxContent.tree(id).masteries, NxBasics.pool_name(id))
		for word in NxContent.tree(id).passives:
			_add(out, "TRAITS", word, NxBasics.pool_name(id))
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		if sp.passive != &"":
			_skill(out, sp.passive, sp.display_name)
		_marks(out, sp.marks + NxBasics.masteries_of(id), sp.display_name)
	return out


static func _marks(out: Dictionary, all: Array, whose: String) -> void:
	for m: Dictionary in all:
		for fx: Dictionary in m.get("on", {}).values():
			_words(out, fx, whose)
		for part: Dictionary in NxBasics.parts(m):
			match String(part.effect):
				"learn": _skill(out, StringName(part.target), whose)
				"trait": _add(out, "TRAITS", StringName(part.target), whose)
				"announce", "felled":
					for key: String in part.value:
						_add(out, "ANNOUNCES" if part.effect == "announce" else "FELLED", StringName(key), whose)
				_: _add(out, "EFFECTS", StringName(part.effect), whose)


static func _words(out: Dictionary, fx: Dictionary, whose: String) -> void:
	for key: String in fx:
		match key:
			"kind": _add(out, "KINDS", StringName(fx.kind), whose)
			"announces":
				for word: String in fx.announces:
					_add(out, "ANNOUNCES", StringName(word), whose)
			_: _add(out, "MARKS", mark_word(key), whose)


static func _skill(out: Dictionary, id: StringName, whose: String) -> void:
	var s := NxContent.skill(id)
	if s.kind != &"passive":
		_add(out, "KINDS", s.kind, whose)
	if s.price:
		_add(out, "MARKS", &"price", whose)
	_words(out, s.words, whose)
	for key: String in s.gives:
		_add(out, "TRAITS" if key == "trait" else "EFFECTS", StringName(s.gives[key] if key == "trait" else key), whose)


static func _add(out: Dictionary, table: String, word: StringName, whose: String) -> void:
	var its: Array = out[table].get_or_add(word, [])
	if not its.has(whose):
		its.append(whose)
