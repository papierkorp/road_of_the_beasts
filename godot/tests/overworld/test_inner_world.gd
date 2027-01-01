extends GdUnitTestSuite
## Homes, buildings and the qi vein in the inner world, what a positive home opens, the stock, the question before the
## tamer loses rises and keeping (docs/inner_world/inner_world.md), in the scene itself, on a bare land. A seed is set, so
## that the player's own world is neither read nor kept.

const FIRE := 0
const WATER := 1
const EARTH := 4

var _w: InnerWorld


func before_test() -> void:
	InnerWorld.random_seed = InnerWorldGenerator.SHOWCASE
	_w = load("res://overworld/inner_world/inner_world.tscn").instantiate()
	add_child(_w)
	_lay_bare()


func after_test() -> void:
	remove_child(_w)
	_w.free()
	InnerWorld.random_seed = 0


## Land of 20 x 12, the Heart at the left: its vein leaves (2, 5) to the right and runs over (3, 5) to (14, 5).
func _lay_bare() -> void:
	var grounds := {}
	for y in 12:
		for x in 20:
			grounds[Vector2i(x, y)] = "garden"
	_w._lay_state({grounds = grounds, things = [{id = "heart", at = Vector2i(0, 4)}]})
	_w._walker.pos = Walker.feet_of(Vector2i(19, 0))
	_w._kept = _w._state()


func _wishes(like := "home", dislike := "piece", id := "") -> Array:
	return [{good = true, kind = "element", id = ""}, {good = true, kind = like, id = id}, {good = false, kind = dislike, id = ""}]


func _piece(kind: int, at: Vector2i, turn := 0) -> Dictionary:
	return _w._put({id = "piece", kind = kind, turn = turn}, at)


## A home with a complete monster, by its species one of Kin Beast and Element Fire.
func _home(at: Vector2i, wishes := _wishes(), species: StringName = &"emberfang") -> Dictionary:
	var h := _w._put({id = "home", wishes = wishes}, at)
	_w._settle(h, Growth.fresh(species, _w._rng, 12))
	return h


func _state_of(t: Dictionary) -> Dictionary:
	return _w._stand_of(t, _w._look()).state


func _move(t: Dictionary, to: Vector2i) -> void:
	_w._take_up(t)
	_w._set_down(to)


func _choose(home: Dictionary, id: int) -> void:
	_w._choosing = home
	_w._species_chosen(id)


func _questions() -> Array:
	return _w.get_children().filter(func(c: Node) -> bool: return c is ConfirmationDialog and not c.is_queued_for_deletion())


func _file() -> String:
	return "user://test_inner_world_%d.cfg" % Time.get_ticks_usec()


func _write(path: String, s: Dictionary) -> void:
	var cfg := ConfigFile.new()
	for key: String in s:
		cfg.set_value("land", key, s[key])
	cfg.save(path)


func test_the_vein_runs_from_the_side_of_the_heart_and_from_springs() -> void:
	var cells: Dictionary = _w._look().vein.cells
	assert_int(cells.size()).is_equal(InnerFengShui.HEART)
	assert_int(cells[Vector2i(3, 5)].strength).is_equal(InnerFengShui.HEART)
	_w._put(_w._new_spring(FIRE, 3), Vector2i(6, 9))                      # runs up, into the vein of the Heart
	_w._put(_w._new_spring(WATER, 1), Vector2i(17, 2))                    # runs down by itself
	cells = _w._look().vein.cells
	assert_array([cells[Vector2i(6, 8)].element, cells[Vector2i(6, 8)].strength]).is_equal([FIRE, InnerFengShui.SPRING])
	assert_array([cells[Vector2i(6, 5)].element, cells[Vector2i(6, 5)].strength]).is_equal([FIRE, 9 + 7])
	assert_array([cells[Vector2i(7, 5)].element, cells[Vector2i(17, 3)].element]).is_equal([FIRE, WATER])
	_w._turn(_w._heart())                                                # now down, from the middle of its lower side
	assert_bool(_w._look().vein.cells.has(Vector2i(1, 7))).is_true()
	assert_bool(_w._look().vein.cells.has(Vector2i(3, 5))).is_false()


