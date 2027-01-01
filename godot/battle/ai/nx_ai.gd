class_name NxAi
extends RefCounted
## The opponent of the battle: it tries the turns its Copy can take, on copies of the battle, and plays the one
## whose end it likes best; before the battle it sets its Statues (`place`). It knows nothing the player cannot see.
##
## Two knobs, each for itself: the level says how thoroughly it looks (`LEVELS`), the style what it is keen on (`FREE`,
## `HUNTER`, `STATUES`). Every style looks equally far, takes a win either way and guards its own side the same.
##
## Hard also thinks of the answer: it plays its best turns on, in the order the battle has, until its Copy has its next turn
## and what it announced has acted, and takes the one that then stands best (`_answered`). Easy and Normal overlook things:
## they often play a turn that is worth less than the best they found (`_slipped`), but never one that costs their own side
## HP or Power.

## Easy, Normal, Hard. `tries`: actions it tries out in a turn at most · `skills`: skills it combines in a turn, those of
## the tamer among them · `tamer`: of these, by the tamer. Steps are free of both limits. `patience`: it stops after so many
## tries that found nothing better, once every square and the first skill from each have been tried · `ends`: so many of its
## best turns are played on (0: none).
## `slip`: so much a turn may be worth less than the best it found (a Power counts `POWER`) · `sharp`: the part of its turns in
## which it slips by nothing (`_slipped`; drafts).
const LEVELS := [{tries = 120, skills = 1, tamer = 0, patience = 120, ends = 0, slip = 48.0, sharp = 0.1},
	{tries = 600, skills = 2, tamer = 1, patience = 600, ends = 0, slip = 20.0, sharp = 0.35},
	{tries = 2500, skills = 60, tamer = 60, patience = 400, ends = 6, slip = 0.0, sharp = 1.0}]
## Turns that are worth so nearly the same that the shortest of them is played when it slips.
const NEARLY := 2.0
## How the others are thought to answer: a short look, with the values of the battle and no style for the other side.
const ANSWERS := {tries = 60, skills = 2, tamer = 1, patience = 60, ends = 0}
## Turns that are played on: at most so many of the best are told apart for it · none that is worth so much less than the best ·
## so many alike but for where its Copy stands · so many turns of others (drafts).
const LOOKED := 40
const MARGIN := 45.0
const ALIKE := 2
const TURNS_ON := 9
## What a battle won or lost counts that ends only as it is played on: the others may answer otherwise (a draft).
const ENDED := 0.4
const HARD := 2
## The longest plan: with free steps a turn has no end of its own.
const DEEPEST := 60
## Of its tries: the most for walking before the first skill, and the part up to which first skills go before second ones.
const WALKING := 0.4
const FIRST_SKILLS := 0.7

## No preference · rather fells Copies · rather strikes Statues.
const FREE := 0
const HUNTER := 1
const STATUES := 2
const STYLES: Array[String] = ["free", "hunter", "statue"]
## So many times more a style counts what is open against its own target, and so many times less against the other (a draft).
## What has happened by the end of its turn (Power, a fallen Statue) and what would win the battle counts the same for all.
const LEAN := 1.6

## What a Statue that stands is worth, and each Power left in it (drafts).
const STATUE := 40.0
const POWER := 13.5
## What it is worth besides that a Copy stands · each of its HP · each turn its side misses while it is gone (drafts).
const BODY := 3.0
const HEALTH := 0.9
const TURN := 6.0
## How much of its fall a Copy with 1 HP already counts for, and on top for each enemy that can strike it at once before its
## next turn, two at most; with more HP by so much less (drafts).
const DANGER := 0.3
const DANGER_NEAR := 0.15
## The chance that an announced attack finds a Copy: that has a turn before, that is held in it, that has none (drafts).
const CHANCE := 0.35
const CHANCE_HELD := 0.7
const CHANCE_SURE := 0.9
## The chance that it finds a Statue, and how much each enemy Copy that has a turn before takes from it, three at most (drafts).
const CHANCE_STATUE := 0.95
const ANSWER := 0.1
## What the fall of the Statue that ends the battle counts more (a draft).
const LAST := 60.0
## The kinds of skills at once that strike a Copy.
const BITES: Array[StringName] = [&"strike", &"dash", &"shot", &"jump", &"cord", &"rockburst", &"blast", &"flood"]

## What each side deals at once to a Copy at most, by the cards of its monsters (`_strikes`): so many blows fell one.
static var _blows: Array[int] = [1, 1]
## Ways to the nearest enemy Statue, by the squares the Statues stand on.
static var _ways := {}
## For the plan that is being made: its style · the round it began in and who had had its turn · how its monsters strike at once.
static var _style := FREE
static var _since := {}
static var _biting := {}
static var _planning := false
## Battles of this plan nobody holds any more, to be written over, and the one the ends of the turn are looked at in.
static var _spare: Array[NxBattle] = []
static var _end: NxBattle = null
## Of the last plan: the tries it used, and whether they ran out.
static var tried := 0
static var ran_out := false
## Set from outside (`NxThinker.drop`): the plan that is being made is no longer wanted and ends as soon as it can.
static var stop := false


