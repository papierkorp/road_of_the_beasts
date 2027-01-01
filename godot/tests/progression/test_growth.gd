extends GdUnitTestSuite
## How a monster and the tamer grow (docs/battle/monsters.md §6, docs/battle/tamer.md §2): ranks and choices, the home, two
## builds, the ways written down, the rises of the tamer, and the fighter that comes of it. How a tree is drawn: `test_drawn_tree.gd`.


func _dice(seed := 127) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return rng


func _stats(u: NxUnit) -> Array:
	return [u.max_hp, u.movement, u.max_ap, u.power]


func test_a_rank_is_a_choice_and_the_tamer_goes_along() -> void:
	var last := -1
	for rank in 13:
		var g := Growth.fresh(&"emberfang", _dice(), rank)
		assert_array([Growth.total(g), Growth.left(g), Growth.stage_of(g)]).is_equal([rank, rank, mini(4, 1 + rank / 3)])
		var t := Growth.fresh_tamer(Growth.tamer_rank(rank))
		assert_int(Growth.stage_of(t)).is_equal(Growth.stage_of(g))
		assert_int(Growth.total(t)).is_equal(t.rank + 1)
		assert_int(t.rank).is_greater(last)
		last = t.rank
	assert_array([0, 3, 6, 9, 12].map(Growth.tamer_rank)).is_equal([0, 3, 7, 11, 15])      # the breakthroughs, and both complete
	assert_int(Growth.fresh(&"emberfang", _dice(), 15).rank).is_equal(12)
	assert_array([0, 3, 12].map(func(r: int) -> String: return Growth.rank_of({rank = r}))).is_equal(["Qi Gathering · 0", "Foundation · 3", "Immortal Completion"])
	assert_str(Growth.rank_of(Growth.fresh_tamer(3))).is_equal("Foundation Breakthrough")
	assert_str(Growth.rank_of(Growth.fresh_tamer(15))).is_equal("Immortal Peak")


func test_every_species_begins_alike_and_gets_body_stats_at_foundation() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var u := NxBuild.monster(Growth.fresh(id, _dice()))
		assert_array(_stats(u) + [u.speed, u.copies]).override_failure_message(id).is_equal([2, 1, 2, 1, sp.speed, 1])
		u = NxBuild.monster(Growth.fresh(id, _dice(), 3))
		var body: Dictionary = NxContent.skill(sp.signature).gives
		assert_array(_stats(u) + [u.speed]).override_failure_message(id).is_equal([
			mini(10, 3 + int(body.get("hp", 0))), mini(3, 1 + int(body.get("movement", 0))), mini(5, 2 + int(body.get("ap", 0))),
			mini(4, 1 + int(body.get("power", 0))), mini(100, sp.speed + int(body.get("speed", 0)))])
	assert_array(range(1, 5).map(NxStats.natural)).is_equal([[2, 1, 2, 1], [3, 1, 2, 1], [4, 1, 3, 1], [5, 1, 3, 1]])
	assert_array(NxStats.weights(NxContent.species(&"cragboar"))).is_equal([50, 20, 10, 20])
	assert_array(NxStats.weights(NxContent.species(&"dustvulture"))).is_equal([15, 50, 20, 15])


func test_every_monster_knows_its_attacks_from_the_start_and_every_choice_reaches_the_fighter() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var g := Growth.fresh(id, rng)
		var start: Array = [] if NxContent.skill(sp.signature).kind == &"passive" else [sp.signature]      # what it is by itself is no card
		if NxContent.attack(sp) in start:                              # it is its Surge
			start.clear()
		start += [NxContent.strike(sp), &"stasis"] if sp.element == &"" else [NxContent.attack(sp), NxContent.strike(sp)]
		assert_array(NxBuild.monster(g).skills.map(func(c: Dictionary) -> StringName: return c.id)).override_failure_message(id).is_equal(start)
		assert_array(Growth.tree_options(g)).is_empty()
		g.rank = 12
		Growth.tree_take(g, g.tree[2].entries[0])                      # knot by knot
		assert_array(g.choices).is_empty()
		Growth.choose_random(g, rng)
		assert_array([g.choices.size(), Growth.left(g)]).is_equal([12, 0])
		var u := NxBuild.monster(g)
		assert_str(u.rank).is_equal("Immortal Completion · Random choices")
		var learned: Array = g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "active").map(func(e: Dictionary) -> StringName: return StringName(e.node.target))
		assert_array(u.skills.map(func(c: Dictionary) -> StringName: return c.id)).override_failure_message(id).is_equal(start + learned)
		for e: Dictionary in g.choices:
			if e.kind == "passive" and e.node.effect == "trait":
				assert_bool(u.traits.has(StringName(e.node.target))).override_failure_message("%s: %s" % [id, e.name]).is_true()


