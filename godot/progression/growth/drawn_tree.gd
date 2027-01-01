class_name NxDrawnTree
extends RefCounted
## Draws the tree of a monster (docs/battle/monsters.md §6): twelve knots {stage, kind, entries, extra}, a choice for each
## rank. An entry: {id, name, kind: `active`, `passive`, `mark`, `mastery` or `stat`, side: the pool it comes from (`kin`, `elem`, `own`, `all`), node, on: the id of
## the card a mark goes on or that it teaches, cats}; one of the body has what it `gives`, its `most`, the stat it `favours` (`NxStats.BODY`)
## and how it gives (`gain`: `NxStats.KINDS`). `extra` holds what stands beside the rest, with a `mark`: ● a mark for who has chosen an entry of
## an earlier knot (`node.needs`), ★ what the talent adds, ⌂ with `home` (`kin` or `elem`), what opens it. A tree is
## kept with its monster, so what is written here stays readable.

const ORDER := ["skill", "stat", "up", "skill", "stat", "up",
		"skill", "stat", "up", "skill", "up", "mastery"]
## The names of the kinds.
const KNOTS := {skill = "Skill", stat = "Body", up = "Upgrade", mastery = "Mastery"}
## The first knot of Core: from here on every monster has the 3 AP a heavy Surge costs.
const CORE := 6
## So many entries a knot has at most, whatever talent and home add.
const MOST := 5
## So many entries of an upgrade knot are open to all.
const OPEN := 2
## Passives that are nothing without a Surge.
const NEED_SURGE: Array[StringName] = [&"updraft", &"burrs"]

var sp: NxMonster
var rng: RandomNumberGenerator
## The pools of its Kin, its Element and everybody by side.
var sides := {}
## Every card it begins with or can learn by its id: as it is with its first mark, `had`: the names of the marks offered for it.
var cards := {}
## The ids of the two it begins with.
var firsts: Array = []
## Basic skill and first mark of every card in the tree.
var pairs := {}
## What its own pool still has to offer, in order, and the passives of all pools.
var own: Array = []
var passives: Array = []
var masteries: Array = []


## The tree of a monster that begins with the cards `start` (`NxBasics.start`).
static func draw(species: NxMonster, dice: RandomNumberGenerator, talent: int, start: Array) -> Array:
	return NxDrawnTree.new(species, dice, start)._drawn(talent)


func _init(species: NxMonster, dice: RandomNumberGenerator, start: Array) -> void:
	sp = species
	rng = dice
	sides = {kin = sp.kin, all = NxBasics.GENERAL}
	if sp.element != &"":
		sides.elem = sp.element
	for s: Dictionary in start:
		_know(NxBasics.card(s.base, s.pool, s.mark))
	firsts = cards.keys()
	own = NxBasics.marks_of(sp.id).map(func(m: Dictionary) -> Dictionary: return {mark = m})
	own = own.filter(func(o: Dictionary) -> bool: return not start.any(func(s: Dictionary) -> bool: return s.mark == o.mark.name))
	own.append_array(NxContent.own_changes(sp).map(func(n: Dictionary) -> Dictionary: return {entry = _entry(n, "own")}))
	var surge := _begins_with(&"surge")
	var given := str(NxContent.gives_of(sp).get("trait", ""))
	for side: String in sides:
		for word in NxContent.tree(sides[side]).passives:
			if (surge or not word in NEED_SURGE) and String(word) != given:
				passives.append(_entry(NxContent.trait_node(word), side))
		for m in NxContent.tree(sides[side]).masteries:
			if m.has("effect") or m.on.keys().any(func(b: String) -> bool: return not b in ["strike", "surge"] or _begins_with(StringName(b))):
				masteries.append(_entry(NxBasics.mastery_node(sides[side], m), side))


func _begins_with(basic: StringName) -> bool:
	return firsts.any(func(id: StringName) -> bool: return cards[id].basic == basic)


func _know(c: Dictionary) -> void:
	c.had = [c.marked[0].name]
	cards[c.id] = c
	pairs[c.id] = true


