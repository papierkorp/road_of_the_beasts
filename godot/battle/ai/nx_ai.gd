class_name NxAi
extends RefCounted
## The opponent of the battle: it tries the turns its Copy can take, on copies of the battle, and plays the one
## whose end it likes best; before the battle it sets its Statues (`place`). It knows nothing the player cannot see.

const BUDGET := 2500

## Ways to the nearest enemy Statue, by the squares the Statues stand on.
static var _ways := {}


## The actions of the active Copy's turn: {type = "step", dir} · {type = "skill", i, dir} · {type = "tamer", i,
## cell, cell2}; `act` plays one. Whoever plays them
## ends the turn afterwards if it is still that Copy's.
static func plan(b: NxBattle) -> Array[Dictionary]:
	_ways.clear()
	var ctx := {left = BUDGET, seen = {}, best = -INF, plan = [] as Array[Dictionary]}
	_search(b, b.serial, b.active().side, [] as Array[Dictionary], ctx)
	return ctx.plan


static func _search(b: NxBattle, me: int, side: int, path: Array[Dictionary], ctx: Dictionary) -> void:
	# ending the turn here
	var e := b.clone()
	e.end_turn()
	_consider(e, side, path, ctx)
	if ctx.left <= 0:
		return
	var u := b.active()
	# the tamer: what moves or changes an announced attack, and a Bolt; it raises no Blocks
	for i in b.tamer().skills.size():
		if not b.can_tamer(i) or b.tamer().skills[i].kind == &"terrain":
			continue
		var targets := b.tamer_targets(i)
		for c in targets:
			if b.tamer().skills[i].kind == &"bolt" and (b.unit_at(c) == null or b.unit_at(c).side == side or b.unit_at(c).statue):
				continue                             # a Bolt is aimed at an enemy Copy
			var seconds := b.tamer_second(i, c)
			if seconds.is_empty():
				seconds = [Vector2i(-1, -1)]
			for c2: Vector2i in seconds:
				var n := b.clone()
				if not n.use_tamer(i, c, c2):
					continue
				ctx.left -= 1
				var next := path.duplicate()
				next.append({type = "tamer", i = i, cell = c, cell2 = c2})
				if n.over or n.serial != me:
					_consider(n, side, next, ctx)
				else:
					_branch(n, me, side, next, ctx)
	for i in u.skills.size():
		if not b.can_use(i):
			continue
		var card: Dictionary = u.skills[i]
		for dir in 4:
			if not _worth(b, u, card, dir):
				continue
			var n := b.clone()
			n.use_skill(i, dir)
			ctx.left -= 1
			var next := path.duplicate()
			next.append({type = "skill", i = i, dir = dir})
			if n.over or n.serial != me:
				_consider(n, side, next, ctx)
			else:
				_branch(n, me, side, next, ctx)
	for dir in 4:
		if not b.can_step(dir):
			continue
		var n := b.clone()
		n.step(dir)
		ctx.left -= 1
		var next := path.duplicate()
		next.append({type = "step", dir = dir})
		if n.over or n.serial != me:
			_consider(n, side, next, ctx)
		else:
			_branch(n, me, side, next, ctx)


static func _branch(n: NxBattle, me: int, side: int, path: Array[Dictionary], ctx: Dictionary) -> void:
	var key := _key(n)
	if ctx.seen.has(key) or ctx.left <= 0:
		return
	ctx.seen[key] = true
	_search(n, me, side, path, ctx)


static func _consider(b: NxBattle, side: int, path: Array[Dictionary], ctx: Dictionary) -> void:
	var value := score(b, side) - path.size() * 0.01
	if value > ctx.best:
		ctx.best = value
		ctx.plan = path.duplicate()


