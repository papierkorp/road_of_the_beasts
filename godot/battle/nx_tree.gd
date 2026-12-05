class_name NxTree
extends Resource
## A branch several monsters share (docs/monsters.md). A Kin branch (`kin_*`) names a passive, two skills and
## three masteries; an Element branch (`elem_*`) two skills and two auras; their nodes are made from these by
## `NxContent.tree_nodes`. A stat branch (`nature_*`), the special pool and the tamer's tree list their nodes.

@export var id: StringName
@export var display_name := ""
## Kin: the passive of every member (a trait of `NxContent.TRAITS`).
@export var passive: StringName
## Kin: the skill of Qi Gathering and that of Foundation. Element: that of Qi Gathering and that of Core.
@export var skills: Array[StringName] = []
## Kin: three traits of which a monster takes one at Immortal.
@export var masteries: Array[StringName] = []
## Element: its two auras; a monster names one.
@export var auras: Array[StringName] = []
## {id, name, needs, effect, target, value, tier}: `tier` is the stage that opens the node; `not_for` in the special
## pool names the Kin and Element branches it shuts out.
@export var nodes: Array[Dictionary] = []