func test_what_stands_stops_the_vein_but_no_ground_fence_or_piece() -> void:
	_w._ground_layer.set_cell(Vector2i(5, 5), 0, Vector2i(InnerWorld.WATER, 0))
	_w._lay_fence(Vector2i(6, 5), false, true)
	_piece(QiVeinRules.LANTERN + FIRE, Vector2i(5, 5))
	assert_int(_w._look().vein.cells.size()).is_equal(InnerFengShui.HEART)
	assert_bool(_w._fits(Walker.feet_of(Vector2i(3, 5)))).is_true()
	assert_int(_w._solids().size()).is_equal(2)                            # the Heart and the fence
	_w._put({id = "table"}, Vector2i(9, 4))
	assert_int(_w._look().vein.cells.size()).is_equal(6)


func test_a_home_counts_what_touches_its_footprint() -> void:
	_piece(QiVeinRules.LANTERN + FIRE, Vector2i(4, 5))
	var h := _home(Vector2i(7, 3), _wishes("strong", "home"))             # its lower edge touches the vein of 8 and 7
	assert_array(_state_of(h).met).is_equal([true, true, false])
	assert_int(_state_of(h).mood).is_equal(1)
	_w._put({id = "home"}, Vector2i(9, 2))                                # beside it by one edge
	assert_int(_state_of(h).harmony).is_equal(1)
	_move(h, Vector2i(9, 6))                                              # the vein runs into its upper square
	assert_that(h.at).is_equal(Vector2i(9, 5))
	assert_array(_state_of(h).harm).is_not_empty()
	var of_water: StringName = NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).element == &"elem_water")[0]
	var wet := _home(Vector2i(5, 6), _wishes(), of_water)
	assert_int(_w._look().board.homes.size()).is_equal(3)
	assert_array(_state_of(wet).harm).is_equal(["Fire, its opposite, passes beside it"])


func test_an_empty_home_is_neutral_and_the_void_likes_the_plain_vein() -> void:
	var h := _w._put({id = "home", wishes = _wishes("strong", "home")}, Vector2i(3, 3))
	assert_array([_state_of(h).met[0], _state_of(h).mood]).is_equal([false, 0])
	var void_one: StringName = NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).element == &"")[0]
	_w._settle(h, Growth.fresh(void_one, _w._rng))
	assert_array([_state_of(h).met[0], _state_of(h).mood]).is_equal([true, 1])


func test_a_blueprint_wants_the_element_of_its_building() -> void:
	var drawn := {}
	for i in 40:
		for def in InnerWorld.BUILDINGS.slice(1):
			var wishes := InnerFengShui.roll(def, _w._rng)
			assert_array(wishes.map(func(w: Dictionary) -> bool: return w.good)).is_equal([true, true, false])
			if def.has("element"):
				assert_str(wishes[0].id).is_equal(def.element)
			elif def.id == "lotus_pool":
				drawn[wishes[0].id] = true
	assert_int(drawn.size()).is_greater(4)
	for d in InnerWorld.DECO:                                             # only Qi Relics are ever wished for
		assert_bool(QiGardenRules.THINGS.has(d.id)).is_equal(d.id in ["bamboo", "jar", "incense"])


func test_a_positive_home_opens_every_home_entry_and_the_second_build() -> void:
	var h := _home(Vector2i(6, 3), _wishes("strong", "home"))
	var g: Dictionary = h.own
	assert_that(_w._fits_for(g)).is_equal({home = false})
	assert_str(Growth.why_one_build(_w._fits_for(g))).is_equal("needs a positive home")
	_piece(QiVeinRules.LANTERN + FIRE, Vector2i(4, 5))
	assert_that(_w._fits_for(g)).is_equal({home = true})
	assert_str(Growth.why_one_build(_w._fits_for(g))).is_empty()
	for knot: Dictionary in g.tree:
		var at_home: Array = knot.extra.filter(func(e: Dictionary) -> bool: return e.has("home"))
		Growth.tree_take(g, at_home[0] if not at_home.is_empty() else knot.entries[0], _w._fits_for(g))
	assert_int(g.choices.filter(func(e: Dictionary) -> bool: return e.has("home")).size()).is_equal(4)
	_move(h, Vector2i(15, 10))
	assert_that(_w._fits_for(g)).is_equal({home = false})
	assert_int(g.choices.size()).is_equal(12)                            # what was learned stays
	_w._send_away(h)
	g.heart = true
	assert_that(_w._fits_for(g)).is_equal(Growth.HEART_FITS)


