class_name NxMarks
extends RefCounted
## What the marks on a basic skill do (docs/battle/monsters.md): a mark is a set of words, a word → how much (`BattleTerms.MARKS` says them).
## `NxBattle` calls in here as a skill begins (`begin`), as an attack is announced (`announced`) and once a skill has struck (`struck`).
##
## A card of a basic skill has: basic (one of `BASIC`), base (the skill it is made from), way: the direction its shape grows in, marks: the
## words on it. While it is used: ran, source: the own body it goes out from, side: the square chosen, start: where its Copy stood, goes:
## false where it has done something else in place of its usual way, faces: the way it faces now.

## So many marks a card bears at most, a trial.
const MAX_MARKS := 3
const BASIC: Array[StringName] = [&"strike", &"surge", &"push", &"pull", &"move", &"swap", &"place", &"strengthen"]


static func has(card: Dictionary, word: String) -> int:
	return int(card.get("marks", {}).get(word, 0))


# ---------------------------------------------------------------- how a card gets them

## Of each of these lists a card has one at most: ways a Move goes on over who stands there · where who is hit ends, and its own Copy with it ·
## where its own Copy goes at last · where it goes out from · what makes a Surge slow.
const ONE_OF: Array[Array] = [["barge", "castle", "through", "vault"], ["follow", "back", "trade", "throw", "behind"], ["shift", "homeward", "advance", "strafe"],
		["run", "stalk", "rooted", "atcopies", "stoop"], ["heavy", "wait"]]
## Words that may come twice and add up.
const ADD_UP: Array[String] = ["damage", "push", "pull", "reach", "hits", "cost", "uses", "announces", "feed", "bigger"]
## What needs the usual way of a basic skill: a card of another kind (a rush, a line) takes none of it.
const USUAL: Array[String] = ["shape", "first", "follow", "back", "trade", "throw", "behind", "run", "stalk", "rooted", "atcopies", "stoop", "gather",
		"through", "vault", "castle", "tow", "ram", "join", "mirror", "trample", "strafe", "bigger"]
## The kind of each basic skill before a mark makes another of it.
const KIND_OF := {&"strike": &"strike", &"surge": &"surge", &"push": &"strike", &"pull": &"strike", &"move": &"move", &"swap": &"strike", &"place": &"terrain"}


## Changes `card` by `fx`, a word → how much. Words that are no mark: damage, push, pull, reach, cost, uses, hits · heavy: 1 AP, damage and
## Power more · shape: the direction it grows in (`long`, `wide`, `around`), one size · bigger, further: one size in its own direction, or
## in this one · kind: it becomes a skill of that kind · announces: what it does on announcing · price: its own Copy falls for it · more_x: so
## much more of x where it has any · least_x: x at least · along: goes along with who it pushes or pulls.
static func put(card: Dictionary, fx: Dictionary) -> void:
	var marks: Dictionary = card.marks
	for key: String in fx:
		var v: Variant = fx[key]
		match key:
			"damage", "push", "reach", "uses", "hits": card[key] += int(v)
			"cost": card.cost = maxi(0, card.cost + int(v))
			"pull": card.push -= int(v)
			"heavy":
				for stat in ["cost", "damage", "hits"]:
					card[stat] += int(v)
				marks.heavy = 1
			"kind": card.kind = StringName(v)
			"price": card.price = true
			"announces": card.announces = added(card.announces, v)
			"shape":
				card.way = StringName(v)
				card.shape = BattleTerms.grown(card.shape, card.way)
			"bigger", "further":
				if card.way == &"":
					card.way = &"wide" if key == "bigger" else &"long"
				card.shape = BattleTerms.grown(card.shape, card.way)
			"more_push": card.push += int(v) if card.push > 0 else 0
			"more_pull": card.push -= int(v) if card.push < 0 else 0
			"along":
				if card.push != 0 and not ONE_OF[1].any(func(word: String) -> bool: return has(card, word) > 0):
					marks["follow" if card.push > 0 else "back"] = 1
			_:
				if key.begins_with("more_"):
					var word := key.trim_prefix("more_")
					if has(card, word) > 0:
						marks[word] += int(v)
				elif key.begins_with("least_"):
					marks[key.trim_prefix("least_")] = maxi(int(v), has(card, key.trim_prefix("least_")))
				elif key in ONE_OF[0] and ONE_OF[0].any(func(mode: String) -> bool: return mode != key and has(card, mode) > 0):
					if key == "vault" and has(card, "through") > 0:      # over others and Blocks is more than through others
						marks.erase("through")
						marks.vault = int(v)
				else:
					marks[key] = has(card, key) + int(v)


