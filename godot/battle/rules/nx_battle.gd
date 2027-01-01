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
## The order in which a Statue looks for the square of a Copy beside it when its own is taken: north, west, south, east (`DIRS`).
const BESIDE: Array[int] = [0, 3, 2, 1]
## The Speed First Move of a tamer adds to its Copies.
const FIRST_MOVE := 10
## One step of Speed: what a skill that hastens or slows changes for the next round, at most two of them at once.
const HASTE_MOST := 20
## What a light mark deals to a Copy.
const LIGHT_DAMAGE := 1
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
var tamer_from := TAMER_FROM
var edge_falls := true
## Every Statue that has fallen: its side and the round.
var statue_falls: Array[Vector2i] = []
## The show board: nothing ends the battle, and a round without a Copy waits for one (`put_copy`).
var endless := false
var rings := 0
## An announced attack is acting: only then a Statue takes a hit.
var _announced := false
## Whom no Flow carries in the action that is running: a step with Flow Step, where a leap ends, a Statue that has gone its square.
var _carried := {}
## The Flows each has been carried by in the action that is running, by the index of the unit: each Flow carries it once.
var _ridden := {}
## The Copy whose skill is acting, the skill (its id) and the square it goes out from.
var _by: NxUnit = null
var _by_card: StringName = &""
var _from := Vector2i.ZERO
## Whom the skill that acts has struck: [unit, the square it stood on] each.
var _struck: Array = []
## Who has fallen in this action and does something to who felled it (`NxUnit.felled`): [who fell, who felled it], settled once the skill
## has ended (`_settle_falls`).
var _falls: Array = []
## Whether the attack that acts has hit a Statue (`triumph`).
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
		if u.alive and u.copy_of == st.index:
			n += 1
	return n


## No Copy of it stands. One that is still to come protects nothing.
func exposed(st: NxUnit) -> bool:
	return st.statue and st.alive and copies_of(st) == 0


## A Statue calls a Copy of its monster onto its own square, or onto the first free one beside it, north, west, south, east,
## when a Copy stands there. False while none of the five is free: then no Copy comes.
## Brood: onto the square where one of its Copies fell, if it is free. `now`: the Copy takes a turn at the end of the round that is running (Last Call).
func _call_copy(st: NxUnit, now := false) -> bool:
	var best := Vector2i(-1, -1)
	var where: Array[Vector2i] = [Vector2i.ZERO]
	for dir in BESIDE:
		where.append(DIRS[dir])
	for o in where:
		var c := st.pos + o
		if inside(c) and ground(c) != BLOCK and stander_at(c) == null:
			best = c
			break
	if st.mould.traits.has(&"brood"):
		while not st.graves.is_empty():
			var grave: Vector2i = st.graves.pop_front()
			if inside(grave) and ground(grave) != BLOCK and stander_at(grave) == null:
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
	u.hp = u.max_hp
	u.ap = 0
	u.pace = 0
	u.grown = st.grown                        # Wild Growth
	u.born = maxi(1, round_no)
	_body_called(u)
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
	_announced = false
	_carried = {}
	_ridden = {}
	_falls = []
	_by = null
	_by_card = &""
	_from = Vector2i.ZERO
	_struck = []
	_hit_statue = false
	_pulling = false
	_hits = 1
	_uncapped = false


## An action begins: every Flow carries again.
func _new_action() -> void:
	_carried.clear()
	_ridden.clear()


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


func _is_flow(c: Vector2i) -> bool:
	return inside(c) and ground(c) >= FLOW_N and ground(c) <= FLOW_W


## Who is on a square. A Statue is a ghost: a Copy may stand on it, its own or an enemy's, and is the one named here.
func unit_at(c: Vector2i) -> NxUnit:
	var ghost: NxUnit = null
	for u in units:
		if u.pos == c and u.alive:            # few stand there: the square first
			if not u.statue:
				return u
			ghost = u
	return ghost


## The Copy on a square: it alone keeps another Copy off.
func stander_at(c: Vector2i) -> NxUnit:
	for u in units:
		if u.pos == c and u.alive and not u.statue:
			return u
	return null


func statue_at(c: Vector2i) -> NxUnit:
	for u in units:
		if u.statue and u.pos == c and u.alive:
			return u
	return null


## Everyone on a square: the Copy, then the Statue under it.
func units_at(c: Vector2i) -> Array[NxUnit]:
	var out: Array[NxUnit] = []
	for u in units:
		if u.pos == c and u.alive:
			if u.statue:
				out.append(u)
			else:
				out.push_front(u)
	return out


## Whom a rush or a shot of `u` meets on a square. It passes over a Statue that it cannot strike.
func _met(u: NxUnit, card: Dictionary, c: Vector2i) -> Array[NxUnit]:
	return units_at(c).filter(func(t: NxUnit) -> bool:
		return t != u and (not t.statue or card.kind == &"surge" or (card.get("strike", false) and exposed(t))))


## Plain ground on which a Flow can be laid: not under a Statue.
func _layable(c: Vector2i) -> bool:
	return ground(c) == PLAIN and statue_at(c) == null


## Who stops `t` on a square it is moved to: a Statue is stopped by everyone, by another Statue before the Copy on it.
func _in_way(t: NxUnit, c: Vector2i) -> NxUnit:
	return statue_at(c) if t.statue and statue_at(c) != null else stander_at(c)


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


## The start of a turn: the Flows carry, the announced attack acts, then the AP are there.
func _begin_turn() -> void:
	var u := active()
	serial += 1
	u.pace = maxi(0, u.movement + u.pace_next)
	u.pace_next = 0
	u.used.clear()
	u.stepped = false
	u.walked = 0
	u.held = [0, 2, 3, 0][u.held]             # held for this turn; after it one turn in which nothing can hold it
	u.free_steps = 0
	u.chased = false
	u.fast = not u.pending.is_empty() and NxMarks.has(u.skills[u.pending.skill], "anchor") > 0      # until it has acted
	if not u.traits.has(&"irongarden"):
		u.bristling = 0
	u.via = -1
	u.robbed = false
	u.brace = false
	u.shoved = false
	u.guard = 0
	_new_action()
	var still := u.still
	u.still = 0
	u.delayed = false
	if still == 2 and not u.pending.is_empty():
		_log("hold", u, "%s: %s lapses (Stillness)" % [u.name, u.skills[u.pending.skill].name])
		events[-1].kind = &"lapse"
		u.pending = {}
	if int(u.pending.get("wait", 0)) > 0:
		u.pending.wait -= 1
		u.delayed = true
		_log("hold", u, "%s: %s waits a turn longer" % [u.name, u.skills[u.pending.skill].name])
	if u.traits.has(&"wetfeet") and _is_flow(u.pos):
		u.pace += 1
	_carry(u)                                 # before its attack acts: a Flow under it moves the attack too
	_settle_falls()
	if _check_over():
		return
	if not u.alive:                           # carried into an attack of Metal
		_advance()
		return
	if not u.pending.is_empty() and not u.delayed:
		var p := u.pending
		var card := pending_card(u)
		card.acts = true
		u.pending = {}
		_log("resolve", u, "%s: %s acts" % [u.name, card.name], 0, u.pos, u.pos + DIRS[p.dir])
		_new_action()
		_announced = true
		_apply(u, card, p.dir)
		_announced = false
		u.fast = false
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
	if round_no == 1 and tamers[u.side].passives.has(&"head"):
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Head Start)" % u.name)


func _advance() -> void:
	if over:
		return
	var done := active()
	if done != null and done.alive and done.traits.has(&"monolith") and done.walked <= 1:
		done.brace = true
	if done != null and done.alive and done.traits.has(&"anchored") and not done.stepped:
		_root(done)
	if turn < queue.size() and again == queue[turn] and units[again].alive:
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
	if not active().pending.is_empty() and not active().delayed:       # it has announced and leaves its step (a step by a mark, Afterstep)
		_announce_end(active())
	else:
		_advance()


# ---------------------------------------------------------------- actions

