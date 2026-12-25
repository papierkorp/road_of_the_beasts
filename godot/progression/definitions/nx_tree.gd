class_name NxTree
extends Resource
## A branch several monsters share (docs/battle/monsters.md). A Kin branch (`kin_*`) names a passive, its skills and
## its masteries; an Element branch (`elem_*`) its skills and what it gives the Statue; their nodes are made from
## these by `NxContent.tree_nodes`. A stat branch (`nature_*`), the special pool, the tamer's tree and the list of
## Statue nodes (`statue`) list their nodes.

@export var id: StringName
@export var display_name := ""
## Kin and Element: what sets it apart, in a sentence or two for the overview.
@export var special := ""
## Kin: the passive of every member (a trait of `BattleTerms.TRAITS`); empty: none.
@export var passive: StringName
## Element: what its Statue does, taken as a node at Foundation (a trait of `BattleTerms.TRAITS`); empty: nothing.
@export var statue_trait: StringName
## Element: the two paths of the Statue its monsters can walk (`path` of the nodes in `data/trees/statue.tres`).
@export var statue_paths: Array[StringName] = []
## Kin: the skill of Qi Gathering and that of Foundation. Element: the skill of Qi Gathering, its announced attack (Foundation), that of Core.
@export var skills: Array[StringName] = []
## Kin: traits of which a monster takes one at Immortal.
@export var masteries: Array[StringName] = []
## {id, name, needs, effect, target, value, tier}: `tier` is the stage that opens the node; `not_for` in the special
## pool names the Kin and Element branches it shuts out.
@export var nodes: Array[Dictionary] = []
