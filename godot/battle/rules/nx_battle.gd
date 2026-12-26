class_name NxBattle
extends RefCounted
## The rules of the battle (docs/battle/battle.md): the whole state of a battle and every way to change it.
## No view, no input: the screen and the AI call `place`, `step`, `use_skill` and `end_turn` and read `events`.

## The side of the board in squares, odd: 7, or 5 for one monster against one. Whoever starts a battle sets it
## first (`board_size`); all battles alive at one time share it.
static var SIZE := 7


## The board a battle of `team` monsters a side is fought on.
static func board_size(team: int) -> int:
	return 5 if team <= 1 else 7
## A Flow carries north, east, south or west: `FLOW_N + direction`.
enum {PLAIN, BLOCK, FLOW_N, FLOW_E, FLOW_S, FLOW_W}
const TERRAIN_NAMES: Array[String] = ["Plain", "Block", "Flow north", "Flow east", "Flow south", "Flow west"]
## Squares a tamer skill takes around the square it is aimed at.
const TAMER_SHAPES := {
	&"single": [Vector2i.ZERO],
	&"plus": [Vector2i.ZERO, Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)],
	&"square": [Vector2i.ZERO, Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)],
}
## North, east, south, west.
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const DIR_NAMES: Array[String] = ["north", "east", "south", "west"]
## Blocks and Flows on the board of 7 × 7 (the board of 5 × 5: `SMALL_BOARD` of each); it holds nothing else.
const BLOCKS := 6
const FLOWS := 4
const SMALL_BOARD := 2
## The order in which a Statue looks for the square of a Copy beside it: north, west, south, east (`DIRS`).
const BESIDE: Array[int] = [0, 3, 2, 1]
## The Speed First Move of a tamer adds to its Copies.
const FIRST_MOVE := 10
## One step of Speed: what a skill that hastens or slows changes for the next round, at most two of them at once.
const HASTE_MOST := 20
## The most HP a Copy with Brood is called with.
const BROOD_HP := 2
## A swallowed Copy comes back after so many rounds at the latest.
const SWALLOW_ROUNDS := 3
## The most HP the attack of Wood gives a Copy.
const SAP_MOST := 3
## The most squares Jostle pushes, without and with Thick Swarm.
const PACK_MOST: Array[int] = [3, 5]
## How far the second square of Thunder lies from its shape at most.
const FORK_REACH := 2
## No square: a skill that takes none, or one not chosen yet.
const NOWHERE := Vector2i(-1, -1)
## The first round tamer skills may be used in; Opening Hand allows those on own Copies before it.
const TAMER_FROM := 2
## The edge falls: at the start of round `EDGE_FIRST` and of every `EDGE_EVERY`-th round after it the outermost
## ring of the board falls with all that stands on it, until one square is left. `rings`: how many fell.
const EDGE_FIRST := 6
const EDGE_EVERY := 3

var terrain := PackedByteArray()
## Statues and Copies, the fallen too; a unit keeps its index.
var units: Array[NxUnit] = []
var round_no := 0
## Unit indices in the order of this round.
var queue: Array[int] = []
var turn := 0
## Counts the turns begun; tells a Copy's new turn from the one before.
var serial := 0
var over := false
## 0 or 1; 2 is a draw.
var winner := -1
## What happened since the list was last cleared: {type, unit, text, amount, from, to}. A step is a `move`, being
## moved a `push`; `use`, `announce` and `resolve` carry the square of the Copy and the square it faces.
var events: Array[Dictionary] = []
## What the sides still have to set before the battle starts: the Statues, in the order of the Speed of their
## monsters, the lowest first: {side, slot, mould}. `place_squares` names where, `place` sets one; `start` follows
## when it is empty.
var placing: Array[Dictionary] = []
## The tamer of each side: {skills: cards, used: the index of a skill once for every use in this battle, actions:
## how many skills it may use in a battle, spent: how many it has, passives: names of `BattleTerms.TAMER_PASSIVES`,
## quick_used}; no skills, no tamer.
var tamers: Array[Dictionary] = [new_tamer(), new_tamer()]
## The side whose tamer acts in the turn of an enemy (Quick Hand), set for that one use. -1: the side whose turn it is.
var quick := -1
## The active Copy has to say which way its attack faces before it acts (Void Gaze): `use_skill` with that attack.
var aiming := false
var _still := 0
## What a moved Block stands on: square → the terrain under it. A Block on Plain has no entry.
var under := {}
## The look of the board, a region, and of every Block on it. A look changes no rule.
var board_look: StringName = &""
## The look of a Block set in another look on the show board (`put_ground`): index of the square → the look.
## A square without an entry takes the look of the board; in a battle every Block does.
var block_look := {}
## Bolts a tamer has announced: {cells, damage, unit, side, name}; each strikes at the start of the next turn of
## the Copy in whose turn it was called.
var bolts: Array[Dictionary] = []
## Side two is a wild monster: side one may lay the Seal and catch it (docs/battle/tamer.md, Catching).
var wild := false
## The Seal that lies: {cells, unit: the Copy it was laid in the turn of, turns: how often that one's turn has yet to
## begin, until: the last round it can lie, should that Copy fall}; empty while none lies.
var seal := {}
## How often the Seal was laid in this battle.
var seals_laid := 0
## The species caught in this battle.
var caught: Array[StringName] = []
## The Copy that takes another turn at once when its turn ends (Again!). -1: none.
var again := -1
## The turns of the round every living Copy has; a turn after them is an extra turn (Last Call), in
## which nothing can be announced: its attack would act before anyone could answer it.
var base_turns := 0
## The side of the tamer whose skill acts now; -1: none.
var _tamer_acting := -1
var tamer_from := TAMER_FROM
var edge_falls := true
## The show board: nothing ends the battle, and a round without a Copy waits for one (`put_copy`).
var endless := false
var rings := 0
## An announced attack is acting: only then a Statue takes a hit.
var _announced := false
## What a Flow has carried in the action that is running: a Flow carries each once per action.
var _carried := {}
## The Copy whose skill is acting, the skill (its id) and the square it goes out from.
var _by: NxUnit = null
var _by_card: StringName = &""
var _from := Vector2i.ZERO
## Whom the skill that acts has struck: [unit, the square it stood on] each.
var _struck: Array = []
## The Blocks the attack that acts has broken (`shatter`), whether nothing lessens its damage (`pure`), and whether it
## has hit a Statue (`triumph`).
var _broken := 0
var _pure := false
var _hit_statue := false
## A pull is moving Copies: it moves no row.
var _pulling := false
## The hits the attack that acts now deals to a Statue.
var _hits := 1
var _rng := RandomNumberGenerator.new()


static func new_tamer(skills: Array = []) -> Dictionary:
	return {skills = skills, used = [], actions = 99, spent = 0, passives = [], quick_used = false}


## A battle of two teams: every monster is the mould of a Statue, which the sides set before round 1 (`placing`).
## The board is drawn from `seed`: Blocks and Flows, each on a square drawn for it alone, anywhere; the board
## has no sides.
static func create(team_a: Array[NxUnit], team_b: Array[NxUnit], seed: int) -> NxBattle:
	var b := NxBattle.new()
	b._rng.seed = seed + 31
	b.terrain.resize(SIZE * SIZE)
	var blocks := SMALL_BOARD if SIZE < 7 else BLOCKS
	for k in blocks + (SMALL_BOARD if SIZE < 7 else FLOWS):
		var free: Array[int] = []
		for at in b.terrain.size():
			if b.terrain[at] == PLAIN:
				free.append(at)
		b.terrain[free[b._rng.randi_range(0, free.size() - 1)]] = BLOCK if k < blocks else FLOW_N + b._rng.randi_range(0, 3)
	var teams: Array = [team_a, team_b]
	for side in 2:
		for i in teams[side].size():
			_mould(teams[side][i], side)
			b.placing.append({side = side, slot = i, mould = teams[side][i]})
	b.placing.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:      # who sets later has seen more. A tie: side
		if x.mould.speed != y.mould.speed:                                   # two first, then the later slot
			return x.mould.speed < y.mould.speed
		if x.side != y.side:
			return x.side > y.side
		return x.slot > y.slot)
	return b


## Makes a monster the mould of the Copies of its side.
static func _mould(m: NxUnit, side: int) -> void:
	m.side = side


func _raise_statue(side: int, slot: int, m: NxUnit, at: Vector2i) -> NxUnit:
	var st := NxUnit.new()
	st.index = units.size()
	st.side = side
	st.slot = slot
	st.statue = true
	st.species = m.species
	st.look = m.look
	st.rank = m.rank
	st.name = "Statue of %s" % m.name
	st.max_hp = maxi(1, m.statue_hits)
	st.hp = st.max_hp
	st.copies = maxi(1, m.copies)
	st.copy_rounds = maxi(1, m.copy_rounds)
	st.mould = m
	st.pos = at
	terrain[_at(at)] = PLAIN
	units.append(st)
	return st


## Where the first Statue of `placing` may be set: every free Plain square, the edge too.
func place_squares() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if placing.is_empty():
		return out
	for y in SIZE:
		for x in SIZE:
			if ground(Vector2i(x, y)) == PLAIN and unit_at(Vector2i(x, y)) == null:
				out.append(Vector2i(x, y))
	return out


## Sets the first Statue of `placing` on `c`; after the last one every Statue calls the Copies it starts with.
func place(c: Vector2i) -> bool:
	if not c in place_squares():
		return false
	var p: Dictionary = placing.pop_front()
	_raise_statue(p.side, p.slot, p.mould, c)
	_log("summon", units[-1], "%s stands" % units[-1].name, 0, c, c)
	if placing.is_empty():
		var sts := units.duplicate()
		for k in 4:
			for st: NxUnit in sts:
				if k < clampi(st.mould.copies_start, 0, st.copies):
					_call_copy(st)
	return true


## The living Copies of a Statue.
func copies_of(st: NxUnit) -> int:
	var n := 0
	for u in units:
		if (u.alive or u.inside >= 0) and u.copy_of == st.index:      # a swallowed one still counts
			n += 1
	return n


## The HP of a Copy of a monster: its HP, and what a mastery of its Statue adds.
static func copy_hp(m: NxUnit) -> int:
	var hp := maxi(1, m.max_hp) + m.copy_hp_more
	return mini(hp, BROOD_HP) if m.traits.has(&"brood") else hp


## A Statue calls a Copy of its monster onto the first free square beside it, north, west, south, east. False
## while none of the four is free: then no Copy comes. Far Call: onto the free square within 2 steps that lies
## nearest to an enemy Statue. Brood: onto the square where one of its Copies fell, if it is free. `now`: the Copy takes a turn at the end of the round that is running (Last Call).
func _call_copy(st: NxUnit, now := false) -> bool:
	var best := Vector2i(-1, -1)
	var where: Array[Vector2i] = []
	for dir in BESIDE:
		where.append(DIRS[dir])
	var far: bool = st.mould.traits.has(&"farcall")
	if far:
		where.append_array([Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)])
		for dir in BESIDE:
			where.append(DIRS[dir] * 2)
	var least := 999
	for o in where:
		var c := st.pos + o
		if not inside(c) or ground(c) == BLOCK or unit_at(c) != null:
			continue
		var d := 0                              # without Far Call the first free square is taken
		if far:
			d = 99
			for foe in statues_of(1 - st.side):
				d = mini(d, absi(foe.pos.x - c.x) + absi(foe.pos.y - c.y))
		if d < least:
			least = d
			best = c
		if not far:
			break
	if st.mould.traits.has(&"brood"):
		while not st.graves.is_empty():
			var grave: Vector2i = st.graves.pop_front()
			if inside(grave) and ground(grave) != BLOCK and unit_at(grave) == null:
				best = grave
				break
	if best.x < 0:
		return false
	st.called += 1
	var u := st.mould.clone()
	u.index = units.size()
	u.side = st.side
	u.slot = st.slot * 10 + st.called
	u.copy_of = st.index
	u.name = "%s %d" % [st.mould.name, st.called]
	u.pos = best
	u.max_hp = copy_hp(st.mould)
	u.hp = u.max_hp
	u.ap = 0
	u.pace = u.movement
	u.fresh = u.traits.has(&"freshcall")
	u.born = maxi(1, round_no)
	units.append(u)
	_log("summon", u, "%s calls %s" % [st.name, u.name], 0, best, best)
	if now:
		queue.append(u.index)
	return true


func clone() -> NxBattle:
	var b := NxBattle.new()
	b.terrain = terrain.duplicate()
	b.under = under.duplicate()
	b.aiming = aiming
	b._still = _still
	b.board_look = board_look
	b.block_look = block_look.duplicate()
	for u in units:
		b.units.append(u.clone())
	b.round_no = round_no
	b.queue = queue.duplicate()
	b.turn = turn
	b.serial = serial
	b.tamers = []
	for t in tamers:
		var copy := t.duplicate()
		copy.used = t.used.duplicate()
		b.tamers.append(copy)
	b.quick = quick
	b.edge_falls = edge_falls
	b.tamer_from = tamer_from
	b.endless = endless
	b.placing = placing.duplicate()
	b.rings = rings
	b.bolts = bolts.duplicate()
	b.again = again
	b.wild = wild
	b.seal = seal
	b.seals_laid = seals_laid
	b.caught = caught.duplicate()
	b.base_turns = base_turns
	b.over = over
	b.winner = winner
	return b