## The actions of the active Copy's turn: {type = "step", dir} · {type = "skill", i, dir} · {type = "tamer", i,
## cell, cell2}, a skill with `at`, the square chosen besides; `act` plays one. Whoever plays them
## ends the turn afterwards if it is still that Copy's.
static func plan(b: NxBattle, difficulty := HARD, style := FREE) -> Array[Dictionary]:
	_ways.clear()
	_biting.clear()
	_planning = true
	_count_blows(b)
	var level: Dictionary = LEVELS[difficulty]
	var x := _search(b, level, style)
	tried = level.tries - x.left
	ran_out = x.left <= 0
	var out: Array[Dictionary] = x.plan
	if level.ends > 1 and x.best < 900.0 and not stop:       # a win is taken
		out = _answered(b, x, style)
	elif level.slip > 0.0 and x.best < 900.0 and not stop:
		out = _slipped(b, x)
	_planning = false
	_ways.clear()
	_biting.clear()
	_spare.clear()
	_end = null
	return out


## Looks through the turn of the active Copy as one who thinks so thoroughly and is keen on that: {best, plan, left, ends}.
## First every square it can walk to, then a skill from each in turn, then on from the best of what came of it: tries that
## run out cost the last combinations, not the ways.
static func _search(b: NxBattle, level: Dictionary, style: int) -> Dictionary:
	var before := [_style, _since]              # a search within a search leaves the outer one as it was
	_style = style
	_since = {round = b.round_no, acted = b.queue.slice(0, b.turn + 1)}
	var x := {me = b.serial, side = b.active().side, level = level, left = level.tries, better = level.tries, seen = {}, best = -INF, plan = [] as Array[Dictionary], keys = PackedFloat64Array(), open = [], ends = [], own = _own_health(b, b.active().side)}
	# every square it can walk to
	var stand := []
	var first := _node(b, [] as Array[Dictionary], 0, 0, x)
	if first.is_empty():
		first = [b, [] as Array[Dictionary], 0.0, 0, 0]
	var walk := [first]
	var k := 0
	var floor_left := int(level.tries * (1.0 - WALKING))
	while k < walk.size():
		var node: Array = walk[k]
		k += 1
		stand.append(node)
		if x.left > floor_left:
			walk.append_array(_steps(node, x))
	# from each the first skill, taking turns, so that no square goes without
	var lists := []
	var most := 0
	for i in 0 if stop else stand.size():
		var list := _skills(stand[i], x)
		most = maxi(most, list.size())
		lists.append([-stand[i][2], i, stand[i], list])
	lists.sort()
	var wide := []
	for i in most:
		for l: Array in lists:
			if i < l[3].size():
				wide.append([l[2], l[3][i]])
	var wide_left := int(level.tries * (1.0 - FIRST_SKILLS))
	k = 0
	while x.left > 0 and x.best < 900.0:
		if k < wide.size() and (x.left > wide_left or x.open.is_empty()):
			_keep(_try(wide[k][0], wide[k][1], x), x)
			k += 1
			if k == wide.size():
				x.better = mini(x.better, x.left)       # the patience begins here
		elif k >= wide.size() and x.better - x.left >= level.patience:
			break
		elif not x.open.is_empty():
			x.keys.remove_at(x.keys.size() - 1)
			var node: Array = x.open.pop_back()
			for a in _skills(node, x):
				if x.left <= 0:
					break
				_keep(_try(node, a, x), x)
			for n: Array in _steps(node, x):
				_keep(n, x)
			_spare.append(node[0])                  # taken out of `open` and gone on from: nobody holds it
		else:
			break
	_style = before[0]
	_since = before[1]
	return x


## The turn of one who overlooks something: worth less than the best by an amount drawn from the position, the same for the
## same position; of those worth about as much the shortest, for what is overlooked is mostly the combination. Where none is
## worth so little, the least within the slip of its level; where none lies within it, the best turn is plain to see. A win
## it always takes.
static func _slipped(b: NxBattle, x: Dictionary) -> Array[Dictionary]:
	var draw := (hash([b.serial, b.active().index, _key(b)]) % 1000) / 1000.0
	var loss: float = x.level.slip * maxf(0.0, (draw - x.level.sharp) / (1.0 - x.level.sharp))
	if loss <= 0.0:
		return x.plan
	x.ends.sort()
	var out: Array[Dictionary] = x.plan
	var first := -INF
	for e: Array in x.ends.filter(func(t: Array) -> bool: return not t[3]):      # a slip never harms its own side
		var value: float = -e[0]
		if value < x.best - x.level.slip or (first <= x.best - loss and first > -INF and value < first - NEARLY):
			break
		if first == -INF or (first > x.best - loss and value < first - NEARLY):
			first = value
			out = e[2]
		elif e[2].size() < out.size():
			out = e[2]
	return out


## Of the best turns `x` found the one that stands best once the others have answered.
static func _answered(b: NxBattle, x: Dictionary, style: int) -> Array[Dictionary]:
	var me := b.active()
	x.ends.sort()
	var picked := []                            # [kind of turn, path, the battle after it]
	var alike := {}
	for k in mini(LOOKED, x.ends.size()):
		if -x.ends[k][0] < x.best - MARGIN:
			break
		var n := _copy(b)
		_play(n, x.ends[k][2])
		var what := _ending(n, me.index)
		alike[what[1]] = int(alike.get(what[1], 0)) + 1
		if alike[what[1]] <= ALIKE:
			picked.append([what[0], x.ends[k][2], n])
	var chosen := []                            # the best of each kind first, then the best of all
	var kinds := {}
	for p: Array in picked:
		if not kinds.has(p[0]):
			kinds[p[0]] = true
			chosen.append(p)
	for p: Array in picked:
		if chosen.size() >= x.level.ends:
			break
		if not chosen.any(func(o: Array) -> bool: return is_same(o, p)):
			chosen.append(p)
	if chosen.size() < 2:
		return x.plan
	var best := -INF
	var out: Array[Dictionary] = x.plan
	for p: Array in chosen:
		if stop:
			break
		var value := _played_on(p[2], me.index, b.round_no, b.speed_of(me), x.side, style)
		if value > best:
			best = value
			out = p[1]
	return out


