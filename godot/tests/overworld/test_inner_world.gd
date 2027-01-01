extends GdUnitTestSuite
## Homes, buildings and the qi vein in the inner world, what a positive home opens and what is lost without it, the stock
## and keeping (docs/inner_world/inner_world.md), in the scene itself, on a bare land. A seed is set, so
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


## The wishes of a home: what it likes follows who lives there, `relic` is for the Void alone.
func _wishes(dislike := "piece", relic := "kin_flora") -> Array:
	return [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = relic}, {good = false, kind = dislike, id = ""}]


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
	var h := _home(Vector2i(7, 3), _wishes("home"))                       # its lower edge touches the vein
	assert_array(_state_of(h).met).is_equal([true, false, false])
	_w._put({id = "kin_beast"}, Vector2i(9, 2))                           # beside it by one edge
	assert_array([_state_of(h).met, _state_of(h).mood]).is_equal([[true, true, false], 1])
	_w._put({id = "home"}, Vector2i(5, 2))
	assert_int(_state_of(h).harmony).is_equal(1)
	_move(h, Vector2i(9, 6))                                              # the vein runs into its upper square
	assert_that(h.at).is_equal(Vector2i(9, 5))
	assert_array(_state_of(h).harm).is_not_empty()
	var of_water: StringName = NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).element == &"elem_water")[0]
	var wet := _home(Vector2i(5, 6), _wishes(), of_water)
	assert_int(_w._look().board.homes.size()).is_equal(3)
	assert_array(_state_of(wet).harm).is_equal(["Fire, its opposite, passes beside it"])


func test_homes_of_one_kin_share_its_relic() -> void:
	_w._put({id = "kin_beast"}, Vector2i(9, 7))
	var homes := [Vector2i(7, 7), Vector2i(11, 8), Vector2i(8, 9), Vector2i(10, 9)].map(func(at: Vector2i) -> Dictionary: return _home(at))
	assert_array(homes.map(func(h: Dictionary) -> bool: return _state_of(h).met[1])).is_equal([true, true, true, true])
	_w._settle(homes[0], Growth.fresh(&"stoneward", _w._rng))             # the likes follow who lives there
	assert_array([InnerFengShui.wishes_of(homes[0])[1].id, _state_of(homes[0]).met[1]]).is_equal(["kin_stone", false])
	homes[0].wishes[2] = {good = false, kind = "thing", id = "kin_stone"}   # never likes and dislikes the same
	assert_str(InnerFengShui.wishes_of(homes[0])[2].id).is_equal("kin_aquatic")


func test_an_array_has_the_element_of_the_strongest_vein_in_it() -> void:
	var a := _w._put({id = "array"}, Vector2i(12, 5))                     # the plain vein of the Heart runs through it
	var of := func() -> int: return _w._array_element(a, _w._look())
	assert_int(of.call()).is_equal(QiVeinRules.NONE)
	var fire := _w._put(_w._new_spring(FIRE, 1), Vector2i(14, 7))
	assert_int(of.call()).is_equal(FIRE)
	_w._put(_w._new_spring(EARTH, 1), Vector2i(16, 7))
	assert_int(of.call()).is_equal(QiVeinRules.NONE)                      # two just as strong
	fire.strength += InnerFengShui.MORE
	_w._light_arrays()
	assert_array([of.call(), a.lit]).is_equal([FIRE, FIRE])


func test_all_in_an_array_stands_under_its_element() -> void:
	_w._put(_w._new_spring(FIRE, 0), Vector2i(4, 10))
	var a := _w._put({id = "array"}, Vector2i(5, 6))                      # the vein runs along (5, 10) to (10, 10)
	var h := _home(Vector2i(7, 6))
	assert_array(_state_of(h).met).is_equal([true, false, false])
	var of_water: StringName = NxContent.species_ids().filter(func(id: StringName) -> bool: return NxContent.species(id).element == &"elem_water")[0]
	_w._settle(h, Growth.fresh(of_water, _w._rng))
	assert_array(_state_of(h).harm).is_equal(["it stands in an array of Fire, its opposite"])
	_w._settle(h, Growth.fresh(&"emberfang", _w._rng))
	_w._put({id = "kin_beast"}, Vector2i(7, 8))                           # shared by two homes
	assert_array([h, _home(Vector2i(5, 8), _wishes("foreign"))].map(func(x: Dictionary) -> int: return _state_of(x).mood)).is_equal([1, 1])
	_move(a, Vector2i(17, 3))                                             # away from the vein and the home
	assert_array([a.at, _state_of(h).met[0]]).is_equal([Vector2i(14, 0), false])