func _drawn(talent: int) -> Array:
	var knots := []
	var bodies := _bodies()
	var keys := ["kin", "kin", "elem", "elem"]      # which side of a home opens the ⌂ entry of a stage
	for at in ORDER.size():
		var knot := {stage = floori(at / float(NxContent.STEPS)), kind = ORDER[at], entries = [], extra = []}
		knots.append(knot)
		match ORDER[at]:
			"stat": knot.entries = bodies.pop_front()
			"skill":
				for k in 1 + talent:
					var e := _skill(knot, at, k)
					if not e.is_empty():
						_add(knot, e)
				if sides.has("elem"):           # the Void has no entry of a home
					var home: String = _take(keys)
					var e := _skill(knot, at, 2)
					if not e.is_empty():
						knot.extra.append(e.merged({mark = "⌂", home = home}))
			"up": _upgrades(knot, at, knots.filter(func(k: Dictionary) -> bool: return k.kind == "skill"))
			"mastery":
				for m in NxBasics.masteries_of(sp.id):      # its own one always stands here
					knot.entries.append(_entry(NxBasics.mastery_node(sp.id, m), "own"))
				while knot.entries.size() + knot.extra.size() < 1 + talent and not masteries.is_empty():
					_add(knot, _take(masteries))
	return knots


func _take(items: Array) -> Variant:
	return items.pop_at(rng.randi_range(0, items.size() - 1))


func _pick(items: Array) -> Variant:
	return items[rng.randi_range(0, items.size() - 1)]


## What goes beyond two is of the talent.
static func _add(knot: Dictionary, e: Dictionary) -> void:
	if knot.entries.size() < 2:
		knot.entries.append(e)
	else:
		knot.extra.append(e.merged({mark = "★"}))


func _entry(n: Dictionary, side: String, on: StringName = &"") -> Dictionary:
	return {id = String(n.id), name = n.name, kind = {"card": "active", "learn": "active", "trait": "passive", "mark": "mark", "mastery": "mastery"}[n.effect], side = side, node = n, on = on,
			cats = NxCategory.of(n).map(func(c: StringName) -> String: return String(BattleTerms.sign_of(c)))}


# ---------------------------------------------------------------- skills

## The entry `k` of a skill knot: a basic skill with one mark, never the same two twice in a tree. Of the first two one is of its Kin and one of its
## Element; of the others one at most is of everybody. Another basic skill than those of the knot, where there is one. Where the sides asked for
## have no pair left, every side is open, still with one of everybody at most; {} where no pair is left at all, and the knot has one entry less.
func _skill(knot: Dictionary, at: int, k: int) -> Dictionary:
	var there: Array = knot.entries + knot.extra
	var open: Array = sides.keys().map(func(s: StringName) -> String: return String(s))      # the keys are StringNames: `erase` takes no String
	if k < 2:
		open = ["kin", "elem"] if sides.has("elem") else ["kin"]
		if there.size() == 1 and open.size() > 1:
			open.erase(there[0].side)
	elif there.any(func(e: Dictionary) -> bool: return e.side == "all"):
		open.erase("all")
	var found := _pairs_of(open, at)           # [side, basic skill, mark]
	if found.is_empty():
		found = _pairs_of(sides.keys().filter(func(s: String) -> bool: return s != "all" or not there.any(func(e: Dictionary) -> bool: return e.side == "all")), at)
	if found.is_empty():
		return {}
	var others := found.filter(func(x: Array) -> bool: return not there.any(func(e: Dictionary) -> bool: return StringName(e.node.base) == x[1]))
	if not others.is_empty():
		found = others
	var side: String = _pick(_of(found, 0))
	found = found.filter(func(x: Array) -> bool: return x[0] == side)
	var base: StringName = _pick(_of(found, 1))
	var m: Dictionary = _pick(found.filter(func(x: Array) -> bool: return x[1] == base))[2]
	_know(NxBasics.card(base, sides[side], m.name))
	return _entry(NxBasics.card_node(base, sides[side], m), side, NxBasics.id_of(base, m))


## The pairs of a basic skill and a first mark still open for the knot `at` on the sides `open`: [side, basic skill, mark] each.
func _pairs_of(open: Array, at: int) -> Array:
	var found := []
	for side: String in open:
		for m in NxBasics.marks_of(sides[side]):
			for base in NxBasics.basics_of(sp):
				var fx := NxBasics.words(m, base)
				if not fx.is_empty() and not pairs.has(NxBasics.id_of(base, m)) and (at >= CORE or not fx.has("heavy")) and NxBasics.why(NxContent.card(base), m) == "":
					found.append([side, base, m])
	return found