## Plays a plan and ends the turn.
static func _play(b: NxBattle, path: Array[Dictionary]) -> void:
	var serial := b.serial
	for a in path:
		act(b, a)
		if b.over or b.serial != serial:
			return
	b.end_turn()


## What tells the end of a turn from another: [its kind: nothing announced, an attack on nobody, on Copies, on a Statue;
## whom the attack holds, and all that has become of the others].
static func _ending(b: NxBattle, me: int) -> Array:
	var u := b.units[me]
	var holds := []
	var kind := 0
	if u.alive and not u.pending.is_empty():
		kind = 1
		for c in b.pending_area(u):
			for t in b.units_at(c):
				if t.side != u.side:
					holds.append(t.index)
					kind = maxi(kind, 3 if t.statue else 2)
		holds.sort()
	var key := [kind, u.alive, u.hp, u.pending.get("skill", -1), holds]
	for o in b.units:
		if o != u:
			key.append([o.pos, o.hp, o.alive, o.held, o.guard, o.pending.get("dir", -1)])
	return [kind, key]


## Plays `b` on, every Copy in its turn as its own side likes it best, until the Copy `me`, whose turn has ended in round
## `from`, has its next turn and its attack has acted; one that has fallen, until its place in the order. What that is worth
## for `side`: nothing of it hangs on a chance any more, only what is announced and still waits.
static func _played_on(b: NxBattle, me: int, from: int, speed: int, side: int, style: int) -> float:
	var stood := {}                             # the enemy Statues as the turn ended: [Power, Copies lost]
	for st in b.statues_of(1 - side):
		stood[st.index] = [st.hp, st.lost]
	var turns := 0
	while not stop and not b.over and turns < TURNS_ON and b.round_no <= from + 1:
		var u := b.active()
		if b.round_no > from and (u.index == me or (not b.units[me].alive and b.speed_of(u) <= speed)):
			break
		turns += 1
		_play(b, _search(b, ANSWERS, style if u.side == side else FREE).plan)
	if not b.over and b.aiming and b.active().index == me:      # it acts the way it was announced
		b.end_turn()
	var before := [_style, _since]
	_style = style
	_since = {}
	var value := score(b, side) * (ENDED if b.over else 1.0)
	if not b.over:
		value += _leaning(b, stood)
	_style = before[0]
	_since = before[1]
	return value


## What a style adds for the Power that was only a chance as its turn ended and has been taken since: as keen on it as on
## the chance (`_keen`).
static func _leaning(b: NxBattle, stood: Dictionary) -> float:
	if _style == FREE:
		return 0.0
	var by_attacks := 0
	var by_falls := 0
	for k: int in stood:
		var gone: int = stood[k][0] - b.units[k].hp
		var falls := mini(gone, (b.units[k].lost - int(stood[k][1])) * NxBattle.FALL_POWER)
		if not b.units[k].alive and gone <= NxBattle.FALL_POWER:      # its last Power: by a Copy, as far as can be told
			falls = gone
		by_falls += falls
		by_attacks += gone - falls
	var on := by_attacks if _style == STATUES else by_falls
	var off := by_falls if _style == STATUES else by_attacks
	return POWER * (on * (LEAN - 1.0) + off * (1.0 / LEAN - 1.0))


## A position within the turn: [battle, path, value if the turn ended here, skills used, tamer skills among them]; empty when
## the turn is over or the same was found before with as much AP and Movement left.
static func _node(n: NxBattle, path: Array[Dictionary], skills: int, by_tamer: int, x: Dictionary) -> Array:
	if n.over or n.serial != x.me:
		_consider(n, path, x, n)
		return []
	var u := n.active()
	var key := _key(n)
	var rest := Vector2i(u.ap, u.pace)
	if x.seen.has(key):
		var had: Vector2i = x.seen[key]
		if had.x >= rest.x and had.y >= rest.y:
			return []
	x.seen[key] = rest
	_end = n.clone(true, _end)
	_end.end_turn()
	return [n, path, _consider(_end, path, x, n), skills, by_tamer]


## A copy to try an action on, written over one that is no longer needed where there is one.
static func _copy(b: NxBattle) -> NxBattle:
	return b.clone(true, null if _spare.is_empty() else _spare.pop_back())


## `within`: the battle as the turn itself left it, before it ended: what its own side lost by its own doing.
static func _consider(b: NxBattle, path: Array[Dictionary], x: Dictionary, within: NxBattle = null) -> float:
	var value := score(b, x.side) - path.size() * 0.01
	if value > x.best:
		x.best = value
		x.better = x.left
		x.plan = path
	if x.level.ends > 0 or x.level.get("slip", 0.0) > 0.0:
		x.ends.append([-value, x.ends.size(), path, _own_health(within if within else b, x.side) < x.get("own", 0)])
	return value


