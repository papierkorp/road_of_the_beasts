extends GdUnitTestSuite
## Homes, moving, what a home opens and the question before the tamer loses rises (docs/inner_world/inner_world.md §5), in the scene
## itself, on a bare land. A seed is set, so that the player's own world is neither read nor kept.

const A := Rect2i(0, 0, 4, 2)
const B := Rect2i(0, 6, 4, 2)

var _w: InnerWorld
## The bare land, as it is kept.
var _bare := {}


func before_test() -> void:
	InnerWorld.random_seed = InnerWorldGenerator.SHOWCASE
	_w = load("res://overworld/inner_world/inner_world.tscn").instantiate()
	add_child(_w)
	var grounds := {}
	for y in 12:
		for x in 16:
			var c := Vector2i(x, y)
			grounds[c] = "forest" if A.has_point(c) or B.has_point(c) else "garden"
	_w._lay_state({grounds = grounds, buildings = [{id = "heart", at = Vector2i(12, 8)}]})
	_w._walker.pos = Walker.feet_of(Vector2i(15, 0))
	for home: Rect2i in [A, B]:
		_w._lay_home(home.position, true)
	_w._kept = _w._state()
	_bare = _w._state()


func after_test() -> void:
	remove_child(_w)
	_w.free()
	InnerWorld.random_seed = 0


## A complete monster of Kin Beast and Element Fire in home `i`.
func _live(i: int, species: StringName = &"emberfang") -> Dictionary:
	var g := Growth.fresh(species, _w._rng, 12)
	_w._add_monster(_w._homes[i], g)
	return g


## A zone of Water over `r`, its corners outside the land, where no anchor stands in the way.
func _water(r: Rect2i) -> void:
	var sky := Node2D.new()
	_w.add_child(sky)
	_w._arrays.append({zone = "water", grade = 1, rect = r, nodes = [], sky = sky})


func _questions() -> Array:
	return _w.get_children().filter(func(c: Node) -> bool: return c is ConfirmationDialog and not c.is_queued_for_deletion())


func _building(id: String) -> Dictionary:
	return _w._buildings.filter(func(b: Dictionary) -> bool: return b.id == id)[0]


func _move(thing: Dictionary, to: Vector2i) -> void:
	_w._take_up(thing)
	_w._set_down(to)


func _file() -> String:
	return "user://test_inner_world_%d.cfg" % Time.get_ticks_usec()


func _put(path: String, s: Dictionary) -> void:
	var cfg := ConfigFile.new()
	for key: String in s:
		cfg.set_value("land", key, s[key])
	cfg.save(path)


func test_a_monster_moves_and_keeps_what_it_chose_at_home() -> void:
	var g := _live(0)
	assert_that(_w._fits_for(g)).is_equal({kin = ["ground"], elem = []})
	for knot: Dictionary in g.tree:
		var at_home: Array = knot.extra.filter(func(e: Dictionary) -> bool: return e.get("home") == "kin")
		Growth.tree_take(g, at_home[0] if not at_home.is_empty() else knot.entries[0], _w._fits_for(g))
	assert_int(g.choices.filter(func(e: Dictionary) -> bool: return e.has("home")).size()).is_equal(2)
	_w._choosing = 1
	_w._species_chosen(InnerWorld.FROM_HOME)
	assert_int(_w._home_of(g)).is_equal(1)
	var other := _live(0)                                                # a home for one: the two change places
	_w._choosing = 0
	_w._species_chosen(InnerWorld.FROM_HOME)
	assert_array([_w._home_of(g), _w._home_of(other), _w._pasture.size()]).is_equal([0, 1, 0])
	_w._send_away(_w._homes[0], 0)
	_w._save()
	assert_array(_questions()).is_empty()
	assert_that(_w._fits_for(g)).is_equal({kin = [], elem = []})
	assert_int(g.choices.size()).is_equal(12)
	_w._lay_state(_w._state())
	assert_array(_w._pasture[0].choices).is_equal(g.choices)


