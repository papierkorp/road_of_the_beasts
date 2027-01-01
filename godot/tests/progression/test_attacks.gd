extends GdUnitTestSuite
## The pools (docs/battle/monsters.md §4) and the start of a monster: the content, what every pool holds, and what a monster begins with.

## Words of a mark that say how much, not what: a pool may share them with another.
const NUMBERS: Array[String] = ["damage", "push", "pull", "reach", "cost", "uses", "hits", "shape", "bigger", "further", "kind", "announces"]


func after_test() -> void:
	NxContent._loaded = false                                      # the species as their files have them


func test_the_content_is_sound() -> void:
	assert_array(NxContent.problems()).is_empty()
	var sp: NxMonster = NxContent.species(&"emberfang").duplicate()
	sp.first = &"push"
	sp.speed = 0
	NxContent._species[&"emberfang"] = sp
	assert_int(NxContent.problems().size()).is_equal(2)


## Every Kin and Element: at least 4 marks, a passive, two masteries; the pool of everybody has marks and no mastery.
func test_every_pool_has_marks_passives_and_two_masteries() -> void:
	for id in NxContent.kin_ids() + NxContent.element_ids():
		var t := NxContent.tree(id)
		assert_str(t.special).override_failure_message(id).is_not_empty()
		assert_int(NxBasics.marks_of(id).size()).override_failure_message(id).is_greater_equal(4)
		assert_int(t.masteries.size()).override_failure_message(id).is_equal(2)
		assert_int(t.passives.size()).override_failure_message(id).is_greater(0)
	assert_int(NxBasics.marks_of(NxBasics.GENERAL).size()).is_greater_equal(4)
	assert_bool(NxContent.tree(NxBasics.GENERAL).masteries.is_empty()).is_true()


## A word of the marks that does something belongs to one pool of the Kins, the Elements and everybody: no two of them do the same.
func test_a_word_of_the_marks_belongs_to_one_pool() -> void:
	var whose := {}
	for id in NxContent.pool_ids():
		for m in NxBasics.marks_of(id):
			for fx: Dictionary in m.on.values():
				for key: String in fx:
					var word := String(NxKit.mark_word(key))
					if word in NUMBERS:
						continue
					if whose.has(word):
						assert_str(whose[word]).override_failure_message("%s: of %s and of %s" % [word, whose[word], id]).is_equal(String(id))
					whose[word] = String(id)


## The basic skills: five for all, and those of the pools a monster has.
func test_the_basic_skills_by_pool() -> void:
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var bases := NxBasics.basics_of(sp)
		for b in NxBasics.FOR_ALL:
			assert_bool(bases.has(b)).override_failure_message("%s: %s" % [id, b]).is_true()
		var want := {&"elem_earth": &"place_block", &"elem_water": &"place_flow", &"elem_wood": &"strengthen_hp", &"elem_metal": &"strengthen_thorns",
			&"elem_wind": &"strengthen_movement", &"kin_flora": &"strengthen_root", &"kin_spirit": &"swap", &"elem_shadow": &"swap"}
		for pool: StringName in want:
			if pool in sp.trees:
				assert_bool(bases.has(want[pool])).override_failure_message("%s: %s" % [id, want[pool]]).is_true()
		for b in bases:
			var of_all: bool = b in NxBasics.FOR_ALL or sp.basics.has(b) or sp.trees.any(func(p: StringName) -> bool: return NxContent.tree(p).basics.has(b))
			assert_bool(of_all).override_failure_message("%s: %s" % [id, b]).is_true()


## The start: its first attack with one mark, which deals damage and can be used at once, and a second basic skill with one mark. The first mark
## of an own pool is on one of them, the other is of its Kin or Element; without an own pool one is of its Kin and one of its Element.
func test_every_species_begins_with_two_cards_by_the_order() -> void:
	var rng := RandomNumberGenerator.new()
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		for k in 8:
			rng.seed = k
			var start := NxBasics.start(sp, rng)
			assert_int(start.size()).is_equal(2)
			assert_that(start[0].base).override_failure_message(id).is_equal(sp.first)
			assert_bool(start[1].base == start[0].base).override_failure_message(id).is_false()
			var first := NxBasics.card(start[0].base, start[0].pool, start[0].mark)
			assert_int(int(first.damage)).override_failure_message("%s: %s" % [id, first.name]).is_greater(0)
			assert_str(NxBasics.mark(start[0].pool, start[0].mark).name).is_equal(start[0].mark)
			var u := NxBuild.unit(sp, 1, [], start)
			assert_int(int(u.skills[0].cost)).override_failure_message("%s: %s costs more than it has" % [id, first.name]).is_less_equal(u.max_ap)
			var pools: Array = start.map(func(s: Dictionary) -> StringName: return s.pool)
			if not NxBasics.marks_of(id).is_empty():
				assert_bool(pools.has(id)).override_failure_message(id).is_true()
				var other: StringName = pools[1 - pools.find(id)]
				assert_bool(other in sp.trees).override_failure_message(id).is_true()
				assert_str(start[pools.find(id)].mark).is_equal(NxBasics.marks_of(id)[0].name)
				if NxBasics.begins(NxBasics.marks_of(id)[0], sp.first):
					assert_that(pools[0]).override_failure_message("%s: its own mark goes on the first attack" % id).is_equal(id)
			elif sp.element != &"":
				assert_array(pools).override_failure_message(id).contains_exactly_in_any_order([sp.kin, sp.element])
			else:
				assert_array(pools).override_failure_message(id).is_equal([sp.kin, sp.kin])


## The start stats: 2 HP and 1 Power for most, 1 HP and 2 Power for Ashbloom and Wicklight; the rest as for everybody.
func test_the_start_stats_by_species() -> void:
	for id in NxContent.species_ids():
		var s := NxStats.natural(1, NxContent.species(id))
		var want := [1, 1, 2, 2] if id in [&"ashbloom", &"wicklight"] else [2, 1, 2, 1]
		assert_array(s).override_failure_message(id).is_equal(want)
	var u := NxBuild.unit(NxContent.species(&"ashbloom"))
	assert_array([u.max_hp, u.power]).is_equal([1, 2])
