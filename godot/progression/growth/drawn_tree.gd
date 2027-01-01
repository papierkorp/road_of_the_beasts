class_name NxDrawnTree
extends RefCounted
## Draws the tree of a monster (docs/battle/monsters.md §6): twelve knots {stage, kind, entries, extra}, a choice for each
## rank. An entry: {id, name, kind: `active`, `passive`, `change` or `stat`, side: the pool it comes from, node, on: the id of the
## card an upgrade changes, cats}; one of the body has what it `gives`, its `most`, the stat it `favours` (`NxStats.BODY`) and how it
## gives (`gain`: `NxStats.KINDS`). `extra` holds what stands beside the two, with a `mark`: ● an upgrade for who has chosen an entry of an
## earlier knot (`node.needs`), ★ what the talent adds, ⌂ with `home` (`kin` or `elem`), what opens it. A tree is
## kept with its monster, so what is written here stays readable.

const ORDER := ["skill", "stat", "up", "skill", "stat", "up",
		"skill", "stat", "up", "skill", "up", "mastery"]
## The names of the kinds.
const KNOTS := {skill = "Skill", stat = "Body", up = "Upgrade", mastery = "Mastery"}
## The first knot of Core: from here on every monster has the 3 AP a heavy Surge costs.
const CORE := 6
## So many entries a knot has at most, whatever talent and home add.
const MOST := 5
## The passive anybody can have.
const FOR_ALL: Array[StringName] = [&"flowstep"]
## Passives that are nothing without a Surge.
const NEED_SURGE: Array[StringName] = [&"updraft", &"burrs"]


## The tree of a monster that begins with the cards `start` (`NxBasics.start`).
static func draw(sp: NxMonster, rng: RandomNumberGenerator, talent: int, start: Array) -> Array:
	var cards := {}                            # the start cards by their id, and every learned one: with all upgrades offered so far
	for s: Dictionary in start:
		var c := NxBasics.card(s.basic, s.pool)
		cards[c.id] = c
	var own := NxContent.own_card(sp)
	if not own.is_empty():
		own.ups = own.get("ups", [])
		cards[own.id] = own
	var firsts := cards.keys()
	var pool := _skills(sp, start)
	var masteries := _masteries(sp, start)
	var stats := _stats(sp, rng)
	var knots := []
	var chances := []                          # the skill knots so far, an upgrade knot answers one of them
	for at in ORDER.size():
		var knot := {stage = floori(at / float(NxContent.STEPS)), kind = ORDER[at], entries = [], extra = []}
		match ORDER[at]:
			"stat": knot.entries = stats.pop_front()
			"skill":
				var later := ORDER.slice(at).count("skill")
				_fill(knot, pool, mini(1 + talent, maxi(2, ceili(pool.size() / float(later)))), rng, "", later)
				for e: Dictionary in knot.entries + knot.extra:
					if e.node.effect == "card":
						cards[e.on] = NxBasics.card(StringName(e.node.basic), StringName(e.node.pool))
				chances.append(knot)
			"up": knot.asks = chances.duplicate()
			"mastery":
				for n in NxContent.own_nodes(sp):      # its first own one always stands here; without one the pools fill its place
					if n.id == NxContent.MASTERY_IDS[0]:
						knot.entries.append(_entry(n, "own"))
				_fill(knot, masteries, 1 + talent, rng)
		knots.append(knot)
	for most in [1, 2]:                        # what is open to all comes first, one for each knot before a second, so that no knot goes without
		for at in ORDER.size():
			if ORDER[at] == "up":
				_open(knots[at], most, firsts, cards, sp, at, rng)
	if sp.element != &"":                      # the Void has no entry of a home
		_home(knots, pool, masteries, firsts, cards, sp, rng)
	for at in ORDER.size():
		if ORDER[at] == "up":
			_bound(knots[at], firsts, cards, sp, at, rng)
	return knots


