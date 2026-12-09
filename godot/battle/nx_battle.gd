class_name NxBattle
extends RefCounted
## The rules of the battle (docs/battle.md): the whole state of a battle and every way to change it.
## No view, no input: the screen and the AI call `step`, `use_skill` and `end_turn` and read `events`.

## The side of the board in squares, odd: 7, or 5 for one monster against one. Whoever starts a battle sets it
## first (`board_size`); all battles alive at one time share it.
static var SIZE := 7


## The board a battle of `team` monsters a side is fought on.
static func board_size(team: int) -> int:
	return 5 if team <= 1 else 7
## A Current carries north, east, south or west: `CURRENT_N + direction`.
enum {PLAIN, BLOCK, HARM, SPRING, CURRENT_N, CURRENT_E, CURRENT_S, CURRENT_W, SEAL}
const TERRAIN_NAMES: Array[String] = ["Plain", "Block", "Harm Ground", "Spring", "Current north", "Current east", "Current south", "Current west", "Seal Ground"]
## Squares a tamer skill takes around the square it is aimed at.
const TAMER_SHAPES := {
	&"single": [Vector2i.ZERO],
	&"plus": [Vector2i.ZERO, Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)],
	&"square": [Vector2i.ZERO, Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)],
}
## North, east, south, west.
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const DIR_NAMES: Array[String] = ["north", "east", "south", "west"]

var terrain := PackedByteArray()
var units: Array[NxUnit] = []
var round_no := 0
## Unit indices in the order of this round.
var queue: Array[int] = []
var turn := 0
## Counts the turns begun; tells a monster's new turn from the one before.
var serial := 0
var over := false
## 0 or 1; 2 is a draw.
var winner := -1
## What happened since the list was last cleared: {type, unit, text, amount, from, to}. A step is a `move`, being
## moved a `push`; `use`, `announce` and `resolve` carry the square of the monster and the square it faces.
var events: Array[Dictionary] = []
## The tamer of each side: {skills: cards, used: the index of a skill once for every use in this battle, actions:
## how many skills beside the Seal it may use in a battle, spent: how many it has, passives: names of
## `NxContent.TAMER_PASSIVES`, quick_used, reserve: an NxUnit that waits outside or null, swapped}; no skills, no
## tamer. `NxBuild.tamer` makes one.
var tamers: Array[Dictionary] = [new_tamer(), new_tamer()]
## The side whose tamer acts in the turn of an enemy (Quick Hand), set for that one use. -1: the side whose turn it is.
var quick := -1
## Its wild monsters on Seal Ground are caught at 2 HP or less (Firm Seal).
var seal_firm := false
## Side 2 are wild monsters: one that falls on Seal Ground is caught.
var wild := false
## Indices of the caught monsters.
var caught: Array[int] = []
## The last round in which Seal Ground lies.
var seal_until := 0
## Blocks that rose with a Walled Seal: they go when the Seal Ground goes.
var seal_walls: Array[Vector2i] = []
## What a moved Block stands on: square → the terrain under it. A Block on Plain has no entry.
var under := {}
## The Element of the board, by which its terrain is drawn. Empty: a board without one.
var board_element: StringName = &""
## The Element whose look the board has: that of the board, or one drawn for a board without an Element.
var board_look: StringName = &""
## The look of Harm Ground and of a Block that a monster laid: index of the square → the Element of that monster.
## A square without an entry takes the look of the board. A look changes no rule.
var harm_look := {}
var block_look := {}
## The side whose Binding Seal lies: its enemies pay 1 AP more for a step that starts on Seal Ground. -1: none.
var seal_bind := -1
## Bolts a tamer has announced: {cells, damage, unit, side, scorch}; each strikes at the start of the next turn of
## the monster in whose turn it was called.
var bolts: Array[Dictionary] = []
## The monster that takes another turn at once when its turn ends (Again!). -1: none.
var again := -1
## Monsters a Current has carried in the action that is running: a Current carries each once per action.
## Where the Tree of Life of each side stands at the start, and the round in which a fallen one stands again (0:
## it stands, or the battle has none).
var tree_home: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(-1, -1)]
var tree_back: Array[int] = [0, 0]
## A side pays its steps with AP and keeps its Tempo; it chooses, and the choice stays until it is changed.
var steps_with_ap: Array[bool] = [false, false]
## The edge falls: at the start of round `EDGE_FIRST` and of every `EDGE_EVERY`-th round after it the outermost
## ring of the board falls with all that stands on it, until one square is left. `rings`: how many fell.
const EDGE_FIRST := 10
const EDGE_EVERY := 5
var edge_falls := false
var rings := 0
## The statue battle (a test, godot/README.md): every monster has a Statue that calls its Copies; only announced
## attacks hit, each hit counts 1, and the side whose last Statue falls has lost. `create_statues` makes one.
var statues := false
## An announced attack is acting: only then a Tree of Life takes damage.
var _announced := false
## The monsters that fell, in order.
var _fell: Array[int] = []
var _carried := {}
## The monster whose skill is acting, for what its passives add to the moves of that skill.
var _by: NxUnit = null
## A pull is moving monsters: in a statue battle it moves no row.
var _pulling := false


## A battle of two teams on a board drawn from `seed`. Side 0 starts on the bottom row, side 1 on the top row.
static func new_tamer(skills: Array = []) -> Dictionary:
	return {skills = skills, used = [], actions = 99, spent = 0, passives = [], quick_used = false, reserve = null, swapped = false, stage = 1}


## The Tree of Life: its HP, the damage every monster of its side takes when it falls, the rounds until it stands
## again.
## The damage the fall of a Tree of Life deals to every monster of its side, by the stage of that side (1 to 4).
const TREE_HARM: Array[int] = [2, 3, 4, 5]
const TREE_ROUNDS := 3


## `trees`: every side has a Tree of Life in front of its middle start square, and Wardens grow. `element`: the
## Element whose board it is (that of a wild monster; none: the even board). `home`: the home advantage of side 1,
## 0 to 2: so many Harm Ground and Wardens more in the half of side 0. A board is drawn anew until a way without
## damage leads from one side to the other.
static func create(team_a: Array[NxUnit], team_b: Array[NxUnit], seed: int, trees := true, element: StringName = &"", home := 0) -> NxBattle:
	var b := NxBattle.new()
	b.board_element = element
	b.board_look = element
	b.terrain = make_board(seed, element)
	var mid := SIZE / 2
	var xs := [mid, mid - 2, mid + 2]
	for side in 2:
		var team := team_a if side == 0 else team_b
		for i in team.size():
			var u := team[i]
			u.index = b.units.size()
			u.side = side
			u.slot = i
			u.pos = Vector2i(xs[i % 3], SIZE - 1) if side == 0 else Vector2i(SIZE - 1 - xs[i % 3], 0)
			u.hp = u.max_hp
			u.pace = u.tempo
			b.units.append(u)
			b.terrain[b._at(u.pos)] = PLAIN
	if not trees:
		return b
	b.edge_falls = true
	var monsters := b.units.size()
	for k in 80:
		if k > 0:                                # no way without damage: another board
			b.units.resize(monsters)
			b.terrain = make_board(seed + k * 7919, element)
			for u in b.units:
				b.terrain[b._at(u.pos)] = PLAIN
		for side in 2:
			var at := Vector2i(mid, SIZE - 2) if side == 0 else Vector2i(SIZE - 1 - mid, 1)
			b.terrain[b._at(at)] = PLAIN
			b.tree_home[side] = at
			b._plant(side, at)
		b._grow_wardens(seed + k * 7919, 1 + (board_list(element).count(WARDEN) if k < 40 else 0))      # after many tries: the one pair only
		b._home_field(seed + k * 7919, home)
		if b.open_way():
			break
	return b


## Blocks and Currents on the board of a statue battle (the board of 5 × 5: 2 of each); it holds nothing else.
## Each lies on a square drawn for it alone, anywhere: the board has no sides.
const STATUE_BLOCKS := 6
const STATUE_CURRENTS := 4
## The order in which a Statue looks for the square of a Copy beside it: north, west, south, east (`DIRS`).
const BESIDE: Array[int] = [0, 3, 2, 1]
## What the sides still have to set before the battle starts: the Statues, in the order of the Tempo of their
## monsters, the lowest first: {side, slot, mould}. `place_squares` names where, `place` sets one; `start` follows
## when it is empty.
var placing: Array[Dictionary] = []
## Copies with HP, to be tried: &"": a Copy falls to one hit of an announced attack and nothing else hurts it ·
## &"small": a Copy has a third of the HP of its monster (rounded up); an announced attack deals half its damage
## (rounded up) to Copies and a hit to a Statue, and a skill that acts at once deals its damage to Copies ·
## &"cards": the same with the HP of the monster and the damage on the cards as they are.
var copy_hp: StringName = &""
const COPY_HP_NAMES := {&"": "one hit", &"small": "HP, small numbers", &"cards": "HP, numbers of the cards"}
var _rng := RandomNumberGenerator.new()