func test_homes_change_places_and_residents_change_homes() -> void:
	var a := _home(Vector2i(6, 1))
	var b := _home(Vector2i(12, 8), _wishes(), &"stoneward")
	var who: Array = [a.own, b.own]
	_move(a, Vector2i(13, 9))                                             # onto a square of the other home
	assert_array([a.at, b.at]).is_equal([Vector2i(12, 8), Vector2i(6, 1)])
	assert_bool(is_same(a.own, who[0])).is_true()
	_choose(a, InnerWorld.FROM_HOME)
	assert_bool(is_same(a.own, who[1]) and is_same(b.own, who[0])).is_true()
	_choose(a, InnerWorld.SEND_AWAY)
	assert_array([a.own, _w._pasture.size()]).is_equal([{}, 1])
	_choose(b, InnerWorld.FROM_PASTURE)                                   # the one there makes room
	assert_bool(is_same(b.own, who[1]) and is_same(_w._pasture[0], who[0])).is_true()


func test_what_acts_on_the_vein_is_counted() -> void:
	assert_array([_w._left(QiVeinRules.BEND), _w._left(QiVeinRules.FORK), _w._left("jar")]).is_equal([1, 0, 0])
	_w._choose("home", "home")
	for i in 3:
		_w._hand.home = [_wishes("thing", "gentle", "jar")]
		_w._lay(Vector2i(5 + i * 4, 1))
	assert_int(_w._homes().size()).is_equal(3)
	assert_array([_w._left(QiVeinRules.BEND), _w._left(QiVeinRules.FORK), _w._left("jar")]).is_equal([2, 1, 1])
	var wishes: Array = _w._homes()[2].wishes
	assert_bool(_w._remove(Vector2i(13, 1))).is_true()
	assert_array(_w._hand.home[0]).is_equal(wishes)                       # the wishes of a home cannot be drawn anew
	_w._blueprint = 0
	_w._lay(Vector2i(13, 1))
	assert_int(_w._left(QiVeinRules.BEND)).is_equal(2)                    # no more than the most homes ever brought
	_w._settle(_w._homes()[0], Growth.fresh(&"emberfang", _w._rng))
	_w._settle(_w._homes()[1], Growth.fresh(&"emberfang", _w._rng))
	assert_int(_w._left(QiVeinRules.LANTERN + FIRE)).is_equal(1)
	_w._choose("qi", "")
	_w._qi_hand = {id = "jar"}
	_w._lay(Vector2i(3, 9))
	_w._lay(Vector2i(5, 9))
	assert_array([_w._left("jar"), _w._thing_at(Vector2i(5, 9))]).is_equal([0, {}])
	_w._remove(Vector2i(3, 9))
	assert_int(_w._left("jar")).is_equal(1)


func test_a_find_is_one_of_three_and_waits_until_it_is_taken() -> void:
	_w._choose("find", "")
	var finds: Array = _w._finds
	assert_int(finds.size()).is_equal(3)
	_w._choose("", "")
	_w._choose("find", "")
	assert_bool(is_same(_w._finds, finds)).is_true()
	_w._take_find({kind = "spring", n = WATER})
	assert_array([_w._springs.size(), _w._finds.size()]).is_equal([1, 0])
	_w._choose("qi", "")
	_w._qi_hand = _w._springs[0]
	_w._lay(Vector2i(10, 9))
	assert_array([_w._springs.size(), _w._thing_at(Vector2i(10, 9)).element]).is_equal([0, WATER])
	_w._take_find({kind = "strength"})
	(_w._offers_box.get_children().filter(func(b: Node) -> bool: return not b.is_queued_for_deletion())[0] as Button).pressed.emit()
	assert_int(_w._heart().strength).is_equal(InnerFengShui.HEART + InnerFengShui.MORE)
	_w._remove(Vector2i(10, 9))
	assert_int(_w._springs.size()).is_equal(1)
	var often := {}
	for i in 400:
		for find: Dictionary in InnerFengShui.finds(_w._rng):
			often[find.kind] = often.get(find.kind, 0) + 1
	assert_bool(often.spring < often.strength and often.spring < often.piece and often.spring < often.relic).is_true()