static func _take(items: Array, rng: RandomNumberGenerator) -> Variant:
	return items.pop_at(rng.randi_range(0, items.size() - 1))


## Entries of `pool` until the knot has `most`: never the same basic skill twice and no two passives. What goes beyond two is of the talent.
## `later`: the knots still to come that draw from it, this one too.
static func _fill(knot: Dictionary, pool: Array, most: int, rng: RandomNumberGenerator, home := "", later := 99) -> bool:
	var found := false
	while knot.entries.size() + knot.extra.size() < most:
		var open := pool.filter(func(e: Dictionary) -> bool: return not (knot.entries + knot.extra).any(_alike.bind(e)))
		if open.is_empty():
			break
		# what there is at least one of for every knot to come goes first, or the last knots would have only what does not go together
		var many := open.filter(func(x: Dictionary) -> bool: return pool.filter(_alike.bind(x)).size() >= later)
		var e: Dictionary = _take(many if not many.is_empty() else open, rng)
		pool.erase(e)
		found = true
		if home != "":
			knot.extra.append(e.merged({mark = "⌂", home = home}))
		elif knot.entries.size() < 2:
			knot.entries.append(e)
		else:
			knot.extra.append(e.merged({mark = "★"}))
	return found


static func _alike(a: Dictionary, b: Dictionary) -> bool:
	return a.kind == "passive" and b.kind == "passive" and not a.node.get("mastery", false) or a.node.effect == "card" and b.node.effect == "card" and a.node.basic == b.node.basic


## What the skill knots draw from: the basic skills with the mark of its Kin or its Element, their other skills, their passives.
static func _skills(sp: NxMonster, start: Array) -> Array:
	var out := []
	var surge := _has_surge(sp, start)
	var had: Array = [String(_given(sp).get("trait", ""))]
	for side in sp.trees.size():
		var id := sp.trees[side]
		var name: String = ["kin", "elem"][side]
		for b in NxBasics.offered(id):
			if not start.any(func(s: Dictionary) -> bool: return s.basic == b and s.pool == id):
				out.append(_entry(NxBasics.card_node(b, id), name, NxBasics.id_of(b, id)))
		for sk in NxContent.tree(id).cards:
			out.append(_entry(NxContent.learn_node(sk), name))
		for word in NxContent.tree(id).passives:
			if (surge or not word in NEED_SURGE) and not String(word) in had:
				out.append(_entry(NxContent.trait_node(word), name))
	for word in FOR_ALL:
		if not String(word) in had:
			out.append(_entry(NxContent.trait_node(word), "own"))
	return out


## What its own thing gives it by itself.
static func _given(sp: NxMonster) -> Dictionary:
	var own := NxContent.own_skill(sp)
	return own.gives if own != null else {}


static func _has_surge(sp: NxMonster, start: Array) -> bool:
	return NxContent.own_card(sp).get("elem", false) or start.any(func(s: Dictionary) -> bool: return s.basic == &"surge")


## The masteries beside its own: those of its Kin and its Element, none that is nothing without a Surge for who begins without one.
static func _masteries(sp: NxMonster, start: Array) -> Array:
	var out := []
	for side in sp.trees.size():
		for m in NxContent.tree(sp.trees[side]).masteries:
			if _has_surge(sp, start) or m.get("needs", "") != "surge" and m.get("on", {}).keys() != ["surge"]:
				out.append(_entry(NxBasics.mastery_node(sp.trees[side], m), ["kin", "elem"][side]))
	return out