## What a mastery changes on `card`: where a mark has made it a skill of another kind, nothing that needs the usual way of a basic one.
static func master(card: Dictionary, fx: Dictionary) -> void:
	var usual: bool = KIND_OF.get(card.basic, card.kind) == card.kind
	for key: String in fx:
		if usual or not key.trim_prefix("more_").trim_prefix("least_") in USUAL:
			put(card, {key: fx[key]})


## Two sets of words with a number each, added up.
static func added(had: Dictionary, more: Dictionary) -> Dictionary:
	var out := had.duplicate()
	for key: String in more:
		out[key] = int(out.get(key, 0)) + int(more[key])
	return out


## Why `fx` does nothing for `card` or does not go with what it has, or "".
static func why(card: Dictionary, fx: Dictionary) -> String:
	var usual: bool = KIND_OF.get(card.basic, card.kind) == card.kind
	for key: String in fx:
		if has(card, key) > 0 and not key in ADD_UP:
			return "it has that already"
		for list: Array in ONE_OF:
			if key in list and list.any(func(word: String) -> bool: return word != key and has(card, word) > 0):
				return "does not go with what is on the card"
		if key in USUAL and not usual or key == "kind" and (not usual or not card.marks.is_empty() or card.way != &"" or card.push != 0 and fx.kind != "toll"):
			return "does not go with what is on the card"
	var turned: bool = has(card, "trade") > 0 or has(card, "behind") > 0 or has(card, "throw") > 0
	if fx.has("shape"):
		if card.way != &"" and card.way != StringName(fx.shape):
			return "it grows another way already"
		if BattleTerms.grown(card.shape, StringName(fx.shape)) == card.shape:
			return "it is as large as it gets"
		if has(card, "behind") > 0 and fx.shape != "long":
			return "does not go with what is on the card"
	elif fx.has("bigger") and BattleTerms.grown(card.shape, card.way if card.way != &"" else &"wide") == card.shape:
		return "it is as large as it gets"
	if fx.has("behind") and not card.way in [&"", &"long"] or fx.has("push") and (card.push < 0 or turned) or fx.has("pull") and (card.push > 0 or turned) \
			or (fx.has("trade") or fx.has("behind")) and card.push != 0 and card.basic != &"pull" or fx.has("throw") and card.push < 0 or fx.has("follow") and card.push + int(fx.get("push", 0)) <= 0:
		return "does not go with what is on the card"
	if card.kind in [&"dash", &"toll", &"flight"] and (fx.has("push") and card.kind != &"toll" or fx.has("pull")) or card.kind in [&"toll", &"flight"] and fx.has("damage"):
		return "does not go with what is on the card"
	if fx.has("pull") and card.basic == &"pull" and not fx.has("shape") and (card.shape == &"far" or card.shape == &"halo"):
		return "who it pulls stands beside it already"
	if fx.has("reach") and not fx.has("stoop") and has(card, "stoop") > 0 or fx.has("stoop") and int(card.reach) > 0:     # a leap stays as long as it is
		return "does not go with what is on the card"
	if fx.has("reach") and card.basic != &"move" and not (card.kind == &"dash" or fx.has("kind") or fx.has("stoop")):
		return "nothing of it goes further"
	if fx.has("uses") and card.uses == 0 and not fx.has("kind"):
		return "it has no count"
	if int(fx.get("cost", 0)) < 0 and card.cost + int(fx.cost) < 1:
		return "it costs as little as it can"
	if fx.has("crossed") and card.kind != &"line" or fx.has("feed") and not fx.has("feed_uses") and has(card, "feed") == 0 or fx.has("carries") and card.kind != &"flood":
		return "it has nothing for it"
	if fx.has("spare") and card.kind == &"strike" and card.way == &"":
		return "it hits one square"
	return ""


