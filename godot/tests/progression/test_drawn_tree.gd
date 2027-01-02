extends GdUnitTestSuite
## The drawn tree of every species (docs/battle/monsters.md §6): what stands at its knots, what a monster can come to by it,
## and that it can fight. No measurement.


func _dice(seed := 127) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return rng


func _ids(start: Array) -> Array:
	return start.map(func(s: Dictionary) -> StringName: return NxBasics.id_of(s.base, {name = s.mark}))


func test_every_species_draws_a_sound_tree_with_every_talent() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var pools: Array = NxBasics.pools_of(sp).map(func(p: StringName) -> String: return String(p))
		for talent in [1, 2, 3]:
			var start := NxBasics.start(sp, _dice(talent))
			var tree := NxDrawnTree.draw(sp, _dice(talent), talent, start)
			assert_bool(tree == NxDrawnTree.draw(sp, _dice(talent), talent, start)).is_true()
			assert_array(tree.map(func(k: Dictionary) -> String: return k.kind)).is_equal(NxDrawnTree.ORDER)
			var firsts := _ids(start)
			var seen: Array = firsts.duplicate()
			var stages := []
			var keys := []
			for i in tree.size():
				var knot: Dictionary = tree[i]
				var all: Array = knot.entries + knot.extra
				var where := "%s, talent %d, knot %d" % [id, talent, i + 1]
				assert_int(knot.stage).is_equal(floori(i / 3.0))
				if knot.kind == "stat":
					assert_int(knot.entries.size()).override_failure_message(where).is_equal(3 if i == NxDrawnTree.ORDER.rfind("stat") and knot.entries.any(func(e: Dictionary) -> bool: return e.gain == "limit") else 2)
					assert_str(knot.entries[0].favours).is_not_equal(knot.entries[1].favours)
					assert_array(knot.extra).is_empty()
					continue
				for e: Dictionary in all:
					assert_bool(e.side in ["own", "kin", "elem", "all"]).override_failure_message("%s: %s" % [where, e.name]).is_true()      # nothing foreign
					assert_array(pools).override_failure_message("%s: %s" % [where, e.name]).contains([e.node.pool] if e.node.has("pool") else [pools[0]])
					assert_bool(e.kind != "mark" and e.id in seen).override_failure_message("%s: %s twice" % [where, e.name]).is_false()      # a card never twice; a mark may come again at a later knot
					seen.append(e.id)
					if e.get("mark", "") == "⌂":
						stages.append(knot.stage)
						keys.append(e.home)
				assert_int(all.filter(func(e: Dictionary) -> bool: return e.kind == "passive").size()).override_failure_message(where).is_less_equal(1)
				assert_int(all.size()).override_failure_message(where).is_less_equal(NxDrawnTree.MOST)
				match knot.kind:
					"skill":
						assert_bool(all.all(func(e: Dictionary) -> bool: return e.kind == "active" and e.side != "own")).override_failure_message(where).is_true()
						assert_int(knot.extra.filter(func(e: Dictionary) -> bool: return e.mark == "★").size()).override_failure_message(where).is_less_equal(talent - 1)
						if sp.element != &"" and knot.entries.size() == 2:      # one of its Kin and one of its Element
							assert_array(knot.entries.map(func(e: Dictionary) -> String: return e.side)).override_failure_message(where).contains_exactly_in_any_order(["kin", "elem"])
						assert_int(all.filter(func(e: Dictionary) -> bool: return e.side == "all" and not e.has("home")).size()).override_failure_message(where).is_less_equal(1)
					"up":
						assert_int(knot.entries.size()).override_failure_message(where).is_greater(0)
						for e: Dictionary in knot.entries.filter(func(x: Dictionary) -> bool: return x.kind == "mark"):      # these are open to all
							assert_array(firsts).override_failure_message("%s: %s" % [where, e.name]).contains([StringName(e.on)])
						var asked := {}
						for e: Dictionary in knot.extra:
							assert_str(e.mark).override_failure_message(where).is_equal("●")
							for k in i:
								if tree[k].kind == "skill" and (tree[k].entries + tree[k].extra).any(func(o: Dictionary) -> bool: return o.id == e.node.needs):
									asked[k] = true
						assert_int(asked.size()).override_failure_message(where).is_less_equal(1)      # of one earlier skill knot
						if not NxBasics.marks_of(id).is_empty() and i == NxDrawnTree.ORDER.find("up"):      # the first brings something of its own pool
							assert_bool(knot.entries.any(func(e: Dictionary) -> bool: return e.side == "own")).override_failure_message(where).is_true()
						for e: Dictionary in all.filter(func(x: Dictionary) -> bool: return x.kind == "mark"):
							if NxBasics.words(NxBasics.mark_of(e.node), StringName(e.node.base)).has("heavy"):
								assert_int(i).override_failure_message(where).is_greater_equal(NxDrawnTree.CORE)
					"mastery":
						assert_bool(all.all(func(e: Dictionary) -> bool: return e.kind == "mastery")).override_failure_message(where).is_true()
						assert_bool(all.any(func(e: Dictionary) -> bool: return e.side == "own")).override_failure_message(where).is_equal(not sp.mastery.is_empty())
						if not sp.mastery.is_empty():
							assert_str(knot.entries[0].name).is_equal(sp.mastery.name)
			for s: int in stages:                                      # one ⌂ a stage at most, two for each side
				assert_int(stages.count(s)).is_equal(1)
			assert_int(maxi(keys.count("kin"), keys.count("elem"))).is_less_equal(2)
			assert_bool(sp.element == &"" and not stages.is_empty()).is_false()