## Each thing that stands at the place `k` of some of `items`, once: what has more of them is not drawn more often.
static func _of(items: Array, k: int) -> Array:
	var out := []
	for x: Array in items:
		if not out.has(x[k]):
			out.append(x[k])
	return out


# ---------------------------------------------------------------- upgrades

## An upgrade knot. Open to all: one of its own pool while that has one left, marks for the two cards it begins with, a card that may have all
## its marks already last, a passive. Then of one skill knot before it, one with room for all where there is one, a mark for each entry (⌂
## too), shut unless that was chosen; where the knot is full those of the talent go without, the last first: their ids stand in `without`,
## and the tree says so at the entry. Where there is room a third stands open, and one for each card where nothing open has room for sure,
## if need be one offered before, in place of the last ●.
func _upgrades(knot: Dictionary, at: int, skills: Array) -> void:
	var order := firsts.duplicate()
	var free := firsts.filter(func(id: StringName) -> bool: return cards[id].had.size() < NxBasics.MAX_MARKS)      # has room whatever was chosen
	if rng.randi_range(0, 1):
		order.reverse()
	if not own.is_empty():
		_own(knot)
		if not knot.entries.is_empty() and knot.entries[0].on == order[0]:      # the other card next
			order.reverse()
	if cards[order[0]].had.size() >= NxBasics.MAX_MARKS and cards[order[1]].had.size() < NxBasics.MAX_MARKS:
		order.reverse()                        # a card that may be full already last: one entry stays open
	var passive: Array = [] if passives.is_empty() or knot.entries.any(func(e: Dictionary) -> bool: return e.kind == "passive") else [_take(passives)]
	for id: StringName in order if passive.is_empty() else order.slice(0, 1):
		if knot.entries.size() < OPEN:
			knot.entries.append_array(_marks(id, knot, at))
	knot.entries.append_array(passive)
	var room := skills.filter(func(k: Dictionary) -> bool: return (k.entries + k.extra).size() + knot.entries.size() <= MOST and (k.entries + k.extra).all(func(e: Dictionary) -> bool: return _can_mark(e.on, at)))
	var asked: Dictionary = _pick(skills if room.is_empty() else room)      # one whose every entry finds its mark: one stays open
	for e: Dictionary in asked.entries + asked.extra:
		if knot.entries.size() + knot.extra.size() >= MOST:
			knot.get_or_add("without", []).append(e.id)
			continue
		for found: Dictionary in _marks(e.on, knot, at):
			found.node = found.node.merged({needs = e.id, asks = e.name})
			knot.extra.append(found.merged({mark = "●"}))
	var sure: bool = knot.entries.any(func(e: Dictionary) -> bool: return e.kind == "mark" and e.on in free)      # a passive may be shut by the most
	for id: StringName in order:
		if knot.entries.any(func(e: Dictionary) -> bool: return e.on == id):
			continue
		while not sure and knot.entries.size() + knot.extra.size() >= MOST - 1 and not knot.extra.is_empty():
			knot.get_or_add("without", []).append(knot.extra.pop_back().node.needs)      # room for those that are open
		if (knot.entries.size() <= OPEN or not sure) and knot.entries.size() + knot.extra.size() < MOST:
			knot.entries.append_array(_marks(id, knot, at, not sure))
	while knot.entries.size() + knot.extra.size() > MOST and not knot.extra.is_empty():      # five at most
		knot.get_or_add("without", []).append(knot.extra.pop_back().node.needs)


## The next thing of its own pool, for the first of its cards it goes on.
func _own(knot: Dictionary) -> void:
	for o: Dictionary in own:
		if o.has("entry"):
			own.erase(o)
			knot.entries.append(o.entry)
			return
		for id: StringName in firsts:
			if NxBasics.why(cards[id], o.mark) == "":
				own.erase(o)
				cards[id].had.append(o.mark.name)
				knot.entries.append(_entry(NxBasics.mark_node(id, cards[id].base, sp.id, o.mark), "own", id))
				return


