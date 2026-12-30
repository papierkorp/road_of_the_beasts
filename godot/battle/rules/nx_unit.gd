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
## AP it gets on top at the start of its next turn (Gather); below 0: stolen from it.
var boost := 0
## Long Stride, Aloft: so many more squares the step it has paid for carries.
var stride := 0
var pos := Vector2i.ZERO
var alive := true
## Held: 1 from the moment a skill holds it, 2 during its next turn, in which it cannot step, 3 from then until
## its turn after that has begun: nothing can hold it again so soon.
var held := 0
## Steps of this turn that cost nothing yet (Fly-by).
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
## it is counted from although its Copy moves (Fixed Point).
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
## What a change of Speed adds in this round and in the next (Quicken, a strike of Thunder).
var haste := 0
var haste_next := 0
## Steps its own skill is wider for the rest of the battle (`grows`).
var grown := 0
## Steps the attack of its Element is larger for the rest of the battle (Bloom), and what its next one has besides: steps
## larger (Stoke), damage to who runs into it (Barbs), not to be turned (Temper), free steps after it is announced (Ebb),
## squares further ahead (Long Wind).
var bloomed := 0
var stoked := 0
var barbed := 0
var tempered := false
var ebbing := 0
var further := 0
## Which of these last for its attack after the next one too (`lasting`), and whether the light mark of the next one deals 1 more.
var lasting: Array[StringName] = []
var bright := false
## The skill that goes out from elsewhere (Runner) is a step larger.
var thick := false
## HP it has got by announcing the attack of Wood.
var sapped := 0
## Nothing moves it until its next turn begins (Stand).
var fast := false
## Where its next skill goes out from (Runner): the index of an own Copy or its Statue; -1: from itself.
var via := -1
## It came of a Split and does not split again.
var sprout := false
## The round it was called in.
var born := 0
## The next skill that strikes it deals nothing (Stone Skin).
var ward := false
## Takes 1 less damage until its next turn begins (Stand, Monolith).
var brace := false
## Burn Out: it falls when so many of its turns have ended; 0: it does not burn.
var burning := 0
## AP were stolen from it since its last turn began: no more than 1 a turn.
var robbed := false
## In this turn: the direction steps are free in (Pursuit; -1: none) and how many · who comes along on its steps (Drag;
## the index, -1: nobody) · a Kin skill went out from its Statue (Roots) · the free step of Fly-by was given.
var chase := -1
var chases := 0
var gripped := -1
var rooted := false
var flown := false
## Squares it has stepped in this turn, and its turns without announcing its own skill.
var walked := 0
var idle := 0
## In this turn: its skills have moved an enemy Copy (`chased`).
var mauled := false
## A Copy that was swallowed: the index of who holds it and the round it comes back at the latest; -1: it is not.
var inside := -1
var out_at := 0
## What its body has counted (`NxBattle`, bodies): what it gained in its life and what it did in this turn.
var gained := {}
## A Statue: the squares its Copies fell on and which wait for the next ones (Brood), the Copies it has lost, and the
## skills its Copies may use no more in this battle.
var graves: Array[Vector2i] = []
## A Statue with Ashes whose last Copy has fallen: the next it calls has 1 AP more.
var ashes := false
var lost := 0
var spent: Array[StringName] = []
## A Statue: the goal of its monster. It has no turn, is not moved (but by the Plinth), calls the Copies of its monster and
## falls when its Power is gone.
var statue := false
## A Copy: the index of the Statue that called it; -1 for a Statue and for a mould.
var copy_of := -1
## Statue: the monster its Copies are made from (never changed), how many it has called, and the round at
## whose start the next one comes (0: none is due).
var mould: NxUnit = null
var called := 0
var next_copy := 0
## A Copy with Fresh Call that has not had a turn yet: 1 AP more in it.
var fresh := false
## What a monster gives its Statue: the Copies it has at one time, all of them from the start, after how many rounds a
## missing one comes, and its Power.
var copies := 1
var copy_rounds := 2
var power := 3
## The Plinth: its own side can push and pull its Statue, 1 square per action.
var statue_moves := false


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
	u.ap = ap
	u.max_ap = max_ap
	u.movement = movement
	u.speed = speed
	u.pace = pace
	u.pace_next = pace_next
	u.boost = boost
	u.stride = stride
	u.pos = pos
	u.alive = alive
	u.free_steps = free_steps
	u.shoved = shoved
	u.held = held
	u.traits = traits            # never changed during a battle
	u.skills = skills          # never changed during a battle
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
	u.fresh = fresh
	u.copies = copies
	u.copy_rounds = copy_rounds
	u.power = power
	u.statue_moves = statue_moves
	u.haste = haste
	u.haste_next = haste_next
	u.grown = grown
	u.bloomed = bloomed
	u.stoked = stoked
	u.barbed = barbed
	u.tempered = tempered
	u.ebbing = ebbing
	u.further = further
	if not (lasting.is_empty() and u.lasting.is_empty()):
		u.lasting = lasting.duplicate()
	u.bright = bright
	u.thick = thick
	u.sapped = sapped
	u.fast = fast
	u.via = via
	u.sprout = sprout
	u.born = born
	u.ward = ward
	u.brace = brace
	u.burning = burning
	u.robbed = robbed
	u.chase = chase
	u.chases = chases
	u.gripped = gripped
	u.rooted = rooted
	u.flown = flown
	u.walked = walked
	u.idle = idle
	u.mauled = mauled
	u.inside = inside
	u.out_at = out_at
	if not (graves.is_empty() and u.graves.is_empty()):
		u.graves = graves.duplicate()
	u.ashes = ashes
	u.lost = lost
	if not (spent.is_empty() and u.spent.is_empty()):
		u.spent = spent.duplicate()
	if not (gained.is_empty() and u.gained.is_empty()):
		u.gained = gained.duplicate()
	return u
