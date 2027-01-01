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
		assert_array(_stats(u) + [u.speed, u.copies]).override_failure_message(id).is_equal(NxStats.LEAST + [sp.speed, 1])
		u = NxBuild.monster(Growth.fresh(id, _dice(), 3))
		var body: Dictionary = NxContent.skill(sp.signature).gives
		var grown := NxStats.natural(2)
		assert_array(_stats(u) + [u.speed]).override_failure_message(id).is_equal([
			mini(10, grown[0] + int(body.get("hp", 0))), mini(3, grown[1] + int(body.get("movement", 0))), mini(5, grown[2] + int(body.get("ap", 0))),
			mini(4, grown[3] + int(body.get("power", 0))), mini(100, sp.speed + int(body.get("speed", 0)))])
	assert_array(range(1, 5).map(NxStats.natural)).is_equal([[2, 1, 2, 2], [3, 1, 2, 2], [4, 1, 3, 2], [5, 1, 3, 2]])      # the start is a trial: `NxStats.LEAST`
	assert_array(NxStats.weights(NxContent.species(&"cragboar"))).is_equal([50, 20, 10, 20])
	assert_array(NxStats.weights(NxContent.species(&"dustvulture"))).is_equal([15, 50, 20, 15])


## The start: its own thing, its first attack and one other basic skill by chance with the mark of the other side.
func test_a_monster_begins_with_its_own_thing_and_two_basic_skills() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var second := {}
		for i in 12:
			var g := Growth.fresh(id, rng)
			var cards := NxBuild.monster(g).skills
			var own: Array = [] if NxContent.skill(sp.signature).kind == &"passive" else [sp.signature]      # what it is by itself is no card
			assert_array(cards.slice(0, own.size()).map(func(c: Dictionary) -> StringName: return c.id)).is_equal(own)
			cards = cards.slice(own.size())
			assert_int(cards.size()).is_equal(2)
			assert_array([cards[0].basic, cards[0].bears]).override_failure_message(id).is_equal([sp.first, [NxBasics.sides(sp)[0]]])
			assert_array(cards[1].bears).override_failure_message(id).is_equal([NxBasics.sides(sp)[1]])
			assert_bool(cards[1].basic == sp.first).is_false()
			second[cards[1].basic] = true
		assert_int(second.size()).override_failure_message(id).is_greater(1)


func test_every_choice_reaches_the_fighter() -> void:
	var rng := _dice()
	for id in NxContent.species_ids():
		var g := Growth.fresh(id, rng)
		assert_array(Growth.tree_options(g)).is_empty()
		var start := NxBuild.monster(g).skills.map(func(c: Dictionary) -> StringName: return c.id)
		g.rank = 12
		Growth.tree_take(g, g.tree[2].entries[0])                      # knot by knot
		assert_array(g.choices).is_empty()
		Growth.choose_random(g, rng)
		assert_array([g.choices.size(), Growth.left(g)]).is_equal([12, 0])
		var u := NxBuild.monster(g)
		assert_str(u.rank).is_equal("Immortal Completion")
		var learned: Array = g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "active" or e.node.get("effect", "") == "learn").map(func(e: Dictionary) -> StringName: return StringName(e.node.target))
		assert_array(u.skills.map(func(c: Dictionary) -> StringName: return c.id).slice(0, start.size() + learned.size())).override_failure_message(id).contains(start + learned.filter(func(t: StringName) -> bool: return t != &""))
		for e: Dictionary in g.choices:
			if e.kind == "passive" and e.node.effect == "trait":
				assert_bool(u.traits.has(StringName(e.node.target))).override_failure_message("%s: %s" % [id, e.name]).is_true()


func test_an_upgrade_may_bring_speed() -> void:
	var sp := NxContent.species(&"bladesoul")
	var n: Dictionary = NxContent.own_nodes(sp).filter(func(x: Dictionary) -> bool: return x.id == "own_up2")[0]
	var g := Growth.fresh(sp.id, _dice(), 9)
	g.choices = [NxDrawnTree._entry(n, "own", sp.signature)]
	var u := NxBuild.monster(g)
	assert_int(u.speed).is_equal(sp.speed + 2)
	assert_str(BattleTerms.card_text(u.skills[0])).contains("+2 Speed")
	assert_str(NxContent.node_text(n)).contains("+2 Speed")