## What a step of the active Copy costs in AP. A step is paid with 1 Movement while the Copy has any left in this turn, then
## with 1 AP. The free steps of a skill or a passive cost nothing.
## A step away from beside an enemy with Suction costs 1 more.
func step_cost() -> int:
	return _step_price() - step_movement()


## The Movement the next step takes: as much of its price as there is left.
func step_movement() -> int:
	var u := active()
	return mini(_step_price(), maxi(0, u.pace))


func _step_price() -> int:
	var u := active()
	if u.free_steps > 0:
		return 0
	for o in units:
		if o.alive and not o.statue and o.side != u.side and o.traits.has(&"suction"):
			var off := (o.pos - u.pos).abs()
			if off.x + off.y == 1:
				return 2
	return 1


## The passives with which a step goes over who stands in the way.
const OVER: Array[StringName] = [&"bodiless", &"ghostwalk", &"opensky"]


## The square a step of the active Copy leads to: the next one, or the one behind who stands there (`OVER`; Smooth: an own Copy; Open Sky: a Block too).
func step_square(dir: int) -> Vector2i:
	var u := active()
	var c := u.pos + DIRS[dir]
	if not inside(c):
		return c
	var t := stander_at(c)
	var over := OVER.any(func(id: StringName) -> bool: return u.traits.has(id))
	if t != null and (over or u.traits.has(&"smooth") and t.side == u.side) or ground(c) == BLOCK and u.traits.has(&"opensky"):
		return c + DIRS[dir]
	return c


## The squares the Flows carry the active Copy over after that step, the last one where it ends; empty: it stays.
func step_drift(dir: int) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	return none if active().traits.has(&"flowstep") else drift(active(), step_square(dir))


func can_step(dir: int) -> bool:
	var u := active()
	var c := step_square(dir)
	if not u.pending.is_empty() and not u.delayed and u.free_steps <= 0:      # it has announced and has had its step
		return false
	return not over and u.held != 2 and u.ap >= step_cost() and inside(c) and ((ground(c) != BLOCK and stander_at(c) == null) or _treads(u, c, DIRS[dir]))


func step(dir: int) -> bool:
	if not can_step(dir):
		return false
	var u := active()
	var paying := [step_cost(), step_movement()]
	u.ap -= paying[0]
	u.pace -= paying[1]
	u.free_steps = maxi(0, u.free_steps - 1)
	u.stepped = true
	u.walked += 1
	_new_action()
	var to := step_square(dir)
	_tread(u, to, DIRS[dir])
	if _open(to):
		if u.traits.has(&"flowstep"):
			_carried[u.index] = true
		_enter(u, to, "move")
	if not u.pending.is_empty() and not u.delayed:              # the last step after an announcement ends the turn
		_settle_falls()
		if u.alive and not over and range(4).any(func(d: int) -> bool: return can_step(d)):
			return true
		_announce_end(u)
		return true
	_after_action()
	return true


## The turn ends with an announcement: the Statues it holds answer.
func _announce_end(u: NxUnit) -> void:
	_settle_falls()
	u.free_steps = 0
	if again == u.index:
		again = -1
	_threat(u)
	if not _check_over():
		_advance()


## The AP skill `i` of `u` costs now: nothing the second time in a turn with `twice`.
func cost_of(u: NxUnit, i: int) -> int:
	return 0 if does(u.skills[i], &"twice") and u.used.count(i) == 1 else int(u.skills[i].cost)


func can_use(i: int) -> bool:
	var u := active()
	if over or i < 0 or i >= u.skills.size() or (not u.pending.is_empty() and not u.delayed) or u.ap < cost_of(u, i):
		return false
	var card: Dictionary = u.skills[i]
	if card.kind in [&"surge", &"usurp"] and (u.delayed and not u.pending.is_empty() or extra_turn()):
		return false                            # one attack waits already, or it would act before anyone could answer it
	var twice: bool = u.traits.has(&"relentless") or does(card, &"twice") or (u.traits.has(&"restless") and card.get("own", false))
	if u.used.count(i) >= maxi(2 if twice else 1, NxMarks.times(card)) or uses_left(u, card) == 0:
		return false
	if card.get("price", false) and not _can_pay(u):
		return false
	match card.kind:
		&"exchange", &"burrow": return not picks(u, card).is_empty()
		&"split": return not u.sprout and _split_square(u).x >= 0
		&"nourish": return living(u.side).size() > 1
		&"stand": return not u.fast
	return true


## Whether the own Copy can be given up for a skill: its fall must not take the last Power of its Statue.
func _can_pay(u: NxUnit) -> bool:
	return u.copy_of < 0 or u.sprout or _statue_of(u) != null and _statue_of(u).hp > FALL_POWER


## The uses a skill with so many a battle has left for all Copies of its monster; -1: as often as it wants.
func uses_left(u: NxUnit, card: Dictionary) -> int:
	if int(card.get("uses", 0)) <= 0 or u.copy_of < 0:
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
	return t.fast or (t.traits.has(&"deepsoil") and _statue_of(t) != null and _statue_of(t).pos == t.pos)


## Whether skills, all or those of one kind, deal this Copy no damage at the moment. Cover against a single blow is none.
func takes_none(t: NxUnit) -> bool:
	return t.guard > 0 or t.traits.has(&"steadfast") or t.traits.has(&"evasive")


## Whether it can be moved only because it takes no damage.
func unrooted(t: NxUnit) -> bool:
	return not t.statue and _rooted(t) and not _stands(t)