## So many entries as the talent says: 2, 3, 4 at a skill knot and at the mastery, fewer only where nothing is left; a ⌂ entry comes on top.
func test_a_talent_gives_one_entry_more() -> void:
	var rng := _dice()
	var short := 0
	var knots := 0
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for talent in [1, 2, 3]:
			for i in 4:
				var start := NxBasics.start(sp, rng)
				var tree := NxDrawnTree.draw(sp, rng, talent, start)
				for k in tree.size():
					var knot: Dictionary = tree[k]
					var all: Array = knot.entries + knot.extra
					var plain := all.filter(func(e: Dictionary) -> bool: return not e.has("home"))
					var where := "%s, talent %d, knot %d" % [id, talent, k + 1]
					assert_int(all.size() - plain.size()).override_failure_message(where).is_less_equal(1)
					match knot.kind:
						"mastery": assert_int(plain.size()).override_failure_message(where).is_equal(mini(1 + talent, NxBasics.masteries_of(id).size() + NxDrawnTree.new(sp, _dice(), start).masteries.size()))
						"skill":
							knots += 1
							assert_int(plain.size()).override_failure_message(where).is_between(1, 1 + talent)
							short += int(plain.size() < 1 + talent)
	assert_int(short).is_less(knots / 50)                          # the pools seldom run dry


## Nothing that does something only with a Surge for who has none.
func test_what_needs_a_surge_goes_to_who_has_one() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for talent in [1, 3]:
			var start := NxBasics.start(sp, _dice(talent))
			var surge := start.any(func(s: Dictionary) -> bool: return NxBasics.basic_of(s.base) == &"surge")
			for knot: Dictionary in NxDrawnTree.draw(sp, _dice(talent), talent, start):
				for e: Dictionary in knot.entries + knot.extra:
					if e.kind == "passive" and not surge:
						assert_bool(StringName(e.node.target) in NxDrawnTree.NEED_SURGE).override_failure_message("%s: %s" % [id, e.name]).is_false()
					if e.kind == "mastery":
						var m := NxBasics.mastery_of(e.node)
						var bases: Array = start.map(func(s: Dictionary) -> String: return String(NxBasics.basic_of(s.base)))
						assert_bool(m.has("effect") or m.on.keys().any(func(b: String) -> bool: return not b in ["strike", "surge"] or b in bases)).override_failure_message("%s: %s" % [id, e.name]).is_true()


## Masteries of which one holds the other are no choice: never two such at one knot.
func test_no_mastery_knot_offers_one_mastery_within_another() -> void:
	var within := func(a: Dictionary, b: Dictionary) -> bool:
		if a.has("effect") or b.has("effect") or a.on.is_empty():
			return false
		return a.on.keys().all(func(k: String) -> bool: return b.on.has(k) and a.on[k].keys().all(func(w: String) -> bool: return b.on[k].get(w) == a.on[k][w]))
	var rng := _dice()
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for talent in [1, 2, 3]:
			var start := NxBasics.start(sp, rng)
			var knot: Dictionary = NxDrawnTree.draw(sp, rng, talent, start)[-1]
			var ms: Array = (knot.entries + knot.extra).map(func(e: Dictionary) -> Dictionary: return NxBasics.mastery_of(e.node))
			for a: Dictionary in ms:
				for b: Dictionary in ms:
					assert_bool(a != b and within.call(a, b)).override_failure_message("%s: %s in %s" % [id, a.name, b.name]).is_false()