func test_catch_up_needs_a_positive_home_and_leaves_every_choice_open() -> void:
	_piece(QiVeinRules.LANTERN + FIRE, Vector2i(4, 5))
	var h := _home(Vector2i(6, 3), _wishes("strong", "home"))
	var far := _home(Vector2i(16, 8))
	h.own.rank = 0
	far.own.rank = 0
	_choose(h, InnerWorld.CATCH_UP)
	assert_int(h.own.rank).is_equal(0)
	for stage in 3:
		_w._tamer.rank = (stage + 1) * NxContent.TAMER_STEPS - 1
		var target := (stage + 1) * 3 - 1
		assert_str(_w._catch_up_text()).is_equal("Catch up to %s · %d" % [NxContent.STAGES[stage], target])
		_choose(h, InnerWorld.CATCH_UP)
		assert_array([h.own.rank, h.own.choices.size(), Growth.left(h.own)]).is_equal([target, 0, target])
		assert_bool(_w._learns(h)).is_false()
	_choose(far, InnerWorld.CATCH_UP)
	assert_int(far.own.rank).is_equal(0)


func test_a_lost_pavilion_rise_asks_before_trimming_the_tamer() -> void:
	_piece(QiVeinRules.LANTERN + 7, Vector2i(4, 5))
	var b := _w._put({id = "pavilion", wishes = [{good = true, kind = "element", id = "shadow"}, {good = true, kind = "strong", id = ""},
			{good = false, kind = "home", id = ""}]}, Vector2i(6, 3))
	_w._save()
	var g := _w._tamer
	var fits := _w._fits_for(g)
	assert_int(fits.harmony).is_equal(2)
	Growth.learn_skill(g, &"nudge", fits)
	Growth.learn_skill(g, &"raise_rock", fits)
	Growth.learn(g, NxContent.tamer_nodes().filter(func(n: Dictionary) -> bool: return n.id == "p_first")[0], fits)
	_w._save()
	assert_int(Growth.spent(g)).is_equal(3)
	_move(b, Vector2i(15, 10))
	assert_int(_questions().size()).is_equal(1)
	_questions()[0].confirmed.emit()
	assert_int(Growth.spent(g)).is_equal(2)
	assert_int(Growth.left(g)).is_equal(0)


func test_two_homes_with_somebody_at_a_pagoda_hatch_one_with_a_tree_of_its_own() -> void:
	var a := _home(Vector2i(6, 1), _wishes(), &"ashtiger")
	var b := _w._put({id = "home"}, Vector2i(10, 1))
	_w._put({id = "pagoda"}, Vector2i(8, 1))
	assert_bool(_w._can_hatch(a)).is_false()
	_w._settle(b, Growth.fresh(&"ashtiger", _w._rng))
	assert_bool(_w._can_hatch(a) and _w._can_hatch(b)).is_true()
	_choose(a, InnerWorld.HATCH)
	var child := _w._pasture[0]
	assert_array([child.species, child.rank, child.tree.size(), child.choices.size()]).is_equal([&"ashtiger", 0, 12, 0])


## The real saving and loading, in a file of the test's own.
func test_a_kept_world_is_read_back_as_it_was() -> void:
	var bare := _w._state()
	var h := _home(Vector2i(6, 1))
	Growth.follow(h.own, 0)
	Growth.change_build(h.own)
	Growth.tree_take(h.own, h.own.tree[0].entries[1])
	h.own.heart = true
	_w._send_away(_home(Vector2i(12, 1), _wishes(), &"stoneward"))
	_w._put({id = "pavilion"}, Vector2i(9, 7))
	_w._put(_w._new_spring(EARTH, 2), Vector2i(15, 7))
	_piece(QiVeinRules.BEND, Vector2i(6, 5), 3)
	_w._springs.append(_w._new_spring(WATER))
	_w._lay_fence(Vector2i(9, 2), true, true)
	_w._tamer.rank = 5
	Growth.learn_skill(_w._tamer, &"nudge")
	_w._choose("find", "")
	_w._turn(_w._heart())
	var kept := _w._state()
	assert_array([kept.version, kept.things.size(), kept.springs.size(), kept.fences.size(), kept.pasture.size()]).is_equal([1, 6, 1, 1, 1])
	var path := _file()
	_w._write(path)
	_w._lay_state(bare)
	assert_bool(_w._state() == kept).is_false()
	assert_bool(_w._load(path, "user://none.cfg")).is_true()
	assert_bool(_w._state() == kept).is_true()
	DirAccess.remove_absolute(path)


