extends GdUnitTestSuite
## The drawn tree of every species (docs/battle/monsters.md §6): what stands at its knots, what a monster can come to by it,
## and that it can fight. No measurement.


func _dice(seed := 127) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return rng


func _is_body(sp: NxMonster) -> bool:
	return NxContent.skill(sp.signature).kind == &"passive"


func test_every_species_draws_a_sound_tree_with_every_talent() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var void_one := sp.element == &""
		for talent in [1, 2, 3]:
			var tree := NxDrawnTree.draw(sp, _dice(talent), talent)
			assert_bool(tree == NxDrawnTree.draw(sp, _dice(talent), talent)).is_true()
			assert_array(tree.map(func(k: Dictionary) -> String: return k.kind)).override_failure_message(id).is_equal(["skill", "stat", "up" if _is_body(sp) else "passive",
					"skill", "stat", "up", "up", "stat", "passive", "up", "up", "mastery"])
			var skills: Array = NxContent.innate(sp) + [sp.signature]
			var traits: Array = [String(NxContent.skill(sp.signature).gives.get("trait", ""))]
			var seen := []
			var sides := []
			var homes := []
			var stars := {}
			var waiting := []
			for i in tree.size():
				var knot: Dictionary = tree[i]
				var where := "%s, talent %d, knot %d" % [id, talent, i + 1]
				assert_int(knot.stage).is_equal(floori(i / 3.0))
				assert_int(knot.entries.size()).override_failure_message(where).is_equal(1 if void_one and knot.kind == "skill" else 2)
				if knot.kind == "stat":
					assert_str(knot.entries[0].id).is_not_equal(knot.entries[1].id)
					assert_array(knot.extra).is_empty()
					continue
				if knot.kind == "skill":
					sides += knot.entries.map(func(e: Dictionary) -> String: return e.side)
				for e: Dictionary in knot.entries + knot.extra:
					assert_bool(e.id in seen).override_failure_message("%s: %s twice" % [where, e.name]).is_false()
					seen.append(e.id)
					assert_str(NxDrawnTree.knot_of(e.node)).override_failure_message("%s: %s" % [where, e.name]).is_equal(knot.kind)
					if e.kind == "active":
						assert_bool(StringName(e.node.target) in skills).override_failure_message("%s: %s known" % [where, e.name]).is_false()
						skills.append(StringName(e.node.target))
					var gives: Array = NxDrawnTree._traits(e.node)
					if e.node.effect == "gift":
						gives = [String(NxContent.gift(StringName(e.node.target)).get("trait", ""))].filter(func(t: String) -> bool: return t != "")
					for t: String in gives:
						assert_bool(t in traits).override_failure_message("%s: %s given" % [where, t]).is_false()
					if e.side != "foreign":                            # one of these at most is taken
						traits += gives
					if e.has("mark") and e.mark == "●":
						continue
					if e.node.effect == "heavy":                       # from Core on, when its AP are there by nature
						assert_array([e.id, e.side]).is_equal(["elem_up4", "elem"])
						var u := NxBuild.monster({species = id, rank = i, choices = [e]})
						assert_int(i).override_failure_message(where).is_greater_equal(NxDrawnTree.CORE)
						assert_int(u.skills.filter(func(c: Dictionary) -> bool: return c.id == e.on)[0].cost).override_failure_message(where).is_less_equal(u.max_ap)
					if e.node.has("pool"):
						assert_that(e.on).is_equal(NxContent.strike(sp) if e.side == "kin" else NxContent.attack(sp))
				for e: Dictionary in knot.extra:
					match e.mark:
						"⌂":
							homes.append([knot.stage, e.home])
							if e.node.has("needs"):                    # only where nothing else is left: of a Technique offered before
								assert_str(knot.kind).override_failure_message(where).is_equal("up")
								assert_bool(tree.slice(0, i).any(func(k: Dictionary) -> bool: return k.entries.any(func(o: Dictionary) -> bool: return o.id == e.node.needs))).is_true()
						"●": waiting.append([i, e.node.needs])
						_:
							assert_array([e.mark, e.side, e.kind, knot.kind]).is_equal(["★", "foreign", "active", "skill"])
							stars[i] = stars.get(i, 0) + 1
				var does: Array = (knot.entries + knot.extra).filter(func(e: Dictionary) -> bool: return not e.node.has("needs")).map(NxDrawnTree.does.bind(sp))
				for k in does.size():
					assert_int(does.find(does[k])).override_failure_message("%s: the same twice" % where).is_equal(k)
				if knot.kind == "up":                                  # the Strike against another skill
					assert_array(knot.entries.map(func(e: Dictionary) -> bool: return e.on == NxContent.strike(sp))).override_failure_message(where).is_equal([true, false])
			assert_array([sides.count("kin"), sides.count("elem")]).is_equal([2, 0 if void_one else 2])
			assert_that(stars).is_equal({} if talent == 1 else {0: talent - 1, 3: talent - 1})
			for at: int in NxDrawnTree.UPGRADED:                       # one upgrade for a Technique of each skill knot, if one has any
				var its: Array = waiting.filter(func(w: Array) -> bool: return w[0] == NxDrawnTree.UPGRADED[at])
				var can: Array = tree[at].entries.filter(func(e: Dictionary) -> bool: return not NxContent.technique_upgrade(StringName(e.node.target)).is_empty())
				assert_int(its.size()).override_failure_message(id).is_equal(mini(1, can.size()))
				assert_bool(its.all(func(w: Array) -> bool: return can.any(func(e: Dictionary) -> bool: return e.id == w[1]))).is_true()
			var stages := homes.map(func(h: Array) -> int: return h[0])
			if void_one:
				assert_array(stages).is_empty()
			elif _is_body(sp):                                         # one upgrade knot more: some go without at Foundation or Immortal
				assert_array(stages).override_failure_message(id).contains([0, 2])
			else:
				assert_array(stages).override_failure_message(id).is_equal([0, 1, 2, 3])
			if stages.size() == 4:
				assert_int(homes.map(func(h: Array) -> String: return h[1]).count("kin")).is_equal(2)