## A statue battle: every monster of a team is the mould of a Statue, which the sides set before round 1, and
## each Statue calls the Copies its monster starts with beside it. The board holds Blocks and Currents alone;
## there is no Tree of Life, no Warden, no aura and no tamer. Skills that lay Harm Ground or a Spring are left
## out, and a monster without an announced attack takes the one of its Element.
static func create_statues(team_a: Array[NxUnit], team_b: Array[NxUnit], seed: int, hp: StringName = &"") -> NxBattle:
	var b := NxBattle.new()
	b.statues = true
	b.edge_falls = true
	b.copy_hp = hp
	b._rng.seed = seed + 31
	b.terrain.resize(SIZE * SIZE)
	var blocks := 2 if SIZE < 7 else STATUE_BLOCKS
	for k in blocks + (2 if SIZE < 7 else STATUE_CURRENTS):
		var free: Array[int] = []
		for at in b.terrain.size():
			if b.terrain[at] == PLAIN:
				free.append(at)
		b.terrain[free[b._rng.randi_range(0, free.size() - 1)]] = BLOCK if k < blocks else CURRENT_N + b._rng.randi_range(0, 3)
	var teams: Array = [team_a, team_b]
	for side in 2:
		for i in teams[side].size():
			_mould(teams[side][i], side)
			b.placing.append({side = side, slot = i, mould = teams[side][i]})
	b.placing.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:      # who sets later has seen more. A tie: side
		if x.mould.tempo != y.mould.tempo:                                   # two first, then the later slot
			return x.mould.tempo < y.mould.tempo
		if x.side != y.side:
			return x.side > y.side
		return x.slot > y.slot)
	return b


## Makes a monster the mould of the Copies of a statue battle.
static func _mould(m: NxUnit, side: int) -> void:
	m.side = side
	m.aura = &""
	m.aura_wide = false
	m.aura_strong = false
	var cards: Array[Dictionary] = []
	for c in m.skills:
		if not (c.kind == &"terrain" and c.get("lays", &"harm") in [&"harm", &"spring"]):
			cards.append(c)
	if not cards.any(func(c: Dictionary) -> bool: return c.kind == &"surge" or c.kind == &"leap"):
		var sp := NxContent.species(m.species)
		var own: StringName = &"rend"
		if sp != null and NxContent.tree(sp.element) != null:
			for id in NxContent.tree(sp.element).skills:
				if NxContent.skill(id).kind == &"surge":
					own = id
					break
		cards.append(NxContent.card(own))
	m.skills = cards


func _raise_statue(side: int, slot: int, m: NxUnit, at: Vector2i) -> NxUnit:
	var st := NxUnit.new()
	st.index = units.size()
	st.side = side
	st.slot = slot
	st.sprite = true                          # no turn
	st.statue = true
	st.species = m.species
	st.name = "Statue of %s" % m.name
	st.max_hp = maxi(1, m.statue_hits)
	st.hp = st.max_hp
	st.statue_moves = m.statue_moves
	st.copies = maxi(1, m.copies)
	st.copy_rounds = maxi(1, m.copy_rounds)
	st.mould = m
	st.pos = at
	terrain[_at(at)] = PLAIN
	units.append(st)
	return st


## The free Plain squares inside the outermost ring: where a Statue may be drawn or set.
func _free_inner() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(1, SIZE - 1):
		for x in range(1, SIZE - 1):
			if ground(Vector2i(x, y)) == PLAIN and unit_at(Vector2i(x, y)) == null:
				out.append(Vector2i(x, y))
	return out


## Where the first Statue of `placing` may be set.
func place_squares() -> Array[Vector2i]:
	return _free_inner() if not placing.is_empty() else ([] as Array[Vector2i])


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
		if u.alive and u.copy_of == st.index:
			n += 1
	return n


## A Statue calls a Copy of its monster onto the first free square beside it, north, west, south, east. False
## while none of the four is free: then no Copy comes.
func _call_copy(st: NxUnit) -> bool:
	var best := Vector2i(-1, -1)
	for dir in BESIDE:
		var c := st.pos + DIRS[dir]
		if inside(c) and ground(c) != BLOCK and unit_at(c) == null:
			best = c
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
	u.max_hp = 1
	if copy_hp == &"small":
		u.max_hp = maxi(1, ceili(st.mould.max_hp / 3.0))
	elif copy_hp == &"cards":
		u.max_hp = maxi(1, st.mould.max_hp)
	u.hp = u.max_hp
	u.ap = 0
	u.pace = u.tempo
	units.append(u)
	_log("summon", u, "%s calls %s" % [st.name, u.name], 0, best, best)
	return true


## A Warden: it belongs to no side (`NEUTRAL`) and has no turn; it has HP and the aura Thorn Hide, which hurts
## the monsters of both sides, and can be struck and moved like a Sprite.
const NEUTRAL := 2
const WARDEN_HP := 4
## The rounds a Sprite stands, the one it is called in counted.
const SPRITE_ROUNDS := 3


