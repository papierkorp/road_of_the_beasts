class_name NxSpecies
extends Resource
## A monster of the battle (docs/monsters.md): a member of one Kin and of one Element, with stats to start with,
## one aura of its Element and a skill of its own, the only one it starts with: a push or a pull at once with one
## thing of its own. Its branches are those of its Kin and its Element and the small one of its own skill.

@export var id: StringName
@export var display_name := ""
## Look only, no rule: the body `MonsterBody` builds for it (a Kin of `MonsterBody.Kin`, one of its bodies) and its colour.
@export var look_kin := 0
@export var look_body := "auto"
@export var look_color := Color(0.6, 0.6, 0.6)
@export var hp := 5
@export var ap := 3
@export var tempo := 3
## An aura of `NxContent.AURAS`: one of the two of its Element.
@export var aura: StringName
## Its Kin branch and its Element branch (`data/trees/kin_*`, `elem_*`).
@export var kin: StringName
@export var element: StringName
## The skill no other monster has: it knows it from the start and always carries it.
@export var signature: StringName
## What it alone gets at Immortal: {name, effect, value}. `learn`: a strong skill of its own (value: its id) ·
## `trait`: a passive (value: one of `NxContent.TRAITS`) · any other effect: a change to its own skill.
@export var mastery: Dictionary = {}


## The skills it knows from the start: its own.
var skills: Array[StringName]:
	get:
		return [signature]


## Its Kin branch and its Element branch.
var trees: Array[StringName]:
	get:
		return [kin, element]
