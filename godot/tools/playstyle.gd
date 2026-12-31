extends SceneTree
## Measures how a monster plays, not only whether it wins, and whether every action keeps the rules. See tools/README.md.
# -- play <seconds> <seed> <rank> [ghosts] [level=steady] [style=a:b]     the AI plays monsters with ways written down, 3 against 3
# -- fuzz <seconds> <seed> [ghosts]     random legal actions of monsters of every species at rank 15, to test the skills
# `F|` names the numbers of a line `I|`: one monster in one battle, sums over its turns. `B|`: one battle. `S|`: a skill and
# its uses. `X|`: a broken rule, with the skill that acted. `Z|` (fuzz): a skill, uses, those that changed nothing.

const FIELDS: Array[String] = ["turns", "steps", "runs", "leaps", "at_once", "announced", "acted", "dmg_once", "dmg_announced", "moved_foe",
	"moved_own", "carried", "terrain", "hindered", "pow_announced", "pow_strike", "pow_fall", "felled", "fell", "hurt_own", "lost_hp",
	"reach", "near_foe", "near_home", "on_ghost", "no_skill"]

var broken := {}
var uses := {}
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var opt := {}
	for x in a.slice(3):
		opt[x.get_slice("=", 0)] = x.get_slice("=", 1) if "=" in x else "1"
	NxBattle.SIZE = 7
	var until := Time.get_ticks_msec() + int(a[1]) * 1000
	if a[0] == "fuzz":
		_fuzz(until, int(a[2]), opt)
	else:
		_play(until, int(a[2]), int(a[3]), opt)
	for k in broken:
		print("X|%s|%d|%s" % [k, broken[k][0], broken[k][1]])
	quit()


func _team(ids: Array[StringName], rank: int) -> Array:
	var made := []
	var units: Array[NxUnit] = []
	for i in 3:
		var g := Growth.random_monster(ids.pop_at(rng.randi_range(0, ids.size() - 1)), rank, rng)
		made.append(g)
		units.append(NxBuild.monster(g))
	return [made, units]


func _play(until: int, seed: int, rank: int, opt: Dictionary) -> void:
	print("F|battle|build|side|won|rounds|" + "|".join(FIELDS))
	var level := ["easy", "normal", "hard", "steady"].find(opt.get("level", "steady"))
	var style: String = opt.get("style", "free:free")
	var n := 0
	while Time.get_ticks_msec() < until:
		rng.seed = hash([seed, n])
		var two := [_team(NxContent.tried_ids(), rank), _team(NxContent.tried_ids(), rank)]
		var b := NxBattle.create(two[0][1], two[1][1], rng.randi())
		b.ghosts = opt.has("ghosts")
		var styles := [NxAi.STYLES.find(style.get_slice(":", n % 2)), NxAi.STYLES.find(style.get_slice(":", 1 - n % 2))]
		while not b.placing.is_empty():
			b.place(NxAi.place(b))
		var sums := {}
		for u in b.units:
			if u.statue:
				var f := PackedFloat32Array()
				f.resize(FIELDS.size())
				sums[u.index] = f
		b.events.clear()
		b.start()
		_read(b, sums, -1)
		var guard := 0
		var taken := 0.0
		var both := 0
		while not b.over and guard < 400:
			guard += 1
			var me := b.serial
			var u := b.active()
			var f: PackedFloat32Array = sums[u.copy_of]
			f[0] += 1
			f[21] += _reach(b, u)
			taken += b.units.filter(func(o: NxUnit) -> bool: return o.alive and b.unit_at(o.pos) == o).size()
			sums[u.copy_of] = f
			var used := false
			for act in (_steady(b, styles[u.side]) if level == 3 else NxAi.plan(b, level, styles[u.side])):
				var skill: StringName = &""
				if act.type == "skill":
					skill = b.active().skills[act.i].id
					uses[skill] = int(uses.get(skill, 0)) + 1
					used = true
				var before := _hp(b)
				NxAi.act(b, act)
				both += _read(b, sums, u.index)
				_check(b, before, skill)
				if b.over or b.serial != me:
					break
			if u.alive:
				_stand(b, u, sums, used)
			if not b.over and b.serial == me:
				var before := _hp(b)
				b.end_turn()
				both += _read(b, sums, -1)
				_check(b, before, &"(turn)")
		for side in 2:
			for i in 3:
				var g: Dictionary = two[side][0][i]
				for u in b.units:
					if u.statue and u.mould == two[side][1][i]:
						print("I|%d|%s:%s|%d|%d|%d|%s" % [n, g.species, g.get("preset", "-"), side, int(b.over and b.winner == side), b.round_no, "|".join(Array(sums[u.index]).map(func(x: float) -> String: return str(snappedf(x, 0.01))))])
		print("B|%d|%d|%d|%d|%.2f|%d|%s" % [n, b.round_no, b.winner if b.over else -1, guard, taken / maxi(1, guard), both, "%d:%d" % styles])
		n += 1
	for k in uses:
		print("S|%s|%d" % [k, uses[k]])