static func fits(card: Dictionary, fx: Dictionary) -> bool:
	return why(card, fx) == ""


# ---------------------------------------------------------------- where it goes out from

## Whether from `at` it reaches an enemy it does something to.
static func reaches(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, at: Vector2i) -> bool:
	for c in b._cells(at, b.widened(u, card), dir):
		for t in b.units_at(c):
			if t.side != u.side and (not t.statue or card.basic == &"surge" or card.basic == &"strike" and b.exposed(t)):
				return true
	return false


## How often a turn it may be used, each time for its AP.
static func times(card: Dictionary) -> int:
	return 1 + has(card, "again")


## The own body a skill goes out from, by its index; -1: its own Copy.
static func source(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> int:
	if card.has("source"):
		return card.source
	if has(card, "rooted") == 0 or card.kind == &"move":
		return -1
	var st := b._statue_of(u)
	return st.index if st != null else -1


## The square its squares are counted from, its runs and the Flows at the end of them behind it; `NOWHERE`: as for any other skill.
static func origin(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> Vector2i:
	if u.via >= 0 and not card.has("settled"):
		return NxBattle.NOWHERE
	if card.has("settled"):
		if has(card, "rush") > 0 and not card.has("rushed") and int(card.get("via", -1)) < 0:
			return _run_end(b, u, card, dir, b._acts_at(u, card), has(card, "rush"))
		return NxBattle.NOWHERE
	var from := source(b, u, card, dir)
	if from >= 0:
		return b.units[from].pos
	if card.has("ran"):
		return NxBattle.NOWHERE
	var at := u.pos
	if _runs(card):
		at = _run_end(b, u, card, dir, at, _run(b, u, card))
	if has(card, "rush") > 0:
		at = _run_end(b, u, card, dir, at, has(card, "rush"))
	return at if at != u.pos else NxBattle.NOWHERE


static func _run(b: NxBattle, u: NxUnit, card: Dictionary) -> int:
	return has(card, "run") + (2 if u.traits.has(&"runfirst") and _left(b, u, _this_round(b, "runfirst"), 1) > 0 else 0)


static func _runs(card: Dictionary) -> bool:
	return has(card, "run") > 0


## Where its Copy comes to stand that strikes from behind: the free square behind the first Copy within 2 ahead, if that is an enemy; `NOWHERE`: it stays.
static func behind(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> Vector2i:
	if has(card, "stalk") == 0 or card.has("ran") or card.has("settled") or u.via >= 0:
		return NxBattle.NOWHERE
	for k in [1, 2]:
		var c: Vector2i = u.pos + NxBattle.DIRS[dir] * k
		if not b.inside(c) or b.ground(c) == NxBattle.BLOCK:
			break
		var t := b.stander_at(c)
		if t != null and t != u:
			return c + NxBattle.DIRS[dir] if t.side != u.side and b._open(c + NxBattle.DIRS[dir]) else NxBattle.NOWHERE
	return NxBattle.NOWHERE


## Where its Copy stands after a run from `from`: a Flow it ends on carries it on.
static func _run_end(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, from: Vector2i, n: int) -> Vector2i:
	var to := run_to(b, u, card, dir, from, n)
	if to == from:
		return to
	var way := b.drift(u, to)
	return way[-1] if not way.is_empty() else to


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
			break
		at = c
		if reaches(b, u, card, dir, at) or b._is_flow(c) and b._flows(u):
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

## As `NxBattle.picks`: a Block beside its Copy · where a Move begins or ends · whom or what a Swap takes in place of who stands ahead.
static func picks(b: NxBattle, u: NxUnit, card: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if places(card):
		out.append(u.pos)
		var st := b._statue_of(u)
		if has(card, "rooted") > 0 and st != null and st.pos != u.pos and b.stander_at(st.pos) == null:
			out.append(st.pos)
		for o in b.living(u.side):
			if o == u:
				continue
			if has(card, "mirror") > 0 and not b._stands(o) and not out.has(o.pos):
				out.append(o.pos)
			for d in NxBattle.DIRS if has(card, "join") > 0 else []:
				if b._open(o.pos + d) and not out.has(o.pos + d):
					out.append(o.pos + d)
		if has(card, "burrow") > 0:             # every Block of the board
			for at in b.terrain.size():
				if b.terrain[at] == NxBattle.BLOCK:
					out.append(Vector2i(at % NxBattle.SIZE, at / NxBattle.SIZE))
		if out.size() < 2:
			out.clear()
		return out
	if has(card, "wall") > 0:
		for k in NxBattle.BESIDE:
			if b._bare(u.pos + NxBattle.DIRS[k]):
				out.append(u.pos + NxBattle.DIRS[k])
	return out


## Whether a square of its choice, where it has one, is the place its Copy goes to.
static func places(card: Dictionary) -> bool:
	return card.kind == &"move" or card.get("basic", &"") == &"swap"


# ---------------------------------------------------------------- what it costs besides AP

## Why `u` cannot bear the price of `card` now, or "". The last HP is no price, and in the next turn of a Copy no more than 1 AP is missing.
static func price_why(b: NxBattle, u: NxUnit, card: Dictionary) -> String:
	if card.get("price", false) and u.copy_of >= 0 and not u.sprout and (b._statue_of(u) == null or b._statue_of(u).hp <= NxBattle.FALL_POWER):
		return "Statue needs more Power"
	if has(card, "payhp") > 0 and u.hp <= has(card, "payhp"):
		return "needs more HP"
	if has(card, "payap") > 0 and u.robbed:
		return "AP gone already"
	return ""


## Pays HP and the AP of the next turn. It is no damage: nothing keeps it off, and nobody has done it.
static func _pay(b: NxBattle, u: NxUnit, card: Dictionary) -> void:
	if has(card, "payhp") > 0:
		u.hp -= has(card, "payhp")
		b._log("price", u, "%s pays %d HP for %s" % [u.name, has(card, "payhp"), card.name], has(card, "payhp"), u.pos, u.pos)
	if has(card, "payap") > 0:
		u.boost -= has(card, "payap")
		u.robbed = true
		b._log("ap", u, "%s pays %d AP of its next turn for %s" % [u.name, has(card, "payap"), card.name])


# ---------------------------------------------------------------- it begins

## A skill begins: its price is paid, what it goes out from is settled, its Copy runs. The card as it goes on from here.
static func begin(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, at: Vector2i) -> Dictionary:
	_pay(b, u, card)
	var out := card.merged({start = u.pos, side = at, source = source(b, u, card, dir)})
	var from := behind(b, u, card, dir)
	if places(card):
		out.goes = true
		if at != NxBattle.NOWHERE and at != u.pos:
			var st := b._statue_of(u)
			var o := b.stander_at(at)
			out.goes = card.kind == &"move" and o == null and st != null and at == st.pos
			if o != null:
				b._exchange(u, o)
			elif b.ground(at) == NxBattle.BLOCK:
				b._burrow(u, card, at)
			else:
				b._enter(u, at, "teleport")
	elif from != NxBattle.NOWHERE:
		b._carried[u.index] = true             # no Flow takes it off the square it strikes from
		b._enter(u, from, "teleport")
		out.faces = (dir + 2) % 4
	elif _runs(card) and out.source < 0 and u.via < 0:
		var to := run_to(b, u, card, dir, u.pos, _run(b, u, card))
		if to != u.pos and u.traits.has(&"runfirst") and NxBattle._squares_from(to, u.pos) > has(card, "run"):
			_spend(b, u, _this_round(b, "runfirst"))
		_go(b, u, to, false)
	out.ran = true
	return out


## An announced attack acts: with `rush` its Copy runs first.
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
		if b._is_flow(c) and has(card, "through") == 0 and has(card, "vault") == 0 and b._flows(u):
			break
	return out.slice(0, last)


static func move(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> void:
	if not card.get("goes", true):              # it has gone elsewhere
		return
	var d := NxBattle.DIRS[dir]
	var start := u.pos
	var behind := b.unit_at(start - d) if has(card, "tow") > 0 and b.inside(start - d) else null
	var went: Array[Vector2i] = []               # the squares it goes over, for Trampling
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
			went = way
			b._enter(u, way[-1], "dash")
	else:
		for k in int(card.reach):
			var c := u.pos + d
			if not b.inside(c) or b.ground(c) == NxBattle.BLOCK:
				break
			var t := b.stander_at(c)
			if t != null and has(card, "barge") > 0:
				b._struck.append([t, c])
				b._push(t, d, 1)
			if b.stander_at(c) != null or not u.alive:
				break
			went.append(c)
			b._enter(u, c, "dash")
			if not u.alive:
				return
			if b._is_flow(c) and b._flows(u):   # it ends where a Flow takes it in
				break
	if not u.alive:
		return
	if u.pos == start:
		b._log("fail", u, "%s: no room ahead" % card.name)
		return
	b._pulling = true
	if behind != null and behind.statue and b._statue_goes(behind):      # an own Statue, 1 square
		b._push(behind, d, 1)
	b._pulling = false
	if behind != null and not b._stands(behind):
		for k in NxBattle._squares_from(u.pos, start):
			if not behind.alive or not b._open(behind.pos + d):
				break
			behind.shoved = true
			b._enter(behind, behind.pos + d, "push")
	if has(card, "trample") > 0:
		_trample(b, u, went, d)
	if has(card, "ram") > 0:
		var t := b.unit_at(u.pos + d) if b.inside(u.pos + d) else null
		if t != null:
			b._struck.append([t, t.pos])
			b._push(t, d, has(card, "ram"))
		else:
			b._move_block(u.pos + d, d)
	_leave(b, card, dir, start)


## Who stands beside the squares it went over is pushed 1 away from them, the own side too.
static func _trample(b: NxBattle, u: NxUnit, went: Array[Vector2i], d: Vector2i) -> void:
	for c in went:
		for side: Vector2i in [Vector2i(d.y, -d.x), Vector2i(-d.y, d.x)]:
			var t := b.stander_at(c + side) if b.inside(c + side) else null
			if t != null and t != u and t.alive:
				b._struck.append([t, t.pos])
				b._push(t, side, 1)


## What a Move leaves where it began.
static func _leave(b: NxBattle, card: Dictionary, dir: int, start: Vector2i) -> void:
	var d := NxBattle.DIRS[dir]
	if has(card, "shed") > 0 and b._bare(start):
		_lay(b, card, start, NxBattle.BLOCK)
	for k in has(card, "flow"):
		if b.inside(start + d * k) and b._layable(start + d * k):
			_lay(b, card, start + d * k, NxBattle.FLOW_N + dir)


## Own Copies go `n` squares the way `d`, the one furthest along first.
static func _along(b: NxBattle, who: Array[NxUnit], d: Vector2i, n: int) -> void:
	who.sort_custom(func(x: NxUnit, y: NxUnit) -> bool: return b._along(x.pos, d) > b._along(y.pos, d))
	for o in who:
		for k in n:
			var c := o.pos + d
			if not o.alive or b._stands(o) or not b._open(c):
				break
			b._enter(o, c, "dash")
			if o.pos != c:
				break


static func _lay(b: NxBattle, card: Dictionary, c: Vector2i, kind: int) -> void:
	b.terrain[b._at(c)] = kind
	b._log("terrain", null, "%s: %s" % [card.name, NxBattle.TERRAIN_NAMES[kind]], 0, c, c)


# ---------------------------------------------------------------- it has struck

## What follows once the damage is dealt and the pushes are done. `cells`: the squares it took, for what it leaves on them; `stoked`: what made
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
	if has(card, "throw") > 0:
		_throw(b, u, card, dir, first)
	if u.alive and has(card, "follow") > 0 and b._from == u.pos:
		_follow(b, u, hit, d, acts)
	elif u.alive and u.traits.has(&"pursuit") and not u.chased and not acts and int(card.push) > 0 and b._from == u.pos and not ONE_OF[1].any(func(word: String) -> bool: return has(card, word) > 0):
		var pushed := hit.filter(func(x: Array) -> bool: return x[0].side != u.side and x[0].pos != x[1] and (x[1] - u.pos).sign() == d)
		if not pushed.is_empty():                  # Pursuit: the first push of a turn at once, it goes after who it pushed
			u.chased = true
			_follow(b, u, pushed, d, false)
	if u.alive and has(card, "back") > 0 and not first.is_empty():
		_back(b, u, first[0][0], d, has(card, "back"))
	if card.kind != &"move":
		_flow(b, u, card, dir, hit, cells)
	_to_them(b, u, card, dir, hit)
	if has(card, "block") > 0:
		for c in cells:
			if b._bare(c):
				_lay(b, card, c, NxBattle.BLOCK)
	if not u.alive:
		return
	if has(card, "advance") > 0:
		_advance(b, u, cells, dir)
	if has(card, "strafe") > 0:
		_strafe(b, u, dir, has(card, "strafe"))
	if has(card, "holdround") > 0:
		for t in b._foes_beside(u):
			b._hold_one(t)
	if has(card, "spreads") > 0:                # Wild Growth: for all its Copies
		for o in b.units:
			if o == u or u.traits.has(&"overgrowth") and u.copy_of >= 0 and (o.index == u.copy_of or o.copy_of == u.copy_of):
				o.grown += 1
	if acts:
		u.boost += has(card, "gain")
		u.free_steps += has(card, "stepafter")
	else:
		_give(b, u, card)
		if has(card, "gain") > 0 and _counted(b, u, card, "gain"):
			u.boost += has(card, "gain")
		if has(card, "root") > 0:
			b._root(u)
		u.free_steps += has(card, "step")
		_wall(b, card, has(card, "wall"))
		_send(b, u, card, dir)
		if has(card, "gather") > 0:
			_gather(b, u, d)
		if has(card, "eddy") > 0:
			b._pulling = true
			for way in NxBattle.DIRS:
				var t := b.stander_at(u.pos + way * 2)
				if t != null and t.side != u.side:
					b._push(t, -way, 1)
			b._pulling = false
		if has(card, "blast") > 0:
			b._burst(u, has(card, "blast"))
		if has(card, "wake") > 0 and b._layable(u.pos):
			_lay(b, card, u.pos, NxBattle.FLOW_N + dir)
		_steer(b, u, card, dir)
	if u.alive and has(card, "shift") > 0:
		var o := b._nearest_own(u)
		if o != null and not b._stands(o):
			b._exchange(u, o)
	if u.alive and has(card, "homeward") > 0 and b._statue_of(u) != null and b._open(b._statue_of(u).pos):
		b._enter(u, b._statue_of(u).pos, "teleport")


## What it does to who it hit, wherever that is now.
static func _to_them(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, hit: Array) -> void:
	for x: Array in hit:
		var t: NxUnit = x[0]
		if has(card, "turn") > 0 and t.alive and b._turns(t):
			b._turn(t, dir)
		if t.side == u.side:
			continue
		if has(card, "nail") > 0:
			b._fix(t, x[1])
		if not t.alive:
			continue
		if has(card, "delay") > 0:
			b._delay(t)
		if has(card, "breakoff") > 0 and not t.pending.is_empty():
			b._log("hold", t, "%s: %s is broken off" % [t.name, t.skills[t.pending.skill].name])
			b.events[-1].kind = &"lapse"
			t.pending = {}
		if has(card, "hold") > 0:
			b._hold_one(t)
		if has(card, "pilfer") > 0:
			b._pilfer(u, t)
		if has(card, "slow") > 0:
			b._hasten(t, -has(card, "slow"))
		if has(card, "becalm") > 0:
			b._give_pace(t, -1)
		if has(card, "carries") > 0:
			b._carry(t)
		if has(card, "pen") > 0:                 # on the side away from its Copy
			var back := t.pos + (b._way_out(u, card, dir, x[1]))
			if b.inside(back) and b._bare(back):
				_lay(b, card, back, NxBattle.BLOCK)
	if has(card, "usurp") > 0 and u.alive and u.pending.is_empty() and not b.extra_turn():
		for x: Array in hit:
			if x[0].alive and x[0].side != u.side and not x[0].pending.is_empty():
				b._take_over(u, x[0], dir)
				return


## Who it hits flies over who stands behind, as far as it is thrown and would be pushed; the furthest first.
static func _throw(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, hit: Array) -> void:
	var order := hit.duplicate()
	order.sort_custom(func(x: Array, y: Array) -> bool: return NxBattle._squares_from(x[1], b._from) > NxBattle._squares_from(y[1], b._from))
	for x: Array in order:
		var way := NxBattle.DIRS.find(b._way_out(u, card, dir, x[1]))
		if way < 0:
			continue
		var to := b._landing(x[0].pos, way, has(card, "throw") + maxi(0, int(card.push)))
		if to != x[0].pos:
			x[0].shoved = true
			b._enter(x[0], to, "teleport")


## Its Copy goes onto the furthest free of the squares it took, of two the one straight ahead.
static func _advance(b: NxBattle, u: NxUnit, cells: Array[Vector2i], dir: int) -> void:
	var d := NxBattle.DIRS[dir]
	var best := u.pos
	for c in cells:
		if b._open(c) and [b._along(c, d), -b._aside(c, u.pos, dir)] > [b._along(best, d), -b._aside(best, u.pos, dir)]:
			best = c
	if best != u.pos:
		b._enter(u, best, "teleport")


## Once it has struck its Copy flies up to `n` the way it faces, over others, onto the furthest free square before a Block or the edge.
static func _strafe(b: NxBattle, u: NxUnit, dir: int, n: int) -> void:
	var d := NxBattle.DIRS[dir]
	var to := u.pos
	for k in range(1, n + 1):
		var c := u.pos + d * k
		if not b.inside(c) or b.ground(c) == NxBattle.BLOCK:
			break
		if b.stander_at(c) != null:
			continue
		to = c
		if b._is_flow(c) and b._flows(u):
			break
	_go(b, u, to, true)


## Every Flow on the line ahead leads the way it faces.
static func _steer(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> void:
	if has(card, "steer") == 0:
		return
	var c := u.pos + NxBattle.DIRS[dir]
	while b.inside(c):
		if b._is_flow(c):
			_lay(b, card, c, NxBattle.FLOW_N + dir)
		c += NxBattle.DIRS[dir]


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
	_wall(b, card, has(card, "wall"))
	_send(b, u, card, dir)


## What it gives its own Copy, other own ones and its Statue: at once, an announced attack as it is announced.
static func _give(b: NxBattle, u: NxUnit, card: Dictionary) -> void:
	var beside := b._own_beside(u)
	if has(card, "hp") > 0 and _counted(b, u, card, "hp"):
		b._more_hp(u, has(card, "hp"), card.name)
	if has(card, "nurse") > 0 and not beside.is_empty() and _counted(b, u, card, "nurse"):
		for o in beside:
			b._more_hp(o, has(card, "nurse"), card.name)
	if has(card, "feed") > 0 and b.living(u.side).size() > 1 and _counted(b, u, card, "feed"):
		for o in b.living(u.side):
			if o != u:
				b._more_hp(o, has(card, "feed"), card.name)
	var st := b._statue_of(u)
	if st != null and has(card, "seed") > 0 and _counted(b, u, card, "seed"):
		st.seeds += has(card, "seed")
	if has(card, "cover") > 0 and (has(card, "coverfree") > 0 or _counted(b, u, card, "cover")):
		cover(b, u)
	if has(card, "veil") > 0 and not beside.is_empty() and _counted(b, u, card, "veil"):
		for o in beside:
			o.ward = true
	if has(card, "thorns") > 0:
		u.bristling = maxi(u.bristling, has(card, "thorns"))
	if has(card, "haste") > 0:
		b._hasten(u, has(card, "haste"))
	u.stoked += has(card, "stoke")
	u.pace_next += has(card, "fleet")
	u.brace = u.brace or has(card, "brace") > 0
	for o in beside:
		if has(card, "thornshare") > 0:
			o.bristling = maxi(o.bristling, has(card, "thornshare"))
		if has(card, "spur") > 0:
			b._hasten(o, has(card, "spur"))
		o.stoked += has(card, "fan")
		if has(card, "rootshare") > 0:
			b._root(o)
	if has(card, "howl") > 0:
		for o in b.living(u.side):
			b._hasten(o, has(card, "howl"))
	if has(card, "lead") > 0 and b._nearest_own(u) != null:
		b._give_pace(b._nearest_own(u), has(card, "lead"))
	if has(card, "leadall") > 0:
		for o in b.living(u.side):
			if o != u:
				b._give_pace(o, has(card, "leadall"))
	if has(card, "heap") > 0 and st != null:
		b._pile(st, card.name)
	if has(card, "moat") > 0:                   # Flows that lead away from it
		for k in 4:
			var c := u.pos + NxBattle.DIRS[k]
			if b.inside(c) and b._layable(c) and b.unit_at(c) == null:
				_lay(b, card, c, NxBattle.FLOW_N + k)


## The next skill that strikes it deals nothing; with Shared Dark that of the own Copies beside it too.
static func cover(b: NxBattle, u: NxUnit) -> void:
	u.ward = true
	if u.traits.has(&"shareddark"):
		for o in b._own_beside(u):
			o.ward = true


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


## The nearest other own Copy goes the way the skill faces.
static func _send(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> void:
	if has(card, "send") > 0 and b._nearest_own(u) != null:
		_along(b, [b._nearest_own(u)], NxBattle.DIRS[dir], has(card, "send"))


# ---------------------------------------------------------------- so many times a battle

## The uses a mark with `n` a battle has left for all Copies of the monster together. `what`: the card and the word.
static func _left(b: NxBattle, u: NxUnit, what: String, n: int) -> int:
	return n if u.copy_of < 0 else n - b.units[u.copy_of].spent.count(StringName(what))


static func _spend(b: NxBattle, u: NxUnit, what: String) -> void:
	if u.copy_of >= 0:
		b.units[u.copy_of].spent.append(StringName(what))


## Whether a word that is counted (`<word>_uses` a battle; 0: as often as it is used) still gives something; that is then used up.
static func _counted(b: NxBattle, u: NxUnit, card: Dictionary, word: String) -> bool:
	var n := has(card, word + "_uses")
	if n == 0:
		return true
	if _left(b, u, "%s/%s" % [card.id, word], n) <= 0:
		return false
	_spend(b, u, "%s/%s" % [card.id, word])
	return true


## For a passive that works once a round: true the first time.
static func once_a_round(b: NxBattle, u: NxUnit, what: String) -> bool:
	if _left(b, u, _this_round(b, what), 1) <= 0:
		return false
	_spend(b, u, _this_round(b, what))
	return true


static func _this_round(b: NxBattle, what: String) -> String:
	return "%s@%d" % [what, b.round_no]
