class_name NxTree
extends Resource
## A pool several monsters share (docs/battle/monsters.md §3): what a Kin (`kin_*`) or an Element (`elem_*`) offers for the
## trees of its members (`NxBasics`). The tamer's tree lists its nodes.

@export var id: StringName
@export var display_name := ""
## Kin and Element: what sets it apart, in a sentence.
@export var special := ""
## Kin: its members have no Element (the Void).
@export var apart := false
## Its mark, {name, on: basic skill → what it does there (`NxMarks.put`)}; a basic skill that is missing never bears it. This and every other
## upgrade may have a `speed`, −3 to +3: what it changes on the Speed of the monster when it is put on a card.
@export var mark := {}
## The second step of the mark, for cards that bear it: {name, on, speed}.
@export var second := {}
## Its other upgrades, {name, on, speed} each: for most basic skills, or for one alone.
@export var extras: Array[Dictionary] = []
## Skills that are no basic ones: what it lays, or what strengthens its own Copy. They bear no mark and take no upgrades.
@export var cards: Array[StringName] = []
## Its passives (`BattleTerms.TRAITS`).
@export var passives: Array[StringName] = []
## Its masteries: {name, text} and what it changes on every card of a basic skill (`on`), or {effect, value} as in
## `NxMonster.masteries`, or both; needs = "surge": only for who can have a Surge.
@export var masteries: Array[Dictionary] = []
## The tamer: {id, name, needs, effect, target, value, tier}: `tier` is the stage that opens the node.
@export var nodes: Array[Dictionary] = []