## Round 1 begins; every Statue that misses a Copy is told when the next one comes.
func start() -> void:
	for st in units:
		if st.statue:
			st.next_copy = 1 + st.copy_rounds if copies_of(st) < st.copies else 0
			if copies_of(st) < mini(st.mould.copies_start, st.copies):      # one it starts with found no square
				st.next_copy = 1
	_next_round()


## The Copy whose turn it is; null before the battle starts.
func active() -> NxUnit:
	return units[queue[turn]] if turn < queue.size() else null


## On the board as it still stands: the rings that fell are gone.
func inside(c: Vector2i) -> bool:
	return c.x >= rings and c.y >= rings and c.x < SIZE - rings and c.y < SIZE - rings


## On the outermost ring that still stands.
func on_edge(c: Vector2i) -> bool:
	return inside(c) and (c.x == rings or c.y == rings or c.x == SIZE - 1 - rings or c.y == SIZE - 1 - rings)


## The round at whose start the edge falls next; 0 when it does not fall (any more).
func edge_round() -> int:
	if not edge_falls or SIZE - 2 * rings <= 1:
		return 0
	if round_no < EDGE_FIRST:
		return EDGE_FIRST
	return round_no + EDGE_EVERY - (round_no - EDGE_FIRST) % EDGE_EVERY


## The outermost ring falls: what stands on it falls with it, whatever guards it.
func _fall_edge() -> void:
	var gone: Array[NxUnit] = []
	for u in units:
		if u.alive and on_edge(u.pos):
			gone.append(u)
	for y in SIZE:
		for x in SIZE:
			if on_edge(Vector2i(x, y)):
				terrain[_at(Vector2i(x, y))] = PLAIN
				under.erase(Vector2i(x, y))
				block_look.erase(_at(Vector2i(x, y)))
	rings += 1
	_log("round", null, "The edge of the board falls")
	for u in gone:
		_damage(u, u.hp, "the edge fell", &"edge")


func _at(c: Vector2i) -> int:
	return c.y * SIZE + c.x


## The look the Block on `c` takes.
func look(c: Vector2i) -> StringName:
	return block_look.get(_at(c), board_look)


func ground(c: Vector2i) -> int:
	return terrain[_at(c)]


func unit_at(c: Vector2i) -> NxUnit:
	for u in units:
		if u.alive and u.pos == c:
			return u
	return null


## The living Copies of a side.
func living(side: int) -> Array[NxUnit]:
	var out: Array[NxUnit] = []
	for u in units:
		if u.alive and u.side == side and not u.statue:
			out.append(u)
	return out


## The standing Statues of a side.
func statues_of(side: int) -> Array[NxUnit]:
	var out: Array[NxUnit] = []
	for u in units:
		if u.alive and u.side == side and u.statue:
			out.append(u)
	return out


# ---------------------------------------------------------------- the round

## The Speed a Copy acts by in this round: its own, what First Move of its tamer adds and what hastened or slowed it.
func speed_of(u: NxUnit) -> int:
	return maxi(1, u.speed + u.haste + (FIRST_MOVE if tamers[u.side].passives.has(&"first") else 0))


## Hastens a Copy for the next round, or slows it (below 0).
func _hasten(u: NxUnit, by: int) -> void:
	u.haste_next = clampi(u.haste_next + by, -HASTE_MOST, HASTE_MOST)
	_log("ap" if by > 0 else "hold", u, "%s: %+d Speed in the next round" % [u.name, by])


func _next_round() -> void:
	round_no += 1
	if not seal.is_empty() and round_no > int(seal.until):      # the Copy it was laid with has fallen
		_fade_seal()
	if edge_falls and round_no >= EDGE_FIRST and (round_no - EDGE_FIRST) % EDGE_EVERY == 0 and SIZE - 2 * rings > 1:
		_fall_edge()
		if _check_over():
			return
	for u in units.duplicate():
		u.haste = u.haste_next
		u.haste_next = 0
		if u.inside >= 0 and round_no >= u.out_at:
			_set_free(u)
	for st in units.duplicate():              # a Statue that misses Copies calls them when its rounds are over
		if st.alive and st.statue and st.next_copy > 0 and round_no >= st.next_copy:
			while copies_of(st) < st.copies and _call_copy(st):      # every Copy it misses comes; one without a square stays due
				pass
			if copies_of(st) >= st.copies:
				st.next_copy = 0
	# A tie in Speed goes to side one, in every round.
	var order: Array[NxUnit] = []
	for u in units:
		if u.alive and not u.statue:
			order.append(u)
	order.sort_custom(func(a: NxUnit, b: NxUnit) -> bool:
		if speed_of(a) != speed_of(b):
			return speed_of(a) > speed_of(b)
		if a.side != b.side:
			return a.side == 0
		return a.slot < b.slot)
	queue.clear()
	for u in order:
		queue.append(u.index)
	base_turns = queue.size()
	turn = 0
	_log("round", null, "Round %d" % round_no)
	if edge_round() == round_no + 1:
		_log("round", null, "The edge of the board falls at the start of the next round")
	if queue.is_empty() and endless:
		return
	if queue.is_empty():                      # no Copy stands: the round passes
		_next_round()
		return
	_begin_turn()


## The start of a turn: a Flow carries, the announced attack acts, then the AP are there.
func _begin_turn() -> void:
	var u := active()
	serial += 1
	u.used.clear()
	u.stepped = false
	u.walked = 0
	u.stride = false
	u.held = [0, 2, 3, 0][u.held]             # held for this turn; after it one turn in which nothing can hold it
	u.free_steps = 0
	u.chase = -1
	u.gripped = -1
	u.rooted = false
	u.chases = 0
	u.fast = false
	u.via = -1
	u.flown = false
	u.robbed = false
	u.brace = false
	if u.shoved and u.traits.has(&"stubborn"):          # Stubborn: moved since its last turn began
		u.boost += 1
	u.shoved = false
	u.guard = 0
	_carried.clear()
	_still = u.still
	u.still = 0
	u.delayed = false
	if _still == 2 and not u.pending.is_empty() and u.skills[u.pending.skill].also != &"firm":
		_log("hold", u, "%s: %s lapses (Stillness)" % [u.name, u.skills[u.pending.skill].name])
		events[-1].kind = &"lapse"
		u.pending = {}
	if int(u.pending.get("wait", 0)) > 0:
		u.pending.wait -= 1
		u.delayed = true
		_log("hold", u, "%s: %s waits a turn longer" % [u.name, u.skills[u.pending.skill].name])
	_carry(u)                                 # before its attack acts: a Flow under it moves the attack too
	if _check_over():
		return
	if not u.alive:                           # carried into an attack of Metal
		_advance()
		return
	if not u.pending.is_empty() and not u.delayed and u.skills[u.pending.skill].also == &"late":
		aiming = true                           # its side says which way it faces; the turn goes on from there
		return
	_go_on()


## The turn after its first moment: the announced attack acts, then the AP are there.
func _go_on() -> void:
	var u := active()
	var still := _still
	if not u.pending.is_empty() and not u.delayed:
		var p := u.pending
		var card := pending_card(u)
		card.acts = true
		u.pending = {}
		_log("resolve", u, "%s: %s acts" % [u.name, card.name], 0, u.pos, u.pos + DIRS[p.dir])
		_announced = true
		_apply(u, card, p.dir)
		_announced = false
		if _check_over():
			return
	for bolt in bolts.filter(func(x: Dictionary) -> bool: return x.unit == u.index):
		bolts.erase(bolt)
		_announced = true
		_strike_bolt(bolt)
		_announced = false
		if _check_over():
			return
	if not seal.is_empty() and int(seal.unit) == u.index:       # after its attack, which the Seal still counts for
		seal = seal.merged({turns = int(seal.turns) - 1}, true)
		if int(seal.turns) <= 0:
			_fade_seal()
	if not u.alive:
		_advance()
		return
	if u.pending.is_empty() and u.skills.any(func(c: Dictionary) -> bool: return c.has("taken")):      # what it took over has acted
		u.skills = u.skills.filter(func(c: Dictionary) -> bool: return not c.has("taken"))
	if still > 0:
		u.ap = 0
		_log("hold", u, "%s sits out this turn (Stillness)" % u.name)
		_advance()
		return
	u.ap = u.max_ap
	if u.boost != 0:
		u.ap = maxi(0, u.ap + u.boost)
		_log("ap", u, "%s: %+d AP (%s)" % [u.name, u.boost, "gathered" if u.boost > 0 else "stolen"])
		u.boost = 0
	if u.fresh:
		u.fresh = false
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Fresh Call)" % u.name)
	if round_no == 1 and u.traits.has(&"eager"):
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Eager)" % u.name)
	if round_no == 1 and tamers[u.side].passives.has(&"head"):
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Head Start)" % u.name)


func _advance() -> void:
	if over:
		return
	var done := active()
	if done != null and (done.pending.is_empty() or not done.skills[done.pending.skill].get("own", false)):
		done.idle += 1
	if done != null and done.alive and done.traits.has(&"planted") and done.walked <= 1:      # Rooted Weight
		done.boost += 1
	if done != null and done.alive and done.traits.has(&"monolith") and done.walked <= 1:
		done.brace = true
	if done != null and done.alive and done.traits.has(&"reserve") and done.ap > 0:
		done.boost += 1
	if done != null and done.alive and done.burning > 0:      # Burn Out
		done.burning -= 1
		if done.burning == 0:
			_damage(done, done.hp, "Burn Out", &"edge")
	if turn < queue.size() and again == queue[turn] and units[again].alive:
		again = -1                              # Again!: the same Copy takes another turn at once
		_log("round", null, "%s acts again" % units[queue[turn]].name)
		_begin_turn()
		return
	again = -1
	turn += 1
	while turn < queue.size() and not units[queue[turn]].alive:
		turn += 1
	if turn >= queue.size():
		_next_round()
	else:
		_begin_turn()


func end_turn() -> void:
	if over:
		return
	if aiming:                                # it faces the way it was announced
		_face(int(active().pending.dir))
	elif not active().pending.is_empty() and not active().delayed:       # it has announced and leaves its step (Ebb)
		_announce_end(active())
	else:
		_advance()


# ---------------------------------------------------------------- actions

## What a step of the active Copy costs in AP. A step is paid with 1 Movement while the Copy has any left, then with
## 1 AP. The second square of a Long Stride, the step of Fly-by and one after who it has pushed (Pursuit) are free.
## A step away from beside an enemy with Suction costs 1 more.
func step_cost(dir := -1) -> int:
	return _step_price(dir) - step_movement(dir)


## The Movement the next step takes: as much of its price as there is left.
func step_movement(dir := -1) -> int:
	var u := active()
	return mini(_step_price(dir), maxi(0, u.pace))


func _step_price(dir: int) -> int:
	var u := active()
	if u.free_steps > 0 or u.stride or (dir >= 0 and dir == u.chase):
		return 0
	if dir >= 0 and u.traits.has(&"ghoststep") and step_square(dir) != u.pos + DIRS[dir]:
		return 0
	for o in units:
		if o.alive and not o.statue and o.side != u.side and o.traits.has(&"suction"):
			var off := (o.pos - u.pos).abs()
			if off.x + off.y == 1 or (o.traits.has(&"widesuction") and maxi(off.x, off.y) == 1):
				return 2
	return 1


## The square a step of the active Copy leads to: the next one, or with Bodiless the one behind who stands there.
func step_square(dir: int) -> Vector2i:
	var u := active()
	var c := u.pos + DIRS[dir]
	return c + DIRS[dir] if u.traits.has(&"bodiless") and inside(c) and unit_at(c) != null else c


func can_step(dir: int) -> bool:
	var u := active()
	var c := step_square(dir)
	if aiming or (not u.pending.is_empty() and not u.delayed and u.free_steps <= 0):      # it has announced and has had its step (Ebb)
		return false
	return not over and u.held != 2 and u.ap >= step_cost(dir) and inside(c) and ground(c) != BLOCK and unit_at(c) == null


func step(dir: int) -> bool:
	if not can_step(dir):
		return false
	var u := active()
	var chased := dir == u.chase
	var paid := not u.stride and not chased and u.free_steps <= 0
	var paying := [step_cost(dir), step_movement(dir)]
	u.ap -= paying[0]
	u.pace -= paying[1]
	if chased:
		u.chases -= 1
		if u.chases <= 0:
			u.chase = -1
	elif not u.stride and u.free_steps > 0:
		u.free_steps -= 1
	u.stride = paid and (u.traits.has(&"stride") or u.traits.has(&"aloft"))       # Long Stride, Aloft: one payment, two squares
	u.stepped = true
	u.walked += 1
	_carried.clear()
	var left := u.pos
	var to := step_square(dir)
	_enter(u, to, "move")
	if u.gripped >= 0:                        # Drag: who it has taken hold of comes along, step by step
		var o := units[u.gripped]
		u.gripped = -1
		if u.alive and u.pos != left and o.alive and not _stands(o) and absi(o.pos.x - left.x) + absi(o.pos.y - left.y) == 1 and unit_at(left) == null and ground(left) != BLOCK:
			o.shoved = true
			_enter(o, left, "push")
			u.gripped = o.index
			if u.traits.has(&"deadweight") and o.side != u.side:
				_hold_one(o)
	if not u.pending.is_empty() and not u.delayed:              # the step after an announcement ends the turn
		_announce_end(u)
		return true
	_after_action()
	return true