func test_an_array_lies_flat_and_keeps_only_its_anchors_and_other_arrays_off() -> void:
	_w._put({id = "array"}, Vector2i(5, 2))
	assert_int(_w._look().vein.cells.size()).is_equal(InnerFengShui.HEART)
	assert_int(_w._solids().size()).is_equal(1)                           # the Heart
	assert_array([_w._finds_room("table", Vector2i(7, 3)), _w._finds_room("table", Vector2i(4, 2)), _w._finds_room("array", Vector2i(10, 4)),
			_w._finds_room("array", Vector2i(11, 2))]).is_equal([true, false, false, true])
	assert_array([_w._thing_at(Vector2i(5, 2)).id, _w._thing_at(Vector2i(7, 3))]).is_equal(["array", {}])


func test_an_empty_home_is_neutral_and_the_void_likes_the_plain_vein_and_the_relic_drawn() -> void:
	var h := _w._put({id = "home", wishes = _wishes("home", "kin_flora")}, Vector2i(3, 3))
	_w._put({id = "kin_flora"}, Vector2i(5, 2))
	assert_array([_state_of(h).met, _state_of(h).mood]).is_equal([[false, false, false], 0])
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
	assert_array(InnerWorld.RELICS.map(func(r: Dictionary) -> Array: return [r.id, r.name])).is_equal(
			QiGardenRules.THINGS.keys().map(func(id: String) -> Array: return [id, QiGardenRules.THINGS[id]]))


func test_a_positive_home_opens_every_home_entry_and_the_second_build() -> void:
	var h := _home(Vector2i(6, 3), _wishes("home"))
	_w._put({id = "kin_beast"}, Vector2i(6, 1))
	var g: Dictionary = h.own
	assert_that(_w._fits_for(g)).is_equal({home = false})
	assert_str(Growth.why_one_build(_w._fits_for(g))).is_equal("needs a positive home")
	_piece(QiVeinRules.LANTERN + FIRE, Vector2i(4, 5))
	assert_that(_w._fits_for(g)).is_equal({home = true})
	assert_str(Growth.why_one_build(_w._fits_for(g))).is_empty()
	_choose_all(g)
	assert_int(g.choices.filter(func(e: Dictionary) -> bool: return e.has("home")).size()).is_equal(4)
	_w._send_away(h)
	assert_that(_w._fits_for(g)).is_equal({home = false})
	g.heart = true
	assert_that(_w._fits_for(g)).is_equal(Growth.HEART_FITS)


# ---------------------------------------------------------------- what is lost without the home

## Chooses all twelve, the ⌂ entries where there are any.
func _choose_all(g: Dictionary) -> void:
	for knot: Dictionary in g.tree:
		var at_home: Array = knot.extra.filter(func(e: Dictionary) -> bool: return e.has("home"))
		Growth.tree_take(g, at_home[0] if not at_home.is_empty() else Growth.tree_options(g, Growth.HEART_FITS)[0], Growth.HEART_FITS)


## A positive home above the vein, whose monster has chosen all twelve there; it counts.
func _good_home(x := 6) -> Dictionary:
	if _w._thing_at(Vector2i(4, 5)).is_empty():
		_piece(QiVeinRules.LANTERN + FIRE, Vector2i(4, 5))
	_w._put({id = "kin_beast"}, Vector2i(x + 2, 3))
	var h := _home(Vector2i(x, 3), _wishes("foreign"))
	assert_int(_state_of(h).mood).is_equal(1)
	_choose_all(h.own)
	_w._save()
	return h


func _answer(text: String) -> void:
	var ask: ConfirmationDialog = _questions()[0]
	var row := ask.get_ok_button().get_parent()
	for b: Node in row.get_children():
		if b is Button and b.text == text:
			b.pressed.emit()
			return
	fail("no answer " + text)


func test_a_lost_home_counts_when_the_build_view_is_left() -> void:
	var h := _good_home()
	var g: Dictionary = h.own
	Growth.change_build(g)
	Growth.tree_take(g, g.tree[0].entries[0])
	_w._save()
	_w._show_view(true)
	_move(h, Vector2i(15, 10))
	assert_array([_questions().size(), g.choices.size(), _w._risks().size()]).is_equal([0, 1, 1])
	_w._process(0.0)
	assert_str(_w._danger.text).is_equal("In danger: 1")
	_w._show_view(false)
	assert_int(_questions().size()).is_equal(1)
	assert_str(_questions()[0].dialog_text).contains("%s (13)" % Growth.name_of(g))
	_answer("Keep building")
	assert_array([_w._building, _questions().size(), g.other.choices.size()]).is_equal([true, 0, 12])
	_w._show_view(false)
	_answer("Go on")
	assert_array([_w._building, g.choices, g.has("other"), g.rank, Growth.left(g)]).is_equal([false, [], false, 12, 12])
	assert_str(Growth.why_one_build(_w._fits_for(g))).is_not_empty()
	_w._show_view(true)
	_w._show_view(false)
	assert_int(_questions().size()).is_equal(0)


