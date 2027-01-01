extends GdUnitTestSuite
## The drawn tree of every species (docs/battle/monsters.md §6): what stands at its knots, what a monster can come to by it,
## and that it can fight. No measurement.


func _dice(seed := 127) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return rng


func test_every_species_draws_a_sound_tree_with_every_talent() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for talent in [1, 2, 3]:
			var start := NxBasics.start(sp, _dice(talent))
			var tree := NxDrawnTree.draw(sp, _dice(talent), talent, start)
			assert_bool(tree == NxDrawnTree.draw(sp, _dice(talent), talent, start)).is_true()
			assert_array(tree.map(func(k: Dictionary) -> String: return k.kind)).is_equal(NxDrawnTree.ORDER)
			var seen: Array = start.map(func(s: Dictionary) -> String: return String(NxBasics.id_of(s.basic, s.pool)))
			var stages := []
			var keys := []
			for i in tree.size():
				var knot: Dictionary = tree[i]
				var all: Array = knot.entries + knot.extra
				var where := "%s, talent %d, knot %d" % [id, talent, i + 1]
				assert_int(knot.stage).is_equal(floori(i / 3.0))
				if knot.kind == "stat":
					assert_int(knot.entries.size()).is_equal(2)
					assert_str(knot.entries[0].id).is_not_equal(knot.entries[1].id)
					assert_array(knot.extra).is_empty()
					continue
				for e: Dictionary in all:
					assert_bool(e.side in ["own", "kin", "elem"]).override_failure_message("%s: %s" % [where, e.name]).is_true()      # nothing foreign
					assert_bool(e.node.has("pool") and not StringName(e.node.pool) in sp.trees).override_failure_message("%s: %s" % [where, e.name]).is_false()
					assert_bool(e.id in seen).override_failure_message("%s: %s twice" % [where, e.name]).is_false()
					seen.append(e.id)
					if e.get("mark", "") == "⌂":
						stages.append(knot.stage)
						keys.append(e.home)
				var passives: Array = all.filter(func(e: Dictionary) -> bool: return e.kind == "passive" and not e.node.get("mastery", false))
				assert_int(passives.size()).override_failure_message(where).is_less_equal(1)
				match knot.kind:
					"skill":
						assert_int(knot.entries.size()).override_failure_message(where).is_between(1 if sp.element == &"" else 2, 2)
						assert_int(knot.extra.filter(func(e: Dictionary) -> bool: return e.mark == "★").size()).override_failure_message(where).is_less_equal(talent - 1)
						var basics: Array = all.filter(func(e: Dictionary) -> bool: return e.node.effect == "card").map(func(e: Dictionary) -> String: return e.node.basic)
						for b: String in basics:
							assert_int(basics.count(b)).override_failure_message("%s: %s" % [where, b]).is_equal(1)
					"up":
						assert_int(knot.entries.size()).override_failure_message(where).is_greater(0)
						var firsts: Array = [sp.signature] + start.map(func(s: Dictionary) -> StringName: return NxBasics.id_of(s.basic, s.pool))
						for e: Dictionary in knot.entries:                 # these are open to all
							assert_array(firsts).override_failure_message("%s: %s" % [where, e.name]).contains([StringName(e.on)])
						if knot.entries.size() == 2 and firsts.size() == 3 and i == 2:
							assert_bool(knot.entries[0].on == knot.entries[1].on).override_failure_message(where).is_false()
						var asked := {}
						for e: Dictionary in knot.extra.filter(func(x: Dictionary) -> bool: return x.mark == "●"):
							for k in i:
								if tree[k].kind == "skill" and (tree[k].entries + tree[k].extra).any(func(o: Dictionary) -> bool: return o.id == e.node.needs):
									asked[k] = true
						assert_int(asked.size()).override_failure_message(where).is_less_equal(1)      # of one earlier skill knot
						for e: Dictionary in all:
							if e.node.has("pool") and NxBasics.named(NxBasics.upgrades_of(StringName(e.node.pool)), e.node.name).on[e.node.basic].has("heavy"):
								assert_int(i).override_failure_message(where).is_greater_equal(NxDrawnTree.CORE)
					"mastery":
						assert_str(knot.entries[0].id).is_equal("own_mastery")
						assert_int(knot.entries.size()).is_equal(2)
			for s: int in stages:                                      # one ⌂ a stage at most, two for each side
				assert_int(stages.count(s)).is_equal(1)
			assert_int(maxi(keys.count("kin"), keys.count("elem"))).is_less_equal(2)
			assert_bool(sp.element == &"" and not stages.is_empty()).is_false()


## Nothing that does something only with a Surge for who has none.
func test_what_needs_a_surge_goes_to_who_has_one() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for basic: StringName in [&"strike", &"surge"]:
			var start: Array[Dictionary] = [{basic = basic, pool = sp.kin}, {basic = &"move", pool = sp.trees[-1]}]
			var out: Array = NxDrawnTree._skills(sp, start).filter(func(e: Dictionary) -> bool: return StringName(e.node.target) in NxDrawnTree.NEED_SURGE)
			if not NxDrawnTree._has_surge(sp, start):
				assert_array(out).is_empty()
				for m: Dictionary in NxDrawnTree._masteries(sp, start):
					assert_bool(m.name in ["Mountain", "Long Night", "Flood", "Furnace", "Charged Storm"]).override_failure_message(m.name).is_false()


