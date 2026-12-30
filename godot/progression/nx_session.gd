class_name NxSession
extends RefCounted
## What the player brings along: the team, the tamer, the example team of the overworld; and the one who sends them
## into a battle. It builds the fighters (`NxBuild`), fills the `BattleSetup` and says what follows; the battle knows
## none of this.

const SETUP_SCENE := "res://progression/screens/setup/setup.tscn"
const MAX_TEAM := 3

## The player's team and tamer (`Growth`: one who grows).
static var team: Array[Dictionary] = []
static var tamer := {}
## Monsters of the player in a battle, 1 to 3, and of the other side.
static var team_size := 3
static var foe_size := 3
## The rank of the team as the setup sets it, and of the monsters drawn for the other side (`Growth.stage`).
static var monster_rank := Growth.max_rank()
## So many fallen Statues lose a side the battle, 0: all of them (`BattleSetup.fallen_lose`); a switch of the setup, to try
## it out.
static var fallen_lose := 2
## Both sides are played at this device.
static var hotseat := false
## Whether the last battle against a wild monster was won.
static var won := false
## The monsters the tamer of the overworld walks with: an example team drawn once (`example_party`), kept while the
## game runs.
static var party: Array[Dictionary] = []
## The species of the example team, drafts.
const PARTY_SPECIES: Array[StringName] = [&"cragboar", &"emberfang", &"riverclaw"]


static func _dice() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return rng


## Monsters at random for a battle, each another: of those whose ways to play are written down (`NxMonster.ways`).
static func _drawn(count: int, rank: int, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ids := NxContent.drawn_ids()
	for i in count:
		out.append(Growth.random_monster(ids.pop_at(rng.randi_range(0, ids.size() - 1)), rank, rng))
	return out


## Draws everything of the player at random, at `rank` for the monsters and the same stage for the tamer (a rank at random with -1): three
## monsters, each going one of its ways, and a tamer with skills, upgrades and passives.
static func randomize_all(rank := -1) -> void:
	var rng := _dice()
	if rank < 0:
		rank = rng.randi_range(0, Growth.max_rank())
	monster_rank = rank
	team = _drawn(MAX_TEAM, rank, rng)
	tamer = Growth.random_tamer(Growth.tamer_rank(rank), rng, true)


## Fills up what is missing: a team drawn at random, a tamer.
static func complete() -> void:
	if team.is_empty():
		team = _drawn(MAX_TEAM, monster_rank, _dice())
	if tamer.is_empty():
		tamer = Growth.fresh_tamer(Growth.tamer_rank(monster_rank))


## The example team of the overworld, drawn at the rank of a battle the first time it is asked for.
static func example_party() -> Array[Dictionary]:
	if party.is_empty():
		var rng := _dice()
		for id in PARTY_SPECIES:
			if NxContent.species(id) != null:
				party.append(Growth.random_monster(id, monster_rank, rng))
	return party


# ---------------------------------------------------------------- into a battle

## Try the actual home builds without changing the setup team or spending anything.
static func spar(tree: SceneTree, residents: Array, owner: Dictionary, from: String) -> void:
	if residents.is_empty() or residents.size() > MAX_TEAM:
		return
	var rng := _dice()
	var s := BattleSetup.new()
	var ids := NxContent.drawn_ids()
	for g: Dictionary in residents:
		s.teams[0].append(NxBuild.monster(g))
		var foe := Growth.random_monster(ids.pop_at(rng.randi_range(0, ids.size() - 1)), g.rank, rng)
		s.teams[1].append(NxBuild.monster(foe))
	s.tamers.assign([NxBuild.tamer(owner), NxBuild.tamer(Growth.random_tamer(owner.rank, rng))])
	s.fallen_lose = 2 if residents.size() == MAX_TEAM else 0
	s.way("Return home", func(t: SceneTree, _r: Dictionary) -> void: t.change_scene_to_file(from))
	s.open(tree)

## The team against monsters and a tamer drawn at random, at their ranks. `auto`: the AI plays both sides.
static func start(tree: SceneTree, auto := false) -> void:
	complete()
	var rng := _dice()
	var s := BattleSetup.new()
	for g in team.slice(0, team_size):
		s.teams[0].append(NxBuild.monster(g))
	for g in _drawn(foe_size, monster_rank, rng):
		s.teams[1].append(NxBuild.monster(g))
	s.tamers.assign([NxBuild.tamer(tamer), NxBuild.tamer(Growth.random_tamer(tamer.rank, rng))])
	s.human.assign([not auto, hotseat and not auto])
	s.fallen_lose = fallen_lose if team_size == MAX_TEAM and foe_size == MAX_TEAM else 0
	if not auto:
		s.way("Change the team", func(t: SceneTree, _r: Dictionary) -> void: t.change_scene_to_file(SETUP_SCENE), true, false)
	s.way("Start again", func(t: SceneTree, _r: Dictionary) -> void: start(t, auto), true, false)
	s.way("Again", func(t: SceneTree, _r: Dictionary) -> void: start(t, auto), false)
	if auto:
		s.way("Another random battle", func(t: SceneTree, _r: Dictionary) -> void:
			randomize_all()
			start(t, true), false)
		s.way("Menu", func(t: SceneTree, _r: Dictionary) -> void: PauseMenu.to_main_menu(t), false)
	else:
		s.way("Change the team", func(t: SceneTree, _r: Dictionary) -> void: t.change_scene_to_file(SETUP_SCENE), false)
	s.open(tree)


## The show board: every species can be set, with slots filled at random and every skill it knows.
static func show_board(tree: SceneTree) -> void:
	complete()
	var rng := _dice()
	var s := BattleSetup.new()
	s.showcase = true
	s.human.assign([true, true])
	s.tamers.assign([NxBuild.tamer(tamer), NxBuild.tamer(Growth.random_tamer(tamer.rank, rng))])
	for id in NxContent.species_ids():
		s.bench.append([NxContent.species(id).display_name, func() -> NxUnit:
			return NxBuild.monster(Growth.random_monster(id, monster_rank, rng), true)])
	s.way("Change the team", func(t: SceneTree, _r: Dictionary) -> void: t.change_scene_to_file(SETUP_SCENE))
	s.way("Start again", func(t: SceneTree, _r: Dictionary) -> void: show_board(t))
	s.open(tree)


## A battle against a wild monster of `species`, alone and without a tamer, met in the scene `from`, to which it
## returns: the example team against it, with the player's tamer, drawn at random when there is none yet.
static func start_wild(tree: SceneTree, species: StringName, from: String) -> void:
	won = false
	var rng := _dice()
	if tamer.is_empty():
		tamer = Growth.random_tamer(Growth.tamer_rank(monster_rank), rng, true)
	var s := BattleSetup.new()
	s.wild = true
	for g in example_party():
		s.teams[0].append(NxBuild.monster(g))
	s.teams[1].append(NxBuild.monster(Growth.random_monster(species, monster_rank, rng)))
	s.tamers[0] = NxBuild.tamer(tamer)
	var back := func(t: SceneTree, r: Dictionary) -> void:
		won = r.winner == 0
		t.change_scene_to_file(from)
	s.way("Flee", back, true, false)
	s.way("Back", back, false)
	s.open(tree)
