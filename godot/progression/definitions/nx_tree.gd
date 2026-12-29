class_name NxTree
extends Resource
## A pool several monsters share (docs/battle/monsters.md): what a Kin (`kin_*`) or an Element (`elem_*`) offers for the
## slots of its members. Their nodes are made from it by `NxContent.tree_nodes`. The special pool and the tamer's tree list
## what they hold.

@export var id: StringName
@export var display_name := ""
## Kin and Element: what sets it apart, in a sentence or two for the overview.
@export var special := ""
## Kin: the passive of every member (a trait of `BattleTerms.TRAITS`); empty: none.
@export var passive: StringName
## Kin: its members have no Element, its skills are in nobody else's special pool, and it gives the Statue what an Element
## gives it otherwise (the Void).
@export var apart := false
## Element: what its Statue does, for a slot (a trait of `BattleTerms.TRAITS`); empty: nothing.
@export var statue_trait: StringName
## Kin: the skill known from the start and two for a slot. Element: its announced attack, known from the start and always
## carried, and two for a slot. Special pool: the own skills it holds.
@export var skills: Array[StringName] = []
## Kin and Element: upgrades that belong to no skill, {name, effect, value} each: the player chooses the skill. Those of an
## Element fit every announced attack of the monster, those of a Kin every skill of it that moves someone
## (`NxContent.fits`). `effect`: `damage` · `push` · `wider`: a step larger or a square further · `twist`: what the skill does besides.
@export var upgrades: Array[Dictionary] = []
## The tamer: {id, name, needs, effect, target, value, tier}: `tier` is the stage that opens the node.
@export var nodes: Array[Dictionary] = []
