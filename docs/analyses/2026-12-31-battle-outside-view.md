# The battle from outside: lines, leftovers, plan

An outside view asked for by the user, 31 December 2026, of `main` at `a72f4d4` plus the uncommitted working tree. A snapshot, no rules.

**Evidence.** Rule files, tasks, the decision log, 488 commits, code and data were read. **Not done:** no test of the game, no simulation, no window, nothing played. **Marks:** [C] checked in a file or with git · [V] my reading. Every proposal is a **draft**. What the user answered stands in [section 7](#7-what-the-user-answered); it corrects two points of section 3.

## 1. Verdict

- **The core is stable.** Announce and push has held since 5 December, Statues and Copies since 9 December [C].
- **What turns in circles is what lies around it:** stats, currency of growth, Movement, number of Copies. From 26 to 30 December the battle section of the log got 135 rows; 58 of them already carry a note that they are replaced or amended [C].

## 2. Lines of development

| Phase | Approach | For | Against | What became of it |
|---|---|---|---|---|
| 3 Nov to 5 Dec | zones, grounds, props, Dragon Veins, Stamina | a tactical board, control of squares | too many rules and sources of damage whose cause cannot be seen | removed |
| 5 to 9 Dec | announce and push, Tree of Life, auras | readable, every attack has an answer | grew heavy again by auras and Sprites | the core stayed |
| 9 to 25 Dec | Statues and Copies | a clear goal, short battles | hunting Copies gained nothing | settled on 16 Dec, reopened from 25 Dec |
| 25 to 28 Dec | skill points, 129 monsters, Loner, Pair and Flock | every monster has a role | prices, discounts, a full board | roles stayed, economy went |
| since 29 Dec | Power, one Copy, slots, Strikes | two ways to win, a calmer board, one choice a step | many additional rules | the present state |

**Proved itself:** announcing, pushing whole rows, four directions, no healing, the Statue as the goal.

## 3. What went back and forth

| Topic | Course |
|---|---|
| Movement | a stat → Stamina → store of Tempo → store → each turn → store → each turn |
| Growth | rises → skill points → three prices → rises → points and slots → Minor and Major |
| Damage at once | yes → no → signature skills only → Strike of the Kin |
| Copies | 1 to 3 by nodes → Loner, Pair, Flock (rebuilt several times in days) → 1 |
| Defeat | last Statue → two of three → last Statue |

**Causes** [V]: decisions came faster than play; large changes drew follow-up rules before it was clear whether they hold; content came before the proof (on 26 Dec 16 signature skills were to be played first, on 27 Dec the other 112 were made); growth was bent toward the home.

## 4. Leftovers

Of the battles before 9 December no active code was found. What is left is recent [C]:

| Leftover | Extent | Proposal |
|---|---|---|
| Effects no data uses | 20 entries of `BattleTerms.TRAITS`, about 30 of `ALSO`, most still tested | delete; check each name first, some are used as other keys too |
| Third upgrades of signature skills | 33 skills; `NxContent.own_nodes` offers two | delete |
| Save mapping | `Growth.rank_from_four`, `rank_from_five` | delete if no old save is needed |
| The Plinth (`statue_moves`) | one mastery of Boulderclam | replace the mastery, delete the rule |
| The switch “Two fallen Statues end it” | setup | delete |
| Resting choices | replaced by “What is learned stays”, which is put off | do not extend |
| T70, T114, T116, T122 | wait for tests of older states; T122 also wants to delete the second masteries, which count again | merge into T123 |

## 5. Plan

1. Commit and tag the state as a fixed point to compare with.
2. Clear the leftovers of section 4, no new rules.
3. Fix the test set of section 6 and write its two missing presets.
4. Play it early (rank 3) and late (rank 12), with three notes a battle: could I answer, why did I win or lose, what was unclear?
5. Change one thing at a time, play again.
6. Only then measure on Hard, then more monsters, then home and economy.

## 6. How many monsters to test with

**Eight of the 129** (two for each pair of Kin and Element, and Voidgazer). There is no table of strengths between Elements, so Kin and Element are 8 + 8 building blocks to check, not 64 pairs [C].

| Monster | Kin, Element | Starts with | Presets |
|---|---|---|---|
| Emberfang | Beast, Fire | Strike | yes |
| Raincrane | Winged, Water | Strike | yes |
| Duskviper | Scaled, Shadow | Strike | yes |
| Sparkflies | Swarm, Thunder | Strike | missing |
| Rootcrag | Flora, Earth | announced attack | yes |
| Bellwarden | Stone, Wind | announced attack | yes |
| Reedtoad | Aquatic, Wood | announced attack | yes |
| Bladesoul | Spirit, Metal | announced attack | missing |

- **6** do for the first battles, but leave out two Kins and two Elements. **16** are the second step: do two monsters of one Kin feel different? **64 or 129** test single skills, not the battle.
- **Limit:** eight show whether the battle holds, not whether every signature skill is fair.

## 7. What the user answered

- **Final and not final:** in the [decision log](../decisions.md), “What is final in the battle”.
- **Decisions faster than play:** corrected. The user did play, without always saying so. The AI was too strong until recently and won everything, but the board could be judged all the same.
- **Growth bent toward the home:** corrected. The cause lies deeper: whenever the battle pleased, it left no room for a progression to build a game on. The player shall shape a monster, and the same monster shall play a little differently. That was tried with far too many choices, which then bent the battle.

## 8. Where the conflict comes from

- **Two demands on one budget** [V]. The battle wants few, equal, readable rules. Growth wants many, differing, noticeable steps. Whenever growth found no room, it got a new rule of the battle.
- **The log shows it with the Copies** [C]: more Copies became nodes; everyone would have bought them first; Loner, Pair and Flock with their own numbers followed; the board was full; back to one Copy.
- **Short battles make it sharper:** three to four actions of a Copy are wanted, but a monster makes 16 choices. Most cannot be felt in one battle.
- **Being deterministic is not the cause, but it makes numbers coarse.** Against 2 damage, 5 HP and 6 HP both last three blows; against 3 damage 6 HP last two. A step of a stat is often nothing or decisive. Growth by small numbers therefore suits this battle badly, growth by other actions suits it well.
- **Way out** (draft): the battle offers a fixed list of places where growth may reach in (which skills are carried, shape, push, damage, cost, four stats, one passive). Growth chooses among them and never adds a rule to the battle. A step that needs a new rule is dropped, or argued as a change of the battle.
- **The proof is small:** Emberfang has two presets, Hunter and Wildfire. If they play noticeably differently in the same team at ranks 3 and 12, the battle has room enough for growth. If not, the places are too few, and then the battle has to change.
- **Follow-up rules, three kinds:** a number adjusted (normal) · a rule that completes the idea (needed, as the Strike on an exposed Statue for the hunter) · an exception that shields a change from its own effects (a warning). The drawn offers have several of the third kind: three fixed places, a waiting choice, entries without a passive place.
