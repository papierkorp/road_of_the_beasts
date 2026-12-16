class_name NxSpecies
extends Resource
## A monster of the battle (docs/battle/monsters.md): a member of one Kin and of one Element, with stats to start with
## and a skill of its own, the only one it starts with: an announced attack with one thing of its own. Its
## branches are those of its Kin and its Element and the small one of its own skill.

@export var id: StringName
@export var display_name := ""
## Look only, no rule: the body `MonsterBody` builds for it (a Kin of `MonsterBody.Kin`, one of its bodies) and its colour.
@export var look_kin := 0
@export var look_body := "auto"
@export var look_color := Color(0.6, 0.6, 0.6)
## Look only: what its model strikes with in place of its clip (`MonsterBody.STRIKES`: `tongue`), or nothing.
@export var look_strike := ""
@export var hp := 5
@export var ap := 3
@export var tempo := 3
## Its Kin branch and its Element branch (`data/trees/kin_*`, `elem_*`).
@export var kin: StringName
@export var element: StringName
## The skill no other monster has: it knows it from the start and always carries it.
@export var signature: StringName
## What it alone gets at Immortal, one of these: {name, effect, value} each. `learn`: a strong skill of its own
## (value: its id) · `trait`: a passive (value: one of `NxContent.TRAITS`) · any other effect: a change to its own skill.
@export var masteries: Array[Dictionary] = []


## The skills it knows from the start and always carries: its own.
var skills: Array[StringName]:
	get:
		return [signature]


## Its Kin branch and its Element branch.
var trees: Array[StringName]:
	get:
		return [kin, element]