## Every mark a tree offers changes the card it is for, and no other; every card it teaches is one more.
func test_every_entry_offered_does_something() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var g := Growth.fresh(id, rng, 12, 2)
		for k in 2:
			g.choices.clear()
			while Growth.left(g) > 0:
				var options := Growth.tree_options(g, Growth.HEART_FITS)
				if options.is_empty():             # see test_every_knot_keeps_an_open_entry
					break
				var before := NxBuild.monster(g).skills
				for e: Dictionary in options:
					if not e.kind in ["mark", "active"]:
						continue
					var after := NxBuild.monster(g.merged({choices = g.choices + [e]}, true)).skills
					if e.kind == "active":
						assert_int(after.size()).override_failure_message("%s: %s" % [id, e.name]).is_equal(before.size() + 1)
						continue
					assert_int(after.size()).is_equal(before.size())
					for i in after.size():
						assert_bool(after[i] == before[i]).override_failure_message("%s: %s on %s, %s" % [id, e.name, e.on, after[i].name]).is_equal(after[i].id != e.on)
						if after[i].id == e.on:
							assert_str(CardLines.text(after[i])).override_failure_message("%s on %s" % [e.name, e.on]).is_not_equal(CardLines.text(before[i]))
				Growth.tree_take(g, options[rng.randi_range(0, options.size() - 1)], Growth.HEART_FITS)


## A bound mark opens for who has chosen its entry, and for nobody else.
func test_a_mark_of_a_skill_waits_for_it() -> void:
	var rng := _dice()
	var seen := 0
	for i in 20:
		var g := Growth.fresh(&"thornback", rng, 12)
		for at in g.tree.size():
			for up: Dictionary in g.tree[at].extra.filter(func(e: Dictionary) -> bool: return e.mark == "●"):
				var k: int = range(at).filter(func(j: int) -> bool: return g.tree[j].kind == "skill" and (g.tree[j].entries + g.tree[j].extra).any(func(o: Dictionary) -> bool: return o.id == up.node.needs))[0]
				for e: Dictionary in g.tree[k].entries:
					g.choices.clear()
					for j in at:
						Growth.tree_take(g, e if j == k else Growth.tree_options(g)[0])
					if g.choices.size() < at:
						continue
					seen += 1
					assert_str(Growth.tree_why(g, up)).is_equal("" if e.id == up.node.needs else "needs " + up.node.asks)
	assert_int(seen).is_greater(40)


## The most passives: a fourth is offered and cannot be taken.
func test_no_more_than_three_passives() -> void:
	var g := Growth.fresh(&"thornback", _dice(), 12)
	var passive := {id = "p", name = "P", kind = "passive", side = "kin", node = {effect = "trait", target = "hardy", value = 0}, on = &"", cats = []}
	for knot: Dictionary in g.tree:
		if knot.kind == "up":                  # something open that is no passive
			knot.entries[0] = {id = "u", name = "U", kind = "stat", favours = "hp", gives = {}, node = {}, on = &""}
		if knot.kind == "skill":
			knot.entries[0] = passive.duplicate(true)
			knot.entries[0].id = "p%d" % g.choices.size()
	for i in 9:
		Growth.tree_take(g, g.tree[i].entries[0])
	assert_int(g.choices.size()).is_equal(9)
	assert_str(Growth.tree_why(g, g.tree[9].entries[0])).is_equal("it has 3 passives")