## The squares of which a skill of `u` takes one, as its side chooses; empty: it has no such choice. The first is taken when nobody chooses.
func picks(u: NxUnit, card: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if card.has("way"):
		return NxMarks.picks(self, u, card)
	match card.kind:
		&"burrow":                              # every Block of the board
			for at in terrain.size():
				if terrain[at] == BLOCK:
					out.append(Vector2i(at % SIZE, at / SIZE))
		&"exchange":
			for o in living(u.side):
				if o != u and not _stands(o):
					out.append(o.pos)
	return out


## Whether a skill does `word` besides, by itself or by an upgrade.
static func does(card: Dictionary, word: StringName) -> bool:
	return card.get("also", &"") == word or card.get("twists", []).has(word)


## Everything a skill does besides, word by word.
static func besides(card: Dictionary) -> Array:
	return ([card.also] if card.get("also", &"") != &"" else []) + card.get("twists", [])


func _bare(c: Vector2i) -> bool:
	return inside(c) and ground(c) == PLAIN and unit_at(c) == null


## An announced attack as it would be settled now: what its card has on top until it acts. `settled`: this has been done · `via`: from
## another own body (Take Root) · `swell`: what its Copy has given it before.
func settled(u: NxUnit, card: Dictionary) -> Dictionary:
	var out := {settled = true}
	if u.via >= 0 and card.kind == &"surge":
		out.via = u.via
	if card.get("elem", false):
		out.swell = u.stoked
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
	if card.kind == &"usurp" and _waiting_in(u, card, dir) == null:
		return false
	var chosen := picks(u, card)
	if not chosen.is_empty() and not chosen.has(at):
		at = chosen[0]
	u.ap -= cost_of(u, i)
	u.used.append(i)
	if int(card.get("uses", 0)) > 0 and u.copy_of >= 0:
		units[u.copy_of].spent.append(card.id)
	_new_action()
	if card.has("marks"):
		card = NxMarks.begin(self, u, card, dir, at)
		if not u.alive:                         # it ran into Thorns
			_after_action()
			return true
	if card.kind in BattleTerms.SELF_KINDS:
		_log("use", u, "%s uses %s" % [u.name, card.name], 0, u.pos, u.pos)
		events[-1].kind = card.kind
		_on_itself(u, card)
		_after_action()
		return true
	if card.kind == &"surge":
		u.pending = {skill = i, dir = dir}.merged(settled(u, card))
		var free := NxMarks.has(card, "step") + _body_announces(u)
		u.via = -1
		if card.get("elem", false):
			u.stoked = 0
		if again == u.index:                    # Again! gives no turn after an announcement: the attack would act unanswered
			again = -1
		_log("announce", u, "%s announces %s" % [u.name, card.name], 0, u.pos, u.pos + DIRS[dir])
		events[-1].kind = card.kind
		_as_announced(u, card, dir)
		if card.has("marks"):
			NxMarks.announced(self, u, card, dir)
		_settle_falls()
		if free > 0 and u.alive:
			u.free_steps = free
			u.ap = 0
			if range(4).any(func(d: int) -> bool: return can_step(d)):
				return true
		_announce_end(u)
		return true
	if card.kind in BattleTerms.PICK_KINDS:
		_log("use", u, "%s uses %s" % [u.name, card.name], 0, u.pos, at)
		events[-1].kind = card.kind
		if card.kind == &"exchange":
			_exchange(u, unit_at(at))
		else:
			_burrow(u, card, at)
		_after_action()
		return true
	_log("use", u, "%s uses %s" % [u.name, card.name], 0, u.pos, u.pos + DIRS[dir])
	events[-1].kind = card.kind
	if card.kind == &"usurp":
		_usurp(u, _waiting_in(u, card, dir), dir)
		return true
	_apply(u, card, dir)
	if not card.kind in BattleTerms.FROM_BODY:
		u.via = -1
	_after_action()
	return true


## What an announced attack does the moment it is announced (`NxSkill.announces`): by itself and by what its Copy has for all its attacks.
func _as_announced(u: NxUnit, card: Dictionary, dir: int) -> void:
	for what: Dictionary in [card.get("announces", {}), u.announces]:
		if not what.is_empty():
			_announce(u, pending_card(u) if not u.pending.is_empty() else card, dir, what)


## Does `what` to enemy Copies: {pull, push: so many squares · hold, turn: 1 · slow: so many steps of 10 Speed}, to those in the squares of the
## attack or, with `far`, to those so many squares away in all 4 directions from its Copy, with `statue` from its Statue too.
func _announce(u: NxUnit, card: Dictionary, dir: int, what: Dictionary) -> void:
	var hit: Array = []                       # [who, the way away from where it goes out, how far off]
	var take := func(c: Vector2i, away: Vector2i, far: int) -> void:
		var t := stander_at(c)
		if t != null and t.side != u.side and not hit.any(func(x: Array) -> bool: return x[0] == t):
			hit.append([t, away, far])
	var far := int(what.get("far", 0))
	if far > 0:
		for from: Vector2i in [u.pos] + ([_statue_of(u).pos] if what.has("statue") and _statue_of(u) != null else []):
			for k in range(1, far + 1):
				for d in DIRS:
					take.call(from + d * k, d, k)
	else:
		for c in area(u, card, dir):
			take.call(c, _way_out(u, card, dir, c), _squares_from(u.pos, c))
	for x: Array in hit:
		var t: NxUnit = x[0]
		if what.has("hold"):
			_hold_one(t)
		if what.has("slow"):
			_hasten(t, -10 * int(what.slow))
		if what.has("turn") and _turns(t):
			_turn(t, (int(t.pending.dir) + 2) % 4)
	hit.sort_custom(func(x: Array, y: Array) -> bool: return x[2] < y[2])
	if what.has("pull"):                      # the nearest first
		_pulling = true
		for x: Array in hit:
			if x[1] != Vector2i.ZERO:
				_push(x[0], -x[1], int(what.pull))
		_pulling = false
	if what.has("push"):                      # the furthest first
		hit.reverse()
		for x: Array in hit:
			if x[1] != Vector2i.ZERO:
				_push(x[0], x[1], int(what.push))


## HP it did not have before, also when it is hurt: it is no healing.
func _more_hp(u: NxUnit, by: int, why: String) -> void:
	by = _raise_hp(u, by)
	if by > 0:
		_log("heal", u, "%s: +%d HP (%s)" % [u.name, by, why], by, u.pos, u.pos)


## Raises HP as far as the limit of its monster lets it; returns by how much.
func _raise_hp(u: NxUnit, by: int) -> int:
	by = clampi(u.hp_most - u.max_hp, 0, by)
	u.max_hp += by
	u.hp += by
	return by


## Whether something waits that can be turned.
func _turns(t: NxUnit) -> bool:
	return not t.pending.is_empty()


## The waiting attack of `t` faces `dir` from now on.
func _turn(t: NxUnit, dir: int) -> void:
	t.pending.dir = dir
	_log("hold", t, "%s: %s is turned" % [t.name, t.skills[t.pending.skill].name], 0, t.pos, t.pos + DIRS[dir])
	events[-1].kind = &"turned"


## The own Copy falls as the price of a skill; Burst Out, Relight.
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
	var st := _statue_of(u)
	if u.traits.has(&"relight") and st != null and copies_of(st) < st.copies:
		st.next_copy = round_no + 1


## The first free square beside a Copy that could split; `NOWHERE` when there is none.
func _split_square(u: NxUnit) -> Vector2i:
	for d in BESIDE:
		var c := u.pos + DIRS[d]
		if _open(c):
			return c
	return NOWHERE


## Two Copies in place of the one that was the price, on its square and beside it; they act from the next round on.
func _split(u: NxUnit, card: Dictionary) -> void:
	var made: Array[NxUnit] = []
	if u.copy_of >= 0 and _statue_of(u) == null:
		return
	for k in 2:
		var c := u.pos if k == 0 and stander_at(u.pos) == null else _split_square(u)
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


## The first enemy Copy in the squares of the skill whose attack waits and can be touched.
func _waiting_in(u: NxUnit, card: Dictionary, dir: int) -> NxUnit:
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t != null and t.side != u.side and not t.pending.is_empty():
			return t
	return null


## `u` takes the waiting attack of `t` over: `t` has none any more, `u` has announced it, facing `dir`, and its turn ends.
func _usurp(u: NxUnit, t: NxUnit, dir: int) -> void:
	var card := t.skills[t.pending.skill].duplicate()
	card.own = false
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
	if card.get("price", false):
		_give_up(u, card.name)
	match card.kind:
		&"grow":
			_more_hp(u, by, card.name)
		&"quills":
			u.bristling = maxi(1, by)
			_log("hold", u, "%s: an enemy that comes beside it is hurt until its next turn" % u.name)
		&"stand":
			_root(u)
		&"split":
			_split(u, card)
		&"nourish":
			for o in living(u.side):
				if o != u:
					_more_hp(o, by, card.name)
		&"tailwind":
			_give_pace(u, by)
	for word: StringName in besides(card):
		_besides(u, card, word, 0)


## Nothing moves it until its next turn.
func _root(t: NxUnit) -> void:
	t.fast = true
	_log("hold", t, "%s stands fast: nothing moves it until its next turn" % t.name)


## Two Copies change places by a skill; a Flow carries both from their new squares.
func _exchange(u: NxUnit, t: NxUnit) -> void:
	var at := u.pos
	u.pos = t.pos
	t.pos = at
	_log("teleport", u, "", 0, t.pos, u.pos)
	_log("teleport", t, "", 0, u.pos, t.pos)
	_arrive(u)
	_arrive(t)
	_carry(u)
	_carry(t)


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
## is the trait its Element gave it. Last Call: it calls a Copy it misses at once, and that Copy takes a turn at the end of this round.
func _threat(by: NxUnit) -> void:
	for c in pending_area(by):
		var st := statue_at(c)
		if st == null or st.side == by.side or not by.alive:
			continue
		var has: Array[StringName] = st.mould.traits
		if has.has(&"lastcall") and copies_of(st) < st.copies and _call_copy(st, true):
			if copies_of(st) >= st.copies:
				st.next_copy = 0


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
	if over or active() == null or i < 0 or i >= tamer().skills.size() or tamer_left(tamer_side(), i) <= 0 or tamer_actions(tamer_side()) < tamer_price(tamer().skills[i]):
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
	if card.kind == &"bolt" and bolt_owner(side) == null:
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
				&"break": ok = copy and u.side != side and not u.pending.is_empty()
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
	_new_action()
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
			_push(u, c2 - c, int(card.push))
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
				if m.alive and m.side != side and not m.pending.is_empty() and (m == u or flags.has(&"all")):
					_log("hold", m, "%s: %s is broken off" % [m.name, m.skills[m.pending.skill].name])
					events[-1].kind = &"lapse"
					m.pending = {}
					if int(card.damage) > 0:
						_damage(m, int(card.damage), card.name, &"skill")
		&"bolt":
			var owner := bolt_owner(side)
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
func bolt_owner(side: int) -> NxUnit:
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
	_settle_falls()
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


# ---------------------------------------------------------------- skills

## A skill as it is now: wider by what made it grow. One size larger: the next shape of its ladder, a rush 1
## further, and where there is no larger one 1 more damage.
func widened(u: NxUnit, card: Dictionary) -> Dictionary:
	var steps := (u.grown if does(card, &"spreads") else 0) + int(card.get("larger", 0))
	if card.has("way") and card.get("strike", false):
		steps += u.stoked
	if card.get("elem", false):
		steps += int(card.get("swell", u.stoked))
	if steps == 0 or card.has("wide"):         # it is made wider once
		return card
	var c := card.duplicate()
	c.wide = true
	for k in steps:
		if c.has("way"):                        # what goes beyond the largest shape is lost
			c.shape = BattleTerms.grown(c.shape, c.way)
		elif c.kind == &"dash":
			c.reach += 1
		elif BattleTerms.SHAPE_NEXT.has(c.shape):
			c.shape = BattleTerms.SHAPE_NEXT[c.shape]
		else:
			c.base = c.get("base", c.damage)
			c.damage += 1
	return c


## The square a skill of `u` is counted from: its own, or that of its Statue by a word, a mark or another skill.
## While the skill acts it stays what it was at first.
func origin(u: NxUnit, card: Dictionary, dir: int) -> Vector2i:
	if _by == u and _by_card == card.id:
		return _from
	if card.has("at"):                          # held to its squares (`_fix`)
		return card.at
	if card.has("marks"):
		var from := NxMarks.origin(self, u, card, dir)
		if from != NOWHERE:
			return from
	if does(card, &"atstatue") and _statue_of(u) != null:
		return _statue_of(u).pos
	if not card.kind in BattleTerms.FROM_BODY:        # Take Root
		var via := int(card.get("via", -1 if card.has("settled") else u.via))
		if via >= 0 and units[via].alive:
			return units[via].pos
	var here := _acts_at(u, card)
	return _landing(here, dir, int(card.reach)) if does(card, &"stoop") else here


## Every square a skill goes out from at once: that of `origin`, and by a word its Statue (`atboth`) or every own Copy (`atcopies`).
func _origins(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = [origin(u, card, dir)]
	if does(card, &"atboth") and _statue_of(u) != null and not out.has(_statue_of(u).pos):
		out.append(_statue_of(u).pos)
	if does(card, &"atcopies"):
		for o in living(u.side):
			if o != u:
				out.append(o.pos)
	return out


## The way a skill moves who stands on `c`: the way it faces, or outward from the nearest square it goes out from; none on a diagonal.
func _way_out(u: NxUnit, card: Dictionary, dir: int, c: Vector2i) -> Vector2i:
	if not card.shape in BattleTerms.OUTWARD:
		return DIRS[dir]
	var from := Vector2i.ZERO
	var least := 99
	for at in _origins(u, card, dir):
		if _squares_from(at, c) < least:
			least = _squares_from(at, c)
			from = at
	var d := (c - from).sign()
	return d if d.x == 0 or d.y == 0 else Vector2i.ZERO


## The square its Copy will stand on when this skill acts: an announced attack acts after the Flows have carried it.
func _acts_at(u: NxUnit, card: Dictionary) -> Vector2i:
	if card.has("acts") or card.kind != &"surge" or u.statue:
		return u.pos
	var way := drift(u, u.pos, card)
	return way[-1] if not way.is_empty() else u.pos


## The squares the Flows carry `u` over once it is on `from`, as the board stands, the last one where it ends; empty: it stays. `waits`: as this
## attack of it acts, in its next turn.
func drift(u: NxUnit, from: Vector2i, waits := {}) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var rode: Array[Vector2i] = []
	var at := from
	while _is_flow(at) and not rode.has(at) and _flows(u, waits):
		rode.append(at)
		at += DIRS[ground(at) - FLOW_N]
		if not _open(at) and at != u.pos:
			break
		out.append(at)
	return out


## Whether a Flow carries this Copy, now or as its attack `waits` acts, when nothing but what anchors that attack still holds it.
func _flows(u: NxUnit, waits := {}) -> bool:
	if not u.alive or u.statue or u.traits.has(&"sure"):
		return false
	if waits.is_empty():                      # Deep Soil has no part in it: no Flow lies under a Statue
		return u.guard != 2 and (not u.fast or takes_none(u))
	return NxMarks.has(waits, "anchor") == 0 or u.traits.has(&"steadfast") or u.traits.has(&"evasive")


## The squares of a shape from `at`, on the board.
func _cells(at: Vector2i, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var f := DIRS[dir]
	var s := Vector2i(-f.y, f.x)
	for o: Vector2i in BattleTerms.SHAPES[card.shape]:
		var c := at + f * o.x + s * o.y
		if inside(c):
			out.append(c)
	return out


## The squares a skill of `u` takes when it faces `dir`, on the board.
func area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if card.has("cells"):                     # it acts now: what it held as it began
		return card.cells
	match card.kind:
		&"move": return NxMarks.path(self, u, card, dir)
		&"burrow", &"exchange": return picks(u, card)
		&"tide", &"flood":                      # every Flow of the board
			for at in terrain.size():
				if terrain[at] >= FLOW_N and terrain[at] <= FLOW_W:
					out.append(Vector2i(at % SIZE, at / SIZE))
			return out
		&"toll", &"flight":                     # the Copies it moves, wherever they stand
			for o in units:
				if o.alive and not o.statue and (o.side == u.side if card.kind == &"flight" else (o != u and not (o.side == u.side and u.traits.has(&"tollspare")))):
					out.append(o.pos)
			return out
		&"line":                                # between its Copy and its Statue or another own Copy
			for o in units:
				if o.alive and o != u and o.side == u.side and (not o.statue or o.index == u.copy_of):
					var way := o.pos - u.pos
					if way.x == 0 or way.y == 0 or (does(card, &"crossed") and absi(way.x) == absi(way.y)):
						for k in range(1, maxi(absi(way.x), absi(way.y))):
							if not out.has(u.pos + way.sign() * k):
								out.append(u.pos + way.sign() * k)
			return out
	if card.kind in BattleTerms.SELF_KINDS:
		return [u.pos]
	card = widened(u, card)
	if card.kind == &"dash":
		for k in range(1, int(card.reach) + 1):
			var c := u.pos + DIRS[dir] * k
			if not inside(c) or ground(c) == BLOCK:
				break
			out.append(c)
			if not does(card, &"through") and not _met(u, card, c).is_empty():
				break
		return out
	for at in _origins(u, card, dir):
		for c in _cells(at, card, dir):
			if not out.has(c):
				out.append(c)
	if NxMarks.has(card, "first") > 0:        # up to the first monster on the line
		for k in out.size():
			if not _met(u, card, out[k]).is_empty():
				return out.slice(0, k + 1)
	return out


## The squares of a light mark of an announced attack, those around it (`splash`): 1 damage to a Copy, no hit to a Statue.
func light_area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if does(card, &"splash"):
		var cells := area(u, card, dir)
		for c in cells:
			for d in DIRS:
				if inside(c + d) and not cells.has(c + d) and not out.has(c + d):
					out.append(c + d)
	return out


## The announced attack of a Copy as it will act: its card with what was settled when it was announced.
func pending_card(u: NxUnit) -> Dictionary:
	var card: Dictionary = u.skills[u.pending.skill].merged({settled = true, swell = 0})
	for key: String in ["at", "via", "swell"]:
		if u.pending.has(key):
			card[key] = u.pending[key]
	return card


## The light marks of the attack that waits.
func pending_light(u: NxUnit) -> Array[Vector2i]:
	return [] as Array[Vector2i] if u.pending.is_empty() else light_area(u, pending_card(u), u.pending.dir)


## The squares an announced attack will take if nothing but the Flows under it moves its Copy before.
func pending_area(u: NxUnit) -> Array[Vector2i]:
	return [] as Array[Vector2i] if u.pending.is_empty() else area(u, pending_card(u), u.pending.dir)


## What a skill would do if it acted now: a copy of the battle after it, with its events. An announced attack is
## shown as if nobody moved before it acts.
func preview(i: int, dir: int, at := NOWHERE) -> NxBattle:
	var b := clone()
	var u := b.active()
	var card: Dictionary = u.skills[i]
	b._new_action()
	if card.kind in BattleTerms.SELF_KINDS:
		b._on_itself(u, card)
		return b
	if card.kind in BattleTerms.PICK_KINDS:
		if card.kind == &"exchange" and at != NOWHERE:
			b._exchange(u, b.unit_at(at))
		elif card.kind == &"burrow" and at != NOWHERE:
			b._burrow(u, card, at)
		b._settle_falls()
		return b
	b._announced = card.kind == &"surge"
	if card.has("marks"):
		var squares := b.picks(u, card)
		if not squares.is_empty() and not squares.has(at):
			at = squares[0]
		u.used.append(i)
		card = NxMarks.begin(b, u, card, dir, at)
		if not u.alive:
			b._announced = false
			b._settle_falls()
			return b
	if b._announced:
		card = card.merged(b.settled(u, card))
		b._as_announced(u, card, dir)
		if card.has("marks"):
			NxMarks.announced(b, u, card, dir)
		b._new_action()
		b._carry(u)
		b._new_action()
	card = card.merged({acts = true})
	u.ap -= cost_of(units[u.index], i)
	if u.alive:
		b._apply(u, card, dir)
	b._announced = false
	b._settle_falls()
	return b


## The damage a skill of `u` deals to a Copy (what acts at once is held to `AT_ONCE_MOST` as it strikes). A Statue loses
## Power instead.
func skill_damage(u: NxUnit, card: Dictionary) -> int:
	return int(widened(u, card).damage)


## The most a skill at once deals to a Copy: the Strike of a Kin and an own attack as much as their card says, every other
## `AT_ONCE_MOST`. What would make it more in the fight (a size larger, how the target stands, a passive) stays below that.
static func most(card: Dictionary) -> int:
	return maxi(AT_ONCE_MOST, int(card.get("base", card.damage))) if card.get("strike", false) or card.get("own", false) else AT_ONCE_MOST


## What a skill at once is good for by its card alone, wherever it stands: its damage as far as the cap lets it.
static func blow(card: Dictionary) -> int:
	return mini(int(card.damage), most(card))


## What a skill of `u` deals to `t`: more by what the skill does besides and by Blood Scent.
func _damage_to(u: NxUnit, card: Dictionary, t: NxUnit) -> int:
	var d := skill_damage(u, card)
	if t.statue:
		return d
	if does(card, &"held") and t.held in [1, 2] and t.side != u.side:
		d += 1
	if t.hp < t.max_hp and u.traits.has(&"bloodscent"):
		d *= 2
	return d


## The blow of a skill itself, held to what a skill at once may deal (`most`); what comes of it besides is not.
func _blow(t: NxUnit, amount: int, u: NxUnit, card: Dictionary) -> void:
	if t.statue and card.get("strike", false):
		if exposed(t):
			_damage(t, EXPOSED_POWER, "Exposed, " + _cause(u, card), &"exposed")
		return
	_most = most(card)
	_damage(t, amount, _cause(u, card), &"skill")


func _cause(u: NxUnit, card: Dictionary) -> String:
	return "%s of %s" % [card.name, u.name]


func _apply(u: NxUnit, card: Dictionary, dir: int) -> void:
	_struck = []
	_hit_statue = false
	var stoked := u.stoked
	var cells: Array[Vector2i] = []
	if card.has("marks"):
		card = NxMarks.rushes(self, u, card, dir)
		if NxMarks.has(card, "flow") > 0 and card.kind == &"surge":
			cells = area(u, card, dir)
	_from = origin(u, card, dir)
	_by = u
	_by_card = card.id
	_apply_skill(u, card, dir)
	if card.has("marks"):
		NxMarks.struck(self, u, card, dir, cells, stoked)
	if card.kind != &"surge":
		_after_strike(u, card)
	if card.get("price", false) and u.alive:
		_give_up(u, card.name)
	_by = null
	_by_card = &""
	_settle_falls()
	_struck = []


## What its passives have of a skill at once that struck enemy Copies.
func _after_strike(u: NxUnit, card: Dictionary) -> void:
	var foes := _foes_struck(u)
	if foes.is_empty() or not u.alive:
		return
	for x: Array in foes:
		var t: NxUnit = x[0]
		var moved: bool = t.pos != x[1]
		if (int(card.push) != 0 or card.kind == &"move") and moved and not u.chased and u.traits.has(&"pursuit"):
			u.chased = true
			u.free_steps += 1
		if t.alive and int(card.push) < 0 and moved and u.traits.has(&"grip"):
			_damage(t, 1, "%s of %s" % [BattleTerms.TRAITS[&"grip"][0], u.name], &"skill")
	if u.alive and u.traits.has(&"hunt") and foes.any(func(x: Array) -> bool: return not x[0].alive):
		u.ap = maxi(u.ap, u.max_ap)
		u.used.clear()
		_log("ap", u, "%s has all its AP and skills again (Hunt)" % u.name)


## The enemy Copies the skill that acts has struck: [unit, the square it stood on] each.
func _foes_struck(u: NxUnit) -> Array:
	return _struck.filter(func(x: Array) -> bool: return x[0].side != u.side and not x[0].statue)


## Steals 1 AP of the next turn of `t`, once a turn.
func _pilfer(u: NxUnit, t: NxUnit) -> void:
	if t.robbed:
		return
	t.robbed = true
	t.boost -= 1
	u.boost += 1
	_log("ap", u, "%s steals 1 AP of the next turn of %s" % [u.name, t.name])


## The waiting attack of `t`, struck where it `stood`, stays on the squares it held there, wherever its Copy goes. One that leaps first or
## goes out from every own Copy cannot be held.
func _fix(t: NxUnit, stood: Vector2i) -> void:
	if not t.alive or t.pending.is_empty() or t.pending.has("at"):
		return
	var card := pending_card(t)
	if card.kind != &"surge" or does(card, &"atcopies") or does(card, &"stoop"):
		return
	var now := t.pos
	t.pos = stood
	t.pending.at = origin(t, card, t.pending.dir)
	t.pos = now
	_log("hold", t, "%s: %s stays on its squares" % [t.name, card.name])


func _apply_skill(u: NxUnit, card: Dictionary, dir: int) -> void:
	card = widened(u, card)
	if card.kind == &"surge":                 # its squares are settled before a Block breaks or its Copy moves
		card = card.merged({cells = area(u, card, dir)})
		if does(card, &"stoop") and _from != u.pos and int(card.get("via", -1)) < 0:
			_carried[u.index] = true              # no Flow takes it off the square the attack goes out from
			_enter(u, _from, "teleport")
			if not u.alive:
				return
		for c: Vector2i in card.cells:          # clear terrain before resolving movement and new terrain
			if _is_flow(c):
				put_ground(c, PLAIN)
				_log("terrain", null, "%s clears a Flow" % card.name, 0, c, c)
			elif ground(c) == BLOCK:
				_lift_block(c)
				_log("terrain", null, "%s breaks a Block" % card.name, 0, c, c)
				if u.traits.has(&"rubbled"):
					for d in DIRS:
						if inside(c + d) and unit_at(c + d) != null and unit_at(c + d) != u and not unit_at(c + d).statue:
							_damage(unit_at(c + d), 1, "%s of %s" % [BattleTerms.TRAITS[&"rubbled"][0], u.name], &"skill")
	match card.kind:
		&"move":
			NxMarks.move(self, u, card, dir)
		&"dash":
			_dash(u, card, dir)
		&"terrain":
			var block: bool = card.get("lays", &"block") == &"block"
			var kind: int = BLOCK if block else FLOW_N + dir
			for c in area(u, card, dir):
				if _layable(c) and (not block or unit_at(c) == null):
					terrain[_at(c)] = kind
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[kind]], 0, c, c)
		&"delay":
			for c in area(u, card, dir):      # an announced attack of an enemy in its squares acts a turn later, once
				var t := unit_at(c)
				if t != null and t.side != u.side and not t.pending.is_empty() and not t.pending.has("held_up"):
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
		&"breakoff":
			for c in area(u, card, dir):      # every enemy attack that waits there
				var t := unit_at(c)
				if t != null and t.side != u.side and not t.pending.is_empty():
					_log("hold", t, "%s: %s is broken off" % [t.name, t.skills[t.pending.skill].name])
					events[-1].kind = &"lapse"
					t.pending = {}
		&"hold":
			_strike(u, card, dir)
			for x: Array in _foes_struck(u):
				_hold_one(x[0])
		&"tide":
			var ahead := u.pos + DIRS[dir]
			if int(card.reach) > 0 and inside(ahead) and _layable(ahead):
				terrain[_at(ahead)] = FLOW_N + dir
			for c in area(u, card, dir):
				terrain[_at(c)] = FLOW_N + dir
				_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[FLOW_N + dir]], 0, c, c)
		&"toll":
			_toll(u, card, dir)
		&"flight":
			_flight(u, card, dir)
		&"gate":
			_gate(u, card, dir)
		_:
			_strike(u, card, dir)
	for c in light_area(u, card, dir) if card.kind == &"surge" else []:      # the light mark, once the heavy one has struck
		var t := stander_at(c)
		if t != null and t != u:
			_damage(t, LIGHT_DAMAGE, _cause(u, card), &"skill")
	for word: StringName in besides(card):
		_besides(u, card, word, dir)