func test_ground_landmark_zone_and_grade_open_a_second_build() -> void:
	var g := _live(0)
	_w._lay_landmark("kin_beast", Vector2i(0, 0), true)
	_move(_w._landmarks[0], Vector2i(1, 0))
	assert_array([_w._landmarks.size(), _w._landmarks[0].at]).is_equal([1, Vector2i(1, 0)])
	_water(Rect2i(-1, -1, 10, 8))
	assert_that(_w._fits_for(g)).is_equal({kin = ["ground", "landmark"], elem = []})
	_w._arrays[0].zone = "fire"
	assert_str(Growth.why_one_build(_w._fits_for(g))).is_equal("needs a zone of grade 2 or more")
	_w._arrays[0].grade = 2
	assert_that(_w._fits_for(g)).is_equal(Growth.HEART_FITS)
	assert_str(_w._info_at(Vector2i(3, 0))).contains("⌂ Kin ground ✓ · Element zone ✓")


func test_a_building_moves_with_its_wishes_and_says_that_it_gives_nothing_yet() -> void:
	var g := _live(0)
	for id in InnerWorld.IDLE:
		_w._place_building(id, Vector2i(4, 0), true)
		var wishes: Array = _building(id).wishes
		assert_that(_w._fits_for(g)).is_equal({kin = ["ground"], elem = []})
		assert_str(_w._info_at(Vector2i(4, 0))).contains("gives a monster nothing yet")
		_move(_building(id), Vector2i(0, 2))
		assert_that(_building(id).at).is_equal(Vector2i(0, 2))
		assert_array(_building(id).wishes).is_equal(wishes)
		_move(_building(id), Vector2i(0, 0))                             # a home stands there
		assert_that(_building(id).at).is_equal(Vector2i(0, 2))
		assert_array(_questions()).is_empty()
		_move(_building(id), Vector2i(8, 3))


func test_a_home_is_made_larger_with_its_monster_in_it() -> void:
	_live(0)
	assert_int(_w._larger(_w._homes[0]).size()).is_equal(8)
	for x in 4:
		_w._ground_layer.set_cell(Vector2i(x, 2), 0, _w._ground_layer.get_cell_atlas_coords(Vector2i(0, 0)))
	_w._choosing = 0
	_w._species_chosen(InnerWorld.LARGER)
	assert_int(_w._homes[0].squares.size()).is_equal(12)
	assert_int(_w._homes[0].monsters.size()).is_equal(1)


func test_the_heart_opens_everything_for_one_on_the_pasture() -> void:
	var g := _live(0)
	_w._send_away(_w._homes[0], 0)
	g.heart = true
	assert_that(_w._fits_for(g)).is_equal(Growth.HEART_FITS)


func test_catch_up_needs_a_matching_resident_and_leaves_every_choice_open() -> void:
	var g := _live(0)
	var other := _live(1, &"stoneward")
	g.rank = 0
	other.rank = 0
	_w._choosing = 0
	_w._species_chosen(InnerWorld.CATCH_UP)
	assert_int(g.rank).is_equal(0)
	for stage in 3:
		_w._tamer.rank = (stage + 1) * NxContent.TAMER_STEPS - 1
		var target := (stage + 1) * 3 - 1
		assert_str(_w._info_at(Vector2i(3, 0))).contains("Catch up to %s · %d" % [NxContent.STAGES[stage], target])
		_w._species_chosen(InnerWorld.CATCH_UP)
		assert_array([g.rank, g.choices.size(), Growth.left(g)]).is_equal([target, 0, target])
		assert_array(_w._learners(_w._homes[0])).is_empty()
	_w._choosing = 1
	_w._species_chosen(InnerWorld.CATCH_UP)
	assert_int(other.rank).is_equal(0)
	_water(Rect2i(-1, 5, 6, 4))
	_w._arrays[0].zone = "earth"
	_w._species_chosen(InnerWorld.CATCH_UP)
	assert_int(other.rank).is_equal(8)
	other.rank = 12
	_w._species_chosen(InnerWorld.CATCH_UP)
	assert_int(other.rank).is_equal(12)


func test_a_lost_pavilion_rise_asks_before_trimming_the_tamer() -> void:
	_w._place_building("pavilion", Vector2i(4, 0), true)
	var b := _building("pavilion")
	b.wishes = [{good = true, kind = "ground", id = "forest"}]
	_w._save()
	var g := _w._tamer
	var fits := _w._fits_for(g)
	assert_int(fits.harmony).is_equal(2)
	Growth.learn_skill(g, &"nudge", fits)
	Growth.learn_skill(g, &"raise_rock", fits)
	Growth.learn(g, NxContent.tamer_nodes().filter(func(n: Dictionary) -> bool: return n.id == "p_first")[0], fits)
	_w._save()
	assert_int(Growth.spent(g)).is_equal(3)
	_move(b, Vector2i(8, 3))
	assert_int(_questions().size()).is_equal(1)
	_questions()[0].confirmed.emit()
	assert_int(Growth.spent(g)).is_equal(2)
	assert_int(Growth.left(g)).is_equal(0)