## The turn ends with an announcement: the Statues it holds answer.
func _announce_end(u: NxUnit) -> void:
	u.free_steps = 0
	if again == u.index:
		again = -1
	_threat(u)
	if not _check_over():
		_advance()


## The AP skill `i` of `u` costs now: Bite nothing the second time in a turn.
func cost_of(u: NxUnit, i: int) -> int:
	if aiming and u == active():
		return 0
	var cost := int(u.skills[i].cost)
	if u.skills[i].also == &"twice" and u.used.count(i) == 1:
		return 0
	return maxi(1, cost - 1) if u.skills[i].also == &"early" and turn == 0 else cost


func can_use(i: int) -> bool:
	var u := active()
	if aiming:
		return i == int(u.pending.skill)
	if u.delayed and not u.pending.is_empty() and i >= 0 and i < u.skills.size() and u.skills[i].kind in [&"surge", &"leap", &"usurp"]:
		return false                            # one attack waits already
	if over or i < 0 or i >= u.skills.size() or (not u.pending.is_empty() and not u.delayed) or u.ap < cost_of(u, i):
		return false
	var card: Dictionary = u.skills[i]
	var twice: bool = u.traits.has(&"relentless") or card.also == &"twice" or (u.traits.has(&"flicker") and card.get("first", false)) \
			or (u.traits.has(&"highflight") and card.get("special", false))
	if u.used.count(i) >= (2 if twice else 1) or uses_left(u, card) == 0:
		return false
	match card.kind:
		&"runner": return not picks(u, card, 0).is_empty()
		&"join": return not picks(u, card, 0).is_empty()
		&"split": return not u.sprout and _split_square(u).x >= 0
		&"nourish": return living(u.side).size() > 1
		&"stand": return not u.fast
		&"castle":
			var st := _statue_of(u)
			return st != null and (card.also == &"anywhere" or _steps_apart(u, st) <= int(card.reach))
	if u.skills[i].kind in [&"surge", &"leap", &"usurp"] and extra_turn():
		return false
	return true


## The uses a skill with so many a battle has left for all Copies of its monster; -1: as often as it wants.
func uses_left(u: NxUnit, card: Dictionary) -> int:
	if int(card.get("uses", 0)) <= 0 or u.copy_of < 0:
		return -1
	return maxi(0, int(card.uses) - units[u.copy_of].spent.count(card.id))


## The standing Statue of a Copy, or null.
func _statue_of(u: NxUnit) -> NxUnit:
	return units[u.copy_of] if u.copy_of >= 0 and units[u.copy_of].alive else null


## Nothing moves it now: a guarded Copy by the upgrade of Guard, one that stands fast, a Statue.
func _stands(t: NxUnit) -> bool:
	return t.guard == 2 or t.fast or t.statue


## The squares of which a skill of `u` that faces `dir` takes one, as its side chooses; empty: it has no such choice. The
## first is taken when nobody chooses.
func picks(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	match card.kind:
		&"runner":
			var st := _statue_of(u)
			if st != null:
				out.append(st.pos)
			for o in living(u.side):
				if o != u:
					out.append(o.pos)
		&"join":
			for o in units:
				if o.alive and o != u and o.side == u.side and (not o.statue or o.index == u.copy_of):
					for d in DIRS:
						var c := o.pos + d
						if inside(c) and ground(c) != BLOCK and unit_at(c) == null and not out.has(c):
							out.append(c)
		&"surge":
			match card.also:
				&"gap":
					var from := origin(u, card, dir) + DIRS[dir] * (2 + u.further)
					for k in 2:
						if inside(from + DIRS[dir] * k):
							out.append(from + DIRS[dir] * k)
				&"fork":
					var taken := area(u, card, dir)
					var at := origin(u, card, dir)
					for y in SIZE:
						for x in SIZE:
							var c := Vector2i(x, y)
							if inside(c) and c != at and not taken.has(c) and taken.any(func(o: Vector2i) -> bool: return absi(o.x - x) + absi(o.y - y) <= FORK_REACH):
								out.append(c)
				&"cover", &"cover2":
					for d in DIRS:
						if _bare(u.pos + d):
							out.append(u.pos + d)
	return out


func _bare(c: Vector2i) -> bool:
	return inside(c) and ground(c) == PLAIN and unit_at(c) == null


## An announced attack as it would be settled now, facing `dir`, with the chosen square `at`: what its card has on top
## until it acts. `root`: it goes out from its Statue · `via`: from another own Copy or the Statue (Runner) · `pick`: the
## chosen square as (forward, sideways) · `swell`, `barb`, `sure`: what its Copy has given it before.
func settled(u: NxUnit, card: Dictionary, dir: int, at := NOWHERE) -> Dictionary:
	var out := {root = card.also == &"either" and origin(u, card, dir) != _acts_at(u, card), more = 1 if card.also == &"momentum" and u.walked >= 2 else 0,
		wider = 1 if card.also == &"kindle" and range(4).any(func(d: int) -> bool: return _offered(u, d) != null) else 0}
	if u.via >= 0 and card.kind == &"surge":
		out.via = u.via
		out.thick = u.thick
	if card.get("elem", false):
		out.swell = u.stoked
		out.barb = u.barbed
		if u.tempered:
			out.sure = true
		if u.bright:
			out.bright = true
	if card.also in [&"gap", &"fork"]:
		var chosen := picks(u, card, dir)
		if not chosen.is_empty():
			var c := at if chosen.has(at) else chosen[0]
			var f := DIRS[dir]
			var o := c - origin(u, card, dir)
			out.pick = Vector2i(o.x * f.x + o.y * f.y, o.x * -f.y + o.y * f.x)
	return out


## Whether the turn running is an extra turn (Last Call), after every living Copy has had its own.
func extra_turn() -> bool:
	return turn >= base_turns


## Uses skill `i` of the active Copy in a direction; `at`: the square its side chooses besides, if it has a choice
## (`picks`). An announced attack ends the turn.
func use_skill(i: int, dir: int, at := NOWHERE) -> bool:
	if not can_use(i):
		return false
	var u := active()
	var card: Dictionary = u.skills[i]
	if aiming:
		_face(dir)
		return true
	if card.kind == &"usurp" and _waiting_in(u, card, dir) == null:
		return false
	var chosen := picks(u, card, dir)
	if not chosen.is_empty() and not chosen.has(at):
		at = chosen[0]
	u.ap -= cost_of(u, i)
	u.used.append(i)
	if int(card.get("uses", 0)) > 0 and u.copy_of >= 0:
		units[u.copy_of].spent.append(card.id)
	_carried.clear()
	u.stride = false
	if card.kind == &"gather":
		for o in _shares(u, card):
			o.boost += int(card.damage)
		_log("use", u, "%s uses %s: +%d AP in its next turn" % [u.name, card.name, int(card.damage)], 0, u.pos, u.pos)
		events[-1].kind = card.kind
		_after_action()
		return true
	if card.kind in BattleTerms.SELF_KINDS:
		_log("use", u, "%s uses %s" % [u.name, card.name], 0, u.pos, u.pos)
		events[-1].kind = card.kind
		_on_itself(u, card)
		_after_action()
		return true
	if card.kind == &"surge" or card.kind == &"leap":
		u.pending = {skill = i, dir = dir}.merged(settled(u, card, dir, at))
		var free := u.ebbing if card.get("elem", false) else 0
		if card.kind == &"surge":
			u.via = -1
		if card.get("elem", false):
			u.stoked = 0
			u.bright = false
			for what: StringName in [&"barb", &"temper", &"ebb"]:
				if u.lasting.has(what):
					u.lasting.erase(what)
					continue
				match what:
					&"barb": u.barbed = 0
					&"temper": u.tempered = false
					&"ebb": u.ebbing = 0
			u.further = 0
		if card.also == &"kindle":
			for d in BESIDE:
				var own := _offered(u, d)
				if own != null:
					_damage(own, own.hp, card.name, &"edge")
					break
		if card.also == &"windup":
			u.pace += 1
		elif card.also == &"grows":
			u.grown += 1
		if card.also == &"oath" and u.copy_of >= 0 and not units[u.copy_of].spent.has(card.id):      # it guards once a battle
			u.pending.oath = true
			units[u.copy_of].spent.append(card.id)
		if again == u.index:                    # Again! gives no turn after an announcement: the attack would act unanswered
			again = -1
		_log("announce", u, "%s announces %s" % [u.name, card.name], 0, u.pos, u.pos + DIRS[dir])
		events[-1].kind = card.kind
		_as_announced(u, card, dir, at)
		if free > 0:
			u.free_steps = free
			u.ap = 0
			if range(4).any(func(d: int) -> bool: return can_step(d)):
				return true
		_announce_end(u)
		return true
	if card.kind in BattleTerms.PICK_KINDS:
		_log("use", u, "%s uses %s" % [u.name, card.name], 0, u.pos, at)
		events[-1].kind = card.kind
		if card.kind == &"runner":
			u.via = unit_at(at).index
			u.thick = card.also == &"broad"
			u.pace += int(card.reach)
		else:
			_enter(u, at, "teleport")
			_push_around(u, skill_push(u, card))
			u.ward = u.ward or card.also == &"ward"
		_after_action()
		return true
	_log("use", u, "%s uses %s" % [u.name, card.name], 0, u.pos, u.pos + DIRS[dir])
	events[-1].kind = card.kind
	if card.kind == &"usurp":
		_usurp(u, _waiting_in(u, card, dir), dir)
		return true
	_apply(u, card, dir)
	if not card.kind in BattleTerms.FROM_BODY and not u.traits.has(&"manyrunners"):
		u.via = -1
	_after_action()
	return true


## What an announced attack does the moment it is announced: the Blocks of Earth, the HP of Wood, the turn of Shadow.
func _as_announced(u: NxUnit, card: Dictionary, dir: int, at: Vector2i) -> void:
	match card.also:
		&"cover", &"cover2":
			for c: Vector2i in [at, u.pos * 2 - at] if card.also == &"cover2" else [at]:
				if at != NOWHERE and _bare(c):
					terrain[_at(c)] = BLOCK
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, c, c)
		&"sap":
			if u.sapped < SAP_MOST:
				u.sapped += 1
				u.max_hp += 1
				u.hp += 1
				_log("heal", u, "%s: +1 HP (%s)" % [u.name, card.name], 1, u.pos, u.pos)
		&"divert":
			for c in pending_area(u):
				var t := unit_at(c)
				if t != null and t.side != u.side and _turns(t):
					_turn(t, (int(t.pending.dir) + 1) % 4)
					break


## Whether something waits that can be turned.
func _turns(t: NxUnit) -> bool:
	return not t.pending.is_empty() and t.skills[t.pending.skill].also != &"firm" and not t.pending.has("sure")


## The waiting attack of `t` faces `dir` from now on.
func _turn(t: NxUnit, dir: int) -> void:
	t.pending.dir = dir
	_log("hold", t, "%s: %s is turned" % [t.name, t.skills[t.pending.skill].name], 0, t.pos, t.pos + DIRS[dir])
	events[-1].kind = &"turned"


## Everything on the 4 squares around `u` is pushed outward.
func _push_around(u: NxUnit, squares: int) -> void:
	if squares <= 0 or not u.alive:
		return
	for d in DIRS:
		var t := unit_at(u.pos + d)
		if t != null:
			_push(t, d, squares)
		else:
			_move_block(u.pos + d, d)


## A Copy is given up for a skill: it falls; Burst Out.
func _give_up(u: NxUnit, cause: String) -> void:
	_damage(u, u.hp, cause, &"edge")
	if u.traits.has(&"burstout"):
		for d in DIRS:
			var t := unit_at(u.pos + d)
			if t != null:
				_push(t, d, 1)
			else:
				_move_block(u.pos + d, d)


## The first free square beside a Copy that could split; `NOWHERE` when there is none.
func _split_square(u: NxUnit) -> Vector2i:
	for d in BESIDE:
		var c := u.pos + DIRS[d]
		if inside(c) and ground(c) != BLOCK and unit_at(c) == null:
			return c
	return NOWHERE


## Two Copies in place of one (three with Threefold), on its square and beside it; they act from the next round on.
func _split(u: NxUnit, card: Dictionary) -> void:
	var made: Array[NxUnit] = []
	_give_up(u, card.name)
	for k in 3 if u.traits.has(&"split3") else 2:
		var c := u.pos if k == 0 and unit_at(u.pos) == null else _split_square(u)
		if c.x < 0:
			break
		var o := u.clone()
		o.index = units.size()
		o.alive = true
		o.pos = c
		o.name = "%s%s" % [u.name, ["a", "b", "c"][k]]
		o.max_hp = int(card.damage)
		o.hp = o.max_hp
		o.movement = int(card.reach)
		o.pace = 0
		o.ap = 0
		o.boost = 0
		o.held = 0
		o.sprout = true
		o.pending = {}
		units.append(o)
		made.append(o)
		_log("summon", o, "%s stands" % o.name, 0, c, c)
	var st := _statue_of(u)
	if st != null and copies_of(st) >= st.copies:
		st.next_copy = 0