## Pairs of Wardens, mirrored through the centre, on free Plain squares between the start rows.
func _grow_wardens(seed: int, pairs := 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 7919
	var mid := SIZE / 2
	for p in pairs:
		var free: Array[Vector2i] = []
		for y in range(1 if SIZE < 7 else 2, mid + 1):
			for x in SIZE:
				var c := Vector2i(x, y)
				var twin := Vector2i(SIZE - 1 - x, SIZE - 1 - y)
				if (y < mid or x < mid) and ground(c) == PLAIN and ground(twin) == PLAIN and unit_at(c) == null and unit_at(twin) == null:
					free.append(c)
		if free.is_empty():
			return
		var at: Vector2i = free[rng.randi_range(0, free.size() - 1)]
		_warden(at)
		_warden(Vector2i(SIZE - 1 - at.x, SIZE - 1 - at.y))


func _warden(c: Vector2i) -> void:
	var s := NxUnit.new()
	s.index = units.size()
	s.side = NEUTRAL
	s.slot = 97
	s.sprite = true
	s.species = &"warden"
	s.name = "Warden"
	s.max_hp = WARDEN_HP
	s.hp = WARDEN_HP
	s.aura = &"thorns"
	s.pos = c
	units.append(s)


## The home advantage of side 1: for every point one square of Harm Ground and one Warden more in the half of side 0,
## between its start row and the middle.
func _home_field(seed: int, home: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 104729
	for k in home * 2:
		var free: Array[Vector2i] = []
		for y in range(SIZE / 2 + 1, SIZE - 1):
			for x in SIZE:
				if ground(Vector2i(x, y)) == PLAIN and unit_at(Vector2i(x, y)) == null:
					free.append(Vector2i(x, y))
		if free.is_empty():
			return
		var at: Vector2i = free[rng.randi_range(0, free.size() - 1)]
		if k % 2 == 0:
			terrain[_at(at)] = HARM
			_set_look(at, HARM)
		else:
			_warden(at)


## A way leads from a monster of side 0 to the start row of side 1 on which nothing hurts: no Block, no Harm Ground, no
## Tree of Life or Warden in the way and no square next to a Warden.
func open_way() -> bool:
	var shut := {}
	for u in units:
		if u.alive and u.sprite:
			shut[u.pos] = true
			if u.side == NEUTRAL:
				for d in DIRS:
					shut[u.pos + d] = true
	var seen := {}
	var open: Array[Vector2i] = []
	for u in units:
		if u.alive and u.side == 0 and not u.sprite:
			open.append(u.pos)
			seen[u.pos] = true
	while not open.is_empty():
		var c: Vector2i = open.pop_front()
		if c.y == 0:
			return true
		for d in DIRS:
			var to := c + d
			if inside(to) and not seen.has(to) and not shut.has(to) and ground(to) != BLOCK and ground(to) != HARM:
				seen[to] = true
				open.append(to)
	return false


func _plant(side: int, at: Vector2i) -> void:
	var t := NxUnit.new()
	t.index = units.size()
	t.side = side
	t.slot = 98
	t.sprite = true                           # no turn, and a side with nothing else has lost
	t.tree = true
	t.species = &"tree"
	t.name = "Tree of Life"
	t.pos = at
	_dress_tree(t)
	units.append(t)
	tree_back[side] = 0


## What the tamer of its side gives a Tree of Life: the announced attacks it stands (1; Deep Roots 2, Ancient
## Roots 3; counted as its HP) and an aura (Living Tree: Lifesap; Thorned Tree: Thorn Hide, which goes first).
func _dress_tree(t: NxUnit) -> void:
	var p: Array = tamers[t.side].passives
	t.max_hp = 3 if p.has(&"roots3") else (2 if p.has(&"roots2") else 1)
	t.hp = t.max_hp
	t.aura = &"thorns" if p.has(&"tree_thorns") else (&"lifesap" if p.has(&"tree_life") else &"")


## The damage the fall of the tree of `side` deals to each of its monsters.
func tree_harm(side: int) -> int:
	return TREE_HARM[clampi(int(tamers[side].get("stage", 1)), 1, 4) - 1]


## A Warden in a list of what lies on a board.
const WARDEN := -1
## What every board holds, in pairs, beside its pair of Wardens: the least to be pushed against and the least
## that hurts. The small board takes the first only; its Wardens are what hurts there.
const BOARD_CORE: Array[int] = [BLOCK, HARM, BLOCK, HARM]
## What the Element of a board adds, in pairs; the small board takes the first only. Without an Element: the even
## board.
const BOARD_THEMES := {
	&"": [HARM, BLOCK, SPRING, CURRENT_N],
	&"elem_fire": [HARM, HARM, BLOCK, CURRENT_N],
	&"elem_water": [CURRENT_N, SPRING, CURRENT_N, HARM],
	&"elem_wood": [HARM, WARDEN, SPRING, HARM],
	&"elem_earth": [BLOCK, BLOCK, HARM, SPRING],
	&"elem_metal": [HARM, BLOCK, HARM, BLOCK],
	&"elem_wind": [CURRENT_N, CURRENT_N, BLOCK, HARM],
	&"elem_shadow": [HARM, WARDEN, HARM, BLOCK],
	&"elem_thunder": [BLOCK, HARM, CURRENT_N, HARM],
}


## The pairs that lie on a board of `element` at the size set.
static func board_list(element: StringName = &"") -> Array[int]:
	var theme: Array = BOARD_THEMES.get(element, BOARD_THEMES[&""])
	var out: Array[int] = []
	out.append_array(BOARD_CORE.slice(0, 1 if SIZE < 7 else 4))
	out.append_array(theme.slice(0, 1 if SIZE < 7 else 4))
	return out


## A board mirrored through its centre: the pairs of `board_list`; the start rows stay empty.
static func make_board(seed: int, element: StringName = &"") -> PackedByteArray:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var t := PackedByteArray()
	t.resize(SIZE * SIZE)
	# the upper half and the left of the middle row; the other half mirrors it. Blocks keep off the row in front of
	# the start squares, so that no monster starts walled in.
	var free: Array[Vector2i] = []
	var mid := SIZE / 2
	for y in range(1, mid + 1):
		for x in SIZE:
			if (y < mid or x < mid) and not (y == 1 and x == mid):      # not where a Tree of Life stands
				free.append(Vector2i(x, y))
	var lies := board_list(element).filter(func(k: int) -> bool: return k != WARDEN)
	lies.sort_custom(func(a: int, b: int) -> bool: return a == BLOCK and b != BLOCK)      # Blocks first: they have the fewest places
	for kind: int in lies:
		var pool := free.filter(func(c: Vector2i) -> bool: return kind != BLOCK or c.y > 1 or SIZE < 7)
		if pool.is_empty():
			continue
		var c: Vector2i = pool[rng.randi_range(0, pool.size() - 1)]
		free.erase(c)
		var twin := kind
		if kind == CURRENT_N:                 # a Current in any direction; its twin carries the other way
			var dir := rng.randi_range(0, 3)
			kind = CURRENT_N + dir
			twin = CURRENT_N + (dir + 2) % 4
		t[c.y * SIZE + c.x] = kind
		t[(SIZE - 1 - c.y) * SIZE + (SIZE - 1 - c.x)] = twin
	return t


func clone() -> NxBattle:
	var b := NxBattle.new()
	b.terrain = terrain.duplicate()
	b.under = under.duplicate()
	b.board_element = board_element
	b.board_look = board_look
	b.harm_look = harm_look.duplicate()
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
	b._fell = _fell.duplicate()
	b.tree_home = tree_home.duplicate()
	b.steps_with_ap = steps_with_ap.duplicate()
	b.tree_back = tree_back.duplicate()
	b.quick = quick
	b.seal_firm = seal_firm
	b.wild = wild
	b.caught = caught.duplicate()
	b.seal_until = seal_until
	b.seal_walls = seal_walls.duplicate()
	b.edge_falls = edge_falls
	b.statues = statues
	b.placing = placing.duplicate()
	b.copy_hp = copy_hp
	b.rings = rings
	b.seal_bind = seal_bind
	b.bolts = bolts.duplicate()
	b.again = again
	b.over = over
	b.winner = winner
	return b


func start() -> void:
	for st in units:                          # a Statue that starts with fewer Copies than it may have calls the next
		if st.statue:
			st.next_copy = 1 + st.copy_rounds if copies_of(st) < st.copies else 0
			if copies_of(st) < mini(st.mould.copies_start, st.copies):      # one it starts with found no square
				st.next_copy = 1
	for u in units:                           # the tamers are known only now
		if u.tree:
			_dress_tree(u)
	_next_round()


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


## The outermost ring falls: what stands on it falls with it, whatever guards it, and nothing on it is caught.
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
				seal_walls.erase(Vector2i(x, y))
	rings += 1
	_log("round", null, "The edge of the board falls")
	for u in units:
		if u.marker.x >= 0 and not inside(u.marker):
			u.marker = Vector2i(-1, -1)
	for u in gone:
		_damage(u, u.hp, "the edge fell", &"edge")


func _at(c: Vector2i) -> int:
	return c.y * SIZE + c.x


## The Element whose look the Harm Ground or the Block on `c` takes.
func look(c: Vector2i) -> StringName:
	return (block_look if ground(c) == BLOCK else harm_look).get(_at(c), board_look)


## Notes whose look what was just laid on `c` takes: `by` laid it, or the board (a tamer, the board itself) with null.
func _set_look(c: Vector2i, kind: int, by: NxUnit = null) -> void:
	if kind != HARM and kind != BLOCK:
		return
	var sp := NxContent.species(by.species) if by != null else null
	var looks := block_look if kind == BLOCK else harm_look
	if sp == null or sp.element == board_look:
		looks.erase(_at(c))
	else:
		looks[_at(c)] = sp.element


func ground(c: Vector2i) -> int:
	return terrain[_at(c)]


func unit_at(c: Vector2i) -> NxUnit:
	for u in units:
		if u.alive and u.pos == c:
			return u
	return null


func living(side: int) -> Array[NxUnit]:
	var out: Array[NxUnit] = []
	for u in units:
		if u.alive and u.side == side and not u.sprite:
			out.append(u)
	return out


# ---------------------------------------------------------------- auras

## Whether a square lies in the aura of `owner`: its 4 neighbours, all 8 with the wider aura.
func in_aura(owner: NxUnit, c: Vector2i) -> bool:
	if owner.aura == &"":                     # a Tree of Life has none
		return false
	return _aura_from(owner, owner.pos, c)


## The same with the owner standing on `at`.
func _aura_from(owner: NxUnit, at: Vector2i, c: Vector2i) -> bool:
	if owner.aura == &"":
		return false
	var d := (c - at).abs()
	if owner.aura_wide:
		return maxi(d.x, d.y) == 1
	return d.x + d.y == 1


func aura_squares(owner: NxUnit) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var c := owner.pos + Vector2i(dx, dy)
			if inside(c) and in_aura(owner, c):
				out.append(c)
	return out


## The living monster with the aura `kind` whose aura covers the square: an enemy of `side` when `hostile`,
## otherwise an ally other than `except`.
func _aura_over(c: Vector2i, kind: StringName, side: int, hostile: bool, except: NxUnit = null) -> NxUnit:
	for o in units:
		if o.alive and o.aura == kind and o != except and (o.side != side) == hostile and in_aura(o, c):
			return o
	return null


## How strongly an aura of `kind` lies on a square: 0 without one, 1, or 2 under a stronger aura. For an enemy of
## `side` when `hostile`, otherwise for an ally other than `except`.
func _aura_power(c: Vector2i, kind: StringName, side: int, hostile: bool, except: NxUnit = null) -> int:
	var power := 0
	for o in units:
		if o.alive and o.aura == kind and o != except and (o.side != side) == hostile and in_aura(o, c):
			power = maxi(power, 2 if o.aura_strong else 1)
	return power


## Whether `u` takes no damage of `kind` (&"collision" or &"thorns") at all: by its own passives, by a Bastion
## (collisions; Harm Ground too when stronger), a Plating (Harm Ground; collisions too when stronger) or a Bulwark beside it (collisions).
func _spared(u: NxUnit, kind: StringName) -> bool:
	if kind == &"collision":
		if u.traits.has(&"highflight"):
			return true
		if _aura_power(u.pos, &"bastion", u.side, false, u) >= 1 or _aura_power(u.pos, &"plating", u.side, false, u) >= 2:
			return true
		for o in units:
			if o.alive and o != u and o.side == u.side and o.traits.has(&"bulwark") and absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y) == 1:
				return true
		return false
	if u.traits.has(&"aloft") or u.traits.has(&"untouchable"):
		return true
	return _aura_power(u.pos, &"plating", u.side, false, u) >= 1 or _aura_power(u.pos, &"bastion", u.side, false, u) >= 2


# ---------------------------------------------------------------- the round

func _next_round() -> void:
	round_no += 1
	if edge_falls and round_no >= EDGE_FIRST and (round_no - EDGE_FIRST) % EDGE_EVERY == 0 and SIZE - 2 * rings > 1:
		_fall_edge()
		if _check_over():
			return
	for side in 2:                            # a fallen Tree of Life stands again, on the free square nearest its own
		if tree_back[side] > 0 and round_no >= tree_back[side]:
			var best := Vector2i(-1, -1)
			for y in SIZE:
				for x in SIZE:
					var c := Vector2i(x, y)
					var d := absi(c.x - tree_home[side].x) + absi(c.y - tree_home[side].y)
					if inside(c) and ground(c) != BLOCK and unit_at(c) == null and (best.x < 0 or d < absi(best.x - tree_home[side].x) + absi(best.y - tree_home[side].y)):
						best = c
			if best.x >= 0:
				_plant(side, best)
				_log("summon", units[-1], "The Tree of Life of side %d stands again" % (side + 1), 0, best, best)
	for s in units:                           # a Sprite stands its rounds and no longer
		if s.alive and s.fades > 0 and round_no >= s.fades:
			s.alive = false
			_log("fall", s, "A Sprite fades")
	if round_no > seal_until:                 # Seal Ground lasts its rounds and no longer
		for k in terrain.size():
			if terrain[k] == SEAL:
				terrain[k] = PLAIN
		for c: Vector2i in under.keys():
			if under[c] == SEAL:
				under.erase(c)
		for c in seal_walls:
			_lift_block(c)
		seal_walls.clear()
		seal_bind = -1
	if statues:                               # a Statue that misses a Copy calls one when its rounds are over
		for st in units.duplicate():
			if st.alive and st.statue and st.next_copy > 0 and round_no >= st.next_copy and _call_copy(st):
				st.next_copy = round_no + st.copy_rounds if copies_of(st) < st.copies else 0
	var first := (round_no + 1) % 2          # ties: the sides take turns to go first, side 0 in round 1
	var lead: Array = [tamers[0].passives.has(&"first"), tamers[1].passives.has(&"first")]
	if lead[0] != lead[1]:                    # First Move: that side, always
		first = 0 if lead[0] else 1
	if statues:                               # the order of a tie never turns round: between an announcement and its
		first = 0                               # attack every other Copy has had a turn
	var order: Array[NxUnit] = []
	for u in units:
		if u.alive and not u.sprite:
			order.append(u)
	order.sort_custom(func(a: NxUnit, b: NxUnit) -> bool:
		if a.tempo != b.tempo:
			return a.tempo > b.tempo
		if a.side != b.side:
			return a.side == first
		return a.slot < b.slot)
	queue.clear()
	for u in order:
		queue.append(u.index)
	for u in order:                           # Overdrive: a second turn, after everyone has had one
		if u.twice:
			u.twice = false
			queue.append(u.index)
	turn = 0
	_log("round", null, "Round %d" % round_no)
	if edge_round() == round_no + 1:
		_log("round", null, "The edge of the board falls at the start of the next round")
	if queue.is_empty():                      # a statue battle in which no Copy stands: the round passes
		_next_round()
		return
	_begin_turn()


## The start of a turn: the announced attack acts, a Current carries, a Spring heals, then the AP are there.
func _begin_turn() -> void:
	var u := active()
	serial += 1
	u.used.clear()
	u.stepped = false
	u.stride = false
	u.held = [0, 2, 3, 0][u.held]             # held for this turn; after it one turn in which nothing can hold it
	u.free_steps = (1 if u.traits.has(&"skitter") else 0) + _aura_power(u.pos, &"slipstream", u.side, false, u)
	if u.shoved and u.traits.has(&"stubborn"):          # Stubborn: moved since its last turn began
		u.free_steps += 1
	u.shoved = false
	u.guard = 0
	_carried.clear()
	var still := u.still
	u.still = 0
	if still == 2 and not u.pending.is_empty():
		_log("hold", u, "%s: %s lapses (Stillness)" % [u.name, u.skills[u.pending.skill].name])
		u.pending = {}
	if not u.pending.is_empty():
		var p := u.pending
		u.pending = {}
		var card: Dictionary = u.skills[p.skill]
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
	if not u.alive:
		_advance()
		return
	_carried.clear()
	_carry(u)
	if _check_over():
		return
	if not u.alive:
		_advance()
		return
	if still > 0:
		u.ap = 0
		_log("hold", u, "%s sits out this turn (Stillness)" % u.name)
		_advance()
		return
	if ground(u.pos) == SPRING and u.hp < u.max_hp:
		var healed := mini(3 if u.traits.has(&"springfed") else 1, u.max_hp - u.hp)
		u.hp += healed
		_log("heal", u, "%s: +%d HP (Spring)" % [u.name, healed], healed)
	var sap := mini(_aura_power(u.pos, &"lifesap", u.side, false, u), u.max_hp - u.hp)
	if sap > 0:
		u.hp += sap
		_log("heal", u, "%s: +%d HP (Lifesap)" % [u.name, sap], sap)
	u.ap = u.max_ap
	if u.boost > 0:
		u.ap += u.boost
		_log("ap", u, "%s: +%d AP (gathered)" % [u.name, u.boost])
		u.boost = 0
	if round_no == 1 and u.traits.has(&"eager"):
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Eager)" % u.name)
	if u.traits.has(&"regrowth") and u.hp * 2 < u.max_hp:
		u.hp += 1
		_log("heal", u, "%s: +1 HP (Regrowth)" % u.name, 1)
	if round_no == 1 and tamers[u.side].passives.has(&"head"):
		u.ap += 1
		_log("ap", u, "%s: +1 AP (Head Start)" % u.name)
	var wind := _aura_power(u.pos, &"gale", u.side, false, u)
	if wind > 0:
		u.ap += wind
		_log("ap", u, "%s: +%d AP (Tailwind)" % [u.name, wind])
	var chill := _aura_power(u.pos, &"chill", u.side, true)
	if chill > 0:
		u.ap = maxi(0, u.ap - chill)
		_log("ap", u, "%s: −%d AP (Chill)" % [u.name, chill])
	var scorch := _aura_power(u.pos, &"scorch", u.side, true)
	if scorch > 0:
		_damage(u, scorch, "Scorch")
		if _check_over():
			return
		if not u.alive:
			_advance()