func test_an_upgrade_may_bring_speed() -> void:
	var sp := NxContent.species(&"emberfang")
	var e: Dictionary = NxDrawnTree._pools(sp).up.filter(func(x: Dictionary) -> bool: return x.id == "strike_up2")[0]
	var u := NxBuild.monster({species = sp.id, rank = 9, choices = [e]})
	assert_int(u.speed).is_equal(sp.speed - 2)
	var card: Dictionary = u.skills.filter(func(c: Dictionary) -> bool: return c.has("strike"))[0]
	assert_int(card.damage).is_equal(2)
	assert_str(BattleTerms.card_text(card)).contains("-2 Speed")
	assert_str(NxContent.node_text(e.node)).contains("-2 Speed")


func test_the_home_opens_its_entries_and_without_it_all_choices_go() -> void:
	var g := Growth.fresh(&"emberfang", _dice(), 12)
	var homes := 0
	for knot: Dictionary in g.tree:
		var chosen: Dictionary = knot.entries[0]
		for e: Dictionary in knot.extra:
			if e.has("home"):
				assert_str(Growth.tree_why(g, e, {home = false})).is_equal("needs a positive home")
				assert_bool(Growth.tree_locked(e, {})).is_true()
				assert_str(Growth.tree_why(g, e, {home = true})).is_empty()
				assert_bool(Growth.tree_locked(e, Growth.HEART_FITS)).is_false()
				chosen = e
				homes += 1
		Growth.tree_take(g, chosen, Growth.HEART_FITS)
	assert_array([homes, g.choices.size(), Growth.left(g)]).is_equal([4, 12, 0])
	assert_int(NxBuild.monster(g).skills.size()).is_equal(4)
	Growth.change_build(g)                                         # either build counts, and both are lost
	Growth.tree_take(g, g.tree[0].entries[0])
	assert_array([Growth.at_risk(g, {home = true}), Growth.at_risk(g, {home = false})]).is_equal([0, 13])
	g.spared = true                                                # learned before the rule
	Growth.at_home(g, {home = false})
	assert_int(g.other.choices.size()).is_equal(12)
	Growth.at_home(g, {home = true})
	Growth.at_home(g, {home = false})
	assert_array([g.choices, g.has("other"), g.has("spared"), Growth.left(g)]).is_equal([[], false, false, 12])
	Growth.follow(g, 0)                                            # no ⌂ entry: nothing to lose
	assert_int(Growth.at_risk(g, {home = false})).is_equal(0)


func test_two_builds_choose_in_one_tree_and_need_a_home_that_fits() -> void:
	assert_str(Growth.why_one_build(Growth.HEART_FITS)).is_empty()
	assert_str(Growth.why_one_build({})).is_empty()                # the setup has no home to ask
	assert_str(Growth.why_one_build({home = false})).is_equal("needs a positive home")
	var g := Growth.fresh(&"emberfang", _dice(), 3)
	Growth.follow(g, 0)
	var tree: Array = g.tree.duplicate(true)
	var first: Array = g.choices.duplicate(true)
	Growth.change_build(g)
	assert_array([g.build, g.choices.size(), Growth.left(g), g.has("preset")]).is_equal([1, 0, 3, false])
	g.rank = 12
	Growth.follow(g, 1)
	Growth.change_build(g)
	assert_array(g.choices).is_equal(first)
	assert_array([g.build, g.preset, g.other.preset]).is_equal([0, "Hunter", "Wildfire"])
	assert_array(g.tree).is_equal(tree)
	g.rank = 1                                                     # a lower rank takes back the last choices of both
	Growth.trim(g)
	assert_array([g.choices.size(), g.other.choices.size()]).is_equal([1, 1])
	assert_bool(g.has("preset") or g.other.has("preset")).is_false()
	Growth.tree_undo(g)
	assert_array(g.choices).is_empty()