## A mark for the card `id`, in an array; empty where none goes on it any more. It goes on the card as it is with its first mark; one that goes
## with all offered before comes first, and one that does what another entry of the knot does comes last. `again`: where none is left, one
## offered before at another knot, each, as it may not have been taken.
func _marks(id: StringName, knot: Dictionary, at: int, again := false) -> Array:
	var card: Dictionary = cards[id]
	var full := card.duplicate(true)           # with everything offered, past the most a card bears
	full.marked = []
	for side: String in sides:
		for name: String in card.had.slice(1):
			var m := NxBasics.mark(sides[side], name)
			if not m.is_empty() and NxBasics.why(full, m) == "":
				NxMarks.put(full, NxBasics.words(m, card.base))
	var there: Array = (knot.entries + knot.extra).filter(func(e: Dictionary) -> bool: return e.kind == "mark").map(does)
	var found := []                            # [side, mark, how well it goes]
	for side: String in sides:
		for m in NxBasics.marks_of(sides[side]):
			var fx := NxBasics.words(m, card.base)
			if m.name in card.had or at < CORE and fx.has("heavy") or NxBasics.why(card, m) != "":
				continue
			found.append([side, m, int(NxMarks.fits(full, fx)) + 2 * int(not str(fx) in there)])
	if found.is_empty() and again:            # each one offered before, as some may not have been taken, where nothing else is left
		var out := []
		for side: String in sides:
			for m in NxBasics.marks_of(sides[side]).filter(func(x: Dictionary) -> bool: return x.name in card.had.slice(1) and NxBasics.why(card, x) == ""):
				if not (knot.entries + knot.extra + out).any(func(e: Dictionary) -> bool: return e.on == id and e.name == m.name):
					out.append(_entry(NxBasics.mark_node(id, card.base, sides[side], m), side, id))
		return out
	if found.is_empty():
		return []
	var best: int = found.map(func(x: Array) -> int: return x[2]).max()
	found = found.filter(func(x: Array) -> bool: return x[2] == best)
	var side: String = _pick(_of(found, 0))
	var m: Dictionary = _pick(found.filter(func(x: Array) -> bool: return x[0] == side))[1]
	card.had.append(m.name)
	return [_entry(NxBasics.mark_node(id, card.base, sides[side], m), side, id)]


## What a mark does on its card, whatever its name: two that do the same in one knot are no choice.
static func does(e: Dictionary) -> String:
	return str(NxBasics.words(NxBasics.mark_of(e.node), StringName(e.node.base)))


## The name of the card a mark is for, as it was learned.
static func card_name(e: Dictionary) -> String:
	return "%s %s" % [String(e.on).get_slice("/", 1), NxContent.skill(StringName(e.node.base)).display_name]


# ---------------------------------------------------------------- the body

## The entries of the body knots (`NxStats.BODY`): two, never for the same stat, by the weights of the species, both open whatever was chosen before; one
## of the first two knots offers Power. In some trees a limit stands beside the last two; that one what was chosen before can shut (`body_why`).
func _bodies() -> Array:
	var out := _body_pairs(ORDER.find("stat"), [{}], [])
	if rng.randi_range(1, 100) <= NxStats.LIMIT_TREES:
		var paths: Array = [{}]
		for pair: Array in out.slice(0, -1):
			paths = _after(paths, pair)
		var limits := NxStats.BODY.filter(func(e: Dictionary) -> bool: return e.kind == "limit" and paths.any(func(had: Dictionary) -> bool: return body_why(sp, e, ORDER.rfind("stat"), had) == ""))
		if not limits.is_empty():
			out[-1].append(_pick(limits))
	return out.map(func(pair: Array) -> Array: return pair.map(func(e: Dictionary) -> Dictionary:
		return e.merged({name = NxStats.body_text(e), gain = e.kind, kind = "stat", side = "stat", cats = [], node = {}, on = &""}, true)))


