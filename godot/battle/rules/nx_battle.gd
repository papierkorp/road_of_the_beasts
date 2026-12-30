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
const BLOCKS := 3
const FLOWS := 3
const SMALL_BOARD := 2
## The order in which a Statue looks for the square of a Copy beside it: north, west, south, east (`DIRS`).
const BESIDE: Array[int] = [0, 3, 2, 1]
## The Speed First Move of a tamer adds to its Copies.
const FIRST_MOVE := 10
## One step of Speed: what a skill that hastens or slows changes for the next round, at most two of them at once.
const HASTE_MOST := 20
## A swallowed Copy comes back after so many rounds at the latest.
const SWALLOW_ROUNDS := 3
## The most HP the attack of Wood gives a Copy.
const SAP_MOST := 2
## The masteries with which the first skill of the Kin costs nothing.
const FREE_FIRST: Array[StringName] = [&"strongarm", &"pack2", &"flicker"]
## The AP Reserve keeps for the next turn at most.
const RESERVE_MOST := 4
## The most squares Jostle pushes, without and with Thick Swarm.
const PACK_MOST: Array[int] = [3, 5]
## How far the second square of Thunder lies from its shape at most.
const FORK_REACH := 2
## No square: a skill that takes none, or one not chosen yet.
const NOWHERE := Vector2i(-1, -1)
## Default Power taken by an announced attack, fixed Power taken by a Kin Strike and the cost of a fallen Copy.
const HIT_POWER := 1
const EXPOSED_POWER := 1
static var FALL_POWER := 1
## The most damage one blow at once deals.
const AT_ONCE_MOST := 1
## The damage of every Strike and every own attack at once before any upgrade; changed by `tools/sim.gd` alone.
static var BLOW := 1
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
var tamers: Array[Dictionary] = []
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
## So many fallen Statues lose a side the battle; 0, or more than it has: all of them.
var fallen_lose := 0
## Every Statue that has fallen: its side and the round.
var statue_falls: Array[Vector2i] = []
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
## The hits the attack that acts now deals to a Statue: each after the first takes 1 Power more.
var _hits := 1
## The blow that falls now may deal more than `AT_ONCE_MOST`.
var _uncapped := false
## The most the blow that falls now deals at once (`_blow`); `_damage` sets it back.
var _most := AT_ONCE_MOST
## A copy to think ahead with (`clone`): it writes no events.
var _quiet := false
## What a quiet battle has as its one event, for what is written on the last one.
static var _UNHEARD := {}
var _rng: RandomNumberGenerator = null


func _init(blank := false) -> void:
	if not blank:
		tamers = [new_tamer(), new_tamer()]
		_rng = RandomNumberGenerator.new()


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
	st.max_hp = maxi(1, m.power)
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


## Sets the first Statue of `placing` on `c`; after the last one every Statue calls its Copies.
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
				if k < st.copies:
					_call_copy(st)
	return true


## The living Copies of a Statue.
func copies_of(st: NxUnit) -> int:
	var n := 0
	for u in units:
		if (u.alive or u.inside >= 0) and u.copy_of == st.index:      # a swallowed one still counts
			n += 1
	return n


## A swallowed Copy still belongs to its Statue. A blocked or pending replacement does not.
func exposed(st: NxUnit) -> bool:
	return st.statue and st.alive and copies_of(st) == 0


## A Statue calls a Copy of its monster onto the first free square beside it, north, west, south, east. False
## while none of the four is free: then no Copy comes. Far Call: onto the free square within 2 steps that lies
## nearest to an enemy Statue. Brood: onto the square where one of its Copies fell, if it is free. `now`: the Copy takes a turn at the end of the round that is running (Last Call).
func _call_copy(st: NxUnit, now := false, at := NOWHERE) -> bool:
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
	if at != NOWHERE:                         # onto the square a skill names (Wind Sown, Mound Builders)
		best = at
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
	u.hp = u.max_hp
	u.ap = 0
	u.pace = 0
	u.fresh = u.traits.has(&"freshcall")
	u.grown = st.grown                        # Overgrowth
	u.born = maxi(1, round_no)
	_body_called(u)
	if st.ashes:
		st.ashes = false
		u.boost += 1
	units.append(u)
	_log("summon", u, "%s calls %s" % [st.name, u.name], 0, best, best)
	if now:
		queue.append(u.index)
	return true


## A copy that goes on by itself. `quiet`: it writes no `events`, for who only wants to know where it leads (the AI).
## `into`: a battle nobody needs any more, which becomes the copy; making a new one takes most of the time of a copy.
func clone(quiet := false, into: NxBattle = null) -> NxBattle:
	var b := into
	if b == null:
		b = NxBattle.new(true)
	else:
		b._forget_action()
		b.events.clear()
	b._quiet = quiet
	if quiet:
		b.events.append(_UNHEARD)
	b.terrain = terrain.duplicate()
	b.under = under.duplicate()
	b.aiming = aiming
	b._still = _still
	b.board_look = board_look
	b.block_look = block_look.duplicate()
	if b.units.size() > units.size():
		b.units.resize(units.size())
	for k in units.size():
		if k < b.units.size():
			units[k].copy_to(b.units[k])
		else:
			b.units.append(units[k].clone())
	b.round_no = round_no
	b.queue = queue.duplicate()
	b.turn = turn
	b.serial = serial
	b.tamers.clear()
	for t in tamers:
		var copy := t.duplicate()
		copy.used = t.used.duplicate()
		b.tamers.append(copy)
	b.quick = quick
	b.edge_falls = edge_falls
	b.fallen_lose = fallen_lose
	b.statue_falls = statue_falls.duplicate()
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


## What belongs to the action that is running, as in a new battle.
func _forget_action() -> void:
	_tamer_acting = -1
	_announced = false
	_carried = {}
	_by = null
	_by_card = &""
	_from = Vector2i.ZERO
	_struck = []
	_broken = 0
	_pure = false
	_hit_statue = false
	_pulling = false
	_hits = 1
	_uncapped = false


## Round 1 begins; a Statue that found no square for a Copy calls it then.
func start() -> void:
	for st in units:
		if st.statue:
			st.next_copy = 1 if copies_of(st) < st.copies else 0      # one found no square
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
		if u.pos == c and u.alive:            # few stand there: the square first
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
	return maxi(1, u.speed + u.haste + _body_speed(u) + (FIRST_MOVE if tamers[u.side].passives.has(&"first") else 0))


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
	_body_round()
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
	u.pace = maxi(0, u.movement + u.pace_next)
	u.pace_next = 0
	u.used.clear()
	u.stepped = false
	u.walked = 0
	u.stride = 0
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
	u.mauled = false
	u.brace = false
	for what: StringName in BODY_TURN:
		u.gained.erase(what)
	if u.shoved and u.traits.has(&"stubborn"):          # Stubborn: moved since its last turn began
		u.boost += 1
	if u.shoved and u.traits.has(&"supple"):
		u.boost += 2
		u.pace += 2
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
		_body_attacked(u)
		_echo(u, p)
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
	_digest(u)
	if u.fresh:
		u.fresh = false
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Fresh Call)" % u.name)
	if round_no == 1 and tamers[u.side].passives.has(&"head"):
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Head Start)" % u.name)
	_body_begins(u)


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
		done.boost += mini(RESERVE_MOST, done.ap)
	if done != null and done.alive:
		_body_ended(done)
	if done != null and done.alive and done.burning > 0:      # Burn Out
		done.burning -= 1
		if done.burning == 0:
			_damage(done, done.hp, "Burn Out", &"edge")
	if turn < queue.size() and again == queue[turn] and units[again].alive and not units[again].pending.has("echo"):
		again = -1                              # Again!: the same Copy takes another turn at once
		_log("round", null, "%s acts again" % units[queue[turn]].name)
		_begin_turn()
		return
	again = -1
	if turn == 0 and done != null and done.alive and done.traits.has(&"firstblow"):      # First Blow
		queue.append(done.index)
		_log("round", null, "%s has another turn at the end of the round (First Blow)" % done.name)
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

## What a step of the active Copy costs in AP. A step is paid with 1 Movement while the Copy has any left in this turn, then
## with 1 AP. The second square of a Long Stride, the step of Fly-by and one after who it has pushed (Pursuit) are free.
## A step away from beside an enemy with Suction costs 1 more.
func step_cost(dir := -1) -> int:
	return _step_price(dir) - step_movement(dir)


## The Movement the next step takes: as much of its price as there is left.
func step_movement(dir := -1) -> int:
	var u := active()
	return mini(_step_price(dir), maxi(0, u.pace))


func _step_price(dir: int) -> int:
	var u := active()
	if u.free_steps > 0 or u.stride > 0 or (dir >= 0 and dir == u.chase):
		return 0
	if _step_free(u):
		return 0
	if dir >= 0 and u.traits.has(&"ghoststep") and step_square(dir) != u.pos + DIRS[dir]:
		return 0
	for o in units:
		if o.alive and not o.statue and o.side != u.side and o.traits.has(&"suction"):
			var off := (o.pos - u.pos).abs()
			if off.x + off.y == 1 or (o.traits.has(&"widesuction") and maxi(off.x, off.y) == 1):
				return 3 if o.traits.has(&"widesuction") else 2
	return 1


## The square a step of the active Copy leads to: the next one, or with Bodiless and Aloft the one behind who stands there.
func step_square(dir: int) -> Vector2i:
	var u := active()
	var c := u.pos + DIRS[dir]
	return c + DIRS[dir] if (u.traits.has(&"bodiless") or u.traits.has(&"aloft")) and inside(c) and unit_at(c) != null else c


func can_step(dir: int) -> bool:
	var u := active()
	var c := step_square(dir)
	if aiming or (not u.pending.is_empty() and not u.delayed and u.free_steps <= 0):      # it has announced and has had its step (Ebb)
		return false
	return not over and u.held != 2 and u.ap >= step_cost(dir) and inside(c) and ((ground(c) != BLOCK and unit_at(c) == null) or _treads(u, c, DIRS[dir]))