## Keeps a position to go on from, the best one last; of equal ones the first found.
static func _keep(node: Array, x: Dictionary) -> void:
	if node.is_empty():
		return
	var at: int = x.keys.bsearch(node[2])
	x.keys.insert(at, node[2])
	x.open.insert(at, node)


static func _try(node: Array, a: Dictionary, x: Dictionary) -> Array:
	var n := _copy(node[0])
	var by_tamer: int = node[4]
	match a.type:
		"step": n.step(a.dir)
		"skill": n.use_skill(a.i, a.dir, a.at)
		"tamer":
			by_tamer += 1
			if not n.use_tamer(a.i, a.cell, a.cell2):
				_spare.append(n)
				return []
	x.left = 0 if stop else x.left - 1
	var path: Array[Dictionary] = node[1].duplicate()
	path.append(a)
	var out := _node(n, path, node[3] + int(a.type != "step"), by_tamer, x)
	if out.is_empty():
		_spare.append(n)
	return out


## The positions one step further.
static func _steps(node: Array, x: Dictionary) -> Array:
	var out := []
	if node[1].size() >= DEEPEST:
		return out
	for dir in 4:
		if x.left > 0 and node[0].can_step(dir):
			var n := _try(node, {type = "step", dir = dir}, x)
			if not n.is_empty():
				out.append(n)
	return out


## The skills worth trying from a position: its attacks first, then the others, then the tamer's.
static func _skills(node: Array, x: Dictionary) -> Array[Dictionary]:
	var b: NxBattle = node[0]
	var out: Array[Dictionary] = []
	if node[3] >= x.level.skills or node[1].size() >= DEEPEST:
		return out
	var u := b.active()
	var others: Array[Dictionary] = []
	for i in u.skills.size():
		if not b.can_use(i):
			continue
		var card: Dictionary = u.skills[i]
		var attack: bool = card.kind in [&"surge", &"leap"] or (card.kind in BITES and int(card.damage) > 0)
		for dir in 4:
			if not _worth(b, u, card, dir):
				continue
			for at in _choices(b, u, card, dir):
				(out if attack else others).append({type = "skill", i = i, dir = dir, at = at})
	out.append_array(others)
	if node[4] >= x.level.tamer:
		return out
	# the tamer: what moves or changes an announced attack, and a Bolt; it raises no Blocks
	for i in b.tamer().skills.size():
		if not b.can_tamer(i) or b.tamer().skills[i].kind == &"terrain":
			continue
		for c in b.tamer_targets(i):
			if b.tamer().skills[i].kind == &"bolt" and (b.unit_at(c) == null or b.unit_at(c).side == x.side or b.unit_at(c).statue):
				continue                             # a Bolt is aimed at an enemy Copy
			var seconds := b.tamer_second(i, c)
			if seconds.is_empty():
				seconds = [Vector2i(-1, -1)]
			for c2: Vector2i in seconds:
				out.append({type = "tamer", i = i, cell = c, cell2 = c2})
	return out


## The squares worth trying for a skill that takes one of its choice: of many the few that matter.
static func _choices(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> Array[Vector2i]:
	var all := b.picks(u, card, dir)
	if all.is_empty():
		return [NxBattle.NOWHERE]
	if card.kind == &"move":                  # from where it stands; from its Statue; beside another own Copy, whatever way it faces
		var st := b._statue_of(u)
		var out: Array[Vector2i] = all.filter(func(c: Vector2i) -> bool: return c == u.pos or st != null and c == st.pos)
		return out + _nearest(b, u, all.filter(func(c: Vector2i) -> bool: return not out.has(c))).slice(0, 2 if dir == 0 else 0)
	if NxMarks.relayed(u, card):              # from the own Copies that reach somebody
		return all.filter(func(c: Vector2i) -> bool: return NxMarks.reaches(b, u, card, dir, c))
	if card.also in BattleTerms.PICK_ALSO:    # where the attack would hold an enemy
		return _choices_held(b, u, card, dir, all)
	if b._forks(u, card) and u.traits.has(&"ball"):      # it will stand there: near an enemy Statue
		return _landings(b, u, all)
	if b._forks(u, card):                     # where an enemy Copy stands
		var held := all.filter(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c).side != u.side and not b.unit_at(c).statue)
		return held if not held.is_empty() else all.slice(0, 1)
	if all.size() > 2 and card.kind != &"runner":      # Blocks and a new place: nearest to an enemy
		return _nearest(b, u, all).slice(0, 2 if card.kind == &"surge" else 4)
	return all


static func _nearest(b: NxBattle, u: NxUnit, all: Array[Vector2i]) -> Array[Vector2i]:
	var near := func(c: Vector2i) -> int:
		var least := 99
		for o in b.units:
			if o.alive and o.side != u.side:
				least = mini(least, absi(o.pos.x - c.x) + absi(o.pos.y - c.y))
		return least
	all.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return [near.call(x), x.y, x.x] < [near.call(y), y.y, y.x])
	return all


## Marks that do something though the card hits nobody: whatever way it faces, and the way it faces.
const GIVE: Array[String] = ["hp", "cover", "thorns", "stoke", "haste", "gain", "root", "step", "wall"]
const GIVE_AHEAD: Array[String] = ["run", "send", "sendall", "gather"]


