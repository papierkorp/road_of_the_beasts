class_name NxTree
extends Resource
## A branch several monsters share (docs/battle/monsters.md). A Kin branch (`kin_*`) names a passive, its skills and
## its masteries; an Element branch (`elem_*`) its skills and what it gives the Statue; their nodes are made from
## these by `NxContent.tree_nodes`. A stat branch (`nature_*`) names its one or two strengths and its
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
## Stat branch: the two stats that are cheap and go far (`NxContent.STATS`).
@export var strengths: Array[StringName] = []
## Element: what its Statue does, taken as a node at Foundation (a trait of `BattleTerms.TRAITS`); empty: nothing.
@export var statue_trait: StringName
## Element: the two paths of the Statue its monsters can walk (`path` of the nodes in `data/trees/statue.tres`).
@export var statue_paths: Array[StringName] = []
## Kin: the skill known from the start, that of Foundation, that of Core (its special one). Element: its announced attack,
## known from the start and always carried, the skill of Qi Gathering, that of Core. Special pool: the own skills it holds.
@export var skills: Array[StringName] = []
## Kin, stat branch: traits of which a monster takes one, at Immortal or, of a stat branch, at Core.
@export var masteries: Array[StringName] = []
## {id, name, needs, effect, target, value, tier}: `tier` is the stage that opens the node.
@export var nodes: Array[Dictionary] = []