func test_drawn_tree_and_two_builds_survive_the_inner_world_save_format() -> void:
	var g := Growth.fresh(&"raincrane", RandomNumberGenerator.new(), 12)
	Growth.follow(g, 0)
	var first := NxBuild.monster(g)
	Growth.change_build(g)
	Growth.follow(g, 1)
	var second := NxBuild.monster(g)
	var file := ConfigFile.new()
	var path := "user://test_tree_%d.cfg" % Time.get_ticks_usec()
	file.set_value("land", "monsters", [[g]])
	assert_int(file.save(path)).is_equal(OK)
	var saved := ConfigFile.new()
	assert_int(saved.load(path)).is_equal(OK)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var loaded: Dictionary = saved.get_value("land", "monsters")[0][0]
	Growth.trim(loaded)
	assert_int(typeof(loaded.species)).is_equal(TYPE_STRING_NAME)
	assert_array(loaded.tree).is_equal(g.tree)
	assert_array(loaded.choices).is_equal(g.choices)
	assert_array(NxBuild.monster(loaded).skills).is_equal(second.skills)
	Growth.change_build(loaded)
	assert_array(loaded.choices).is_equal(g.other.choices)
	assert_array(NxBuild.monster(loaded).skills).is_equal(first.skills)
	Growth.tree_undo(loaded)
	Growth.tree_take(loaded, loaded.tree[11].entries[0])
	assert_int(loaded.choices.size()).is_equal(12)


func test_the_body_and_one_foreign_entry_reach_the_fighter() -> void:
	var g := Growth.fresh(&"emberfang", _dice(7), 12, 3)
	var stat := NxStats.natural(4)
	var stars := 0
	for knot: Dictionary in g.tree:
		var choice: Dictionary = knot.entries[0]
		for e: Dictionary in knot.extra:
			if e.side == "foreign":
				if choice == knot.entries[0] and not g.choices.any(func(o: Dictionary) -> bool: return o.side == "foreign"):
					choice = e
				elif choice == knot.entries[0]:
					assert_str(Growth.tree_why(g, e)).is_equal("it has its foreign entry")
				stars += 1
		if choice.kind == "stat":
			stat[NxStats.FIELDS.find(choice.id)] += choice.amount
		if choice.node.get("effect") == "gift":
			var gift := NxContent.gift(StringName(choice.node.target))
			for i in NxStats.FIELDS.size():
				stat[i] += int(gift.get(NxStats.FIELDS[i], 0))
		Growth.tree_take(g, choice)
	assert_int(stars).is_equal(4)
	for i in 4:
		stat[i] = mini(stat[i], NxStats.MOST[i])
	assert_array(_stats(NxBuild.monster(g))).is_equal(stat)
	assert_int(g.choices.size()).is_equal(12)


func test_an_upgrade_of_a_technique_waits_for_it() -> void:
	var rng := _dice()
	var seen := 0
	for i in 20:
		var g := Growth.fresh(&"thornback", rng, 12)
		for at: int in NxDrawnTree.UPGRADED:
			for up: Dictionary in g.tree[NxDrawnTree.UPGRADED[at]].extra.filter(func(e: Dictionary) -> bool: return e.mark == "●"):
				seen += 1
				for e: Dictionary in g.tree[at].entries:
					g.choices.clear()
					for k in NxDrawnTree.UPGRADED[at]:
						Growth.tree_take(g, e if k == at else g.tree[k].entries[0])
					var its: bool = e.id == up.node.needs
					assert_str(Growth.tree_why(g, up)).is_equal("" if its else "needs " + Growth.tree_needs(g, up))
					assert_int(Growth.tree_options(g).size()).is_equal(3 if its else 2)
					if its:
						var before := NxBuild.monster(g).skills.filter(func(c: Dictionary) -> bool: return c.id == up.on)
						Growth.tree_take(g, up)
						assert_bool(NxBuild.monster(g).skills.filter(func(c: Dictionary) -> bool: return c.id == up.on) == before).is_false()
	assert_int(seen).is_greater(20)