func step(dir: int) -> bool:
	if not can_step(dir):
		return false
	var u := active()
	var chased := dir == u.chase
	var gratis := _step_free(u)               # its body gives it: no other free step is used up
	var paid := u.stride <= 0 and not chased and u.free_steps <= 0 and not gratis
	var paying := [step_cost(dir), step_movement(dir)]
	u.ap -= paying[0]
	u.pace -= paying[1]
	if gratis and u.pending.is_empty():
		pass
	elif chased:
		u.chases -= 1
		if u.chases <= 0:
			u.chase = -1
	elif u.stride <= 0 and u.free_steps > 0:
		u.free_steps -= 1
	if not paid:
		u.stride = maxi(0, u.stride - 1)
	else:                                     # one payment: three squares with Long Stride, two with Aloft
		u.stride = 2 if u.traits.has(&"stride") else int(u.traits.has(&"aloft"))
	u.stepped = true
	u.walked += 1
	_carried.clear()
	var left := u.pos
	var to := step_square(dir)
	var passed := unit_at(left + DIRS[dir]) if to != left + DIRS[dir] else null
	_tread(u, to, DIRS[dir])
	if unit_at(to) == null and ground(to) != BLOCK:
		if _cut_leaving(u, to):                   # Impale has felled it
			_after_action()
			return true
		if u.traits.has(&"flowstep"):
			_carried[u.index] = true
		_enter(u, to, "move")
	if passed != null and u.traits.has(&"ghoststep") and not passed.statue and passed.side != u.side:
		_hold_one(passed)
		_pilfer(u, passed)
	_body_stepped(u, left, dir)
	if u.gripped >= 0:                        # Drag: who it has taken hold of comes along, step by step
		var o := units[u.gripped]
		u.gripped = -1
		if u.alive and u.pos != left and o.alive and not _stands(o) and absi(o.pos.x - left.x) + absi(o.pos.y - left.y) == 1 and unit_at(left) == null and ground(left) != BLOCK:
			o.shoved = true
			_enter(o, left, "push")
			u.gripped = o.index
			if u.traits.has(&"deadweight") and o.side != u.side:
				_hold_one(o)
				_damage(o, 1, "Dead Weight of %s" % u.name, &"skill")
	if not u.pending.is_empty() and not u.delayed:              # the last step after an announcement ends the turn
		if u.alive and not over and range(4).any(func(d: int) -> bool: return can_step(d)):
			return true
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
	if u.skills[i].get("first", false) and FREE_FIRST.any(func(id: StringName) -> bool: return u.traits.has(id)):
		return 0
	if u.skills[i].get("special", false) and (u.traits.has(&"highflight") or u.traits.has(&"manyrunners")):
		return 0
	if u.skills[i].get("kin", false) and u.traits.has(&"deeproots"):
		return maxi(1, cost - 1)
	if u.skills[i].also == &"patient" and not u.stepped:
		return maxi(1, cost - 1)
	if u.skills[i].also == &"twice" and u.used.count(i) == 1:
		return 0
	if u.skills[i].also in [&"chased", &"strider"]:
		return _own_cost(u, u.skills[i])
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
			or (u.traits.has(&"highflight") and card.get("special", false)) or (u.traits.has(&"restless") and card.get("own", false))
	if u.used.count(i) >= (2 if twice else 1) or uses_left(u, card) == 0:
		return false
	if (card.also in BattleTerms.PICK_ALSO or card.kind in [&"burrow", &"walk"]) and picks(u, card, 0).is_empty():
		return false
	match card.kind:
		&"runner": return not picks(u, card, 0).is_empty()
		&"join": return not picks(u, card, 0).is_empty()
		&"split":
			var st := _statue_of(u)
			return not u.sprout and (u.copy_of < 0 or st != null and st.hp > FALL_POWER) and _split_square(u).x >= 0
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
	if int(card.get("uses", 0)) <= 0 or u.copy_of < 0 or (card.get("special", false) and (u.traits.has(&"shieldwall") or u.traits.has(&"phase"))):
		return -1
	return maxi(0, int(card.uses) - units[u.copy_of].spent.count(card.id))


## The standing Statue of a Copy, or null.
func _statue_of(u: NxUnit) -> NxUnit:
	return units[u.copy_of] if u.copy_of >= 0 and units[u.copy_of].alive else null


## Nothing moves it now: a Statue, a guarded Copy by the upgrade of Guard, one that stands fast. Who takes no damage can
## always be moved, but for that Guard.
func _stands(t: NxUnit) -> bool:
	return t.statue or t.guard == 2 or (_rooted(t) and not takes_none(t))


## It has something by which nothing would move it.
func _rooted(t: NxUnit) -> bool:
	return t.fast or t.traits.has(&"heavy") or (t.traits.has(&"bouldered") and _by_block(t))


## Whether skills, all or those of one kind, deal this Copy no damage at the moment. Cover against a single blow is none.
func takes_none(t: NxUnit) -> bool:
	return t.guard > 0 or _veiled(t) or t.traits.has(&"steadfast") or t.traits.has(&"evasive") or _unhurt(t)


## Whether it can be moved only because it takes no damage.
func unrooted(t: NxUnit) -> bool:
	return not t.statue and _rooted(t) and not _stands(t)


func _veiled(t: NxUnit) -> bool:
	return (round_no == 1 and t.traits.has(&"veil")) or (round_no == t.born and t.traits.has(&"veilcall"))


