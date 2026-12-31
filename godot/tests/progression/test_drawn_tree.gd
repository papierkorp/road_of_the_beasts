extends GdUnitTestSuite
## The drawn tree of every species (docs/battle/monsters.md §6): what stands at its knots, what a monster can come to by it,
## and that it can fight. No measurement.

## A passive signature with one upgrade less than the others: no entry is left for a home at Qi Gathering.
const THREE_HOMES: Array[StringName] = [&"abysskraken", &"deepangler", &"flashswift", &"galethistle", &"grovefox", &"silkbrood", &"sparkadder",
		&"stormwisp", &"thunderdrum"]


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
					"skill", "stat", "strong", "up", "stat", "passive", "up", "stat", "mastery"])
			var skills: Array = NxContent.innate(sp) + [sp.signature]
			var traits: Array = [String(NxContent.skill(sp.signature).gives.get("trait", ""))]
			var seen := []
			var sides := []
			var homes := []
			var stars := 0
			for i in tree.size():
				var knot: Dictionary = tree[i]
				var where := "%s, talent %d, knot %d" % [id, talent, i + 1]
				assert_int(knot.stage).is_equal(floori(i / 3.0))
				assert_int(knot.entries.size()).override_failure_message(where).is_equal(1 if void_one and knot.kind in ["skill", "strong"] else 2)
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
					if e.node.has("pool"):
						assert_that(e.on).is_equal(NxContent.strike(sp) if e.side == "kin" else NxContent.attack(sp))
				for e: Dictionary in knot.extra:
					if e.mark == "⌂":
						homes.append([knot.stage, e.home])
					else:
						assert_array([e.mark, e.side]).is_equal(["★", "foreign"])
						assert_bool(knot.kind in ["skill", "passive"]).is_true()
						stars += 1
			assert_array([sides.count("kin"), sides.count("elem")]).is_equal([2, 0 if void_one else 2])
			assert_int(stars).is_equal(talent)
			var stages: Array = [] if void_one else [1, 2, 3] if id in THREE_HOMES else [0, 1, 2, 3]
			assert_array(homes.map(func(h: Array) -> int: return h[0])).override_failure_message(id).is_equal(stages)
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
