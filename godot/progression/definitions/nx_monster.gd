class_name NxMonster
extends Resource
## A monster of the battle (docs/battle/monsters.md): a member of one Kin and of one Element, with
## a skill of its own: an attack, a trick or something it always has. What it
## can learn comes from the pools of its Kin and its Element and from its own small one.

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
## The attack it knows from the start, exactly one: `strike`, the Strike of its Kin · `announced`, the attack of its
## Element. The other one can be learned from the pool of its Kin or Element.
@export var attacks: Array[StringName] = [&"strike"]
## Its Speed, 1 to 100: its own, and nothing but a skill or a mastery changes it.
@export var speed := 45
## Its own odds of the four aptitudes (Guardian, Hunter, Strategist, Keeper); empty: by its Kin and Speed (`Training.weights`).
@export var aptitude_weights: Array[int] = []
## The masteries it alone has; both are offered from Immortal on, and it takes one: {name, effect, value} each. `trait`: a passive (value: one of
## `BattleTerms.TRAITS`) · any other effect: a change to its own skill, to a stat or to its Statue · `more`: what it does
## besides, {effect, value} each.
@export var masteries: Array[Dictionary] = []

## Two ways to play it, for the monsters that are tried first: one that hunts Copies with its Strike, then one that strikes Statues with its announced attack: {name, text,
## stats: the stats it trains, in this order, once per Middle (`Growth.points`), slots: what it learns, in this order, an upgrade with the skill it goes on ("elem_up2@blaze"),
## carried: the skills beside its own one, an attack first}.
@export var ways: Array[Dictionary] = []


## Its Kin and its Element.
var trees: Array[StringName]:
	get:
		return [kin, element] if element != &"" else [kin]