func _hold_one(t: NxUnit) -> void:
	if not t.alive or t.statue:
		return
	if t.held == 0:
		t.held = 1
		_log("hold", t, "%s is held: it cannot step in its next turn" % t.name)
	else:
		_log("hold", t, "%s cannot be held again so soon" % t.name)


## What a skill does besides, once it has struck: one `word` of `BattleTerms.ALSO`, at once or announced. Words that change its squares,
## its damage or its cost are read where those are made.
func _besides(u: NxUnit, card: Dictionary, word: StringName, dir: int) -> void:
	if not u.alive:
		return
	match word:
		&"fromstatue":
			if _statue_of(u) != null:
				u.via = u.copy_of
		&"rouse":
			u.boost += 1
		&"triumph":
			if _hit_statue:
				u.boost += 2
		&"glide":
			_give_pace(u, 1)
		&"lead":
			var next := _nearest_own(u)
			if next != null:
				_give_pace(next, 1)
		&"ward":
			u.ward = true
		&"hold":
			for x: Array in _foes_struck(u):
				_hold_one(x[0])
		&"holdround":
			for t in _foes_beside(u):
				_hold_one(t)
		&"pilfer":
			for x: Array in _foes_struck(u):
				if x[0].alive:
					_pilfer(u, x[0])
		&"carries":
			for x: Array in _foes_struck(u):
				_carry(x[0])
		&"flarefall":
			for x: Array in _foes_struck(u):
				if not x[0].alive:
					for d in DIRS:
						var o := stander_at(x[1] + d)
						if o != null and o.side != u.side:
							_damage(o, 1, _cause(u, card), &"skill")
		&"block":
			for c in area(u, card, dir):
				if _bare(c):
					terrain[_at(c)] = BLOCK
					_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, c, c)
		&"advance":
			var best := u.pos
			for c in area(u, card, dir):
				if _open(c) and [_along(c, DIRS[dir]), -_aside(c, u.pos, dir)] > [_along(best, DIRS[dir]), -_aside(best, u.pos, dir)]:
					best = c                        # of the furthest the one straight ahead
			if best != u.pos:
				_enter(u, best, "teleport")
		&"spreads":                             # Wild Growth: for all its Copies
			for o in units:
				if o == u or (u.traits.has(&"overgrowth") and u.copy_of >= 0 and (o.index == u.copy_of or o.copy_of == u.copy_of)):
					o.grown += 1