## Skips what can do nothing: a strike with nobody in it, an announcement or terrain nobody stands near.
static func _worth(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> bool:
	if card.kind in BattleTerms.SELF_KINDS or card.kind in BattleTerms.PICK_KINDS or card.kind in [&"castle", &"blast"]:
		return dir == 0                       # they face nowhere
	if card.also in BattleTerms.PICK_ALSO:
		return dir == 0 and not b.picks(u, card, dir).is_empty()
	if card.kind in BattleTerms.TRICK_KINDS:
		return _worth_trick(b, u, card, dir)
	if card.kind == &"move":
		return not NxMarks.path(b, u, card, dir).is_empty() or not b.picks(u, card, dir).is_empty()
	var squares := b.area(u, card, dir)
	if squares.is_empty():
		return false
	if card.kind == &"strike" and card.has("marks") and not NxMarks.relayed(u, card) \
			and (GIVE_AHEAD.any(func(word: String) -> bool: return NxMarks.has(card, word) > 0) or dir == 0 and GIVE.any(func(word: String) -> bool: return NxMarks.has(card, word) > 0)):
		return true
	if dir > 0 and card.kind == &"surge" and card.push == 0 and card.shape in BattleTerms.OUTWARD and card.also in [&"", &"twin", &"shroud", &"turnround"] and not ["run", "rush", "send", "flow", "follow"].any(func(word: String) -> bool: return NxMarks.has(card, word) > 0):
		return false                            # the same squares whatever way it faces
	if card.kind in BattleTerms.BOARD_KINDS or card.also in [&"cloud", &"cloud2", &"gate", &"gate2"]:      # around, or not aimed at all: once
		return (dir == 0 or card.kind == &"rockburst") and squares.any(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c).side != u.side and not b.unit_at(c).statue)
	if dir > 0 and card.kind == &"surge" and card.also in [&"cover", &"cover2"] and not NxBattle.does(card, &"stoop"):
		return false                            # around it, whatever way it faces
	if card.kind == &"breakoff":
		return b._waiting_in(u, card, dir) != null
	if card.kind == &"shed":
		return b._open(squares[0])
	if card.kind == &"aid":                   # an own Copy stands there
		return squares.any(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c) != u and b.unit_at(c).side == u.side)
	if card.kind == &"usher":
		return true
	if card.kind in [&"throw", &"drive", &"grip", &"shot"]:
		return squares.any(func(c: Vector2i) -> bool:
			var t := b.unit_at(c)
			return t != null and t != u and (not t.statue or card.get("strike", false) and t.side != u.side and b.exposed(t)))
	if card.kind == &"dash" or card.kind == &"jump" or card.kind == &"tide":
		return true
	if card.kind == &"usurp":
		return b._waiting_in(u, card, dir) != null
	if card.kind in [&"turn", &"delay"]:      # only where an announced attack stands
		return squares.any(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c) != u and not b.unit_at(c).pending.is_empty())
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


## Whether skill `i` of the active Copy, used at once this way, would change nothing on the board. What waits, what is for its
## own Copy and what takes a square of its choice is not asked.
static func idle(b: NxBattle, i: int, dir: int) -> bool:
	var card: Dictionary = b.active().skills[i]
	if b.aiming or card.kind in [&"surge", &"leap", &"usurp"] or card.kind in BattleTerms.SELF_KINDS or card.kind in BattleTerms.PICK_KINDS:
		return false
	return _key(b.preview(i, dir)) == _key(b)


## All that tells two positions of one turn apart but the AP and Movement left, compared by value: no two different ones
## are taken for the same. An empty list stands as null: a battle that is written over keeps its empty ones and fills them.
static func _key(b: NxBattle) -> Array:
	var u := b.active()
	var key := [u.index, b.terrain, b.under, b.queue, b.again, b.aiming, b.seal, b.bolts.size(), b.units.size(), b.rings]
	for t in b.tamers:
		key.append([t.used, t.spent, t.get("quick_used", false)])
	for x in b.units:
		if not x.alive and x.inside < 0 and not x.statue:
			key.append(x.index)
			continue
		if x.statue:                            # it has no turn: what only a turn uses says nothing about it
			key.append([x.index, x.alive, x.pos, x.hp, x.max_hp, x.guard, x.still, x.held, x.shoved, x.ward, x.brace, x.grown, x.gained if x.gained else null, x.graves if x.graves else null,
				x.spent if x.spent else null, x.pending if x.pending else null, x.next_copy, x.lost, x.called, x.copies, x.copy_rounds, x.power, x.ashes])
			continue
		var used: Variant = null
		if x.used.size() > 0:
			used = x.used.duplicate()
			used.sort()
		key.append([x.index, x.alive, x.pos, x.hp, x.max_hp, x.max_ap, x.movement, x.speed, x.guard, x.still, x.boost, x.stride, x.held, x.haste, x.haste_next, x.pace_next,
			x.grown, x.free_steps, x.chased, x.gripped, x.gained if x.gained else null, x.stoked, x.risen, x.barbed, x.ebbing, x.bristling, x.via, x.bloomed, x.pending if x.pending else null,
			x.delayed, x.shoved, x.ward, x.brace, x.flown, x.rooted, x.stepped, mini(x.walked, 2), x.fast, x.robbed,
			x.sapped, x.cut, x.inside, x.spent if x.spent else null, x.graves if x.graves else null, x.next_copy, x.lost, x.ashes, x.sprout, used, 0 if x == u else x.ap, 0 if x == u else x.pace])
	return key


