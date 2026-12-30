extends SceneTree
## Measuring tool for the battle: the AI sets the Statues and plays both sides; one line per run with the sums.
## See tools/README.md.
# -- <team> <size> <battles> <seed> [<rank> [tamers]] [<option> ...]
# <team>: monsters per side, or `3:1`. <size>: the side of the board, 5 or 7. <rank>: 0 to 15 (four steps for each of the four
# stages, `Growth.rank_name`), 15 when left out, or `a:b` for side one at rank a against side two at rank b. `tamers`: each
# side has a tamer of the same stage (`Growth.tamer_rank`), drawn at random.
# Every battle has a seed of its own from <seed> and its number: the same call draws the same battles whatever the AI does.
# Options, in any order after the rank:
#   style=a[:b]       what the AI is keen on: `free` (the default), `hunter` (Copies), `statue`
#   level=a[:b]       how thoroughly it looks: `easy`, `normal`, `hard` (the default; it alone thinks of the answers)
#   swap              every battle is fought twice, the second time with the seats changed: `a:b` then means team A and team
#                     B, who sit on side one in turn; the lines `TEAM` count by team. A and B alike in everything
#                     fight the same battle twice.
#   time=s            begins no more battles (with `swap`: pairs) after so many seconds; the lines count those fought
#   mirror            both sides fight with the same monsters, drawn once per battle
#   species=a[:b]     the species of every monster (of side one : of side two) instead of one drawn
#   tried             draws only species with ways written down (`NxMonster.ways`), no two alike on a side
#   drawn             draws only the species of Random Battle (`NxContent.drawn_ids`), no two alike on a side
#   kin=a element=a   draws only monsters of that Kin or Element (`stone`, `water`)
#   talent=n          the talent
#   plan=a[:b]        how a side fills its slots: `any` (at random; a species with ways goes one of them), `way1`, `way2`
#                     (as written down), `random` (at random, whatever is written down), `attack` (the pool of the
#                     Element first), `position` (the pool of the Kin first), `own` (its own first)
#   stats=a+a[:…]     the trainings a side takes, in this order, by stat, one step each (`hp`, `movement`, `ap`, `power`: `Training.FIELDS`)
#   take=id+id[:…]    what a side takes before all else (`elem_up2@blaze`: an upgrade with the skill it goes on)
#   ban=id+id[:…]     nodes a side does not take; an id that ends in `*` bans every node that begins so (`stat_*`)
#   With `mirror`, a side two with another plan, stats or nodes to take keeps the monster of side one (species, talent,
#   foreign entries) and fills its slots anew.
#   give=what+what    what one side gets on top, for nothing; the side changes with every battle, and the row says
#                     how often it won. `hp:1` `ap:1` `movement:1` `speed:10` `copies:1` `copy_rounds:-1` `power:1`
#                     (a number added to the monster) · `flag:statue_moves` · `trait:<name>` · `node:<id>` (a node of its
#                     pools) · `skill:<id>` (a skill it carries on top) ·
#                     `instant:1`, `announced:2` (damage of all such skills)
#   fallen=n          a side has lost once n of its Statues have fallen (`NxBattle.fallen_lose`); without it, all
#   both=what+what    the same gifts, to both sides in every battle: a way to try another base value
#   Another base value for both sides, to try it; without them the rules as they stand:
#   power=n           the Power a Statue begins with (1)
#   fall=n            the Power a fallen Copy takes from its Statue (1)
#   strike=n          the damage of every Strike and every own attack at once before its upgrades (1)
#   replace=n         the rounds until the next Copy comes (2)
#   trace             prints what happens in every battle, line by line
# Lines besides `ROW`: `TEAM <side or team> <style> <level> | battles | wins | Copies it felled | Power it took by announcements | by
# felled Copies | Power the edge took from the other | plans | tries ran out | ms a plan | ms the longest`, in sums over all battles but the last two.
#   detail            lines `TALLY <group> <key> <games> <wins> <rounds> <under 3> <over 5>` for species (`side1`, `side2`: of that side alone), way, Kin, Element,
#                     node taken, skill carried, and `USE <skill> <uses>`; `HIST` counts the battles by rounds
# `REACH <side or team> | teams with 0, 1, 2, 3 monsters that carry an attack on Statues | wins of each | rounds of each`: a side
# with none can only fell Copies.

