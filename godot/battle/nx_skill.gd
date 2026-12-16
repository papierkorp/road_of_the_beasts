class_name NxSkill
extends Resource
## A skill of the battle (docs/battle/battle.md): one card, one kind.

@export var id: StringName
@export var display_name := ""
## strike: acts at once · surge: announced, acts at the start of the user's next turn · dash: the user rushes in a
## line · leap: an announced rush · terrain: lays `lays` · marker: marks its square, then returns to it · swap:
## changes places.
@export var kind: StringName = &"strike"
@export var cost := 2
@export var damage := 0
## Squares a struck monster is moved: above 0 away from the user, below 0 toward it.
@export var push := 0
## A shape of `NxContent.SHAPES`.
@export var shape: StringName = &"front"
## Squares a rush covers.
@export var reach := 0
## An announced attack: the hits it deals to a Statue.
@export var hits := 1
## An announced attack: what it does besides, once it has struck (one of `NxContent.ALSO`); empty: nothing.
@export var also: StringName = &""
## Tamer skills (docs/battle/tamer.md) have kinds of their own: terrain, nudge, rally, now, break, bolt, guard, trade,
## still; `damage` is then also what a Rally gives.
## The three upgrades every skill has, the same for every monster that can learn it: {name, effect, value}, in the
## order stronger, wider, twist. The first opens with the skill, the next a stage later, the last two stages later.
@export var upgrades: Array[Dictionary] = []
## A tamer skill: the stage of the tamer from which it can be learned.
@export var tier := 1
## What a terrain skill lays: block, or current (a Current carries the way the skill faces).
@export var lays: StringName = &"block"