## How good a position is for `side`. What has happened counts in full: Power, a fallen Statue, the turns a side misses for
## a Copy that is gone. What may happen counts by its chance: an announced attack over a Statue or a Copy, the HP a Copy
## has left.
static func score(b: NxBattle, side: int) -> float:
	if b.over:
		return 0.0 if b.winner == 2 else (1000.0 if b.winner == side else -1000.0)
	if not _planning:
		_count_blows(b)
	var total := 0.0
	var way := _way(b, side)
	var edge_near: bool = b.edge_round() > 0 and b.edge_round() - b.round_no <= 1
	var when := _turns(b)
	var foes: Array[NxUnit] = []
	var on := {}                                # who stands where
	var ghosts := {}                            # and the Statues a Copy may stand on
	var risk := {}                              # by Copy: what it stands to lose, for `_danger`
	for u in b.units:
		if u.alive:
			(ghosts if u.statue else on)[u.pos] = u
			if not u.statue:
				risk[u.index] = _risk(b, u, when)
				if u.side != side:
					foes.append(u)
	for bolt in b.bolts:                        # counted like an announced attack
		for c: Vector2i in bolt.cells:
			var t: NxUnit = on.get(c)
			if t != null and not t.statue:
				total += _held(b, t, int(bolt.damage), side, bolt.unit, when, risk) * (1.0 if t.side != side else -1.0)
	if b.again >= 0:
		total += 6.0 if b.units[b.again].side == side else -6.0
	total += _missed(b, side)
	for u in b.units:
		if not u.alive:
			continue
		var mine := u.side == side
		var sign := 1.0 if mine else -1.0
		if u.statue:
			total += (STATUE + POWER * u.hp) * sign
			if edge_near and b.on_edge(u.pos):
				total -= 50.0 * sign
			continue
		total += (BODY + HEALTH * u.hp + 0.5 * u.pace_next + 1.2 * u.boost) * sign
		total -= _danger(risk[u.index], u.hp, _blows[1 - u.side]) * _keen(b, u, side) * sign
		total += (0.08 * u.haste_next + 1.5 * u.grown + (2.0 if u.ward else 0.0) + (1.0 if u.brace else 0.0)) * sign
		total += (1.5 * u.bloomed + 1.2 * u.stoked + (0.8 if u.risen else 0.0) + 0.8 * u.barbed + 0.6 * u.ebbing + 0.6 * u.bristling + (0.8 if u.fast else 0.0)) * sign
		if not u.traits.is_empty():                 # what its body will give it here, and what it gave for good
			total += (0.8 * b.place_ap(u) + 1.5 * int(u.gained.get(&"strucktree", 0))) * sign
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
				for t: NxUnit in [on.get(c), ghosts.get(c)]:
					if t == null or t == u or (card.also == &"pyre" and t.side == u.side):
						continue
					total += _held(b, t, dmg, side, u.index, when, risk, int(card.get("hits", 1))) * (1.0 if t.side != side else -1.0) * (0.5 if int(u.pending.get("wait", 0)) > 0 else 1.0)
			for c in b.light_area(u, card, u.pending.dir):
				var t: NxUnit = on.get(c)
				if t != null and t != u and not t.statue:
					total += _held(b, t, NxBattle.LIGHT_DAMAGE, side, u.index, when, risk) * (1.0 if t.side != side else -1.0)
		if mine:
			total -= 0.5 * _far(u, way, foes)
	return total


## How far a Copy is from what its style is after: an enemy Statue, an enemy Copy, half of both.
static func _far(u: NxUnit, way: PackedInt32Array, foes: Array[NxUnit]) -> float:
	var statue := float(way[u.pos.y * NxBattle.SIZE + u.pos.x])
	if _style == STATUES or foes.is_empty():
		return statue
	var copy := 99
	for o in foes:
		copy = mini(copy, absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y))
	return float(copy) if _style == HUNTER else 0.5 * (statue + copy)


## How keen the style is on a target of `side`: more on its own, less on the other. Own Copies and Statues count the same for
## every style, and so does what would win the battle.
static func _keen(b: NxBattle, t: NxUnit, side: int) -> float:
	if _style == FREE or t.side == side:
		return 1.0
	if t.statue == (_style == STATUES):
		return LEAN
	var st := t if t.statue else (b.units[t.copy_of] if t.copy_of >= 0 else null)
	if st != null and st.alive and st.hp <= (NxBattle.HIT_POWER if t.statue else NxBattle.FALL_POWER) and _last(b, st):
		return 1.0
	return 1.0 / LEAN


## Whether the fall of this Statue ends the battle.
static func _last(b: NxBattle, st: NxUnit) -> bool:
	return b.statues_of(st.side).size() == 1


## When each living Copy has its next turn, to be compared: first those of this round, then by Speed.
static func _turns(b: NxBattle) -> Dictionary:
	var out := {}
	for k in range(b.turn, b.queue.size()):
		if not out.has(b.queue[k]) and b.units[b.queue[k]].alive:
			out[b.queue[k]] = float(k)
	for u in b.units:
		if u.alive and not u.statue and not out.has(u.index):
			out[u.index] = 1000.0 - b.speed_of(u) - u.haste_next + u.haste + 0.5 * u.side
	return out