## Damage first, then the fallen are gone, then the others are moved: the one furthest along goes first.
func _strike(u: NxUnit, card: Dictionary, dir: int) -> void:
	var targets: Array[NxUnit] = []
	for c in area(u, card, dir):
		for t in units_at(c):
			# Check cover before any Copy in the same shape can fall, regardless of square order.
			if t.statue and card.get("strike", false) and not exposed(t):
				continue
			if t != u and not _spares(u, card, t):
				targets.append(t)
				if not _struck.any(func(x: Array) -> bool: return x[0] == t):      # a skill that holds has it already
					_struck.append([t, t.pos])
	_hits = maxi(1, int(card.get("hits", 1)))
	for t in targets:
		if t.side == u.side and t.traits.has(&"bodiless"):      # Bodiless: the own side's Copies do not hurt it
			continue
		var amount := _damage_to(u, card, t)
		if amount > 0:
			_blow(t, amount, u, card)
	_hits = 1
	var push := int(card.push)
	if push == 0 or NxMarks.has(card, "throw") > 0:
		return
	var moves: Array = []                     # [a Copy or the square of a Block, the way it goes, its square]
	for c in area(u, card, dir):
		var t := unit_at(c)
		if (t == null or t == u or not t.alive) and (not inside(c) or ground(c) != BLOCK):
			continue
		var d := _way_out(u, card, dir, c)
		if d == Vector2i.ZERO:                  # on a diagonal: struck, not moved
			continue
		if push < 0:
			d = -d
		moves.append([t if t != null else c, d, c])
	moves.sort_custom(func(a, b): return _along(a[2], a[1]) > _along(b[2], b[1]))
	_pulling = push < 0                       # a pull moves no row: what stands between blocks
	for m in moves:
		if m[0] is NxUnit:
			_push(m[0], m[1], absi(push))
		else:
			_move_block(m[0], m[1])
	_pulling = false