func _advance() -> void:
	if over:
		return
	if turn < queue.size() and again == queue[turn] and units[again].alive:
		again = -1                              # Again!: the same monster takes another turn at once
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
	if not over:
		_advance()


# ---------------------------------------------------------------- actions

## What a step of the active monster costs in AP. A step is paid with 1 Tempo while the monster has any left, then
## with 1 AP, or with AP from the start when its side chose so (`steps_with_ap`); a hostile Mire and a Binding Seal add 1 AP each. The first step of a turn with Skitter and the second
## square of a Long Stride are free. A step paid with AP that starts in a square of an announced attack takes all
## the AP the monster has left.
func step_cost() -> int:
	var u := active()
	if u.free_steps > 0 or u.stride:
		return 0
	var bound := 1 if seal_bind >= 0 and seal_bind != u.side and ground(u.pos) == SEAL else 0
	var with_ap := u.pace <= 0 or steps_with_ap[u.side]
	var cost := (1 if with_ap else 0) + bound + _aura_power(u.pos, &"mire", u.side, true)
	if with_ap and marked(u.pos):             # out of an announced attack: all the AP it has left
		return maxi(cost, u.ap)
	return cost


## Whether a square lies in an announced attack, whoever announced it.
func marked(c: Vector2i) -> bool:
	for o in units:
		if o.alive and not o.pending.is_empty() and pending_area(o).has(c):
			return true
	return false


## The Tempo the next step takes: 1 while there is any left, and the step is not a free one.
func step_tempo() -> int:
	var u := active()
	if u.free_steps > 0 or u.stride:
		return 0
	return 1 if u.pace > 0 and not steps_with_ap[u.side] else 0


func can_step(dir: int) -> bool:
	var u := active()
	var c := u.pos + DIRS[dir]
	return not over and u.held != 2 and u.ap >= step_cost() and inside(c) and ground(c) != BLOCK and unit_at(c) == null


func step(dir: int) -> bool:
	if not can_step(dir):
		return false
	var u := active()
	var paid := not u.stride and u.free_steps <= 0
	u.ap -= step_cost()
	u.pace -= step_tempo()
	if not u.stride and u.free_steps > 0:
		u.free_steps -= 1
	u.stride = paid and u.traits.has(&"stride")       # Long Stride: one payment, two squares
	u.stepped = true
	_carried.clear()
	_enter(u, u.pos + DIRS[dir], "move", not u.traits.has(&"bristling"))
	_after_action()
	return true


## The damage a step in `dir` would deal to the active monster (Harm Ground, a hostile Thorn Hide).
func step_harm(dir: int) -> int:
	var x := clone()
	var hp := x.active().hp
	var me := x.active()
	x.step(dir)
	return hp - me.hp


func can_use(i: int) -> bool:
	var u := active()
	if over or i < 0 or i >= u.skills.size() or u.used.count(i) >= (2 if u.traits.has(&"relentless") else 1) or u.ap < int(u.skills[i].cost):
		return false
	if u.skills[i].kind == &"marker" and u.marker.x >= 0:        # the way back needs a free square
		return ground(u.marker) != BLOCK and (unit_at(u.marker) == null or unit_at(u.marker) == u)
	return true