## What the turns count that Copies which are gone miss until their Statue calls the next: those of `side` against it. Counted
## from where the plan began, so that a Copy that falls before its turn misses that one too, whenever its fall is looked at.
static func _missed(b: NxBattle, side: int) -> float:
	var began: int = _since.round if not _since.is_empty() else b.round_no
	var acted: Array = _since.acted if not _since.is_empty() else b.queue.slice(0, b.turn)
	var total := 0.0
	var lack := {}
	for k in range(b.units.size() - 1, -1, -1):
		var u := b.units[k]
		if u.statue or u.alive or u.inside >= 0 or u.sprout or u.copy_of < 0:
			continue
		var st := b.units[u.copy_of]
		if not st.alive or st.next_copy == 0:
			continue
		if not lack.has(st.index):
			lack[st.index] = st.copies - b.copies_of(st)
		if lack[st.index] <= 0:
			continue
		lack[st.index] -= 1
		var turns := maxi(0, st.next_copy - began - 1) + int(not acted.has(u.index))
		total += TURN * turns * (-1.0 if st.side == side else _keen(b, u, side))
	return total


## What the fall of a Copy would cost its side now: its body, the turns until the next one comes, the Power of its Statue.
static func _fall(b: NxBattle, u: NxUnit, when: Dictionary) -> float:
	var st := b.units[u.copy_of] if u.copy_of >= 0 else null
	if st == null or not st.alive:
		return BODY + 2.0 * TURN
	var worth := BODY + TURN * (st.copy_rounds - 1 + int(when.get(u.index, 1000.0) < 900.0))
	if not u.sprout:
		worth += POWER * mini(NxBattle.FALL_POWER, st.hp)
		if st.hp <= NxBattle.FALL_POWER:
			worth += STATUE + (LAST if _last(b, st) else 0.0)
	return worth


## How much of its fall counts already for a Copy with `hp` left, of what it stands to lose (`_risk`): the fewer blows of
## `blow` damage it still takes, the more.
static func _danger(risk: float, hp: int, blow := 1) -> float:
	return risk / maxi(1, ceili(hp / float(blow)))


## What a Copy that takes one blow more stands to lose: the part of its fall that counts already, more by the enemies that can strike it at
## once before its next turn.
static func _risk(b: NxBattle, u: NxUnit, when: Dictionary) -> float:
	var near := 0
	if u.guard <= 0:
		var mine: float = when[u.index]
		for k: int in when:
			if near < 2 and when[k] < mine and b.units[k].side != u.side:
				var o := b.units[k]
				if absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y) <= _strikes(o)[1]:
					near += 1
	return _fall(b, u, when) * (DANGER + DANGER_NEAR * near)


## How a monster strikes at once, by its cards: [the most damage to a Copy, how far off it can strike one in a turn: its
## Movement, the AP the skill leaves it, the reach of the skill]; [0, -1] with no such skill.
static func _strikes(u: NxUnit) -> Array[int]:
	var key := u.copy_of if u.copy_of >= 0 else u.index
	if _planning and _biting.has(key):
		return _biting[key]
	var out: Array[int] = [0, -1]
	for c in u.skills:
		if not c.kind in BITES:
			continue
		var blow := NxBattle.blow(c)
		if blow <= 0 and c.also == &"swept":
			blow = 1
		if blow <= 0 or int(c.cost) > u.max_ap:
			continue
		var reach := int(c.reach) + int(c.kind == &"jump")
		if c.kind != &"dash" and c.kind != &"jump":
			for o: Vector2i in BattleTerms.SHAPES.get(c.shape, []):
				reach = maxi(reach, absi(o.x) + absi(o.y))
		reach += NxMarks.has(c, "run")
		out[0] = maxi(out[0], blow)
		out[1] = maxi(out[1], u.movement + u.max_ap - int(c.cost) + maxi(1, reach))
	_biting[key] = out
	return out


static func _count_blows(b: NxBattle) -> void:
	_biting.clear()
	_blows = [1, 1]
	for u in b.units:
		if not u.statue:
			_blows[u.side] = maxi(_blows[u.side], _strikes(u)[0])
		elif u.mould != null:                       # its Copy may be gone for now
			for c in u.mould.skills:
				if c.kind in BITES:
					_blows[u.side] = maxi(_blows[u.side], NxBattle.blow(c))


## What it is worth that `t` stands in an announced attack of `dmg` damage and `power` Power by the Copy `by`, seen from `side`. A Copy that has
## a turn before may still leave. A Statue cannot, but every enemy Copy that has a turn before may answer: one that is gone
## does not. An own Statue that would fall weighs more than an enemy's: the attack that stands already acts before one
## announced now, and the last Statue is the battle.
static func _held(b: NxBattle, t: NxUnit, dmg: int, side: int, by: int, when: Dictionary, risk: Dictionary, power := NxBattle.HIT_POWER) -> float:
	var at: float = when.get(by, 1000.0)
	if not t.statue:
		var before: bool = when.get(t.index, 0.0) < at
		if t.guard > 0 and not before:
			return 0.0
		var chance := CHANCE_SURE if not before else (CHANCE_HELD if t.held == 1 or t.held == 2 else CHANCE)
		var blow := _blows[1 - t.side]
		var now := _danger(risk[t.index], t.hp, blow)
		var worth := _fall(b, t, when) + HEALTH * t.hp - now if dmg >= t.hp else _danger(risk[t.index], t.hp - dmg, blow) - now + HEALTH * dmg
		return chance * worth * _keen(b, t, side)
	if t.guard > 0:
		return 0.0
	var answers := 0
	for k: int in when:
		if when[k] < at and b.units[k].side == t.side:
			answers += 1
	var chance := CHANCE_STATUE - ANSWER * mini(3, answers)
	if t.hp > power:
		return POWER * power * chance * _keen(b, t, side)
	var last := _last(b, t)
	return ((180.0 if last else 55.0) if t.side == side else (75.0 if last else 38.0)) * chance * _keen(b, t, side)