## The attack that waited for its direction faces `dir` and acts; then the turn goes on.
func _face(dir: int) -> void:
	aiming = false
	active().pending.dir = dir
	_go_on()


## The first enemy Copy in the squares of the skill whose attack waits and can be touched.
func _waiting_in(u: NxUnit, card: Dictionary, dir: int) -> NxUnit:
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t != null and t.side != u.side and not t.pending.is_empty() and t.skills[t.pending.skill].also != &"firm":
			return t
	return null


## `u` takes the waiting attack of `t` over: `t` has none any more, `u` has announced it, facing `dir`, and its turn ends.
func _usurp(u: NxUnit, t: NxUnit, dir: int) -> void:
	var card := t.skills[t.pending.skill].duplicate()
	card.own = false
	card.kin = false
	card.taken = true
	t.pending = {}
	u.skills = u.skills + ([card] as Array[Dictionary])
	u.pending = {skill = u.skills.size() - 1, dir = dir}
	if again == u.index:
		again = -1
	_log("hold", t, "%s: %s is taken over by %s" % [t.name, card.name, u.name])
	events[-1].kind = &"lapse"
	_log("announce", u, "%s announces %s" % [u.name, card.name], 0, u.pos, u.pos + DIRS[dir])
	events[-1].kind = card.kind
	_announce_end(u)


## What a skill does that its Copy uses on itself.
func _on_itself(u: NxUnit, card: Dictionary) -> void:
	var by := int(card.damage)
	match card.kind:
		&"burnout":
			u.ap += by
			u.burning = 3 if card.also == &"later" else 2      # the end of this turn is the first
			_log("ap", u, "%s: +%d AP; it falls at the end of its %s" % [u.name, by, "second turn from now" if card.also == &"later" else "next turn"])
		&"bloom":
			u.bloomed += by
			if card.also == &"hale":
				u.max_hp += 1
				u.hp += 1
		&"stoke":
			u.stoked += by
			u.bright = u.bright or card.also == &"bright"
		&"barb":
			u.barbed += by
		&"temper":
			u.tempered = true
			u.boost += by
		&"ebb":
			u.ebbing += by
		&"farther":
			u.further += by
			u.pace += 1 if card.also == &"glide" else 0
		&"stand":
			u.fast = true
			u.brace = u.brace or by > 0
			_log("hold", u, "%s stands fast: nothing moves it until its next turn" % u.name)
			if u.traits.has(&"shieldwall"):
				for d in DIRS:
					var o := unit_at(u.pos + d)
					if o != null and not o.statue and o.side == u.side:
						o.fast = true
		&"split":
			_split(u, card)
		&"nourish":
			_give_up(u, card.name)
			for o in living(u.side):
				if o != u:
					o.max_hp += by
					o.hp += by
					_log("heal", o, "%s: +%d HP (%s)" % [o.name, by, card.name], by, o.pos, o.pos)
		&"ward":
			for o in _shares(u, card):
				o.ward = true
				o.boost += by
		&"tailwind":
			for o in _shares(u, card):
				o.pace += by
		&"quicken":
			for o in _shares(u, card):
				_hasten(o, by)
	if card.also == &"lasting" and not u.lasting.has(card.kind):
		u.lasting.append(card.kind)


## For whom a skill on oneself works: its Copy, and by its upgrade the own Copies on the 4 squares around it.
func _shares(u: NxUnit, card: Dictionary) -> Array[NxUnit]:
	var out: Array[NxUnit] = [u]
	if card.also == &"shared":
		for o in living(u.side):
			if o != u and _steps_apart(o, u) == 1:
				out.append(o)
	return out


## The own Copy ahead that may fall for an attack (`kindle`).
func _offered(u: NxUnit, dir: int) -> NxUnit:
	var o := unit_at(u.pos + DIRS[dir])
	return o if o != null and not o.statue and o.side == u.side else null


## The own Copy that stands nearest to `u`; of two the earlier one. Null when it is alone.
func _nearest_own(u: NxUnit) -> NxUnit:
	var best: NxUnit = null
	for o in living(u.side):
		if o != u and (best == null or _steps_apart(u, o) < _steps_apart(u, best)):
			best = o
	return best


static func _steps_apart(a: NxUnit, b: NxUnit) -> int:
	return absi(a.pos.x - b.pos.x) + absi(a.pos.y - b.pos.y)


## A Statue answers a threat: `by` has just announced an attack that holds an enemy Statue. What the Statue does
## is the trait its Element gave it. Retaliation: its Copies have 1 AP more in their next turn. Splinter: everything on the 4 squares around it is pushed 1 outward.
## Last Call: it calls a Copy it misses at once, and that Copy takes a turn at the end of this round.
func _threat(by: NxUnit) -> void:
	for c in pending_area(by):
		var st := unit_at(c)
		if st == null or not st.statue or st.side == by.side or not by.alive:
			continue
		var has: Array[StringName] = st.mould.traits
		if has.has(&"lastcall") and copies_of(st) < st.copies and _call_copy(st, true):
			if copies_of(st) >= st.copies:
				st.next_copy = 0
		if has.has(&"splinter"):
			for dir in 4:
				var m := unit_at(st.pos + DIRS[dir])
				if m != null and m.alive:
					_push(m, DIRS[dir], 1)
		if has.has(&"retaliation"):
			for o in units:
				if o.alive and o.copy_of == st.index:
					o.boost += 1
					_log("ap", o, "%s: 1 AP more in its next turn (Retaliation)" % o.name)


## Whether an announced attack of an enemy holds this Statue now.
func threatened(st: NxUnit) -> bool:
	for o in units:
		if o.alive and o.side != st.side and not o.pending.is_empty() and st.pos in pending_area(o):
			return true
	return false


# ---------------------------------------------------------------- the tamer

## The side whose tamer acts now.
func tamer_side() -> int:
	return quick if quick >= 0 else active().side


func tamer() -> Dictionary:
	return tamers[tamer_side()]


## Skills the tamer of `side` may still use in this battle.
func tamer_actions(side: int) -> int:
	return int(tamers[side].actions) - int(tamers[side].spent)


## A tamer skill can be used in the turn of an own Copy as often per battle as its card says (once, more by
## the tree); it costs no AP.
func can_tamer(i: int) -> bool:
	if over or aiming or active() == null or i < 0 or i >= tamer().skills.size() or tamer_left(tamer_side(), i) <= 0 or tamer_actions(tamer_side()) < tamer_price(tamer().skills[i]):
		return false
	return not tamer_targets(i).is_empty()


## The uses of a battle a tamer skill takes: Stillness two.
static func tamer_price(card: Dictionary) -> int:
	return 2 if card.kind == &"still" else 1


## In the first round no tamer skill is used but, with Opening Hand, one that acts on an own Copy.
func tamer_early() -> bool:
	return round_no < tamer_from


## The uses tamer skill `i` of `side` has left in this battle.
func tamer_left(side: int, i: int) -> int:
	var t: Dictionary = tamers[side]
	return int(t.skills[i].get("uses", 1)) - t.used.count(i)


## The squares tamer skill `i` can be aimed at.
func tamer_targets(i: int) -> Array[Vector2i]:
	var card: Dictionary = tamer().skills[i]
	var side := tamer_side()
	var out: Array[Vector2i] = []
	if tamer_early() and (not tamer().passives.has(&"opening") or not card.kind in BattleTerms.TAMER_OWN):
		return out
	if card.kind == &"rally":
		if quick >= 0:
			return out                         # it acts on the Copy whose turn it is: not in an enemy's turn
		return [active().pos]
	if card.kind == &"bolt" and _bolt_owner(side) == null:
		return out
	for y in SIZE:
		for x in SIZE:
			var c := Vector2i(x, y)
			if not inside(c):
				continue
			var u := unit_at(c)
			var copy := u != null and not u.statue
			var ok := false
			match card.kind:
				&"terrain": ok = ground(c) == PLAIN and u == null
				&"nudge": ok = copy and (u.side == side or not tamer_early())
				&"now": ok = copy and u.side == side and not u.pending.is_empty()
				&"break": ok = copy and u.side != side and not u.pending.is_empty() and u.skills[u.pending.skill].also != &"firm"
				&"bolt": ok = ground(c) != BLOCK
				&"guard": ok = copy and u.side == side and u.guard == 0
				&"trade": ok = copy and u.side == side and not tamer_second(i, c).is_empty()
				&"still": ok = copy and u.side != side and u.still == 0
			if ok:
				out.append(c)
	return out


