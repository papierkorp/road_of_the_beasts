extends GdUnitTestSuite
## Growing in the inner world (docs/inner_world/inner_world.md §3, §5; docs/battle/monsters.md §4, §6): the price of a
## node by the home, masteries, the bond, and the wishes of a blueprint.


func _grown(rank: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var g := InnerGrowth.fresh(&"emberfang", rng, rank)
	g.talent = 1
	return g


func _learn_all(g: Dictionary, branch: String, fits: Dictionary, most := 99) -> int:
	var done := 0
	for n in InnerGrowth.nodes(g, branch):
		if done < most and not n.get("mastery", false) and InnerGrowth.why_not(g, branch, n, fits) == "":
			InnerGrowth.learn(g, branch, n, fits)
			done += 1
	return done


func test_a_node_costs_20_15_or_10() -> void:
	var g := _grown(15)
	assert_int(InnerGrowth.total(g)).is_equal(225)
	var n: Dictionary = InnerGrowth.nodes(g, "kin")[0]
	for helps in 3:
		InnerGrowth.empty(g, "kin")
		InnerGrowth.learn(g, "kin", n, {kin = ["ground", "landmark"].slice(0, helps)})
		assert_int(InnerGrowth.spent(g)).is_equal([20, 15, 10][helps])


func test_a_mastery_is_free_from_3_nodes_of_its_branch() -> void:
	var g := _grown(15)
	var mastery: Dictionary = InnerGrowth.nodes(g, "kin").filter(func(n: Dictionary) -> bool: return n.get("mastery", false))[0]
	_learn_all(g, "kin", {}, 2)
	assert_str(InnerGrowth.why_not(g, "kin", mastery, {})).is_equal("2 of 3 nodes of the branch")
	_learn_all(g, "kin", {}, 1)
	var before := InnerGrowth.left(g)
	InnerGrowth.learn(g, "kin", mastery, {})
	assert_bool(g.nodes.has(mastery.id)).is_true()
	assert_int(InnerGrowth.left(g)).is_equal(before)


func test_what_is_gone_breaks_the_bond_and_every_point_comes_back() -> void:
	var g := _grown(15)
	var fits := {kin = ["ground"], element = []}
	_learn_all(g, "kin", fits, 3)
	_learn_all(g, "element", fits, 1)
	assert_array(InnerGrowth.broken(g, fits)).is_empty()
	assert_array(InnerGrowth.broken(g, {kin = ["ground", "landmark"]})).is_empty()
	assert_array(InnerGrowth.broken(g, {})).is_equal(["kin"])               # bought at the full price: not bound
	InnerGrowth.empty(g, "kin")
	assert_int(InnerGrowth.spent(g)).is_equal(20)
	assert_array(InnerGrowth.broken(g, {})).is_empty()


func test_the_tamer_grows_by_the_same_points() -> void:
	var t := InnerGrowth.fresh_tamer()
	t.rank = 3
	assert_int(InnerGrowth.total(t)).is_equal(45)
	var n: Dictionary = InnerGrowth.nodes(t, "tamer").filter(func(x: Dictionary) -> bool: return x.effect != "passive" and int(x.tier) == 1 and String(x.needs) == "")[0]
	assert_str(InnerGrowth.why_not(t, "tamer", n, {})).is_equal("learn the skill first")
	t.skills.append(StringName(n.target))
	InnerGrowth.learn(t, "tamer", n, {tamer = ["stands", "harmony"]})
	assert_int(InnerGrowth.left(t)).is_equal(35)


func test_every_blueprint_likes_two_things_and_dislikes_another() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var zones := {}
	for i in 40:
		for def in InnerWorld.BUILDINGS:
			var wishes := InnerFengShui.roll(def, rng)
			assert_array(wishes.map(func(w: Dictionary) -> bool: return w.good)).is_equal([true, true, false])
			assert_str(wishes[1].id).is_not_equal(wishes[2].id)
			if def.has("zone"):
				assert_str(wishes[0].id).is_equal(def.zone)
			elif def.id == "training_ground":
				zones[wishes[0].id] = true
	assert_int(zones.size()).is_greater(4)