## A world of the build before: grounds and what stood stay, the blueprints keep their Element, every monster gets a home
## of its own on its old patch or goes to the pasture; the old file stays as it is.
func test_the_world_of_the_build_before_is_taken_over() -> void:
	var grounds := {}
	for y in 12:
		for x in 20:
			grounds[Vector2i(x, y)] = "forest" if y > 8 else "garden"
	var squares: Array = []
	for x in 8:
		squares.append(Vector2i(x, 10))
		squares.append(Vector2i(x, 11))
	var narrow: Array = range(8).map(func(x: int) -> Vector2i: return Vector2i(x + 10, 11))
	var old := [{good = true, kind = "zone", id = "shadow"}, {good = true, kind = "ground", id = "moss"}, {good = false, kind = "thing", id = "stele"}]
	var timeless := [{good = true, kind = "zone", id = "time"}, {good = true, kind = "ground", id = "moss"}, {good = false, kind = "thing", id = "stele"}]
	var emberfang := {species = &"emberfang", talent = 3, rank = 6, nodes = {"stat_hp_1": ""}, carried = [&"blaze"]}
	var path := _file()
	_write(path, {version = 6, grounds = grounds, homes = [{squares = squares}, {squares = narrow}],
			arrays = [{zone = "fire", rect = Rect2i(12, 0, 4, 4), grade = 2}], landmarks = [{kin = "kin_beast", at = Vector2i(0, 10)}],
			monsters = [[emberfang, Growth.fresh(&"ashtiger", _w._rng, 3)], [Growth.fresh(&"stoneward", _w._rng)]],
			pasture = [{species = &"stoneward", rank = 15, talent = 1}, {species = &"nobody", rank = 1}],
			tamer = {tamer = true, skills = [], rank = 7, nodes = {}, bonds = {}, carried = []},
			buildings = [{id = "heart", at = Vector2i(5, 3), wishes = []}, {id = "pavilion", at = Vector2i(10, 2), wishes = old},
					{id = "jar", at = Vector2i(0, 0), wishes = []}, {id = "stele", at = Vector2i(1, 0), wishes = []}],
			blueprints = {"lotus_pool": [timeless]}, fences = [{at = Vector2i(3, 3), flat = true}]})
	var text := FileAccess.get_file_as_string(path)
	assert_bool(_w._load("user://none.cfg", path)).is_true()
	assert_array([_w._homes().size(), _w._homes()[0].own.species, _w._homes()[1].own.species]).is_equal([2, &"emberfang", &"ashtiger"])
	assert_array([_w._homes()[0].own.rank, _w._homes()[0].own.tree.size()]).is_equal([6, 12])
	for h in _w._homes():
		assert_bool(squares.has(h.at)).is_true()
	assert_array(_w._pasture.map(func(g: Dictionary) -> int: return g.rank)).is_equal([12, 0])
	assert_that(_w._heart().at).is_equal(Vector2i(5, 3))
	assert_str(_w._thing_at(Vector2i(10, 2)).wishes[0].id).is_equal("shadow")
	assert_int(QiVeinRules.ELEMENTS.find(_w._hand.lotus_pool[0][0].id.capitalize())).is_greater_equal(0)
	assert_array([_w._thing_at(Vector2i(0, 0)).id, _w._thing_at(Vector2i(1, 0)).id, _w._left("jar"), _w._fences.size(), _w._tamer.rank]).is_equal(["jar", "stele", 0, 1, 7])
	assert_array([_w._left(QiVeinRules.FORK), _w._left(QiVeinRules.LANTERN + FIRE)]).is_equal([1, 1])
	assert_str(FileAccess.get_file_as_string(path)).is_equal(text)
	DirAccess.remove_absolute(path)


func test_a_file_of_another_version_is_not_read() -> void:
	var before := _w._state()
	var path := _file()
	for version in [2, 5]:
		_write(path, {version = version, grounds = {Vector2i.ZERO: "garden"}})
		assert_bool(_w._load(path, path)).is_false()
		assert_bool(_w._state() == before).is_true()
	DirAccess.remove_absolute(path)


func test_a_random_world_has_veins_springs_and_homes() -> void:
	_lay_bare()
	InnerWorldGenerator.fill(_w, 7)
	assert_int(_w._homes().size()).is_greater(3)
	assert_int(_w._look().board.sources.size()).is_equal(3)
	assert_bool(_w._homes().any(func(h: Dictionary) -> bool: return _state_of(h).met[0])).is_true()