## A Nudge and a Trade need a second square: where the Copy is moved to, or the Copy it changes with.
func tamer_second(i: int, c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var card: Dictionary = tamer().skills[i]
	if card.kind == &"nudge":
		for d in DIRS:
			out.append(c + d)
	elif card.kind == &"trade":
		for o in units:
			if o.alive and not o.statue and o.pos != c and (o.side == tamer_side() or (card.get("flags", []).has(&"any") and not tamer_early())):
				out.append(o.pos)
	return out


## The squares a tamer skill takes when aimed at `c`.
func tamer_area(i: int, c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for o: Vector2i in TAMER_SHAPES.get(tamer().skills[i].shape, TAMER_SHAPES[&"single"]):
		if inside(c + o):
			out.append(c + o)
	return out


func use_tamer(i: int, c: Vector2i, c2 := Vector2i(-1, -1)) -> bool:
	if not can_tamer(i) or not c in tamer_targets(i):
		return false
	var t := tamer()
	var card: Dictionary = t.skills[i]
	if (card.kind == &"nudge" or card.kind == &"trade") and not c2 in tamer_second(i, c):
		return false
	t.used.append(i)
	t.spent += tamer_price(card)
	_carried.clear()
	var me := active()
	var side := tamer_side()
	if quick >= 0:
		t.quick_used = true
	var flags: Array = card.get("flags", [])
	var squares := tamer_area(i, c)
	_log("tamer", null, "The tamer of side %d uses %s" % [side + 1, card.name], 0, c, c)
	var u := unit_at(c)
	match card.kind:
		&"terrain":
			_raise_blocks(card, squares)
		&"nudge":
			_tamer_acting = side                # its row may carry an own Plinth Statue, never an enemy's
			_push(u, c2 - c, int(card.push))
			_tamer_acting = -1
		&"rally":
			me.ap += int(card.damage)
			_log("ap", me, "%s: +%d AP (%s)" % [me.name, int(card.damage), card.name])
			if flags.has(&"fresh"):
				me.used.clear()
			if flags.has(&"again"):
				again = me.index
		&"now":
			for m in units:
				if m.alive and m.side == side and not m.pending.is_empty() and (m == u or flags.has(&"all")):
					var p := m.pending
					var attack := pending_card(m).duplicate()
					attack.acts = true
					m.pending = {}
					attack.damage = int(attack.damage) + int(card.damage)
					_log("resolve", m, "%s: %s acts" % [m.name, attack.name], 0, m.pos, m.pos + DIRS[p.dir])
					_apply(m, attack, p.dir)            # at once and unanswered: on Copies only, a Statue takes no hit
		&"break":
			for m in units:
				if m.alive and m.side != side and not m.pending.is_empty() and (m == u or flags.has(&"all")) and m.skills[m.pending.skill].also != &"firm":
					_log("hold", m, "%s: %s is broken off" % [m.name, m.skills[m.pending.skill].name])
					events[-1].kind = &"lapse"
					m.pending = {}
					if int(card.damage) > 0:
						_damage(m, int(card.damage), card.name, &"skill")
		&"bolt":
			var owner := _bolt_owner(side)
			bolts.append({cells = squares, damage = int(card.damage), unit = owner.index, side = side, name = card.name})
			_log("announce", null, "%s will strike at the start of the next turn of %s" % [card.name, owner.name], 0, c, c)
		&"guard":
			for sq in squares:
				var m := unit_at(sq)
				if m != null and m.side == side and not m.statue:
					m.guard = 2 if flags.has(&"firm") else 1
					_log("hold", m, "%s is guarded until its next turn" % m.name)
		&"trade":
			var o := unit_at(c2)
			u.pos = c2
			o.pos = c
			_arrive(u)
			_arrive(o)
			_log("teleport", u, "%s and %s trade places" % [u.name, o.name], 0, c, c2)
			_log("teleport", o, "", 0, c2, c)
			_carry(u)
			_carry(o)
		&"still":
			u.still = 2 if flags.has(&"hush") else 1
			_log("hold", u, "%s will sit out its next turn" % u.name)
	_after_action()
	return true


## The Copy of `side` at whose next turn a Bolt called now strikes: the one whose turn it is, or the next of its
## side in this round, or its first Copy. Null when the side has no Copy.
func _bolt_owner(side: int) -> NxUnit:
	if active() != null and active().alive and active().side == side:
		return active()
	for k in range(turn + 1, queue.size()):
		if units[queue[k]].alive and units[queue[k]].side == side:
			return units[queue[k]]
	var own := living(side)
	return own[0] if not own.is_empty() else null


## A tamer raises Blocks on the free Plain squares of `squares`; by its upgrades they hurt the Copies next to them.
func _raise_blocks(card: Dictionary, squares: Array[Vector2i]) -> void:
	var laid: Array[Vector2i] = []
	for sq in squares:
		if ground(sq) == PLAIN and unit_at(sq) == null:
			terrain[_at(sq)] = BLOCK
			laid.append(sq)
			_log("terrain", null, "", 0, sq, sq)
	if int(card.damage) <= 0:
		return
	var hit: Array[NxUnit] = []
	for sq in laid:
		for d in DIRS:
			var m := unit_at(sq + d)
			if m != null and not m in hit:
				hit.append(m)
	for m in hit:
		_damage(m, int(card.damage), card.name, &"skill")


## A Bolt strikes every Copy on its squares; a Statue takes no hit from it.
func _strike_bolt(bolt: Dictionary) -> void:
	_log("resolve", null, "%s strikes" % bolt.name, 0, bolt.cells[0], bolt.cells[0])
	for c: Vector2i in bolt.cells:
		var m := unit_at(c)
		if m != null and not m.statue:
			_damage(m, int(bolt.damage), bolt.name, &"skill")


func _after_action() -> void:
	if _check_over():
		return
	if not active().alive:
		_advance()


# ---------------------------------------------------------------- the Seal

## How often the turn of the Copy it was laid with begins until the Seal fades, without and with Lasting Seal.
const SEAL_TURNS := 1
const SEAL_TURNS_LONG := 2


## How often the tamer of side one may lay the Seal in this battle: once, twice with Second Seal.
func seal_uses() -> int:
	return 2 if tamers[0].passives.has(&"seal_twice") else 1


## The tamer of side one may lay the Seal now: against a wild monster, in an own turn, while none lies. It costs
## no AP and is no use of a tamer skill.
func can_seal() -> bool:
	return wild and not over and seal.is_empty() and seals_laid < seal_uses() and quick < 0 and active() != null \
			and active().side == 0


func _fade_seal() -> void:
	seal = {}
	_log("round", null, "The Seal fades")


## Every square the Seal can be laid on: all but Blocks, taken or not.
func seal_targets() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in SIZE:
		for x in SIZE:
			var c := Vector2i(x, y)
			if inside(c) and ground(c) != BLOCK:
				out.append(c)
	return out


## The squares the Seal takes when laid on `c`: that one, with Wide Seal also the 4 around it.
func seal_area(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var shape: StringName = &"plus" if tamers[0].passives.has(&"seal_wide") else &"single"
	for o: Vector2i in TAMER_SHAPES[shape]:
		if inside(c + o):
			out.append(c + o)
	return out


func lay_seal(c: Vector2i) -> bool:
	if not can_seal() or not c in seal_targets():
		return false
	var turns := SEAL_TURNS_LONG if tamers[0].passives.has(&"seal_long") else SEAL_TURNS
	seal = {cells = seal_area(c), unit = active().index, turns = turns, until = round_no + turns}
	seals_laid += 1
	_log("tamer", null, "The tamer lays the Seal: it lies until %s has had its turn %s" % [active().name,
			"again" if turns == 1 else "twice more"], 0, c, c)
	return true


## A wild Copy that falls on the Seal is caught, and a wild Statue that falls while a Copy of it stands there. A
## Statue on the Seal does not count by itself.
func _catch_on_fall(t: NxUnit) -> void:
	if seal.is_empty() or t.side != 1:
		return
	var cells: Array = seal.cells
	if t.statue:
		if units.any(func(u: NxUnit) -> bool: return u.alive and u.copy_of == t.index and u.pos in cells):
			_catch(t)
	elif t.copy_of >= 0 and t.pos in cells:
		_catch(units[t.copy_of])


## The monster of `st` leaves the battle, Statue and Copies.
func _catch(st: NxUnit) -> void:
	if st.species in caught:
		return
	caught.append(st.species)
	_log("tamer", null, "%s is caught" % st.mould.name, 0, st.pos, st.pos)
	for u in units:
		if u.alive and (u == st or u.copy_of == st.index):
			u.alive = false
			u.pending = {}
			bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != u.index)
			_log("fall", u, "")
			_set_all_free(u)


# ---------------------------------------------------------------- skills

## A skill as it is now: the own one wider by what made it grow,. A step wider: the
## next shape of its ladder, a rush 1 further, and where there is no wider one 1 more damage.
func widened(u: NxUnit, card: Dictionary) -> Dictionary:
	var steps := u.grown if card.get("own", false) else 0
	if card.get("elem", false):
		steps += u.bloomed + int(card.get("swell", u.stoked))
	if not card.kind in BattleTerms.FROM_BODY and int(card.get("via", -1 if card.has("root") else u.via)) >= 0 and bool(card.get("thick", u.thick and not card.has("root"))):
		steps += 1
	if card.also == &"quickest" and not units.any(func(o: NxUnit) -> bool: return o.alive and not o.statue and speed_of(o) > speed_of(u)):
		steps += 1
	if card.also == &"grows" and not card.has("wider"):      # as it will be once it is announced
		steps += 1
	if card.also == &"tideborne" and ground(u.pos) >= FLOW_N and ground(u.pos) <= FLOW_W:
		steps += 1
	if card.also == &"kindle":                # as it was announced; before that as it would be
		steps += int(card.wider) if card.has("wider") else (1 if range(4).any(func(d: int) -> bool: return _offered(u, d) != null) else 0)
	var rush: bool = u.traits.has(&"runup") and card.kind in [&"dash", &"leap"]
	if (steps == 0 and not rush) or card.has("wide"):         # it is made wider once
		return card
	var c := card.duplicate()
	c.reach += (2 if u.traits.has(&"fullrun") else 1) if rush else 0
	c.wide = true
	for k in steps:
		if c.kind == &"dash" or c.kind == &"leap":
			c.reach += 1
		elif BattleTerms.SHAPE_NEXT.has(c.shape):
			c.shape = BattleTerms.SHAPE_NEXT[c.shape]
		else:
			c.damage += 1
	return c


## The square a skill of `u` is counted from: its own, or that of its Statue (`either`; with Roots a skill of its Kin
## that would strike nobody from its own square, once a turn). While the skill acts it stays what it was at first.
func origin(u: NxUnit, card: Dictionary, dir: int) -> Vector2i:
	if _by == u and _by_card == card.id:
		return _from
	if card.has("at"):                          # held to its squares (Fixed Point)
		return card.at
	var here := _acts_at(u, card)
	if not card.kind in BattleTerms.FROM_BODY:        # Runner
		var via := int(card.get("via", -1 if card.has("root") else u.via))
		if via >= 0 and units[via].alive:
			return units[via].pos
	if u.copy_of < 0 or not units[u.copy_of].alive:
		return here
	var st := units[u.copy_of].pos
	if card.also == &"either":
		if card.has("root"):                      # settled as it was announced
			return st if card.root else here
		var enemy := func(c: Vector2i) -> bool: return unit_at(c) != null and unit_at(c).side != u.side
		var wide := widened(u, card)
		return st if not _cells(here, wide, dir).any(enemy) and _cells(st, wide, dir).any(enemy) else here
	if card.also == &"drift" and card.kind == &"surge":      # from where it will be carried to
		var on := here + DIRS[dir]
		return on if inside(on) and ground(on) != BLOCK and unit_at(on) == null else here
	if u.traits.has(&"roots") and (not u.rooted or u.traits.has(&"deeproots")) and card.get("kin", false):
		var foe := func(c: Vector2i) -> bool:
			var t := unit_at(c)
			return t != null and t.side != u.side and not t.statue
		if not card.kind in BattleTerms.FROM_BODY and not _cells(u.pos, card, dir).any(foe) and _cells(st, card, dir).any(foe):
			return st
	return here


## The square its Copy will stand on when this skill acts: an announced attack acts after a Flow has carried it.
func _acts_at(u: NxUnit, card: Dictionary) -> Vector2i:
	if card.has("acts") or not card.kind in [&"surge", &"leap"] or u.statue:
		return u.pos
	var g := ground(u.pos)
	if g < FLOW_N or g > FLOW_W or not _flows(u):
		return u.pos
	var c := u.pos + DIRS[g - FLOW_N]
	return c if inside(c) and ground(c) != BLOCK and unit_at(c) == null else u.pos


## Whether a Flow carries this Copy.
func _flows(u: NxUnit) -> bool:
	return u.alive and not _stands(u) and not u.traits.has(&"sure") and not u.traits.has(&"aloft")


## The squares of a shape from `at`, on the board.
func _cells(at: Vector2i, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var f := DIRS[dir]
	var s := Vector2i(-f.y, f.x)
	var on := int(card.pick.x) - 2 if card.also == &"gap" and card.has("pick") else 0      # Wind: how far its first square is off
	for o: Vector2i in BattleTerms.SHAPES[card.shape]:
		var c := at + f * (o.x + on) + s * o.y
		if inside(c):
			out.append(c)
	return out


## The squares a skill of `u` takes when it faces `dir`, on the board.
func area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if card.kind in BattleTerms.SELF_KINDS:
		return [u.pos]
	if card.kind == &"tide":                  # every Flow of the board
		for at in terrain.size():
			if terrain[at] >= FLOW_N and terrain[at] <= FLOW_W:
				out.append(Vector2i(at % SIZE, at / SIZE))
		return out
	card = widened(u, card)
	if card.also == &"pyre":                  # around every own Copy
		for o in units:
			if o.alive and not o.statue and o.copy_of == u.copy_of and o.side == u.side:
				for step: Vector2i in BattleTerms.SHAPES[card.shape]:
					if inside(o.pos + step) and not out.has(o.pos + step):
						out.append(o.pos + step)
		return out
	if card.kind == &"jump":
		for k in range(int(card.reach), 0, -1):
			var c := u.pos + DIRS[dir] * k
			if inside(c) and ground(c) != BLOCK and unit_at(c) == null:
				return [c]
		return out
	if card.kind == &"dash" or card.kind == &"leap":
		var from := _acts_at(u, card)
		for k in range(1, int(card.reach) + 1):     # an announced rush breaks the Blocks on its way, a rush at once stops
			var c := from + DIRS[dir] * k
			if not inside(c) or (ground(c) == BLOCK and card.kind == &"dash" and card.also != &"breach"):
				break
			out.append(c)
			if unit_at(c) != null and unit_at(c) != u and card.also != &"through":
				break
		return out
	if card.kind == &"castle":
		return [_statue_of(u).pos] if _statue_of(u) != null else out
	if card.kind in BattleTerms.PICK_KINDS:
		return picks(u, card, dir)
	if card.kind in [&"throw", &"drive", &"shed"]:
		if inside(u.pos + DIRS[dir]):
			out.append(u.pos + DIRS[dir])
		return out
	out = _cells(origin(u, card, dir), card, dir)
	if card.also == &"both":
		out.append_array(_cells(origin(u, card, dir), card, (dir + 2) % 4))
	if card.kind == &"shot":                  # up to the first monster on the line
		for k in out.size():
			if unit_at(out[k]) != null and unit_at(out[k]) != u:
				return out.slice(0, k + 1)
	return out


## The squares of a light mark of an announced attack: 1 damage to a Copy, no hit to a Statue. Fire: the squares its next
## larger shape would take on top; Thunder: the square chosen.
func light_area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if card.also == &"glow":
		var wide := widened(u, card).duplicate()
		if BattleTerms.SHAPE_NEXT.has(wide.shape):
			var taken := area(u, card, dir)
			wide.shape = BattleTerms.SHAPE_NEXT[wide.shape]
			for c in _cells(origin(u, card, dir), wide, dir):
				if not taken.has(c):
					out.append(c)
	elif card.also == &"fork" and card.has("pick"):
		var f := DIRS[dir]
		var c := origin(u, card, dir) + f * int(card.pick.x) + Vector2i(-f.y, f.x) * int(card.pick.y)
		if inside(c):
			out.append(c)
	return out


## What a light mark deals to a Copy.
func light_damage(card: Dictionary) -> int:
	return 2 if card.get("bright", false) else 1


## The announced attack of a Copy as it will act: its card with what was settled when it was announced.
func pending_card(u: NxUnit) -> Dictionary:
	var card: Dictionary = u.skills[u.pending.skill].merged({root = false, more = 0, wider = 0, swell = 0, barb = 0})
	for key: String in ["root", "more", "wider", "at", "via", "thick", "bright", "pick", "swell", "barb"]:
		if u.pending.has(key):
			card[key] = u.pending[key]
	return card


## The light marks of the attack that waits.
func pending_light(u: NxUnit) -> Array[Vector2i]:
	return [] as Array[Vector2i] if u.pending.is_empty() else light_area(u, pending_card(u), u.pending.dir)


## The squares an announced attack will take if its Copy stays where it is (a Flow under it carries it first).
func pending_area(u: NxUnit) -> Array[Vector2i]:
	if u.pending.is_empty():
		return []
	var card := pending_card(u)
	if card.also != &"late":
		return area(u, card, u.pending.dir)
	var out: Array[Vector2i] = []             # it may face any way yet
	for dir in 4:
		for c in area(u, card, dir):
			if not out.has(c):
				out.append(c)
	return out


## What a skill would do if it acted now: a copy of the battle after it, with its events. An announced attack is
## shown as if nobody moved before it acts.
func preview(i: int, dir: int, at := NOWHERE) -> NxBattle:
	var b := clone()
	var u := b.active()
	var card: Dictionary = u.skills[i]
	if card.kind in BattleTerms.SELF_KINDS:
		b._on_itself(u, card)
		return b
	if card.kind in BattleTerms.PICK_KINDS:
		if card.kind == &"join" and at != NOWHERE:
			b._enter(u, at, "teleport")
			b._push_around(u, b.skill_push(u, card))
		return b
	b._announced = card.kind == &"surge" or card.kind == &"leap"
	if b._announced and not aiming:
		card = card.merged(b.settled(u, card, dir, at))
		var chosen := b.picks(u, u.skills[i], dir)
		b._as_announced(u, card, dir, at if chosen.has(at) or chosen.is_empty() else chosen[0])
		if card.also == &"kindle":                # the own Copy that falls for it is gone before
			for d in BESIDE:
				var own := b._offered(u, d)
				if own != null:
					b._damage(own, own.hp, card.name, &"edge")
					break
		b._carried.clear()
		b._carry(u)
	card = card.merged({acts = true})
	if not u.alive:
		return b
	b._apply(u, card, dir)
	b._announced = false
	return b


## The damage a skill of `u` deals to a Copy: Fierce and a Pack Leader beside it add 1 to what acts at once,
## Raptor 2 to a rush. A Statue takes a hit instead.
func skill_damage(u: NxUnit, card: Dictionary) -> int:
	card = widened(u, card)
	var d := int(card.damage)
	if d <= 0:
		return d
	var announced: bool = card.kind == &"surge" or card.kind == &"leap"
	if u.traits.has(&"wrath") and u.copy_of >= 0 and units[u.copy_of].alive and threatened(units[u.copy_of]):      # Wrath: its Statue is in an enemy's attack
		d += 2
	if card.also == &"embers" and u.copy_of >= 0:
		d += mini(2, units[u.copy_of].lost)
	if card.also == &"ripe":
		d += mini(2, u.idle)
	elif card.also == &"momentum":
		d += int(card.more) if card.has("more") else (1 if u.walked >= 2 else 0)
	elif card.also == &"shatter":
		d += mini(2, _broken)
	if not announced:
		d += 1 if u.traits.has(&"fierce") else 0
		d += 1 if u.traits.has(&"firstblow") and turn == 0 and active() == u else 0
		for o in units:                         # Pack Leader: allies on the 4 squares around it
			if o.alive and o != u and o.side == u.side and o.traits.has(&"packleader") and absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y) == 1:
				d += 1
				break
	if (card.kind == &"dash" or card.kind == &"leap") and u.traits.has(&"raptor"):
		d += 2
	return d


## What a skill of `u` deals to `t`: more by what the skill does besides and by Blood Scent.
func _damage_to(u: NxUnit, card: Dictionary, t: NxUnit) -> int:
	var d := skill_damage(u, card)
	if t.statue:
		return d
	var hurt := t.hp < t.max_hp
	match card.also:
		&"waiting": d += 2 if not t.pending.is_empty() else 0
		&"held": d += 1 if t.held in [1, 2] and t.side != u.side else 0
		&"flank": d += 1 if living(u.side).any(func(o: NxUnit) -> bool: return o != u and o != t and _steps_apart(o, t) == 1) else 0
		&"corner": d += 1 if DIRS.any(func(w: Vector2i) -> bool: return not inside(t.pos + w) or ground(t.pos + w) == BLOCK or (unit_at(t.pos + w) != null and unit_at(t.pos + w).statue)) else 0
		&"wet": d += 1 if ground(t.pos) >= FLOW_N and ground(t.pos) <= FLOW_W else 0
		&"outpace": d += 1 if speed_of(t) < speed_of(u) else 0
		&"bigger": d += 1 if t.hp > u.hp else 0
	if d > 0 and hurt and u.traits.has(&"bloodscent"):
		d += 1
	return d


## The squares a skill of `u` moves a Copy: Juggernaut and Strong Arm add 1 each, Jostle the own Copies beside it.
func skill_push(u: NxUnit, card: Dictionary) -> int:
	var p := absi(int(card.push))
	if p == 0:
		return 0
	if card.also == &"pack":
		var thick: bool = u.traits.has(&"pack2")
		for o in living(u.side):
			if o != u and _steps_apart(o, u) == 1:
				p += 2 if thick else 1
		p = maxi(absi(int(card.push)), mini(p, PACK_MOST[1 if thick else 0]))
	return p + (1 if u.traits.has(&"juggernaut") else 0) + (1 if u.traits.has(&"strongarm") and card.get("first", false) else 0)


func _cause(u: NxUnit, card: Dictionary) -> String:
	return "%s of %s" % [card.name, u.name]


func _apply(u: NxUnit, card: Dictionary, dir: int) -> void:
	var before := [_by, _by_card, _from, _struck, _broken, _pure, _hit_statue]
	_struck = []
	_broken = 0
	_pure = card.also == &"pure"
	_hit_statue = false
	_from = origin(u, card, dir)
	_by = u
	_by_card = card.id
	if card.get("kin", false) and _from != u.pos and u.via < 0 and not card.has("at"):
		u.rooted = true
		_log("hold", u, "%s: %s goes out from its Statue (Roots)" % [u.name, card.name], 0, _from, _from)
	_apply_skill(u, card, dir)
	if card.kind == &"surge" or card.kind == &"leap":
		if card.get("own", false):
			u.idle = 0
	else:
		_after_strike(u, card, dir)
	_by = before[0]
	_by_card = before[1]
	_from = before[2]
	_struck = before[3]
	_broken = before[4]
	_pure = before[5]
	_hit_statue = before[6]


## What follows a skill at once that struck: what it does besides, and what its Kin has of it.
func _after_strike(u: NxUnit, card: Dictionary, dir: int) -> void:
	var foes := _struck.filter(func(x: Array) -> bool: return x[0].side != u.side and not x[0].statue)
	if foes.is_empty() or not u.alive:
		return
	for x: Array in foes:
		var t: NxUnit = x[0]
		var stood: Vector2i = x[1]
		if t.alive and card.also == &"pilfer":
			_pilfer(u, t)
		if t.alive and card.also in [&"slow", &"slow2"]:
			_hasten(t, -10 if card.also == &"slow" else -20)
		if t.alive and card.also == &"flowunder" and t.pos != stood and ground(t.pos) == PLAIN:
			var way := DIRS.find((t.pos - stood).sign())
			terrain[_at(t.pos)] = FLOW_N + way
			_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[FLOW_N + way]], 0, t.pos, t.pos)
		if u.traits.has(&"fixedpoint"):
			_fix(t, stood)
		if t.alive and int(card.push) < 0 and t.pos != stood and u.traits.has(&"entangle") and card.get("first", false):
			_hold_one(t)
		if int(card.push) > 0 and t.pos != stood and u.traits.has(&"pursuit"):
			u.chase = DIRS.find((t.pos - stood).sign())
			u.chases = 2 if u.traits.has(&"longchase") else 1
	if u.traits.has(&"hunt") and foes.any(func(x: Array) -> bool: return not x[0].alive):
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Hunt)" % u.name)
	if u.traits.has(&"flyby") and (not u.flown or u.traits.has(&"skydance")):
		u.flown = true
		u.free_steps += 1