## The squares of which a skill of `u` that faces `dir` takes one, as its side chooses; empty: it has no such choice. The
## first is taken when nobody chooses.
func picks(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	match card.kind:
		&"burrow", &"walk":
			return _trick_picks(u, card)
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
							if inside(c) and c != at and not taken.has(c) and taken.any(func(o: Vector2i) -> bool: return absi(o.x - x) + absi(o.y - y) <= FORK_REACH + (1 if u.traits.has(&"farfork") else 0)):
								out.append(c)
				&"cover", &"cover2":
					for d in DIRS:
						if _bare(u.pos + d):
							out.append(u.pos + d)
				_: out = _own_picks(u, card, dir)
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
	_own_settled(u, card, dir, at, out)
	if card.also in [&"gap", &"fork", &"lob", &"lobany", &"geyser"]:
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
	if card.also == &"strider":
		u.pace -= mini(u.pace, int(card.cost))
	u.used.append(i)
	if int(card.get("uses", 0)) > 0 and u.copy_of >= 0:
		units[u.copy_of].spent.append(card.id)
	_carried.clear()
	u.stride = 0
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
		var free := (u.ebbing if card.get("elem", false) else (1 if card.get("twists", []).has(&"afterstep") else 0)) + _body_announces(u)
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
			u.pace_next += 1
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
		elif card.kind in BattleTerms.TRICK_KINDS:
			_trick_at(u, card, at)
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
	_own_announced(u, card, dir, at)
	_trick_announced(u, card, dir)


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
				if t.side != u.side:
					_damage(t, 1, "%s of %s" % [BattleTerms.TRAITS[&"burstout"][0], u.name], &"skill")
				_push(t, d, 2)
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
	if u.copy_of >= 0 and _statue_of(u) == null:
		return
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
		o.pace_next = 0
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
				_give_pace(o, by)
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
				if o.alive and o.copy_of == st.index and o.boost < 1:      # 1 at most, however many threaten it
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
					_uncapped = true                    # it was announced and all could see it
					_apply(m, attack, p.dir)            # at once and unanswered: on Copies only, a Statue takes no hit
					_uncapped = false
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
	var steps := (u.grown if card.get("own", false) or card.also == &"spreads" else 0) + int(card.get("larger", 0))
	if card.get("elem", false):
		steps += u.bloomed + int(card.get("swell", u.stoked)) + (2 if u.hp == 1 and u.traits.has(&"emberlarge") else 0)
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
	if card.also == &"steady":
		steps += int(card.wider) if card.has("wider") else int(u.walked == 0)
	var rush: bool = u.traits.has(&"runup") and card.kind in [&"dash", &"leap"]
	if (steps == 0 and not rush) or card.has("wide"):         # it is made wider once
		return card
	var c := card.duplicate()
	c.reach += (3 if u.traits.has(&"fullrun") else 1) if rush else 0
	c.wide = true
	for k in steps:
		if c.kind == &"dash" or c.kind == &"leap":
			c.reach += 1
		elif BattleTerms.SHAPE_NEXT.has(c.shape):
			c.shape = BattleTerms.SHAPE_NEXT[c.shape]
		else:
			c.base = c.get("base", c.damage)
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
	if card.also == &"moat" and _statue_of(u) != null:
		return _statue_of(u).pos
	if not card.kind in BattleTerms.FROM_BODY:        # Runner
		var via := int(card.get("via", -1 if card.has("root") else u.via))
		if via >= 0 and units[via].alive:
			return units[via].pos
	if u.copy_of < 0 or not units[u.copy_of].alive:
		return here
	var st := units[u.copy_of].pos
	if card.also in [&"gate", &"gate2"]:
		return st
	if card.also == &"either":
		if card.has("root"):                      # settled as it was announced
			return st if card.root else here
		var enemy := func(c: Vector2i) -> bool: return unit_at(c) != null and unit_at(c).side != u.side
		var wide := widened(u, card)
		return st if not _cells(here, wide, dir).any(enemy) and _cells(st, wide, dir).any(enemy) else here
	if u.traits.has(&"tigerpounce") and card.kind == &"surge" and card.also != &"either":
		return _leap_square(u, here, dir)
	if card.also == &"drift" and card.kind == &"surge":      # from where it will be carried to
		var on := here + DIRS[dir]
		return on if inside(on) and ground(on) != BLOCK and unit_at(on) == null else here
	if card.also == &"stoop":
		return _landing(here, dir, int(card.reach))
	if u.traits.has(&"roots") and (not u.rooted or u.traits.has(&"deeproots")) and card.get("kin", false):
		var foe := func(c: Vector2i) -> bool:
			var t := unit_at(c)
			return t != null and t.side != u.side and (not t.statue or card.get("strike", false) and exposed(t))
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
	if _swept(u) and _open(c) and _open(c + DIRS[g - FLOW_N]):
		return c + DIRS[g - FLOW_N]
	return c if inside(c) and ground(c) != BLOCK and unit_at(c) == null else u.pos


## Whether a Flow carries this Copy.
func _flows(u: NxUnit) -> bool:
	return u.alive and not _stands(u) and not [&"sure", &"flowfed", &"aloft"].any(func(id: StringName) -> bool: return u.traits.has(id))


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
	if card.has("cells"):                     # it acts now: what it held as it began
		return card.cells
	if card.kind in BattleTerms.SELF_KINDS:
		return [u.pos]
	if card.kind == &"tide":                  # every Flow of the board
		for at in terrain.size():
			if terrain[at] >= FLOW_N and terrain[at] <= FLOW_W:
				out.append(Vector2i(at % SIZE, at / SIZE))
		return out
	if card.kind in BattleTerms.TRICK_BARE:
		return _trick_area(u, card, dir)
	card = widened(u, card)
	if card.also in OWN_AREAS:
		return _own_area(u, card, dir)
	if card.kind in BattleTerms.BOARD_KINDS or card.also in [&"ray", &"cloud", &"cloud2", &"gate2"]:
		return _board_area(u, card, dir)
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
	if card.get("twists", []).has(&"splash"):
		_splash(area(u, card, dir), out)
	_ring_light(u, card, out)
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
		elif card.kind in BattleTerms.TRICK_KINDS and at != NOWHERE:
			b._trick_at(u, card, at)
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
	u.ap -= 0 if aiming else cost_of(u, i)
	if not u.alive:
		return b
	b._apply(u, card, dir)
	b._announced = false
	return b


## The damage a skill of `u` deals to a Copy (what acts at once is held to `AT_ONCE_MOST` as it strikes). A Statue loses
## Power instead.
func skill_damage(u: NxUnit, card: Dictionary) -> int:
	card = widened(u, card)
	var d := int(card.damage)
	if d <= 0:
		return d
	if u.traits.has(&"wrath") and u.copy_of >= 0 and units[u.copy_of].alive and threatened(units[u.copy_of]):      # Wrath: its Statue is in an enemy's attack
		d += 2
	if card.also == &"embers" and u.copy_of >= 0:
		d += mini(1, units[u.copy_of].lost)
	if card.also == &"ripe":
		d += mini(2, u.idle)
	elif card.also == &"momentum":
		d += int(card.more) if card.has("more") else (1 if u.walked >= 2 else 0)
	elif card.also == &"shatter":
		d += mini(2, _broken)
	if (card.kind == &"dash" or card.kind == &"leap") and u.traits.has(&"fullrun"):
		d += 2
	return d


## The most a skill at once deals to a Copy: the Strike of a Kin and an own attack as much as their card says, every other
## `AT_ONCE_MOST`. What would make it more in the fight (a step wider, how the target stands, a passive) stays below that.
static func most(card: Dictionary) -> int:
	return maxi(AT_ONCE_MOST, int(card.get("base", card.damage))) if card.get("strike", false) or card.get("own", false) else AT_ONCE_MOST


## Whether nothing holds what a skill at once deals: its own thing, half of what is left.
static func past_cap(card: Dictionary) -> bool:
	return card.also in [&"halve", &"vise"]


## What a skill at once is good for by its card alone, wherever it stands: its damage as far as the cap lets it.
static func blow(card: Dictionary) -> int:
	return int(card.damage) if past_cap(card) else mini(int(card.damage), most(card))


## What a skill of `u` deals to `t`: more by what the skill does besides and by Blood Scent.
func _damage_to(u: NxUnit, card: Dictionary, t: NxUnit) -> int:
	var d := skill_damage(u, card)
	if t.statue:
		return d
	var hurt := t.hp < t.max_hp
	if d <= 0 and int(card.push) != 0 and t.side != u.side and not card.kind in [&"surge", &"leap"] and u.traits.has(&"fierce"):
		d = 1
	match card.also:
		&"waiting": d += 1 if not t.pending.is_empty() else 0
		&"held": d += 1 if t.held in [1, 2] and t.side != u.side else 0
		&"flank": d += 1 if living(u.side).any(func(o: NxUnit) -> bool: return o != u and o != t and _steps_apart(o, t) == 1) else 0
		&"corner": d += 1 if DIRS.any(func(w: Vector2i) -> bool: return not inside(t.pos + w) or ground(t.pos + w) == BLOCK or (unit_at(t.pos + w) != null and unit_at(t.pos + w).statue)) else 0
		&"wet": d += 1 if ground(t.pos) >= FLOW_N and ground(t.pos) <= FLOW_W else 0
		&"outpace": d += 1 if speed_of(t) < speed_of(u) else 0
		&"bigger": d += 1 if t.hp > u.hp else 0
		_: d = _hunted(u, card, t, d)
	if d > 0 and u.traits.has(&"jaws") and t.held in [1, 2] and t.side != u.side:
		d += 3
	if d > 0 and hurt and u.traits.has(&"bloodscent"):
		d *= 2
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


## The blow of a skill itself, held to what a skill at once may deal (`most`); what comes of it besides is not.
func _blow(t: NxUnit, amount: int, u: NxUnit, card: Dictionary) -> void:
	if t.statue and card.get("strike", false):
		if exposed(t):
			_damage(t, EXPOSED_POWER, "Exposed, " + _cause(u, card), &"exposed")
		return
	_most = amount if past_cap(card) else most(card)
	_damage(t, amount, _cause(u, card), &"skill")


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
	_hunts_after(u, card, dir, foes)
	if foes.is_empty() or not u.alive:
		return
	_body_moved_foe(u, foes)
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
			_damage(t, 1, "Entangle of %s" % u.name, &"skill")
		if int(card.push) > 0 and t.pos != stood and u.traits.has(&"pursuit"):
			if u.traits.has(&"longchase"):
				u.free_steps = maxi(u.free_steps, 3)
			else:
				u.chase = DIRS.find((t.pos - stood).sign())
				u.chases = 1
		if t.alive and int(card.push) != 0 and t.pos != stood and (u.traits.has(&"juggernaut") or (int(card.push) < 0 and u.traits.has(&"grip"))):
			_damage(t, 1, "%s of %s" % [BattleTerms.TRAITS[&"juggernaut" if u.traits.has(&"juggernaut") else &"grip"][0], u.name], &"skill")
	if not u.alive:
		return
	if u.traits.has(&"hunt") and foes.any(func(x: Array) -> bool: return not x[0].alive):
		u.ap = maxi(u.ap, u.max_ap)
		u.used.clear()
		_log("ap", u, "%s has all its AP and skills again (Hunt)" % u.name)
	if u.traits.has(&"flyby") and (not u.flown or u.traits.has(&"skydance")):
		u.flown = true
		u.free_steps += 2 if u.traits.has(&"skydance") else 1
	_trick_struck(u, card, foes)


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
	if card.kind != &"surge" or card.also in [&"firm", &"pyre", &"host", &"sail", &"stoop", &"guise"]:
		return
	t.pending.at = origin(t, card, t.pending.dir) + (Vector2i.ZERO if card.root else stood - t.pos)
	_log("hold", t, "%s: %s stays on its squares (Fixed Point)" % [t.name, card.name])


func _apply_skill(u: NxUnit, card: Dictionary, dir: int) -> void:
	card = widened(u, card)
	if card.also == &"drift" and card.kind == &"surge" and _from != u.pos and not card.has("at"):
		_carried[u.index] = true                # no Flow takes it off the square the attack goes out from
		_enter(u, _from, "push")
	var stood := u.alive                      # Moth Pyre acts as its Copy falls
	card = _own_begins(u, card, dir)
	if stood and not u.alive:                 # on its way it ran into an attack of Metal
		return
	if card.kind == &"surge" and u.alive and u.traits.has(&"tigerpounce") and _from == _leap_square(u, u.pos, dir) and _from != u.pos and not card.has("at") and int(card.get("via", -1)) < 0:
		_carried[u.index] = true                # the leap before its attack
		_enter(u, _from, "teleport")
	if card.kind == &"surge" or card.kind == &"leap":      # clear terrain before resolving movement and new terrain
		for c in area(u, card, dir):
			if ground(c) >= FLOW_N and ground(c) <= FLOW_W:
				put_ground(c, PLAIN)
				_log("terrain", null, "%s clears a Flow" % card.name, 0, c, c)
			elif ground(c) == BLOCK:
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
						_blow(unit_at(c), int(card.damage), u, card)
					continue
				if not block and card.shape == &"cup":       # a cup of Flows carries toward the square it stands around
					kind = FLOW_N + DIRS.find(centre - c)
				terrain[_at(c)] = kind
				_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[kind]], 0, c, c)
				var on := unit_at(c)
				if on != null and on.side != u.side and int(card.damage) > 0:      # by its upgrades it hurts who stands there
					_blow(on, int(card.damage), u, card)
		&"swap":
			_swap(u, card, dir)
		&"jump":
			var land := area(u, card, dir)
			if land.is_empty():
				_log("fail", u, "%s: no room to land" % card.name)
			else:
				_enter(u, land[0], "teleport")
				_land(u, card)
				_push_around(u, skill_push(u, card))
		&"rockburst":
			_burst_rock(u, card, dir)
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
				for o in _foes_beside(u):
					_damage(o, 1, "Overrun of %s" % u.name, &"skill")
				_push_around(u, 2)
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
					_cover(u)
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
					_blow(t, skill_damage(u, card), u, card)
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
		&"toll", &"slip", &"whirl", &"flight", &"wake", &"gate", &"swallow", &"gnaw", &"pool", &"snuff":
			_trick(u, card, dir)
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
			if t != null and t != u and not t.statue and not (t.side == u.side and u.traits.has(&"fairyring")):
				_damage(t, light_damage(card), _cause(u, card), &"skill")
				_ring_struck(u, t, c)
	if card.kind in [&"surge", &"leap"] and u.alive:
		_also(u, card, dir)
		_trick_acted(u, card, dir)
	for word: StringName in card.get("twists", []):
		if u.alive:
			_also(u, card.merged({also = word, twists = []}, true), dir)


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
			u.boost += 2
		&"block":
			for c in area(u, card, dir):
				if ground(c) == PLAIN and unit_at(c) == null:
					terrain[_at(c)] = BLOCK
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, c, c)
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
		&"home":
			var st: NxUnit = units[u.copy_of] if u.copy_of >= 0 else null
			if st == null or not st.alive:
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
				if t.alive and t.movement + t.pace_next > 0:
					t.pace_next -= 1
					_give_pace(u, 1)
					_log("ap", u, "%s steals 1 Movement from %s" % [u.name, t.name])
			&"harvest":
				_give_pace(u, 1)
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
		# Check cover before any Copy in the same shape can fall, regardless of square order.
		if t != null and t.statue and card.get("strike", false) and not exposed(t):
			continue
		if t != null and t != u and not (card.also == &"pyre" and t.side == u.side) and not _spares(u, card, t):
			targets.append(t)
			if not _struck.any(func(x: Array) -> bool: return x[0] == t):      # a skill that holds has it already
				_struck.append([t, t.pos])
	_hits = maxi(1, int(card.get("hits", 1)))
	for t in targets:
		if t.side == u.side and t.traits.has(&"bodiless"):      # Bodiless: the own side's Copies do not hurt it
			continue
		var amount := _damage_to(u, card, t)
		_hits = maxi(1, int(card.get("hits", 1))) + _pincer(u, card, t)
		if amount > 0:
			_blow(t, amount, u, card)
	_hits = 1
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
				if not m[0].statue:
					_damage(m[0], 1, "Pinned by %s" % u.name, &"skill")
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
			_blow(t, skill_damage(u, card), u, card)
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
			_blow(t, _damage_to(u, card, t), u, card)
			if not t.alive:
				last = c
		if last != u.pos and u.alive:
			_enter(u, last, "dash")
		_hits = 1
		return
	# A Strike that runs on over who fell must not find the Statue bare that this Copy guarded as it began.
	var bare: Array = units.filter(exposed)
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
			if amount > 0 and (not t.statue or not card.get("strike", false) or bare.has(t)):
				_blow(t, amount, u, card)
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
		_log("hold", t, "%s stands" % t.name if t.statue or t.guard != 2 else "%s holds (Guard)" % t.name)
		return
	if t.statue:
		squares = 1
		_carried[t.index] = true
	squares = _body_holds(t, squares)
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
		if _by != null and _by.side != t.side:
			_by.mauled = true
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


## Whether a Statue can be moved now: with the Plinth of its monster, by its own side alone, 1 square per action.
func _statue_goes(st: NxUnit) -> bool:
	if st.mould == null or not st.mould.statue_moves or _acting_side() != st.side:
		return false
	return not _carried.has(st.index)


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
	if how in ["move", "dash"]:
		_body_ran(u)
	_arrive(u)
	_carry(u)


## A Copy has come onto a square, whoever moved it: who comes into the squares of a waiting attack of Metal (`riposte`)
## takes 1 (more by Barbs), once a turn.
func _arrive(u: NxUnit) -> void:
	_snap(u)
	if not u.alive or u.statue or u.cut == serial:
		return
	for o in units:
		if o.alive and o.side != u.side and not o.pending.is_empty() and o.skills[o.pending.skill].also == &"riposte" and u.pos in pending_area(o):
			u.cut = serial
			_uncapped = true
			_damage(u, 1 + int(o.pending.get("barb", 0)), "%s of %s" % [o.skills[o.pending.skill].name, o.name], &"skill")
			_uncapped = false
			_after_cut(o, u)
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
	_body_flowed(u, DIRS[g - FLOW_N])
	_after_flow(u, c, DIRS[g - FLOW_N])


