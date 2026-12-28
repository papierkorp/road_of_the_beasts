# T118 · How Copies Come

**Decided:** every monster starts alike, with 1 Copy; two nodes in its own branch, by its body, make it a Loner, a Pair or a Flock ([monsters.md §1](../../../battle/monsters.md#1-a-monster), [decisions.md](../../../decisions.md)); no branch of its own; no hits of the Statue in the stat branch.
**Built/Measured:** `NxContent.COMPANIES`, `NxMonster.company` (13 Loners, 19 Flocks, 97 Pairs); rule tests. [S078](../../../simulation_log.md), stopped early: near each other at low ranks; at Core and Immortal the Pair is the weakest three against three, on few battles. Not played.
**Waiting for:** the user plays them.
**Prerequisites:** none.

## For the user to decide

1. **The second node of a Pair,** as the Pair falls behind at Core and Immortal three against three. Draft: “the second Copy comes in round 2”, in place of Side by Side; a fallen one still takes 2 rounds. It parts when a further Copy comes from when a fallen one is back, which are one number today (`next_copy`, `copy_rounds`). Drawback: with Quick Call the second Copy comes in round 2 anyway, so the node is worth nothing to those Pairs. Else: Side by Side counts within 2 squares, or costs 20 SP.
2. **Masteries for Copies on Pairs.** 15 Pairs have an own mastery that gives 1 more Copy at one time, some 2 more at the start (Ashbloom, Brinemaw, Emberlotus, Galethistle, Grovefox, Hollowmask, Inkshade, Kitespirit, Leafspecter, Nightheron, Raincrane, Rootpillar, Seedspinner, Wavesailor, Windcairn). Draft: keep them until played; then those that feel dull get something of their own.

After playing:

- Whether each feels its own once its first node is learned, and whether Second Copy is a choice at all.
- Whether 3 Copies of a Flock, 4 with Further Copy, fill the board three against three.

## To confirm (chosen without the user)

- **Second Copy costs 20 SP,** not 40 as in the draft the user agreed to: at 40 the Loner led at the lowest rank.
- **Side by Side** is 1 AP beside another Copy of its Statue, not a second Copy at the start as in that draft.
- **A Loner with Further Copy** (7 of 13 can learn it) has the AP of Lone Strength on both Copies.
- **A wild monster learns these nodes first,** so that it shows what it is.
- **Own masteries:** nine Loners have theirs back without the 3 HP, Gravecrawler its Long Memory. The Flocks keep 1 more Copy at the start (Breezemidges, Needlewasps, Sparkflies, Razorcrow), Ashowl its Twin Talons.
- **Which monsters** are which: as in monsters.md §1.

## To do

- Build the second node of a Pair once it is decided, with a rule test.
- Measure Loner, Pair and Flock three against three at ranks 9 and 13, only when the user asks for it: the Pair was behind the Loner (71 wins of 100 against it) and the Flock (69), 48 battles each, still with Second Copy at 40 SP. About 1 hour with 2 processes; the battles of rank 13 take longest.

**Done when:** the user has played the nodes and confirmed or changed them.