## Uses skill `i` of the active monster in a direction. An announced attack ends the turn.
func use_skill(i: int, dir: int) -> bool:
	if not can_use(i):
		return false
	var u := active()
	var card: Dictionary = u.skills[i]
	u.ap -= int(card.cost)
	u.used.append(i)
	_carried.clear()
	u.stride = false
	if card.kind == &"gather":
		if int(card.reach) > 0 and u.hp < u.max_hp:
			var healed := mini(int(card.reach), u.max_hp - u.hp)
			u.hp += healed
			_log("heal", u, "%s: +%d HP (%s)" % [u.name, healed, card.name], healed)
		u.boost += int(card.damage)
		_log("use", u, "%s uses %s: +%d AP in its next turn" % [u.name, card.name, int(card.damage)], 0, u.pos, u.pos)
		_after_action()
		return true
	if card.kind == &"wind":
		u.pace = u.tempo
		if int(card.reach) > 0 and u.hp < u.max_hp:
			var mended := mini(int(card.reach), u.max_hp - u.hp)
			u.hp += mended
			_log("heal", u, "%s: +%d HP (%s)" % [u.name, mended, card.name], mended)
		u.boost += int(card.damage)
		_log("announce", u, "%s uses %s: its Tempo is full again" % [u.name, card.name], 0, u.pos, u.pos)
		_advance()
		return true
	if card.kind == &"overdrive":
		u.twice = true
		u.boost += int(card.damage)
		_log("announce", u, "%s uses %s: two turns in the next round" % [u.name, card.name], 0, u.pos, u.pos)
		_advance()
		return true
	if card.kind == &"surge" or card.kind == &"leap":
		u.pending = {skill = i, dir = dir}
		_log("announce", u, "%s announces %s" % [u.name, card.name], 0, u.pos, u.pos + DIRS[dir])
		var static_field := _aura_power(u.pos, &"static", u.side, true)
		if static_field > 0:                    # Static: announcing in the aura hurts
			_damage(u, static_field, "Static")
			if _check_over():
				return true
		_advance()
		return true
	_log("use", u, "%s uses %s" % [u.name, card.name], 0, u.pos, u.pos + DIRS[dir])
	_apply(u, card, dir)
	_after_action()
	return true


# ---------------------------------------------------------------- the tamer

## The side whose tamer acts now.
func tamer_side() -> int:
	return quick if quick >= 0 else active().side


func tamer() -> Dictionary:
	return tamers[tamer_side()]


## Skills beside the Seal the tamer of `side` may still use in this battle.
func tamer_actions(side: int) -> int:
	return int(tamers[side].actions) - int(tamers[side].spent)


## The fallen monster of `side` Second Wind would call back: the one that fell last.
func fallen(side: int) -> NxUnit:
	for k in range(_fell.size() - 1, -1, -1):
		var u := units[_fell[k]]
		if u.side == side and not u.gone:
			return u
	return null


## The reserve can be called in the turn of an own monster, once per battle: it takes the place and the turn of
## that monster, which leaves the battle.
func can_reserve() -> bool:
	var t: Dictionary = tamers[active().side]
	return not over and quick < 0 and t.reserve != null and not t.swapped


func use_reserve() -> bool:
	if not can_reserve():
		return false
	var out := active()
	var t: Dictionary = tamers[out.side]
	t.swapped = true
	var u: NxUnit = (t.reserve as NxUnit).clone()
	u.index = units.size()
	u.side = out.side
	u.slot = out.slot
	u.pos = out.pos
	u.hp = u.max_hp
	u.pace = u.tempo
	out.alive = false
	out.gone = true
	out.pending = {}
	bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != out.index)
	_log("tamer", null, "The tamer of side %d calls %s for %s" % [out.side + 1, u.name, out.name], 0, out.pos, out.pos)
	_log("fall", out, "%s leaves the battle" % out.name)
	_fade_sprites(out)
	units.append(u)
	_log("summon", u, "%s enters and takes the turn" % u.name, 0, u.pos, u.pos)
	queue[turn] = u.index
	_begin_turn()
	return true


## A tamer skill can be used in the turn of an own monster as often per battle as its card says (once, more by
## the tree); it costs no AP.
func can_tamer(i: int) -> bool:
	if over or i < 0 or i >= tamer().skills.size() or tamer_left(tamer_side(), i) <= 0:
		return false
	if tamer().skills[i].id != &"seal" and tamer_actions(tamer_side()) <= 0:
		return false
	return not tamer_targets(i).is_empty()


## The uses tamer skill `i` of `side` has left in this battle.
func tamer_left(side: int, i: int) -> int:
	var t: Dictionary = tamers[side]
	return int(t.skills[i].get("uses", 1)) - t.used.count(i)


## The squares tamer skill `i` can be aimed at.
func tamer_targets(i: int) -> Array[Vector2i]:
	var card: Dictionary = tamer().skills[i]
	var side := tamer_side()
	var flags: Array = card.get("flags", [])
	var out: Array[Vector2i] = []
	if card.kind == &"rally":
		if quick >= 0:
			return out                         # it acts on the monster whose turn it is: not in an enemy's turn
		return [active().pos]
	if card.kind == &"revive" and fallen(side) == null:
		return out
	for y in SIZE:
		for x in SIZE:
			var c := Vector2i(x, y)
			if not inside(c):
				continue
			var u := unit_at(c)
			var ok := false
			match card.kind:
				&"terrain": ok = (ground(c) == PLAIN or (ground(c) == HARM and flags.has(&"over_harm"))) and (card.lays != &"block" or u == null)
				&"nudge": ok = u != null
				&"mend": ok = u != null and u.side == side and not u.sprite and u.hp < u.max_hp
				&"now": ok = u != null and u.side == side and not u.pending.is_empty()
				&"break": ok = u != null and u.side != side and not u.pending.is_empty()
				&"bolt": ok = ground(c) != BLOCK
				&"guard": ok = u != null and u.side == side and not u.sprite and u.guard == 0
				&"trade": ok = u != null and u.side == side and not u.sprite and not tamer_second(i, c).is_empty()
				&"still": ok = u != null and u.side != side and not u.sprite and u.still == 0
				&"revive": ok = u == null and ground(c) != BLOCK
			if ok:
				out.append(c)
	return out