func test_a_pair_beside_a_pagoda_hatches_one_with_a_tree_of_its_own() -> void:
	var h: Dictionary = _w._homes[0]
	h.squares.append_array([Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3)])
	for i in 2:
		_live(0, &"ashtiger")
	assert_bool(_w._can_hatch(h)).is_false()
	_w._place_building("pagoda", Vector2i(4, 0), true)
	assert_bool(_w._can_hatch(h)).is_true()
	_w._choosing = 0
	_w._species_chosen(InnerWorld.HATCH)
	assert_int(h.monsters.size()).is_equal(2)
	var child := _w._pasture[0]
	assert_array([child.species, child.rank, child.tree.size(), child.choices.size()]).is_equal([&"ashtiger", 0, 12, 0])
	_w._lay_state(_w._state())
	assert_array(_w._pasture[0].tree).is_equal(child.tree)


## The real saving and loading, in a file of the test's own.
func test_a_kept_world_is_read_back_as_it_was() -> void:
	var g := _live(0)
	Growth.follow(g, 0)
	Growth.change_build(g)
	Growth.tree_take(g, g.tree[0].entries[1])
	g.heart = true
	_live(1, &"stoneward")
	_w._send_away(_w._homes[1], 0)
	_w._lay_landmark("kin_beast", Vector2i(0, 0), true)
	_w._place_building("pavilion", Vector2i(4, 0), true)
	_w._lay_array("fire", Rect2i(4, 3, 3, 3), true, 2)
	_w._lay_fence(Vector2i(9, 2), true, true)
	_w._tamer.rank = 5
	Growth.learn_skill(_w._tamer, &"nudge")
	_w._save()
	var kept := _w._state()
	assert_array([kept.version, kept.landmarks.size(), kept.arrays.size(), kept.fences.size(), kept.pasture.size()]).is_equal([6, 1, 1, 1, 1])
	var path := _file()
	_w._write(path)
	_w._lay_state(_bare)
	assert_bool(_w._state() == kept).is_false()
	_w._load(path)
	assert_bool(_w._state() == kept).is_true()
	DirAccess.remove_absolute(path)


## The first files of the present version are from before the trees: a monster gets one drawn; its rank (12 at most), its talent
## and the Heart stay, its choices are open. A species that is no more is left out.
func test_a_kept_monster_without_a_tree_gets_one_drawn() -> void:
	var s := _bare.duplicate(true)
	s.tamer = {tamer = true, skills = [], rank = 7, nodes = {}, bonds = {}, carried = []}
	s.pasture = [{species = &"stoneward", rank = 15, talent = 1, nodes = {}, carried = []}, {species = &"nobody", rank = 1}]
	s.monsters = [[{species = &"emberfang", profile = 1, talent = 3, heart = true, specials = [], rank = 6, bonds = {}, carried = [&"blaze"],
			nodes = {"stat_hp_1": "", "learn_maul": ""}, other = {nodes = {}, bonds = {}, carried = []}}], []]
	var path := _file()
	_put(path, s)
	_w._load(path)
	var g: Dictionary = _w._homes[0].monsters[0].own
	assert_array([g.rank, g.talent, g.heart, g.tree.size(), g.choices.size(), g.has("other"), Growth.left(g)]).is_equal([6, 3, true, 12, 0, false, 6])
	assert_int(NxBuild.monster(g).skills.size()).is_equal(2)             # Surge and Strike
	assert_array([_w._pasture.size(), _w._pasture[0].rank, _w._tamer.rank]).is_equal([1, 12, 7])
	DirAccess.remove_absolute(path)


func test_a_file_of_an_older_version_is_not_read_and_stays() -> void:
	var before := _w._state()
	var path := _file()
	for version in [2, 3, 4, 5]:
		_put(path, {version = version, grounds = {Vector2i.ZERO: "garden"}, monsters = ["emberfang"]})
		var text := FileAccess.get_file_as_string(path)
		_w._load(path)
		assert_bool(_w._state() == before).is_true()
		assert_str(FileAccess.get_file_as_string(path)).is_equal(text)
	DirAccess.remove_absolute(path)
	_w._load(path)                                                       # none there
	assert_bool(_w._state() == before).is_true()
