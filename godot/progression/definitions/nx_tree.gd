class_name NxTree
extends Resource
## A branch several monsters share (docs/battle/monsters.md). A Kin branch (`kin_*`) names a passive, its skills and
## its masteries; an Element branch (`elem_*`) its skills and what it gives the Statue; their nodes are made from
## these by `NxContent.tree_nodes`. A stat branch (`nature_*`) names its two strengths and its
## masteries, and `NxContent.stat_nodes` makes its nodes. The special pool, the tamer's tree and the list of
## Statue nodes (`statue`) list their nodes.

@export var id: StringName
@export var display_name := ""
## Kin and Element: what sets it apart, in a sentence or two for the overview.
@export var special := ""
## Kin: the passive of every member (a trait of `BattleTerms.TRAITS`); empty: none.
@export var passive: StringName
## Kin: its members have no Element, its skills are in nobody else's special pool, and it gives the Statue what an Element
## gives it otherwise (the Void).
@export var apart := false
## Kin: what the passive costs, if not the price of a passive (0).
@export var passive_price := 0
## Element: what it adds to the skills at once of the Kin, a node at Foundation (a trait of `BattleTerms.TRAITS`).
@export var imprint: StringName
## Stat branch: the two stats that are cheap and go far (`NxContent.STATS`).
@export var strengths: Array[StringName] = []
## Element: what its Statue does, taken as a node at Foundation (a trait of `BattleTerms.TRAITS`); empty: nothing.
@export var statue_trait: StringName
## Element: the two paths of the Statue its monsters can walk (`path` of the nodes in `data/trees/statue.tres`).
@export var statue_paths: Array[StringName] = []
## Kin: the skill of Qi Gathering and that of Foundation. Element: the skill of Qi Gathering, its announced attack (Foundation), that of Core.
@export var skills: Array[StringName] = []
## Kin, stat branch: traits of which a monster takes one at Immortal.
@export var masteries: Array[StringName] = []
## {id, name, needs, effect, target, value, tier}: `tier` is the stage that opens the node; `not_for` in the special
## pool names the Kin and Element branches it shuts out.
@export var nodes: Array[Dictionary] = []
