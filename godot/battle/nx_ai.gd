class_name NxAi
extends RefCounted
## The opponent of the battle: it tries the turns its monster can take, on copies of the battle, and
## plays the one whose end it likes best. It knows nothing the player cannot see.

const BUDGET := 2500
## The round after which a tamer who wants to catch fights to win instead.
const GIVE_UP := 15

## Ways to the nearest enemy, by the squares the enemies stand on: they rarely move during one turn.
static var _ways := {}


## The actions of the active monster's turn: {type = "step", dir} · {type = "skill", i, dir} · {type = "tamer", i,
## cell, cell2}; `act` plays one. Whoever plays them
## ends the turn afterwards if it is still that monster's.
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
	# the tamer: what moves, heals or changes an announced attack; of terrain it lays the Seal only, against wild
	# monsters, on or next to one that is hurt
	for i in b.tamer().skills.size():
		var seal: bool = b.wild and side == 0 and b.tamer().skills[i].id == NxContent.SEAL
		if not b.can_tamer(i) or (b.tamer().skills[i].kind == &"terrain" and not seal):
			continue
		var targets := b.tamer_targets(i)
		if seal:
			targets = targets.filter(func(c: Vector2i) -> bool:
				return b.units.any(func(w: NxUnit) -> bool:
					return w.alive and w.side == 1 and not w.sprite and w.hp < w.max_hp and absi(w.pos.x - c.x) + absi(w.pos.y - c.y) <= 1))
		if b.tamer().skills[i].kind == &"revive":
			targets = targets.slice(0, 3)            # where it returns matters little to the plan
		for c in targets:
			if b.tamer().skills[i].kind == &"bolt" and (b.unit_at(c) == null or b.unit_at(c).side == side):
				continue                             # a Bolt is aimed at an enemy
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


## Skips what can do nothing: a strike with nobody in it, an announcement or Harm Ground nobody stands near.
static func _worth(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> bool:
	if card.kind == &"gather" or card.kind == &"overdrive" or card.kind == &"wind":
		return dir == 0                       # they face nowhere
	var squares := b.area(u, card, dir)
	if squares.is_empty():
		return false
	if card.kind == &"dash" or card.kind == &"jump":
		return true
	if card.kind == &"turn":                  # only where an announced attack stands
		return squares.any(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c) != u and not b.unit_at(c).pending.is_empty())
	if card.kind == &"marker":
		return u.marker.x >= 0
	if card.kind == &"summon":
		return b.unit_at(squares[0]) == null and b.ground(squares[0]) != NxBattle.BLOCK
	for c in squares:
		var t := b.unit_at(c)
		if card.kind == &"strike" or card.kind == &"swap" or card.kind == &"hold":
			if t != null and t != u:
				return true
			if card.kind == &"strike" and int(card.push) != 0 and b.ground(c) == NxBattle.BLOCK:      # a Block to shove into an enemy
				for d in NxBattle.DIRS:
					var o := b.unit_at(c + d)
					if o != null and o.side != u.side and not o.tree:
						return true
			continue
		for o in b.units:
			if o.alive and o.side != u.side and absi(o.pos.x - c.x) + absi(o.pos.y - c.y) <= 1:
				return true
	return false


static func _key(b: NxBattle) -> String:
	var u := b.active()
	var key := "%d|%d|%s|%d|%s|%s|%d|%d" % [u.index, u.ap, str(u.used), hash(b.terrain), u.marker, str(b.tamer().used), b.bolts.size(), b.again]
	key += "|%d" % b.units.size()
	for x in b.units:
		key += "|%d,%d,%d,%d,%d,%d,%d,%d" % [x.pos.x, x.pos.y, x.hp, x.guard, x.still, x.pace, x.boost, int(x.twice) + 2 * int(x.stride) + 4 * x.held]
	return key