## A Copy loses HP. Announced attacks take their card's Power. A fallen Copy and a Strike on an exposed
## Statue take Power directly. The edge fells everything.
func _damage(t: NxUnit, amount: int, cause: String, kind: StringName = &"") -> void:
	var held_to := _most
	_most = AT_ONCE_MOST
	if not t.alive:
		return
	var sure := kind == &"edge" or kind == &"power" or kind == &"exposed"
	if not sure:
		if kind != &"skill" or amount <= 0 or (t.statue and not _announced):
			return
		if not t.statue and _veiled(t):
			_log("damage", t, "%s: no damage (%s, Veil)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if t.guard > 0:
			_log("damage", t, "%s: no damage (%s, Guard)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if not t.statue and not _pure and _unhurt(t):
			_log("damage", t, "%s: no damage (%s)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if t.ward and not _pure:
			t.ward = false
			_log("damage", t, "%s: no damage (%s, Stone Skin)" % [t.name, cause], 0, t.pos, t.pos)
			_body_warded(t)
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
	var loss := t.hp if kind == &"edge" else amount
	if t.statue and not sure:
		loss = maxi(HIT_POWER, _hits)
	elif not sure and not _announced and not _uncapped:
		loss = mini(loss, held_to)
	if not sure and not t.statue and not _pure:
		if t.brace:
			loss -= 2 if t.traits.has(&"monolith") else 1
		loss = _body_loss(t, maxi(0, loss))
	loss = mini(loss, t.hp)
	t.hp -= loss
	if t.statue:
		_log("damage", t, "%s: −%d Power (%s)%s" % [t.name, loss, cause, "" if t.hp == 0 else ", %d left" % t.hp], loss, t.pos, t.pos)
		if not _quiet:
			events[-1].kind = kind
	else:
		_log("damage", t, "%s: %s (%s)" % [t.name, ("−%d HP" % loss) if loss > 0 else "no damage", cause], loss, t.pos, t.pos)
	if t.statue and loss > 0 and kind != &"power" and kind != &"exposed":
		_hit_statue = _hit_statue or (_by != null and _by.side != t.side)
		if tamers[t.side].passives.has(&"bond") and not sure:      # Bond: a hit by an announced attack gives one use more
			tamers[t.side].spent -= 1
			_log("tamer", null, "Bond: the tamer of side %d may use one more skill" % (t.side + 1))
	if t.hp > 0:
		_body_hurt(t, loss)
	if t.hp > 0 or (not sure and _caught_by_thread(t)):
		return
	var waited := t.pending
	var grudge: String = ""
	if not sure and _by != null and _by.side != t.side and not t.pending.is_empty() and t.skills[t.pending.skill].also == &"grudge":
		grudge = t.skills[t.pending.skill].name
	t.alive = false
	t.pending = {}
	bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != t.index)      # its tamer's Bolt lapses with it
	_log("fall", t, "%s falls" % t.name)
	_lapse_via(t)
	if grudge != "":
		_damage(_by, 1, "%s of %s" % [grudge, t.name], &"skill")
	elif not sure and not t.statue and _by != null and _by.side != t.side and t.traits.has(&"sting"):
		_damage(_by, _by.hp, "Last Sting of %s" % t.name, &"edge")
	if not sure:
		_last_flame(t, waited)
	_catch_on_fall(t)
	_set_all_free(t)
	_body_fell(t)
	if t.statue:
		statue_falls.append(Vector2i(t.side, round_no))
		_vanish_copies(t)
		return
	if t.copy_of < 0 or not units[t.copy_of].alive:
		return
	var st := units[t.copy_of]
	if not t.sprout:                          # what came of a Split was paid for by the Copy that split
		_damage(st, FALL_POWER, "%s has fallen" % t.name, &"power")
		if not st.alive:
			return
	st.lost += 1
	st.graves.append(t.pos)
	if st.next_copy == 0:                     # its Statue calls the next one
		st.next_copy = round_no + st.copy_rounds
	if st.mould.traits.has(&"ashes"):
		var others := living(st.side).filter(func(o: NxUnit) -> bool: return o != t)
		st.ashes = others.is_empty()
		for o: NxUnit in others:
			if o.alive:
				o.boost += 1
				_log("ap", o, "%s: 1 AP more in its next turn (Ashes)" % o.name)


## Only Last Stand keeps Copies in play when their Statue falls.
func _vanish_copies(st: NxUnit) -> void:
	if st.mould != null and st.mould.traits.has(&"laststand"):
		return
	for u in units.duplicate():
		if u.copy_of != st.index or (not u.alive and u.inside < 0):
			continue
		u.inside = -1
		if not u.alive:
			continue
		u.alive = false
		u.pending = {}
		bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != u.index)
		_log("fall", u, "%s vanishes with its Statue" % u.name)
		_lapse_via(u)
		_set_all_free(u)


## An attack that goes out from `t` (Runner) lapses with it.
func _lapse_via(t: NxUnit) -> void:
	for o in units:
		if o.alive and int(o.pending.get("via", -1)) == t.index:
			_log("hold", o, "%s: %s lapses" % [o.name, o.skills[o.pending.skill].name])
			events[-1].kind = &"lapse"
			o.pending = {}


## Movement for this turn, or for its next one when it is not its turn.
func _give_pace(u: NxUnit, by: int) -> void:
	if u == active():
		u.pace += by
	else:
		u.pace_next += by


## Whether a blow does nothing to it: Steadfast against announced attacks, Evasive against skills at once, Braced while its
## own attack waits, Shut Tight beside its Statue.
func _unhurt(t: NxUnit) -> bool:
	return t.traits.has(&"steadfast" if _announced else &"evasive") or (t.traits.has(&"braced") and not t.pending.is_empty()) \
			or (t.traits.has(&"clamshut") and _at_statue(t))


## It takes no damage until its next turn begins.
func _cover(u: NxUnit) -> void:
	u.guard = maxi(u.guard, 1)


## A side has lost whose last Statue fell, or as many of them as `fallen_lose` says.
func _check_over() -> bool:
	if over:
		return true
	if endless:
		return false
	var a := _lost(0)
	var b := _lost(1)
	if not a and not b:
		return false
	over = true
	winner = 2 if a and b else (0 if b else 1)
	_log("over", null, "Draw" if winner == 2 else "Side %d wins" % (winner + 1))
	return true


func _lost(side: int) -> bool:
	if statues_of(side).is_empty():
		return true
	return fallen_lose > 0 and statue_falls.filter(func(f: Vector2i) -> bool: return f.x == side).size() >= fallen_lose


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
	u.hp = u.max_hp
	u.ap = 0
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
	if _quiet:
		return
	events.append({type = type, unit = (u.index if u != null else -1), text = text, amount = amount, from = from, to = to})


# ---------------------------------------------------------------- own skills that hunt Statues

## Own announced attacks that take other squares than their shape from their Copy (`_own_area`).
const OWN_AREAS: Array[StringName] = [&"column", &"river", &"conduct", &"shrapnel", &"host", &"twin", &"lob", &"lobany", &"geyser", &"guise", &"sail"]


## The AP an own attack costs now: 1 less after its Copy has moved an enemy Copy in this turn (`chased`); what Movement
## pays of it costs none (`strider`).
func _own_cost(u: NxUnit, card: Dictionary) -> int:
	if card.also == &"strider":
		return maxi(0, int(card.cost) - u.pace)
	return maxi(1, int(card.cost) - 1) if u.mauled else int(card.cost)


## The squares an own announced attack may be set on: a square so many steps away · a Flow · an enemy Copy.
func _own_picks(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not card.also in BattleTerms.PICK_ALSO:
		return out
	var at := origin(u, card, dir)
	for y in SIZE:
		for x in SIZE:
			var c := Vector2i(x, y)
			var far := absi(at.x - x) + absi(at.y - y)
			if not inside(c) or far > int(card.reach):
				continue
			var t := unit_at(c)
			match card.also:
				&"lob":
					if far == int(card.reach):
						out.append(c)
				&"lobany":
					if far >= 2:
						out.append(c)
				&"geyser":
					if ground(c) >= FLOW_N and ground(c) <= FLOW_W:
						out.append(c)
				&"guise":
					if t != null and not t.statue and t.side != u.side:
						out.append(c)
	return out


## What an own attack settles as it is announced (`settled`).
func _own_settled(u: NxUnit, card: Dictionary, dir: int, at: Vector2i, out: Dictionary) -> void:
	match card.also:
		&"steady": out.wider = int(u.walked == 0)
		&"guise":
			var chosen := picks(u, card, dir)
			if not chosen.is_empty():
				out.via = unit_at(at if chosen.has(at) else chosen[0]).index
	if card.also == &"omen" or card.get("twists", []).has(&"omen"):
		out.at = origin(u, card, dir)


## What an own attack does the moment it is announced; its twists after it.
func _own_announced(u: NxUnit, card: Dictionary, dir: int, at: Vector2i) -> void:
	if not u.pending.is_empty() and not card.has("cells"):      # not one of its twists
		card = pending_card(u)
	match card.also:
		&"reel", &"clutch":                    # who stands nearest first
			var held: Array[NxUnit] = []
			for c in area(u, card, dir):
				var t := unit_at(c)
				if t != null and not t.statue and t.side != u.side:
					held.append(t)
			held.sort_custom(func(x: NxUnit, y: NxUnit) -> bool: return _steps_apart(u, x) < _steps_apart(u, y))
			for t in held:
				if card.also == &"clutch":
					_hold_one(t)
				else:
					_pulling = true
					_push(t, -DIRS[dir], 1)
					_pulling = false
		&"nailed":
			if int(card.get("via", -1)) >= 0:
				_hold_one(units[card.via])
		&"shake":
			for d in DIRS:
				var t := unit_at(u.pos + d)
				if t != null and not t.statue and t.side != u.side:
					_push(t, d, 2)
	for word: StringName in card.get("twists", []):
		_as_announced(u, card.merged({also = word, twists = [], cells = area(u, card, dir)}, true), dir, at)


## The furthest free square within `reach` ahead of `from`, over everything; `from` itself when there is none.
func _landing(from: Vector2i, dir: int, reach: int) -> Vector2i:
	for k in range(reach, 0, -1):
		var c := from + DIRS[dir] * k
		if inside(c) and ground(c) != BLOCK and unit_at(c) == null:
			return c
	return from


## How many squares its Copy sails straight ahead before something stops it, as many as its shape is long at most.
func _sails(u: NxUnit, card: Dictionary, dir: int) -> int:
	var from := _acts_at(u, card)
	var n := 0
	for o: Vector2i in BattleTerms.SHAPES[card.shape]:
		var c := from + DIRS[dir] * o.x
		if o.x == n + 1 and inside(c) and ground(c) != BLOCK and unit_at(c) == null:
			n += 1
	return n


## The squares of an own attack of `OWN_AREAS`, each once.
func _own_area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from := origin(u, card, dir)
	var take := func(c: Vector2i) -> void:
		if inside(c) and not out.has(c):
			out.append(c)
	match card.also:
		&"column":                              # past Blocks and its own side, which count for nothing
			var left: int = BattleTerms.SHAPES[card.shape].size()
			var c := from + DIRS[dir]
			while left > 0 and inside(c):
				var t := unit_at(c)
				if t == null or t.side != u.side:
					take.call(c)
					left -= int(ground(c) != BLOCK)
				c += DIRS[dir]
		&"river":                               # a Flow counts for nothing and sends it on its way
			var left: int = BattleTerms.SHAPES[card.shape].size()
			var way := dir
			var c := from + DIRS[way]
			while left > 0 and inside(c) and not out.has(c):
				take.call(c)
				if ground(c) >= FLOW_N and ground(c) <= FLOW_W:
					way = ground(c) - FLOW_N
				else:
					left -= 1
				c += DIRS[way]
		&"conduct":                             # through everyone who stands side by side
			for c in _cells(from, card, dir):
				take.call(c)
			var k := 0
			while k < out.size():
				var t := unit_at(out[k])
				if t != null and t != u:
					for d in DIRS:
						var o := unit_at(t.pos + d)
						if o != null and o != u:
							take.call(o.pos)
				k += 1
		&"shrapnel":
			var cells := _cells(from, card, dir)
			for c in cells:
				take.call(c)
			for c in cells:
				if ground(c) == BLOCK:
					for d in DIRS:
						take.call(c + d)
		&"host":
			for o in units:
				if o.alive and not o.statue and o.side == u.side:
					for c in _cells(from if o == u else o.pos, card, dir):
						take.call(c)
		&"twin":
			for at: Vector2i in [from] + ([_statue_of(u).pos] if _statue_of(u) != null else []):
				for c in _cells(at, card, dir):
					take.call(c)
		&"lob", &"lobany", &"geyser":
			if card.has("pick"):
				var f := DIRS[dir]
				for c in _cells(from + f * int(card.pick.x) + Vector2i(-f.y, f.x) * int(card.pick.y), card, dir):
					take.call(c)
		&"guise":
			if int(card.get("via", -1)) >= 0:
				for c in _cells(from, card, dir):
					take.call(c)
		&"sail":
			var n := _sails(u, card, dir)
			var f := DIRS[dir]
			for o: Vector2i in BattleTerms.SHAPES[card.shape]:
				if o.x <= n:
					take.call(_acts_at(u, card) + f * o.x + Vector2i(-f.y, f.x) * o.y)
	return out


## An own attack begins to act: its squares are settled before a Block breaks or its Copy moves, then its Copy leaps
## (`stoop`) or sails.
func _own_begins(u: NxUnit, card: Dictionary, dir: int) -> Dictionary:
	if not card.kind in [&"surge", &"leap"] or not (card.also in OWN_AREAS or card.also == &"stoop" or not card.get("twists", []).is_empty()):
		return card
	var sails := _sails(u, card, dir) if card.also == &"sail" else 0
	card = card.merged({cells = area(u, card, dir)})
	if card.also == &"stoop" and _from != u.pos and int(card.get("via", -1)) < 0:
		_carried[u.index] = true                # no Flow takes it off the square the attack goes out from
		_enter(u, _from, "teleport")
	elif sails > 0:
		_enter(u, u.pos + DIRS[dir] * sails, "dash")
	return card


## One hit more to a Statue that another own Copy stands beside too (`pincer`).
func _pincer(u: NxUnit, card: Dictionary, t: NxUnit) -> int:
	return int(t.statue and card.get("twists", []).has(&"pincer") and living(u.side).any(func(o: NxUnit) -> bool: return o != u and _steps_apart(o, t) == 1))


## The 4 squares around each of `cells` that are not among them.
func _splash(cells: Array[Vector2i], out: Array[Vector2i]) -> void:
	for c in cells:
		for d in DIRS:
			if inside(c + d) and not cells.has(c + d) and not out.has(c + d):
				out.append(c + d)
# ---------------------------------------------------------------- own skills that hunt Copies (damage at once)

## The squares of a skill that takes them from the board: a line to the edge (`ray`) · around the own Copies (`cloud`)
## and the Statue (`cloud2`), or around Statue and Copy (`gate2`) · between its Copy and its Statue or another own Copy
## (`cord`) · every Flow (`flood`) · around the first Block ahead (`rockburst`).
func _board_area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from: Array[Vector2i] = []
	if card.also == &"ray":
		var c := origin(u, card, dir) + DIRS[dir]
		while inside(c):
			out.append(c)
			c += DIRS[dir]
	elif card.also in [&"cloud", &"cloud2", &"gate2"]:
		var st := _statue_of(u)
		if card.also == &"gate2":
			from.append(u.pos)
		else:
			for o in living(u.side):
				from.append(o.pos)
		if card.also != &"cloud" and st != null:
			from.append(st.pos)
		for at in from:
			for c in _cells(at, card, dir):
				if not out.has(c):
					out.append(c)
	elif card.kind == &"flood":
		for at in terrain.size():
			if terrain[at] >= FLOW_N and terrain[at] <= FLOW_W:
				out.append(Vector2i(at % SIZE, at / SIZE))
	elif card.kind == &"cord":
		for o in units:
			if o.alive and o != u and o.side == u.side and (not o.statue or o.index == u.copy_of):
				var way := o.pos - u.pos
				if way.x == 0 or way.y == 0 or (card.also == &"crossed" and absi(way.x) == absi(way.y)):
					for k in range(1, maxi(absi(way.x), absi(way.y))):
						if not out.has(u.pos + way.sign() * k):
							out.append(u.pos + way.sign() * k)
	elif card.kind == &"rockburst":
		var rock := _rock_ahead(u, card, dir)
		if rock != NOWHERE:
			for o: Vector2i in BattleTerms.SHAPES[&"circle"]:
				if inside(rock + o) and rock + o != u.pos:
					out.append(rock + o)
	return out


## The first Block within the reach of a skill; `NOWHERE` when there is none.
func _rock_ahead(u: NxUnit, card: Dictionary, dir: int) -> Vector2i:
	for k in range(1, int(card.reach) + 1):
		var c := u.pos + DIRS[dir] * k
		if inside(c) and ground(c) == BLOCK:
			return c
	return NOWHERE


## Whether a skill passes over `t` although it stands in its squares.
func _spares(u: NxUnit, card: Dictionary, t: NxUnit) -> bool:
	if card.kind in BattleTerms.BOARD_KINDS or card.also in [&"cloud", &"cloud2"]:
		return t.side == u.side
	return card.also == &"slower" and not t.statue and speed_of(t) > speed_of(u)


## The damage `d` of a skill, by where or how `t` stands.
func _hunted(u: NxUnit, card: Dictionary, t: NxUnit, d: int) -> int:
	match card.also:
		&"unseen": return d + (1 if not t.pending.is_empty() and not u.pos in pending_area(t) else 0)
		&"swept": return d + (1 if t.shoved else 0)
		&"giant": return d + clampi(t.hp - u.hp, 0, 3)
		&"halve", &"vise": return d - 1 + maxi(1, ceili(t.hp / 2.0))      # more damage comes on top of the half
		&"runs": return d + (mini(1, _squares_from(_from, u.pos)) if _by == u else 0)
		&"distant": return d + (1 if _squares_from(origin(u, card, 0), t.pos) >= 3 else 0)
		&"distant2": return d + maxi(0, _squares_from(origin(u, card, 0), t.pos) - 1)
		&"closed":
			var sides := 0
			for w in DIRS:
				var c := t.pos + w
				if c != u.pos and (not inside(c) or ground(c) == BLOCK or unit_at(c) != null):
					sides += 1
			return d + mini(1, sides)
	return d


static func _squares_from(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## A leap that hurts: every Copy on the 4 squares around where it lands.
func _land(u: NxUnit, card: Dictionary) -> void:
	if int(card.damage) <= 0:
		return
	for d in DIRS:
		var t := unit_at(u.pos + d)
		if u.alive and t != null and not t.statue:
			_struck.append([t, t.pos])
			_blow(t, _damage_to(u, card, t), u, card)


## The first Block ahead breaks and hurts every other Copy on the 8 squares around it; then it pushes them away from it.
func _burst_rock(u: NxUnit, card: Dictionary, dir: int) -> void:
	var rock := _rock_ahead(u, card, dir)
	if rock == NOWHERE:
		_log("fail", u, "%s: no Block ahead" % card.name)
		return
	var cells := area(u, card, dir)
	_lift_block(rock)
	_log("terrain", null, "%s breaks a Block" % card.name, 0, rock, rock)
	for c in cells:
		var t := unit_at(c)
		if t != null and not t.statue:
			_struck.append([t, c])
			_blow(t, _damage_to(u, card, t), u, card)
	if skill_push(u, card) > 0:
		for d in DIRS:
			var t := unit_at(rock + d)
			if t != null and t != u:
				_push(t, d, skill_push(u, card))


## What a skill at once does besides, once it has struck; `foes`: the enemy Copies it struck, [unit, its square] each.
func _hunts_after(u: NxUnit, card: Dictionary, dir: int, foes: Array) -> void:
	match card.also:
		&"spreads":
			for o in units:
				if o == u or (u.traits.has(&"overgrowth") and (o.index == u.copy_of or (o.copy_of == u.copy_of and u.copy_of >= 0))):
					o.grown += 1
		&"veer":
			if u.alive and not foes.is_empty():
				u.free_steps += 1
		&"home", &"homeward":
			if u.alive:
				_also(u, card.merged({also = &"home"}, true), dir)
				u.ward = u.ward or card.also == &"homeward"
		&"hold", &"mire", &"vise":
			for x: Array in foes:
				_hold_one(x[0])
		&"carries":
			for x: Array in foes:
				_carry(x[0])
		&"wallin", &"chain", &"swallow", &"undertow":
			_also(u, card, dir)
		&"wallall":
			for x: Array in foes:
				for d in DIRS:
					if x[0].alive and _bare(x[0].pos + d):
						terrain[_at(x[0].pos + d)] = BLOCK
						_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, x[0].pos + d, x[0].pos + d)
		&"chainall":
			for x: Array in foes:
				for o in living(1 - u.side):
					if _squares_from(o.pos, x[1]) <= 2 and not _struck.any(func(y: Array) -> bool: return y[0] == o):
						_damage(o, 1, _cause(u, card), &"skill")
		&"rubble":
			var fell := area(u, card, dir)
			for o in living(1 - u.side):
				if not fell.has(o.pos) and fell.any(func(c: Vector2i) -> bool: return _squares_from(c, o.pos) == 1):
					_damage(o, 1, _cause(u, card), &"skill")
		&"breed", &"breednow":
			var st := _statue_of(u)
			for x: Array in foes:
				if st != null and not x[0].alive and copies_of(st) < st.copies and _call_copy(st, card.also == &"breednow") and copies_of(st) >= st.copies:
					st.next_copy = 0
# ---------------------------------------------------------------- bodies: own skills that are no card

## What a body counts for one turn alone; what else stands in `NxUnit.gained` it keeps as long as it stands.
const BODY_TURN: Array[StringName] = [&"run", &"riptide"]
## The most HP a body gets by growing, by mourning and by the Flows of the board; the most AP by blows.
const GROWN_MOST := 3
const STRUCK_MOST := 2


## Counts `what`; false when the Copy has had the `most` of it.
func _gain(u: NxUnit, what: StringName, most: int) -> bool:
	if int(u.gained.get(what, 0)) >= most:
		return false
	u.gained[what] = int(u.gained.get(what, 0)) + 1
	return true


func _body_hp(u: NxUnit, by: int, why: StringName) -> void:
	u.max_hp += by
	u.hp += by
	_log("heal", u, "%s: +%d HP (%s)" % [u.name, by, BattleTerms.TRAITS[why][0]], by, u.pos, u.pos)


func _body_boost(u: NxUnit, by: int, why: StringName) -> void:
	u.boost += by
	_log("ap", u, "%s: %d AP more in its next turn (%s)" % [u.name, by, BattleTerms.TRAITS[why][0]])


func _foe_within(u: NxUnit, squares: int) -> bool:
	return units.any(func(o: NxUnit) -> bool: return o.alive and not o.statue and o.side != u.side and _steps_apart(o, u) <= squares)


func _own_beside(u: NxUnit) -> Array[NxUnit]:
	return living(u.side).filter(func(o: NxUnit) -> bool: return o != u and _steps_apart(o, u) == 1)


func _by_block(u: NxUnit) -> bool:
	return DIRS.any(func(d: Vector2i) -> bool: return inside(u.pos + d) and ground(u.pos + d) == BLOCK)


func _at_statue(u: NxUnit) -> bool:
	var st := _statue_of(u)
	return st != null and _steps_apart(u, st) <= (2 if u.traits.has(&"pearl2") else 1)


## The Flows on the board.
func _flow_count() -> int:
	var n := 0
	for g in terrain:
		n += int(g >= FLOW_N and g <= FLOW_W)
	return n


## No enemy Copy has had a turn in this round yet.
func _ahead(u: NxUnit) -> bool:
	return not queue.slice(0, turn).any(func(i: int) -> bool: return units[i].side != u.side)


## A Statue has called `u`.
func _body_called(u: NxUnit) -> void:
	var more := 0
	if u.traits.has(&"dowry"):
		more += mini(GROWN_MOST, _flow_count())
	if u.traits.has(&"mournall"):
		more += mini(GROWN_MOST, units.reduce(func(n: int, o: NxUnit) -> int: return n + o.lost, 0))
	if u.traits.has(&"oldmoss"):
		u.gained[&"overgrown"] = clampi(round_no - 1, 0, GROWN_MOST)
		more += u.gained[&"overgrown"]
	u.max_hp += more
	u.hp += more
	if u.traits.has(&"everhot"):
		u.stoked += 2
	if u.traits.has(&"eager"):
		u.boost += 2
	if u.traits.has(&"seedflight") and round_no > 0:
		u.pace_next += 2
	if u.traits.has(&"wellspring"):
		u.boost += 1
	if u.traits.has(&"plate"):
		u.ward = true


## A round begins and its Copies have come.
func _body_round() -> void:
	for u in units:
		if not u.alive or u.statue:
			continue
		if u.traits.has(&"plate"):
			u.ward = true
			if u.traits.has(&"plateshare"):
				for o in _own_beside(u):
					o.ward = true
		if u.traits.has(&"overgrown") and round_no > u.born and _gain(u, &"overgrown", GROWN_MOST):
			_body_hp(u, 1, &"overgrown")


## What a body adds to the Speed a Copy acts by, as the round begins.
func _body_speed(u: NxUnit) -> int:
	var more := 0
	if u.traits.has(&"chorus"):
		more += 5 * maxi(0, living(u.side).size() - 1)
	if u.traits.has(&"flowspeed"):
		more += mini(50, 10 * _flow_count())
	if u.traits.has(&"emberspeed") and u.hp == 1:
		more += 10
	if u.traits.has(&"tailfeathers") and u.pace > 0:
		more += 10
	return more


## The AP a body gives its Copy at the start of its turn by where it stands and by its HP.
func place_ap(u: NxUnit) -> int:
	var more := 0
	for id in u.traits:
		match id:
			&"pearl": more += int(_at_statue(u))
			&"choir": more += 2 * int(not _own_beside(u).is_empty())
			&"bloodup": more += 2 * int(_foe_within(u, 1))
			&"ambush": more += 2 * int(not _foe_within(u, 2))
			&"strongback": more += int(u.hp >= 3)
			&"greatbear": more += 2 * int(u.hp >= 6)
			&"oldidol": more += 2 * int(int(u.gained.get(&"overgrown", 0)) >= GROWN_MOST)
			&"flowfed": more += 2 * int(ground(u.pos) >= FLOW_N and ground(u.pos) <= FLOW_W)
	return more


## Its turn has begun: it has its AP, and now those of its body.
func _body_begins(u: NxUnit) -> void:
	var more := place_ap(u)
	var bloom: bool = u.traits.has(&"nightbloom") and round_no >= (2 if u.traits.has(&"earlydusk") else 3)
	more += int(bloom) * (2 if u.traits.has(&"earlydusk") else 1)
	if bloom and u.traits.has(&"nightdrift"):
		u.pace += 1
	if u.traits.has(&"lastember") and u.hp == 1:
		u.pace += 2
	if u.traits.has(&"carrion") and u.copy_of >= 0:
		var fallen := units[u.copy_of].lost
		if u.traits.has(&"carrionfeast"):
			for st in units:
				fallen += st.lost if st.side != u.side else 0
		more += mini(1 + int(u.traits.has(&"carrion2")) + int(u.traits.has(&"carrionfeast")), fallen)
	if u.traits.has(&"stormfront") and _ahead(u):
		more += 1
		u.pace += int(u.traits.has(&"stormwing"))
		if u.traits.has(&"stormeye"):
			_cover(u)
	if more > 0:
		u.ap += more
		_log("ap", u, "%s: +%d AP (its body)" % [u.name, more])


## Its announced attack has acted.
func _body_attacked(u: NxUnit) -> void:
	if not u.alive or not u.traits.has(&"uncoil"):
		return
	_give_pace(u, 2)
	_log("ap", u, "%s: +2 Movement (%s)" % [u.name, BattleTerms.TRAITS[&"uncoil"][0]])
	u.boost += 2 * int(u.traits.has(&"uncoilap"))
	if u.traits.has(&"uncoilpush"):
		_carried.clear()
		_push_around(u, 1)


## Its turn ends, by an announcement or without one.
func _body_ended(u: NxUnit) -> void:
	for id in u.traits:
		match id:
			&"stillmind":
				if not u.stepped:
					_hasten(u, 10)
			&"stillguard": u.ward = u.ward or not u.stepped
			&"insight":
				if not u.stepped:
					_body_boost(u, 2, id)
			&"anchored":
				if not u.stepped:
					u.fast = true
					_log("hold", u, "%s stands fast: nothing moves it until its next turn" % u.name)
			&"idlemoss":
				if u.walked <= 1 and _gain(u, id, GROWN_MOST):
					_body_hp(u, 1, id)
			&"longsleep":
				if not u.stepped and u.used.is_empty() and _gain(u, id, 3):
					_body_hp(u, 1, id)
			&"bankedheat":
				if u.pending.is_empty() or u.delayed:
					u.stoked = maxi(u.stoked, mini(2, u.stoked + 1))
					u.brace = u.brace or u.traits.has(&"kilnwall")
			&"deepwell":
				if u.ap > 0:
					_body_boost(u, mini(2, u.ap), id)
					if u.traits.has(&"wellhp") and _gain(u, &"wellhp", GROWN_MOST):
						_body_hp(u, 1, &"wellhp")
					if u.traits.has(&"sharedwell"):
						for o in living(u.side):
							if o != u:
								_body_boost(o, mini(2, u.ap), &"sharedwell")
			&"glide":
				if u.ap > 0:
					u.pace_next += u.ap
					_log("ap", u, "%s: +%d Movement in its next turn (%s)" % [u.name, u.ap, BattleTerms.TRAITS[id][0]])


## It announces an attack: the free steps it may take after it.
func _body_announces(u: NxUnit) -> int:
	if u.traits.has(&"petalveil"):
		u.ward = true
		u.fast = true
	if not u.traits.has(&"flutter"):
		return 0
	return 2 if u.traits.has(&"flutter2") else 1


## Its next step costs nothing by its body.
func _step_free(u: NxUnit) -> bool:
	if u.traits.has(&"firststep") and u.walked < (2 if u.traits.has(&"firststep2") else 1):
		return true
	return u.traits.has(&"prowl") and not _foe_within(u, 2 if u.traits.has(&"prowlnear") else 3)


## Whether a step onto the taken square `c` pushes on what is there.
func _treads(u: NxUnit, c: Vector2i, d: Vector2i) -> bool:
	if not u.traits.has(&"trample"):
		return false
	if ground(c) == BLOCK:
		return inside(c + d) and ground(c + d) != BLOCK and unit_at(c + d) == null
	return unit_at(c) != null and _gives_way(unit_at(c), d)


## Whether a push of 1 would move `o` and the row behind it.
func _gives_way(o: NxUnit, d: Vector2i) -> bool:
	var c := o.pos + d
	if _stands(o) or not inside(c) or ground(c) == BLOCK:
		return false
	return unit_at(c) == null or _gives_way(unit_at(c), d)


func _tread(u: NxUnit, c: Vector2i, d: Vector2i) -> void:
	if not _treads(u, c, d):
		return
	if ground(c) == BLOCK:
		_move_block(c, d)
	else:
		_push(unit_at(c), d, 1)


## It has stepped from `left`.
func _body_stepped(u: NxUnit, left: Vector2i, dir: int) -> void:
	if u.walked == 1 and u.traits.has(&"longveil") and u.pos != left and ground(left) == PLAIN:
		terrain[_at(left)] = FLOW_N + dir
		_log("terrain", null, "%s: %s" % [BattleTerms.TRAITS[&"longveil"][0], TERRAIN_NAMES[FLOW_N + dir]], 0, left, left)


## It has moved a square by a step or a run of its own.
func _body_ran(u: NxUnit) -> void:
	if u != active() or _announced or not (u.traits.has(&"slipstream") or u.traits.has(&"raptor")):
		return
	u.gained[&"run"] = int(u.gained.get(&"run", 0)) + 1
	if u.traits.has(&"raptor") and u.gained[&"run"] in [2, 4, 6]:
		u.ap += 1
		_log("ap", u, "%s: +1 AP (%s)" % [u.name, BattleTerms.TRAITS[&"raptor"][0]])
	if not u.traits.has(&"slipstream"):
		return
	if u.gained[&"run"] == 2 or (u.gained[&"run"] == 4 and u.traits.has(&"slipstream2")):
		u.ap += 1
		if u.traits.has(&"mistbody"):
			_cover(u)
		_log("ap", u, "%s: +1 AP (%s)" % [u.name, BattleTerms.TRAITS[&"slipstream"][0]])


## A skill of it has struck `foes`: [enemy Copy, where it stood] each.
func _body_moved_foe(u: NxUnit, foes: Array) -> void:
	if u.traits.has(&"riptide") and foes.any(func(x: Array) -> bool: return x[0].pos != x[1]) and _gain(u, &"riptide", 9 if u.traits.has(&"riptide2") else 1):
		_give_pace(u, 2)
		_log("ap", u, "%s: +2 Movement (%s)" % [u.name, BattleTerms.TRAITS[&"riptide"][0]])


## A Flow has carried it.
func _body_flowed(u: NxUnit, d: Vector2i) -> void:
	if not u.alive or not u.traits.has(&"slide"):
		return
	_give_pace(u, 1)
	_log("ap", u, "%s: +1 Movement (%s)" % [u.name, BattleTerms.TRAITS[&"slide"][0]])
	if u.traits.has(&"slickfur"):
		_cover(u)
	if u.traits.has(&"riverborn") and u.boost < 2:
		_body_boost(u, 2, &"riverborn")
	var c := u.pos + d
	if u.traits.has(&"longslide") and inside(c) and ground(c) != BLOCK and unit_at(c) == null:
		_enter(u, c, "push")


## The squares a push or a pull moves it at most.
func _body_holds(t: NxUnit, squares: int) -> int:
	var held: bool = (t.traits.has(&"manehold") and _foe_within(t, 1)) or (t.traits.has(&"bearstand") and t.hp >= 3)
	return mini(squares, 1) if held else squares


## What of a blow gets through its body.
func _body_loss(t: NxUnit, loss: int) -> int:
	for id in t.traits:
		match id:
			&"boulderskin": loss -= int(_by_block(t))
			&"clamshut": loss -= int(_at_statue(t))
			&"ironmane": loss -= int(_foe_within(t, 1)) * (2 if t.traits.has(&"pride") else 1)
	if not t.traits.has(&"pride") and _own_beside(t).any(func(o: NxUnit) -> bool: return o.traits.has(&"pride") and _foe_within(o, 1)):
		loss -= 2
	if t.traits.has(&"ironskin"):
		loss = mini(loss, 1)
	while t.traits.has(&"paperkite") and loss > 0 and t.pace >= 1:
		t.pace -= 1
		loss -= 1
	if t.traits.has(&"undying") and loss >= t.hp and _gain(t, &"undying", 1):
		loss = t.hp - 1
	return maxi(0, loss)


## The cover over it has taken a blow whole.
func _body_warded(t: NxUnit) -> void:
	if t.traits.has(&"ringing") and _by != null and _by.side != t.side and not _by.robbed:
		_by.robbed = true
		_by.boost -= 2
		_log("ap", _by, "%s: 2 AP less in its next turn (%s)" % [_by.name, BattleTerms.TRAITS[&"ringing"][0]])


## It has lost HP and stands.
func _body_hurt(t: NxUnit, loss: int) -> void:
	if t.statue or loss <= 0:
		return
	if t.traits.has(&"onrush"):
		_give_pace(t, 2)
		_body_boost(t, 1, &"onrush")
	if t.traits.has(&"strucktree") and _gain(t, &"strucktree", STRUCK_MOST):
		t.max_ap += 1
		_log("ap", t, "%s: 1 AP more from now on (%s)" % [t.name, BattleTerms.TRAITS[&"strucktree"][0]])
		t.bloomed += int(t.traits.has(&"strucklarge"))
		if t.traits.has(&"struckspeed"):
			_hasten(t, 10)


## A Copy has fallen.
func _body_fell(t: NxUnit) -> void:
	if t.statue:
		return
	if _by != null and _by != t and _by.alive and _by.side != t.side and _by.traits.has(&"feast") and _gain(_by, &"feast", GROWN_MOST):
		_body_hp(_by, 1, &"feast")
		_by.max_ap += 1
	for o in units:
		if o.alive and not o.statue and o.traits.has(&"mourning") and _gain(o, &"mourning", GROWN_MOST):
			_body_hp(o, 1, &"mourning")
			if o.traits.has(&"wake"):
				_body_boost(o, 1, &"wake")
# ---------------------------------------------------------------- own skills that are tricks
# A passive or a card of one monster alone (docs/battle/monsters.md, own skills). The rules above call these; the words
# stand in `BattleTerms` (`TRICK_KINDS`, `TRAITS`).

## A Copy could stand here now.
func _open(c: Vector2i) -> bool:
	return inside(c) and ground(c) != BLOCK and unit_at(c) == null


## The squares of a card without a shape: whom Toll moves, what a Slip passes, where a run leads, whose Copies fly.
func _trick_area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	match card.kind:
		&"toll", &"flight":
			for o in units:
				if o.alive and not o.statue and (o.side == u.side if card.kind == &"flight" else (o != u and not (o.side == u.side and u.traits.has(&"tollspare")))):
					out.append(o.pos)
		&"slip":
			if inside(u.pos + DIRS[dir]):
				out.append(u.pos + DIRS[dir])
		&"wake":
			for k in range(1, int(card.reach) + 1):
				if not _open(u.pos + DIRS[dir] * k):
					break
				out.append(u.pos + DIRS[dir] * k)
	return out


## The squares a card without a direction can be used on: Sand Dive every Block, Walking Roots the free squares near its
## Statue.
func _trick_picks(u: NxUnit, card: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var st := _statue_of(u)
	for y in SIZE:
		for x in SIZE:
			var c := Vector2i(x, y)
			if not inside(c):
				continue
			if card.kind == &"burrow":
				if ground(c) == BLOCK:
					out.append(c)
			elif st != null and _open(c) and absi(c.x - st.pos.x) + absi(c.y - st.pos.y) <= int(card.reach):
				out.append(c)
	return out


func _trick_at(u: NxUnit, card: Dictionary, at: Vector2i) -> void:
	if card.kind == &"walk":
		var st := _statue_of(u)
		_enter(st, at, "teleport")
		_push_around(st, skill_push(u, card))
		return
	var left := u.pos
	var its_look: Variant = block_look.get(_at(at))
	_lift_block(at)
	_carried[u.index] = true                  # it comes up where the Block lay, whatever is under it
	_enter(u, at, "teleport")
	if unit_at(left) == null:
		if ground(left) != PLAIN:
			under[left] = ground(left)
		terrain[_at(left)] = BLOCK
		if its_look != null:
			block_look[_at(left)] = its_look
		_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, left, left)
	if u.alive and u.traits.has(&"quicksand"):
		for t in _foes_beside(u):
			_hold_one(t)
	_push_around(u, skill_push(u, card))
	if u.traits.has(&"sandward"):
		u.ward = true


func _foes_beside(u: NxUnit) -> Array[NxUnit]:
	var out: Array[NxUnit] = []
	for d in DIRS:
		var t := unit_at(u.pos + d)
		if t != null and not t.statue and t.side != u.side:
			out.append(t)
	return out


## The cards that act at once and face a way or act around.
func _trick(u: NxUnit, card: Dictionary, dir: int) -> void:
	var f := DIRS[dir]
	match card.kind:
		&"toll":
			var cells := area(u, card, dir)
			cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _along(a, f) > _along(b, f))
			for c in cells:
				_struck.append([unit_at(c), c])
			for x: Array in _struck.duplicate():      # each its own way: a row is not moved twice
				var t: NxUnit = x[0]
				var left := skill_push(u, card) - _along(t.pos - x[1], f)
				if t.alive and left > 0:
					_push(t, f, left)
				if u.traits.has(&"tollpin") and t.alive and t.side != u.side:
					_hold_one(t)
		&"slip":
			var t := unit_at(u.pos + f)
			if t == null or not _open(u.pos + f * 2):
				_log("fail", u, "%s: no way past" % card.name)
				return
			if not t.statue:
				_struck.append([t, t.pos])
			_enter(u, u.pos + f * 2, "dash")
			_push(t, -f, skill_push(u, card))
			if t.alive and not t.statue and t.side != u.side and u.traits.has(&"hamstring"):
				_hold_one(t)
				_pilfer(u, t)
			if u.traits.has(&"slipstep"):
				u.free_steps += 1
		&"whirl":
			_whirl(u, card, dir)
		&"flight":
			var own := living(u.side)
			own.sort_custom(func(a: NxUnit, b: NxUnit) -> bool: return _along(a.pos, f) > _along(b.pos, f))
			for o in own:
				for k in int(card.reach):
					var c := o.pos + f
					if u.traits.has(&"flightpush") and inside(c) and unit_at(c) != null and unit_at(c).side != u.side:
						_shove_on(unit_at(c), f)
					if not o.alive or not _open(c):
						break
					_enter(o, c, "dash")
				if o.alive and u.traits.has(&"flighthaste"):
					_hasten(o, HASTE_MOST)
		&"wake":
			for c in area(u, card, dir):
				var left := u.pos
				_carried[u.index] = true            # it runs over the Flows
				_enter(u, c, "dash")
				if ground(left) == PLAIN:
					terrain[_at(left)] = FLOW_N + dir
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[FLOW_N + dir]], 0, left, left)
				if not u.alive:
					return
			var t := unit_at(u.pos + f)
			if t != null and skill_push(u, card) > 0:
				_struck.append([t, t.pos])
				_push(t, f, skill_push(u, card))
		&"gate":
			var cells := area(u, card, dir)
			cells.reverse()
			for c in cells:
				var t := unit_at(c)
				if t == null:
					continue
				_struck.append([t, c])
				_push(t, f, skill_push(u, card))
				if t.alive and not t.statue and t.side != u.side and u.traits.has(&"gatepin"):
					_hold_one(t)
			for c in cells:
				if _bare(c):
					terrain[_at(c)] = BLOCK
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, c, c)
		&"swallow":
			for c in area(u, card, dir):
				var t := unit_at(c)
				if t == null or t.statue or t.side == u.side or t.hp > int(card.damage) or t.guard > 0:
					continue
				t.alive = false
				t.pending = {}
				t.inside = u.index
				t.out_at = round_no + SWALLOW_ROUNDS
				bolts = bolts.filter(func(y: Dictionary) -> bool: return y.unit != t.index)
				_log("fall", t, "%s is swallowed by %s" % [t.name, u.name])
				return
			_log("fail", u, "%s: nobody small enough" % card.name)
		&"gnaw":
			for c in area(u, card, dir):
				if ground(c) != BLOCK:
					continue
				_lift_block(c)
				u.max_hp += int(card.damage)
				u.hp += int(card.damage)
				_log("terrain", null, "%s eats a Block" % u.name, 0, c, c)
				_log("heal", u, "%s: +%d HP (%s)" % [u.name, int(card.damage), card.name], int(card.damage), u.pos, u.pos)
				if u.traits.has(&"gnawap"):
					u.ap += 1
				var st := _statue_of(u)
				if u.traits.has(&"mound") and st != null and copies_of(st) < st.copies and _call_copy(st, false, c) and copies_of(st) >= st.copies:
					st.next_copy = 0
		&"pool":
			_lay_pool(card, u.pos)
			if u.traits.has(&"twopools") and _statue_of(u) != null:
				_lay_pool(card, _statue_of(u).pos)
		&"snuff":
			for c in area(u, card, dir):
				var t := unit_at(c)
				if t != null and t.side != u.side and not t.pending.is_empty() and t.skills[t.pending.skill].also != &"firm":
					_log("hold", t, "%s: %s is broken off" % [t.name, t.skills[t.pending.skill].name])
					events[-1].kind = &"lapse"
					t.pending = {}
			_give_up(u, card.name)
			var st := _statue_of(u)
			if u.traits.has(&"relight") and st != null and copies_of(st) < st.copies:
				st.next_copy = round_no + 1