## Upgrades alone bring Speed, −3 to +3, and no pool is fast or slow as a whole.
func test_the_speed_of_the_upgrades() -> void:
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var sum := 0
		for up in NxBasics.upgrades_of(id):
			sum += NxBasics.speed(up)
			for b: String in up.on:
				var fx: Dictionary = up.on[b]
				if fx.has("heavy") or fx.has("damage"):
					assert_int(NxBasics.speed(up)).override_failure_message(up.name).is_equal(-3 if fx.has("heavy") else -2)
				var n := {effect = "fx", pool = String(id), basic = b, target = "", name = up.name}
				assert_int(NxContent.node_speed(n)).is_equal(NxBasics.speed(up))
				assert_bool(NxContent.node_text(n).contains(" Speed for")).is_false()
				assert_bool(NxContent.node_text(n).ends_with(BattleTerms.speed_text(NxBasics.speed(up)))).override_failure_message(up.name).is_true()
		assert_int(absi(sum)).override_failure_message("%s: %d" % [id, sum]).is_less_equal(4)
		for b in NxBasics.offered(id):             # a card learned with its mark brings none
			assert_int(NxBasics.card(b, id).speed).is_equal(0)
			assert_bool(CardLines.text(NxBasics.card(b, id)).contains("−")).is_equal(false)
	var g := Growth.fresh(&"raincrane", _dice(), 3)
	var card := NxBasics.card(g.start[0].basic, g.start[0].pool)
	var most := 0
	for side in NxContent.species(&"raincrane").trees:
		for up in NxBasics.upgrades_of(side):
			if NxBasics.fits(card, side, up) and up.name != NxContent.tree(side).second.name:
				g.choices = [NxDrawnTree._entry(NxBasics.node(card, side, up), "kin", card.id)]
				assert_int(NxBuild.monster(g).speed).is_equal(NxContent.species(&"raincrane").speed + NxBasics.speed(up))
				most += 1
	assert_int(most).is_greater(2)
	for id in NxContent.species_ids():
		for n in NxContent.own_nodes(NxContent.species(id)):
			if n.get("mastery", false):
				assert_int(NxContent.node_speed(n)).override_failure_message(id).is_equal(0)


## A mastery says its name and what it does on the Copy, on the Statue and in the team, whatever kind it is.
func test_every_mastery_is_named_where_the_monster_stands() -> void:
	var kinds := {}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var all := NxContent.own_nodes(sp).filter(func(n: Dictionary) -> bool: return n.get("mastery", false))
		for side in sp.trees:
			for m in NxContent.tree(side).masteries:
				all.append(NxBasics.mastery_node(side, m))
		for n: Dictionary in all:
			var u := NxBuild.unit(sp, 4, [NxDrawnTree._entry(n, "own", sp.signature)])
			kinds[n.effect] = true
			assert_int(u.masteries.size()).override_failure_message(n.name).is_equal(1)
			var text := CardLines.masteries_text(u.clone(), Color.WHITE)
			assert_str(text).contains("Mastery · " + n.name)
			assert_int(String(u.masteries[0].text).length()).override_failure_message(n.name).is_between(5, 200)
			for bad: String in ["{", "%", "<null>"]:
				assert_bool(text.contains(bad)).override_failure_message(text).is_false()
			for word: StringName in u.masteries[0].traits:
				assert_bool(u.traits.has(word)).is_true()
				assert_bool(CardLines.free_traits(u).has(word)).is_false()
	assert_int(kinds.size()).is_greater(6)
	var flock: Dictionary = NxContent.own_nodes(NxContent.species(&"raincrane")).filter(func(n: Dictionary) -> bool: return n.get("mastery", false))[0]
	assert_str(NxContent.mastery_text(flock)).contains("Cop")


## Every sign has its picture and its words, and a card, its entry in the tree and its button in the battle have the same.
func test_the_signs() -> void:
	var seen := {}
	for sign: StringName in BattleTerms.SIGNS:
		assert_object(UiTheme.icon(BattleTerms.sign_icon(sign))).override_failure_message(sign).is_not_null()
	for group: StringName in BattleTerms.CATEGORIES:
		for part: StringName in BattleTerms.CATEGORIES[group].parts:
			var c := StringName("%s/%s" % [group, part])
			seen[BattleTerms.sign_of(c)] = true
			assert_bool(BattleTerms.SIGNS.has(BattleTerms.sign_of(c))).override_failure_message(c).is_true()
	assert_int(seen.size()).is_equal(BattleTerms.SIGNS.size())
	for id in NxContent.kin_ids() + NxContent.element_ids():
		for b in NxBasics.offered(id):
			var card := NxBasics.card(b, id)
			var first := BattleTerms.sign_of(card.category[0])
			assert_str(String(first)).is_equal("movement" if b == &"move" else String(b))
			assert_array(NxCategory.of(NxBasics.card_node(b, id))).is_equal(card.category)
			for up in NxBasics.upgrades_of(id):
				if up.on.has(String(b)):
					assert_that(BattleTerms.sign_of(NxCategory.of(NxBasics.node(card, id, up))[0])).is_equal(first)