## Pairs for the body knots from `at` on, drawn so that the later ones find theirs; [] where there are none. `paths`: what the choices
## before can have changed, `had`: the entries offered.
func _body_pairs(at: int, paths: Array, had: Array) -> Array:
	var odds := NxStats.weights(sp)
	var open := NxStats.BODY.filter(func(e: Dictionary) -> bool: return e.kind != "limit" and paths.all(func(p: Dictionary) -> bool: return body_why(sp, e, at, p) == ""))
	var options := []
	var weights := PackedFloat32Array()
	for a in open.size():
		for c in range(a + 1, open.size()):
			var pair := [open[a], open[c]]
			if open[a].favours == open[c].favours or had.size() == 2 and not (had + pair).any(func(e: Dictionary) -> bool: return e.gives.get("power", 0) > 0):
				continue
			options.append(pair)
			weights.append(pair.reduce(func(w: float, e: Dictionary) -> float:
				return w * NxStats.KINDS[e.kind] * odds[NxStats.FIELDS.find(e.favours)] * (0.1 if e in had else 1.0), 1.0))      # the same again is the last resort
	while not options.is_empty():
		var k := rng.rand_weighted(weights)
		var pair: Array = options.pop_at(k)
		weights.remove_at(k)
		if rng.randi_range(0, 1):
			pair.reverse()
		if at == ORDER.rfind("stat"):
			return [pair]
		var rest := _body_pairs(ORDER.find("stat", at + 1), _after(paths, pair), had + pair)
		if not rest.is_empty():
			return [pair] + rest
	return []


static func _after(paths: Array, pair: Array) -> Array:
	var out := []
	for had: Dictionary in paths:
		for e: Dictionary in pair:
			var sum := with_body(had, e)
			if not out.has(sum):
				out.append(sum)
	return out


## What the body has changed by, and by the entry `e` too.
static func with_body(had: Dictionary, e: Dictionary) -> Dictionary:
	var sum := had.duplicate()
	for key: String in e.gives:
		sum[key] = int(sum.get(key, 0)) + int(e.gives[key])
	return sum


## Why the entry `e` of the knot `at` is shut for who has changed by `had` at the body knots before, or "": what it raises has to stay within
## the most to the end, what it lowers above the least at once, and a limit has to take something in the end.
static func body_why(sp: NxMonster, e: Dictionary, at: int, had: Dictionary) -> String:
	var given := NxContent.gives_of(sp)
	var stage := 1 + (at + 1) / NxContent.STEPS      # as it has chosen
	for i in NxStats.FIELDS.size():
		var key: String = NxStats.FIELDS[i]
		var by := int(e.gives.get(key, 0))
		var end: int = NxStats.natural(4, sp)[i] + int(given.get(key, 0)) + int(had.get(key, 0))
		if by > 0 and end + by > NxStats.MOST[i]:
			return "it would go past the most of %d %s" % [NxStats.MOST[i], NxStats.LABELS[i]]
		if by < 0 and NxStats.natural(stage, sp)[i] + int(had.get(key, 0)) + by < NxStats.FLOOR[i]:
			return "it has too little %s to give" % NxStats.LABELS[i]
		if e.get("most", {}).has(key) and end <= e.most[key]:
			return "it would end with %d %s: the limit would take nothing" % [end, NxStats.LABELS[i]]
	return ""


## Whether an entry brings the own Copy as a price.
static func costs_copy(e: Dictionary) -> bool:
	match e.node.get("effect", ""):
		"card", "mark": return NxBasics.words(NxBasics.mark_of(e.node), StringName(e.node.base)).has("price")
		"mastery": return NxBasics.parts(NxBasics.mastery_of(e.node)).any(func(x: Dictionary) -> bool: return x.effect == "learn" and NxContent.skill(StringName(x.target)).price)
	return false


## Why one who has changed by `had` at the body knots cannot take such a card, or "": its Statue would never bear the price.
static func price_why(sp: NxMonster, had: Dictionary) -> String:
	var least := NxBattle.FALL_POWER + 1
	return "" if NxStats.natural(4, sp)[3] + int(NxContent.gives_of(sp).get("power", 0)) + int(had.get("power", 0)) >= least else "needs %d Power" % least


## Whether a mark is left for the card `id` at the knot `at`.
func _can_mark(id: StringName, at: int) -> bool:
	var card: Dictionary = cards[id]
	return sides.keys().any(func(side: StringName) -> bool: return NxBasics.marks_of(sides[side]).any(func(m: Dictionary) -> bool:
		return not m.name in card.had and not (at < CORE and NxBasics.words(m, card.base).has("heavy")) and NxBasics.why(card, m) == ""))
