class_name NxMarks
extends RefCounted
## What a basic skill does besides (docs/battle/monsters.md §3): its `marks`, a word → how much. The words of a mark of a Kin or an
## Element and those of an upgrade are the same ones (`BattleTerms.MARKS` says them). `NxBattle` calls in here as a skill begins
## (`begin`), as an attack is announced (`announced`) and once a skill has struck (`struck`).
##
## A card with marks has: basic (`strike`, `surge`, `push`, `pull`, `move`), marks, way: the direction its shape grows in. While it is
## used: ran, source: the own body it goes out from, side: the square chosen for a Block, start: where its Copy stood.

const BASIC: Array[StringName] = [&"strike", &"surge", &"push", &"pull", &"move"]


static func has(card: Dictionary, word: String) -> int:
	return int(card.get("marks", {}).get(word, 0))


# ---------------------------------------------------------------- how a card gets them

## Ways a Move goes on over who stands there: a card has one of them.
const MODES: Array[String] = ["barge", "castle", "through", "vault", "ride"]
## What an own Surge can take besides its own effect: only what asks neither for its squares nor for where it goes out from.
const FOR_OWN: Array[String] = ["damage", "heavy", "push", "step", "haste", "hasteshare", "wall", "hp", "hp_uses", "hpshare", "thorns",
		"cover", "cover_uses", "send", "anchor", "brace", "stoke", "gain"]


## Changes `card` by `fx`, a word → how much. Words that are no mark: damage, cost, hits, push, pull, reach · heavy: 1 AP, damage and
## Power more · shape: the direction it grows in (`long`, `wide`, `around`), one size · bigger, further: one size in its own direction, or
## in this one · more_x: so much more of x where it has any · least_x: x at least · along: goes along with who it pushes or pulls.
static func put(card: Dictionary, fx: Dictionary) -> void:
	if not card.has("marks"):
		card.marks = {}
	var marks: Dictionary = card.marks
	for key: String in fx:
		var v: Variant = fx[key]
		match key:
			"damage", "cost", "hits", "push", "reach": card[key] += int(v)
			"pull": card.push -= int(v)
			"heavy":
				for stat in ["cost", "damage", "hits"]:
					card[stat] += int(v)
			"shape":
				card.way = StringName(v)
				card.shape = BattleTerms.grown(card.shape, card.way)
			"bigger", "further":
				var way: StringName = card.get("way", &"ladder")      # an own Surge: by the ladder of its shape
				card.shape = BattleTerms.grown(card.shape, way if way != &"" else &"wide" if key == "bigger" else &"long")
				if card.has("way") and way == &"":
					card.way = &"wide" if key == "bigger" else &"long"
			"more_push": card.push += int(v) if card.push > 0 else 0
			"more_pull": card.push -= int(v) if card.push < 0 else 0
			"along":
				if card.push != 0:
					marks["follow" if card.push > 0 else "back"] = maxi(1, has(card, "follow" if card.push > 0 else "back"))
			"if_hp_hpshare":
				if has(card, "hp") > 0:
					marks.hpshare = 1
			_:
				if key.begins_with("more_"):
					var word := key.trim_prefix("more_")
					if has(card, word) > 0:
						marks[word] += int(v)
				elif key.begins_with("least_"):
					marks[key.trim_prefix("least_")] = maxi(int(v), has(card, key.trim_prefix("least_")))
				elif key in MODES and MODES.any(func(mode: String) -> bool: return mode != key and has(card, mode) > 0):
					if key == "vault" and has(card, "through") > 0:      # over others and Blocks is more than through others
						marks.erase("through")
						marks.vault = int(v)
				else:
					marks[key] = has(card, key) + int(v)


