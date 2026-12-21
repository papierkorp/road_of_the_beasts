class_name NxSession
extends RefCounted
## What the setup screen of the battle hands to its battle screen.

## The player's team: {species: StringName, nature: StringName (its stat branch), blueprint: StringName (its stat
## blueprint), specials: Array of node ids of the pool (its special branch), nodes: Array of node ids taken,
## carried: Array of skill ids it takes into a battle}.
static var team: Array[Dictionary] = []
## Monsters of the player in a battle, 1 to 3, and of the other side.
static var team_size := 3
static var foe_size := 3
## The rank of every monster of both sides (stage and step, `NxBuild.tamer_stage`): its rises and its stage.
static var monster_rank := 5
## Both sides are played at this device.
static var hotseat := false
## The AI plays both sides: a battle to watch.
static var auto := false
## The player's tamer: its rank (stage and step, `NxBuild.tamer_stage`), the skills it learned, which of them it
## carries, and the upgrades taken.
static var tamer_rank := 5
static var tamer_skills: Array = []
static var tamer_carried: Array = []
static var tamer_nodes: Array = []
## The show board instead of a battle: a board set by hand, on which nothing ends the battle (`NxBattleScreen`).
static var showcase := false
## A battle against a wild monster met in the overworld: its species, alone on the other side and without a tamer;
## empty in every other battle. `back` is the scene the battle returns to, `won` whether the player won it.
static var wild: StringName = &""
static var back := ""
static var won := false
## The monsters the tamer of the overworld walks with: an example team drawn once (`example_party`), kept while the
## game runs.
static var party: Array[Dictionary] = []
## The species of the example team, drafts.
const PARTY_SPECIES: Array[StringName] = [&"cragboar", &"emberfang", &"riverclaw"]


## Draws everything a battle needs at random, at `rank` for monsters and tamer (a rank at random with -1): three
## monsters with their branches, nodes and carried skills, and a tamer with skills, upgrades and passives.
static func randomize_all(rank := -1) -> void:
	wild = &""
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	if rank < 0:
		rank = rng.randi_range(0, NxBuild.tamer_max_rank())
	monster_rank = rank
	tamer_rank = rank
	var ids := NxContent.species_ids()
	team.clear()
	for i in 3:
		team.append(NxBuild.random_monster(NxContent.species(ids[rng.randi_range(0, ids.size() - 1)]), rank, rng))
	var t := NxBuild.random_tamer_choice(rank, rng, true)
	tamer_skills = t.skills
	tamer_carried = t.carried
	tamer_nodes = t.nodes


## The example team of the overworld, drawn at the rank of a battle the first time it is asked for.
static func example_party() -> Array[Dictionary]:
	if party.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		for id in PARTY_SPECIES:
			if NxContent.species(id) != null:
				party.append(NxBuild.random_monster(NxContent.species(id), monster_rank, rng))
	return party


## Sets up the battle against a wild monster of `species`, met in the scene `from`: the example team against it
## alone, the player's tamer drawn at random as in a random battle once and then kept.
static func start_wild(species: StringName, from: String) -> void:
	team.assign(example_party().duplicate(true))
	team_size = team.size()
	foe_size = 1
	wild = species
	back = from
	won = false
	hotseat = false
	auto = false
	showcase = false
	if tamer_carried.is_empty() and tamer_nodes.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var t := NxBuild.random_tamer_choice(tamer_rank, rng, true)
		tamer_skills = t.skills
		tamer_carried = t.carried
		tamer_nodes = t.nodes
