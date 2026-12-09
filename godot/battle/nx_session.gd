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
## A monster with a painted sheet (`SheetFigure`) is shown from it instead of as its body.
static var painted := true
## The player's tamer: its rank (stage and step, `NxBuild.tamer_stage`), the skills it learned, which of them it
## carries, and the upgrades taken.
static var tamer_rank := 5
static var tamer_skills: Array = []
static var tamer_carried: Array = []
static var tamer_nodes: Array = []
## The battle is fought on the show board: Blocks in every look and the Currents (`NxBattleScreen`).
static var showcase := false
## Working values, the same for every monster of both sides: the Copies it may have at one time, how many stand
## at the start, after how many rounds a missing one comes, the announced attacks its Statue stands.
static var copies := 2
static var copies_start := 1
static var copy_rounds := 2
static var statue_hits := 1


## Draws everything a battle needs at random, at `rank` for monsters and tamer (a rank at random with -1): three
## monsters with their branches, nodes and carried skills, and a tamer with skills, upgrades and passives.
static func randomize_all(rank := -1) -> void:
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