## The upgrades that fit a card with everything it was offered before. A heavy one from Core on. The second step of a mark only where the card
## has had that mark from the start: one put on it by an upgrade may not have been chosen.
static func open_upgrades(sp: NxMonster, card: Dictionary, at: int) -> Array:
	var out := []
	if card.get("own", false):
		for n in NxContent.own_nodes(sp):
			if not n.get("mastery", false) and not n.id in card.ups:
				out.append(_entry(n, "own", sp.signature))
	for side in sp.trees.size():
		for up in NxBasics.upgrades_of(sp.trees[side]):
			if NxBasics.fits(card, sp.trees[side], up) and (up.name != NxContent.tree(sp.trees[side]).second.name or card.id == NxBasics.id_of(card.basic, sp.trees[side])) and (at >= CORE or not up.on[String(card.basic)].has("heavy")):
				out.append(_entry(NxBasics.node(card, sp.trees[side], up), ["kin", "elem"][side], card.id))
	return out


## An upgrade for the card `id`, in an array; empty where it has none left. What the knot has already comes last.
static func _upgrade(id: StringName, knot: Dictionary, cards: Dictionary, sp: NxMonster, at: int, rng: RandomNumberGenerator) -> Array:
	var open := open_upgrades(sp, cards[id], at)
	if open.is_empty():
		return []
	var done: Array = (knot.entries + knot.extra).map(does)
	var others := open.filter(func(e: Dictionary) -> bool: return not does(e) in done)
	var e: Dictionary = _take(others if not others.is_empty() else open, rng)
	if e.node.has("pool"):
		var pool := StringName(e.node.pool)
		NxBasics.take(cards[id], pool, NxBasics.named(NxBasics.upgrades_of(pool), e.node.name))
	else:
		cards[id].ups.append(e.id)
	return [e]


## What an upgrade does, whatever its name: two that do the same in one knot are no choice.
static func does(e: Dictionary) -> String:
	if e.node.has("pool"):
		return str(NxBasics.named(NxBasics.upgrades_of(StringName(e.node.pool)), e.node.name).on[e.node.basic])
	return str({e.node.effect: e.node.value}) if e.node.effect != "trait" else String(e.node.target)


## The name of the card an upgrade is for.
static func card_name(e: Dictionary) -> String:
	if NxContent.skill(e.on) != null:
		return NxContent.skill(e.on).display_name
	var pool := String(e.on).trim_prefix(e.node.basic + "_")
	return NxBasics.card(StringName(e.node.basic), StringName(("kin_" if NxContent.tree(StringName("kin_" + pool)) != null else "elem_") + pool)).name


static func _shuffled(items: Array, rng: RandomNumberGenerator) -> Array:
	var order := items.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var x: Variant = order[i]
		order[i] = order[k]
		order[k] = x
	return order


## Upgrades for the cards it begins with until the knot has `most`, each for another card where that has one left.
static func _open(knot: Dictionary, most: int, firsts: Array, cards: Dictionary, sp: NxMonster, at: int, rng: RandomNumberGenerator) -> void:
	var order := _shuffled(firsts, rng)
	var others := order.filter(func(id: StringName) -> bool: return not knot.entries.any(func(e: Dictionary) -> bool: return e.on == id))
	for id: StringName in others + order:
		if knot.entries.size() < most:
			knot.entries.append_array(_upgrade(id, knot, cards, sp, at, rng))


## Of one skill knot before it an upgrade for each entry, shut unless that was chosen. In the place of what takes none stands one more for a
## card of the start. Where the knot is full (`MOST`) the entries the talent has added go without, the last first: their ids stand in
## `without`, and the tree says so at the entry.
static func _bound(knot: Dictionary, firsts: Array, cards: Dictionary, sp: NxMonster, at: int, rng: RandomNumberGenerator) -> void:
	var order := _shuffled(firsts, rng)
	var asked: Dictionary = _take(knot.asks, rng)
	knot.erase("asks")
	for e: Dictionary in asked.entries + asked.extra:
		if e.get("mark", "") == "⌂":
			continue
		if knot.entries.size() + knot.extra.size() >= MOST:
			knot.get_or_add("without", []).append(e.id)
			continue
		for id: StringName in ([e.on] if e.node.effect == "card" else []) + order:
			var found := _upgrade(id, knot, cards, sp, at, rng)
			if not found.is_empty():
				found[0].node = found[0].node.merged({needs = e.id, asks = e.name})
				knot.extra.append(found[0].merged({mark = "●"}))
				break


