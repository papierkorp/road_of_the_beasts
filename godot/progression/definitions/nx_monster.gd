class_name NxMonster
extends Resource
## A monster of the battle (docs/battle/monsters.md): a member of one Kin and of one Element, with
## a skill of its own: an attack, a trick or something it always has. Its
## branches are those of its Kin and its Element and the small one of its own skill.

@export var id: StringName
@export var display_name := ""
## Look only, no rule: the body `MonsterBody` builds for it (a Kin of `MonsterBody.Kin`, one of its bodies) and its colour.
@export var look_kin := 0
@export var look_body := "auto"
@export var look_color := Color(0.6, 0.6, 0.6)
## Its Kin branch and its Element branch, empty for the Void (`data/trees/kin_*`, `elem_*`).
@export var kin: StringName
@export var element: StringName
## The skill no other monster has in full: it knows it from the start and always carries it.
@export var signature: StringName
## Which two nodes for its Copies it has in its own branch, one of `NxContent.COMPANIES`: `pair`, as nearly every monster · `loner` · `flock`.
## A word for sorting, no rule: every monster starts alike.
@export var company: StringName = &"pair"
## The masteries it alone can take at Immortal, two: {name, effect, value} each. `trait`: a passive (value: one of
## `BattleTerms.TRAITS`) · any other effect: a change to its own skill, to a stat or to its Statue · `more`: what it does
## besides, {effect, value} each.
@export var masteries: Array[Dictionary] = []


## Its Kin branch and its Element branch.
var trees: Array[StringName]:
	get:
		return [kin, element] if element != &"" else [kin]
