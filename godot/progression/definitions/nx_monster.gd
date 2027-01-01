class_name NxMonster
extends Resource
## A monster of the battle (docs/battle/monsters.md): a member of one Kin and of one Element, often
## with a thing of its own: an attack, a trick or something it always has. Its tree (`NxDrawnTree`) is drawn from the pools of its
## Kin and its Element and its own small one.

@export var id: StringName
@export var display_name := ""
## Look only, no rule: the body `MonsterBody` builds for it (a Kin of `MonsterBody.Kin`, one of its bodies) and its colour.
@export var look_kin := 0
@export var look_body := "auto"
@export var look_color := Color(0.6, 0.6, 0.6)
## Its Kin and its Element, empty for the Void (`data/trees/kin_*`, `elem_*`).
@export var kin: StringName
@export var element: StringName
## Its own thing, which no other monster has: it knows it from the start and always carries it. Empty: it has none.
@export var signature: StringName
## Its Speed, 1 to 100: its own, and nothing but a skill or a mastery changes it.
@export var speed := 45
## The attack every one of its kind begins with, `strike` or `surge`, and whose mark is on it: `kin` or `elem`.
@export var first: StringName = &"strike"
@export var first_mark: StringName = &"kin"
## How often its body knots offer each stat (in the order of `NxStats.FIELDS`); empty: by its Kin and Speed (`NxStats.weights`).
@export var stat_weights: Array[int] = []
## The masteries it alone has, for who has an own thing: the first always stands at its last knot: {name, effect, value} each. `trait`: a passive (value: one of
## `BattleTerms.TRAITS`) · any other effect: a change to its own skill, to a stat or to its Statue · `more`: what it does
## besides, {effect, value} each.
@export var masteries: Array[Dictionary] = []

## Its Kin and its Element.
var trees: Array[StringName]:
	get:
		var out: Array[StringName] = [kin]
		if element != &"":
			out.append(element)
		return out