static func _entry(n: Dictionary, side: String, on: StringName = &"") -> Dictionary:
	var kind := "active" if n.effect in ["learn", "card"] and not n.get("mastery", false) else "passive" if n.effect == "trait" and on == &"" else "change"
	return {id = String(n.id), name = n.name, kind = kind, side = side, node = n, on = on,
			cats = NxCategory.of(n).map(func(c: StringName) -> String: return String(BattleTerms.sign_of(c)))}


## Two entries for each body knot (`NxStats.BODY`), never for the same stat, by the weights of the species. What was chosen at the knots
## before can shut one of them (`body_why`), never both; what is open gives all it says and takes all it says.
static func _stats(sp: NxMonster, rng: RandomNumberGenerator) -> Array:
	var pairs := _body_pairs(sp, rng, rng.randi_range(1, 100) <= NxStats.LIMIT_TREES)
	if pairs.is_empty():                       # no room for a limit
		pairs = _body_pairs(sp, rng, false)
	return pairs.map(func(pair: Array) -> Array: return pair.map(func(e: Dictionary) -> Dictionary:
		return e.merged({name = NxStats.body_text(e), gain = e.kind, kind = "stat", side = "stat", cats = [], node = {}, on = &""}, true)))


## Pairs for the body knots from `at` on, drawn so that the later ones find theirs; [] where there are none. `paths`: what the choices
## before can have changed, `had`: what was offered.
static func _body_pairs(sp: NxMonster, rng: RandomNumberGenerator, limit: bool, at := ORDER.find("stat"), paths: Array = [{}], had: Array = []) -> Array:
	var odds := NxStats.weights(sp)
	var last: bool = at == ORDER.rfind("stat")
	var open := []                             # [an entry, the paths it is open on]
	for e in NxStats.BODY:
		var its := range(paths.size()).filter(func(k: int) -> bool: return body_why(sp, e, at, paths[k]) == "")
		if not its.is_empty() and (e.kind != "limit" or limit and last):
			open.append([e, its])
	var options := []
	var weights := PackedFloat32Array()
	for a in open.size():
		for c in range(a + 1, open.size()):
			var two := [open[a], open[c]]
			if two[0][0].favours == two[1][0].favours or limit and last and two[1][0].kind != "limit":      # it stands last in `NxStats.BODY`
				continue
			if not range(paths.size()).all(func(k: int) -> bool: return k in two[0][1] or k in two[1][1]):
				continue
			options.append(two)
			weights.append(two.reduce(func(w: float, x: Array) -> float:
				return w * NxStats.KINDS[x[0].kind] * odds[NxStats.FIELDS.find(x[0].favours)] * x[1].size() / paths.size() * (0.1 if x[0].id in had else 1.0), 1.0))      # the same again is the last resort
	while not options.is_empty():
		var k := rng.rand_weighted(weights)
		var two: Array = options.pop_at(k)
		weights.remove_at(k)
		if rng.randi_range(0, 1):
			two.reverse()
		var pair := two.map(func(x: Array) -> Dictionary: return x[0])
		if last:
			return [pair]
		var next := []
		for x: Array in two:
			for p: int in x[1]:
				var sum := with_body(paths[p], x[0])
				if not next.has(sum):
					next.append(sum)
		var rest := _body_pairs(sp, rng, limit, ORDER.find("stat", at + 1), next, had + pair.map(func(e: Dictionary) -> String: return e.id))
		if not rest.is_empty():
			return [pair] + rest
	return []


## What the body has changed by, and by the entry `e` too.
static func with_body(had: Dictionary, e: Dictionary) -> Dictionary:
	var sum := had.duplicate()
	for key: String in e.gives:
		sum[key] = int(sum.get(key, 0)) + int(e.gives[key])
	return sum


