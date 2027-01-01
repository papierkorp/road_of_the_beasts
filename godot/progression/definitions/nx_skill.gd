class_name NxSkill
extends Resource
## A skill of the battle (docs/battle/battle.md): one card, one kind.

@export var id: StringName
@export var display_name := ""
## strike: acts at once · surge: announced, acts at the start of the user's next turn · dash: the user rushes in a
## line · leap: an announced rush · terrain: lays `lays` · swap:
## changes places · passive: no card at all, what the monster is by itself (`gives`). All kinds: `BattleTerms.card_text`.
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
## What another monster gets of it from the special branch, where that is less than `gives`; empty: the same.
@export var lesser := {}
## What it does besides (one of `BattleTerms.ALSO`); empty: nothing.
@export var also: StringName = &""
## What it does on top of that, more words of `BattleTerms.ALSO`; upgrades add theirs behind.
@export var twists: Array[StringName] = []
## An own announced attack that is the Surge of its monster: it stands in place of the attack of its Element, does what
## that does besides too and takes its upgrades (`NxContent.own_card`). As a foreign entry it is a card of its own.
@export var own_surge := false
## Tamer skills (docs/battle/tamer.md) have kinds of their own: terrain, nudge, rally, now, break, bolt, guard, trade,
## still; `damage` is then also what a Rally gives.
## The upgrades of an own skill or of a Technique of a Kin or an Element (its tree offers the first), three at most: {name, effect,
## value}; `category` only where it gives something else than its effect says. The last two are an either-or: a monster
## has one of them (`NxContent.skill_nodes`). Other skills have none.
@export var upgrades: Array[Dictionary] = []
## A tamer skill: the stage of the tamer from which it can be learned.
@export var tier := 1
## What a terrain skill lays: block, or flow (a Flow carries the way the skill faces).
@export var lays: StringName = &"block"
