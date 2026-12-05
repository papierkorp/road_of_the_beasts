class_name NxSpecies
extends Resource
## A species of the new battle draft (docs/battle_next.md §6): a small body, an aura, two skills from the start
## and a tree of its own. The trees named in `trees` (data/next_trees) are shared between species.

@export var id: StringName
@export var display_name := ""
## Look only, no rule: the body `MonsterBody` builds for it (a Kin of `MonsterDef.Kin`, one of its bodies) and its colour.
@export var look_kin := 0
@export var look_body := "auto"
@export var look_color := Color(0.6, 0.6, 0.6)
@export var hp := 5
@export var ap := 3
@export var tempo := 3
## An aura of `NxContent.AURAS`.
@export var aura: StringName
@export var skills: Array[StringName] = []
## The skill no other species learns: one of `skills`, or learned by a node of its own.
@export var signature: StringName
@export var trees: Array[StringName] = []
## The nodes of its own tree: {id, name, needs, effect, target, value}.
@export var nodes: Array[Dictionary] = []
