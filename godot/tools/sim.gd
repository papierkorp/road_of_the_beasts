extends SceneTree
## Measuring tool for the battle: the AI sets the Statues and plays both sides; one line per run with the sums.
## See tools/README.md.
# -- <team> <size> <battles> <seed> [<rank> [tamers]] [<option> ...]
# <team>: monsters per side, or `3:1`. <size>: the side of the board, 5 or 7. <rank>: 0 to 15, or `a:b` for side
# one at rank a against side two at rank b. `tamers`: each side has a tamer of its rank, drawn at random.
# Options, in any order after the rank:
#   mirror            both sides fight with the same monsters, drawn once per battle
#   species=a[:b]     the species of every monster (of side one : of side two) instead of one drawn
#   kin=a element=a   draws only monsters of that Kin or Element (`stone`, `water`)
#   nature=a[:b]      the stat branch; talent=n the talent
#   plan=a[:b]        how a side spends its SP: `any` (at random), `statue` (Statue nodes first), `copies` (no
#                     Statue node), `stats` (the stat branch first), `nostats` (no node of the stat branch)
#   take=id+id[:…]    nodes a side takes before all others, whatever their tier; they are paid at the full price
#   ban=id+id         nodes nobody takes; an id that ends in `*` bans every node that begins so (`st_*`)
#   With `mirror`, a side two with another plan or other nodes to take keeps the monster of side one (species,
#   talent, stat branch, special branch) and spends its SP anew.
#   give=what+what    what one side gets on top, for nothing; the side changes with every battle, and the row says
#                     how often it won. `hp:2` `ap:1` `movement:1` `speed:10` `copies:1` `copies_start:1` `copy_rounds:-1`
#                     `statue_hits:1` `copy_hp_more:1` (a number added to the monster) · `flag:statue_moves` (also
#                     statue_strides) · `trait:<name>` · `node:<id>` (a node of its
#                     tree, with the nodes it needs) · `skill:<id>` (a skill it carries on top) ·
#                     `instant:1`, `announced:2` (damage of all such skills)
#   company=a[:b]     how the Copies of every monster come (`NxContent.COMPANIES`), whatever its own kind; values of it can be
#                     changed: `loner/rounds.2/ap.0` (start, most, rounds, hp, ap, cap). Three against three a side can be mixed:
#                     `loner+pair+flock`, one for each monster
#   both=what+what    the same gifts, to both sides in every battle: a way to try another base value
#   trace             prints what happens in every battle, line by line
#   detail            lines `TALLY <group> <key> <games> <wins> <rounds> <under 3> <over 5>` for species (`side1`, `side2`: of that side alone), Kin, Element, stat branch,
#                     node taken, skill carried, and `USE <skill> <uses>`; `HIST` counts the battles by rounds

