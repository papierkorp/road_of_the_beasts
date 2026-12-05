class_name NxSpecies
extends Resource
## A monster of the battle (docs/monsters.md): a member of one Kin and of one Element, with stats to start with,
## one aura of its Element, a skill of its own and one skill of its Kin or Element it knows from the start. Its
## branches are those of its Kin and its Element and the small one of its own skill.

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
## The first skill of its Kin or of its Element, known from the start.
@export var start_skill: StringName
## What it alone gets at Immortal, a change to its own skill: {name, effect, value}.
@export var mastery: Dictionary = {}


## The skills it knows from the start: its own first.
var skills: Array[StringName]:
	get:
		var out: Array[StringName] = [signature]
		if start_skill != &"":
			out.append(start_skill)
		return out


## Its Kin branch and its Element branch.
var trees: Array[StringName]:
	get:
		return [kin, element]
