extends GdUnitTestSuite
## The attacks of a monster (docs/battle/monsters.md §1, §4): the content, the upgrades of its Strike and of its announced
## attack, and what its signature skill begins with.


func after_test() -> void:
	NxContent._loaded = false                                      # the species as their files have them


func test_the_content_is_sound() -> void:
	assert_array(NxContent.problems()).is_empty()
	var sp: NxMonster = NxContent.species(&"emberfang").duplicate()
	sp.ways.assign([{name = "Wrong", text = "", stats = ["luck"], wants = ["learn_nothing"]}])
	NxContent._species[&"emberfang"] = sp
	assert_int(NxContent.problems().size()).is_equal(2)


func test_strike_and_announced_attack_grow_alike_by_upgrades_alone() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var pool := NxDrawnTree._pools(sp)
		for x: Array in [[NxContent.strike(sp), "kin", 1], [NxContent.attack(sp), "elem", 2]]:
			if x[0] == &"":
				continue
			var card := func(choices: Array, stage: int) -> Dictionary:
				return NxBuild.unit(sp, stage, choices).skills.filter(func(c: Dictionary) -> bool: return c.id == x[0])[0]
			for stage in range(1, 5):                                  # no stage gives any
				assert_int(card.call([], stage).damage).override_failure_message("%s %s" % [id, x[0]]).is_equal(1 if x[1] == "elem" and sp.element == &"elem_shadow" else x[2])      # Shadow begins with 1
			var its: Array = pool.up.filter(func(e: Dictionary) -> bool: return e.side == x[1] and e.node.has("pool"))
			var damage := its.filter(func(e: Dictionary) -> bool: return e.node.effect == "damage")
			assert_int(damage.size()).override_failure_message(id).is_equal(2 if x[1] == "kin" else 1)
			var heavy := its.filter(func(e: Dictionary) -> bool: return e.node.effect == "heavy")      # of the Surge alone
			assert_int(heavy.size()).override_failure_message(id).is_equal(0 if x[1] == "kin" else 1)
			var plain: Dictionary = card.call([], 4)
			var most: Dictionary = card.call(damage + heavy, 4)
			assert_array([most.damage, most.cost, most.hits]).is_equal([plain.damage + 2, plain.cost + heavy.size(), plain.hits + heavy.size()])
			for e: Dictionary in its:                                  # every upgrade changes the attack it names, and no other
				assert_that(e.on).is_equal(x[0])
				assert_bool(card.call([e], 4) == card.call([], 4)).override_failure_message("%s: %s" % [id, e.name]).is_false()


## What the Surge, the Techniques and the upgrades of an Element or a Kin may do: kinds of skills and words besides.
const OWN_EFFECT := {
	&"elem_fire": [&"rise", &"share", &"stoke"], &"elem_water": [&"flowon", &"flowfar", &"undertow", &"tide", &"terrain flow"],
	&"elem_wood": [&"sap", &"share", &"grow", &"hp"], &"elem_earth": [&"cover", &"wallin", &"terrain block"],
	&"elem_metal": [&"riposte", &"sharper", &"barb", &"quills"], &"elem_wind": [&"afterstep", &"glide", &"tailwind", &"pace"],
	&"elem_thunder": [&"quickens", &"hasten", &"quicken", &"shot", &"slow"], &"elem_shadow": [&"shroud", &"ward", &"shield"],
	&"kin_beast": [&"dash", &"onward", &"strike", &"follow", &"jump", &"drive", &"push"], &"kin_winged": [&"strike", &"veer", &"glide", &"ebb", &"dash", &"back", &"jump", &"push"],
	&"kin_scaled": [&"dash", &"through", &"onward", &"shed", &"push"], &"kin_swarm": [&"strike", &"lead", &"usher", &"join", &"split"],
	&"kin_flora": [&"strike", &"rootfast", &"stand", &"root", &"runner"], &"kin_stone": [&"strike", &"push", &"throw"],
	&"kin_aquatic": [&"shot", &"strike", &"tow", &"grip", &"push"], &"kin_spirit": [&"strike", &"swap", &"trade", &"exchange", &"castle"],
}


