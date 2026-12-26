# T109 · Stats from the Stat Branch

**Decided:** several monsters of one species shall be worth catching for their stats and talents; everyone starts with 1 HP, 2 AP, 0 Movement, 1 Speed; branches with two cheap strengths each, as a working value; the stats shall reach further ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** four stats, six branches ([monsters.md §6](../../../battle/monsters.md#6-growth)); measured with the AI ([S072](../../../simulation_log.md)): the branches win 44 to 52 of 100 at rank 8. Not played.
**Waiting for:** the user plays with the stat branches (the points “After playing”).
**Prerequisites:** —
**Sources:** [monsters.md §6](../../../battle/monsters.md#6-growth), S072.

## For the user to decide

1. **How far the stats reach.** Draft of the agent, not measured; the prices of the steps stay near those of now, so that nobody can buy everything:

| Stat | Start | Most as a strength (now) | Most as another stat (now) | Steps |
|---|---|---|---|---|
| HP | 1 | 10 (6) | 5 (3) | later steps give 2 |
| AP | 2 | 5 (4) | 3 (3) | 1 |
| Movement | 0 | 7 (4) | 4 (2) | the first steps give 2 |
| Speed | 10 | 100 (41) | 50 (21) | 20; what changes Speed in the battle stays at 10, half a step |

To watch when it is measured: battles over 5 rounds (10 of 100 at rank 8, 17 at rank 1) must not become more.

After playing:

- **Does everyone end at the same Speed?** Who pays for it reaches 41 in Brawler, Runner and Schemer and 21 in the others. If it feels alike: a different end or start for each branch.
- Whether a stat that is no strength is worth its price, and whether 1 HP at the start is the wanted risk.
- **Acting twice before an answer:** Quicken and an announced attack in one turn need 3 AP, or 2 with an own skill that costs 1; for Thunder from Core.

## To confirm (chosen without the user)

- **The stat “damage at once” is gone,** and with it Striker and Adept; Brawler has HP and Speed, Skirmisher AP and Movement.
- The first step of Movement gives 2; the steps of Speed cost 15, 15 and 20.
- The masteries of each branch: three passives, no stat. A few nodes of the special pool still give stats.
- An old save whose monster has a branch that is gone gets another one.
- **Brawler trails a little** (39 of 100 at rank 1, 45 at rank 13) and was left so.

**Done when:** the user has played with it and judged the branches.
