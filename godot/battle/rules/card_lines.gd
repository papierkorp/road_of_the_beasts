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
	&"row": "3×1, 2 ahead", &"rows": "3×2, 2 ahead",
	&"halo": "2nd square in all 4 directions",
}

## What a kind of skill does, where the facts do not say it: `{d}` its damage, `{r}` its reach.
const KINDS := {
	&"line": "hits enemies between it and its Statue or an own Copy",
	&"flood": "hits every enemy Copy on a Flow",
	&"turn": "waiting attacks there now face the way it faces",
	&"delay": "enemy attacks waiting there act a turn later, once",
	&"usurp": "takes over the first enemy attack waiting there; ends the turn",
	&"hold": "enemies there are held",
	&"breakoff": "breaks off enemy attacks waiting there",
	&"stand": "nothing moves it until its next turn",
	&"split": "becomes two Copies with {d} HP and {r} Movement, from next round",
	&"nourish": "every other own Copy +{d} HP, for good",
	&"quills": "until its next turn: {d} dmg to enemies that come beside it",
	&"grow": "+{d} HP, for good",
	&"exchange": "changes places with an own Copy, wherever it stands",
	&"tailwind": "+{d} Movement",
	&"toll": "moves every other Copy on the board",
	&"flight": "every own Copy flies up to {r} the way it faces",
	&"gate": "then lays Blocks on the free squares there",
	&"burrow": "changes places with any Block on the board",
}

## What a skill does besides (`BattleTerms.ALSO`); `{n}`: its reach.
const ALSO := {
	&"fromstatue": "its next skill this turn goes out from its Statue",
	&"lead": "then the nearest other own Copy: +1 Movement next turn",
	&"glide": "then +1 Movement",
	&"hold": "enemies hit are held",
	&"block": "leaves Blocks on its free squares",
	&"rouse": "+1 AP in the turn it acts",
	&"held": "+1 dmg to who is held already",
	&"through": "runs through everyone, onto the last free square",
	&"ward": "then the next skill that hits its Copy deals nothing",
	&"atstatue": "from its Statue",
	&"atboth": "from its Statue and its Copy",
	&"atcopies": "from every own Copy at once",
	&"holdround": "then enemies beside it are held",
	&"twice": "twice a turn, the second time for 0 AP",
	&"pilfer": "steals 1 AP of the target's next turn, 1 a turn at most",
	&"flarefall": "who falls by it: 1 dmg to enemies on the 4 squares around",
	&"advance": "then its Copy goes to its furthest free square, straight ahead first",
	&"triumph": "takes Power from a Statue: +2 AP in that turn",
	&"stoop": "as it acts its Copy first leaps up to {n} ahead, over everything",
	&"splash": "light mark on the squares around it: 1 dmg",
	&"spreads": "each use: 1 size larger for the battle",
	&"crossed": "on the diagonals too",
	&"carries": "then the Flows carry the target",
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
	&"brood": "a new Copy comes where one fell, if free",
	&"pursuit": "first time a turn it moves an enemy Copy at once: 1 free step",
	&"suction": "enemy Copies beside it pay 1 more for a step",
	&"burstout": "a Copy given up: 1 dmg to enemies beside it, all there pushed 2",
	&"lastcall": "its Statue: an attack announced on it: calls a missing Copy, which acts",
	&"bodiless": "own Copies' skills do not hurt it",
	&"bloodscent": "double dmg to a Copy that has lost HP",
	&"grip": "an enemy Copy it pulls at once takes 1 dmg",
	&"monolith": "stepped 1 square at most: −2 dmg taken until its next turn",
	&"hunt": "fells an enemy Copy at once: all AP and all skills again",
	&"firstblow": "acts first in the round: another turn at its end, no announcing",
	&"overgrowth": "its own card grows for all its Copies, later ones too",
	&"bankedheat": "on announcing: nothing moves it until its next turn",
	&"kilnwall": "on announcing: −1 dmg taken until its next turn",
	&"everhot": "the first ◆ Surge of each Copy is 2 sizes larger",
	&"anchored": "a turn without a step: not moved until its next turn",
	&"trample": "steps push a Copy or Block in the way 1 on",
	&"tollpin": "enemy Copies Toll hits are held",
	&"flighthaste": "who Pack Run moves: +20 Speed next round",
	&"relight": "a Copy given up: its missing Copies come next round",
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
	if c.kind == &"surge":
		parts.append("announced")
	if c.kind == &"dash":
		parts.append("rush %d" % c.reach)
	if int(c.damage) > 0 and not c.kind in BattleTerms.SELF_KINDS:
		parts.append("%d dmg" % c.damage)
		if c.kind == &"surge":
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
		if not c.get("announces", {}).is_empty():
			out.append(BattleTerms.announce_text(c.announces, true, true))
		return out
	if KINDS.has(c.kind):
		out.append(_filled(KINDS[c.kind], c))
	match c.kind:
		&"terrain": out.append("lays Blocks" if c.get("lays", &"block") == &"block" else "lays Flows the way it faces")
		&"tide": out.append("%surns every Flow the way it faces" % ("lays a Flow ahead, then t" if int(c.reach) > 0 else "t"))
	for word: StringName in NxBattle.besides(c):
		out.append(String(ALSO[word]).replace("{n}", str(int(c.reach))))
	if not c.get("announces", {}).is_empty():
		out.append(BattleTerms.announce_text(c.announces, false, true))
	out.append_array(BattleTerms.mark_texts(c))
	if c.get("price", false):
		out.append(BattleTerms.price_text(true))
	if int(c.get("speed", 0)) != 0:
		out.append(BattleTerms.speed_text(c.speed))
	return out


static func _filled(text: String, c: Dictionary) -> String:
	return text.replace("{d}", str(int(c.damage))).replace("{r}", str(int(c.reach)))


## The whole card: the facts, and under them what it does besides.
static func text(c: Dictionary) -> String:
	return "\n   + ".join([facts(c)] + extras(c))


## The masteries of a monster by name with what they do, a line each, in BBCode: on the Copy, on the Statue and in the team before the battle.
static func masteries_text(u: NxUnit, color: Color) -> String:
	return "".join(u.masteries.map(func(its: Dictionary) -> String:
		return "[color=#%s][b]Mastery · %s[/b][/color] · %s\n" % [color.to_html(false), its.name, its.text]))


## Its passives without those a mastery gives: the mastery says what they do.
static func free_traits(u: NxUnit) -> Array[StringName]:
	return u.traits.filter(func(id: StringName) -> bool: return not u.masteries.any(func(its: Dictionary) -> bool: return its.traits.has(id)))
