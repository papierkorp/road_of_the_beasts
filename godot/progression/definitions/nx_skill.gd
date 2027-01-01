class_name NxSkill
extends Resource
## A skill of the battle (docs/battle/battle.md): one card, one kind.

@export var id: StringName
@export var display_name := ""
## strike: acts at once · surge: announced, acts at the start of a later turn of its Copy · move · terrain: lays `lays` · passive: no card at
## all, what the monster is by itself (`gives`) · the rest: `BattleTerms.SELF_KINDS`. What a mark can make of one: dash, line, flood, toll, flight.
@export var kind: StringName = &"strike"
## What it is for, the main thing first, at most a second: “group/part” of `BattleTerms.CATEGORIES` (`NxCategory`).
@export var category: Array[StringName] = []
@export var cost := 2
## Of a Strike: 1, which stands for `NxBattle.BLOW` on the card. Of a skill on itself: how much it gives.
@export var damage := 0
## Squares a struck monster is moved: above 0 away from the user, below 0 toward it.
@export var push := 0
## A shape of `BattleTerms.SHAPES`.
@export var shape: StringName = &"front"
## Squares a Move goes.
@export var reach := 0
## An announced attack: the Power it takes from a Statue.
@export var hits := 1
## So many times a battle for all Copies of a monster together; 0: as often as it wants.
@export var uses := 0
## A skill that is no card (`passive`): what the monster has by it: {"hp", "ap", "movement", "speed": so much more,
## "trait": a passive of `BattleTerms.TRAITS`; "copy_rounds" and the like: what it gives its Statue}.
@export var gives := {}
## What a basic skill does before any mark is on it, in the words of the marks (`NxMarks`).
@export var words := {}
## The own Copy falls for it, once it has acted.
@export var price := false
## A tamer skill: the stage of the tamer from which it can be learned.
@export var tier := 1
## What a terrain skill lays: block, or flow (a Flow carries the way the skill faces).
@export var lays: StringName = &"block"