## Turn, Hold, AP, Call and the light mark belong to the signature skills: no Kin and no Element has them.
func test_kins_and_elements_do_their_own_thing_alone() -> void:
	const NOT_THEIRS: Array[StringName] = [&"hindering/hold", &"hindering/steal", &"hindering/attacks", &"tempo/ap", &"tempo/cheaper", &"statue/sooner"]
	for id: StringName in OWN_EFFECT:
		var tree := NxContent.tree(id)
		var its: Array[StringName] = tree.skills.duplicate()
		if tree.strike != &"":
			its.append(tree.strike)
		var does := []                                             # [what, whose]
		for sk in its:
			var c := NxContent.card(sk)
			if c.kind == &"terrain":
				does.append([StringName("terrain %s" % c.lays), sk])
			elif not c.kind in [&"surge", &"aid"]:
				does.append([c.kind, sk])
			if c.also != &"":
				does.append([c.also, sk])
			if int(c.push) != 0:
				does.append([&"push", sk])
				assert_bool(c.push < 0).override_failure_message(sk).is_equal(id == &"kin_aquatic")
			for up: Dictionary in NxContent.skill(sk).upgrades:
				if up.effect in ["also", "twist"] and not up.value == "cover2":
					does.append([StringName(up.value), "%s, %s" % [sk, up.name]])
			for cat in c.category:
				assert_bool(cat in NOT_THEIRS).override_failure_message("%s: %s" % [sk, cat]).is_false()
		for up: Dictionary in tree.upgrades + tree.strike_upgrades:
			if up.effect in ["also", "twist"]:
				does.append([StringName(up.value), up.name])
			elif up.effect == "push":
				does.append([&"push", up.name])
		for x: Array in does:
			assert_bool(x[0] in OWN_EFFECT[id]).override_failure_message("%s: %s does %s" % [id, x[1], x[0]]).is_true()
	assert_int(OWN_EFFECT.size()).is_equal((NxContent.element_ids() + NxContent.kin_ids()).size() - 1)      # the Void rules over what waits


func test_a_tree_kept_from_before_loses_what_is_gone_and_nothing_else() -> void:
	var g := Growth.fresh(&"thornback", RandomNumberGenerator.new(), 12)
	Growth.follow(g, 0)
	var at: int = g.choices.find_custom(func(e: Dictionary) -> bool: return e.kind == "active")
	var kept := NxBuild.monster(g).skills.size()
	g.choices[at] = g.choices[at].duplicate(true)
	g.choices[at].node.target = "coil"                             # a skill there is no more
	assert_int(NxBuild.monster(g).skills.size()).is_equal(kept - 1)
	assert_str(NxContent.node_text(g.choices[at].node)).contains("no longer")
	Growth.trim(g)
	assert_int(g.choices.size()).is_equal(12)
	assert_bool(NxContent.known({effect = "twist", target = "", value = "glow", pool = "elem"})).is_false()


func test_own_attacks_begin_like_the_strike_or_the_attack_of_an_element() -> void:
	for id in NxContent.species_ids():
		for c in NxBuild.unit(NxContent.species(id)).skills:
			if c.has("own") and NxContent.hits_at_once(c) and not NxBattle.past_cap(c):
				assert_int(c.damage).override_failure_message(id).is_equal(1)
			elif c.has("own") and c.kind in [&"surge", &"leap"]:
				assert_int(c.damage).override_failure_message(id).is_equal(1 if c.cost == 1 or c.has("elem") and NxContent.species(id).element == &"elem_shadow" else 2)      # a cheap one less, and that of Shadow
	assert_int(NxContent.foreign_card(&"grassblades").damage).is_equal(1)


func test_the_two_arts_that_made_room() -> void:
	for id in NxContent.species_ids():
		var arts := NxContent.own_nodes(NxContent.species(id)).filter(func(n: Dictionary) -> bool: return String(n.id).begins_with("art_"))
		assert_bool(arts.any(func(n: Dictionary) -> bool: return n.id in ["art_sure", "art_stubborn"])).is_false()