## Every Copy in the squares goes a quarter turn round `u`, clockwise (half a turn with Full Swing); who would come to
## stand where no Copy can stays.
func _whirl(u: NxUnit, card: Dictionary, dir: int) -> void:
	var at := origin(u, card, dir)
	var goes: Array = []                      # [Copy, where to]
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t == null or t == u or _stands(t):
			continue
		var o := c - at
		_struck.append([t, c])
		goes.append([t, at - o if u.traits.has(&"halfturn") else at + Vector2i(-o.y, o.x)])
	var again_ := true
	while again_:                             # who stays keeps its square, and who wanted it stays too
		again_ = false
		for g: Array in goes.duplicate():
			var on := unit_at(g[1]) if inside(g[1]) else null
			if not inside(g[1]) or ground(g[1]) == BLOCK or (on != null and not goes.any(func(x: Array) -> bool: return x[0] == on)):
				goes.erase(g)
				again_ = true
	for g: Array in goes:
		var from: Vector2i = g[0].pos
		g[0].pos = g[1]
		g[0].shoved = true
		_log("teleport", g[0], "", 0, from, g[1])
	for g: Array in goes:
		_arrive(g[0])
		if g[0].alive and g[0].side != u.side and u.traits.has(&"dizzy") and _turns(g[0]):
			_turn(g[0], (int(g[0].pending.dir) + (2 if u.traits.has(&"halfturn") else 1)) % 4)
	for g: Array in goes:
		if g[0].alive:
			_carry(g[0])
			if u.traits.has(&"halfturn") and g[0].side != u.side:
				_hold_one(g[0])