## Steals 1 AP of the next turn of `t`, once a turn.
func _pilfer(u: NxUnit, t: NxUnit) -> void:
	if t.robbed:
		return
	t.robbed = true
	t.boost -= 1
	u.boost += 1
	_log("ap", u, "%s steals 1 AP of the next turn of %s" % [u.name, t.name])


## The waiting attack of `t`, struck where it `stood`, stays on the squares it held there, wherever its Copy goes. A rush cannot be held.
func _fix(t: NxUnit, stood: Vector2i) -> void:
	if not t.alive or t.pending.is_empty() or t.pending.has("at"):
		return
	var card := pending_card(t)
	if card.kind != &"surge" or card.also in [&"firm", &"pyre"]:
		return
	t.pending.at = origin(t, card, t.pending.dir) + (Vector2i.ZERO if card.root else stood - t.pos)
	_log("hold", t, "%s: %s stays on its squares (Fixed Point)" % [t.name, card.name])


func _apply_skill(u: NxUnit, card: Dictionary, dir: int) -> void:
	card = widened(u, card)
	if card.also == &"drift" and card.kind == &"surge" and _from != u.pos and not card.has("at"):
		_carried[u.index] = true                # no Flow takes it off the square the attack goes out from
		_enter(u, _from, "push")
	if card.kind == &"surge" or card.kind == &"leap":      # an announced attack breaks every Block in its squares, before anyone moves
		for c in area(u, card, dir):
			if ground(c) == BLOCK:
				_lift_block(c)
				_broken += 1
				_log("terrain", null, "%s breaks a Block" % card.name, 0, c, c)
	match card.kind:
		&"dash", &"leap":
			_dash(u, card, dir)
		&"terrain":
			var block: bool = card.get("lays", &"block") == &"block"
			var kind: int = BLOCK if block else FLOW_N + ((dir + 2) % 4 if card.also == &"toward" else dir)
			var centre := u.pos + DIRS[dir] * BattleTerms.CUP_CENTRE.x
			for c in area(u, card, dir):
				if ground(c) != PLAIN or (block and unit_at(c) != null):
					if block and unit_at(c) != null and unit_at(c).side != u.side and int(card.damage) > 0:      # no room for the Block: it strikes who stands there
						_struck.append([unit_at(c), c])
						_damage(unit_at(c), int(card.damage), _cause(u, card), &"skill")
					continue
				if not block and card.shape == &"cup":       # a cup of Flows carries toward the square it stands around
					kind = FLOW_N + DIRS.find(centre - c)
				terrain[_at(c)] = kind
				_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[kind]], 0, c, c)
				var on := unit_at(c)
				if on != null and on.side != u.side and int(card.damage) > 0:      # by its upgrades it hurts who stands there
					_damage(on, int(card.damage), _cause(u, card), &"skill")
		&"swap":
			_swap(u, card, dir)
		&"jump":
			var land := area(u, card, dir)
			if land.is_empty():
				_log("fail", u, "%s: no room to land" % card.name)
			else:
				_enter(u, land[0], "teleport")
				_push_around(u, skill_push(u, card))
		&"delay":
			for c in area(u, card, dir):      # an announced attack of an enemy in its squares acts a turn later, once
				var t := unit_at(c)
				if t != null and t.side != u.side and not t.pending.is_empty() and not t.pending.has("held_up") and t.skills[t.pending.skill].also != &"firm":
					t.pending.wait = 1
					t.pending.held_up = true
					_log("hold", t, "%s: %s will act a turn later" % [t.name, t.skills[t.pending.skill].name])
			_strike(u, card, dir)
		&"turn":
			for c in area(u, card, dir):      # an announced attack in its squares now faces the way this skill faces
				var t := unit_at(c)
				if t != null and t != u and _turns(t):
					_turn(t, dir)
			_strike(u, card, dir)
		&"throw":
			var t := unit_at(u.pos + DIRS[dir])
			var to := u.pos - DIRS[dir]
			if t == null or _stands(t) or not inside(to) or ground(to) == BLOCK or unit_at(to) != null:
				_log("fail", u, "%s: nobody is thrown" % card.name)
			else:
				_struck.append([t, t.pos])
				t.shoved = true
				_enter(t, to, "teleport")
				if t.alive and skill_push(u, card) > 0:
					_push(t, -DIRS[dir], skill_push(u, card))
		&"drive":
			for k in int(card.reach):
				var c := u.pos + DIRS[dir]
				var t := unit_at(c) if inside(c) else null
				if t == null:
					break
				if k == 0:
					_struck.append([t, c])
				_carried.erase(t.index)
				_push(t, DIRS[dir], 1)
				if unit_at(c) != null or not u.alive:
					break
				_enter(u, c, "dash")
			if u.traits.has(&"overrun"):
				_push_around(u, 1)
		&"shed":
			var left := u.pos
			for k in int(card.reach):
				var c := u.pos + DIRS[dir]
				if not inside(c) or ground(c) == BLOCK or unit_at(c) != null:
					break
				_enter(u, c, "dash")
			if u.pos == left:
				_log("fail", u, "%s: no room ahead" % card.name)
			elif unit_at(left) == null and ground(left) != BLOCK:
				if ground(left) != PLAIN:
					under[left] = ground(left)
				terrain[_at(left)] = BLOCK
				_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, left, left)
				if u.traits.has(&"shedward"):
					u.ward = true
		&"grip":
			for c in area(u, card, dir):
				var t := unit_at(c)
				if t != null and t != u and not _stands(t):
					u.gripped = t.index
					u.pace += int(card.reach)
					_struck.append([t, c])
					_log("hold", t, "%s takes hold of %s: it comes along on every step" % [u.name, t.name])
					break
		&"castle":
			var st := _statue_of(u)
			_change_places(u, st)
			if u.traits.has(&"phase"):
				u.ward = true
			_carry(u)
		&"breakoff":
			var t := _waiting_in(u, card, dir)
			if t != null:
				_log("hold", t, "%s: %s is broken off" % [t.name, t.skills[t.pending.skill].name])
				events[-1].kind = &"lapse"
				t.pending = {}
		&"blast":
			for c in area(u, card, dir):
				var t := unit_at(c)
				if t != null and not t.statue:
					_struck.append([t, c])
					_damage(t, skill_damage(u, card), _cause(u, card), &"skill")
			_give_up(u, card.name)
		&"hold":
			if card.also == &"held":              # it hurts who was held before
				_strike(u, card, dir)
				_hold(u, card, dir)
			else:
				_hold(u, card, dir)
				_strike(u, card, dir)
		&"tide":
			var ahead := u.pos + DIRS[dir]
			if int(card.reach) > 0 and inside(ahead) and ground(ahead) == PLAIN:
				terrain[_at(ahead)] = FLOW_N + dir
			for c in area(u, card, dir):
				terrain[_at(c)] = FLOW_N + dir
				_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[FLOW_N + dir]], 0, c, c)
			if card.also == &"surging":
				for o in units.duplicate():
					if o.alive and not o.statue:
						_carry(o)
		_:
			_strike(u, card, dir)
	if card.also == &"follow" and _from == u.pos and not _struck.is_empty():
		var t: NxUnit = _struck[0][0]
		for k in absi(t.pos.x - _struck[0][1].x) + absi(t.pos.y - _struck[0][1].y):
			var c := u.pos + DIRS[dir]
			if not u.alive or not inside(c) or ground(c) == BLOCK or unit_at(c) != null:
				break
			_enter(u, c, "dash")
	if card.kind in [&"surge", &"leap"]:
		for c in light_area(u, card, dir):        # the light mark, once the heavy one has struck
			var t := unit_at(c)
			if t != null and t != u and not t.statue:
				_damage(t, light_damage(card), _cause(u, card), &"skill")
	if card.kind in [&"surge", &"leap"] and u.alive:
		_also(u, card, dir)