## How far a square lies along a direction.
func _along(c: Vector2i, d: Vector2i) -> int:
	return c.x * d.x + c.y * d.y


## How far `c` lies off the line that goes from `from` in the direction `dir`.
func _aside(c: Vector2i, from: Vector2i, dir: int) -> int:
	return absi(_along(c - from, DIRS[(dir + 1) % 4]))


func _dash(u: NxUnit, card: Dictionary, dir: int) -> void:
	_hits = maxi(1, int(card.get("hits", 1)))
	if does(card, &"through"):                # over everyone in its way, onto the last free square
		var last := u.pos
		for c in area(u, card, dir):
			for t in _met(u, card, c):
				_struck.append([t, c])
				_blow(t, _damage_to(u, card, t), u, card)
			if stander_at(c) == null:
				last = c
		if last != u.pos and u.alive:
			_enter(u, last, "dash")
		_hits = 1
		return
	for k in int(card.reach):
		var c := u.pos + DIRS[dir]
		if not inside(c) or ground(c) == BLOCK:
			break
		var met := _met(u, card, c)
		for t in met:
			_struck.append([t, c])
			_blow(t, _damage_to(u, card, t), u, card)
			if t.alive and int(card.push) != 0:
				_push(t, DIRS[dir], absi(int(card.push)))
		if not met.is_empty():
			break
		_enter(u, c, "dash")
		if not u.alive or u.pos != c:            # a Flow has carried it off
			break
	_hits = 1


# ---------------------------------------------------------------- moving and damage