## As thorough as Normal, but without its mistakes on purpose and without the thought of the answers that makes Hard slow.
func _steady(b: NxBattle, style: int) -> Array[Dictionary]:
	NxAi._ways.clear()
	NxAi._biting.clear()
	NxAi._planning = true
	NxAi._count_blows(b)
	var x := NxAi._search(b, {tries = 600, skills = 4, tamer = 0, patience = 300, ends = 0, slip = 0.0, sharp = 1.0}, style)
	NxAi._planning = false
	NxAi._ways.clear()
	NxAi._biting.clear()
	NxAi._spare.clear()
	return x.plan


## The squares a Copy could come to by its steps now.
func _reach(b: NxBattle, u: NxUnit) -> int:
	var left := {u.pos: u.pace + u.ap}
	var open: Array[Vector2i] = [u.pos]
	while not open.is_empty():
		var c: Vector2i = open.pop_front()
		for d in NxBattle.DIRS:
			if left[c] > 0 and not left.has(c + d) and b._open(c + d):
				left[c + d] = left[c] - 1
				open.append(c + d)
	return left.size() - 1


func _stand(b: NxBattle, u: NxUnit, sums: Dictionary, used: bool) -> void:
	var f: PackedFloat32Array = sums[u.copy_of]
	var near := 12
	for o in b.living(1 - u.side):
		near = mini(near, NxBattle._steps_apart(o, u))
	f[22] += near
	f[23] += NxBattle._steps_apart(u, b.units[u.copy_of])
	f[24] += int(b.statue_at(u.pos) != null)
	f[25] += int(not used)
	sums[u.copy_of] = f


## Reads the events since the last time into the sums of who did them. Returns how often one attack took HP and Power on one square.
func _read(b: NxBattle, sums: Dictionary, acting: int) -> int:
	var by := acting
	var waited := false
	var flow := false
	var both := 0
	var struck := {}
	for e in b.events:
		if e.type in ["use", "resolve", "announce"] and e.unit >= 0:
			by = e.unit
			waited = e.type == "resolve"
			struck.clear()
		elif e.type in ["tamer", "round"]:
			by = -1
		var t: NxUnit = b.units[e.unit] if e.unit >= 0 else null
		if by >= 0 and b.units[by].copy_of >= 0:
			var me := b.units[by]
			var f: PackedFloat32Array = sums[me.copy_of]
			var own: bool = t != null and t.side == me.side
			match e.type:
				"use": f[4] += 1
				"announce": f[5] += 1
				"resolve": f[6] += 1
				"move": f[1] += int(t == me)
				"dash": f[2] += int(t == me)
				"teleport": f[3] += int(t == me)
				"terrain": f[12] += 1
				"hold": f[13] += int(not own)
				"push":
					if flow:
						f[11] += 1
					elif t != me:
						f[10 if own else 9] += 1
				"damage":
					if t.statue:
						if not own:
							f[{&"power": 16, &"exposed": 15}.get(e.get("kind", &"skill"), 14)] += e.amount if e.get("kind", &"") != &"edge" else 0
							if waited and struck.has(e.to) and not e.get("kind", &"") in [&"power", &"edge"]:
								both += 1
					elif own:
						f[19] += e.amount if t != me else 0
					else:
						f[8 if waited else 7] += e.amount
						struck[e.to] = true
				"fall":
					if t != null and not t.statue and not own and not "vanishes" in e.text:
						f[17] += 1
			sums[me.copy_of] = f
		if t != null and t.copy_of >= 0 and e.type in ["damage", "fall"] and not "vanishes" in e.text:
			var g: PackedFloat32Array = sums[t.copy_of]
			g[20 if e.type == "damage" else 18] += e.amount if e.type == "damage" else 1
			sums[t.copy_of] = g
		flow = e.type == "flow"
	b.events.clear()
	return both


# ---------------------------------------------------------------- the rules

func _hp(b: NxBattle) -> Array:
	return b.units.map(func(u: NxUnit) -> Array: return [u.hp, u.max_hp, u.alive])


func _fault(what: String, skill: StringName, detail: String) -> void:
	var k := "%s|%s" % [what, skill]
	if not broken.has(k):
		broken[k] = [0, detail]
	broken[k][0] += 1


