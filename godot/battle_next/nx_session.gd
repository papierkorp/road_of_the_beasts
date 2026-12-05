class_name NxSession
extends RefCounted
## What the setup screen of the new battle draft hands to its battle screen.

## The player's team: {species: StringName, nature: StringName (its stat branch), blueprint: StringName (its stat
## blueprint), specials: Array of node ids of the pool (its special branch), nodes: Array of node ids taken,
## carried: Array of skill ids it takes into a battle}.
static var team: Array[Dictionary] = []
## The rank of every monster of both sides (stage and step, `NxBuild.tamer_stage`): its rises and its stage.
static var monster_rank := 5
## Both sides are played at this device.
static var hotseat := false
## The board is seen flat from above instead of at an angle.
static var flat := false
## The player's tamer: its rank (stage and step, `NxBuild.tamer_stage`), the skills it learned, which of them it
## carries, and the upgrades taken.
static var tamer_rank := 5
static var tamer_skills: Array = []
static var tamer_carried: Array = []
static var tamer_nodes: Array = []
## The opponents are wild monsters without a tamer: they can be caught on Seal Ground.
static var wild := false