## Moves a Copy square by square, as far as the way is free; nothing hurts on the way. What stands in the way of
## a push is pushed on (`_shove_on`): the whole row moves. A Statue stands, and a guarded Copy (Steadfast) too.
func _push(t: NxUnit, d: Vector2i, squares: int) -> void:
	if d == Vector2i.ZERO:                    # no way to go
		return
	if _stands(t) and not (t.statue and _statue_goes(t)):
		_log("hold", t, "%s stands" % t.name if t.statue or t.guard != 2 else "%s holds (Guard)" % t.name)
		return
	if t.statue:
		squares = 1
		_carried[t.index] = true
	for k in squares:
		if not t.alive:
			return
		var c := t.pos + d
		if not inside(c) or ground(c) == BLOCK:
			return
		var other := _in_way(t, c)
		if other != null and (_pulling or not _shove_on(other, d) or _in_way(t, c) != null):
			return
		t.shoved = true
		_enter(t, c, "push")


## What stands in the way of a push is pushed on 1 square, and what stands behind it too: the whole row moves, as
## far as the edge, a Block or who stands fast lets it. False when it could not move.
func _shove_on(o: NxUnit, d: Vector2i) -> bool:
	if not o.alive or (_stands(o) and not (o.statue and _statue_goes(o))):
		return false
	var c := o.pos + d
	if not inside(c) or ground(c) == BLOCK:
		return false
	var next := _in_way(o, c)
	if next != null and not _shove_on(next, d):
		return false
	if _in_way(o, c) != null:
		return false
	if o.statue:
		_carried[o.index] = true
	o.shoved = true
	_enter(o, c, "push")
	return o.pos != c - d


## Whether a Statue can be moved now: by its own side alone, 1 square per action, as the Copy that acts moves own Statues by its pushes or by
## its pulls.
func _statue_goes(st: NxUnit) -> bool:
	return _by != null and _by.side == st.side and not _carried.has(st.index) and _by.traits.has(&"statuepull" if _pulling else &"statuepush")


## A push or a pull moves a Block: it is heavy and goes one square, whatever the skill says. A blocked way leaves
## it where it is. What it comes to stand on stays under it; the Flows carry it on as they carry a Copy.
func _move_block(c: Vector2i, d: Vector2i) -> void:
	if not inside(c) or ground(c) != BLOCK:
		return
	var to := _slide_block(c, d)
	var rode: Array[Vector2i] = []
	while to != c and int(under.get(to, PLAIN)) >= FLOW_N and not rode.has(to):
		rode.append(to)
		c = to
		to = _slide_block(c, DIRS[under[c] - FLOW_N])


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


## A Copy has come onto a square, whoever moved it: who comes into the squares of a waiting attack of Metal (`barbs`) or beside one with
## Thorns is hurt, once a turn. Nothing lies under a Statue: where one comes to stand a Flow vanishes.
func _arrive(u: NxUnit) -> void:
	if u.statue and ground(u.pos) != PLAIN:
		put_ground(u.pos, PLAIN)
		_log("terrain", null, "A Flow vanishes under %s" % u.name, 0, u.pos, u.pos)
	if not u.alive or u.statue or u.cut == serial:
		return
	for o in units:
		if o.alive and o.side != u.side and not o.pending.is_empty() and NxMarks.has(o.skills[o.pending.skill], "barbs") > 0 and u.pos in pending_area(o):
			_cut(o, u, 1, "%s of %s" % [o.skills[o.pending.skill].name, o.name])
			return
	for o in units:
		if o.alive and o.bristling > 0 and o.side != u.side and _steps_apart(o, u) == 1:
			_cut(o, u, o.bristling, "Thorns of %s" % o.name)
			return


## `u` has run into what `o` has out: whoever moved it there, `o` has hurt it.
func _cut(o: NxUnit, u: NxUnit, amount: int, cause: String) -> void:
	u.cut = serial
	_uncapped = true
	_damage(u, amount, cause, &"skill", o)
	_uncapped = false


## A Flow moves the Copy on it one square its way, and where it comes onto another that one carries it on, until the Flows end or something is
## in the way. Each Flow carries it once per action, so a ring of them ends. It is carried alone: no row moves. A square that is not
## free (the edge, a Block, a Copy on it) keeps it where it is.
func _carry(u: NxUnit) -> void:
	if not _is_flow(u.pos) or _carried.has(u.index) or not _flows(u):
		return
	var rode: Array = _ridden.get_or_add(u.index, [])
	var c := u.pos + DIRS[ground(u.pos) - FLOW_N]
	if rode.has(u.pos) or not _open(c):
		return
	rode.append(u.pos)
	_log("flow", u, "%s is carried by a Flow" % u.name)
	u.shoved = true
	_enter(u, c, "push")


## A Copy loses HP. Announced attacks take their card's Power. A fallen Copy and a Strike on an exposed
## Statue take Power directly. The edge fells everything. `by`: who deals it, where that is not the Copy whose skill acts.
func _damage(t: NxUnit, amount: int, cause: String, kind: StringName = &"", by := _by) -> void:
	var held_to := _most
	_most = AT_ONCE_MOST
	if not t.alive:
		return
	var sure := kind == &"edge" or kind == &"power" or kind == &"exposed"
	if not sure:
		if kind != &"skill" or amount <= 0 or (t.statue and not _announced):
			return
		if t.guard > 0:
			_log("damage", t, "%s: no damage (%s, Guard)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if not t.statue and _unhurt(t):
			_log("damage", t, "%s: no damage (%s)" % [t.name, cause], 0, t.pos, t.pos)
			return
		if t.ward:
			t.ward = false
			_log("damage", t, "%s: no damage (%s, Cover)" % [t.name, cause], 0, t.pos, t.pos)
			return
	var loss := t.hp if kind == &"edge" else amount
	if t.statue and not sure:
		loss = maxi(HIT_POWER, _hits)
	elif not sure and not _announced and not _uncapped:
		loss = mini(loss, held_to)
	if not sure and not t.statue and t.brace:
		loss = maxi(0, loss - (2 if t.traits.has(&"monolith") else 1))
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
		return
	t.alive = false
	t.pending = {}
	bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != t.index)      # its tamer's Bolt lapses with it
	_log("fall", t, "%s falls" % t.name)
	_lapse_via(t)
	if not sure and not t.statue and not t.felled.is_empty() and by != null and by.side != t.side:
		_falls.append([t, by])
	_catch_on_fall(t)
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


## Who fell does something to who felled it (`NxUnit.felled`: {damage, home, onto}), once the skill has ended and in the order they fell.
## Its damage is that of nobody: what the fall of the other does in turn hurts no one. Who has fallen meanwhile is spared; who cannot be
## moved stays where it is.
func _settle_falls() -> void:
	while not _falls.is_empty():
		var fall: Array = _falls.pop_front()
		var t: NxUnit = fall[0]
		var by: NxUnit = fall[1]
		if by.alive and t.felled.has("damage"):
			var before := [_announced, _uncapped, _by]
			_announced = false
			_uncapped = true
			_by = null
			_damage(by, int(t.felled.damage), "%s, which it felled" % t.name, &"skill")
			_announced = before[0]
			_uncapped = before[1]
			_by = before[2]
		if t.felled.has("home") and by.alive and _statue_of(by) != null:
			var st := _statue_of(by)
			for c: Vector2i in [st.pos] + BESIDE.map(func(d: int) -> Vector2i: return st.pos + DIRS[d]):
				if by.pos == c or _open(c):
					_sent(by, c, t)
					break
		if t.felled.has("onto") and by.alive and _open(t.pos):
			_sent(by, t.pos, t)


## `u` is moved over to `c` by what `t` does as it falls.
func _sent(u: NxUnit, c: Vector2i, t: NxUnit) -> void:
	if u.pos == c:
		return
	if _stands(u):
		_log("hold", u, "%s stands" % u.name)
		return
	_log("hold", u, "%s is moved by %s, which it felled" % [u.name, t.name])
	u.shoved = true
	_enter(u, c, "teleport")


## The Copies of a fallen Statue vanish.
func _vanish_copies(st: NxUnit) -> void:
	for u in units:
		if u.copy_of != st.index or not u.alive:
			continue
		u.alive = false
		u.pending = {}
		bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != u.index)
		_log("fall", u, "%s vanishes with its Statue" % u.name)
		_lapse_via(u)