## A card or mark that costs the own Copy can be taken only with the Power for it, and nobody who chooses by itself takes it without.
func test_what_costs_the_copy_needs_2_power() -> void:
	var seen := {}
	for id in NxContent.species_ids():
		for i in 4:
			var g := Growth.fresh(id, _dice(i), 12)
			for at in g.tree.size():
				var priced: Array = (g.tree[at].entries + g.tree[at].extra).filter(func(e: Dictionary) -> bool: return NxDrawnTree.costs_copy(e) and not e.has("home") and not e.node.has("needs"))
				if priced.is_empty():
					if not Growth.tree_options(g).is_empty():
						Growth.tree_take(g, Growth.tree_options(g)[0])
					continue
				var rich: bool = NxBuild.monster(g).power >= 2
				var why := Growth.tree_why(g, priced[0])
				if why == "" or why == "needs 2 Power":
					seen[rich] = true
					assert_str(why).override_failure_message("%s: %s" % [id, priced[0].name]).is_equal("" if rich else "needs 2 Power")
				break
	assert_int(seen.size()).is_greater(0)
	for id in NxContent.species_ids():
		for i in 4:
			var g := Growth.random_monster(id, 12, _dice(i))
			var u := NxBuild.monster(g)
			if g.choices.any(NxDrawnTree.costs_copy):
				assert_int(u.power).override_failure_message(id).is_greater_equal(2)


## Whatever is chosen: the most of a stat at most, three passives at most.
func test_no_choices_lead_beyond_the_limits() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		for wish: String in ["hp", "movement", "ap", "power", "passive", "active", "mark", ""]:
			var g := Growth.fresh(id, rng, 12, 3)
			while Growth.left(g) > 0:
				var options := Growth.tree_options(g, Growth.HEART_FITS)
				if options.is_empty():             # see test_every_knot_keeps_an_open_entry
					break
				var best := options.filter(func(e: Dictionary) -> bool: return wish in [e.get("favours", ""), e.kind])
				var from: Array = options if best.is_empty() else best
				Growth.tree_take(g, from[rng.randi_range(0, from.size() - 1)], Growth.HEART_FITS)
			var u := NxBuild.monster(g)
			var has := [u.max_hp, u.movement, u.max_ap, u.power]
			for i in 4:
				assert_int(has[i]).override_failure_message("%s: %s" % [id, NxStats.LABELS[i]]).is_between(NxStats.FLOOR[i], NxStats.MOST[i])
			assert_int(u.speed).is_between(1, 100)
			assert_int(u.skills.size()).override_failure_message(id).is_less_equal(8)      # two to begin with, four learned and what a mastery teaches
			for c in u.skills:
				assert_int(c.marked.size()).override_failure_message("%s: %s" % [id, c.name]).is_less_equal(NxBasics.MAX_MARKS)
			assert_int(g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "passive").size()).override_failure_message(id).is_less_equal(Growth.PASSIVES)


## At the body knots two entries for different stats, from any start: both open whatever was chosen before; what is open gives and takes
## all it says, at once and in the end. Power stands at one of the first two. The weights of the species still show.
func test_the_body_knots_differ_and_follow_the_weights() -> void:
	var rng := _dice()
	var kinds := {}
	var trees := 0
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var weights := NxStats.weights(sp)
		var sum := [0, 0, 0, 0]
		for i in 12:
			var pairs := NxDrawnTree.new(sp, rng, NxBasics.start(sp, rng))._bodies()
			assert_int(pairs.size()).override_failure_message(id).is_equal(3)
			trees += 1
			for k in 3:
				assert_str(pairs[k][0].favours).is_not_equal(pairs[k][1].favours)
				for e: Dictionary in pairs[k]:
					sum[NxStats.FIELDS.find(e.favours)] += 1
					kinds[e.gain] = kinds.get(e.gain, 0) + 1
					assert_bool(e.gain == "limit" and k < 2).is_false()
			assert_bool(pairs[2].all(func(e: Dictionary) -> bool: return e.gain == "limit")).is_false()
			assert_bool((pairs[0] + pairs[1]).any(func(e: Dictionary) -> bool: return int(e.gives.get("power", 0)) > 0)).override_failure_message(id).is_true()
			_walk(sp, pairs, 0, {})
		if NxContent.gives_of(sp).is_empty():       # a body may leave less room for what it favours
			assert_float(sum[weights.find(weights.max())] / 12.0).override_failure_message("%s %s %s" % [id, weights, sum]).is_greater_equal(1.0)
	assert_int(kinds.trade).is_greater(maxi(kinds.single, kinds.double))
	assert_float(kinds.limit / float(trees)).is_between(0.15, 0.35)