func test_the_home_opens_its_entries_and_without_it_all_choices_go() -> void:
	var g := Growth.fresh(&"emberfang", _dice(), 12)
	var homes := 0
	for knot: Dictionary in g.tree:
		var chosen: Dictionary = Growth.tree_options(g)[0]
		for e: Dictionary in knot.extra:
			if e.has("home"):
				assert_str(Growth.tree_why(g, e, {home = false})).is_equal("needs a positive home")
				assert_bool(Growth.tree_locked(e, {})).is_true()
				assert_str(Growth.tree_why(g, e, {home = true})).is_empty()
				assert_bool(Growth.tree_locked(e, Growth.HEART_FITS)).is_false()
				chosen = e
				homes += 1
		Growth.tree_take(g, chosen, Growth.HEART_FITS)
	assert_int(homes).is_between(1, 4)
	assert_array([g.choices.size(), Growth.left(g)]).is_equal([12, 0])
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
	assert_array([g.build, g.preset, g.other.preset]).is_equal([0, "Hunter", "Besieger"])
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


func test_the_body_reaches_the_fighter() -> void:
	var g := Growth.fresh(&"emberfang", _dice(7), 12, 3)
	var stat := NxStats.natural(4)
	var most := 10
	for knot: Dictionary in g.tree:
		var choice: Dictionary = Growth.tree_options(g)[0]
		if choice.kind == "stat":
			for key: String in choice.gives:
				stat[NxStats.FIELDS.find(key)] += choice.gives[key]
			if choice.has("most"):
				most = choice.most.hp
		Growth.tree_take(g, choice)
	for i in 4:
		stat[i] = mini(stat[i], NxStats.MOST[i])
	stat[0] = mini(stat[0], most)
	assert_array(_stats(NxBuild.monster(g))).is_equal(stat)
	assert_int(g.choices.size()).is_equal(12)


## A monster kept before the basic skills: its rank, its talent and the Heart stay, its start and its tree are drawn, its choices are open.
func test_a_monster_of_before_gets_a_new_start_and_tree() -> void:
	var old := {species = &"thornback", talent = 2, rank = 12, heart = true, build = 1, preset = "Hunter", other = {choices = []},
		tree = [{stage = 0, kind = "skill", entries = [{id = "learn_maul", name = "Maul", kind = "active", side = "kin", node = {id = "learn_maul", effect = "learn", target = "maul", value = 0}, on = &""}], extra = []}],
		choices = [{id = "learn_maul", name = "Maul", kind = "active", side = "kin", node = {id = "learn_maul", effect = "learn", target = "maul", value = 0}, on = &""}]}
	var g := Growth.kept(str_to_var(var_to_str(old)), _dice())
	Growth.trim(g)
	assert_array([g.species, g.talent, g.rank, g.heart, g.choices, g.tree.size(), g.start.size(), g.has("other")]).is_equal([&"thornback", 2, 12, true, [], 12, 2, false])
	assert_int(NxBuild.monster(g).skills.size()).is_equal(3)
	Growth.follow(g, 0)
	assert_int(g.choices.size()).is_equal(12)
	assert_bool(Growth.kept(g, _dice(5)) == g).is_true()           # one of today stays as it is
	assert_int(Growth.kept({species = &"thornback"}, _dice()).rank).is_equal(0)


## What is gone from the pools since gives nothing and breaks nothing.
func test_an_entry_that_is_gone_gives_nothing() -> void:
	var g := Growth.fresh(&"thornback", _dice(), 12)
	Growth.follow(g, 0)
	var at: int = g.choices.find_custom(func(e: Dictionary) -> bool: return e.node.get("effect", "") in ["card", "fx"])
	g.choices[at] = g.choices[at].duplicate(true)
	g.choices[at].node.name = "No longer there"
	g.choices[at].node.basic = "nothing"
	assert_bool(NxContent.known(g.choices[at].node)).is_false()
	assert_int(NxBuild.monster(g).skills.size()).is_greater(2)
	assert_str(NxContent.node_text(g.choices[at].node)).contains("no longer")


# ---------------------------------------------------------------- the ways written down