## An attack that goes out from `t` (Take Root) lapses with it.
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


## Whether a blow does nothing to it: Steadfast against announced attacks, Evasive against skills at once.
func _unhurt(t: NxUnit) -> bool:
	return t.traits.has(&"steadfast" if _announced else &"evasive")


## A side has lost whose last Statue fell.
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
	return statues_of(side).is_empty()


# ---------------------------------------------------------------- the show board

## Sets a Copy of the monster `m` for `side` on the square `c`, which no Copy holds, without a Statue; it takes a turn in the
## round that is running. Null when the square is not free.
func put_copy(side: int, m: NxUnit, c: Vector2i) -> NxUnit:
	if not inside(c) or ground(c) == BLOCK or stander_at(c) != null:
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
## where nothing stands; a Flow not under a Statue.
func put_ground(c: Vector2i, kind: int, element: StringName = &"") -> bool:
	if not inside(c) or (kind == BLOCK and unit_at(c) != null) or (kind != PLAIN and statue_at(c) != null):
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


# ---------------------------------------------------------------- what single skills and passives do

## The furthest free square within `reach` ahead of `from`, over everything; `from` itself when there is none.
func _landing(from: Vector2i, dir: int, reach: int) -> Vector2i:
	for k in range(reach, 0, -1):
		if _open(from + DIRS[dir] * k):
			return from + DIRS[dir] * k
	return from


## Whether a skill passes over `t` although it stands in its squares.
func _spares(u: NxUnit, card: Dictionary, t: NxUnit) -> bool:
	return t.side == u.side and (NxMarks.has(card, "spare") > 0 or card.kind in BattleTerms.BOARD_KINDS)


static func _squares_from(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func _own_beside(u: NxUnit) -> Array[NxUnit]:
	return living(u.side).filter(func(o: NxUnit) -> bool: return o != u and _steps_apart(o, u) == 1)


## A Statue has called `u`.
func _body_called(u: NxUnit) -> void:
	if u.traits.has(&"everhot"):
		u.stoked += 2
	if u.traits.has(&"eager"):
		u.boost += 2
	if u.traits.has(&"seedflight") and round_no > 0:
		u.pace_next += 2
	if u.traits.has(&"wellspring"):
		u.boost += 1
	u.pace_next += int(u.traits.has(&"breeze"))
	var first: bool = u.copy_of < 0 or units[u.copy_of].called <= 1
	if u.traits.has(&"firstspark") and first:
		u.stoked += 1
	if u.traits.has(&"sapling") and not first:
		_raise_hp(u, 1)
	if u.traits.has(&"dusk") and not first:
		NxMarks.cover(self, u)
	if u.traits.has(&"cairn") and u.copy_of >= 0:
		for d in BESIDE:
			var c := units[u.copy_of].pos + DIRS[d]
			if _bare(c) and c != u.pos:
				terrain[_at(c)] = BLOCK
				_log("terrain", null, "%s: %s" % [BattleTerms.TRAITS[&"cairn"][0], TERRAIN_NAMES[BLOCK]], 0, c, c)
				break


## What its passives add to the Speed a Copy acts by, as the round begins.
func _body_speed(u: NxUnit) -> int:
	return 20 * int(u.traits.has(&"stormspeed")) + 20 * int(u.traits.has(&"warmup") and round_no == 2)


## It announces an attack: the free steps it may take after it.
func _body_announces(u: NxUnit) -> int:
	if u.traits.has(&"bankedheat"):
		_root(u)
	u.brace = u.brace or u.traits.has(&"kilnwall")
	if u.traits.has(&"burrs") and NxMarks.once(self, u, "burrs"):
		u.bristling = maxi(1, u.bristling)
	return int(u.traits.has(&"updraft") and NxMarks.once(self, u, "updraft"))


## Whether a step onto the taken square `c` pushes on what is there.
func _treads(u: NxUnit, c: Vector2i, d: Vector2i) -> bool:
	if not u.traits.has(&"trample"):
		return false
	if ground(c) == BLOCK:
		return inside(c + d) and ground(c + d) != BLOCK and unit_at(c + d) == null
	return stander_at(c) != null and _gives_way(stander_at(c), d)


## Whether a push of 1 would move `o` and the row behind it.
func _gives_way(o: NxUnit, d: Vector2i) -> bool:
	var c := o.pos + d
	if _stands(o) or not inside(c) or ground(c) == BLOCK:
		return false
	return _in_way(o, c) == null or _gives_way(_in_way(o, c), d)


func _tread(u: NxUnit, c: Vector2i, d: Vector2i) -> void:
	if not _treads(u, c, d):
		return
	if ground(c) == BLOCK:
		_move_block(c, d)
	else:
		_push(stander_at(c), d, 1)


## A Copy could stand here now.
func _open(c: Vector2i) -> bool:
	return inside(c) and ground(c) != BLOCK and stander_at(c) == null


## Its Copy and the Block on `at` change places.
func _burrow(u: NxUnit, card: Dictionary, at: Vector2i) -> void:
	_struck = []
	var left := u.pos
	var its_look: Variant = block_look.get(_at(at))
	_lift_block(at)
	_carried[u.index] = true                  # it comes up where the Block lay, whatever is under it
	_by = u
	_enter(u, at, "teleport")
	if unit_at(left) == null:
		if ground(left) != PLAIN:
			under[left] = ground(left)
		terrain[_at(left)] = BLOCK
		if its_look != null:
			block_look[_at(left)] = its_look
		_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, left, left)
	if u.alive and int(card.push) > 0:        # everything on the 4 squares around goes outward
		for d in DIRS:
			var t := unit_at(u.pos + d)
			if t != null:
				_push(t, d, int(card.push))
			else:
				_move_block(u.pos + d, d)
	for word: StringName in besides(card):
		_besides(u, card, word, 0)
	_by = null


func _foes_beside(u: NxUnit) -> Array[NxUnit]:
	var out: Array[NxUnit] = []
	for d in DIRS:
		var t := unit_at(u.pos + d)
		if t != null and not t.statue and t.side != u.side:
			out.append(t)
	return out


## Every other Copy goes the way it faces, each its own way: a row is not moved twice.
func _toll(u: NxUnit, card: Dictionary, dir: int) -> void:
	var f := DIRS[dir]
	var cells := area(u, card, dir)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _along(a, f) > _along(b, f))
	for c in cells:
		_struck.append([unit_at(c), c])
	for x: Array in _struck.duplicate():
		var t: NxUnit = x[0]
		var left := mini(int(card.push), int(card.push) - _along(t.pos - x[1], f))
		if t.alive and left > 0:
			_push(t, f, left)
		if u.traits.has(&"tollpin") and t.alive and t.side != u.side:
			_hold_one(t)


## Every own Copy flies the way it faces.
func _flight(u: NxUnit, card: Dictionary, dir: int) -> void:
	var f := DIRS[dir]
	var own := living(u.side)
	own.sort_custom(func(a: NxUnit, b: NxUnit) -> bool: return _along(a.pos, f) > _along(b.pos, f))
	for o in own:
		for k in int(card.reach):
			var c := o.pos + f
			if u.traits.has(&"flightpush") and inside(c) and stander_at(c) != null and stander_at(c).side != u.side:
				_shove_on(stander_at(c), f)
			if not o.alive or not _open(c):
				break
			_enter(o, c, "dash")
		if o.alive and u.traits.has(&"flighthaste"):
			_hasten(o, HASTE_MOST)


## Pushes who stands in its squares, the furthest first, and lays a Block where it is free then.
func _gate(u: NxUnit, card: Dictionary, dir: int) -> void:
	var cells := area(u, card, dir)
	cells.reverse()
	for c in cells:
		var t := unit_at(c)
		if t != null:
			_struck.append([t, c])
			_push(t, DIRS[dir], int(card.push))
	for c in cells:
		if _bare(c):
			terrain[_at(c)] = BLOCK
			_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[BLOCK]], 0, c, c)
