class_name NxUnit
extends RefCounted
## A monster in a battle of the new draft: its numbers after the tree, and what changes during the battle.

var index := 0
var side := 0
var slot := 0
var species: StringName
## A Warden: the Element whose look it has; empty: that of the board. A look changes no rule.
var look: StringName = &""
var name := ""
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
var aura: StringName
var aura_wide := false
## The stronger aura of its Element branch: what the aura does counts twice (`NxContent.AURAS`).
var aura_strong := false
## Held: 1 from the moment a skill holds it, 2 during its next turn, in which it cannot step, 3 from then until
## its turn after that has begun: nothing can hold it again so soon.
var held := 0
## Steps of this turn that cost nothing yet (Skitter, a Slipstream it started its turn in).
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
## A Sprite: a thing a monster called. It has HP and an aura, can be struck and moved, and has no turn.
var sprite := false
## The monster that called it.
var owner := -1
## The round at whose start a called Sprite fades; 0 for what does not fade.
var fades := 0
## The Tree of Life of its side: only announced attacks hurt it; when it falls, every monster of its side is hurt.
var tree := false
## Guarded by the tamer until its next turn begins: 1 takes no damage, 2 is not moved either.
var guard := 0
## It sits out its next turn (Stillness): 1, and 2 when its announced attack lapses with it.
var still := 0
## It left the battle for the reserve, or has come back once: Second Wind does not call it.
var gone := false
## The statue battle (a test, godot/README.md). A Statue: the goal of its monster; it has no turn, calls the
## Copies of its monster and falls to announced attacks alone. Its `hp` are the hits it still stands.
var statue := false
## A Copy: the index of the Statue that called it; -1 for everything else.
var copy_of := -1
## Statue: the monster its Copies are made from (never changed), how many it has called, and the round at
## whose start the next one comes (0: none is due).
var mould: NxUnit = null
var called := 0
var next_copy := 0
## What a monster brings to a statue battle: the Copies it may have at one time, how many stand at the start,
## after how many rounds a missing one comes, the announced attacks its Statue stands, whether its Statue can be
## pushed and pulled.
var copies := 2
var copies_start := 1
var copy_rounds := 2
var statue_hits := 1
var statue_moves := false


func clone() -> NxUnit:
	var u := NxUnit.new()
	u.index = index
	u.side = side
	u.slot = slot
	u.species = species
	u.look = look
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
	u.aura = aura
	u.aura_wide = aura_wide
	u.aura_strong = aura_strong
	u.free_steps = free_steps
	u.held = held
	u.traits = traits            # never changed during a battle
	u.skills = skills          # never changed during a battle
	u.used = used.duplicate()
	u.pending = pending.duplicate()
	u.marker = marker
	u.stepped = stepped
	u.sprite = sprite
	u.owner = owner
	u.fades = fades
	u.tree = tree
	u.guard = guard
	u.still = still
	u.gone = gone
	u.statue = statue
	u.copy_of = copy_of
	u.mould = mould              # never changed during a battle
	u.called = called
	u.next_copy = next_copy
	u.copies = copies
	u.copies_start = copies_start
	u.copy_rounds = copy_rounds
	u.statue_hits = statue_hits
	u.statue_moves = statue_moves
	return u