func test_the_changes_can_be_taken_back_to_where_building_began() -> void:
	var h := _good_home()
	var kept := _w._state()
	_w._show_view(true)
	_move(h, Vector2i(15, 10))
	_w._put({id = "table"}, Vector2i(10, 9))
	_w._save()
	_w._send_away(h)
	_w._save()
	_w._show_view(false)
	_answer("Take all changes back")
	assert_bool(_w._state() == kept).is_true()
	assert_array([_w._building, _w._risks().size(), _w._homes()[0].own.choices.size()]).is_equal([false, 0, 12])
	assert_that(_w._fits_for(_w._homes()[0].own)).is_equal({home = true})


func test_moving_freely_and_back_or_to_another_positive_home_costs_nothing() -> void:
	var a := _good_home()
	var g: Dictionary = a.own
	_w._show_view(true)
	_move(a, Vector2i(15, 10))
	_move(a, Vector2i(6, 4))                                              # back
	assert_that(a.at).is_equal(Vector2i(6, 3))
	_w._put({id = "kin_beast"}, Vector2i(8, 6))
	var b := _w._put({id = "home", wishes = _wishes("foreign")}, Vector2i(6, 6))
	_choose(b, InnerWorld.FROM_HOME)
	assert_bool(is_same(b.own, g)).is_true()
	_w._show_view(false)
	assert_array([_questions().size(), _w._building, g.choices.size()]).is_equal([0, false, 12])


func test_heart_and_positive_home_follow_each_other_freely() -> void:
	var h := _good_home()
	var g: Dictionary = h.own
	_w._show_view(true)                                                   # from the home to the Heart
	g.heart = true
	_w._save()
	_choose(h, InnerWorld.SEND_AWAY)
	_w._show_view(false)
	assert_array([_questions().size(), g.choices.size()]).is_equal([0, 12])
	_w._show_view(true)                                                   # and back, released first
	g.erase("heart")
	_w._save()
	assert_int(_w._risks().size()).is_equal(1)
	_choose(h, InnerWorld.FROM_PASTURE)
	_w._show_view(false)
	assert_array([_questions().size(), g.choices.size()]).is_equal([0, 12])


func test_a_release_from_the_heart_asks_at_once_outside_the_build_view() -> void:
	var g := Growth.fresh(&"emberfang", _w._rng, 12)
	g.heart = true
	_w._pasture.append(g)
	_choose_all(g)
	_w._save()
	g.erase("heart")
	_w._save()
	_answer("Undo")
	g = _w._pasture[0]
	assert_array([g.heart, g.choices.size(), _questions().size()]).is_equal([true, 12, 0])
	g.erase("heart")
	_w._save()
	_answer("Go on")
	assert_array([g.choices.size(), g.rank]).is_equal([0, 12])


func test_who_holds_no_home_entry_keeps_its_choices() -> void:
	var h := _home(Vector2i(6, 3))
	Growth.follow(h.own, 0)
	_w._save()
	_w._show_view(true)
	_choose(h, InnerWorld.SEND_AWAY)
	_w._show_view(false)
	assert_array([_questions().size(), _w._pasture[0].choices.size()]).is_equal([0, 12])


## Closed in the middle of building: nothing is lost, and the question still comes, with the way back.
func test_a_world_closed_while_building_is_still_being_built() -> void:
	var h := _good_home()
	var counted := _w._state()
	_w._show_view(true)
	_move(h, Vector2i(15, 10))
	var path := _file()
	_w._write(path)
	assert_bool(_w._load(path)).is_true()
	DirAccess.remove_absolute(path)
	assert_bool(_w._kept == counted).is_true()
	assert_array([_w._homes()[0].at, _w._homes()[0].own.choices.size(), _w._risks().size()]).is_equal([Vector2i(15, 9), 12, 1])
	_w._show_view(false)
	_answer("Take all changes back")
	assert_bool(_w._state() == counted).is_true()
	_w._write(path)                                                       # where nobody is in danger nothing is kept beside it
	assert_bool(InnerWorld._read(path).has("before")).is_false()
	DirAccess.remove_absolute(path)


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