func test_a_way_takes_what_it_wants_most_of_what_was_offered() -> void:
	var rng := _dice()
	var strikes := [0, 0]
	for id in NxContent.TEST_SET:
		var g := Growth.fresh(id, rng, 12, 3)
		var both := []
		for k in 2:
			Growth.follow(g, k)
			assert_int(g.choices.size()).is_equal(12)
			assert_str(NxBuild.monster(g).rank).ends_with(" · " + Growth.WAYS[k].name)
			for i in 12:
				if g.tree[i].kind == "stat":
					var wants: Array = Growth.WAYS[k].stats
					assert_int(wants.find(g.choices[i].favours)).is_equal(g.tree[i].entries.filter(func(e: Dictionary) -> bool: return Growth.body_shuts(g, e, i) == "").map(func(e: Dictionary) -> int: return wants.find(e.favours)).min())
			strikes[k] += g.choices.filter(func(e: Dictionary) -> bool: return e.node.get("basic", "") == "strike").size()
			both.append(g.choices.duplicate(true))
			g.rank = 4
			Growth.follow(g, k)                                        # as far as its rank goes
			assert_int(Growth.left(g)).is_equal(0)
			g.rank = 12
		assert_bool(both[0] == both[1]).override_failure_message(id).is_false()
	assert_int(strikes[0]).is_greater(3 * strikes[1])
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
		if its.is_empty() or its.size() > BattleTerms.MOST_SIGNS:
			wrong.append("%s (%s): %s" % [row[0].name, row[1], its])
		for c in its:
			var group := StringName(String(c).get_slice("/", 0))
			if not BattleTerms.CATEGORIES.has(group) or not BattleTerms.CATEGORIES[group].parts.has(StringName(String(c).get_slice("/", 1))):
				wrong.append("%s: no category %s" % [row[0].name, c])
		for c in its if not row[2] else []:          # a part has to stand by the nodes of the monsters alone
			count[c] = count.get(c, 0) + 1
	for group: StringName in BattleTerms.CATEGORIES:
		for part: StringName in BattleTerms.CATEGORIES[group].parts:
			if count.get(StringName("%s/%s" % [group, part]), 0) < 1:
				wrong.append("%s/%s holds no node" % [group, part])
	for id in NxContent.species_ids():               # what a monster can take is all sorted
		for n in NxContent.nodes(NxContent.species(id)):
			if NxCategory.of(n).is_empty() or NxContent.node_text(n) == "":
				wrong.append("%s: %s" % [id, n.id])
	assert_array(wrong).is_empty()


## Nothing dead stays behind: every skill of the data is a basic one, belongs to a monster, is a card of a pool or is taught by a mastery, and
## every kind of skill and every word for what one does besides is used by one of them.
func test_every_skill_and_every_word_is_used() -> void:
	var used := {}
	for basic: StringName in [&"strike", &"surge", &"push", &"pull", &"move"]:
		used[basic] = true
	var nodes: Array = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		used[sp.signature] = true
		nodes.append_array(NxContent.own_nodes(sp))
	for pool in NxContent.kin_ids() + NxContent.element_ids():
		nodes.append_array(NxBasics.nodes(pool))
		for m: Dictionary in NxContent.tree(pool).masteries:
			if m.get("effect", "") == "learn":
				used[StringName(m.value)] = true
	var words := {&"home": true}                                     # by way of `homeward`
	for n: Dictionary in nodes:
		for part: Dictionary in [n] + n.get("more", []):
			if part.get("effect", "") == "learn":
				used[StringName(part.target)] = true
			elif part.get("effect", "") in ["also", "twist"]:
				words[StringName(part.value)] = true
	var kinds := {}
	for id in NxContent.skill_ids():
		assert_bool(used.has(id)).override_failure_message("%s: no monster, no pool and no mastery has it" % id).is_true()
		var s := NxContent.skill(id)
		kinds[s.kind] = true
		words[s.also] = true
		for word in s.twists:
			words[word] = true
	for word: StringName in BattleTerms.ALSO:
		assert_bool(words.has(word)).override_failure_message("no skill does “%s” besides" % word).is_true()
	for kind: StringName in BattleTerms.SELF_KINDS + BattleTerms.TRICK_KINDS + BattleTerms.PICK_KINDS + BattleTerms.BOARD_KINDS + BattleTerms.FROM_BODY + BattleTerms.NO_SHAPE + CardLines.KINDS.keys():
		assert_bool(kinds.has(kind)).override_failure_message("no skill is of the kind %s" % kind).is_true()