## How good a position is for `side`.
static func score(b: NxBattle, side: int) -> float:
	# against wild monsters side 0 wants to catch: a caught one counts, one felled beside the Seal is a loss while a
	# catch is still possible, and a win without a catch is put off as long as one is
	var can_catch := false
	var held_seal := false
	if b.wild:
		can_catch = b.terrain.has(NxBattle.SEAL)
		for i in b.tamers[0].skills.size():
			if b.tamers[0].skills[i].id == NxContent.SEAL and b.tamer_left(0, i) > 0:
				can_catch = true
				held_seal = true
	if b.over:
		if b.wild and side == 0 and b.winner == 0:
			return 5.0 if b.caught.is_empty() and can_catch and b.round_no <= GIVE_UP else 1000.0 + 60.0 * b.caught.size()
		return 0.0 if b.winner == 2 else (1000.0 if b.winner == side else -1000.0)
	if b.statues:
		return _score_statues(b, side)
	var total := 0.0
	if b.wild:
		var sign := 1.0 if side == 0 else -1.0
		total += 60.0 * b.caught.size() * sign
		if held_seal:                                # a Seal not yet laid is worth keeping until a monster is half down
			total += 6.0 * sign
		for u in b.units:
			if u.side != 1 or u.sprite:
				continue
			if u.alive and b.ground(u.pos) == NxBattle.SEAL:       # the more it is hurt, the nearer the catch
				total += 12.0 * (1.0 - float(u.hp) / u.max_hp) * sign
			elif not u.alive and not b.caught.has(u.index) and can_catch and side == 0 and b.round_no <= GIVE_UP:
				total -= 14.0
	var way := _way(b, side)
	for bolt in b.bolts:                        # counted like an announced attack: who stands in it may still leave
		for c: Vector2i in bolt.cells:
			var t := b.unit_at(c)
			if t != null:
				total += (minf(bolt.damage, t.hp) * 1.8 + (4.0 if bolt.damage >= t.hp else 0.0)) * (1.0 if t.side != side else -1.0) * 0.6
	if b.again >= 0:
		total += 6.0 if b.units[b.again].side == side else -6.0
	var edge_near: bool = b.edge_round() > 0 and b.edge_round() - b.round_no <= 1
	for u in b.units:
		if not u.alive:
			continue
		if u.side == NxBattle.NEUTRAL:
			continue
		var mine := u.side == side
		if edge_near and b.on_edge(u.pos):          # it falls with the edge at the start of the next round
			total -= ((8.0 + 2.5 * u.hp) if not u.sprite else (8.0 if u.tree else 1.0)) * (1.0 if mine else -1.0)
		if u.tree:                               # its fall hurts every monster of its side
			var here := 0                         # what its fall would cost its side
			for m in b.units:
				if m.alive and m.side == u.side and not m.sprite:
					here += b.tree_harm(u.side)
			total += (2.0 + 2.5 * here + 3.0 * (u.hp - 1)) * (1.0 if mine else -1.0)
			continue
		if u.sprite:
			total += (1.0 + u.hp) * (1.0 if mine else -1.0)
			continue
		total += (10.0 + 3.0 * u.hp) * (1.0 if mine else -1.0)
		total += (0.3 * u.pace + 1.2 * u.boost + (6.0 if u.twice else 0.0)) * (1.0 if mine else -1.0)
		if u.still > 0:
			total -= 5.0 if mine else -5.0
		if u.held == 1 or u.held == 2:
			total -= 2.0 if mine else -2.0
		if u.guard > 0:
			total += 3.0 if mine else -3.0
		if b.ground(u.pos) == NxBattle.SPRING and u.hp < u.max_hp:
			total += 1.5 if mine else -1.5
		# an announced attack counts for what stands in it now, less than damage done: its targets may still leave
		if not u.pending.is_empty():
			var dmg := b.skill_damage(u, u.skills[u.pending.skill])
			for c in b.pending_area(u):
				var t := b.unit_at(c)
				if t == null or t == u or t.side == NxBattle.NEUTRAL:
					continue
				var worth := minf(dmg, t.hp) * 1.8 + (4.0 if dmg >= t.hp else 0.0)
				if t.tree:
					worth = minf(dmg, t.hp) * 1.5 + (9.0 if dmg >= t.hp else 0.0)
				total += worth * (1.0 if t.side != side else -1.0) * (0.6 if t.side != u.side else 1.0)
		if mine:
			total -= 0.5 * way[u.pos.y * NxBattle.SIZE + u.pos.x]
	return total


