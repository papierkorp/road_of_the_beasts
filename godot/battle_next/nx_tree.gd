class_name NxTree
extends Resource
## A part of a tree that several species share (docs/battle_next.md §7).

@export var id: StringName
@export var display_name := ""
## {id, name, needs, effect, target, value}; a node of the tamer also has `tier`: the stage that opens it.
@export var nodes: Array[Dictionary] = []