## A tree of before: two entries that do the same, a foreign Nature at a passive knot, no upgrade of a Technique.
func test_an_old_tree_is_kept_as_it_was_drawn() -> void:
	var g := Growth.fresh(&"thornback", _dice(), 12)
	var ups: Array = NxDrawnTree._pools(NxContent.species(&"thornback")).up
	g.tree[9].entries = ups.filter(func(e: Dictionary) -> bool: return e.id in ["strike_up1", "kin_up1"])
	for at: int in NxDrawnTree.UPGRADED.values():
		g.tree[at].extra.clear()
	var nature: Dictionary = NxContent.special_pool(NxContent.species(&"thornback")).filter(func(n: Dictionary) -> bool: return n.effect == "gift")[0]
	g.tree[2].extra = [NxDrawnTree._entry(nature, "foreign").merged({mark = "★"})]
	var tree: Array = g.tree.duplicate(true)
	Growth.trim(g)
	for knot: Dictionary in g.tree:
		Growth.tree_take(g, knot.extra[0] if knot == g.tree[2] else knot.entries[0])
	assert_int(g.choices.size()).is_equal(12)
	assert_array(g.tree).is_equal(tree)
	assert_int(NxBuild.monster(g).skills.size()).is_greater(3)


## A tree of before: four body knots, a damage knot with the second damage upgrade of the Surge, two upgrade knots.
func test_an_old_path_loads_grows_to_the_end_and_fights_as_before() -> void:
	var g := Growth.fresh(&"thornback", _dice(), 5)
	var ups: Array = NxDrawnTree._pools(NxContent.species(&"thornback")).up
	var strong: Dictionary = ups.filter(func(e: Dictionary) -> bool: return e.id == "elem_up4")[0].duplicate(true)
	strong.name = "Strong Wood (◆)"
	strong.node = {id = "elem_up4", name = "Strong Wood", effect = "damage", value = 1, tier = 2, target = "", pool = "elem"}
	g.tree[5] = {stage = 1, kind = "strong", entries = [ups.filter(func(e: Dictionary) -> bool: return e.id == "strike_up3")[0], strong], extra = []}
	g.tree[10] = {stage = 3, kind = "stat", entries = g.tree[1].entries.duplicate(true), extra = []}
	g = str_to_var(var_to_str(g))
	var tree: Array = g.tree.duplicate(true)
	for i in 5:
		Growth.tree_take(g, g.tree[i].entries[0])
	g.rank = 12
	Growth.trim(g)
	Growth.tree_take(g, g.tree[5].entries[1])
	var card: Dictionary = NxBuild.monster(g).skills.filter(func(c: Dictionary) -> bool: return c.has("elem"))[0]
	assert_array([card.cost, card.damage, card.hits]).is_equal([2, 3, 1])
	assert_str(NxContent.node_text(g.choices[5].node)).is_equal("its Surge: +1 damage to a Copy")
	for way in 2:
		Growth.follow(g, way)
		assert_str(g.choices[5].id).is_equal(["strike_up3", "elem_up4"][way])
		assert_int(g.choices.size()).is_equal(12)
	assert_array(g.tree).is_equal(tree)


# ---------------------------------------------------------------- the ways written down