func _walk(sp: NxMonster, pairs: Array, k: int, had: Dictionary) -> void:
	if k == 3:
		return
	var at := NxDrawnTree.ORDER.find("stat") + 3 * k
	var plain: Array = pairs[k].filter(func(e: Dictionary) -> bool: return e.gain != "limit")
	var open: Array = pairs[k].filter(func(e: Dictionary) -> bool: return NxDrawnTree.body_why(sp, e, at, had) == "")
	assert_int(open.filter(func(e: Dictionary) -> bool: return e.gain != "limit").size()).override_failure_message(sp.id).is_equal(plain.size())
	var gives := NxContent.gives_of(sp)
	for e: Dictionary in open:
		var now := NxDrawnTree.with_body(had, e)
		for s in 4:
			var key: String = NxStats.FIELDS[s]
			var by := int(e.gives.get(key, 0))
			var end: int = NxStats.natural(4, sp)[s] + int(gives.get(key, 0)) + int(now.get(key, 0))
			if by < 0:
				assert_int(NxStats.natural(k + 1, sp)[s] + int(now[key])).override_failure_message("%s: %s" % [sp.id, e.name]).is_greater_equal(NxStats.FLOOR[s])
			if by > 0:
				assert_int(end).override_failure_message("%s: %s" % [sp.id, e.name]).is_less_equal(NxStats.MOST[s])
			if e.get("most", {}).has(key):
				assert_int(end).is_greater(e.most[key])
		_walk(sp, pairs, k + 1, now)


## A shut entry cannot be taken, says why, and is open again once the choice before is taken back.
func test_a_choice_of_the_body_can_shut_a_later_one() -> void:
	var g := Growth.fresh(&"emberfang", _dice(), 12)
	var entry := func(id: String) -> Dictionary: return NxStats.BODY.filter(func(e: Dictionary) -> bool: return e.id == id)[0].merged({kind = "stat", node = {}}, true)
	g.tree[1].entries = [entry.call("body_ap2"), entry.call("body_hp3")]
	g.tree[4].entries = [entry.call("body_ap1"), entry.call("body_hp5")]
	for k in 2:
		g.choices.clear()
		Growth.tree_take(g, Growth.tree_options(g)[0])
		Growth.tree_take(g, g.tree[1].entries[k])
		for i in [2, 3]:
			Growth.tree_take(g, Growth.tree_options(g)[0])
		assert_int(g.choices.size()).is_equal(4)
		assert_str(Growth.tree_why(g, g.tree[4].entries[k])).is_equal(["it would go past the most of 5 AP", "it would go past the most of 10 HP"][k])
		assert_array(Growth.tree_options(g)).is_equal([g.tree[4].entries[1 - k]] if k == 1 else [])      # with 0 Movement it has none to give
		Growth.tree_undo(g)                                        # open again once the choice before is taken back
		Growth.tree_undo(g)
		Growth.tree_undo(g)
		Growth.tree_take(g, g.tree[1].entries[1 - k])
		for i in [2, 3]:
			Growth.tree_take(g, Growth.tree_options(g)[0])
		assert_str(Growth.tree_why(g, g.tree[4].entries[k])).is_not_equal(["it would go past the most of 5 AP", "it would go past the most of 10 HP"][k])


## A chosen limit holds against growth, marks and passives, in the battle too.
func test_a_limit_holds() -> void:
	var sp := NxContent.species(&"emberfang")
	var entry := func(id: String) -> Dictionary: return NxStats.BODY.filter(func(e: Dictionary) -> bool: return e.id == id)[0].merged({kind = "stat", node = {}}, true)
	var u := NxBuild.unit(sp, 4, [entry.call("body_hp3"), entry.call("body_ap2_limit")])
	assert_array([u.max_hp, u.hp_most, u.max_ap]).is_equal([5, 5, 5])
	var x := NxBattle.create([u] as Array[NxUnit], [NxBuild.unit(sp, 4)] as Array[NxUnit], 3)
	while not x.placing.is_empty():
		x.place(NxAi.place(x))
	x.start()
	var copy := x.living(0)[0]
	x._more_hp(copy, 2, "test")
	assert_int(copy.max_hp).is_equal(5)


## Hardy, the passive of everybody, gives 1 HP more for the battle.
func test_hardy_gives_one_hp() -> void:
	var sp := NxContent.species(&"emberfang")
	var hardy := {kind = "passive", node = NxContent.trait_node(&"hardy")}
	assert_int(NxBuild.unit(sp, 1, [hardy]).max_hp).is_equal(NxBuild.unit(sp, 1).max_hp + 1)