var opt := {}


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
	var ranks: Array = [2, 2]                 # `<rank>` may be `a:b`: side one at rank a, side two at rank b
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
	var mirror := opt.has("mirror")
	var detail := opt.has("detail")
	var gives: Array = Array(String(opt.get("give", "")).split("+", false))
	var boths: Array = Array(String(opt.get("both", "")).split("+", false))
	var species := _pair("species", "")
	var natures := _pair("nature", "")
	var plans := _pair("plan", "any")
	var takes := _pair("take", "")
	var companies := _pair("company", "")
	var ids := NxContent.species_ids()
	for key: String in ["kin", "element"]:
		if opt.has(key):
			ids = ids.filter(func(id: StringName) -> bool: return String(NxContent.species(id).get(key)).ends_with("_" + opt[key]))
	var sum := {rounds = 0, under3 = 0, over5 = 0, win0 = 0, win1 = 0, draw = 0, open = 0, first = 0, firsts = 0, announced = 0, hits = 0, copies = 0, tamer = 0, lastwin = 0, set = 0, fastwin = 0, given = 0, givenwin = 0}
	var tally := {}
	var uses := {}
	var hist := {}
	for n in count:
		var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
		var made: Array = [[], []]              # what each side drew, for the tallies
		var lucky := n % 2 if not gives.is_empty() else -1      # the side that is given something
		for side in 2:
			for i in sizes[side]:
				var m: Dictionary
				if mirror and side == 1 and i < made[0].size():
					m = made[0][i].duplicate(true)
					if plans[0] != plans[1] or takes[0] != takes[1]:
						_spend(m, ranks[side], rng, plans[side], takes[side])
				else:
					var id: StringName = StringName(species[side]) if species[side] != "" else ids[rng.randi_range(0, ids.size() - 1)]
					m = _monster(id, ranks[side], rng, natures[side], plans[side], takes[side])
				if side == lucky:
					for g: String in gives:
						if g.begins_with("node:"):
							_take(m, g.get_slice(":", 1))
				made[side].append(m)
				if companies[side] != "":
					NxContent.species(m.species).company = &"pair"
				var u := NxBuild.monster(m)
				if companies[side] != "":
					var mixed: PackedStringArray = companies[side].split("+")
					_company(u, mixed[i % mixed.size()])
				for g: String in boths:
					_give(u, g)
				if side == lucky:
					for g: String in gives:
						_give(u, g)
				teams[side].append(u)
		var b := NxBattle.create(teams[0], teams[1], rng.randi())
		if tamers:
			for side in 2:
				b.tamers[side] = NxBuild.tamer(Growth.random_tamer(ranks[side], rng))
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
					print("  side %d: %s HP %d AP %d Movement %d Speed %d · %s · %s" % [side + 1, u.name, NxBattle.copy_hp(u), u.max_ap, u.movement, u.speed, ", ".join(u.skills.map(func(c: Dictionary) -> String: return c.name)), ", ".join(u.traits)])
			for st in b.units:
				if st.statue:
					print("  %s (side %d) at %s, stands %d" % [st.name, st.side + 1, st.pos, st.hp])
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
			for act in NxAi.plan(b):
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
					"damage": sum.hits += 1
					"fall":
						if b.units[e.unit].statue and first == 0:
							first = b.round_no
						elif b.units[e.unit].copy_of >= 0:
							sum.copies += 1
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
		if detail:
			for side in 2:
				var won := 1 if b.over and b.winner == side else 0
				for m: Dictionary in made[side]:
					var sp := NxContent.species(m.species)
					_count(tally, "species", String(m.species), won, b.round_no)
					_count(tally, "side%d" % (side + 1), String(m.species), won, b.round_no)
					_count(tally, "kin", String(sp.kin), won, b.round_no)
					_count(tally, "element", String(sp.element), won, b.round_no)
					_count(tally, "nature", String(m.nature), won, b.round_no)
					var statue_nodes := 0
					for id in m.nodes:
						_count(tally, "node", String(id), won, b.round_no)
						if String(id).begins_with("st_") or String(id) == "elem_statue":
							statue_nodes += 1
					_count(tally, "statue_nodes", str(statue_nodes), won, b.round_no)
					for id in m.carried:
						_count(tally, "carried", String(id), won, b.round_no)
					_count(tally, "carried_n", str(m.carried.size()), won, b.round_no)
	var c := float(count)
	# ROW | team | rank | board | tamers | battles | mean rounds | under 3 | over 5 | side one / side two / draw | not ended |
	# first Statue falls (mean round) | announced | losses of HP and hits | Copies felled | tamer skills | last setter won | fastest side won | the side given something won
	print("ROW | %s | %s | %d | %s | %d | %.1f | %d | %d | %d / %d / %d | %d | %.1f | %.1f | %.1f | %.1f | %.1f | %s | %s | %s |" % [a[0].replace(":", " against ") if ":" in a[0] else "%s against %s" % [a[0], a[0]], a[4] if a.size() > 4 else "2", NxBattle.SIZE, "yes" if tamers else "no", count, sum.rounds / c, sum.under3, sum.over5, sum.win0, sum.win1, sum.draw, sum.open, float(sum.first) / maxi(1, sum.firsts), sum.announced / c, sum.hits / c, sum.copies / c, sum.tamer / c, ("%d of %d" % [sum.lastwin, sum.set]) if sum.set > 0 else "—", ("%d of %d" % [sum.fastwin, sum.set]) if sum.set > 0 else "—", ("%d of %d" % [sum.givenwin, sum.given]) if sum.given > 0 else "—"])
	# SUM: the same as numbers, to be added up over several processes
	print("SUM %d %d %d %d %d %d %d %d %d %d %d %d %d %d" % [count, sum.rounds, sum.under3, sum.over5, sum.win0, sum.win1, sum.draw, sum.open, sum.givenwin, sum.given, sum.fastwin, sum.announced, sum.copies, sum.tamer])
	var line := "HIST"
	for r in range(1, 14):
		line += " %d" % int(hist.get(r, 0))
	print(line)
	if detail:
		for key: String in tally:
			print("TALLY %s %d %d %d %d %d" % ([key] + tally[key]))
		for key: String in uses:
			print("USE %s %d" % [key, uses[key]])
	quit()