const LEVEL_NAMES: Array[String] = ["easy", "normal", "hard"]

var opt := {}


func _tally() -> Dictionary:
	return {wins = 0, copies = 0, attacks = 0, exposed = 0, falls = 0, edge = 0, plans = 0, out = 0, time = 0, longest = 0}


func _pair(key: String, fallback: String) -> Array:
	var v: String = opt.get(key, fallback)
	return [v.get_slice(":", 0), v.get_slice(":", 1) if ":" in v else v]


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var sizes: Array = [int(a[0].get_slice(":", 0)), int(a[0].get_slice(":", 1)) if ":" in a[0] else int(a[0])]
	NxBattle.SIZE = int(a[1])
	var count := int(a[2])
	var rng := RandomNumberGenerator.new()
	rng.seed = int(a[3])
	var ranks: Array = [Growth.max_rank(), Growth.max_rank()]      # `<rank>` may be `a:b`: side one at rank a, side two at rank b
	if a.size() > 4:
		ranks = [int(a[4].get_slice(":", 0)), int(a[4].get_slice(":", 1)) if ":" in a[4] else int(a[4])]
	var tamers := false
	for k in range(5, a.size()):
		if a[k] == "tamers":
			tamers = true
		elif "=" in a[k]:
			opt[a[k].get_slice("=", 0)] = a[k].get_slice("=", 1)
		else:
			opt[a[k]] = "1"
	NxBattle.FALL_POWER = int(opt.get("fall", str(NxBattle.FALL_POWER)))
	NxBattle.BLOW = int(opt.get("strike", str(NxBattle.BLOW)))
	var base := {power = int(opt.get("power", str(NxContent.STATS[&"power"].start))) - int(NxContent.STATS[&"power"].start), copy_rounds = int(opt.get("replace", str(NxUnit.new().copy_rounds))) - NxUnit.new().copy_rounds}
	var mirror := opt.has("mirror")
	var detail := opt.has("detail")
	var gives: Array = Array(String(opt.get("give", "")).split("+", false))
	var boths: Array = Array(String(opt.get("both", "")).split("+", false))
	var species := _pair("species", "")
	var stats := _pair("stats", "")
	var plans := _pair("plan", "any")
	var takes := _pair("take", "")
	var bans := _pair("ban", "")
	var styles := _pair("style", "free").map(func(x: String) -> int: return NxAi.STYLES.find(x))
	var levels := _pair("level", "hard").map(func(x: String) -> int: return LEVEL_NAMES.find(x))
	if -1 in styles or -1 in levels:
		push_error("sim: unknown style or level")
		quit(1)
		return
	var swap := opt.has("swap")
	if swap and sizes[0] != sizes[1]:
		push_error("sim: swap needs teams of the same size")
		quit(1)
		return
	var apart := opt.has("tried") or opt.has("drawn")
	var ids := NxContent.drawn_ids() if opt.has("drawn") else NxContent.tried_ids() if opt.has("tried") else NxContent.species_ids()
	for key: String in ["kin", "element"]:
		if opt.has(key):
			ids = ids.filter(func(id: StringName) -> bool: return String(NxContent.species(id).get(key)).ends_with("_" + opt[key]))
	var sum := {rounds = 0, under3 = 0, over5 = 0, win0 = 0, win1 = 0, draw = 0, open = 0, first = 0, firsts = 0, announced = 0, hits = 0, copies = 0, tamer = 0, lastwin = 0, set = 0, fastwin = 0, given = 0, givenwin = 0}
	var tally := {}
	var uses := {}
	var hist := {}
	var falls := {games = 0, second = 0, end = 0, same = 0, turned = 0}
	var team := [_tally(), _tally()]        # by side, with `swap` by team
	var reach := [{}, {}]                   # by side or team: monsters that can strike a Statue → [battles, wins, rounds]
	var began := Time.get_ticks_msec()
	var asked := count
	for n in asked:
		if opt.has("time") and not (swap and n % 2 == 1) and Time.get_ticks_msec() - began > float(opt["time"]) * 1000:
			count = n
			break
		var flip := int(swap and n % 2 == 1)     # team A (0) sits on side `flip`
		rng.seed = hash([int(a[3]), n / 2 if swap else n])
		var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
		var made: Array = [[], []]              # what each side drew, for the tallies
		var lucky := (n / 2 if swap else n) % 2 if not gives.is_empty() else -1      # the side that is given something
		for side in 2:
			for i in sizes[side]:
				var m: Dictionary
				if mirror and side == 1 and i < made[0].size():
					m = made[0][i].duplicate(true)
					if plans[0] != plans[1] or takes[0] != takes[1] or stats[0] != stats[1] or bans[0] != bans[1]:
						_spend(m, ranks[side], rng, plans[side], stats[side], takes[side], bans[side])
				else:
					var id: StringName = StringName(species[side]) if species[side] != "" else ids[rng.randi_range(0, ids.size() - 1)]
					while apart and species[side] == "" and made[side].any(func(o: Dictionary) -> bool: return o.species == id):
						id = ids[rng.randi_range(0, ids.size() - 1)]
					m = _monster(id, ranks[side], rng, plans[side], stats[side], takes[side], bans[side])
				if side == lucky:
					for g: String in gives:
						if g.begins_with("node:"):
							_take(m, g.get_slice(":", 1))
				made[side].append(m)
				var u := NxBuild.monster(m)
				u.power = maxi(1, u.power + base.power)
				u.copy_rounds = maxi(1, u.copy_rounds + base.copy_rounds)
				for g: String in boths:
					_give(u, g)
				if side == lucky:
					for g: String in gives:
						_give(u, g)
				teams[side].append(u)
		var board := rng.randi()
		var drawn := [{}, {}]
		if tamers:
			for side in 2:
				drawn[side] = NxBuild.tamer(Growth.random_tamer(Growth.tamer_rank(ranks[side]), rng))
		if flip == 1:                           # what was drawn for team A sits on side two
			teams.reverse()
			made.reverse()
			drawn.reverse()
			lucky = 1 - lucky if lucky >= 0 else -1
		var b := NxBattle.create(teams[0], teams[1], board)
		b.fallen_lose = int(opt.get("fallen", "0"))
		if tamers:
			for side in 2:
				b.tamers[side] = drawn[side]
		var last := -1                          # the side that set last
		var fast := -1                          # the side of the fastest monster: the last of the order as the battle made it
		if not b.placing.is_empty():
			fast = b.placing[-1].side
		while not b.placing.is_empty():
			last = b.placing[0].side
			b.place(NxAi.place(b))
		if opt.has("trace"):
			print("BATTLE %d" % n)
			for side in 2:
				for u: NxUnit in teams[side]:
					print("  side %d: %s HP %d AP %d Movement %d Speed %d · %s · %s" % [side + 1, u.name, u.max_hp, u.max_ap, u.movement, u.speed, ", ".join(u.skills.map(func(c: Dictionary) -> String: return c.name)), ", ".join(u.traits)])
			for st in b.units:
				if st.statue:
					print("  %s (side %d) at %s, Power %d" % [st.name, st.side + 1, st.pos, st.hp])
			for y in NxBattle.SIZE:
				var row := "  "
				for x in NxBattle.SIZE:
					var o := b.unit_at(Vector2i(x, y))
					row += ("S%d" % (o.side + 1) if o.statue else "c%d" % (o.side + 1)) if o != null else ".#^>v<"[b.ground(Vector2i(x, y))] + " "
					row += " "
				print(row)
		b.events.clear()
		b.start()
		var first := 0
		var guard := 0
		while not b.over and guard < 1500:
			guard += 1
			var me := b.serial
			var mover: int = b.active().side ^ flip
			var from := Time.get_ticks_usec()
			var plan := NxAi.plan(b, levels[mover], styles[mover])
			from = Time.get_ticks_usec() - from
			team[mover].time += from
			team[mover].longest = maxi(team[mover].longest, from / 1000)
			team[mover].plans += 1
			team[mover].out += int(NxAi.ran_out)
			for act in plan:
				if act.type == "skill":
					var sid := String(b.active().skills[act.i].id)
					uses[sid] = int(uses.get(sid, 0)) + 1
				NxAi.act(b, act)
				if b.over or b.serial != me:
					break
			if not b.over and b.serial == me:
				b.end_turn()
			for e in b.events:
				if opt.has("trace") and e.text != "":
					print("    %s%s" % [e.text, (" %s→%s" % [e.from, e.to]) if e.type in ["use", "announce", "resolve", "summon"] else ""])
				elif opt.has("trace") and e.type in ["move", "dash", "push", "teleport"] and e.unit >= 0:
					print("      %s %s %s→%s" % [b.units[e.unit].name, e.type, e.from, e.to])
				match e.type:
					"announce": sum.announced += 1
					"damage":
						sum.hits += 1
						if b.units[e.unit].statue:
							var foe: Dictionary = team[(1 - b.units[e.unit].side) ^ flip]
							match e.get("kind", &"skill"):
								&"edge": foe.edge += int(e.amount)
								&"power": foe.falls += int(e.amount)
								&"exposed": foe.exposed += int(e.amount)
								_: foe.attacks += int(e.amount)
					"fall":
						if b.units[e.unit].statue and first == 0:
							first = b.round_no
						elif b.units[e.unit].copy_of >= 0 and not "vanishes" in e.text:      # felled, not gone with its Statue
							sum.copies += 1
							team[(1 - b.units[e.unit].side) ^ flip].copies += 1
					"tamer": sum.tamer += 1
			b.events.clear()
		sum.rounds += b.round_no
		sum.under3 += 1 if b.round_no < 3 else 0
		sum.over5 += 1 if b.round_no > 5 else 0
		hist[b.round_no] = int(hist.get(b.round_no, 0)) + 1
		if not b.over:
			sum.open += 1
		elif b.winner == 2:
			sum.draw += 1
		else:
			sum["win%d" % b.winner] += 1
			team[b.winner ^ flip].wins += 1
			if b.winner == last:
				sum.lastwin += 1
			if b.winner == fast:
				sum.fastwin += 1
		if lucky >= 0:
			sum.given += 1
			sum.givenwin += 1 if b.over and b.winner == lucky else 0
		if last >= 0:
			sum.set += 1
		if first > 0:
			sum.first += first
			sum.firsts += 1
		if swap:                                # both battles of a pair stand one after the other, to be weighed together
			print("PAIR %d %s %d" % [n / 2, "open" if not b.over else "draw" if b.winner == 2 else "AB"[b.winner ^ flip], b.round_no])
		for side in 2:
			var able: int = teams[side].filter(_strikes_statues).size()
			var row: Array = reach[side ^ flip].get_or_add(able, [0, 0, 0])
			row[0] += 1
			row[1] += int(b.over and b.winner == side)
			row[2] += b.round_no
		_count_falls(falls, b)
		if detail:
			for side in 2:
				var won := 1 if b.over and b.winner == side else 0
				for m: Dictionary in made[side]:
					var sp := NxContent.species(m.species)
					_count(tally, "species", String(m.species), won, b.round_no)
					_count(tally, "side%d" % (side + 1), String(m.species), won, b.round_no)
					_count(tally, "kin", String(sp.kin), won, b.round_no)
					_count(tally, "element", String(sp.element), won, b.round_no)
					if m.has("way"):
						_count(tally, "way", "%s:%s" % [m.species, String(sp.ways[m.way].name).replace(" ", "_")], won, b.round_no)
					for id in m.nodes:
						_count(tally, "node", String(id), won, b.round_no)
					for id in m.carried:
						_count(tally, "carried", String(id), won, b.round_no)
					_count(tally, "carried_n", str(m.carried.size()), won, b.round_no)
	if count == 0:
		print("no battle in the time given")
		quit()
		return
	var c := float(count)
	# ROW | team | rank | board | tamers | battles | mean rounds | under 3 | over 5 | side one / side two / draw | not ended |
	# first Statue falls (mean round) | announced | losses of HP and hits | Copies felled | tamer skills | last setter won | fastest side won | the side given something won
	print("ROW | %s | %s | %d | %s | %d | %.1f | %d | %d | %d / %d / %d | %d | %.1f | %.1f | %.1f | %.1f | %.1f | %s | %s | %s |" % [a[0].replace(":", " against ") if ":" in a[0] else "%s against %s" % [a[0], a[0]], a[4] if a.size() > 4 else str(Growth.max_rank()), NxBattle.SIZE, "yes" if tamers else "no", count, sum.rounds / c, sum.under3, sum.over5, sum.win0, sum.win1, sum.draw, sum.open, float(sum.first) / maxi(1, sum.firsts), sum.announced / c, sum.hits / c, sum.copies / c, sum.tamer / c, ("%d of %d" % [sum.lastwin, sum.set]) if sum.set > 0 else "—", ("%d of %d" % [sum.fastwin, sum.set]) if sum.set > 0 else "—", ("%d of %d" % [sum.givenwin, sum.given]) if sum.given > 0 else "—"])
	# SUM: the same as numbers, to be added up over several processes
	print("SUM %d %d %d %d %d %d %d %d %d %d %d %d %d %d" % [count, sum.rounds, sum.under3, sum.over5, sum.win0, sum.win1, sum.draw, sum.open, sum.givenwin, sum.given, sum.fastwin, sum.announced, sum.copies, sum.tamer])
	for k in 2:
		var t: Dictionary = team[k]
		print("EXPOSED %s | %d |" % [["A", "B"][k] if swap else str(k + 1), t.exposed])
		print("TEAM %s %s %s | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d |" % [["A", "B"][k] if swap else str(k + 1), NxAi.STYLES[styles[k]], LEVEL_NAMES[levels[k]], count, t.wins, t.copies, t.attacks, t.falls, t.edge, t.plans, t.out, t.time / 1000 / maxi(1, t.plans), t.longest])
	for k in 2:
		var parts: Array = range(4).map(func(n: int) -> Array: return reach[k].get(n, [0, 0, 0]))
		print("REACH %s | %s | %s | %s |" % [["A", "B"][k] if swap else str(k + 1), " ".join(parts.map(func(x: Array) -> String: return str(x[0]))), " ".join(parts.map(func(x: Array) -> String: return str(x[1]))), " ".join(parts.map(func(x: Array) -> String: return str(x[2])))])
	var line := "HIST"
	for r in range(1, 14):
		line += " %d" % int(hist.get(r, 0))
	print(line)
	# FALLS: the battles three against three or more, in which a side had lost two Statues | mean round of that second
	# fall | mean round of the end | that side lost in the end | it did not: what `fallen=2` would have turned round
	if falls.games > 0:
		print("FALLS | %d | %.1f | %.1f | %d | %d |" % [falls.games, falls.second / float(falls.games), falls.end / float(falls.games), falls.same, falls.turned])
	if detail:
		for key: String in tally:
			print("TALLY %s %d %d %d %d %d" % ([key] + tally[key]))
		for key: String in uses:
			print("USE %s %d" % [key, uses[key]])
	quit()


