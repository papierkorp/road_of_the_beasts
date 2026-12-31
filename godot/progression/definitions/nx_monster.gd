class_name NxMonster
extends Resource
## A monster of the battle (docs/battle/monsters.md): a member of one Kin and of one Element, with
## a skill of its own: an attack, a trick or something it always has. Its tree (`NxDrawnTree`) is drawn from the pools of its
## Kin and its Element, its own small one and the foreign skills.

@export var id: StringName
@export var display_name := ""
## Look only, no rule: the body `MonsterBody` builds for it (a Kin of `MonsterBody.Kin`, one of its bodies) and its colour.
@export var look_kin := 0
@export var look_body := "auto"
@export var look_color := Color(0.6, 0.6, 0.6)
## Its Kin and its Element, empty for the Void (`data/trees/kin_*`, `elem_*`).
@export var kin: StringName
@export var element: StringName
## The skill no other monster has in full: it knows it from the start and always carries it.
@export var signature: StringName
## Its Speed, 1 to 100: its own, and nothing but a skill or a mastery changes it.
@export var speed := 45
## How often its body knots offer each stat (in the order of `NxStats.FIELDS`); empty: by its Kin and Speed (`NxStats.weights`).
@export var stat_weights: Array[int] = []
## The masteries it alone has; both stand at its last knot, and it takes one: {name, effect, value} each. `trait`: a passive (value: one of
## `BattleTerms.TRAITS`) · any other effect: a change to its own skill, to a stat or to its Statue · `more`: what it does
## besides, {effect, value} each.
@export var masteries: Array[Dictionary] = []

## Two ways to play it, or none: first one that hunts Copies with its Strike, then one that hits Statues with its announced attack:
## {name, text, stats: the stats it prefers, wants: the ids of the nodes it prefers (`NxContent.nodes`), the most wanted first}. A monster
## that follows one takes at each knot what comes first here (`Growth.follow`), as each has a tree of its own.
@export var ways: Array[Dictionary] = []


## Its Kin and its Element.
var trees: Array[StringName]:
	get:
		return [kin, element] if element != &"" else [kin]