## Whether `fx` is something for `card`. `mark`: it is the mark of a pool or the second step of one, and may add to what is there; every
## other upgrade brings a thing of its own (`card.got`: what its upgrades have given before).
static func fits(card: Dictionary, fx: Dictionary, mark := false) -> bool:
	if not card.has("way"):                     # an own Surge
		return fx.keys().all(func(key: String) -> bool: return key in FOR_OWN) and not (fx.has("push") and int(card.push) < 0) \
				and not (fx.has("wall") and String(card.also).begins_with("lob"))
	if fx.has("shape"):
		if has(card, "throw") > 0 or has(card, "behind") > 0 or card.way != &"" and (not mark or card.way != StringName(fx.shape)) or BattleTerms.grown(card.shape, StringName(fx.shape)) == card.shape:
			return false
	for key: String in fx:
		if not mark and key in card.get("got", []):
			return false
		if not mark and key != "shape" and has(card, key) > 0:
			return false
		if key in MODES and MODES.any(func(mode: String) -> bool: return mode != key and has(card, mode) > 0):
			return false
	if fx.has("relay") and has(card, "again") > 0 or fx.has("again") and has(card, "relay") > 0:      # either gives a second use
		return false
	if fx.has("trade") and (card.push > 1 or has(card, "throw") > 0 or has(card, "behind") > 0) and card.basic == &"push":
		return false
	var moves: bool = ["follow", "back", "trade"].any(func(word: String) -> bool: return has(card, word) > 0)
	if fx.has("throw") or fx.has("behind"):
		return not moves and card.way == &"" and (card.push > 0 or fx.has("behind"))
	if fx.has("push") and not mark and (card.push < 0 or has(card, "trade") > 0):
		return false
	return not (moves and ["follow", "back", "trade"].any(func(word: String) -> bool: return fx.has(word) and has(card, word) == 0)) \
			and not (fx.has("follow") and has(card, "throw") > 0)


# ---------------------------------------------------------------- where it goes out from

## Whether from `at` it reaches an enemy it does something to.
static func reaches(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, at: Vector2i) -> bool:
	for c in b._cells(at, b.widened(u, card), dir):
		for t in b.units_at(c):
			if t.side != u.side and (not t.statue or card.basic == &"surge" or card.basic == &"strike" and b.exposed(t)):
				return true
	return false


## It was used in this turn already and may be once more, from another own Copy.
static func relayed(u: NxUnit, card: Dictionary) -> bool:
	return has(card, "relay") > 0 and has(card, "again") == 0 and u.used.any(func(i: int) -> bool: return u.skills[i].id == card.id)


## How often a turn it may be used.
static func times(card: Dictionary) -> int:
	return 2 if has(card, "again") > 0 or has(card, "relay") > 0 else 1


## The own body a skill goes out from, by its index; -1: its own Copy.
static func source(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, at := NxBattle.NOWHERE) -> int:
	if card.has("source"):
		return card.source
	if relayed(u, card):
		var t := b.unit_at(at) if at != NxBattle.NOWHERE else null
		if t == null or t == u or t.side != u.side:
			t = null
			for o in b.living(u.side):
				if o != u and (t == null or not reaches(b, u, card, dir, t.pos) and reaches(b, u, card, dir, o.pos)):
					t = o
		return t.index if t != null else -1
	if has(card, "rooted") == 0 or card.kind == &"move" or reaches(b, u, card, dir, u.pos):
		return -1
	var st := b._statue_of(u)
	if st != null and reaches(b, u, card, dir, st.pos):
		return st.index
	if has(card, "rooted") > 1:
		for o in b.living(u.side):
			if o != u and reaches(b, u, card, dir, o.pos):
				return o.index
	return -1