func test_a_way_takes_what_it_wants_most_of_what_was_offered() -> void:
	var rng := _dice()
	assert_int(NxContent.tried_ids().size()).is_greater_equal(17)
	for id in NxContent.tried_ids():
		var sp := NxContent.species(id)
		assert_int(sp.ways.size()).is_equal(2)
		for way in sp.ways:                                            # nothing in it that nobody reads
			assert_array(way.keys()).is_equal(["name", "text", "stats", "wants"])
		var g := Growth.fresh(id, rng, 12, 3)
		var both := []
		for k in 2:
			Growth.follow(g, k)
			assert_int(g.choices.size()).is_equal(12)
			assert_str(NxBuild.monster(g).rank).ends_with(" · " + sp.ways[k].name)
			for e: Dictionary in g.choices.filter(func(c: Dictionary) -> bool: return c.has("on") and c.on == NxContent.strike(sp)):
				assert_int(k).override_failure_message("%s: %s" % [id, e.name]).is_equal(0)      # the Strike grows on the first way alone
			for i in 12:
				var wants: Array = sp.ways[k].stats if g.tree[i].kind == "stat" else sp.ways[k].wants
				var offered: Array = g.tree[i].entries.map(func(e: Dictionary) -> int: return wants.find(e.id)).filter(func(at: int) -> bool: return at >= 0)
				if not offered.is_empty():
					assert_int(wants.find(g.choices[i].id)).override_failure_message("%s %d knot %d" % [id, k, i + 1]).is_between(0, offered.min())
			both.append(g.choices.duplicate(true))
			g.rank = 4
			Growth.follow(g, k)                                        # as far as its rank goes
			assert_int(Growth.left(g)).is_equal(0)
			g.rank = 12
		assert_bool(both[0] == both[1]).override_failure_message(id).is_false()
	var one := Growth.fresh(&"emberfang", rng, 12)
	Growth.follow(one, 0)
	Growth.tree_undo(one)                                          # changed by hand: no preset any more
	assert_bool(one.has("preset")).is_false()


func test_the_test_set_holds_every_kin_and_element_twice() -> void:
	var kins := {}
	var elements := {}
	var pairs := {}
	for id in NxContent.TEST_SET:
		var sp := NxContent.species(id)
		kins[sp.kin] = kins.get(sp.kin, 0) + 1
		elements[sp.element] = elements.get(sp.element, 0) + 1
		pairs[[sp.kin, sp.element]] = true
	assert_array(kins.keys()).contains_exactly_in_any_order(NxContent.kin_ids().filter(func(k: StringName) -> bool: return not NxContent.tree(k).apart))
	assert_array(elements.keys()).contains_exactly_in_any_order(NxContent.element_ids())
	assert_bool((kins.values() + elements.values()).all(func(n: int) -> bool: return n == 2)).is_true()
	assert_int(pairs.size()).is_equal(16)


func test_random_battle_draws_the_test_set_early_or_late_and_names_the_preset() -> void:
	var before := [NxSession.team, NxSession.tamer, NxSession.monster_rank]
	for i in 6:
		NxSession.randomize_all()
		assert_array(NxSession.TEST_RANKS).contains([NxSession.monster_rank])
		assert_int(Growth.stage_of(NxSession.tamer)).is_equal(Growth.stage_of(NxSession.team[0]))
		for g in NxSession.team:
			assert_array(NxContent.TEST_SET).contains([g.species])
			assert_int(Growth.left(g)).is_equal(0)
			assert_str(NxBuild.monster(g).rank).ends_with(" · " + g.preset)
	NxSession.team = before[0]
	NxSession.tamer = before[1]
	NxSession.monster_rank = before[2]


# ---------------------------------------------------------------- the tamer

func test_the_pavilion_removes_rises_in_reverse_order_across_types() -> void:
	var t := Growth.fresh_tamer()
	var fits := {harmony = 2}
	Growth.learn_skill(t, &"nudge", fits)
	var n: Dictionary = NxContent.tamer_branch(&"nudge").filter(func(x: Dictionary) -> bool: return x.tier == 1 and x.needs == "")[0]
	Growth.learn(t, n, fits)
	var second: StringName = NxContent.tamer_skill_ids().filter(func(id: StringName) -> bool: return id != &"nudge" and NxContent.tamer_skill(id).tier == 1)[0]
	Growth.learn_skill(t, second, fits)
	assert_int(Growth.spent(t)).is_equal(3)
	Growth.at_home(t, {harmony = 1})
	assert_array(t.skills).is_equal([&"nudge"])
	assert_bool(t.nodes.has(n.id)).is_true()
	Growth.at_home(t, {harmony = 0})
	assert_bool(t.nodes.is_empty()).is_true()