## The price of a second Copy, by every mastery that gives one, and it says so.
func test_a_second_copy_costs_hp_and_ap() -> void:
	var seen := 0
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for pool in NxBasics.pools_of(sp):
			for m in NxBasics.masteries_of(pool):
				if not NxBasics.parts(m).any(func(p: Dictionary) -> bool: return p.effect == "copies"):
					continue
				seen += 1
				var bare := NxBuild.unit(sp, 4)
				var u := NxBuild.unit(sp, 4, [{kind = "mastery", node = NxBasics.mastery_node(pool, m)}])
				assert_array([u.copies, u.max_ap]).override_failure_message(id).is_equal([2, bare.max_ap + NxStats.COPY_AP])
				assert_int(mini(u.max_hp, u.hp_most)).override_failure_message(id).is_less_equal(NxStats.COPY_HP)
				assert_str(u.masteries[0].text).contains("at most 3 HP and 1 AP less")
	assert_int(seen).is_greater(2)


## Every species in a battle of three against three, begun, at Foundation and complete: the first six turns.
func test_every_species_can_fight() -> void:
	var rng := _dice()
	NxBattle.SIZE = 7
	for rank: int in [0, 3, 12]:
		var ids := NxContent.species_ids()
		while not ids.is_empty():
			var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
			for i in 6:
				var id: StringName = ids.pop_back() if not ids.is_empty() else &"emberfang"
				teams[i % 2].append(NxBuild.monster(Growth.random_monster(id, rank, rng)))
			var x := NxBattle.create(teams[0], teams[1], rng.randi())
			while not x.placing.is_empty():
				x.place(NxAi.place(x))
			x.start()
			var turns := 0
			while not x.over and turns < 6:
				turns += 1
				var serial := x.serial
				for a in NxAi.plan(x, 0):
					NxAi.act(x, a)
					if x.over or x.serial != serial:
						break
				if not x.over and x.serial == serial:
					x.end_turn()
				x.events.clear()
				assert_bool(x.over or x.serial > serial).is_true()
			assert_bool(x.over or turns == 6).is_true()
			for u in x.units:
				assert_bool(not u.alive or u.hp > 0 and u.hp <= u.max_hp and x.inside(u.pos)).override_failure_message(u.name).is_true()


## Whatever was chosen before, every knot has an entry open: with and without a home, by chance or always the same kind of entry.
func test_every_knot_keeps_an_open_entry() -> void:
	var rng := _dice(5)
	var stuck: Array[String] = []
	var walks := 0
	for id in NxContent.species_ids():
		for wish: String in ["mark", "active", "passive", "hp", ""]:
			for t in 6:
				var fits: Dictionary = Growth.HEART_FITS if t % 2 == 0 else {}
				var g := Growth.fresh(id, rng, 12, 1 + t % 3)
				walks += 1
				while Growth.left(g) > 0:
					var options := Growth.tree_options(g, fits)
					if options.is_empty():
						stuck.append("%s, talent %d, knot %d" % [id, g.talent, g.choices.size() + 1])
						break
					var best := options.filter(func(e: Dictionary) -> bool: return wish in [e.get("favours", ""), e.kind])
					var from: Array = options if best.is_empty() else best
					Growth.tree_take(g, from[rng.randi_range(0, from.size() - 1)], fits)
	assert_array(stuck).override_failure_message("%d of %d walks: %s" % [stuck.size(), walks, stuck]).is_empty()


## A leap of Stooping stays as long as it is: no tree offers Farsighted on a Stooping card, and no monster drawn for a battle has both.
func test_farsighted_never_comes_on_a_stooping_card() -> void:
	var rng := _dice()
	var stooping := 0
	for i in 40:
		var g := Growth.random_monster(&"dustvulture", Growth.MAX_RANK, rng)
		for knot: Dictionary in g.tree:
			for e: Dictionary in knot.entries + knot.extra:
				if e.kind == "mark" and e.node.name == "Farsighted":
					assert_bool(String(e.on).contains("Stooping")).override_failure_message("offered on %s" % e.on).is_false()
		for s: Dictionary in g.start + g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "active").map(func(e: Dictionary) -> Dictionary: return e.node):
			var names: Array = Growth.card_of(g, NxBasics.id_of(s.base, {name = s.mark})).marked.map(func(its: Dictionary) -> String: return its.name)
			stooping += int("Stooping" in names)
			assert_bool("Farsighted" in names and "Stooping" in names).override_failure_message(str(names)).is_false()
	assert_int(stooping).is_greater(0)
