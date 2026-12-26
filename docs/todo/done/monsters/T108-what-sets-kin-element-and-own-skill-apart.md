# T108 · What Sets Kin, Element and Own Skill Apart

**Closed:** replaced by T114 (the new division) and T113 (the other own skills); the imprints and the older Kin skills it asked about are gone.
**Decided:** own skills need not be equally strong; the aim is 128 monsters, two for each pair, if the own skills can carry it; the agent finished them alone, as a working value ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** eight Kins, eight Elements with an imprint, the special pool, 128 monsters with an own skill each; Voidgazer, the imprint of Metal, new masteries; measured with the AI ([S073](../../../simulation_log.md)): the species win 35 to 61 of 100. Not played.
**Prerequisites:** T113, which divides Kin, Element and own skill anew.
**Sources:** [monsters.md](../../../battle/monsters.md), S072, S073, T70.

## For the user to decide

1. **Fixed Point of the Void hurts its own side** (11 points of 100 below nothing in S073): who pushes an attacker away no longer moves the attack off its own Statue. Draft: it never nails an attack that holds its own Statue.

After playing:

- Whether each Kin acts its own way and each imprint is felt; the AI gains next to nothing from most of them.
- **Swarm:** whether coming back on the square where a Copy fell, spending its own Copies and the cap of 2 HP make it special, since every monster gets a second Copy in round 3 and the path Host gives a third.
- Whether the own skills carry two monsters for each pair, and whether too many conditions have to be read (52 different things an own skill does besides).

- **Masteries:** Haunt gives 11 points of 100, Last Sting 5, Monolith, Hunt, First Blow, Reserve and Sky Dance next to nothing with the AI (S073); whether a player finds use for them.
- **Voidgazer:** whether ruling over waiting attacks is fun or only annoys; whether choosing the direction late can still be answered.

**Draft of the agent:** fewer kinds of what an own skill does besides: those that only give 1 or 2 more damage under a condition become fewer or something that changes the board.

Open ideas: traps and lasting effects on squares (traps were built and taken out: too much on the board); stealing HP, which needs healing back in some form.

## To confirm (chosen without the user)

- **The Void:** Stasis (a turn later, once), Collapse (pulls from around), Usurp (takes over, 2 AP), Fixed Point, Void Gaze (2 damage, a line of 2, direction chosen late); no imprint, the Statue trait of Shadow; name and body.
- **New passives as masteries:** Trample, Sky Dance, Monolith, Deep Roots, Haunt, Last Sting, Hunt, Dead Weight, First Blow, Reserve; 19 own masteries that doubled their Kin's or did nothing are replaced.
- **An own skill may push or pull** (nine do: Bellwarden, Breezemidges, Duskorchid, Floodreed, Galewing, Kitespirit, Leechtide, Tidestele, Wavesailor): the older decision said it does neither.
- **Changed after S072:** Retaliation gives its Copies 1 AP, for it felled every attacker with 1 HP; Run-up lengthens rushes; Rooted Weight gives 1 AP after a turn with 1 step at most; an imprint works on every skill at once and costs 20 SP; Burn Out gives 1 AP; Wall strikes who stands where a Block would.
- **Against the draft:** “may” became a fixed rule wherever a second choice was asked for: Moss Slam, Overgrown Charge, Hook and Reed Maze go out from the Statue when they would hold no enemy from the own square; Fire Spit, Candle Flare and Geyser Lance fell an own Copy beside theirs as they are announced; after Moon Volley and Ink Spear the Copy changes places with the nearest own one. A broken Block gives 1 more damage in place of a square more. Gale Snap and its like ask for 2 steps in the turn of announcing.
- **Brood** is a node for 30 SP; who does not learn it has no cap of HP. **Roots** and **Drag** act by themselves; **Pass On** takes the nearest own Copy.
- **Embermoths:** Moth Pyre spares its own side but fells all own Copies. **Gatelion:** its Statue is guarded the first time only; the skill itself can be used again. **Kelpcrab:** Kelp Swallow holds at most 3 rounds.
- Names, bodies, colours and both masteries of the 64 new monsters.

**Done when:** the user has played with the monsters and judged the Kins, Elements and own skills.