## For every square the steps to the nearest enemy Statue of `side`, around Blocks.
static func _way(b: NxBattle, side: int) -> PackedInt32Array:
	var key := "%d|%d|%d" % [side, b.rings, hash(b.terrain)]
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
	for u in b.units:
		if u.alive and u.statue and u.side != side:
			d[u.pos.y * n + u.pos.x] = 0
			open.append(u.pos.y * n + u.pos.x)
	while not open.is_empty():
		var at: int = open.pop_front()
		var c := Vector2i(at % n, at / n)
		for dir in NxBattle.DIRS:
			var to := c + dir
			if not b.inside(to) or b.ground(to) == NxBattle.BLOCK:
				continue
			if d[at] + 1 < d[to.y * n + to.x]:
				d[to.y * n + to.x] = d[at] + 1
				open.append(to.y * n + to.x)
	_ways[key] = d
	return d


## Where the side whose turn it is to set a Statue before the battle sets it (`NxBattle.placing`). Before an enemy Statue
## stands: inside the edge, which falls, and off the middle; then as far from the enemy Statues as it can, on the edge
## too, then from its own. Of equal squares the first in an order drawn from the board, so that it is the same for the
## same battle.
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
		var mid := absi(c.x * 2 - NxBattle.SIZE + 1) + absi(c.y * 2 - NxBattle.SIZE + 1)
		var key := [1 if b.on_edge(c) and (foe == 99 or b.placing.size() + b.units.filter(func(o: NxUnit) -> bool: return o.statue).size() > 2) else 0, -foe if foe < 99 else -mid, -own, hash([c, b.units.size(), hash(b.terrain)]) % 1000]
		if best_key.is_empty() or key < best_key:
			best = c
			best_key = key
	return best


## Plays one action of a plan.
static func act(b: NxBattle, a: Dictionary) -> void:
	match a.type:
		"step": b.step(a.dir)
		"skill": b.use_skill(a.i, a.dir, a.at)
		"tamer": b.use_tamer(a.i, a.cell, a.cell2)


## Of the squares an own announced attack may be set on (`BattleTerms.PICK_ALSO`) those from which it holds an enemy, those
## that hold a Statue first; six at most.
static func _choices_held(b: NxBattle, u: NxUnit, card: Dictionary, dir: int, all: Array[Vector2i]) -> Array[Vector2i]:
	var statues: Array[Vector2i] = []
	var copies: Array[Vector2i] = []
	for c in all:
		var foes := b.area(u, card.merged(b.settled(u, card, dir, c)), dir).map(func(o: Vector2i) -> Array[NxUnit]: return b.units_at(o).filter(func(t: NxUnit) -> bool: return t.side != u.side)).filter(func(on: Array) -> bool: return not on.is_empty())
		if foes.any(func(on: Array) -> bool: return on[-1].statue):
			statues.append(c)
		elif not foes.is_empty():
			copies.append(c)
	return (statues + copies).slice(0, 6)
## The squares worth trying for the light mark of a Copy that will stand on it (Ball Lightning): where an enemy Copy
## stands, and the two free ones nearest to an enemy Statue.
static func _landings(b: NxBattle, u: NxUnit, all: Array[Vector2i]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var free: Array[Vector2i] = []
	for c in all:
		var t := b.unit_at(c)
		if t != null and t.side != u.side and not t.statue:
			out.append(c)
		elif b._open(c):
			free.append(c)
	var way := _way(b, u.side)
	free.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return [way[x.y * NxBattle.SIZE + x.x], x.y, x.x] < [way[y.y * NxBattle.SIZE + y.x], y.y, y.x])
	out.append_array(free.slice(0, 2))
	return out if not out.is_empty() else all.slice(0, 1)


## Whether an own skill that is a trick can do anything this way.
static func _worth_trick(b: NxBattle, u: NxUnit, card: Dictionary, dir: int) -> bool:
	var squares := b.area(u, card, dir)
	var others := squares.filter(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c) != u and not b.unit_at(c).statue)
	match card.kind:
		&"slip": return not others.is_empty() and b._open(u.pos + NxBattle.DIRS[dir] * 2)
		&"toll": return not others.is_empty()
		&"whirl": return dir == 0 and not others.is_empty()
		&"pool": return dir == 0
		&"snuff": return dir == 0 and squares.any(func(c: Vector2i) -> bool: return b.unit_at(c) != null and b.unit_at(c).side != u.side and not b.unit_at(c).pending.is_empty())
		&"swallow": return others.any(func(c: Vector2i) -> bool: return b.unit_at(c).side != u.side and b.unit_at(c).hp <= int(card.damage))
		&"gnaw": return squares.any(func(c: Vector2i) -> bool: return b.ground(c) == NxBattle.BLOCK)
		&"gate": return not others.is_empty()
	return not squares.is_empty()


## What its own side has: the HP of its living Copies and the Power of its standing Statues.
static func _own_health(b: NxBattle, side: int) -> int:
	var n := 0
	for u in b.units:
		if u.alive and u.side == side:
			n += u.hp
	return n
