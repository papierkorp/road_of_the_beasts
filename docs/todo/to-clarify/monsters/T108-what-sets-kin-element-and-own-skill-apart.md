# T108 · What Sets Kin, Element and Own Skill Apart

**Decided:** own skills need not be equally strong; the aim is 128 monsters, two for each pair, if the own skills can carry it; the agent finished them alone, as a working value ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** eight Kins, eight Elements with an imprint, the special pool of all their skills, and 128 monsters with an own skill each; checked by rule tests; measured with the AI ([S072](../../../simulation_log.md)): the species win 37 to 60 of 100. Not played.
**Waiting for:** the user plays with the monsters.
**Prerequisites:** —
**Sources:** [monsters.md](../../../battle/monsters.md), S072, T70.

## For the user to decide

After playing:

- Whether each Kin acts its own way and each imprint is felt; the AI gains next to nothing from most of them.
- **Swarm:** whether coming back on the square where a Copy fell, spending its own Copies and the cap of 2 HP make it special, since every monster gets a second Copy in round 3 and the path Host gives a third.
- Whether the own skills carry two monsters for each pair, and whether too many conditions have to be read (52 different things an own skill does besides).

**Idea of the user:** a group whose waiting attacks hurt who runs or is pushed into them, for x damage. Draft of the agent: the imprint of Metal, in place of 1 more damage: an enemy Copy that enters the squares of a waiting attack of its Copies (step, rush, push, pull, Flow) takes 1, once a turn; an attack that is moved onto a Copy does not count.

**Draft of the agent:** fewer kinds of what an own skill does besides: those that only give 1 or 2 more damage under a condition become fewer or something that changes the board.

Open ideas: traps and lasting effects on squares; stealing HP, which needs healing back in some form.

## To confirm (chosen without the user)

- **An own skill may push or pull** (nine do: Bellwarden, Breezemidges, Duskorchid, Floodreed, Galewing, Kitespirit, Leechtide, Tidestele, Wavesailor): the older decision said it does neither.
- **Changed after S072:** Retaliation gives its Copies 1 AP, for it felled every attacker with 1 HP; Run-up lengthens rushes; Rooted Weight gives 1 AP after a turn with 1 step at most; an imprint works on every skill at once and costs 20 SP; Burn Out gives 1 AP; Wall strikes who stands where a Block would.
- **Against the draft:** “may” became a fixed rule wherever a second choice was asked for: Moss Slam, Overgrown Charge, Hook and Reed Maze go out from the Statue when they would hold no enemy from the own square; Fire Spit, Candle Flare and Geyser Lance fell an own Copy beside theirs as they are announced; after Moon Volley and Ink Spear the Copy changes places with the nearest own one. A broken Block gives 1 more damage in place of a square more. Gale Snap and its like ask for 2 steps in the turn of announcing.
- **Brood** is a node for 30 SP; who does not learn it has no cap of HP. **Roots** and **Drag** act by themselves; **Pass On** takes the nearest own Copy.
- **Embermoths:** Moth Pyre spares its own side but fells all own Copies. **Gatelion:** its Statue is guarded the first time only; the skill itself can be used again. **Kelpcrab:** Kelp Swallow holds at most 3 rounds.
- Names, bodies, colours and both masteries of the 64 new monsters.

## To do

- After playing: the masteries of Kins, Elements and own skills by the new content.
- Draft a monster of the Void (a Kin without an Element) that delays a waiting attack, holds it to its squares, chooses its direction late or takes it over.

**Done when:** the user has played with the monsters and judged the Kins, Elements and own skills.