## Every enemy Copy in the squares of the skill is held: it cannot step in its next turn.
func _hold(u: NxUnit, card: Dictionary, dir: int) -> void:
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t != null and t != u and not t.statue and t.side != u.side:
			_struck.append([t, c])
			_hold_one(t)


func _hold_one(t: NxUnit) -> void:
	if not t.alive or t.statue:
		return
	if t.traits.has(&"aloft"):
		_log("hold", t, "%s cannot be held (Aloft)" % t.name)
	elif t.held == 0:
		t.held = 1
		_log("hold", t, "%s is held: it cannot step in its next turn" % t.name)
	else:
		_log("hold", t, "%s cannot be held again so soon" % t.name)


## What an announced attack does besides, once it has struck (`BattleTerms.ALSO`).
func _also(u: NxUnit, card: Dictionary, dir: int) -> void:
	match card.get("also", &""):
		&"hold":
			_hold(u, card, dir)
		&"gather":
			u.boost += 1
		&"block":
			for c in area(u, card, dir):
				if ground(c) == PLAIN and unit_at(c) == null:
					terrain[_at(c)] = BLOCK
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, c, c)
		&"doom":
			_damage(u, u.hp, card.name, &"edge")
		&"ward":
			u.ward = true
		&"recoil":
			_damage(u, 1, card.name, &"skill")
		&"hasten":
			_hasten(u, 10)
		&"triumph":
			if _hit_statue:
				u.boost += 2
		&"switch":
			var own := _nearest_own(u)
			if own != null:
				_change_places(u, own)
				_carry(u)
				_carry(own)
		&"rekindle", &"home":
			var st: NxUnit = units[u.copy_of] if u.copy_of >= 0 else null
			if st == null or not st.alive:
				return
			if card.also == &"rekindle":
				if copies_of(st) < st.copies:
					st.next_copy = round_no + 1
				return
			for d in BESIDE:
				var c := st.pos + DIRS[d]
				if c == u.pos:
					break
				if inside(c) and ground(c) != BLOCK and unit_at(c) == null:
					_enter(u, c, "teleport")
					break
		&"advance":
			var cells := area(u, card, dir)
			var best := u.pos
			for c in cells:
				if ground(c) != BLOCK and unit_at(c) == null and _along(c, DIRS[dir]) > _along(best, DIRS[dir]):
					best = c
			if best != u.pos:
				_enter(u, best, "teleport")
		&"flarefall", &"undertow", &"wallin", &"leech", &"harvest", &"slow", &"pilfer", &"reverse", &"chain":
			_also_struck(u, card, dir)
		&"fury":
			if _struck.any(func(x: Array) -> bool: return not x[0].alive and not x[0].statue and x[0].side != u.side):
				queue.append(u.index)
				_log("round", null, "%s has an extra turn at the end of the round (%s)" % [u.name, card.name])
		&"pyre":
			for o in units.duplicate():
				if o.alive and not o.statue and o.copy_of == u.copy_of and o.side == u.side:
					_damage(o, o.hp, card.name, &"edge")
		&"mask":
			for x: Array in _struck:
				var t: NxUnit = x[0]
				if t.alive and not t.statue and t.side != u.side and _turns(t):
					_turn(t, (int(t.pending.dir) + 2) % 4)
					_change_places(u, t)
					_carry(u)
					_carry(t)
					break
		&"swallow":
			for x: Array in _struck:
				var t: NxUnit = x[0]
				if t.alive and not t.statue and t.side != u.side and t.hp <= 2 and t.guard == 0:
					t.alive = false
					t.pending = {}
					t.inside = u.index
					t.out_at = round_no + SWALLOW_ROUNDS
					bolts = bolts.filter(func(y: Dictionary) -> bool: return y.unit != t.index)
					_log("fall", t, "%s is swallowed by %s" % [t.name, u.name])
					break
		&"flow", &"flowon":
			var kind := FLOW_N + ((dir + 2) % 4 if card.also == &"flow" else dir)       # toward the Copy, or the way it faces
			for c in area(u, card, dir):
				if ground(c) == PLAIN and (unit_at(c) == null or not unit_at(c).statue):
					terrain[_at(c)] = kind
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[kind]], 0, c, c)


## What an announced attack does to every enemy Copy it struck.
func _also_struck(u: NxUnit, card: Dictionary, dir: int) -> void:
	for x: Array in _struck.duplicate():
		var t: NxUnit = x[0]
		var stood: Vector2i = x[1]
		if t.statue or t.side == u.side:
			continue
		match card.also:
			&"flarefall":
				if not t.alive:
					for d in DIRS:
						var o := unit_at(stood + d)
						if o != null and o.side != u.side and not o.statue:
							_damage(o, 1, _cause(u, card), &"skill")
			&"undertow":
				if ground(t.pos) == PLAIN:
					var least := 99
					var way := 0
					for d in 4:
						var n := 0
						while inside(t.pos + DIRS[d] * (n + 1)):
							n += 1
						if n < least:
							least = n
							way = d
					terrain[_at(t.pos)] = FLOW_N + way
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[FLOW_N + way]], 0, t.pos, t.pos)
			&"wallin":
				var on := (stood - _from).sign() if card.shape in BattleTerms.OUTWARD else DIRS[dir]
				var c := stood + on
				if inside(c) and ground(c) == PLAIN and unit_at(c) == null:
					terrain[_at(c)] = BLOCK
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, c, c)
			&"leech":
				if t.alive and t.pace > 0:
					t.pace -= 1
					u.pace += 1
					_log("ap", u, "%s steals 1 Movement from %s" % [u.name, t.name])
			&"harvest":
				u.pace += 1
				_log("ap", u, "%s: +1 Movement (%s)" % [u.name, card.name])
			&"slow":
				if t.alive:
					_hasten(t, -10)
			&"pilfer":
				if t.alive:
					_pilfer(u, t)
			&"reverse":
				if t.alive and _turns(t):
					_turn(t, (int(t.pending.dir) + 2) % 4)
			&"chain":
				var next: NxUnit = null
				for o in living(1 - u.side):
					if _struck.any(func(y: Array) -> bool: return y[0] == o):
						continue
					var far := absi(o.pos.x - stood.x) + absi(o.pos.y - stood.y)
					if far <= 2 and (next == null or far < absi(next.pos.x - stood.x) + absi(next.pos.y - stood.y)):
						next = o
				if next != null:
					_damage(next, 1, _cause(u, card), &"skill")
				return


func _change_places(a: NxUnit, b: NxUnit) -> void:
	var at := a.pos
	a.pos = b.pos
	b.pos = at
	_log("teleport", a, "", 0, b.pos, a.pos)
	_log("teleport", b, "", 0, a.pos, b.pos)
	_arrive(a)
	_arrive(b)


## What `u` has swallowed is free again when it has fallen.
func _set_all_free(u: NxUnit) -> void:
	for o in units.duplicate():
		if o.inside == u.index:
			_set_free(o)


## A swallowed Copy stands again, on the square of who swallowed it or beside it; without a free one it has fallen. It
## is a new unit; the old one stays off the board.
func _set_free(o: NxUnit) -> void:
	var at: Vector2i = units[o.inside].pos
	o.inside = -1
	for c: Vector2i in [at, at + DIRS[0], at + DIRS[1], at + DIRS[2], at + DIRS[3]]:
		if inside(c) and ground(c) != BLOCK and unit_at(c) == null:
			var u := o.clone()
			u.index = units.size()
			u.alive = true
			u.pos = c
			u.ap = 0
			units.append(u)
			_log("summon", u, "%s is free again" % u.name, 0, c, c)
			return
	var st := units[o.copy_of] if o.copy_of >= 0 else null
	if st != null and st.alive and st.next_copy == 0:
		st.next_copy = round_no + st.copy_rounds


## Damage first, then the fallen are gone, then the others are moved: the one furthest along goes first.
func _strike(u: NxUnit, card: Dictionary, dir: int) -> void:
	var targets: Array[NxUnit] = []
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t != null and t != u and not (card.also == &"pyre" and t.side == u.side):
			targets.append(t)
			if not _struck.any(func(x: Array) -> bool: return x[0] == t):      # a skill that holds has it already
				_struck.append([t, t.pos])
	_hits = maxi(1, int(card.get("hits", 1)))
	for t in targets:
		if t.side == u.side and t.traits.has(&"bodiless"):      # Bodiless: the own side's Copies do not hurt it
			continue
		var amount := _damage_to(u, card, t)
		if amount > 0:
			_damage(t, amount, _cause(u, card), &"skill")
	_hits = 1
	if int(card.push) < 0 and u.traits.has(&"grip"):       # Barbed Grip: what it pulls is hurt
		for t in targets:
			if t.alive and t.side != u.side:
				_damage(t, 1, "Barbed Grip of %s" % u.name, &"skill")
	var push := int(card.push)
	if push == 0:
		return
	var moves: Array = []                     # [a Copy or the square of a Block, the way it goes, its square]
	for c in area(u, card, dir):
		var t := unit_at(c)
		if (t == null or t == u or not t.alive) and (not inside(c) or ground(c) != BLOCK):
			continue
		var d := DIRS[dir]
		if card.shape in BattleTerms.OUTWARD:
			d = (c - origin(u, card, dir)).sign()
			if d.x != 0 and d.y != 0:         # on a diagonal: struck, not moved
				continue
		if push < 0:
			d = -d
		moves.append([t if t != null else c, d, c])
	moves.sort_custom(func(a, b): return _along(a[2], a[1]) > _along(b[2], b[1]))
	_pulling = push < 0                       # a pull moves no row: what stands between blocks
	for m in moves:
		if m[0] is NxUnit:
			_push(m[0], m[1], skill_push(u, card))
			if u.traits.has(&"pin") and card.get("first", false) and m[0].side != u.side and _along(m[0].pos - m[2], m[1]) < skill_push(u, card):
				_hold_one(m[0])
		else:
			_move_block(m[0], m[1])
	_pulling = false


## Changes places with the first Copy in the shape; a Flow carries both from their new squares.
func _swap(u: NxUnit, card: Dictionary, dir: int) -> void:
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t == null or t == u or _stands(t):
			continue
		var a := u.pos
		var b := t.pos
		u.pos = b
		t.pos = a
		_log("teleport", u, "", 0, a, b)
		_log("teleport", t, "", 0, b, a)
		_struck.append([t, b])
		_arrive(u)
		_arrive(t)
		_carry(u)
		_carry(t)
		if t.alive and t.side != u.side and int(card.damage) > 0:      # by its upgrades a swap hurts and shoves
			_damage(t, skill_damage(u, card), _cause(u, card), &"skill")
		if t.alive and u.alive and skill_push(u, card) > 0:
			_push(t, -DIRS[dir], skill_push(u, card))
		return


## How far a square lies along a direction.
func _along(c: Vector2i, d: Vector2i) -> int:
	return c.x * d.x + c.y * d.y


func _dash(u: NxUnit, card: Dictionary, dir: int) -> void:
	var start := u.pos
	_hits = maxi(1, int(card.get("hits", 1)))
	if card.also == &"through":               # over everyone in its way, onto the last free square
		var last := u.pos
		for c in area(u, card, dir):
			var t := unit_at(c)
			if t == null:
				last = c
				continue
			_struck.append([t, c])
			_damage(t, _damage_to(u, card, t), _cause(u, card), &"skill")
			if not t.alive:
				last = c
		if last != u.pos and u.alive:
			_enter(u, last, "dash")
		_hits = 1
		return
	for k in int(card.reach):
		var c := u.pos + DIRS[dir]
		if card.also == &"breach" and inside(c) and ground(c) == BLOCK:
			_lift_block(c)
			_log("terrain", null, "%s breaks a Block" % card.name, 0, c, c)
		if not inside(c) or ground(c) == BLOCK:
			break
		var t := unit_at(c)
		if t != null:
			_struck.append([t, c])
			var amount := _damage_to(u, card, t)
			if amount > 0:
				_damage(t, amount, _cause(u, card), &"skill")
			if t.alive and skill_push(u, card) > 0:
				_push(t, DIRS[dir], skill_push(u, card))
			if t.alive or card.also != &"onward":      # Rampage runs on over who falls
				break
		_enter(u, c, "dash")
		if not u.alive:
			break
	_hits = 1
	if card.also == &"back" and u.alive and u.pos != start and ground(start) != BLOCK and unit_at(start) == null:
		_enter(u, start, "dash")