## Skips what can do nothing: a strike with nobody in it, an announcement or terrain nobody stands near.
static func _worth(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> bool:
	if card.kind in BattleTerms.SELF_KINDS or card.kind == &"pass":
		return dir == 0                       # they face nowhere
	var squares := b.area(u, card, dir)
	if squares.is_empty():
		return false
	if card.kind == &"offer":
		return b._offered(u, dir) != null
	if card.kind == &"dash" or card.kind == &"jump" or card.kind == &"tide":
		return true
	if card.kind == &"usurp":
		return b._waiting_in(u, card, dir) != null
	if card.kind == &"terrain" and card.lays == &"trap" and not squares.any(func(c: Vector2i) -> bool: return b.ground(c) == NxBattle.PLAIN and b.unit_at(c) == null):
		return false
	if card.kind in [&"turn", &"delay"]:      # only where an announced attack stands
		return squares.any(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c) != u and not b.unit_at(c).pending.is_empty())
	if card.kind == &"marker":
		return u.marker.x >= 0
	for c in squares:
		var t := b.unit_at(c)
		if card.kind == &"strike" or card.kind == &"swap" or card.kind == &"hold":
			if t != null and t != u:
				return true
			if card.kind == &"strike" and int(card.push) != 0 and b.ground(c) == NxBattle.BLOCK:      # a Block to shove into an enemy
				for d in NxBattle.DIRS:
					var o := b.unit_at(c + d)
					if o != null and o.side != u.side:
						return true
			continue
		for o in b.units:
			if o.alive and o.side != u.side and absi(o.pos.x - c.x) + absi(o.pos.y - c.y) <= 1:
				return true
	return false


static func _key(b: NxBattle) -> String:
	var u := b.active()
	var key := "%d|%d|%s|%d|%s|%s|%d|%d" % [u.index, u.ap, str(u.used), hash(b.terrain), u.marker, str(b.tamer().used), b.bolts.size(), b.again]
	key += "|%d|%d|%d" % [b.units.size(), mini(u.walked, 2), int(not u.pending.is_empty()) + 2 * int(b.aiming) + 4 * hash(b.traps)]
	for x in b.units:
		key += "|%d,%d,%d,%d,%d,%d,%d,%d" % [x.pos.x, x.pos.y, x.hp, x.guard, x.still, x.pace, x.boost, int(x.twice) + 2 * int(x.stride) + 4 * x.held]
		key += ",%d,%d,%d,%d,%d,%d,%d" % [x.haste_next, x.grown, x.whet, x.burning, x.free_steps, x.chase, x.gripped]
		key += ",%d" % (int(x.ward) + 2 * int(x.brace) + 4 * int(x.flown) + 8 * int(x.rooted) + 16 * int(x.fed) + 32 * int(x.stepped))
	return key


## How good a position is for `side`. Statues count most, and an announced attack that holds one counts nearly
## as a hit, for a Statue cannot leave; a Copy in one may still step out.
static func score(b: NxBattle, side: int) -> float:
	if b.over:
		return 0.0 if b.winner == 2 else (1000.0 if b.winner == side else -1000.0)
	var total := 0.0
	var way := _way(b, side)
	var edge_near: bool = b.edge_round() > 0 and b.edge_round() - b.round_no <= 1
	for bolt in b.bolts:                        # counted like an announced attack
		for c: Vector2i in bolt.cells:
			var t := b.unit_at(c)
			if t != null and not t.statue:
				total += _held(b, t, int(bolt.damage), side) * (1.0 if t.side != side else -1.0)
	for c: Vector2i in b.traps:                # worth something where the other side is near
		var near := b.units.any(func(o: NxUnit) -> bool: return o.alive and o.side != int(b.traps[c][0]) and not o.statue and absi(o.pos.x - c.x) + absi(o.pos.y - c.y) <= 2)
		total += (1.0 if near else 0.3) * (1.0 if int(b.traps[c][0]) == side else -1.0)
	if b.again >= 0:
		total += 6.0 if b.units[b.again].side == side else -6.0
	for u in b.units:
		if not u.alive:
			continue
		var mine := u.side == side
		var sign := 1.0 if mine else -1.0
		if u.statue:
			total += (60.0 + 15.0 * (u.hp - 1)) * sign
			if edge_near and b.on_edge(u.pos):
				total -= 50.0 * sign
			continue
		total += (7.0 + 1.0 * u.hp + 0.3 * u.pace + 1.2 * u.boost + (6.0 if u.twice else 0.0)) * sign
		total += (0.08 * u.haste_next + 1.5 * u.grown + 1.5 * u.whet + (2.0 if u.ward else 0.0) + (1.0 if u.brace else 0.0) - (5.0 if u.burning > 0 else 0.0)) * sign
		if edge_near and b.on_edge(u.pos):
			total -= 6.0 * sign
		if u.side == 1 and not b.seal.is_empty() and u.pos in (b.seal.cells as Array):      # a wild Copy keeps off the Seal
			total -= 12.0 * sign
		if u.still > 0:
			total -= 5.0 * sign
		if u.held == 1 or u.held == 2:
			total -= 2.0 * sign
		if u.guard > 0:
			total += 3.0 * sign
		if not u.pending.is_empty():
			var card := b.pending_card(u)
			var dmg := b.skill_damage(u, card)
			for c in b.pending_area(u):
				var t := b.unit_at(c)
				if t != null and t != u and not (card.also == &"pyre" and t.side == u.side):
					total += _held(b, t, dmg, side) * (1.0 if t.side != side else -1.0) * (0.5 if int(u.pending.get("wait", 0)) > 0 else 1.0)
		if mine:
			total -= 0.5 * way[u.pos.y * NxBattle.SIZE + u.pos.x]
	return total


