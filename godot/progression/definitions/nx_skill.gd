class_name NxSkill
extends Resource
## A skill of the battle (docs/battle/battle.md): one card, one kind.

@export var id: StringName
@export var display_name := ""
## strike: acts at once · surge: announced, acts at the start of the user's next turn · dash: the user rushes in a
## line · terrain: lays `lays` ·
## exchange: changes places with an own Copy · passive: no card at all, what the monster is by itself (`gives`). All kinds: `BattleTerms.card_text`.
@export var kind: StringName = &"strike"
## What it is for, the main thing first, at most a second: “group/part” of `BattleTerms.CATEGORIES` (`NxCategory`).
@export var category: Array[StringName] = []
@export var cost := 2
## Of a Strike and of an own attack at once: 1, which stands for `NxBattle.BLOW` on the card.
@export var damage := 0
## Squares a struck monster is moved: above 0 away from the user, below 0 toward it.
@export var push := 0
## A shape of `BattleTerms.SHAPES`.
@export var shape: StringName = &"front"
## Squares a rush covers.
@export var reach := 0
## An announced attack: the Power it takes from a Statue.
@export var hits := 1
## So many times a battle for all Copies of a monster together; 0: as often as it wants.
@export var uses := 0
## An own skill that is no card (`passive`): what the monster has by it: {"hp", "ap", "movement", "speed": so much more,
## "trait": a passive of `BattleTerms.TRAITS`; "copy_rounds" and the like: what it gives its Statue}.
@export var gives := {}
## What it does besides (one of `BattleTerms.ALSO`); empty: nothing.
@export var also: StringName = &""
## What it does on top of that, more words of `BattleTerms.ALSO`; upgrades add theirs behind.
@export var twists: Array[StringName] = []
## What it does to enemy Copies as it is announced; on a skill that is no card: as its monster announces any attack. {pull, push: so many
## squares · hold, turn: 1 · slow: so many times 10 Speed}, to those in the squares of the attack, or with `far` to those so many squares
## away in all 4 directions, with `statue` from its Statue too.
@export var announces := {}
## The own Copy falls for it, once it has acted.
@export var price := false
## An own announced attack that is a Surge: what makes a Surge larger or stronger works on it, and it takes some of the upgrades of its Kin
## and its Element (`NxMarks.FOR_OWN`).
@export var own_surge := false
## Tamer skills (docs/battle/tamer.md) have kinds of their own: terrain, nudge, rally, now, break, bolt, guard, trade,
## still; `damage` is then also what a Rally gives.
## The upgrades of an own skill, three at most: {name, effect, value, speed (−3 to +3, where it changes that of its monster)}; `category` only where it gives something else than its effect says.
@export var upgrades: Array[Dictionary] = []
## A tamer skill: the stage of the tamer from which it can be learned.
@export var tier := 1
## What a terrain skill lays: block, or flow (a Flow carries the way the skill faces).
@export var lays: StringName = &"block"