## Flows on the 8 squares around `at` that run round it, clockwise.
func _lay_pool(card: Dictionary, at: Vector2i) -> void:
	for o: Vector2i in BattleTerms.SHAPES[&"circle"]:
		var c := at + o
		if not inside(c) or ground(c) != PLAIN or (unit_at(c) != null and unit_at(c).statue):
			continue
		var way := 1 if o.y < 0 and o.x < 1 else (2 if o.x > 0 and o.y < 1 else (3 if o.y > 0 and o.x > -1 else 0))
		terrain[_at(c)] = FLOW_N + way
		_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[FLOW_N + way]], 0, c, c)


## As it announces an attack: Abyssal Grasp pulls, Heat Haze takes AP, Blinding Flash holds, Shock Wave pushes.
func _trick_announced(u: NxUnit, card: Dictionary, dir: int) -> void:
	if not card.kind in [&"surge", &"leap"]:
		return
	var as_it_acts := pending_card(u) if not u.pending.is_empty() else card
	var foe := func(c: Vector2i) -> NxUnit:
		var t := unit_at(c)
		return t if t != null and not t.statue and t.side != u.side else null
	if u.traits.has(&"grasp"):
		var far := 3 if u.traits.has(&"grasp3") else 2
		var pulled := false
		_carried.clear()
		_pulling = true
		for d in DIRS:
			for k in range(2, far + 1):
				var c := u.pos + d * k
				var t: NxUnit = foe.call(c) if inside(c) else null
				if t == null:
					continue
				_push(t, -d, far - 1)
				if t.pos == c:
					continue
				pulled = true
				if u.traits.has(&"grasphold"):
					_hold_one(t)
		_pulling = false
		if pulled and u.traits.has(&"graspap"):
			u.boost += 1
	if u.traits.has(&"haze"):
		var cells := area(u, as_it_acts, dir)
		if u.traits.has(&"hazewide"):
			cells.append_array(light_area(u, as_it_acts, dir))
		for c in cells:
			var t: NxUnit = foe.call(c)
			if t == null or t.robbed:
				continue
			t.robbed = true
			t.boost -= 1
			_log("ap", t, "%s: 1 AP less in its next turn (Heat Haze)" % t.name)
			if u.traits.has(&"hazegain"):
				u.boost = mini(u.boost + 1, 3)
	if u.traits.has(&"blind"):
		var cells := light_area(u, as_it_acts, dir)
		if u.traits.has(&"blindall"):
			cells.append_array(area(u, as_it_acts, dir))
		for c in cells:
			var t: NxUnit = foe.call(c)
			if t != null:
				_hold_one(t)
				if u.traits.has(&"blindslow"):
					_hasten(t, -10)
	if u.traits.has(&"shock"):
		_carried.clear()
		if u.traits.has(&"shockslow"):
			for t in _foes_beside(u):
				_hasten(t, -10)
		_push_around(u, 2 if u.traits.has(&"shock2") else 1)
		var st := _statue_of(u)
		if st != null and u.traits.has(&"shockstatue"):
			for t in _foes_beside(st):
				_push(t, t.pos - st.pos, 1)


