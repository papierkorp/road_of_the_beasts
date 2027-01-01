class_name NxMonster
extends Resource
## A monster of the battle (docs/battle/monsters.md): a member of one Kin and of one Element, some with a small pool of its own. Its tree
## (`NxDrawnTree`) is drawn from all of these and from what anybody can have.

@export var id: StringName
@export var display_name := ""
## Look only, no rule: the body `MonsterBody` builds for it (a Kin of `MonsterBody.Kin`, one of its bodies) and its colour.
@export var look_kin := 0
@export var look_body := "auto"
@export var look_color := Color(0.6, 0.6, 0.6)
## Its Kin and its Element, empty for the Void (`data/trees/kin_*`, `elem_*`).
@export var kin: StringName
@export var element: StringName
## Its Speed, 1 to 100: its own, and nothing but a skill or a mastery changes it.
@export var speed := 45
## The attack every one of its kind begins with: `strike` or `surge`.
@export var first: StringName = &"strike"
## Without an own pool, how every one of its kind begins (`NxBasics.start`), drawn once for the species: the pool (its Kin or its Element)
## whose mark its first attack bears, its second basic skill (an id of a card, like `push` or `strengthen_hp`) and the pool of that one's mark.
@export var start_pool: StringName
@export var second: StringName
@export var second_pool: StringName
## Where it begins with another body than the rest (`NxStats.LEAST`): {hp, movement, ap, power}, what is missing as for everybody.
@export var start := {}
## How often its body knots offer each stat (in the order of `NxStats.FIELDS`); empty: by its Kin and Speed (`NxStats.weights`).
@export var stat_weights: Array[int] = []
## Its own pool, which no other monster has. `passive`: a skill that is no card, always there · `basics`: basic skills it has beside those of
## its pools · `marks`: as in `NxTree`, or {name, effect, value}, what changes the whole monster · `mastery`: as in `NxTree`.
@export var passive: StringName
@export var basics: Array[StringName] = []
@export var marks: Array[Dictionary] = []
@export var mastery := {}

## Its Kin and its Element.
var trees: Array[StringName]:
	get:
		var out: Array[StringName] = [kin]
		if element != &"":
			out.append(element)
		return out
