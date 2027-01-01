class_name SkillKit
extends RefCounted
## What the Skill Kit puts together: a card from the data of the game and by its rules (`NxBasics`, `NxContent`), for the screen. Nothing reads it.
##
## What is on the table, `state`: {basic: one of `NxMarks.BASIC` or `OWN`, ups: [[pool, name of an upgrade]] in the order they were put on} and
## for an own thing {species: whose, &"" a blank one; own: ids of its upgrades and masteries, parts: what was changed by hand, card key → value}.

const OWN := &"own"
## A blank own card to begin with.
const BLANK := {id = &"blank", name = "New Own Thing", kind = &"strike", category = [], cost = 1, uses = 0, damage = 0, push = 0, shape = &"front", reach = 0,
		also = &"", twists = [], lays = &"block", hits = 1, gives = {}, own = true}
## The parts of an own card that can be set by hand: [card key, its name, values].
const PARTS := [["kind", "Kind", [&"strike", &"surge", &"dash"]], ["cost", "AP", [1, 2, 3]], ["uses", "A battle", [0, 1, 2]], ["damage", "Damage", [0, 1, 2, 3]],
		["hits", "Power", [1, 2]], ["push", "Push or pull", [-2, -1, 0, 1, 2]], ["reach", "Squares run", [1, 2, 3]]]
const KINDS := {&"strike": "At once", &"surge": "Announced", &"dash": "Rush"}


static func start(basic := &"strike") -> Dictionary:
	return {basic = basic, ups = [], species = NxContent.TEST_SET[0] if basic == OWN else &"", own = [], parts = {}}


# ---------------------------------------------------------------- the card

static func card(state: Dictionary) -> Dictionary:
	var c := _own(state) if state.basic == OWN else NxBasics.bare(state.basic)
	for k in state.ups.size():
		var pool: StringName = state.ups[k][0]
		var up := NxBasics.named(NxBasics.upgrades_of(pool), state.ups[k][1])
		if k == 0 and state.basic != OWN and up.name == NxContent.tree(pool).mark.name:      # learned with this mark: it bears the name
			c = NxBasics.card(state.basic, pool)
		else:
			NxBasics.take(c, pool, up)
	return c


static func _own(state: Dictionary) -> Dictionary:
	var c := BLANK.duplicate(true)
	if state.species != &"":
		var sp := NxContent.species(state.species)
		if NxContent.skill(sp.signature).kind == &"passive":
			c = NxContent.own_card(sp)
		else:
			var taken := own_nodes(state).filter(func(n: Dictionary) -> bool: return n.id in state.own).map(NxDrawnTree._entry.bind("own", sp.signature))
			c = NxBuild.unit(sp, 4, taken).skills[0]
	for key: String in state.parts:
		c[key] = state.parts[key]
	if c.kind == &"dash" and int(c.reach) == 0:
		c.reach = 2
	if c.kind == &"surge" and not c.has("basic"):
		NxBasics.own_surge(c)
	elif c.kind != &"surge":
		c.erase("basic")
		c.erase("elem")
	return c


## Its upgrades and its mastery, as far as they change the card.
static func own_nodes(state: Dictionary) -> Array[Dictionary]:
	if state.species == &"":
		return []
	var sp := NxContent.species(state.species)
	return NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id != NxContent.MASTERY_IDS[1] and NxContent.skill(sp.signature).kind != &"passive")


# ---------------------------------------------------------------- what goes on it