## The square its attack goes out from with Tiger Pounce: 1 ahead (2 with Far Spring), as far as the way is free; with
## Over Their Heads over who stands in it.
func _leap_square(u: NxUnit, here: Vector2i, dir: int) -> Vector2i:
	var on := here
	for k in range(1, 4 if u.traits.has(&"tigerpounceover") else (3 if u.traits.has(&"tigerpounce2") else 2)):
		var c := here + DIRS[dir] * k
		if _open(c) or (inside(c) and unit_at(c) == u):
			on = c
		elif not u.traits.has(&"tigerpounceover") or not inside(c) or ground(c) == BLOCK:
			break
	return on


## Once its announced attack has acted.
func _trick_acted(u: NxUnit, card: Dictionary, dir: int) -> void:
	if u.traits.has(&"tigerpouncefree"):
		u.free_steps += 3
	if u.traits.has(&"larder"):
		for x: Array in _struck:
			if not x[0].alive and not x[0].statue and x[0].side != u.side:
				u.boost += 2
	if u.traits.has(&"sown"):
		var st := _statue_of(u)
		while st != null and copies_of(st) < st.copies:
			var best := NOWHERE
			var least := 99
			for c in area(u, card, dir):
				if not _open(c):
					continue
				for foe in statues_of(1 - u.side):
					var far := absi(foe.pos.x - c.x) + absi(foe.pos.y - c.y)
					if far < least:
						least = far
						best = c
			if best == NOWHERE:
				break
			_call_copy(st, false, best)
			if u.traits.has(&"sownap"):
				units[-1].boost += 1
			if copies_of(st) >= st.copies:
				st.next_copy = 0
			if not u.traits.has(&"sownall"):
				break
	if u.traits.has(&"ball") and card.also == &"fork":
		var light := light_area(u, card, dir)
		if not light.is_empty() and _open(light[0]):
			_carried[u.index] = true
			_enter(u, light[0], "teleport")
			if u.traits.has(&"ballpush"):
				_push_around(u, 1)
			if u.traits.has(&"ballward"):
				_cover(u)