## What it is worth that `t` stands in an announced attack of `dmg` damage, seen from `side`. A Copy may still
## leave: it counts little. An own Statue in an attack weighs more than an enemy's: the attack that stands already
## acts before one announced now, and the last Statue is the battle.
static func _held(b: NxBattle, t: NxUnit, dmg: int, side: int) -> float:
	if not t.statue:
		return 3.0 if dmg >= t.hp else 3.0 * dmg / t.hp
	if t.guard > 0:
		return 0.0
	if t.hp > 1:
		return 12.0
	var last := b.statues_of(t.side).size() == 1
	return (150.0 if last else 45.0) if t.side == side else (60.0 if last else 30.0)


## For every square the steps to the nearest enemy Statue of `side`, around Blocks and its own Statues.
static func _way(b: NxBattle, side: int) -> PackedInt32Array:
	var key := "%d|%d" % [side, hash(b.terrain)]
	for u in b.units:
		if u.alive and u.statue:
			key += "|%d,%d" % [u.pos.x, u.pos.y]
	if _ways.has(key):
		return _ways[key]
	var n := NxBattle.SIZE
	var d := PackedInt32Array()
	d.resize(n * n)
	d.fill(99)
	var open: Array[int] = []
	var shut := {}
	for u in b.units:
		if u.alive and u.statue:
			if u.side == side:
				shut[u.pos] = true
			else:
				d[u.pos.y * n + u.pos.x] = 0
				open.append(u.pos.y * n + u.pos.x)
	while not open.is_empty():
		var at: int = open.pop_front()
		var c := Vector2i(at % n, at / n)
		for dir in NxBattle.DIRS:
			var to := c + dir
			if not b.inside(to) or b.ground(to) == NxBattle.BLOCK or shut.has(to):
				continue
			if d[at] + 1 < d[to.y * n + to.x]:
				d[to.y * n + to.x] = d[at] + 1
				open.append(to.y * n + to.x)
	_ways[key] = d
	return d


## Where the side whose turn it is to set a Statue before the battle sets it (`NxBattle.placing`): off the edge,
## which falls, while a square inside is free; then as far from the enemy Statues as it can, then from its own. Of equal squares the first in an order drawn from the
## board, so that it is the same for the same battle.
static func place(b: NxBattle) -> Vector2i:
	var p: Dictionary = b.placing[0]
	var squares := b.place_squares()
	var best := squares[0]
	var best_key: Array = []
	for c in squares:
		var foe := 99
		var own := 99
		for u in b.units:
			if u.alive and u.statue:
				var d := absi(u.pos.x - c.x) + absi(u.pos.y - c.y)
				if u.side != p.side:
					foe = mini(foe, d)
				else:
					own = mini(own, d)
		var key := [1 if b.on_edge(c) else 0, -foe, -own, hash([c, b.units.size(), hash(b.terrain)]) % 1000]
		if best_key.is_empty() or key < best_key:
			best = c
			best_key = key
	return best


## Plays one action of a plan.
static func act(b: NxBattle, a: Dictionary) -> void:
	match a.type:
		"step": b.step(a.dir)
		"skill": b.use_skill(a.i, a.dir)
		"tamer": b.use_tamer(a.i, a.cell, a.cell2)
