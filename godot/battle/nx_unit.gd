class_name NxUnit
extends RefCounted
## What stands on the board of a battle and belongs to a side: a Statue or a Copy (docs/battle.md). A monster as
## `NxBuild` makes it is the same thing off the board: the mould its Statue makes Copies from.

var index := 0
var side := 0
var slot := 0
var species: StringName
var name := ""
## A Copy: its HP. A Statue: the hits of announced attacks it still stands.
var hp := 1
var max_hp := 1
var ap := 0
var max_ap := 1
var tempo := 1
## What is left of its Tempo to step with: it starts at `tempo`, a step takes 1 and nothing gives it back.
var pace := 0
## AP it gets on top at the start of its next turn (Gather).
var boost := 0
## It takes two turns in the next round (Overdrive).
var twice := false
## Long Stride: the step it has paid for carries one more square.
var stride := false
var pos := Vector2i.ZERO
var alive := true
## Held: 1 from the moment a skill holds it, 2 during its next turn, in which it cannot step, 3 from then until
## its turn after that has begun: nothing can hold it again so soon.
var held := 0
## Steps of this turn that cost nothing yet (Skitter, Stubborn).
var free_steps := 0
## Moved by a push, a pull or a Current since its last turn began.
var shoved := false
## Passives taken in the tree (`NxContent.TRAITS`).
var traits: Array[StringName] = []
## Each {id, name, kind, cost, damage, push, shape, reach}.
var skills: Array[Dictionary] = []
## Indices of the skills used in this turn.
var used: Array[int] = []
## The announced attack: {skill, dir}, or empty.
var pending := {}
## The square it marked to return to; (-1, -1) without one.
var marker := Vector2i(-1, -1)
## It has stepped in this turn.
var stepped := false
## Guarded by the tamer until its next turn begins: 1 takes no damage, 2 is not moved either.
var guard := 0
## It sits out its next turn (Stillness): 1, and 2 when its announced attack lapses with it.
var still := 0
## A Statue: the goal of its monster. It has no turn, is not moved (but by a mastery of its monster), calls the Copies of its monster and falls to
## announced attacks alone.
var statue := false
## A Copy: the index of the Statue that called it; -1 for a Statue and for a mould.
var copy_of := -1
## Statue: the monster its Copies are made from (never changed), how many it has called, and the round at
## whose start the next one comes (0: none is due).
var mould: NxUnit = null
var called := 0
var next_copy := 0
## Statue with Chosen Call: the side its next Copy comes on first (an index of `NxBattle.DIRS`); -1: the fixed order.
var call_dir := -1
## A Copy with Fresh Call that has not had a turn yet: 1 AP more in it.
var fresh := false
## What a monster gives its Statue: the Copies it may have at one time, how many stand at the start, after how
## many rounds a missing one comes, the announced attacks the Statue stands.
var copies := 2
var copies_start := 1
var copy_rounds := 2
var statue_hits := 1
## The path of the Plinth: its Statue can be pushed and pulled, 1 square per action; `statue_sworn`: by its own side
## alone; `statue_strides`: as far as the skill moves.
var statue_moves := false
var statue_sworn := false
var statue_strides := false
## By a Statue mastery: its Copies have so many HP more.
var copy_hp_more := 0
## By a Statue mastery: once its Statue has fallen, its Copies cannot be felled.
var lasting := false


func clone() -> NxUnit:
	var u := NxUnit.new()
	u.index = index
	u.side = side
	u.slot = slot
	u.species = species
	u.name = name
	u.hp = hp
	u.max_hp = max_hp
	u.ap = ap
	u.max_ap = max_ap
	u.tempo = tempo
	u.pace = pace
	u.boost = boost
	u.twice = twice
	u.stride = stride
	u.pos = pos
	u.alive = alive
	u.free_steps = free_steps
	u.shoved = shoved
	u.held = held
	u.traits = traits            # never changed during a battle
	u.skills = skills          # never changed during a battle
	u.used = used.duplicate()
	u.pending = pending.duplicate()
	u.marker = marker
	u.stepped = stepped
	u.guard = guard
	u.still = still
	u.statue = statue
	u.copy_of = copy_of
	u.mould = mould              # never changed during a battle
	u.called = called
	u.next_copy = next_copy
	u.call_dir = call_dir
	u.fresh = fresh
	u.copies = copies
	u.copies_start = copies_start
	u.copy_rounds = copy_rounds
	u.statue_hits = statue_hits
	u.statue_moves = statue_moves
	u.statue_sworn = statue_sworn
	u.statue_strides = statue_strides
	u.copy_hp_more = copy_hp_more
	u.lasting = lasting
	return u