## Whatever is chosen: five active skills, three passives and the most of a stat at most.
func test_no_choices_lead_beyond_the_limits() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for wish: String in ["hp", "movement", "ap", "power", "passive", "active", ""]:
			var g := Growth.fresh(id, rng, 12, 3)
			while Growth.left(g) > 0:
				var options := Growth.tree_options(g, Growth.HEART_FITS)
				var best := options.filter(func(e: Dictionary) -> bool: return wish in [e.id, e.kind] or e.node.get("effect") == "gift" and NxContent.gift(StringName(e.node.target)).has(wish))
				var from: Array = options if best.is_empty() else best
				Growth.tree_take(g, from[rng.randi_range(0, from.size() - 1)], Growth.HEART_FITS)
			var u := NxBuild.monster(g)
			var has := [u.max_hp, u.movement, u.max_ap, u.power]
			for i in 4:
				assert_int(has[i]).override_failure_message("%s: %s" % [id, NxStats.LABELS[i]]).is_between(NxStats.LEAST[i], NxStats.MOST[i])
			assert_int(u.speed).is_between(1, 100)
			assert_int(u.skills.size()).override_failure_message(id).is_less_equal(5)
			assert_int(int(_is_body(sp)) + g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "passive").size()).override_failure_message(id).is_less_equal(3)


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
		assert_int(kinds.size()).override_failure_message(id).is_greater(4)
		if NxContent.skill(sp.signature).kind != &"passive":           # a body may leave less room for what it favours
			assert_float(sum[weights.find(weights.max())] / 60.0).override_failure_message("%s %s %s" % [id, weights, sum]).is_greater(1.5)


## Judged by the data, not by the name.
func test_two_names_for_one_effect_are_found() -> void:
	for x: Array in [[&"thornback", "strike_up1", "kin_up1"], [&"hollowmask", "strike_up1", "kin_up1"]]:
		var sp := NxContent.species(x[0])
		var up: Array = NxDrawnTree._pools(sp).up
		var its := x.slice(1).map(func(id: String) -> Dictionary: return up.filter(func(e: Dictionary) -> bool: return e.id == id)[0])
		assert_str(its[0].name).is_not_equal(its[1].name)
		assert_bool(NxDrawnTree.does(its[0], sp) == NxDrawnTree.does(its[1], sp)).is_true()
		for i in 200:
			for knot: Dictionary in NxDrawnTree.draw(sp, _dice(i), 1):
				assert_int((knot.entries + knot.extra).filter(func(e: Dictionary) -> bool: return e.id in x).size()).is_less(2)


## The upgrade of every Technique changes its card and nothing else.
func test_every_upgrade_of_a_technique_does_something() -> void:
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var sp := NxContent.species(NxContent.species_ids().filter(func(s: StringName) -> bool: return NxContent.species(s).trees.has(id))[0])
		for n in NxContent.tree_nodes(id).filter(func(x: Dictionary) -> bool: return x.has("needs")):
			var learn := NxDrawnTree._entry(NxContent.learn_node(StringName(n.target)), "kin")
			var plain := NxBuild.unit(sp, 4, [learn])
			var u := NxBuild.unit(sp, 4, [learn, NxDrawnTree._entry(n, "kin", StringName(n.target))])
			assert_bool(u.skills[-1] == plain.skills[-1]).override_failure_message(n.name).is_false()
			assert_bool(u.skills.slice(0, -1) == plain.skills.slice(0, -1)).override_failure_message(n.name).is_true()
			assert_str(BattleTerms.card_text(u.skills[-1])).override_failure_message(n.name).is_not_equal(BattleTerms.card_text(plain.skills[-1]))
			assert_str(NxContent.node_text(n)).contains(NxContent.skill(StringName(n.target)).display_name)


func test_upgrades_that_are_passives_stand_at_passive_knots() -> void:
	for id in [&"raincrane", &"rootcrag", &"bellwarden"]:
		var pool := NxDrawnTree._pools(NxContent.species(id))
		var own_passive := func(e: Dictionary) -> bool: return e.id.begins_with("own_up") and e.node.effect == "trait"
		assert_bool(pool.passive.any(own_passive)).is_true()
		assert_bool(pool.up.any(own_passive)).is_false()
	assert_str(NxDrawnTree._pools(NxContent.species(&"raincrane")).mastery[0].kind).is_equal("passive")
	assert_bool(NxDrawnTree._pools(NxContent.species(&"reedtoad")).passive.any(func(e: Dictionary) -> bool: return e.node.target == "eager")).is_false()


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