## A statue battle: Statues count most, and an announced attack that holds one counts nearly as a hit, for a
## Statue cannot leave; a Copy in one may still step out.
static func _score_statues(b: NxBattle, side: int) -> float:
	var total := 0.0
	var way := _way(b, side)
	var edge_near: bool = b.edge_round() > 0 and b.edge_round() - b.round_no <= 1
	for u in b.units:
		if not u.alive:
			continue
		var mine := u.side == side
		var sign := 1.0 if mine else -1.0
		if u.statue:
			total += (60.0 + 15.0 * (u.hp - 1)) * sign
			continue
		if u.sprite:
			total += sign
			continue
		total += (7.0 + 1.0 * u.hp + 0.3 * u.pace + 1.2 * u.boost + (6.0 if u.twice else 0.0)) * sign
		if edge_near and b.on_edge(u.pos):
			total -= 6.0 * sign
		if u.held == 1 or u.held == 2:
			total -= 2.0 * sign
		if not u.pending.is_empty():
			for c in b.pending_area(u):
				var t := b.unit_at(c)
				if t == null or t == u:
					continue
				var dmg := b.skill_damage(u, u.skills[u.pending.skill])       # a Copy may still leave: it counts little
				var worth := 3.0 if dmg >= t.hp or b.copy_hp == &"" else 3.0 * dmg / t.hp
				if t.statue:                       # an own Statue in an attack weighs more than an enemy's: the attack that
					worth = 12.0                     # stands already acts before one announced now, and the last Statue is the battle
					if t.hp <= 1:
						var last := not b.units.any(func(o: NxUnit) -> bool: return o.alive and o.statue and o.side == t.side and o != t)
						worth = (150.0 if last else 45.0) if t.side == side else (60.0 if last else 30.0)
				elif t.sprite:
					worth = 0.5
				total += worth * (1.0 if t.side != side else -1.0)
		if mine:
			total -= 0.5 * way[u.pos.y * NxBattle.SIZE + u.pos.x]
	return total


## For every square the steps to the nearest enemy of `side`; in a statue battle to its nearest Statue, around Blocks; a square of Harm Ground counts as 3.
static func _way(b: NxBattle, side: int) -> PackedInt32Array:
	var key := "%d|%d" % [side, hash(b.terrain)]
	for u in b.units:
		if u.alive and (u.side != side or u.tree or u.statue) and (not u.sprite or u.tree or u.statue or u.side == NxBattle.NEUTRAL):
			key += "|%d,%d" % [u.pos.x, u.pos.y]
	if _ways.has(key):
		return _ways[key]
	var n := NxBattle.SIZE
	var d := PackedInt32Array()
	d.resize(n * n)
	d.fill(99)
	var open: Array[int] = []
	for u in b.units:
		if u.alive and u.side != side and (u.statue if b.statues else (not u.sprite or u.tree)):
			d[u.pos.y * n + u.pos.x] = 0
			open.append(u.pos.y * n + u.pos.x)
	var shut := {}                               # what stands and does not walk: the own Tree of Life, a Warden
	for u in b.units:
		if u.alive and (((u.tree or u.statue) and u.side == side) or u.side == NxBattle.NEUTRAL):
			shut[u.pos] = true
	while not open.is_empty():
		var at: int = open.pop_front()
		var c := Vector2i(at % n, at / n)
		for dir in NxBattle.DIRS:
			var to := c + dir
			if not b.inside(to) or b.ground(to) == NxBattle.BLOCK or shut.has(to):
				continue
			var cost := d[at] + (3 if b.ground(to) == NxBattle.HARM else 1)
			if cost < d[to.y * n + to.x]:
				d[to.y * n + to.x] = cost
				open.append(to.y * n + to.x)
	_ways[key] = d
	return d


## Where the side whose turn it is to set a Statue before a statue battle sets it (`NxBattle.placing`): as far
## from the enemy Statues as it can, then from its own. Of equal squares the first in an order drawn from the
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
		var key := [-foe, -own, hash([c, b.units.size(), hash(b.terrain)]) % 1000]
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
