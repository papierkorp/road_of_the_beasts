class_name SkillKit
extends RefCounted
## What the Skill Kit puts together: any basic skill with up to `NxBasics.MAX_MARKS` marks out of the three pots, by the rules of the game
## (`NxBasics`), for the screen. Nothing reads it.
##
## What is on the table, `state`: {base: one of `NxBasics.all_basics`, marks: [[pool, name]] in the order they were put on} and which pools are
## shown: {kin, elem, species}, each an id, `NONE` or `ALL`.

const ALL := &"all"
const NONE := &""


static func start(base := &"strike") -> Dictionary:
	return {base = base, marks = [], kin = ALL, elem = ALL, species = NONE}


static func card(state: Dictionary) -> Dictionary:
	var c := NxContent.card(state.base)
	for its: Array in state.marks:
		NxBasics.take(c, its[0], NxBasics.mark(its[0], its[1]))
	return c


## The species with a pool of their own.
static func owners() -> Array[StringName]:
	return NxContent.shown_ids().filter(func(id: StringName) -> bool: return not NxBasics.marks_of(id).is_empty())


## The pools that are shown: everybody's, the own ones, those of the Kins and of the Elements.
static func pools(state: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = [NxBasics.GENERAL]
	for its: Array in [[state.species, owners()], [state.kin, NxContent.kin_ids()], [state.elem, NxContent.element_ids()]]:
		if its[0] == ALL:
			out.append_array(its[1])
		elif its[0] != NONE:
			out.append(its[0])
	return out


## Shows the pools of one monster alone: its own one, its Kin, its Element.
static func of_monster(state: Dictionary, id: StringName) -> Dictionary:
	var more := {species = id}
	if id != ALL and id != NONE:
		more.kin = NxContent.species(id).kin
		more.elem = NxContent.species(id).element
	return state.merged(more, true)


## For each pool that is shown what it has for this skill: [{pool, marks: [{name, on: whether it is on the card, why: why it cannot go on, text, speed}]}].
static func offers(state: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var c := card(state)
	for pool in pools(state):
		var marks: Array[Dictionary] = []
		for m in NxBasics.marks_of(pool).filter(func(x: Dictionary) -> bool: return not NxBasics.words(x, state.base).is_empty()):
			var on: bool = state.marks.has([pool, m.name])
			marks.append({name = m.name, on = on, why = "" if on else NxBasics.why(c, m), text = NxBasics.mark_text(m, state.base), speed = NxBasics.speed(m)})
		if not marks.is_empty():
			out.append({pool = pool, marks = marks})
	return out


## Puts a mark on, or takes it off with all that does not go without it.
static func turn(state: Dictionary, pool: StringName, name: String) -> Dictionary:
	var want: Array = state.marks.duplicate()
	if want.has([pool, name]):
		want.erase([pool, name])
	else:
		want.append([pool, name])
	return fit(state.merged({marks = want}, true))


## Another basic skill, with the marks that go on it too.
static func on_basic(state: Dictionary, base: StringName) -> Dictionary:
	return fit(state.merged({base = base}, true))


## Drops what does not go together.
static func fit(state: Dictionary) -> Dictionary:
	var out: Dictionary = state.merged({marks = []}, true)
	for its: Array in state.marks:
		if NxBasics.why(card(out), NxBasics.mark(its[0], its[1])) == "":
			out.marks.append(its)
	return out


## A card some monster can have, with as many marks as go on a card.
static func random(rng: RandomNumberGenerator) -> Dictionary:
	var pick := func(items: Array) -> Variant: return items[rng.randi_range(0, items.size() - 1)]
	var id: StringName = pick.call(NxContent.shown_ids())
	var state := of_monster(start(pick.call(NxBasics.basics_of(NxContent.species(id)))), id)
	for k in NxBasics.MAX_MARKS:
		var open := []
		for row in offers(state):
			for m: Dictionary in row.marks:
				if not m.on and m.why == "":
					open.append([row.pool, m.name])
		if not open.is_empty():
			var its: Array = pick.call(open)
			state = turn(state, its[0], its[1])
	return state


## The monsters that can come to have this very card.
static func who(state: Dictionary) -> Array[StringName]:
	return NxContent.shown_ids().filter(func(id: StringName) -> bool:
		var sp := NxContent.species(id)
		return state.base in NxBasics.basics_of(sp) and state.marks.all(func(its: Array) -> bool: return its[0] in NxBasics.pools_of(sp)))


# ---------------------------------------------------------------- its squares

## The squares it takes, its Copy on (0, 0) facing ahead: x ahead, y to the right.
static func squares(c: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if c.kind in [&"move", &"dash", &"flight"]:
		for k in range(1, maxi(1, int(c.reach)) + 1):
			out.append(Vector2i(k, 0))
	elif not c.kind in BattleTerms.NO_SHAPE:
		out.assign(BattleTerms.SHAPES.get(c.shape, []))
	return out


## The squares it can take besides, as its Copy runs first.
static func further(c: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var hit := squares(c)
	for k in range(1, NxMarks.has(c, "run") + NxMarks.has(c, "fly") + NxMarks.has(c, "rush") + 1):
		for o in hit:
			if not hit.has(o + Vector2i(k, 0)) and not out.has(o + Vector2i(k, 0)) and o + Vector2i(k, 0) != Vector2i.ZERO:
				out.append(o + Vector2i(k, 0))
	return out