func test_what_acts_on_vein_and_wishes_is_counted() -> void:
	var left := func() -> Array: return [QiVeinRules.BEND, QiVeinRules.FORK, "kin_beast", "array"].map(_w._left)
	assert_array(left.call()).is_equal([1, 0, 0, 1])
	_w._choose("home", "home")
	for i in 3:
		_w._lay(Vector2i(5 + i * 4, 1))
	assert_array([_w._homes().size(), left.call()]).is_equal([3, [2, 1, 0, 1]])
	var wishes: Array = _w._homes()[2].wishes
	assert_bool(_w._remove(Vector2i(13, 1))).is_true()
	assert_array(_w._hand.home[0]).is_equal(wishes)                       # the wishes of a home cannot be drawn anew
	_w._blueprint = 0
	_w._lay(Vector2i(13, 1))
	assert_int(_w._left(QiVeinRules.BEND)).is_equal(2)                    # no more than the most homes ever brought
	_w._settle(_w._homes()[0], Growth.fresh(&"emberfang", _w._rng))      # the first of its Kin and its Element brings them
	_w._settle(_w._homes()[1], Growth.fresh(&"emberfang", _w._rng))
	assert_array([_w._left(QiVeinRules.LANTERN + FIRE), _w._left("kin_beast")]).is_equal([1, 1])
	_w._choose("qi", "")
	for row: Array in [["kin_beast", Vector2i(3, 10), Vector2i(6, 10), Vector2i(3, 10)], ["array", Vector2i(13, 7), Vector2i(7, 7), Vector2i(10, 4)]]:
		_w._qi_hand = {id = row[0]}
		_w._lay(row[1])
		_w._lay(row[2])
		assert_int(_w._left(row[0])).is_equal(0)
		assert_int(_w._things.filter(func(t: Dictionary) -> bool: return t.id == row[0]).size()).is_equal(1)
		_w._remove(row[3])
		assert_int(_w._left(row[0])).is_equal(1)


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
	var h := _home(Vector2i(6, 3), _wishes("home"))
	_w._put({id = "kin_beast"}, Vector2i(6, 1))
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
	_w._show_view(true)
	_move(b, Vector2i(15, 10))
	assert_array([_questions().size(), Growth.spent(g)]).is_equal([0, 3])
	_w._show_view(false)
	assert_int(_questions().size()).is_equal(1)
	assert_str(_questions()[0].dialog_text).contains("loses 1 rise,")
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
	_w._put({id = "array"}, Vector2i(12, 4))
	_piece(QiVeinRules.BEND, Vector2i(6, 5), 3)
	_w._springs.append(_w._new_spring(WATER))
	_w._lay_fence(Vector2i(9, 2), true, true)
	_w._tamer.rank = 5
	Growth.learn_skill(_w._tamer, &"nudge")
	_w._choose("find", "")
	_w._turn(_w._heart())
	var kept := _w._state()
	assert_array([kept.version, kept.things.size(), kept.springs.size(), kept.fences.size(), kept.pasture.size()]).is_equal([InnerWorld.SAVE_VERSION, 7, 1, 1, 1])
	var path := _file()
	_w._write(path)
	_w._lay_state(bare)
	assert_bool(_w._state() == kept).is_false()
	assert_bool(_w._load(path)).is_true()
	assert_bool(_w._state() == kept).is_true()
	DirAccess.remove_absolute(path)


## Of another version, or naming a monster, an entry of a tree or a thing that is not in the game: a new world begins.
func test_what_cannot_be_read_as_it_is_is_not_read() -> void:
	_home(Vector2i(6, 1))
	var kept := _w._state()
	_lay_bare()
	var before := _w._state()
	var path := _file()
	for wrong: Callable in [func(s: Dictionary) -> void: s.version -= 1, func(s: Dictionary) -> void: s.version += 1,
			func(s: Dictionary) -> void: s.things[1].own.species = &"nobody",
			func(s: Dictionary) -> void: s.things[1].own.tree[0].entries[0].node = {id = "x", effect = "learn", target = "nothing"},
			func(s: Dictionary) -> void: s.things.append({id = "nothing", at = Vector2i(9, 9)}),
			func(s: Dictionary) -> void: s.tamer.skills.append(&"nothing")]:
		var s := kept.duplicate(true)
		wrong.call(s)
		_write(path, s)
		assert_bool(_w._load(path)).is_false()
		assert_bool(_w._state() == before).is_true()
	_write(path, kept)
	assert_bool(_w._load(path)).is_true()
	DirAccess.remove_absolute(path)


func test_a_random_world_has_springs_and_a_monster_of_each_talent() -> void:
	for seed_value in 12:
		_lay_bare()
		InnerWorldGenerator.fill(_w, seed_value)
		assert_int(_w._look().board.sources.size()).is_equal(3)
		var own := _w._homes().map(func(h: Dictionary) -> Dictionary: return h.own)
		assert_array(own.slice(0, 3).map(func(g: Dictionary) -> int: return g.talent)).is_equal([1, 2, 3])
		for g: Dictionary in own:
			assert_bool(NxContent.drawn_ids().has(g.species)).is_true()
			assert_int(own.filter(func(o: Dictionary) -> bool: return o.species == g.species).size()).is_equal(1)