## Echo: once its attack has acted it waits again, and the Copy has its turn meanwhile.
func _echo(u: NxUnit, p: Dictionary) -> void:
	var said := int(p.get("echo", 0))
	if not u.alive or not u.traits.has(&"echo") or not u.pending.is_empty() or said >= (2 if u.traits.has(&"echo2") else 1):
		return
	u.pending = p.duplicate()
	u.pending.erase("at")
	u.pending.erase("held_up")
	u.pending.echo = said + 1
	if u.traits.has(&"echowide"):
		u.pending.swell = int(p.get("swell", 0)) + 1
	u.delayed = true
	_log("announce", u, "%s: %s echoes" % [u.name, u.skills[p.skill].name], 0, u.pos, u.pos + DIRS[p.dir])
	events[-1].kind = u.skills[p.skill].kind


## Digest: a turn with somebody swallowed gives 2 AP more.
func _digest(u: NxUnit) -> void:
	if u.traits.has(&"digest") and units.any(func(o: NxUnit) -> bool: return o.inside == u.index):
		u.ap += 2
		_log("ap", u, "%s: +2 AP (Digest)" % u.name)


## The light mark of Fairy Ring: the squares around its Statue.
func _ring_light(u: NxUnit, card: Dictionary, out: Array[Vector2i]) -> void:
	if not u.traits.has(&"fairyring") or not card.kind in [&"surge", &"leap"] or _statue_of(u) == null:
		return
	for o: Vector2i in BattleTerms.SHAPES[&"ring2" if u.traits.has(&"fairyring2") else &"ring"]:
		var c := _statue_of(u).pos + o
		if inside(c) and not out.has(c):
			out.append(c)


func _ring_struck(u: NxUnit, t: NxUnit, _c: Vector2i) -> void:
	if t.alive and t.side != u.side and u.traits.has(&"ringhold"):
		_hold_one(t)


## What follows a skill at once that struck enemy Copies: Bewitch after a swap, Static Scales of who was struck.
func _trick_struck(u: NxUnit, card: Dictionary, foes: Array) -> void:
	if card.kind == &"swap" and u.traits.has(&"bewitch"):
		for x: Array in foes:
			var t: NxUnit = x[0]
			if not t.alive:
				continue
			_hold_one(t)
			if u.traits.has(&"witchsteal"):
				_pilfer(u, t)
			if u.traits.has(&"witchturn") and _turns(t):
				_turn(t, (int(t.pending.dir) + 2) % 4)
		if u.traits.has(&"witchstep"):
			u.free_steps += 1
	for x: Array in foes:
		var t: NxUnit = x[0]
		var by := t if t.traits.has(&"static") else null
		for o in living(t.side):
			if by == null and o != t and o.traits.has(&"staticwide") and _steps_apart(o, t) == 1:
				by = o
		if by == null:
			continue
		_log("ap", u, "%s loses the AP it has left (Static Scales)" % u.name)
		u.ap = 0
		if by.traits.has(&"staticslow"):
			_hasten(u, -10)
		if by.traits.has(&"staticdeep") and not u.robbed:
			u.robbed = true
			u.boost -= 1
		break


## Lure Light: an enemy that comes onto a square beside it is held.
func _snap(u: NxUnit) -> void:
	if not u.alive or u.statue or u.held != 0:
		return
	for o in units:
		if not o.alive or o.statue or o.side == u.side or not o.traits.has(&"snap"):
			continue
		var off := (o.pos - u.pos).abs()
		if off.x + off.y == 1 or (o.traits.has(&"snapwide") and maxi(off.x, off.y) == 1):
			_hold_one(u)
			if o.traits.has(&"snapslow"):
				_hasten(u, -10)
			return


## Impale: who steps out of the squares of a waiting attack of Metal is cut as who runs in. True when it falls.
func _cut_leaving(u: NxUnit, to: Vector2i) -> bool:
	if u.cut == serial:
		return false
	for o in units:
		if o.alive and o.side != u.side and o.traits.has(&"impale") and not o.pending.is_empty() and o.skills[o.pending.skill].also == &"riposte":
			var cells := pending_area(o)
			if u.pos in cells and not to in cells:
				u.cut = serial
				_uncapped = true
				_damage(u, 1 + int(o.pending.get("barb", 0)), "%s of %s" % [o.skills[o.pending.skill].name, o.name], &"skill")
				_uncapped = false
				_after_cut(o, u)
				return not u.alive
	return false


## `o` has cut `u` with its waiting attack of Metal.
func _after_cut(o: NxUnit, u: NxUnit) -> void:
	if u.alive and o.traits.has(&"impalehold"):
		_hold_one(u)
	if not u.alive and o.traits.has(&"larder"):
		o.boost += 2


## A Flow has carried `u` onto `c`: one square further by Rapids of an enemy; held by Drowning.
func _after_flow(u: NxUnit, c: Vector2i, d: Vector2i) -> void:
	if u.alive and u.pos == c and _swept(u) and _open(c + d):
		_enter(u, c + d, "push")
	if u.alive and living(1 - u.side).any(func(o: NxUnit) -> bool: return o.traits.has(&"drown")):
		_hold_one(u)
		_damage(u, 1, BattleTerms.TRAITS[&"drown"][0], &"skill")


func _swept(u: NxUnit) -> bool:
	return living(1 - u.side).any(func(o: NxUnit) -> bool: return o.traits.has(&"rapids"))


## Silk Thread: once a battle (twice with Second Thread) who would fall to an enemy's skill is back beside its Statue with
## 1 HP.
func _caught_by_thread(t: NxUnit) -> bool:
	var st := _statue_of(t) if not t.statue else null
	if st == null or not t.traits.has(&"thread") or _by == null or _by.side == t.side or st.spent.count(&"thread") >= (2 if t.traits.has(&"thread2") else 1):
		return false
	for d in BESIDE:
		var c := st.pos + DIRS[d]
		if c == t.pos or _open(c):
			st.spent.append(&"thread")
			t.hp = 1
			_log("hold", t, "%s hangs on its thread (Silk Thread)" % t.name)
			if c != t.pos:
				_carried[t.index] = true
				_enter(t, c, "teleport")
			if t.traits.has(&"threadap"):
				t.boost += 1
			if t.traits.has(&"threadhold"):
				_hold_one(_by)
				_damage(_by, 1, "%s of %s" % [BattleTerms.TRAITS[&"threadhold"][0], t.name], &"skill")
			return true
	return false


## Moth Pyre: the waiting attack of a Copy that an enemy's skill has felled acts at once, from where it fell.
func _last_flame(t: NxUnit, waited: Dictionary) -> void:
	if t.statue or waited.is_empty() or not t.traits.has(&"pyre") or _by == null or _by.side == t.side:
		return
	t.pending = waited
	var card := pending_card(t)
	t.pending = {}
	card.acts = true
	if t.traits.has(&"pyrewide"):
		card.swell = int(card.swell) + 1
	var before := [_announced, _hits, _pulling]
	_announced = true
	_hits = 1
	_pulling = false
	_log("resolve", t, "%s: %s acts as it falls" % [t.name, card.name], 0, t.pos, t.pos + DIRS[waited.dir])
	_apply(t, card, waited.dir)
	_announced = before[0]
	_hits = before[1]
	_pulling = before[2]