## What must hold after every action.
func _check(b: NxBattle, before: Array, skill: StringName) -> void:
	var copies := {}
	var statues := {}
	for u in b.units:
		if not u.alive:
			continue
		var on := statues if u.statue else copies
		if on.has(u.pos) or (not b.ghosts and (statues.has(u.pos) or copies.has(u.pos))):
			_fault("two on a square", skill, "%s and another on %s" % [u.name, u.pos])
		on[u.pos] = true
		if not b.inside(u.pos):
			_fault("off the board", skill, u.name)
			continue
		if b.ground(u.pos) == NxBattle.BLOCK:
			_fault("in a Block", skill, u.name)
		if u.statue and b.ghosts and b.ground(u.pos) != NxBattle.PLAIN:
			_fault("ground under a ghost", skill, u.name)
		if u.hp > u.max_hp or u.hp <= 0:
			_fault("HP out of range", skill, "%s %d/%d" % [u.name, u.hp, u.max_hp])
		if u.index < before.size() and before[u.index][2] and u.hp > before[u.index][0] and u.hp - before[u.index][0] > u.max_hp - before[u.index][1]:
			_fault("healed", skill, "%s %d→%d of %d" % [u.name, before[u.index][0], u.hp, u.max_hp])


# ---------------------------------------------------------------- the skills by chance

func _fuzz(until: int, seed: int, opt: Dictionary) -> void:
	var idle := {}
	var n := 0
	while Time.get_ticks_msec() < until:
		rng.seed = hash([seed, n])
		n += 1
		var teams := [_team(NxContent.species_ids(), 15), _team(NxContent.species_ids(), 15)]
		for side in 2:                          # every skill it knows
			for i in 3:
				teams[side][1][i] = NxBuild.monster(teams[side][0][i], true)
		var b := NxBattle.create(teams[0][1], teams[1][1], rng.randi())
		b.ghosts = opt.has("ghosts")
		while not b.placing.is_empty():
			var free := b.place_squares()
			b.place(free[rng.randi_range(0, free.size() - 1)])
		b.start()
		var guard := 0
		while not b.over and guard < 600:
			guard += 1
			b.events.clear()
			var u := b.active()
			var can: Array = range(u.skills.size()).filter(func(i: int) -> bool: return b.can_use(i))
			var before := _hp(b)
			if not can.is_empty() and (b.aiming or rng.randf() < 0.55):
				var i: int = can[rng.randi_range(0, can.size() - 1)]
				var card: Dictionary = u.skills[i]
				var dir := rng.randi_range(0, 3)
				var at := NxBattle.NOWHERE
				var choice := b.picks(u, card, dir)
				if not choice.is_empty():
					at = choice[rng.randi_range(0, choice.size() - 1)]
				var id: StringName = card.id
				var row: Array = idle.get_or_add(id, [0, 0])
				var quick: bool = not b.aiming and not card.kind in [&"surge", &"leap", &"usurp", &"runner"]
				var shown: Array = []
				if quick:
					row[0] += 1
					row[1] += int(NxAi.idle(b, i, dir))
					if b.uses_left(u, card) != 0:
						shown = _sight(b.preview(i, dir, at), b.units.size())
				var known := b.units.size()
				var serial := b.serial
				b.use_skill(i, dir, at)
				if quick and b.serial == serial and not b.over and _sight(b, known) != shown:
					_fault("preview differs", id, str([shown, _sight(b, known)]).left(400))
				if quick:
					for e in b.events:
						if e.type == "damage" and b.units[e.unit].statue and not e.get("kind", &"") in [&"power", &"exposed", &"edge"] and b.serial == serial:
							_fault("Power taken at once", id, e.text)
				_check(b, before, id)
			else:
				var ways: Array = range(4).filter(func(d: int) -> bool: return b.can_step(d))
				if ways.is_empty() or rng.randf() < 0.35:
					b.end_turn()
					_check(b, before, &"(turn)")
				else:
					b.step(ways[rng.randi_range(0, ways.size() - 1)])
					_check(b, before, &"(step)")
	print("N|%d" % n)
	for id in NxContent.species_ids():
		idle.get_or_add(NxContent.species(id).signature, [0, 0])
	for k in idle:
		print("Z|%s|%d|%d" % [k, idle[k][0], idle[k][1]])


## What a player sees of the figures: where they stand and what they have left.
func _sight(b: NxBattle, count: int) -> Array:
	return b.units.slice(0, count).map(func(u: NxUnit) -> Array: return [u.alive, u.pos if u.alive else Vector2i.ZERO, u.hp if u.alive else 0])
