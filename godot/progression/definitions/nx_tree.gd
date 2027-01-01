class_name NxTree
extends Resource
## A pool several monsters share (docs/battle/monsters.md §3): what a Kin (`kin_*`) or an Element (`elem_*`) offers its members, and what
## anybody can have (`general`). The tamer's tree lists its nodes.

@export var id: StringName
@export var display_name := ""
## What sets it apart, in a sentence.
@export var special := ""
## Kin: its members have no Element (the Void).
@export var apart := false
## The basic skills its members have beside the five of everybody: ids of cards, like `strengthen_hp`.
@export var basics: Array[StringName] = []
## Its marks: {name, on: basic skill, or the id of one card of it → what it does there (`NxMarks.put`), speed: −3 to +3, what it changes on
## the Speed of its monster}.
@export var marks: Array[Dictionary] = []
## Its passives (`BattleTerms.TRAITS`).
@export var passives: Array[StringName] = []
## Its masteries: {name, text} and what it changes on every card of a basic skill (`on`), or {effect, value} (`NxBuild`), or both;
## `more`: what it does besides, {effect, value} each.
@export var masteries: Array[Dictionary] = []
## The tamer: {id, name, needs, effect, target, value, tier}: `tier` is the stage that opens the node.
@export var nodes: Array[Dictionary] = []