func test_the_tamer_grows_by_rises_and_a_skill_is_one() -> void:
	var t := Growth.fresh_tamer(3)
	assert_int(Growth.total(t)).is_equal(4)
	var n: Dictionary = NxContent.tamer_nodes().filter(func(x: Dictionary) -> bool: return x.effect != "passive" and int(x.tier) == 1 and String(x.needs) == "")[0]
	assert_str(Growth.why_not(t, n)).is_equal("learn the skill first")
	Growth.learn_skill(t, StringName(n.target))
	assert_array(t.carried).is_equal([StringName(n.target)])
	Growth.learn(t, n)
	assert_int(Growth.left(t)).is_equal(2)
	assert_str(Growth.why_no_skill(t, StringName(n.target))).is_equal("learned")
	assert_int(Growth.left(t, {harmony = 2})).is_equal(4)          # what the Pavilion gives


func test_a_lower_rank_takes_back_rises_and_the_tamer_fights_with_its_upgrades() -> void:
	var t := Growth.random_tamer(15, _dice(), true)
	assert_int(Growth.left(t)).is_greater_equal(0)
	t.rank = 0
	Growth.trim(t)
	assert_int(t.carried.size()).is_less_equal(1)
	assert_int(Growth.left(t)).is_greater_equal(0)
	Growth.empty(t)
	assert_array([Growth.spent(t), Growth.left(t)]).is_equal([0, 1])
	t = Growth.fresh_tamer(2)
	for n in NxContent.tamer_nodes():
		if n.effect == "uses" and t.skills.is_empty():
			Growth.learn_skill(t, StringName(n.target))
			t.nodes[n.id] = ""
			assert_int(NxBuild.tamer(t).skills[0].uses).is_equal(1 + int(n.value))
	assert_int(NxBuild.tamer(t).actions).is_equal(1)


# ---------------------------------------------------------------- the content

func test_every_species_has_a_speed_of_its_own() -> void:
	var seen := {}
	for id in NxContent.species_ids():
		assert_int(NxContent.species(id).speed).override_failure_message(id).is_between(1, 100)
		seen[NxContent.species(id).speed] = true
	assert_int(seen.size()).is_greater(10)


func test_every_node_has_a_category() -> void:
	var wrong: Array[String] = []
	var count := {}
	for row in NxCategory.everything():
		var its := NxCategory.of(row[0])
		if its.is_empty() or its.size() > 2:
			wrong.append("%s (%s): %s" % [row[0].name, row[1], its])
		for c in its:
			var part := StringName(String(c).get_slice("/", 1))
			if not BattleTerms.CATEGORIES.has(NxCategory.group(c)) or not BattleTerms.CATEGORIES[NxCategory.group(c)].parts.has(part):
				wrong.append("%s: no category %s" % [row[0].name, c])
		if not its.is_empty() and not row[2]:        # a part has to stand by the nodes of the monsters alone
			count[its[0]] = count.get(its[0], 0) + 1
	for group: StringName in BattleTerms.CATEGORIES:
		for part: StringName in BattleTerms.CATEGORIES[group].parts:
			if count.get(StringName("%s/%s" % [group, part]), 0) < 1:
				wrong.append("%s/%s holds no node" % [group, part])
	for id in NxContent.species_ids():               # what a monster can take is all sorted
		for n in NxContent.nodes(NxContent.species(id)):
			if NxCategory.of(n).is_empty() or NxContent.node_text(n) == "":
				wrong.append("%s: %s" % [id, n.id])
	assert_array(wrong).is_empty()