## A Nudge needs a second square: where the monster is moved to.
func tamer_second(i: int, c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var card: Dictionary = tamer().skills[i]
	if card.kind == &"nudge":
		for d in DIRS:
			out.append(c + d)
	elif card.kind == &"trade":
		for o in units:
			if o.alive and o.pos != c and (o.side == tamer_side() or card.get("flags", []).has(&"any")):
				out.append(o.pos)
	return out


## The squares a tamer skill takes when aimed at `c`.
func tamer_area(i: int, c: Vector2i) -> Array[Vector2i]:
	return _shape_at(tamer().skills[i].shape, c)


func _shape_at(shape: StringName, c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for o: Vector2i in TAMER_SHAPES.get(shape, TAMER_SHAPES[&"single"]):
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
	if card.id != &"seal":
		t.spent += 1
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
			_lay(card, c, squares, flags, side)
		&"nudge":
			_push(u, c2 - c, int(card.push), int(card.damage))
		&"mend":
			for sq in squares:
				var m := unit_at(sq)
				if m != null and m.side == side and not m.sprite and m.hp < m.max_hp:
					var healed := mini(int(card.damage), m.max_hp - m.hp)
					m.hp += healed
					_log("heal", m, "%s: +%d HP (%s)" % [m.name, healed, card.name], healed)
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
					m.pending = {}
					var attack: Dictionary = m.skills[p.skill].duplicate()
					attack.damage = int(attack.damage) + int(card.damage)
					_log("resolve", m, "%s: %s acts" % [m.name, attack.name], 0, m.pos, m.pos + DIRS[p.dir])
					_announced = true
					_apply(m, attack, p.dir)
					_announced = false
		&"break":
			for m in units:
				if m.alive and m.side != side and not m.pending.is_empty() and (m == u or flags.has(&"all")):
					_log("hold", m, "%s: %s is broken off" % [m.name, m.skills[m.pending.skill].name])
					m.pending = {}
					if int(card.damage) > 0:
						_damage(m, int(card.damage), card.name)
		&"bolt":
			var owner := me if me.side == side else _next_of(side)
			bolts.append({cells = squares, damage = int(card.damage), unit = owner.index, side = side, scorch = flags.has(&"scorch"), name = card.name})
			_log("announce", null, "%s will strike at the start of the next turn of %s" % [card.name, owner.name], 0, c, c)
		&"guard":
			for sq in squares:
				var m := unit_at(sq)
				if m != null and m.side == side and not m.sprite:
					m.guard = 2 if flags.has(&"firm") else 1
					_log("hold", m, "%s is guarded until its next turn" % m.name)
		&"trade":
			var o := unit_at(c2)
			u.pos = c2
			o.pos = c
			_log("teleport", u, "%s and %s trade places" % [u.name, o.name], 0, c, c2)
			_log("teleport", o, "", 0, c2, c)
			_arrive(u, c)
			_arrive(o, c2)
		&"still":
			u.still = 2 if flags.has(&"hush") else 1
			_log("hold", u, "%s will sit out its next turn" % u.name)
		&"revive":
			var old := fallen(side)
			old.gone = true
			var back := old.clone()
			back.index = units.size()
			back.alive = true
			back.gone = true
			back.hp = mini(back.max_hp, maxi(1, int(card.damage)))
			back.pos = c
			back.pending = {}
			back.marker = Vector2i(-1, -1)
			back.guard = 0
			back.still = 0
			units.append(back)
			_log("summon", back, "%s returns with %d HP" % [back.name, back.hp], 0, c, c)
			if flags.has(&"ready"):
				queue.append(back.index)
			_arrive(back, c)
	_after_action()
	return true


## The own monster of `side` whose turn comes next.
func _next_of(side: int) -> NxUnit:
	for k in range(turn + 1, queue.size()):
		if units[queue[k]].alive and units[queue[k]].side == side:
			return units[queue[k]]
	return living(side)[0]


## A tamer lays terrain: a Drawing Seal pulls first, a Walled Seal raises Blocks around it afterwards; a Spring may
## heal who stands on it, a Block may hurt who stands next to it.
func _lay(card: Dictionary, c: Vector2i, squares: Array[Vector2i], flags: Array, side: int) -> void:
	var kind: int = {&"block": BLOCK, &"spring": SPRING, &"harm": HARM}.get(card.lays, SEAL)
	if flags.has(&"pull"):
		for k in [1, 2]:
			for d in DIRS:
				var m := unit_at(c + d * k)
				if m != null:
					_push(m, -d, 1)
	var laid: Array[Vector2i] = []
	for sq in squares:
		var free := ground(sq) == PLAIN or (ground(sq) == HARM and flags.has(&"over_harm"))
		if free and (kind != BLOCK or unit_at(sq) == null):
			terrain[_at(sq)] = kind
			_set_look(sq, kind)
			laid.append(sq)
			_log("terrain", null, "", 0, sq, sq)
	if kind == SEAL:
		seal_until = maxi(seal_until, round_no + int(card.reach) - 1)
		if flags.has(&"bind"):
			seal_bind = side
		if flags.has(&"firm_seal"):
			seal_firm = true
		if flags.has(&"walls"):
			for sq in squares:
				for d in DIRS:
					var w := sq + d
					if inside(w) and not w in squares and ground(w) == PLAIN and unit_at(w) == null:
						terrain[_at(w)] = BLOCK
						_set_look(w, BLOCK)
						seal_walls.append(w)
						_log("terrain", null, "", 0, w, w)
	elif kind == SPRING and int(card.damage) > 0:
		for sq in laid:
			var m := unit_at(sq)
			if m != null and m.hp < m.max_hp:
				var healed := mini(int(card.damage), m.max_hp - m.hp)
				m.hp += healed
				_log("heal", m, "%s: +%d HP (%s)" % [m.name, healed, card.name], healed)
	elif kind == HARM and int(card.damage) > 0:
		for sq in laid:
			var m := unit_at(sq)
			if m != null and not _spared(m, &"thorns"):
				_damage(m, int(card.damage), card.name, &"thorns")
	elif kind == BLOCK and int(card.damage) > 0:
		var hit: Array[NxUnit] = []
		for sq in laid:
			for d in DIRS:
				var m := unit_at(sq + d)
				if m != null and not m in hit:
					hit.append(m)
		for m in hit:
			_damage(m, int(card.damage), card.name)


## A Bolt strikes everyone on its squares.
func _strike_bolt(bolt: Dictionary) -> void:
	_log("resolve", null, "%s strikes" % bolt.name, 0, bolt.cells[0], bolt.cells[0])
	for c: Vector2i in bolt.cells:
		var m := unit_at(c)
		if m != null:
			_damage(m, int(bolt.damage), bolt.name, &"skill")
		if bolt.scorch and ground(c) == PLAIN:
			terrain[_at(c)] = HARM
			_set_look(c, HARM)
			_log("terrain", null, "", 0, c, c)


func _after_action() -> void:
	if _check_over():
		return
	if not active().alive:
		_advance()


## The squares a skill of `u` takes when it faces `dir`, on the board.
func area(u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if card.kind == &"marker":
		return [u.pos if u.marker.x < 0 else u.marker]
	if card.kind == &"jump":
		for k in range(int(card.reach), 0, -1):
			var c := u.pos + DIRS[dir] * k
			if inside(c) and ground(c) != BLOCK and unit_at(c) == null:
				return [c]
		return out
	if card.kind == &"dash" or card.kind == &"leap":
		for k in range(1, int(card.reach) + 1):
			var c := u.pos + DIRS[dir] * k
			if not inside(c) or ground(c) == BLOCK:
				break
			out.append(c)
			if unit_at(c) != null:
				break
		return out
	var f := DIRS[dir]
	var s := Vector2i(-f.y, f.x)
	for o: Vector2i in NxContent.SHAPES[card.shape]:
		var c := u.pos + f * o.x + s * o.y
		if inside(c):
			out.append(c)
	return out


## The squares an announced attack will take if its monster stays where it is.
func pending_area(u: NxUnit) -> Array[Vector2i]:
	if u.pending.is_empty():
		return []
	return area(u, u.skills[u.pending.skill], u.pending.dir)


## What a skill would do if it acted now: a copy of the battle after it, with its events. An announced attack is
## shown as if nobody moved before it acts.
func preview(i: int, dir: int) -> NxBattle:
	var b := clone()
	b._apply(b.active(), b.active().skills[i], dir)
	return b


## The damage a skill of `u` deals: a Frenzy beside it adds to what acts at once, a Dread takes from all; Fierce
## adds 1 at once, Raptor 2 to a rush.
func skill_damage(u: NxUnit, card: Dictionary) -> int:
	var d := int(card.damage)
	if d <= 0:
		return d
	var instant: bool = card.kind == &"strike" or card.kind == &"dash" or card.kind == &"swap"
	if instant:
		d += _aura_power(u.pos, &"frenzy", u.side, false, u) + (1 if u.traits.has(&"fierce") else 0)
		for o in units:                         # Pack Leader: allies on the 4 squares around it
			if o.alive and o != u and o.side == u.side and o.traits.has(&"packleader") and absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y) == 1:
				d += 1
				break
	else:
		d += _aura_power(u.pos, &"stormcall", u.side, false, u)
	if (card.kind == &"dash" or card.kind == &"leap") and u.traits.has(&"raptor"):
		d += 2
	if copy_hp == &"small" and not instant:   # an announced attack: half, rounded up
		d = ceili(d / 2.0)
	return maxi(0, d - _aura_power(u.pos, &"dread", u.side, true))


## What a skill of `u` deals to `t`: Blood Scent adds 1 against a monster below half its HP.
func _damage_to(u: NxUnit, card: Dictionary, t: NxUnit) -> int:
	return skill_damage(u, card) + (1 if u.traits.has(&"bloodscent") and t.hp * 2 < t.max_hp else 0)


## The squares a skill of `u` moves a monster: Juggernaut adds 1, a hostile Gloom takes from it.
func skill_push(u: NxUnit, card: Dictionary) -> int:
	var p := absi(int(card.push))
	if p == 0:
		return 0
	return maxi(0, p + (1 if u.traits.has(&"juggernaut") else 0) - _aura_power(u.pos, &"gloom", u.side, true))


## The words that name a skill as the cause of damage; they name a Dread that weakened it.
func _cause(u: NxUnit, card: Dictionary) -> String:
	var dread := _aura_power(u.pos, &"dread", u.side, true)
	var note := (", %d less by Dread" % dread) if dread > 0 and int(card.damage) > 0 else ""
	return "%s of %s%s" % [card.name, u.name, note]


func _apply(u: NxUnit, card: Dictionary, dir: int) -> void:
	var before := _by
	_by = u
	_apply_skill(u, card, dir)
	_by = before


func _apply_skill(u: NxUnit, card: Dictionary, dir: int) -> void:
	if card.kind == &"surge":                 # an announced attack breaks every Block in its squares, before anyone moves
		for c in area(u, card, dir):
			if ground(c) == BLOCK:
				_lift_block(c)
				seal_walls.erase(c)
				_log("terrain", null, "%s breaks a Block" % card.name, 0, c, c)
	match card.kind:
		&"dash", &"leap":
			_dash(u, card, dir)
		&"terrain":
			var lays: StringName = card.get("lays", &"harm")
			var kind: int = {&"harm": HARM, &"block": BLOCK, &"spring": SPRING}.get(lays, CURRENT_N + dir)
			var centre := u.pos + DIRS[dir] * NxContent.CUP_CENTRE.x
			for c in area(u, card, dir):
				if ground(c) != PLAIN or (kind == BLOCK and unit_at(c) != null):
					continue
				if lays == &"current" and card.shape == &"cup":       # a cup of Currents carries toward the square it stands around
					kind = CURRENT_N + DIRS.find(centre - c)
				terrain[_at(c)] = kind
				_set_look(c, kind, u)
				_log("terrain", null, "%s: %s" % [card.name, TERRAIN_NAMES[kind]], 0, c, c)
				var on := unit_at(c)
				if on != null and on.side != u.side and int(card.damage) > 0:      # by its upgrades it hurts who stands there
					_damage(on, int(card.damage), _cause(u, card), &"skill")
		&"marker":
			_marker(u, card)
		&"summon":
			_summon(u, card, dir)
		&"swap":
			_swap(u, card, dir)
		&"jump":
			var land := area(u, card, dir)
			if land.is_empty():
				_log("fail", u, "%s: no room to land" % card.name)
			else:
				_enter(u, land[0], "teleport")
				if u.alive and skill_push(u, card) > 0:
					for d in DIRS:
						var t := unit_at(u.pos + d)
						if t != null:
							_push(t, d, skill_push(u, card))
						else:
							_move_block(u.pos + d, d)
		&"turn":
			for c in area(u, card, dir):      # an announced attack in its squares now faces the way this skill faces
				var t := unit_at(c)
				if t != null and t != u and not t.pending.is_empty():
					t.pending.dir = dir
					_log("hold", t, "%s: %s is turned" % [t.name, t.skills[t.pending.skill].name], 0, t.pos, t.pos + DIRS[dir])
			_strike(u, card, dir)
		&"hold":
			for c in area(u, card, dir):
				var t := unit_at(c)
				if t != null and t != u and not t.sprite and t.side != u.side:
					if t.held == 0:
						t.held = 1
						_log("hold", t, "%s is held: it cannot step in its next turn" % t.name)
					else:
						_log("hold", t, "%s cannot be held again so soon" % t.name)
			_strike(u, card, dir)
		_:
			_strike(u, card, dir)


## Damage first, then the fallen are gone, then the others are moved: the one furthest along goes first.
func _strike(u: NxUnit, card: Dictionary, dir: int) -> void:
	var targets: Array[NxUnit] = []
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t != null and t != u:
			targets.append(t)
	if int(card.damage) > 0:
		for t in targets:
			_damage(t, _damage_to(u, card, t), _cause(u, card), &"skill")
	if int(card.push) < 0 and u.traits.has(&"grip"):       # Barbed Grip: what it pulls is hurt
		for t in targets:
			if t.alive and t.side != u.side:
				_damage(t, 1, "Barbed Grip of %s" % u.name, &"skill")
	var push := int(card.push)
	if push == 0 or skill_push(u, card) == 0:
		return
	var moves: Array = []                     # [a monster or the square of a Block, the way it goes, its square]
	for c in area(u, card, dir):
		var t := unit_at(c)
		if (t == null or t == u or not t.alive) and (not inside(c) or ground(c) != BLOCK):
			continue
		var d := DIRS[dir]
		if card.shape in NxContent.OUTWARD:
			d = (c - u.pos).sign()
		if push < 0:
			d = -d
		moves.append([t if t != null else c, d, c])
	moves.sort_custom(func(a, b): return _along(a[2], a[1]) > _along(b[2], b[1]))
	_pulling = push < 0                       # a pull moves no row: what stands between blocks
	for m in moves:
		if m[0] is NxUnit:
			_push(m[0], m[1], skill_push(u, card))
		else:
			_move_block(m[0], m[1])
	_pulling = false


## The first use marks the square the monster stands on; the next one brings it back there, once.
func _marker(u: NxUnit, card: Dictionary) -> void:
	if u.marker.x < 0:
		u.marker = u.pos
		_log("mark", u, "%s marks its square" % u.name, 0, u.pos, u.pos)
		return
	var to := u.marker
	u.marker = Vector2i(-1, -1)
	if to == u.pos:
		return
	_enter(u, to, "teleport")
	if u.alive and int(card.push) > 0:
		for d in DIRS:
			var t := unit_at(u.pos + d)
			if t != null:
				if t.side != u.side and int(card.damage) > 0:
					_damage(t, int(card.damage), _cause(u, card), &"skill")
				if t.alive:
					_push(t, d, int(card.push))
			else:
				_move_block(u.pos + d, d)


## A Sprite on the first square of the shape: HP, the aura Thorn Hide, no turn. It fades at the start of a round
## after the rounds its card says; a caller may have any number.
func _summon(u: NxUnit, card: Dictionary, dir: int) -> void:
	var squares := area(u, card, dir)
	if squares.is_empty() or ground(squares[0]) == BLOCK or unit_at(squares[0]) != null:
		_log("fail", u, "%s: no room" % card.name)
		return
	var s := NxUnit.new()
	s.index = units.size()
	s.side = u.side
	s.slot = 99
	s.sprite = true
	s.owner = u.index
	s.species = &"sprite"
	s.name = "Sprite"
	s.max_hp = maxi(1, int(card.reach))
	s.hp = s.max_hp
	s.aura = &"" if statues else &"thorns"
	s.pos = squares[0]
	s.fades = round_no + maxi(1, int(card.get("lasts", SPRITE_ROUNDS)))
	units.append(s)
	_log("summon", s, "%s calls a Sprite" % u.name, 0, s.pos, s.pos)
	_touch(s, Vector2i(-9, -9))               # appearing beside an enemy is meeting it


## The rounds a called Sprite still stands, this one counted; 0 for what does not fade.
func rounds_left(u: NxUnit) -> int:
	return maxi(1, u.fades - round_no) if u.fades > 0 else 0


func _fade_sprites(owner: NxUnit) -> void:
	for s in units:
		if s.alive and s.sprite and s.owner == owner.index:
			s.alive = false
			_log("fall", s, "The Sprite of %s fades" % owner.name)


## Changes places with the first monster in the shape; both arrive on their new squares.
func _swap(u: NxUnit, card: Dictionary, dir: int) -> void:
	for c in area(u, card, dir):
		var t := unit_at(c)
		if t == null or t == u or (t.statue and not t.statue_moves):
			continue
		var a := u.pos
		var b := t.pos
		u.pos = b
		t.pos = a
		_log("teleport", u, "", 0, a, b)
		_log("teleport", t, "", 0, b, a)
		_arrive(u, a)
		_arrive(t, b)
		if t.alive and t.side != u.side and int(card.damage) > 0:      # by its upgrades a swap hurts and shoves
			_damage(t, skill_damage(u, card), _cause(u, card), &"skill")
		if t.alive and u.alive and skill_push(u, card) > 0:
			_push(t, -DIRS[dir], skill_push(u, card))
		return


## How far a square lies along a direction.
func _along(c: Vector2i, d: Vector2i) -> int:
	return c.x * d.x + c.y * d.y


func _dash(u: NxUnit, card: Dictionary, dir: int) -> void:
	for k in int(card.reach):
		var c := u.pos + DIRS[dir]
		if not inside(c) or ground(c) == BLOCK:
			return
		var t := unit_at(c)
		if t != null:
			if int(card.damage) > 0:
				_damage(t, _damage_to(u, card, t), _cause(u, card), &"skill")
			if t.alive and skill_push(u, card) > 0:
				_push(t, DIRS[dir], skill_push(u, card))
			return
		_enter(u, c)
		if not u.alive:
			return


## Moves a monster square by square. A blocked square is a collision: 1 damage to the moved monster, and 1 to a
## monster that stands in the way.
## `extra`: damage a collision of this move deals on top, to both.
## `carried`: a Current moves it, not a skill. In a statue battle a push moves the whole row before it (`_shove_on`).
func _push(t: NxUnit, d: Vector2i, squares: int, extra := 0, carried := false) -> void:
	if t.guard == 2:
		_log("hold", t, "%s holds (Guard)" % t.name)
		return
	if t.statue:                              # it stands, or is heavy: 1 square, whatever moves it
		if not t.statue_moves:
			_log("hold", t, "%s stands" % t.name)
			return
		squares = mini(squares, 1)
		if not carried:                         # once per action, in a row or alone
			if _carried.has(-1000 - t.index):
				return
			_carried[-1000 - t.index] = true
	squares += _aura_power(t.pos, &"slick", t.side, true)      # on a hostile Slick it slides further
	if t.traits.has(&"heavy"):
		squares = mini(squares, 1)
	var ram := 1 if _by != null and _by != t and _by.traits.has(&"ramming") else 0      # Ramming of the one whose skill moves it
	for k in squares:
		if not t.alive:
			return
		var c := t.pos + d
		if not inside(c) or ground(c) == BLOCK:
			if not t.traits.has(&"armoured") and not _spared(t, &"collision"):
				_damage(t, 1 + extra + ram, "collision with %s" % ("the edge" if not inside(c) else "a Block"), &"collision")
			return
		var other := unit_at(c)
		if other != null and statues and not _pulling and _shove_on(other, d):
			other = unit_at(c)                    # the row went on: the square is free
		if other != null:
			if not t.traits.has(&"armoured") and not _spared(t, &"collision"):
				var more := (1 if other.traits.has(&"barbed") else 0) + (2 if other.traits.has(&"crushing") else 0)
				_damage(t, 1 + more + extra + ram, "collision with %s" % other.name, &"collision")
			if not other.traits.has(&"bodiless") and not _spared(other, &"collision"):
				_damage(other, 1 + extra, "collision with %s" % t.name, &"collision")
			return
		t.shoved = true
		_enter(t, c, "push")


## A statue battle: what stands in the way of a push is pushed on 1 square, and what stands behind it too: the
## whole row moves, as far as the edge, a Block or a Statue that stands lets it. False when it could not move.
func _shove_on(o: NxUnit, d: Vector2i) -> bool:
	if o.guard == 2 or not o.alive:
		return false
	var c := o.pos + d
	if not inside(c) or ground(c) == BLOCK:
		return false
	if o.statue and (not o.statue_moves or _carried.has(-1000 - o.index)):
		return false
	var next := unit_at(c)
	if next != null and not _shove_on(next, d):
		return false
	if unit_at(c) != null:
		return false
	if o.statue:
		_carried[-1000 - o.index] = true
	o.shoved = true
	_enter(o, c, "push")
	return true


## A push or a pull moves a Block: it is heavy and goes one square, whatever the skill says. A blocked way leaves
## it where it is, and a monster in its way takes 1 damage. What it comes to stand on stays under it; a Current
## carries it one square on, once.
func _move_block(c: Vector2i, d: Vector2i) -> void:
	if not inside(c) or ground(c) != BLOCK:
		return
	var to := _slide_block(c, d)
	var g: int = under.get(to, PLAIN)
	if to != c and g >= CURRENT_N and g <= CURRENT_W:
		_slide_block(to, DIRS[g - CURRENT_N])


## One square for a Block; returns where it lies afterwards.
func _slide_block(c: Vector2i, d: Vector2i) -> Vector2i:
	var to := c + d
	if not inside(to) or ground(to) == BLOCK:
		return c
	var other := unit_at(to)
	if other != null:
		if not other.traits.has(&"bodiless") and not _spared(other, &"collision"):
			_damage(other, 1, "collision with a Block", &"collision")
		return c
	var its_look: Variant = block_look.get(_at(c))
	_lift_block(c)
	if terrain[_at(to)] != PLAIN:
		under[to] = terrain[_at(to)]
	terrain[_at(to)] = BLOCK
	if its_look != null:                      # a Block keeps its look where it goes
		block_look[_at(to)] = its_look
	if seal_walls.has(c):
		seal_walls[seal_walls.find(c)] = to
	_log("terrain", null, "A Block is moved", 0, c, to)
	return to


## Takes a Block off its square: what lay under it lies there again.
func _lift_block(c: Vector2i) -> void:
	block_look.erase(_at(c))
	terrain[_at(c)] = under.get(c, PLAIN)
	under.erase(c)


## A monster enters a square, by a step or by being moved.
## `own_step`: it walks there itself, so its own Thorn Hide does not hurt whom it meets.
func _enter(u: NxUnit, c: Vector2i, how := "move", own_step := false) -> void:
	var from := u.pos
	u.pos = c
	_log(how, u, "", 0, from, c)
	_arrive(u, from, own_step)


## What a square does to the monster that has just come onto it: Harm Ground and a hostile Thorn Hide hurt, its own
## Thorn Hide hurts whom it is brought to, a Current carries it on.
func _arrive(u: NxUnit, from: Vector2i, own_step := false) -> void:
	var c := u.pos
	if ground(c) == HARM and not _spared(u, &"thorns"):
		_damage(u, 1, "Harm Ground", &"thorns")
	for o in units:
		if u.alive and o.alive and o.side != u.side and o.aura == &"thorns" and in_aura(o, c) and not in_aura(o, from) and not _spared(u, &"thorns"):
			_damage(u, 2 if o.aura_strong else 1, "Thorn Hide of %s" % o.name, &"thorns")
	if not own_step:
		_touch(u, from)
	_carry(u)


## The Thorn Hide of `u`, which stood on `from`, hurts every enemy it now lies on and did not lie on before.
func _touch(u: NxUnit, from: Vector2i) -> void:
	if u.aura != &"thorns":
		return
	for o in units:
		if u.alive and o.alive and o != u and o.side != u.side and in_aura(u, o.pos) and not _aura_from(u, from, o.pos) and not _spared(o, &"thorns"):
			_damage(o, 2 if u.aura_strong else 1, "Thorn Hide of %s" % u.name, &"thorns")


## A Current moves the monster on it one square its way, once per action; a blocked way is a collision.
func _carry(u: NxUnit) -> void:
	var g := ground(u.pos)
	if not u.alive or g < CURRENT_N or g > CURRENT_W or _carried.has(u.index) or u.traits.has(&"sure") or u.traits.has(&"untouchable"):
		return
	_carried[u.index] = true
	_log("current", u, "%s is carried by a Current" % u.name)
	_push(u, DIRS[g - CURRENT_N], 1, 0, true)


func _fall_tree(t: NxUnit) -> void:
	t.hp = 0
	t.alive = false
	t.pending = {}
	_log("fall", t, "The Tree of Life of side %d falls" % (t.side + 1))
	tree_back[t.side] = round_no + TREE_ROUNDS
	var was := _announced
	_announced = false
	for m in units:
		if m.alive and m.side == t.side and not m.sprite:
			_damage(m, tree_harm(t.side), "its Tree of Life fell")
	_announced = was


## `kind`: &"skill", &"collision" or &"thorns" for what passives ask about; anything else leaves it empty.
func _damage(t: NxUnit, amount: int, cause: String, kind: StringName = &"") -> void:
	if not t.alive:
		return
	var sure := kind == &"edge"                 # what falls with the edge falls
	if statues:                                 # skills alone hurt; a Statue takes a hit from an announced attack and
		if not sure and (kind != &"skill" or amount <= 0):      # nothing else, a Copy too unless Copies have HP
			return
		var with_hp := copy_hp != &"" and not t.statue
		if not sure and not with_hp and not _announced:
			return
		var loss := t.hp if sure else (amount if with_hp else 1)
		if with_hp and not sure and ((t.traits.has(&"steadfast") and _announced) or (t.traits.has(&"evasive") and not _announced)):
			loss = maxi(0, loss - 1)
		loss = mini(loss, t.hp)
		t.hp -= loss
		if with_hp:
			_log("damage", t, "%s: %s (%s)" % [t.name, ("−%d HP" % loss) if loss > 0 else "no damage", cause], loss, t.pos, t.pos)
		else:
			_log("damage", t, "%s is hit (%s)%s" % [t.name, cause, "" if t.hp == 0 else ": it stands %d more" % t.hp], loss, t.pos, t.pos)
		if t.hp > 0:
			return
		t.alive = false
		t.pending = {}
		_log("fall", t, "%s falls" % t.name)
		if t.copy_of >= 0 and units[t.copy_of].alive and units[t.copy_of].next_copy == 0:
			units[t.copy_of].next_copy = round_no + units[t.copy_of].copy_rounds
		_fade_sprites(t)
		return
	if t.tree and not sure:                     # only an announced attack hurts a Tree of Life, and each counts once
		if not _announced or kind != &"skill" or amount <= 0:
			return
		if t.guard > 0:
			_log("damage", t, "%s stands (%s, Guard)" % [t.name, cause], 0, t.pos, t.pos)
			return
		t.hp -= 1
		_log("damage", t, "%s is struck (%s)%s" % [t.name, cause, "" if t.hp == 0 else ": it stands %d more" % t.hp], 1, t.pos, t.pos)
		if t.hp == 0:
			_fall_tree(t)
		return
	if t.guard > 0 and amount > 0 and not sure:
		_log("damage", t, "%s: no damage (%s, Guard)" % [t.name, cause], 0, t.pos, t.pos)
		return
	var ward := _aura_power(t.pos, &"ward", t.side, false, t)
	var note := ""
	if ward > 0 and amount > 0 and not sure:
		amount = maxi(0, amount - ward)
		note = ", %d less by Ward" % ward
	var less := 0
	if kind == &"skill" and ((t.traits.has(&"steadfast") and _announced) or (t.traits.has(&"evasive") and not _announced)):
		less = 1
	if (kind == &"collision" or kind == &"thorns") and t.traits.has(&"bark"):
		less = 1
	if less > 0 and amount > 0:
		amount = maxi(0, amount - less)
		note += ", 1 less by its passive"
	t.hp = maxi(0, t.hp - amount)
	var loss := ("−%d HP" % amount) if amount > 0 else "no damage"
	_log("damage", t, "%s: %s (%s%s)" % [t.name, loss, cause, note], amount, t.pos, t.pos)
	var held := wild and t.side == 1 and not t.sprite and ground(t.pos) == SEAL
	if held and seal_firm and t.hp <= 2:
		t.hp = 0                                # Firm Seal: caught at 2 HP or less
	if t.hp == 0:
		t.alive = false
		if not t.sprite:
			_fell.append(t.index)
			if tamers[t.side].passives.has(&"bond") and tamers[t.side].spent > 0:
				tamers[t.side].spent -= 1
				_log("tamer", null, "Bond: the tamer of side %d may use one more skill" % (t.side + 1))
		t.pending = {}
		bolts = bolts.filter(func(x: Dictionary) -> bool: return x.unit != t.index)      # its tamer's Bolt lapses with it
		if t.tree:                              # the edge took it
			_fall_tree(t)
			return
		if wild and t.side == 1 and not t.sprite and ground(t.pos) == SEAL:
			caught.append(t.index)
			terrain[_at(t.pos)] = PLAIN
			_log("fall", t, "%s falls on Seal Ground: caught" % t.name)
		else:
			_log("fall", t, "%s falls" % t.name)
		_fade_sprites(t)


func _check_over() -> bool:
	if over:
		return true
	var a := living(0).size()
	var b := living(1).size()
	if statues:                               # the side whose last Statue fell has lost; Copies do not count
		a = units.filter(func(u: NxUnit) -> bool: return u.alive and u.statue and u.side == 0).size()
		b = units.filter(func(u: NxUnit) -> bool: return u.alive and u.statue and u.side == 1).size()
	if a > 0 and b > 0:
		return false
	over = true
	winner = 2 if a == 0 and b == 0 else (0 if b == 0 else 1)
	_log("over", null, "Draw" if winner == 2 else "Side %d wins" % (winner + 1))
	return true


func _log(type: String, u: NxUnit, text: String, amount := 0, from := Vector2i.ZERO, to := Vector2i.ZERO) -> void:
	events.append({type = type, unit = (u.index if u != null else -1), text = text, amount = amount, from = from, to = to})
