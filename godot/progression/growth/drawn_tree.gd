class_name NxDrawnTree
extends RefCounted
## Draws the tree of a monster (docs/battle/monsters.md §6): twelve knots {stage, kind, entries, extra}, a choice for each
## rank. An entry: {id, name, kind: `active`, `passive`, `change` or `stat`, side: the pool it comes from, node, on: the id of the
## card an upgrade changes, cats}; a stat has its `amount`. `extra` holds what stands beside the two, with a `mark`: ● an upgrade for who has
## chosen an entry of an earlier knot (`node.needs`), ★ what the talent adds, ⌂ with `home` (`kin` or `elem`), what opens it. A tree is
## kept with its monster, so what is written here stays readable.

const ORDER := ["skill", "stat", "up", "skill", "stat", "up",
		"skill", "stat", "up", "skill", "up", "mastery"]
## The names of the kinds.
const KNOTS := {skill = "Skill", stat = "Body", up = "Upgrade", mastery = "Mastery"}
## The first knot of Core: from here on every monster has the 3 AP a heavy Surge costs.
const CORE := 6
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
				knot.entries.append(_entry(NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id == NxContent.MASTERY_IDS[0])[0], "own"))
				_fill(knot, masteries, 1 + talent + 1, rng)
		knots.append(knot)
	for at in ORDER.size():                    # what is open to all comes first, so that no knot goes without
		if ORDER[at] == "up":
			_open(knots[at], firsts, cards, sp, at, rng)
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
	var had: Array = [String(NxContent.skill(sp.signature).gives.get("trait", ""))]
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


static func _has_surge(sp: NxMonster, start: Array) -> bool:
	return NxContent.skill(sp.signature).own_surge or start.any(func(s: Dictionary) -> bool: return s.basic == &"surge")


## The masteries beside its own: those of its Kin and its Element, none that is nothing without a Surge for who begins without one. The Void
## has its own second one.
static func _masteries(sp: NxMonster, start: Array) -> Array:
	var out := []
	for side in sp.trees.size():
		for m in NxContent.tree(sp.trees[side]).masteries:
			if _has_surge(sp, start) or m.get("needs", "") != "surge" and m.get("on", {}).keys() != ["surge"]:
				out.append(_entry(NxBasics.mastery_node(sp.trees[side], m), ["kin", "elem"][side]))
	if sp.element == &"":
		out.append(_entry(NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.id == NxContent.MASTERY_IDS[1])[0], "own"))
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


## Two upgrades for two of the three cards it begins with.
static func _open(knot: Dictionary, firsts: Array, cards: Dictionary, sp: NxMonster, at: int, rng: RandomNumberGenerator) -> void:
	var order := _shuffled(firsts, rng)
	for id: StringName in order + order:
		if knot.entries.size() < 2:
			knot.entries.append_array(_upgrade(id, knot, cards, sp, at, rng))


## Of one skill knot before it an upgrade for each entry, shut unless that was chosen. In the place of what takes none stands one more for a
## card of the start.
static func _bound(knot: Dictionary, firsts: Array, cards: Dictionary, sp: NxMonster, at: int, rng: RandomNumberGenerator) -> void:
	var order := _shuffled(firsts, rng)
	var asked: Dictionary = _take(knot.asks, rng)
	knot.erase("asks")
	for e: Dictionary in asked.entries + asked.extra:
		if e.get("mark", "") == "⌂":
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


## Offer two different stats each time, by the weights of the species and none so often that natural growth, its body and the steps
## offered pass its most. Keep enough different choices for the last knots.
static func _stats(sp: NxMonster, rng: RandomNumberGenerator) -> Array:
	var odds := NxStats.weights(sp)
	var last := NxStats.natural(4)
	var gives := NxContent.skill(sp.signature).gives
	var room := []
	for i in 4:
		room.append((NxStats.MOST[i] - last[i] - int(gives.get(NxStats.FIELDS[i], 0))) / NxStats.STEP[i])
	var pairs := []
	for later in range(ORDER.count("stat") - 1, -1, -1):
		var options := []
		var weights := PackedFloat32Array()
		for a in 4:
			for b in range(a + 1, 4):
				if room[a] <= 0 or room[b] <= 0:
					continue
				var left := 0
				for i in 4:
					left += mini(room[i] - int(i == a or i == b), later)
				if left >= later * 2:
					options.append([a, b])
					weights.append(odds[a] * odds[b])
		var pair := []
		var selected: Array = options[rng.rand_weighted(weights)]
		if rng.randi_range(0, 1):
			selected.reverse()
		for i: int in selected:
			room[i] -= 1
			pair.append({id = NxStats.FIELDS[i], name = NxStats.step_text(i), amount = NxStats.STEP[i],
					kind = "stat", side = "stat", cats = [], node = {}, on = &""})
		pairs.append(pair)
	return pairs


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