## Why the entry `e` of the knot `at` is shut for who has changed by `had` at the body knots before, or "": what it raises has to stay within
## the most to the end, what it lowers above the least at once, and a limit has to take something in the end.
static func body_why(sp: NxMonster, e: Dictionary, at: int, had: Dictionary) -> String:
	var given := _given(sp)
	var stage := 1 + (at + 1) / NxContent.STEPS      # as it has chosen
	for i in NxStats.FIELDS.size():
		var key: String = NxStats.FIELDS[i]
		var by := int(e.gives.get(key, 0))
		var end: int = NxStats.natural(4)[i] + int(given.get(key, 0)) + int(had.get(key, 0))
		if by > 0 and end + by > NxStats.MOST[i]:
			return "it would go past the most of %d %s" % [NxStats.MOST[i], NxStats.LABELS[i]]
		if by < 0 and NxStats.natural(stage)[i] + int(had.get(key, 0)) + by < NxStats.FLOOR[i]:
			return "it has too little %s to give" % NxStats.LABELS[i]
		if e.get("most", {}).has(key) and end <= e.most[key]:
			return "it would end with %d %s: the limit would take nothing" % [end, NxStats.LABELS[i]]
	return ""


## Whether an entry teaches a card whose price is the own Copy.
static func costs_copy(e: Dictionary) -> bool:
	var id: String = e.node.get("target", "") if e.node.get("effect", "") == "learn" else ""
	if e.node.get("effect", "") == "mastery":
		var m := NxBasics.named(NxContent.tree(StringName(e.node.pool)).masteries, e.node.name)
		id = str(m.get("value", "")) if m.get("effect", "") == "learn" else ""
	return id != "" and NxContent.skill(StringName(id)).price


## Why one who has changed by `had` at the body knots cannot take such a card, or "": its Statue would never bear the price.
static func price_why(sp: NxMonster, had: Dictionary) -> String:
	var least := NxBattle.FALL_POWER + 1
	return "" if NxStats.natural(4)[3] + int(_given(sp).get("power", 0)) + int(had.get("power", 0)) >= least else "needs %d Power" % least


## One entry more a stage for who has a positive home, of what is left: a skill or a mastery, else an upgrade for a card of the start, at last for
## one of an earlier knot, open to who has chosen that. The key
## (Kin or Element) says which side it counts for, not which pool it is from; a positive home opens both.
static func _home(knots: Array, pool: Array, masteries: Array, firsts: Array, cards: Dictionary, sp: NxMonster, rng: RandomNumberGenerator) -> void:
	var keys := ["kin", "kin", "elem", "elem"]
	for stage in 4:
		var key: String = _take(keys, rng)
		var mine: Array = knots.slice(stage * NxContent.STEPS, (stage + 1) * NxContent.STEPS)
		var found := false
		for knot: Dictionary in mine:
			if not found and knot.kind in ["skill", "mastery"]:
				found = _fill(knot, pool if knot.kind == "skill" else masteries, knot.entries.size() + knot.extra.size() + 1, rng, key)
		if found:
			continue
		var at := ORDER.find("up", stage * NxContent.STEPS)
		for id: StringName in firsts:
			if not found:
				for e: Dictionary in _upgrade(id, knots[at], cards, sp, at, rng):
					knots[at].extra.append(e.merged({mark = "⌂", home = key}))
					found = true
		for knot: Dictionary in knots.slice(0, at):      # nothing is left for those: for a skill it may have chosen before
			for o: Dictionary in knot.entries + knot.extra:
				if found or not cards.has(o.on):
					continue
				for e: Dictionary in _upgrade(o.on, knots[at], cards, sp, at, rng):
					e.node = e.node.merged({needs = o.id, asks = o.name})
					knots[at].extra.append(e.merged({mark = "⌂", home = key}))
					found = true
