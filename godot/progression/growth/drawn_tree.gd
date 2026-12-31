class_name NxDrawnTree
extends RefCounted
## One visible tree, shared by Growth and the tree trial. An entry keeps its full node and
## the starter that a pool upgrade changes. Extras are alternatives at the same knot.

const ORDER := ["skill", "stat", "passive", "skill", "stat", "strong",
		"up", "stat", "passive", "up", "stat", "mastery"]


static func draw(sp: NxMonster, rng: RandomNumberGenerator, talent: int) -> Array:
	var pool := _pools(sp)
	var order := ORDER.duplicate()
	if NxContent.skill(sp.signature).kind == &"passive":
		order[2] = "up"
	# Draw the four open skills before pairing. The remainders can only appear at home.
	for side in ["kin", "elem"]:
		for i in 2:
			pool.skill.append(_take(pool[side], rng))
	var stats := _stats(sp, rng)
	var knots := []
	for kind: String in order:
		var entries: Array = stats.pop_front() if kind == "stat" else [_take(pool[kind], rng), _take(pool[kind], rng)]
		knots.append({stage = floori(knots.size() / 3.0), kind = kind, entries = entries, extra = []})
	pool.skill = pool.kin + pool.elem
	_home(knots, pool, rng)
	_talent(knots, sp, rng, talent)
	return knots


static func _take(items: Array, rng: RandomNumberGenerator) -> Variant:
	return items.pop_at(rng.randi_range(0, items.size() - 1))


static func _entry(n: Dictionary, side: String, on: StringName = &"") -> Dictionary:
	var kind := "active" if n.effect == "learn" else "change"
	for part: Dictionary in [n] + n.get("more", []):
		if part.effect in ["trait", "gift"]:
			kind = "passive"
	var suffix := ""
	if n.has("pool"):
		suffix = " (▲)" if side == "kin" else " (◆)"
	return {id = String(n.id), name = n.name + suffix, kind = kind, side = side, node = n, on = on,
			cats = NxCategory.of(n).map(func(c: StringName) -> String: return String(NxCategory.group(c)))}


static func _pools(sp: NxMonster) -> Dictionary:
	var pool := {kin = [], elem = [], skill = [], up = [], passive = [], strong = [], mastery = []}
	for side in ["kin", "elem"]:
		var id := NxContent.strike(sp) if side == "kin" else NxContent.attack(sp)
		var card := NxContent.card(id)
		card.strike = side == "kin"
		card.elem = side == "elem"
		for n in NxContent.tree_nodes(sp.kin if side == "kin" else sp.element):
			if n.effect == "learn":
				pool[side].append(_entry(n, side))
			elif n.effect == "trait":
				pool.passive.append(_entry(n, side))
			elif NxContent.fits(n, card):
				var e := _entry(n, side, id)
				var kind := "strong" if n.get("tier", 1) > 1 else "up"
				pool["passive" if e.kind == "passive" else kind].append(e)
	var own := NxContent.own_nodes(sp)
	var reserved := []
	for n in own:
		if n.get("mastery", false):
			pool.mastery.append(_entry(n, "own"))
			for part: Dictionary in [n] + n.get("more", []):
				if part.effect == "trait":
					reserved.append(part.target)
	for n in own:
		if n.get("mastery", false) or n.target in reserved:
			continue
		var e := _entry(n, "own", sp.signature if n.target == String(sp.signature) else &"")
		pool["passive" if e.kind == "passive" else "up"].append(e)
	return pool


## Offer two different stats each time. Keep enough different choices for the last
## stages even if both entries of every earlier pair went to the same two stats.
static func _stats(sp: NxMonster, rng: RandomNumberGenerator) -> Array:
	var odds := Training.weights(sp)
	var base := Training.base(-1, 4)
	var room := []
	for i in 4:
		room.append((Training.MOST[i] - base[i]) / Training.STEP[i])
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
			var amount: int = Training.STEP[i]
			pair.append({id = Training.FIELDS[i], name = "+%d %s" % [amount, Training.LABELS[i]],
					amount = amount, kind = "stat", side = "stat", cats = [], node = {}, on = &""})
		pairs.append(pair)
	return pairs


## Serve the stages with the fewest options first. The ground or zone is the key,
## independent of which pool supplied that alternative.
static func _home(knots: Array, pool: Dictionary, rng: RandomNumberGenerator) -> void:
	var keys := ["kin", "kin", "elem", "elem"]
	for stage in [1, 3, 0, 2]:
		var options := []
		for at in [stage * 3, stage * 3 + 2]:
			var kind: String = knots[at].kind
			if not pool[kind].is_empty():
				options.append(at)
		var knot: Dictionary = knots[_take(options, rng)]
		var e: Dictionary = _take(pool[knot.kind], rng)
		knot.extra.append(e.merged({mark = "⌂", home = _take(keys, rng)}))


static func _talent(knots: Array, sp: NxMonster, rng: RandomNumberGenerator, talent: int) -> void:
	var open := knots.filter(func(k: Dictionary) -> bool: return k.kind in ["skill", "passive"])
	var foreign := {skill = [], passive = []}
	for n in NxContent.special_pool(sp):
		foreign["skill" if n.effect == "learn" else "passive"].append(n)
	for i in mini(talent, open.size()):
		var knot: Dictionary = _take(open, rng)
		var e := _entry(_take(foreign[knot.kind], rng), "foreign")
		knot.extra.append(e.merged({mark = "★"}))