## The square its squares are counted from; `NOWHERE`: as for any other skill.
static func origin(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> Vector2i:
	if u.via >= 0 and not card.has("settled"):
		return NxBattle.NOWHERE
	if card.has("settled"):
		if has(card, "rush") > 0 and not card.has("rushed") and int(card.get("via", -1)) < 0:
			return run_to(b, u, card, dir, b._acts_at(u, card), has(card, "rush"))
		return NxBattle.NOWHERE
	var from := source(b, u, card, dir)
	if from >= 0:
		return b.units[from].pos
	if card.has("ran"):
		return NxBattle.NOWHERE
	var at := u.pos
	if has(card, "run") > 0:
		at = run_to(b, u, card, dir, at, _run(b, u, card))
	if has(card, "rush") > 0:
		at = run_to(b, u, card, dir, at, has(card, "rush"))
	return at if at != u.pos else NxBattle.NOWHERE


static func _run(b: NxBattle, u: NxUnit, card: Dictionary) -> int:
	return has(card, "run") + (2 if u.traits.has(&"runfirst") and _left(b, u, "runfirst", 1) > 0 else 0)


## Where a run of up to `n` squares from `from` ends: as soon as it reaches an enemy, at what stands in the way, on a Flow.
static func run_to(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, from: Vector2i, n: int) -> Vector2i:
	var at := from
	if reaches(b, u, card, dir, at):
		return at
	for k in range(1, n + 1):
		var c := from + NxBattle.DIRS[dir] * k
		if not b.inside(c) or b.ground(c) == NxBattle.BLOCK:
			break
		var t := b.stander_at(c)
		if t != null and t != u:
			if has(card, "over") == 0:
				break
			continue
		at = c
		if reaches(b, u, card, dir, at) or b.ground(c) >= NxBattle.FLOW_N and b.ground(c) <= NxBattle.FLOW_W and b._flows(u):
			break
	return at


static func _go(b: NxBattle, u: NxUnit, to: Vector2i, over: bool) -> void:
	if over and to != u.pos:
		b._enter(u, to, "dash")
		return
	var d := (to - u.pos).sign()
	while u.alive and u.pos != to:
		var c := u.pos + d
		b._enter(u, c, "dash")
		if u.pos != c:                          # carried off by a Flow
			break


# ---------------------------------------------------------------- the squares its side chooses

## As `NxBattle.picks`: a Block beside its Copy · another own Copy for the second use · where a Move begins or ends.
static func picks(b: NxBattle, u: NxUnit, card: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if card.kind == &"move":
		out.append(u.pos)
		var st := b._statue_of(u)
		if st != null and st.pos != u.pos and b.stander_at(st.pos) == null and (has(card, "rooted") > 0 or has(card, "passage") > 0 and _left(b, u, card.id + "/passage", 1) > 0):
			out.append(st.pos)
		if has(card, "join") > 0:
			for o in b.living(u.side):
				if o == u:
					continue
				for d in NxBattle.DIRS:
					if b._open(o.pos + d) and not out.has(o.pos + d):
						out.append(o.pos + d)
		if out.size() < 2:
			out.clear()
		return out
	if relayed(u, card):
		for o in b.living(u.side):
			if o != u:
				out.append(o.pos)
		return out
	if has(card, "wall") > 0:
		for k in NxBattle.BESIDE:
			if b._bare(u.pos + NxBattle.DIRS[k]):
				out.append(u.pos + NxBattle.DIRS[k])
	return out


# ---------------------------------------------------------------- it begins

## A skill begins: what it goes out from is settled, its Copy runs. The card as it goes on from here.
static func begin(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, at: Vector2i) -> Dictionary:
	var out := card.merged({start = u.pos, side = at, source = _source_now(b, u, card, dir, at)})
	if card.kind == &"move":
		out.goes = true
		var st := b._statue_of(u)
		if at != NxBattle.NOWHERE and at != u.pos:
			out.goes = st != null and at == st.pos
			if out.goes and has(card, "rooted") == 0:
				_spend(b, u, card.id + "/passage")
			b._enter(u, at, "teleport")
	elif has(card, "run") > 0 and out.source < 0 and u.via < 0:
		var to := run_to(b, u, card, dir, u.pos, _run(b, u, card))
		if to != u.pos and u.traits.has(&"runfirst") and NxBattle._squares_from(to, u.pos) > has(card, "run"):
			_spend(b, u, "runfirst")
		_go(b, u, to, has(card, "over") > 0)
	out.ran = true
	return out


## As `use_skill` has written its use down already, a second use is told by the count.
static func _source_now(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, at: Vector2i) -> int:
	if has(card, "relay") > 0 and has(card, "again") == 0 and u.used.filter(func(i: int) -> bool: return u.skills[i].id == card.id).size() < 2:
		return source(b, u, card.merged({marks = card.marks.merged({relay = 0}, true)}, true), dir)
	return source(b, u, card, dir, at)


## An announced attack acts: with Onrush its Copy runs first.
static func rushes(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> Dictionary:
	if has(card, "rush") == 0 or not card.has("settled") or card.has("rushed") or int(card.get("via", -1)) >= 0:
		return card
	_go(b, u, run_to(b, u, card, dir, u.pos, has(card, "rush")), false)
	return card.merged({rushed = true})


## The squares a Move goes over as the board stands, the last one where it ends.
static func path(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var last := 0
	for k in range(1, int(card.reach) + 1):
		var c := u.pos + NxBattle.DIRS[dir] * k
		if not b.inside(c) or b.ground(c) == NxBattle.BLOCK and has(card, "vault") == 0:
			break
		out.append(c)
		var t := b.stander_at(c)
		if t != null and has(card, "castle") > 0 and not b._stands(t) or t != null and has(card, "barge") > 0 and b._gives_way(t, NxBattle.DIRS[dir]):
			last = k
			if has(card, "castle") > 0:
				break
		elif b._open(c):
			last = k
		elif has(card, "through") == 0 and has(card, "vault") == 0:
			break
		var g := b.ground(c)
		if g >= NxBattle.FLOW_N and g <= NxBattle.FLOW_W and has(card, "through") == 0 and has(card, "vault") == 0 and has(card, "ride") == 0 and b._flows(u):
			break
	return out.slice(0, last)


static func move(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> void:
	if not card.get("goes", true):              # it has gone beside another own Copy
		return
	var d := NxBattle.DIRS[dir]
	var start := u.pos
	var behind := b.unit_at(start - d) if has(card, "tow") > 0 and b.inside(start - d) else null
	if has(card, "castle") > 0:                 # who stands in its way goes to where it began
		for k in range(1, int(card.reach) + 1):
			var c := start + d * k
			if not b.inside(c) or b.ground(c) == NxBattle.BLOCK:
				break
			var t := b.stander_at(c)
			if t != null:
				if not b._stands(t):
					b._struck.append([t, c])
					b._exchange(u, t)
					_leave(b, card, dir, start)
					return
				break
	if has(card, "through") > 0 or has(card, "vault") > 0:
		var way := path(b, u, card, dir)
		if not way.is_empty():
			b._enter(u, way[-1], "dash")
	else:
		for k in int(card.reach):
			var c := u.pos + d
			if not b.inside(c) or b.ground(c) == NxBattle.BLOCK:
				break
			var t := b.stander_at(c)
			if t != null and has(card, "barge") > 0:
				b._struck.append([t, c])
				b._carried.erase(t.index)
				b._push(t, d, 1)
			if b.stander_at(c) != null or not u.alive:
				break
			b._enter(u, c, "dash")
			if not u.alive:
				return
			if u.pos != c:                      # a Flow has carried it
				if has(card, "ride") == 0:
					break
				b._carried.erase(u.index)
	if not u.alive:
		return
	if u.pos == start:
		b._log("fail", u, "%s: no room ahead" % card.name)
		return
	if behind != null and not b._stands(behind):
		for k in NxBattle._squares_from(u.pos, start):
			if not behind.alive or not b._open(behind.pos + d):
				break
			behind.shoved = true
			b._enter(behind, behind.pos + d, "push")
	if has(card, "ram") > 0:
		var t := b.unit_at(u.pos + d) if b.inside(u.pos + d) else null
		if t != null:
			b._struck.append([t, t.pos])
			b._push(t, d, has(card, "ram"))
		else:
			b._move_block(u.pos + d, d)
	_leave(b, card, dir, start)


## What a Move leaves where it began.
static func _leave(b: NxBattle, card: Dictionary, dir: int, start: Vector2i) -> void:
	var d := NxBattle.DIRS[dir]
	if has(card, "shed") > 0 and b._bare(start):
		_lay(b, card, start, NxBattle.BLOCK)
	for k in has(card, "flow"):
		if b.inside(start + d * k) and b._layable(start + d * k):
			_lay(b, card, start + d * k, NxBattle.FLOW_N + dir)


static func _lay(b: NxBattle, card: Dictionary, c: Vector2i, kind: int) -> void:
	b.terrain[b._at(c)] = kind
	b._log("terrain", null, "%s: %s" % [card.name, NxBattle.TERRAIN_NAMES[kind]], 0, c, c)


# ---------------------------------------------------------------- it has struck

## What follows once the damage is dealt and the pushes are done. `cells`: the squares of an attack that leaves Flows; `stoked`: what made
## this attack larger and is used up by it.
static func struck(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, cells: Array[Vector2i], stoked: int) -> void:
	var acts: bool = card.kind == &"surge"
	if card.basic == &"strike":
		u.stoked -= stoked
	var d := NxBattle.DIRS[dir]
	var hit := b._struck.filter(func(x: Array) -> bool: return not x[0].statue)
	var first := hit.filter(func(x: Array) -> bool: return x[0].alive and not b._stands(x[0]))
	if u.alive and not first.is_empty():
		var t: NxUnit = first[0][0]
		if has(card, "trade") > 0:
			b._exchange(u, t)
		elif has(card, "behind") > 0 and b._open(u.pos - d) and NxBattle._squares_from(t.pos, u.pos) == 1:
			t.shoved = true
			b._enter(t, u.pos - d, "teleport")
		elif has(card, "throw") > 0 and b._open(u.pos - d):
			t.shoved = true
			b._enter(t, u.pos - d, "teleport")
			if t.alive and b.skill_push(u, card) > 1:
				b._push(t, -d, b.skill_push(u, card) - 1)
	if u.alive and has(card, "follow") > 0 and b._from == u.pos:
		_follow(b, u, hit, d, acts)
	if u.alive and has(card, "back") > 0 and not first.is_empty():
		_back(b, u, first[0][0], d, has(card, "back"))
	if card.kind != &"move":
		_flow(b, u, card, dir, hit, cells)
	if has(card, "nail") > 0:
		for x: Array in hit:
			if x[0].side != u.side:
				b._fix(x[0], x[1])
	if not u.alive:
		return
	if acts:
		if has(card, "gain") > 0:
			u.boost += has(card, "gain")
		u.free_steps += has(card, "stepafter")
		return
	_give(b, u, card)
	if has(card, "gain") > 0:
		u.boost += has(card, "gain")
	if has(card, "root") > 0:
		b._root(u)
	u.free_steps += has(card, "step") + has(card, "stepafter")
	_wall(b, card, has(card, "wall"))
	_send(b, u, card, dir)
	if has(card, "gather") > 0:
		_gather(b, u, d)


## Goes after who stood straight ahead, as far as that one went; onto the square of who fell.
static func _follow(b: NxBattle, u: NxUnit, hit: Array, d: Vector2i, acts: bool) -> void:
	var n := 1 if acts and hit.is_empty() else 0
	var near := 99
	for x: Array in hit:
		var off: Vector2i = x[1] - u.pos
		var far := absi(off.x) + absi(off.y)
		if off == d * far and far < near:
			near = far
			n = NxBattle._squares_from(x[0].pos, x[1]) if x[0].alive else 1
	for k in n:
		var c := u.pos + d
		if not u.alive or not b._open(c):
			return
		b._enter(u, c, "dash")
		if u.pos != c:
			return


## Goes back and takes along who stands ahead.
static func _back(b: NxBattle, u: NxUnit, t: NxUnit, d: Vector2i, n: int) -> void:
	for k in n:
		var left := u.pos
		if not t.alive or t.pos != left + d or not b._open(left - d):
			return
		b._enter(u, left - d, "dash")
		if not u.alive or u.pos != left - d or not b._open(left):
			return
		t.shoved = true
		b._enter(t, left, "push")


static func _flow(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, hit: Array, cells: Array[Vector2i]) -> void:
	var n := has(card, "flow")
	if n == 0:
		return
	if card.kind == &"surge":
		for c in cells:
			for k in n:
				var at := c + NxBattle.DIRS[dir] * k
				if b.inside(at) and b._layable(at):
					_lay(b, card, at, NxBattle.FLOW_N + dir)
		return
	for x: Array in hit:
		var way := dir
		if card.shape in BattleTerms.OUTWARD:
			way = maxi(0, NxBattle.DIRS.find((x[1] - b._from).sign()))
		if int(card.push) < 0:
			way = (way + 2) % 4
		for k in n:
			var at: Vector2i = x[0].pos + NxBattle.DIRS[way] * k
			if b.inside(at) and b._layable(at) and at != u.pos:
				_lay(b, card, at, NxBattle.FLOW_N + way)


## The first own Copy on the line ahead comes up to its Copy.
static func _gather(b: NxBattle, u: NxUnit, d: Vector2i) -> void:
	var c := u.pos + d
	while b.inside(c):
		var t := b.unit_at(c)
		if t != null and t.side == u.side and not b._stands(t):
			while t.alive and b._open(t.pos - d) and t.pos - d != u.pos:
				var to := t.pos - d
				b._enter(t, to, "dash")
				if t.pos != to:
					return
			return
		c += d


# ---------------------------------------------------------------- what it gives

## What an attack does the moment it is announced.
static func announced(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> void:
	_give(b, u, card)
	if has(card, "anchor") > 0:
		b._root(u)
	if has(card, "brace") > 0:
		u.brace = true
	_wall(b, card, has(card, "wall"))
	_send(b, u, card, dir)


static func _give(b: NxBattle, u: NxUnit, card: Dictionary) -> void:
	if has(card, "hp") > 0 and _left(b, u, card.id + "/hp", has(card, "hp_uses")) > 0:
		_spend(b, u, card.id + "/hp")
		for o in _and_beside(b, u, has(card, "hpshare") > 0):
			b._more_hp(o, has(card, "hp"), card.name)
	if has(card, "cover") > 0 and (has(card, "coverfree") > 0 or _left(b, u, card.id + "/cover", has(card, "cover_uses")) > 0):
		if has(card, "coverfree") == 0:
			_spend(b, u, card.id + "/cover")
		cover(b, u)
	if has(card, "thorns") > 0:
		u.bristling = maxi(u.bristling, has(card, "thorns"))
	if has(card, "haste") > 0:
		for o in _and_beside(b, u, has(card, "hasteshare") > 0):
			b._hasten(o, has(card, "haste"))
	u.stoked += has(card, "stoke")


## The next skill that strikes it deals nothing; with Shared Dark that of the own Copies beside it too.
static func cover(b: NxBattle, u: NxUnit) -> void:
	for o in _and_beside(b, u, u.traits.has(&"shareddark")):
		o.ward = true


static func _and_beside(b: NxBattle, u: NxUnit, share: bool) -> Array[NxUnit]:
	var out: Array[NxUnit] = [u]
	if share:
		out.append_array(b._own_beside(u))
	return out


## Blocks beside the square its Copy stood on: the chosen side first, then the one across, then the others.
static func _wall(b: NxBattle, card: Dictionary, n: int) -> void:
	if n == 0 or not card.has("start"):
		return
	var at: Vector2i = card.start
	var sides: Array[Vector2i] = []
	if NxBattle._squares_from(card.side, at) == 1:
		sides.append_array([card.side, at * 2 - card.side])
	for k in NxBattle.BESIDE:
		sides.append(at + NxBattle.DIRS[k])
	for c in sides:
		if n > 0 and b._bare(c):
			_lay(b, card, c, NxBattle.BLOCK)
			n -= 1


## The nearest other own Copy, or every one, goes the way the skill faces.
static func _send(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> void:
	if has(card, "send") == 0:
		return
	var d := NxBattle.DIRS[dir]
	var who: Array[NxUnit] = []
	if has(card, "sendall") > 0:
		who = b.living(u.side).filter(func(o: NxUnit) -> bool: return o != u)
		who.sort_custom(func(x: NxUnit, y: NxUnit) -> bool: return b._along(x.pos, d) > b._along(y.pos, d))
	elif b._nearest_own(u) != null:
		who.append(b._nearest_own(u))
	for o in who:
		for k in has(card, "send"):
			var c := o.pos + d
			if not o.alive or b._stands(o) or not b._open(c):
				break
			b._enter(o, c, "dash")
			if o.pos != c:
				break


# ---------------------------------------------------------------- so many times a battle

## The uses a mark with `n` a battle has left for all Copies of the monster together. `what`: the card and the word.
static func _left(b: NxBattle, u: NxUnit, what: String, n: int) -> int:
	return n if u.copy_of < 0 else n - b.units[u.copy_of].spent.count(StringName(what))


static func _spend(b: NxBattle, u: NxUnit, what: String) -> void:
	if u.copy_of >= 0:
		b.units[u.copy_of].spent.append(StringName(what))


## The same for a passive that works once a battle: true the first time.
static func once(b: NxBattle, u: NxUnit, what: String) -> bool:
	if _left(b, u, what, 1) <= 0:
		return false
	_spend(b, u, what)
	return true