## Whether a monster carries an announced attack that can hit a guarded Statue.
static func _strikes_statues(u: NxUnit) -> bool:
	return u.skills.any(func(c: Dictionary) -> bool: return c.kind in [&"surge", &"leap"] and int(c.damage) > 0)


func _count(tally: Dictionary, group: String, key: String, won: int, rounds: int) -> void:
	var k := "%s %s" % [group, key]
	if not tally.has(k):
		tally[k] = [0, 0, 0, 0, 0]
	tally[k][0] += 1
	tally[k][1] += won
	tally[k][2] += rounds
	tally[k][3] += int(rounds < 3)
	tally[k][4] += int(rounds > 5)


## When a side first had lost two Statues of three, and how the battle went on.
func _count_falls(falls: Dictionary, b: NxBattle) -> void:
	var lost := [0, 0]
	for f in b.statue_falls:
		lost[f.x] += 1
		if lost[f.x] == 2:
			if b.units.filter(func(u: NxUnit) -> bool: return u.statue and u.side == f.x).size() < 3:
				return
			falls.games += 1
			falls.second += f.y
			falls.end += b.round_no
			falls["same" if b.winner == 1 - f.x else "turned"] += 1
			return


## A monster drawn, with what the options fix: its talent and how it fills its points and slots.
func _monster(id: StringName, rank: int, rng: RandomNumberGenerator, plan: String, stats: String, take: String, ban: String) -> Dictionary:
	var m := Growth.fresh(id, rng, rank)
	if opt.has("talent"):
		m.talent = int(opt["talent"])
		m.specials = Growth.random_specials(NxContent.species(id), rng, m.talent)
	_spend(m, rank, rng, plan, stats, take, ban)
	return m