# ---------------------------------------------------------------- moving and damage

## Moves a Copy square by square, as far as the way is free; nothing hurts on the way. What stands in the way of
## a push is pushed on (`_shove_on`): the whole row moves. A Statue stands, and a guarded Copy (Steadfast) too.
func _push(t: NxUnit, d: Vector2i, squares: int) -> void:
	if _stands(t) and not (t.statue and _statue_goes(t)):
		_log("hold", t, "%s stands" % t.name if t.statue or t.fast else "%s holds (Guard)" % t.name)
		return
	if t.statue:
		if not t.mould.statue_strides:
			squares = 1
		_carried[t.index] = true
	if t.traits.has(&"heavy") or (not t.pending.is_empty() and (t.traits.has(&"braced") or t.skills[t.pending.skill].also == &"dugin")):      # Heavy; Braced while its attack waits
		squares = mini(squares, 1)
	for k in squares:
		if not t.alive:
			return
		var c := t.pos + d
		if not inside(c) or ground(c) == BLOCK:
			return
		var other := unit_at(c)
		if other != null and (_pulling or not _shove_on(other, d) or unit_at(c) != null):
			return
		t.shoved = true
		_enter(t, c, "push")


## What stands in the way of a push is pushed on 1 square, and what stands behind it too: the whole row moves, as
## far as the edge, a Block or a Statue lets it. False when it could not move.
func _shove_on(o: NxUnit, d: Vector2i) -> bool:
	if not o.alive or (_stands(o) and not (o.statue and _statue_goes(o))):
		return false
	var c := o.pos + d
	if not inside(c) or ground(c) == BLOCK:
		return false
	var next := unit_at(c)
	if next != null and not _shove_on(next, d):
		return false
	if unit_at(c) != null:
		return false
	if o.statue:
		_carried[o.index] = true
	o.shoved = true
	_enter(o, c, "push")
	return o.pos != c - d


## Whether a Statue can be moved now: by the path of the Plinth of its monster, and by its own side alone.
## 1 square per action, or as far as the skill moves (Striding Plinth).
func _statue_goes(st: NxUnit) -> bool:
	if st.mould == null or not st.mould.statue_moves or _acting_side() != st.side:
		return false
	return st.mould.statue_strides or not _carried.has(st.index)


## The side that moves things now: that of the tamer whose skill acts, else that of the Copy whose skill acts, else
## that of the Copy whose turn it is.
func _acting_side() -> int:
	if _tamer_acting >= 0:
		return _tamer_acting
	if _by != null:
		return _by.side
	return active().side if active() != null else -1


## A push or a pull moves a Block: it is heavy and goes one square, whatever the skill says. A blocked way leaves
## it where it is. What it comes to stand on stays under it; a Flow carries it one square on, once.
func _move_block(c: Vector2i, d: Vector2i) -> void:
	if not inside(c) or ground(c) != BLOCK:
		return
	var to := _slide_block(c, d)
	var g: int = under.get(to, PLAIN)
	if to != c and g >= FLOW_N and g <= FLOW_W:
		_slide_block(to, DIRS[g - FLOW_N])


## One square for a Block; returns where it lies afterwards.
func _slide_block(c: Vector2i, d: Vector2i) -> Vector2i:
	var to := c + d
	if not inside(to) or ground(to) == BLOCK or unit_at(to) != null:
		return c
	var its_look: Variant = block_look.get(_at(c))
	_lift_block(c)
	if terrain[_at(to)] != PLAIN:
		under[to] = terrain[_at(to)]
	terrain[_at(to)] = BLOCK
	if its_look != null:                      # a Block keeps its look where it goes
		block_look[_at(to)] = its_look
	_log("terrain", null, "A Block is moved", 0, c, to)
	return to


## Takes a Block off its square: what lay under it lies there again.
func _lift_block(c: Vector2i) -> void:
	block_look.erase(_at(c))
	terrain[_at(c)] = under.get(c, PLAIN)
	under.erase(c)


## A Copy enters a square, by a step or by being moved; a Flow there carries it on.
func _enter(u: NxUnit, c: Vector2i, how := "move") -> void:
	var from := u.pos
	u.pos = c
	_log(how, u, "", 0, from, c)
	_arrive(u)
	_carry(u)


## A Copy has come onto a square, whoever moved it: who comes into the squares of a waiting attack of Metal (`riposte`)
## takes 1 (more by Barbs), once a turn.
func _arrive(u: NxUnit) -> void:
	if not u.alive or u.statue or u.cut == serial:
		return
	for o in units:
		if o.alive and o.side != u.side and not o.pending.is_empty() and o.skills[o.pending.skill].also == &"riposte" and u.pos in pending_area(o):
			u.cut = serial
			_damage(u, 1 + int(o.pending.get("barb", 0)), "%s of %s" % [o.skills[o.pending.skill].name, o.name], &"skill")
			return


## A Flow moves the Copy on it one square its way, once per action. It carries the Copy alone: no row moves,
## and a square that is not free (the edge, a Block, anyone on it) keeps it where it is.
func _carry(u: NxUnit) -> void:
	var g := ground(u.pos)
	if g < FLOW_N or g > FLOW_W or _carried.has(u.index) or not _flows(u):
		return
	_carried[u.index] = true
	var c := u.pos + DIRS[g - FLOW_N]
	if not inside(c) or ground(c) == BLOCK or unit_at(c) != null:
		return
	_log("flow", u, "%s is carried by a Flow" % u.name)
	u.shoved = true
	_enter(u, c, "push")


## Skills alone hurt (`kind` &"skill"). A Copy loses HP. A Statue takes one hit from an announced attack and
## nothing from anything else. A guarded Copy takes nothing. `kind` &"edge": what falls with the edge falls.
func _damage(t: NxUnit, amount: int, cause: String, kind: StringName = &"") -> void:
	if not t.alive:
		return
	var sure := kind == &"edge"
	if not sure:
		if kind != &"skill" or amount <= 0 or (t.statue and not _announced):
			return
		if not t.statue and ((round_no == 1 and t.traits.has(&"veil")) or (round_no == t.born and t.traits.has(&"veilcall"))):
			_log("damage", t, "%s: no damage (%s, Veil)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if t.guard > 0:
			_log("damage", t, "%s: no damage (%s, Guard)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if t.ward and not _pure:
			t.ward = false
			_log("damage", t, "%s: no damage (%s, Stone Skin)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if t.statue and units.any(func(o: NxUnit) -> bool: return o.alive and o.copy_of == t.index and not o.pending.is_empty() and o.pending.has("oath")):
			_log("hold", t, "%s takes no hit (Gate Oath)" % t.name)
			return
	if t.statue and not sure and t.mould.traits.has(&"bodyguard"):      # Bodyguard: an own Copy beside it falls for it
		for dir in BESIDE:
			var g := unit_at(t.pos + DIRS[dir])
			if g != null and g.alive and not g.statue and g.side == t.side:
				_log("hold", t, "%s: %s takes the hit (Bodyguard)" % [t.name, g.name])
				_damage(g, g.hp, "Bodyguard", &"edge")
				return
	var loss := t.hp if sure else (_hits if t.statue else amount)
	if not sure and not t.statue and not _pure:
		if (t.traits.has(&"steadfast") and _announced) or ((t.traits.has(&"evasive") or t.traits.has(&"heavy")) and not _announced):
			loss -= 1
		if not t.pending.is_empty() and (t.traits.has(&"braced") or t.skills[t.pending.skill].also == &"dugin"):
			loss -= 1
		if t.brace:
			loss -= 1
		loss = maxi(0, loss)
	loss = mini(loss, t.hp)
	t.hp -= loss
	if t.statue:
		_log("damage", t, "%s is hit (%s)%s" % [t.name, cause, "" if t.hp == 0 else ": it stands %d more" % t.hp], loss, t.pos, t.pos)
	else:
		_log("damage", t, "%s: %s (%s)" % [t.name, ("−%d HP" % loss) if loss > 0 else "no damage", cause], loss, t.pos, t.pos)
	if t.statue and loss > 0:
		_hit_statue = _hit_statue or (_by != null and _by.side != t.side)
		if tamers[t.side].passives.has(&"bond") and not sure:      # Bond: a hit by an announced attack gives one use more
			tamers[t.side].spent -= 1
			_log("tamer", null, "Bond: the tamer of side %d may use one more skill" % (t.side + 1))
	if t.hp > 0:
		return
	var grudge: String = ""
	if not sure and _by != null and _by.side != t.side and not t.pending.is_empty() and t.skills[t.pending.skill].also == &"grudge":
		grudge = t.skills[t.pending.skill].name
	t.alive = false
	t.pending = {}
	bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != t.index)      # its tamer's Bolt lapses with it
	_log("fall", t, "%s falls" % t.name)
	for o in units:                           # an attack that goes out from it (Runner) lapses with it
		if o.alive and int(o.pending.get("via", -1)) == t.index:
			_log("hold", o, "%s: %s lapses" % [o.name, o.skills[o.pending.skill].name])
			events[-1].kind = &"lapse"
			o.pending = {}
	if grudge != "":
		_damage(_by, 2, "%s of %s" % [grudge, t.name], &"skill")
	elif not sure and not t.statue and _by != null and _by.side != t.side and t.traits.has(&"sting"):
		_damage(_by, 1, "Last Sting of %s" % t.name, &"skill")
	_catch_on_fall(t)
	_set_all_free(t)
	if t.statue or t.copy_of < 0 or not units[t.copy_of].alive:
		return
	var st := units[t.copy_of]
	st.lost += 1
	st.graves.append(t.pos)
	if st.next_copy == 0:                     # its Statue calls the next one
		st.next_copy = round_no + st.copy_rounds
	if st.mould.traits.has(&"ashes"):
		for o in units:
			if o.alive and o.copy_of == st.index:
				o.boost += 1
				_log("ap", o, "%s: 1 AP more in its next turn (Ashes)" % o.name)


## The side whose last Statue fell has lost; Copies do not count.
func _check_over() -> bool:
	if over:
		return true
	if endless:
		return false
	var a := statues_of(0).size()
	var b := statues_of(1).size()
	if a > 0 and b > 0:
		return false
	over = true
	winner = 2 if a == 0 and b == 0 else (0 if b == 0 else 1)
	_log("over", null, "Draw" if winner == 2 else "Side %d wins" % (winner + 1))
	return true


# ---------------------------------------------------------------- the show board

## Sets a Copy of the monster `m` for `side` on the free square `c`, without a Statue; it takes a turn in the
## round that is running. Null when the square is not free.
func put_copy(side: int, m: NxUnit, c: Vector2i) -> NxUnit:
	if not inside(c) or ground(c) == BLOCK or unit_at(c) != null:
		return null
	var n := 1
	for o in units:
		if not o.statue and o.side == side and o.species == m.species:
			n += 1
	var u := m.clone()
	u.index = units.size()
	u.side = side
	u.slot = 100 + units.size()
	u.name = "%s %d" % [m.name, n]
	u.pos = c
	u.max_hp = copy_hp(m)
	u.hp = u.max_hp
	u.ap = 0
	u.pace = u.movement
	units.append(u)
	_log("summon", u, "%s stands" % u.name, 0, c, c)
	if active() == null:
		_next_round()
	else:
		queue.append(u.index)
	return u


## Sets a Statue of the monster `m` for `side` on the free square `c`. It calls no Copy. Null when the square is
## not free.
func put_statue(side: int, m: NxUnit, c: Vector2i) -> NxUnit:
	if not inside(c) or ground(c) == BLOCK or unit_at(c) != null:
		return null
	_mould(m, side)
	var st := _raise_statue(side, statues_of(side).size(), m, c)
	_log("summon", st, "%s stands" % st.name, 0, c, c)
	return st


## Lays `kind` of ground on `c`; a Block in the look `element` (the look of the board without one), and only
## where nothing stands.
func put_ground(c: Vector2i, kind: int, element: StringName = &"") -> bool:
	if not inside(c) or (kind == BLOCK and unit_at(c) != null):
		return false
	terrain[_at(c)] = kind
	under.erase(c)
	block_look.erase(_at(c))
	if kind == BLOCK and element != &"" and element != board_look:
		block_look[_at(c)] = element
	return true


## Takes what stands on `c` off the board; where nothing stands, what lies there. False when the square is bare.
func take(c: Vector2i) -> bool:
	var u := unit_at(c) if inside(c) else null
	if u == null:
		return inside(c) and ground(c) != PLAIN and put_ground(c, PLAIN)
	var acting := active() == u
	u.alive = false
	u.pending = {}
	bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != u.index)
	_log("fall", u, "%s is taken off the board" % u.name)
	if acting:
		_advance()
	return true


func _log(type: String, u: NxUnit, text: String, amount := 0, from := Vector2i.ZERO, to := Vector2i.ZERO) -> void:
	events.append({type = type, unit = (u.index if u != null else -1), text = text, amount = amount, from = from, to = to})
