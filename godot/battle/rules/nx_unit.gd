class_name NxUnit
extends RefCounted
## What stands on the board of a battle and belongs to a side: a Statue or a Copy (docs/battle/battle.md). A monster as
## it is sent into a battle (`BattleSetup`) is the same thing off the board: the mould its Statue makes Copies from.

var index := 0
var side := 0
var slot := 0
var species: StringName
## How its body looks (`MonsterBody.of_look`): {id, kin, body, color, mark}.
var look := {}
var name := ""
## What stands under its name on the card, as the battle was told it (how far it has grown); no rule reads it.
var rank := ""
## A Copy: its HP. A Statue: its Power, which an announced attack and every fallen Copy of it take.
var hp := 1
var max_hp := 1
## The most HP it can have, whatever raises them: a limit it has chosen.
var hp_most := 99
var ap := 0
var max_ap := 1
## Steps it need not pay with AP, in every turn.
var movement := 1
## The higher acts earlier in the round, 1 to 100.
var speed := 1
## What is left of its Movement in this turn: full again as its next turn begins; and what that turn has on top (below 0:
## stolen from it).
var pace := 0
var pace_next := 0
## AP it gets on top at the start of its next turn; below 0: stolen from it.
var boost := 0
var pos := Vector2i.ZERO
var alive := true
## Held: 1 from the moment a skill holds it, 2 during its next turn, in which it cannot step, 3 from then until
## its turn after that has begun: nothing can hold it again so soon.
var held := 0
## Steps of this turn that cost nothing yet.
var free_steps := 0
## Moved by a push, a pull or a Flow since its last turn began.
var shoved := false
## Its passives (`BattleTerms.TRAITS`).
var traits: Array[StringName] = []
## Its cards (`BattleTerms`).
var skills: Array[Dictionary] = []
## Indices of the skills used in this turn.
var used: Array[int] = []
## The announced attack: {skill, dir} and what was settled as it was announced (`NxBattle.settled`), or empty; `wait` turns longer (Stasis; `held_up`: it was once), `at` the square
## it is counted from although its Copy moves (`NxBattle._fix`).
var pending := {}
## Its announced attack waits a turn longer: this turn is one as any other, but it can announce nothing.
var delayed := false
## The turn (`NxBattle.serial`) in which it last ran into a waiting attack of Metal.
var cut := 0
## It has stepped in this turn.
var stepped := false
## Guarded by the tamer until its next turn begins: 1 takes no damage, 2 is not moved either.
var guard := 0
## It sits out its next turn (Stillness): 1, and 2 when its announced attack lapses with it.
var still := 0
## What a change of Speed adds in this round and in the next (haste by a mark, a slow).
var haste := 0
var haste_next := 0
## Steps its own skill is wider for the rest of the battle (`grows`).
var grown := 0
## Sizes its next attack is larger by a mark.
var stoked := 0
## What it does to enemy Copies as it announces an attack, whichever (`NxSkill.announces`).
var announces := {}
## What it does to who fells it as it falls: {damage: so much · home: 1, back to its Statue · onto: 1, onto the square of the fallen}.
var felled := {}
## Until its next turn an enemy Copy that comes onto a square beside it takes so much damage (Thorns, Quills).
var bristling := 0
## Nothing moves it until its next turn begins (Root).
var fast := false
## Where its next skill goes out from (Take Root): the index of an own Copy or its Statue; -1: from itself.
var via := -1
## It came of a Split and does not split again.
var sprout := false
## The round it was called in.
var born := 0
## The next skill that strikes it deals nothing (Cover).
var ward := false
## Takes 1 less damage until its next turn begins (Monolith, Kiln Wall).
var brace := false
## AP were stolen from it since its last turn began: no more than 1 a turn.
var robbed := false
## In this turn: the free step of Pursuit was given.
var chased := false
## Squares it has stepped in this turn.
var walked := 0
## A Statue: the squares its Copies fell on and which wait for the next ones (Brood), the Copies it has lost, and the
## skills its Copies may use no more in this battle.
var graves: Array[Vector2i] = []
var lost := 0
var spent: Array[StringName] = []
## The masteries of its monster, for the texts alone: {name, text, traits: the passives it has by them}.
var masteries: Array[Dictionary] = []
## A Statue: the goal of its monster. It has no turn, is moved by its own side alone and only with a mastery, calls the Copies of its monster and
## falls when its Power is gone.
var statue := false
## A Copy: the index of the Statue that called it; -1 for a Statue and for a mould.
var copy_of := -1
## Statue: the monster its Copies are made from (never changed), how many it has called, and the round at
## whose start the next one comes (0: none is due).
var mould: NxUnit = null
var called := 0
var next_copy := 0
## What a monster gives its Statue: the Copies it has at one time, all of them from the start, after how many rounds a
## missing one comes, and its Power.
var copies := 1
var copy_rounds := 2
var power := 1
func clone() -> NxUnit:
	return copy_to(NxUnit.new())


## Makes `u` the same as this one, whatever it was before: every field of a unit stands here. An array or dictionary that
## changes in a battle is its own in each; an empty one is left as it is where both are empty.
func copy_to(u: NxUnit) -> NxUnit:
	u.index = index
	u.side = side
	u.slot = slot
	u.species = species
	u.look = look
	u.name = name
	u.rank = rank
	u.hp = hp
	u.max_hp = max_hp
	u.hp_most = hp_most
	u.ap = ap
	u.max_ap = max_ap
	u.movement = movement
	u.speed = speed
	u.pace = pace
	u.pace_next = pace_next
	u.boost = boost
	u.pos = pos
	u.alive = alive
	u.free_steps = free_steps
	u.shoved = shoved
	u.held = held
	u.traits = traits            # never changed during a battle
	u.skills = skills          # never changed during a battle
	u.masteries = masteries    # never changed during a battle
	u.announces = announces    # never changed during a battle
	u.felled = felled          # never changed during a battle
	if not (used.is_empty() and u.used.is_empty()):
		u.used = used.duplicate()
	if not (pending.is_empty() and u.pending.is_empty()):
		u.pending = pending.duplicate()
	u.stepped = stepped
	u.delayed = delayed
	u.cut = cut
	u.guard = guard
	u.still = still
	u.statue = statue
	u.copy_of = copy_of
	u.mould = mould              # never changed during a battle
	u.called = called
	u.next_copy = next_copy
	u.copies = copies
	u.copy_rounds = copy_rounds
	u.power = power
	u.haste = haste
	u.haste_next = haste_next
	u.grown = grown
	u.stoked = stoked
	u.bristling = bristling
	u.fast = fast
	u.via = via
	u.sprout = sprout
	u.born = born
	u.ward = ward
	u.brace = brace
	u.robbed = robbed
	u.chased = chased
	u.walked = walked
	if not (graves.is_empty() and u.graves.is_empty()):
		u.graves = graves.duplicate()
	u.lost = lost
	if not (spent.is_empty() and u.spent.is_empty()):
		u.spent = spent.duplicate()
	return u