## Fills the points and slots of a monster anew.
func _spend(m: Dictionary, rank: int, rng: RandomNumberGenerator, plan: String, stats: String, take: String, ban: String) -> void:
	var bans: Array = Array(ban.split("+", false))
	m.rank = rank
	m.nodes = {}
	m.carried = []
	m.erase("way")
	var ways := NxContent.species(m.species).ways.size()
	if plan in ["way1", "way2"] or plan == "any" and ways > 0 and stats + take + ban == "":
		m.way = int(plan == "way2") if plan != "any" else rng.randi_range(0, ways - 1)
		Growth.follow(m, m.way)
		return
	for stat in stats.split("+", false):
		var k := 1
		while m.nodes.has("stat_%s_%d" % [stat, k]):
			k += 1
		_take(m, "stat_%s_%d" % [stat, k])
	for id in take.split("+", false):
		_take(m, id)
	Growth.spend(m, rng, func(open: Array) -> Array:      # [branch, node, skill] each
		open = open.filter(func(x: Array) -> bool:
			return not bans.any(func(b: String) -> bool: return String(x[1].id).match(b)))
		var first := open.filter(func(x: Array) -> bool: return x[0] == {"attack": "element", "position": "kin", "own": "own"}.get(plan, ""))
		return open if first.is_empty() else first)