## For every Kin and Element what it has for this skill: [{pool, ups: [{name, on: whether it is on the card, why: why it cannot go on, text}]}].
static func offers(state: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var c := card(state)
	if not c.has("basic"):
		return out
	for pool: StringName in NxContent.kin_ids() + NxContent.element_ids():
		var t := NxContent.tree(pool)
		var ups: Array[Dictionary] = []
		for up in NxBasics.upgrades_of(pool):
			if not up.on.has(String(c.basic)):
				continue
			var on: bool = state.ups.has([pool, up.name])
			var second: bool = up.name == t.second.name
			ups.append({name = up.name, on = on, why = "" if on else _why(c, pool, up), mark = up.name == t.mark.name or second,
					text = BattleTerms.fx_text(String(c.basic), up.on[String(c.basic)], t.mark.on.get(String(c.basic), {}) if second else {})})
		out.append({pool = pool, ups = ups})
	return out


static func _why(c: Dictionary, pool: StringName, up: Dictionary) -> String:
	if NxBasics.fits(c, pool, up):
		return ""
	var t := NxContent.tree(pool)
	if up.name == t.second.name and not c.bears.has(pool):
		return "needs the mark %s" % t.mark.name
	if up.on[String(c.basic)].has("shape") and c.get("way", &"") != &"" and c.way != StringName(up.on[String(c.basic)].shape):
		return "the card grows another way already"
	return "does not go with what is on the card"


## Puts an upgrade on, or takes it off with all that does not go without it.
static func turn(state: Dictionary, pool: StringName, name: String) -> Dictionary:
	var want: Array = state.ups.duplicate()
	if want.has([pool, name]):
		want.erase([pool, name])
	else:
		want.append([pool, name])
	return fit(state.merged({ups = want}, true))


## Drops what does not go together.
static func fit(state: Dictionary) -> Dictionary:
	var out: Dictionary = state.merged({ups = []}, true)
	for up: Array in state.ups:
		var c := card(out)
		if c.has("basic") and NxBasics.fits(c, up[0], NxBasics.named(NxBasics.upgrades_of(up[0]), up[1])):
			out.ups.append(up)
	return out


static func random(rng: RandomNumberGenerator) -> Dictionary:
	var state := start(NxMarks.BASIC[rng.randi_range(0, NxMarks.BASIC.size() - 1)])
	var pools := (NxContent.kin_ids() + NxContent.element_ids()).filter(func(id: StringName) -> bool: return NxBasics.offered(id).has(state.basic))
	var pool: StringName = pools[rng.randi_range(0, pools.size() - 1)]
	state = turn(state, pool, NxContent.tree(pool).mark.name)
	for k in rng.randi_range(1, 4):
		var open := []
		for row in offers(state):
			for up: Dictionary in row.ups:
				if not up.on and up.why == "":
					open.append([row.pool, up.name])
		if not open.is_empty():
			var up: Array = open[rng.randi_range(0, open.size() - 1)]
			state = turn(state, up[0], up[1])
	return state


# ---------------------------------------------------------------- an own thing by hand

## What an own card of this kind can do besides: the words the skills of that kind have in the game.
static func effects(kind: StringName) -> Array[StringName]:
	var out := {}
	for id in NxContent.skill_ids():
		var s := NxContent.skill(id)
		if s.kind != kind:
			continue
		for word: StringName in [s.also] + s.twists + s.upgrades.filter(func(up: Dictionary) -> bool: return up.effect in ["also", "twist"]).map(func(up: Dictionary) -> StringName: return StringName(up.value)):
			if CardLines.ALSO.has(word):
				out[word] = true
	var words: Array[StringName] = []
	words.assign(out.keys())
	words.sort_custom(func(a: StringName, b: StringName) -> bool: return CardLines.ALSO[a] < CardLines.ALSO[b])
	return words


## The parts to choose from for this card: those of `PARTS`, a shape, an effect; none for a passive.
static func parts(c: Dictionary) -> Array:
	if c.kind == &"passive":
		return []
	return PARTS.filter(func(p: Array) -> bool:
		match p[0]:
			"kind": return KINDS.has(c.kind)
			"reach": return c.kind == &"dash"
			"hits": return c.kind == &"surge"
			"damage", "push": return KINDS.has(c.kind)
		return true)


# ---------------------------------------------------------------- its squares

## The squares it takes, its Copy on (0, 0) facing ahead: x ahead, y to the right.
static func squares(c: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if c.kind in [&"move", &"dash"]:
		for k in range(1, int(c.reach) + 1):
			out.append(Vector2i(k, 0))
	elif c.kind != &"passive" and not c.kind in BattleTerms.NO_SHAPE:
		out.assign(BattleTerms.SHAPES.get(c.shape, []))
	return out


## The squares it can take besides, as its Copy runs first.
static func further(c: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var hit := squares(c)
	for k in range(1, NxMarks.has(c, "run") + NxMarks.has(c, "rush") + 1):
		for o in hit:
			if not hit.has(o + Vector2i(k, 0)) and not out.has(o + Vector2i(k, 0)) and o + Vector2i(k, 0) != Vector2i.ZERO:
				out.append(o + Vector2i(k, 0))
	return out
