class_name NxDrawnTree
extends RefCounted
## Draws the tree of a monster (docs/battle/monsters.md §6): twelve knots {stage, kind, entries, extra}, a choice for each
## rank. An entry: {id, name, kind: `active`, `passive`, `change` or `stat`, side: the pool it comes from, node, on: the
## skill an upgrade changes, cats}; a stat has its `amount`. `extra` holds what the talent and the home add, with a `mark`: ★, or
## ⌂ with `home` (`kin` or `elem`), what opens it. A tree is kept with its monster, so what is written here stays readable.

const ORDER := ["skill", "stat", "passive", "skill", "stat", "strong",
		"up", "stat", "passive", "up", "stat", "mastery"]
const KNOTS := {skill = "Technique", stat = "Body", passive = "Passive", strong = "Damage", up = "Upgrade", mastery = "Mastery"}


static func draw(sp: NxMonster, rng: RandomNumberGenerator, talent: int) -> Array:
	var pool := _pools(sp)
	var order := ORDER.duplicate()
	if NxContent.skill(sp.signature).kind == &"passive":
		order[2] = "up"
	# Draw the open skills before pairing. The remainders can only appear at home.
	for side in ["kin", "elem"]:
		for i in mini(2, pool[side].size()):
			pool.skill.append(_take(pool[side], rng))
	var stats := _stats(sp, rng)
	var knots := []
	for at in order.size():
		var kind: String = order[at]
		var entries := []
		if kind == "stat":
			entries = stats.pop_front()
		else:                                 # two; where the pool is too small (the Void) its entries are spread over the knots
			for i in mini(2, ceili(float(pool[kind].size()) / order.slice(at).count(kind))):
				entries.append(_take(pool[kind], rng))
		knots.append({stage = floori(at / float(NxContent.STEPS)), kind = kind, entries = entries, extra = []})
	pool.skill = pool.kin + pool.elem
	if sp.element != &"":                     # the Void has no entry of a home
		_home(knots, pool, rng)
	_talent(knots, sp, pool.given, rng, talent)
	return knots


static func _take(items: Array, rng: RandomNumberGenerator) -> Variant:
	return items.pop_at(rng.randi_range(0, items.size() - 1))


## The kind of knot that offers a node.
static func knot_of(n: Dictionary) -> String:
	if n.get("mastery", false):
		return "mastery"
	if n.effect == "learn":
		return "skill"
	if not _traits(n).is_empty() or n.effect == "gift":
		return "passive"
	return "strong" if n.get("tier", 1) > 1 else "up"


## The passives a node gives.
static func _traits(n: Dictionary) -> Array:
	return ([n] + n.get("more", [])).filter(func(part: Dictionary) -> bool: return part.effect == "trait").map(func(part: Dictionary) -> String: return part.target)


static func _entry(n: Dictionary, side: String, on: StringName = &"") -> Dictionary:
	var kind := "active" if n.effect == "learn" else "change" if _traits(n).is_empty() and n.effect != "gift" else "passive"
	var suffix := ""
	if n.has("pool"):
		suffix = " (%s)" % BattleTerms.WORDS[&"strike" if side == "kin" else &"surge"][0]
	return {id = String(n.id), name = n.name + suffix, kind = kind, side = side, node = n, on = on,
			cats = NxCategory.of(n).map(func(c: StringName) -> String: return String(NxCategory.group(c)))}


## What the knots of a species draw from, by kind of knot, the skills by `kin` and `elem`; `given`: the passives it has by itself
## or can get here, so that none is offered twice.
static func _pools(sp: NxMonster) -> Dictionary:
	var pool := {kin = [], elem = [], skill = [], up = [], passive = [], strong = [], mastery = [], given = []}
	var gives: Dictionary = NxContent.skill(sp.signature).gives
	if gives.has("trait"):
		pool.given.append(String(gives.trait))
	var own := NxContent.own_nodes(sp)
	for n in own:
		if n.get("mastery", false):
			pool.mastery.append(_entry(n, "own"))
			pool.given.append_array(_traits(n))
	for side in ["kin", "elem"]:
		var id := NxContent.strike(sp) if side == "kin" else NxContent.attack(sp)
		for n in NxContent.tree_nodes(sp.kin if side == "kin" else sp.element):
			if n.effect == "learn":
				pool[side].append(_entry(n, side))
			elif not n.has("pool"):
				pool.passive.append(_entry(n, side))
				pool.given.append(n.target)
			elif NxContent.fits(n, NxContent.own_card(sp) if id == sp.signature else NxContent.card(id)):
				pool[knot_of(n)].append(_entry(n, side, id))
	for n in own:
		if n.get("mastery", false) or _traits(n).any(func(t: String) -> bool: return t in pool.given):
			continue
		pool[knot_of(n)].append(_entry(n, "own", sp.signature if n.target == String(sp.signature) else &""))
		pool.given.append_array(_traits(n))
	return pool


## Offer two different stats each time. Keep enough different choices for the last
## stages even if both entries of every earlier pair went to the same two stats.
static func _stats(sp: NxMonster, rng: RandomNumberGenerator) -> Array:
	var odds := NxStats.weights(sp)
	var last := NxStats.natural(4)
	var room := []
	for i in 4:
		room.append((NxStats.MOST[i] - last[i]) / NxStats.STEP[i])
	var pairs := []
	for stage in 4:
		var options := []
		var weights := PackedFloat32Array()
		for a in 4:
			for b in range(a + 1, 4):
				if room[a] <= 0 or room[b] <= 0:
					continue
				var left := 0
				for i in 4:
					left += mini(room[i] - int(i == a or i == b), 3 - stage)
				if left >= (3 - stage) * 2:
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


## Serve the stages with the fewest options first. The key (Kin or Element) says
## which side the alternative counts for, not which pool supplied it; a positive home opens both.
static func _home(knots: Array, pool: Dictionary, rng: RandomNumberGenerator) -> void:
	var keys := ["kin", "kin", "elem", "elem"]
	for stage in [1, 3, 0, 2]:
		var options := []
		for at in [stage * 3, stage * 3 + 2]:
			if not pool[knots[at].kind].is_empty():
				options.append(at)
		if options.is_empty():                # a passive signature with one upgrade less than the others: Qi Gathering goes without
			continue
		var knot: Dictionary = knots[_take(options, rng)]
		var e: Dictionary = _take(pool[knot.kind], rng)
		knot.extra.append(e.merged({mark = "⌂", home = _take(keys, rng)}))


static func _talent(knots: Array, sp: NxMonster, given: Array, rng: RandomNumberGenerator, talent: int) -> void:
	var open := knots.filter(func(k: Dictionary) -> bool: return k.kind in ["skill", "passive"])
	var foreign := {skill = [], passive = []}
	for n in NxContent.special_pool(sp):
		if n.effect == "learn" or not String(NxContent.gift(StringName(n.target)).get("trait", "")) in given:
			foreign[knot_of(n)].append(n)
	for i in mini(talent, open.size()):
		var knot: Dictionary = _take(open, rng)
		knot.extra.append(_entry(_take(foreign[knot.kind], rng), "foreign").merged({mark = "★"}))