## Learns `what` (`id` or `id@skill`) if it can be learned.
func _take(m: Dictionary, what: String) -> void:
	var wrong: Array[String] = []
	Growth._take(m, what, wrong)
	for w in wrong:
		push_error("sim: %s: %s" % [m.species, w])


## Gives the monster that fights something on top (`give=`).
func _give(u: NxUnit, g: String) -> void:
	var what := g.get_slice(":", 0)
	var value := g.get_slice(":", 1)
	match what:
		"hp": u.max_hp += int(value); u.hp = u.max_hp
		"ap": u.max_ap += int(value)
		"movement": u.movement += int(value)
		"speed": u.speed += int(value)
		"copy_rounds": u.copy_rounds = maxi(1, u.copy_rounds + int(value))
		"copies", "power": u.set(what, int(u.get(what)) + int(value))
		"flag": u.set(value, true)
		"trait": u.traits.append(StringName(value))
		"skill": u.skills.append(NxContent.card(StringName(value)))
		"instant", "announced":
			for c in u.skills:
				var instant: bool = c.kind == &"strike" or c.kind == &"dash"
				var announced: bool = c.kind == &"surge" or c.kind == &"leap"
				if c.damage > 0 and ((what == "instant" and instant) or (what == "announced" and announced)):
					c.damage += int(value)
		"node": pass                            # taken before the monster was built
		_: push_error("sim: unknown gift %s" % g)