func _count(tally: Dictionary, group: String, key: String, won: int, rounds: int) -> void:
	var k := "%s %s" % [group, key]
	if not tally.has(k):
		tally[k] = [0, 0, 0, 0, 0]
	tally[k][0] += 1
	tally[k][1] += won
	tally[k][2] += rounds
	tally[k][3] += int(rounds < 3)
	tally[k][4] += int(rounds > 5)


## A monster as `Growth.random_monster` draws it, with what the options fix: its talent, its stat branch,
## the nodes it takes first and how it spends the other SP.
func _monster(id: StringName, rank: int, rng: RandomNumberGenerator, nature: String, plan: String, take: String) -> Dictionary:
	var m := Growth.fresh(id, rng, rank)
	if opt.has("talent"):
		m.talent = int(opt["talent"])
		m.specials = Growth.random_specials(NxContent.species(id), rng, m.talent)
	if nature != "":
		m.nature = StringName(nature)
	_spend(m, rank, rng, plan, take)
	return m


## Spends the SP of a monster anew and lets it carry skills at random.
func _spend(m: Dictionary, rank: int, rng: RandomNumberGenerator, plan: String, take: String) -> void:
	var bans: Array = Array(String(opt.get("ban", "")).split("+", false))
	m.rank = rank
	m.nodes = {}
	m.carried = []
	for id in take.split("+", false):
		_take(m, id)
	Growth.spend(m, rng, func(open: Array) -> Array:      # [branch, node] each
		open = open.filter(func(x: Array) -> bool:
			return not bans.any(func(ban: String) -> bool: return x[1].id == ban or (ban.ends_with("*") and String(x[1].id).begins_with(ban.trim_suffix("*")))))
		var statue := open.filter(func(x: Array) -> bool: return _of_statue(x[1]))
		var stats := open.filter(func(x: Array) -> bool: return x[0] == "stats")
		match plan:
			"statue": return open if statue.is_empty() else statue
			"copies": return open.filter(func(x: Array) -> bool: return not _of_statue(x[1]))
			"stats": return open if stats.is_empty() else stats
			"nostats": return open.filter(func(x: Array) -> bool: return x[0] != "stats")
		return open)
	Growth.carry(m, rng)


func _of_statue(n: Dictionary) -> bool:
	return n.get("statue", false) or n.has("path")


## Takes a node of the monster's tree with every node it needs; a node that teaches a skill is carried too.
func _take(m: Dictionary, id: String) -> void:
	if m.nodes.has(id):
		return
	for n in Growth.all_nodes(m):
		if n.id != id:
			continue
		if String(n.needs) != "":
			_take(m, n.needs)
		m.nodes[id] = Growth.price(n)
		if n.effect == "learn" and not m.carried.has(StringName(n.target)):
			m.carried.append(StringName(n.target))
		return
	push_error("sim: %s has no node %s" % [m.species, id])


## Makes the Copies of a monster built as a Pair come as another kind (`company=`).
func _company(u: NxUnit, what: String) -> void:
	var c: Dictionary = NxContent.COMPANIES[StringName(what.get_slice("/", 0))].duplicate()
	for change in what.split("/").slice(1):
		c[change.get_slice(".", 0)] = int(change.get_slice(".", 1))
	var pair: Dictionary = NxContent.COMPANIES[&"pair"]
	u.copies_start += c.start - pair.start
	u.copies += c.most - pair.most
	u.copy_rounds = maxi(1, u.copy_rounds + c.rounds - pair.rounds)
	u.max_hp += c.hp
	u.hp = u.max_hp
	u.max_ap += c.ap
	u.copy_hp_cap = c.cap


## Gives the monster that fights something on top (`give=`).
func _give(u: NxUnit, g: String) -> void:
	var what := g.get_slice(":", 0)
	var value := g.get_slice(":", 1)
	match what:
		"hp": u.max_hp += int(value); u.hp = u.max_hp
		"ap": u.max_ap += int(value)
		"movement": u.movement += int(value); u.pace = u.movement
		"speed": u.speed += int(value)
		"copy_rounds": u.copy_rounds = maxi(1, u.copy_rounds + int(value))
		"copies", "copies_start", "statue_hits", "copy_hp_more": u.set(what, int(u.get(what)) + int(value))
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