## Every upgrade a tree offers changes the card it is for, and no other.
func test_every_upgrade_offered_does_something() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var g := Growth.fresh(id, rng, 12, 2)
		for k in 3:
			g.choices.clear()
			while Growth.left(g) > 0:
				var options := Growth.tree_options(g, Growth.HEART_FITS)
				var before := NxBuild.monster(g).skills
				for e: Dictionary in options:
					if e.kind != "change" or e.on == &"" or e.node.get("mastery", false) or not e.node.has("pool") and (e.node.effect == "trait" or NxContent.BODY_STATS.has(e.node.effect) or e.node.effect in NxContent.STATUE_EFFECTS):
						continue
					var after := NxBuild.monster(g.merged({choices = g.choices + [e]}, true)).skills
					assert_int(after.size()).is_equal(before.size())
					for i in after.size():
						var a := after[i].duplicate()
						var b := before[i].duplicate()
						for key in ["ups", "sources", "bears", "got"]:
							a.erase(key)
							b.erase(key)
						assert_bool(a == b).override_failure_message("%s: %s on %s, %s" % [id, e.name, e.on, after[i].name]).is_equal(after[i].id != e.on)
						if after[i].id == e.on:
							assert_str(CardLines.text(after[i])).override_failure_message("%s on %s" % [e.name, e.on]).is_not_equal(CardLines.text(before[i]))
				Growth.tree_take(g, options[rng.randi_range(0, options.size() - 1)], Growth.HEART_FITS)


## A bound upgrade opens for who has chosen its entry, and for nobody else.
func test_an_upgrade_of_a_skill_waits_for_it() -> void:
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
						Growth.tree_take(g, e if j == k else Growth.tree_options(g)[-1 if g.tree[j].kind == "skill" else 0])
					seen += 1
					assert_str(Growth.tree_why(g, up)).is_equal("" if e.id == up.node.needs else "needs " + up.node.asks)
	assert_int(seen).is_greater(40)


## The most passives: a fourth is offered and cannot be taken.
func test_no_more_than_three_passives() -> void:
	var g := Growth.fresh(&"thornback", _dice(), 12)
	var passive := {id = "p", name = "P", kind = "passive", side = "kin", node = {effect = "trait", target = "flowstep", value = 0}, on = &"", cats = []}
	for knot: Dictionary in g.tree:
		if knot.kind == "skill":
			knot.entries[0] = passive.duplicate(true)
			knot.entries[0].id = "p%d" % g.choices.size()
	for i in 9:
		Growth.tree_take(g, g.tree[i].entries[0])
	assert_int(g.choices.size()).is_equal(9)
	assert_str(Growth.tree_why(g, g.tree[9].entries[0])).is_equal("it has 3 passives")


## Whatever is chosen: eight cards, three passives and the most of a stat at most.
func test_no_choices_lead_beyond_the_limits() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for wish: String in ["hp", "movement", "ap", "power", "passive", "active", ""]:
			var g := Growth.fresh(id, rng, 12, 3)
			while Growth.left(g) > 0:
				var options := Growth.tree_options(g, Growth.HEART_FITS)
				var best := options.filter(func(e: Dictionary) -> bool: return wish in [e.id, e.kind])
				var from: Array = options if best.is_empty() else best
				Growth.tree_take(g, from[rng.randi_range(0, from.size() - 1)], Growth.HEART_FITS)
			var u := NxBuild.monster(g)
			var has := [u.max_hp, u.movement, u.max_ap, u.power]
			for i in 4:
				assert_int(has[i]).override_failure_message("%s: %s" % [id, NxStats.LABELS[i]]).is_between(NxStats.LEAST[i], NxStats.MOST[i])
			assert_int(u.speed).is_between(1, 100)
			assert_int(u.skills.size()).override_failure_message(id).is_less_equal(8)      # two to begin with, its own, four learned and what a mastery teaches
			assert_int(g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "passive" and not e.node.get("mastery", false)).size()).override_failure_message(id).is_less_equal(Growth.PASSIVES)


## Two different stats a knot, six of the nine steps there are, by the weights of the species and never past the most.
func test_the_body_knots_differ_and_follow_the_weights() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var weights := NxStats.weights(sp)
		var gives := NxContent.skill(sp.signature).gives
		var sum := [0, 0, 0, 0]
		var kinds := {}
		for i in 60:
			var offers := [0, 0, 0, 0]
			for pair: Array in NxDrawnTree._stats(sp, rng):
				assert_str(pair[0].id).is_not_equal(pair[1].id)
				for e: Dictionary in pair:
					offers[NxStats.FIELDS.find(e.id)] += 1
			for k in 4:
				sum[k] += offers[k]
				assert_int(NxStats.natural(4)[k] + int(gives.get(NxStats.FIELDS[k], 0)) + offers[k] * NxStats.STEP[k]).override_failure_message(id).is_less_equal(NxStats.MOST[k])
			assert_int(offers.reduce(func(a: int, b: int) -> int: return a + b)).is_equal(6)
			kinds[offers] = true
		assert_int(kinds.size()).override_failure_message(id).is_greater(2)
		if NxContent.skill(sp.signature).kind != &"passive":           # a body may leave less room for what it favours
			assert_float(sum[weights.find(weights.max())] / 60.0).override_failure_message("%s %s %s %s" % [id, weights, sum, gives]).is_greater(1.0)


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
