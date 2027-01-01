# Simulation Log

Dated record of measuring series of the battle (`godot/tools/sim.gd` from S048 on), kept as a series so that later states can be compared with earlier ones. Rules live in the rule files, open questions in the tasks; this file holds measurements only.

- **Append only:** an entry is not changed afterwards.
- **S001 to S046** measured the old battle and were removed with it; git holds them (up to commit 6f45522).
- **Every entry states** the mean rounds and the number of battles under 3 and over 5 rounds. A series gives indications, no approval of a rule or a number.

## S047 · 2026-12-05 · the new battle draft: do battles of two AIs end?

**Battle:** the battle ([battle.md](battle.md)), then a draft beside the old battle. **Asked by the user** to see whether AI battles end. 24 battles, `NxAi` on both sides, three random species per side with four random nodes each, boards from seeds 1–24. A scratch script, not a tool of the project.

| Battles | Ended | Side 1 / side 2 / draw | Mean rounds (of those that ended) | Under 3 rounds | Over 5 rounds |
|---|---|---|---|---|---|
| 24 | 23 | 13 / 10 / 0 | 8.5 | 0 | 21, and the one that did not end |

Damage by cause over all battles: skills 576 (64 %), collisions 226 (25 %), Thorns 57 (6 %), Thorn Hide 45 (5 %). The slowest planning of a turn took 19 ms.

**Observations** (indications; bots only, one small series):

- *One battle did not end* (seed 15, stopped after 400 turns in round 193): the last two monsters, one per side, announce in turn and step out of each other's squares. Bite deals nothing there (Dread), so only announced attacks can decide it, and with nobody left to push they never hit.
- *Battles are long:* 5 to 16 rounds, none under 5.
- *A quarter of the damage is collisions:* pushes carry a real share.

**Follow-up:** T66 (what ends a battle that neither side can decide; the length of a battle). No rule was changed by this entry.

## S048 · 2026-12-05 · the new battle draft: stats, skills, upgrades and tamer skills

**Battle:** the new battle draft ([battle.md](battle.md), [tamer.md](tamer.md)), single player. **Asked by the user** to see how stats, skills, their upgrades and the tamer skills weigh, and which are too weak or too strong. 1 200 battles, `NxAi` on both sides: three random monsters per side (stat branch, blueprint, special branch, nodes and carried skills at random) and a random tamer per side, all of one rank; 400 battles each at Qi Gathering 4, Core 2 and Immortal 4. Stopped after round 40. A scratch script, not a tool of the project.

| Rank | Battles | Ended | Mean rounds (of those that ended) | Under 3 rounds | Over 5 rounds | Side 1 wins | HP per team |
|---|---|---|---|---|---|---|---|
| Qi Gathering 4 | 400 | 366 | 10.2 | 1 | 316 | 168 | 25.9 |
| Core 2 | 400 | 383 | 7.3 | 3 | 237 | 198 | 34.5 |
| Immortal 4 | 400 | 390 | 6.4 | 15 | 199 | 194 | 40.5 |

**Read as:** the share of battles won by the side that had a thing (50 % is even; a battle not ended counts half). About ±4 points are noise at 600 sides, more at fewer. The opponent is as random as the side itself.

- **Damage by cause:** collisions are the largest single cause at every rank (20 %, 17 %, 15 %) and fell the most monsters (1 284 of about 6 700 falls); Thorns 6–7 %, Thorn Hide 4 %.
- **Announced attacks seldom hit.** Damage per use: Boulder 0.9, Quake 1.1, Rend 1.2 (its card says 7), Dive 1.3, Firestorm 1.4, Maw 1.8, against Bite 2.0 (at once, card 1–2) and Spark 2.1.
- **Species:** Mirefang 57.6 %, Thornback 57.3 %, Hookvine 55.9 %, Stoneward 51.6 %, Galewing 46.1 %, Hivemite 45.6 %, Emberspit 45.5 %, Driftwisp 44.2 %.
- **Skills carried, strongest:** Ram 58.2 %, Maw 57.6 %, Quake 57.3 %, Charge 57.1 %, Lash 56.5 %, Tackle 56.3 %, Hook 55.9 %, Pounce 55.3 %. **Weakest:** Dive 39.4 %, Wail 42.6 %, Updraft 43.3 %, Slam 44.0 %, Scurry 44.0 %, Recall 44.2 %, Spark 44.6 %.
- **Nodes:** Armoured 58–60 % at every rank, Thick Scales 59 %; the nodes of Thornback, Mirefang and Hookvine 56–69 %. Nodes that raise an announced attack are even or below (Searing Storm 31 % at Qi Gathering 4, Piercing Wail 40 %, Barbed Stingers 41 %, Long Dive 21 % at 42 sides). Tempo nodes are below even (Quick 44–53 %, Light Bones 43 %, Flicker 41 %).
- **Blueprints:** Sturdy 53.1 %, Even 51.3 %, Tireless 48.4 %, Swift 47.4 %. **Stat branches:** all four 49.8–51.3 %.
- **Tempo:** a side takes about 34 steps in a battle and has 11 to 18 Tempo; 0.3 to 3.4 of it are left at the end.
- **Special pool:** Tackle 54–56 %, Pounce 51–55 %, Surefooted 52–55 %; Overdrive 50.2 %, Gather 46–50 % (used 4.4 times per battle by who carries it), Long Stride 47–50 %, Reserves 48–49 %, Regrowth 48–49 %, Wide Repertoire 48–50 %, Thornspit 44–46 %.
- **Tamer skills carried:** Stillness 58.3 %, Now! 54.8 %, Rally 53.8 %, Break 53.5 %, Second Wind 52.8 %, Mend 51.4 %, Nudge 50.8 %, Guard 50.6 %, Trade Places 45.1 %, Bolt 39.3 %; Raise Rock 48.0 %, Thorn Field 47.9 %, Springwater 41.4 % (the AI never uses these three).
- **Tamer upgrades and passives:** Again! 62.4 %, Second Stillness 58.0 %, Full Mend 57.3 %, Hush 57.0 %; First Move 50.3 %, Head Start 50.8 %, Bond 51.0 %. A Bolt dealt 1.8 damage per use.

**Limits of the series:** the AI lays no terrain with tamer skills and rarely with monster skills (Wall 22 uses, Thornspit 0.5 per battle), never sets a marker (Recall was never used), and does not place, react or call a reserve; what such a thing shows here is the cost of carrying something unused. A side that carries an unused tamer skill wins 2 to 9 points less. Indications, no approval of any number.

**Observations:**

- *Battles still do not always end:* 34, 17 and 10 of 400 ran into round 40; the store of Tempo is used up long before.
- *The battle is decided by what acts at once and by pushes,* not by what is announced: the three species that push or pull at once and stand firm lead, the three that live from announced attacks trail.
- *Battles at Qi Gathering are long* (10.2 rounds): the same damage against little HP, yet few hits.

## S049 · 2026-12-05 · the new battle draft: the same series with a Tree of Life per side

**Battle:** the new battle draft, single player. **Asked by the user** to compare with S048 after the Tree of Life was built (one per side, 8 HP, hurt by announced attacks only, 3 damage to every monster of its side when it falls, back after 3 rounds). The same 1 200 battles by seeds and setup as S048; also changed since: Scurry pushes 1, and the AI aims at trees and guards its own. A scratch script.

| Rank | Battles | Ended (S048) | Mean rounds (S048) | Under 3 rounds | Over 5 rounds | Side 1 wins |
|---|---|---|---|---|---|---|
| Qi Gathering 4 | 400 | 379 (366) | 9.5 (10.2) | 0 | 311 | 178 |
| Core 2 | 400 | 394 (383) | 7.0 (7.3) | 8 | 248 | 203 |
| Immortal 4 | 400 | 399 (390) | 6.1 (6.4) | 12 | 199 | 195 |

- **Trees:** 1 669 fell in 1 200 battles; their fall is 14 %, 10 % and 9 % of all damage by rank and felled 578 monsters. Collisions are 13 %, 13 % and 12 %.
- **Announced attacks, damage per use with what they deal to trees (S048):** Wail 2.8 (1.7), Maw 2.7 (1.8), Firestorm 2.6 (1.4), Stingers 2.4 (1.4), Quake 2.3 (1.1), Talon 2.1 (1.5), Dive 1.8 (1.3), Rend 1.7 (1.2), Boulder 1.6 (0.9), Slam 1.6 (0.7). Bite 1.9 (2.0).
- **Species (S048):** Mirefang 56.4 % (57.6), Hookvine 55.1 % (55.9), Thornback 54.3 % (57.3), Stoneward 50.7 % (51.6), Galewing 48.9 % (46.1), Emberspit 48.2 % (45.5), Driftwisp 44.8 % (44.2), Hivemite 42.6 % (45.6).
- **Skills carried:** Tackle 57.5 %, Charge 56.7 %, Maw 56.4 %, Lash 56.3 %, Ram 56.2 %; Stingers 38.8 %, Brood 42.6 %, Wail 43.1 %, Dive 44.4 %, Recall 44.8 %.
- **Blueprints:** Sturdy 53.1 %, Even 50.8 %, Tireless 50.3 %, Swift 47.7 %. Armoured 55–58 %, Thick Scales 58–59 %.
- **Tamer skills carried (S048):** Second Wind 56.7 % (52.8), Now! 56.2 % (54.8), Stillness 54.8 % (58.3), Break 54.7 % (53.5), Rally 54.5 % (53.8), Guard 53.2 % (50.6), Mend 51.6 % (51.4), Trade Places 48.6 % (45.1), Nudge 47.1 % (50.8), Bolt 36.5 % (39.3), with 3.3 damage per use (1.8). Again! 63.2 %. First Move, Head Start and Bond 50.3–50.8 %.

**Limits** as in S048: what the AI does not use (terrain of the tamer, markers, placement, Quick Hand, the reserve) cannot be read.

**Observations** (indications):

- *More battles end* (28 of 1 200 did not, against 61), and they are a little shorter; at Qi Gathering 21 of 400 still run into round 40.
- *Announced attacks deal about half as much again per use,* and the two species that live from wide announced attacks (Galewing, Emberspit) come closer to even. Hivemite falls further behind.
- *The order at the top is unchanged:* what pushes at once and stands firm still leads; Tempo and the Bolt stay weak.

## S050 · 2026-12-06 · catching with few skills, one against one, the small board

**Battle:** announce and push, single player. **Asked by the user:** does one against one work, and how hard is catching now that a monster starts with its own skill alone? Content of this day: own skills are pushes and pulls, a fuller board with Thornbushes, announced attacks break Rocks, the Seal on five squares for 3 rounds (`new`) against one square for 2 rounds (`old`). `godot/tools/sim.gd` with team, catch and size; 200 battles per row (8 seeds of 25), 40 rounds at most.

**The catching side** (side 1 in the table, the player) has a tamer with the Seal and skills drawn at random; the wild monsters have none. Its bot lays the Seal on or next to a hurt monster, puts off felling one beside it and fights to win after round 15. Monsters of both sides have the same rank and spend their rises at random.

| Rank (rises) | Team | Board | Seal | Ended | Mean rounds | Under 3 | Over 5 | Catcher wins | Wild win | Battles with a catch | Caught of wild | No damage at all |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Qi Gathering 1 (0) | 1 | 5 | old | 117 | 22.1 | 0 | 184 | 42 | 73 | 3 | 3 / 200 | 45 |
| Qi Gathering 1 (0) | 1 | 5 | new | 117 | 22.2 | 0 | 186 | 42 | 74 | 4 | 4 / 200 | 45 |
| Qi Gathering 1 (0) | 2 | 5 | new | 153 | 17.8 | 0 | 182 | 70 | 80 | 22 | 24 / 400 | 8 |
| Qi Gathering 1 (0) | 2 | 7 | new | 97 | 26.1 | 0 | 193 | 46 | 51 | 26 | 26 / 400 | 17 |
| Qi Gathering 1 (0) | 3 | 7 | new | 104 | 26.0 | 0 | 193 | 36 | 68 | 38 | 39 / 600 | 13 |
| Qi Gathering 3 (2) | 1 | 5 | new | 138 | 17.5 | 4 | 148 | 68 | 70 | 6 | 6 / 200 | 33 |
| Foundation 1 (3) | 1 | 5 | new | 155 | 14.6 | 1 | 130 | 82 | 72 | 12 | 12 / 200 | 22 |
| Foundation 1 (3) | 1 | 7 | new | 155 | 14.1 | 6 | 124 | 85 | 69 | 16 | 16 / 200 | 20 |
| Foundation 1 (3) | 2 | 5 | new | 170 | 12.4 | 0 | 143 | 83 | 87 | 33 | 34 / 400 | 5 |
| Foundation 1 (3) | 2 | 7 | new | 156 | 15.6 | 0 | 163 | 67 | 89 | 33 | 33 / 400 | 5 |
| Foundation 1 (3) | 3 | 7 | new | 150 | 18.0 | 0 | 187 | 90 | 59 | 40 | 41 / 600 | 1 |

**For comparison, two tamers, nobody catches:**

| Rank (rises) | Team | Board | Ended | Mean rounds | Under 3 | Over 5 | Side 1 wins | Side 2 wins | No damage at all |
|---|---|---|---|---|---|---|---|---|---|
| Qi Gathering 1 (0) | 1 | 5 | 137 | 18.0 | 2 | 156 | 62 | 71 | 43 |
| Qi Gathering 1 (0) | 3 | 7 | 101 | 26.1 | 0 | 193 | 45 | 56 | 6 |
| Foundation 1 (3) | 1 | 5 | 182 | 9.4 | 10 | 108 | 81 | 98 | 7 |
| Foundation 1 (3) | 3 | 7 | 150 | 17.9 | 0 | 173 | 78 | 72 | 0 |

- **A first run on 7 × 7,** stopped when the user asked for a small board: one against one at Qi Gathering 1, 200 battles each: 103 ended with either Seal, 23.7 rounds, 1 and 2 under 3, 164 over 5, 8 and 7 battles with a catch, 35 without any damage.
- **Damage by cause:** collisions are 82–86 % of all damage in one against one without rises and 43–61 % elsewhere; Thorns 4–9 %, Thorn Hide (Thornbushes and auras) 1–9 %. The Tree of Life fell 0 times without rises and 4–7 times in 200 battles at Foundation 1.
- **Battles that did not end** have Thornback, Mirefang, Brinemaw, Hookvine, Hivemite and Driftwisp among the wild monsters most often.

**Limits:** the bot plans one turn; a person who catches plans the Seal and the last blow together. Its wish to catch costs it battles (compare the wins with the rows of two tamers). The AI does not aim at Rocks, lays no other terrain with the tamer and does not place.

**Observations** (indications):

- *Without rises a battle often does not end,* with or without catching: about half of them on 7 × 7 and four of ten in one against one on 5 × 5; in a fifth of the one against one battles no damage fell at all. Five of the eleven own skills deal no damage, and what is left are collisions.
- *Three rises do not mend it:* at Foundation 1 a quarter of the three against three battles still does not end (150 of 200); S049 had 379 of 400 at Qi Gathering 4, when monsters started with two skills and the great attacks were own skills.
- *Catching is rare:* 2 to 8 of 100 wild monsters are caught. The wider and longer Seal changes nothing that can be read; the bot seldom brings the last damage onto it in time.
- *The small board helps a little:* more battles end in two against two (153 against 97 without rises), and one against one is no shorter on it.

## S051 · 2026-12-06 · the start again: own skills with damage, rises at the start, three against one

**Battle:** announce and push, single player. **Asked by the user** after S050: build the damage of the own skills in and test it; with it the rises of the start (1 to 3) and three against one. Changed since S050: every own skill deals at least 1 damage, and **the AI walks around its own Tree of Life and the Thornbushes.** In S050 it took them for squares it could cross and stood still for whole battles: most of the battles “without any damage” there, and many of those that did not end in one against one, were this fault and not the content. `godot/tools/sim.gd`; 200 battles per row (8 seeds of 25), 40 rounds at most. The catching side is side 1 of the table and plays as in S050; “skills first”: the rises of every monster learn skills as far as one is open.

| Rises | Spent | Team | Board | Ended | Mean rounds | Under 3 | Over 5 | Catcher wins | Wild win | Battles with a catch | Caught of wild |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | — | 1 against 1 | 5 | 181 | 9.0 | 7 | 109 | 78 | 101 | 17 | 17 / 200 |
| 1 | skills first | 1 against 1 | 5 | 189 | 6.9 | 9 | 73 | 97 | 90 | 27 | 27 / 200 |
| 2 | skills first | 1 against 1 | 5 | 187 | 7.0 | 15 | 67 | 95 | 92 | 18 | 18 / 200 |
| 3 | at random | 1 against 1 | 5 | 192 | 6.0 | 15 | 63 | 100 | 90 | 22 | 22 / 200 |
| 3 | skills first | 1 against 1 | 5 | 191 | 6.1 | 16 | 59 | 95 | 96 | 21 | 21 / 200 |
| 0 | — | 2 against 2 | 5 | 190 | 7.8 | 0 | 113 | 91 | 98 | 40 | 41 / 400 |
| 3 | skills first | 2 against 2 | 5 | 192 | 6.3 | 8 | 56 | 97 | 94 | 51 | 55 / 400 |
| 3 | skills first | 2 against 1 | 5 | 188 | 6.4 | 33 | 42 | 170 | 17 | 76 | 76 / 200 |
| 0 | — | 3 against 3 | 7 | 156 | 16.0 | 0 | 176 | 70 | 86 | 55 | 59 / 600 |
| 3 | at random | 3 against 3 | 7 | 176 | 11.8 | 0 | 152 | 75 | 101 | 55 | 58 / 600 |
| 3 | skills first | 3 against 3 | 7 | 162 | 13.1 | 0 | 139 | 67 | 95 | 57 | 58 / 600 |
| 3 | skills first | 3 against 1 | 5 | 197 | 4.6 | 50 | 31 | 190 | 7 | 95 | 95 / 200 |
| 3 | skills first | 3 against 1 | 7 | 183 | 7.9 | 30 | 71 | 180 | 3 | 73 | 73 / 200 |

**Two tamers, nobody catches:**

| Rises | Spent | Team | Board | Ended | Mean rounds | Under 3 | Over 5 | Side 1 wins | Side 2 wins |
|---|---|---|---|---|---|---|---|---|---|
| 0 | — | 1 against 1 | 5 | 183 | 8.2 | 7 | 85 | 86 | 96 |
| 3 | skills first | 1 against 1 | 5 | 189 | 5.7 | 36 | 27 | 93 | 95 |
| 0 | — | 3 against 3 | 7 | 156 | 15.8 | 0 | 175 | 76 | 80 |
| 3 | skills first | 3 against 3 | 7 | 175 | 10.7 | 0 | 117 | 77 | 98 |

- **Damage by cause:** collisions are 28–38 % of all damage in every row. No Tree of Life fell in any of the 3 400 battles.
- **A first run of the same rows with the faulty AI** was thrown away.

**Not in this series,** built after it: the board of a wild monster by its Element with a way without damage, the announced attack of an Element at Qi Gathering, three rises at the start of every monster.

**Limits** as in S050; the bot plans one turn, as many players do.

**Observations** (indications):

- *One against one works on 5 × 5:* nine of ten battles end, in 6 to 9 rounds. Rises at the start shorten it (9.0 rounds without, 6.1 with three); whether they go to skills first makes little difference there.
- *Three against three on 7 × 7 is the long battle now:* 16 rounds without rises and 12 to 13 with three, and a fifth does not end. No Tree of Life falls, because hardly a monster has an announced attack at these ranks.
- *Catching follows the numbers of the catcher:* about 1 of 10 wild monsters in an even battle, 4 of 10 at two against one, 4 to 5 of 10 at three against one. One against one is the hardest catch.
- *Three against one is short and one-sided,* above all on 5 × 5 (4.6 rounds, 50 battles under 3 rounds): a single wild monster needs more than the same rank to stand.
- *The second side wins a little more often* in nearly every even row (for example 98 against 77).

## S052 · 2026-12-06 · the start after the change of the branches

**Battle:** announce and push, single player. **Asked by the user:** the rows of S051 again on the state built after it: every monster starts with 3 rises, the first skill of every Element is its announced attack (Qi Gathering), wild monsters are met on the board of their Element, a way without damage on every board. The first 3 rises of every monster of both sides learn skills. The falling edge was built after this series and is not in it. `godot/tools/sim.gd`; 200 battles per row (8 seeds of 25), 40 rounds at most; the catching side plays as in S050.

| Rank | Team | Board | Ended | Mean rounds | Under 3 | Over 5 | Catcher wins | Wild win | Battles with a catch | Caught of wild | Trees fallen |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Qi Gathering 1 | 1 against 1 | 5 | 199 | 4.6 | 37 | 50 | 102 | 96 | 41 | 41 / 200 | 87 |
| Qi Gathering 1 | 2 against 2 | 5 | 200 | 4.8 | 13 | 57 | 85 | 114 | 57 | 61 / 400 | 132 |
| Qi Gathering 1 | 2 against 2 | 7 | 198 | 6.0 | 6 | 81 | 88 | 110 | 52 | 55 / 400 | 84 |
| Qi Gathering 1 | 2 against 1 | 5 | 200 | 4.0 | 38 | 34 | 174 | 25 | 98 | 98 / 200 | 107 |
| Qi Gathering 1 | 3 against 3 | 7 | 199 | 6.4 | 4 | 116 | 66 | 133 | 59 | 64 / 600 | 96 |
| Foundation 1 | 3 against 3 | 7 | 197 | 6.9 | 0 | 120 | 88 | 108 | 47 | 52 / 600 | 63 |
| Qi Gathering 1 | 3 against 1 | 5 | 200 | 3.4 | 52 | 11 | 196 | 4 | 119 | 119 / 200 | 115 |
| Qi Gathering 1 | 3 against 1 | 7 | 198 | 4.2 | 29 | 26 | 196 | 2 | 107 | 107 / 200 | 81 |

**Two tamers, nobody catches:**

| Rank | Team | Board | Ended | Mean rounds | Under 3 | Over 5 | Side 1 wins | Side 2 wins | Trees fallen |
|---|---|---|---|---|---|---|---|---|---|
| Qi Gathering 1 | 1 against 1 | 5 | 199 | 4.6 | 42 | 53 | 88 | 111 | 70 |
| Qi Gathering 1 | 3 against 3 | 7 | 200 | 6.3 | 1 | 120 | 85 | 115 | 111 |
| Foundation 1 | 3 against 3 | 7 | 196 | 7.1 | 1 | 109 | 102 | 93 | 73 |

- **Damage by cause,** three against three at Qi Gathering 1: collisions 20 %, Blaze 10 %, Thorns 7 %, Tidal Wave 6 %, Lash and Landslide 5 % each, the fall of the own tree 5 %, Thorn Hide 4 %. Collisions are 16–24 % in every row (28–38 % in S051).
- **Length:** of the 200 battles of three against three at Qi Gathering 1, 16 to 18 reached round 10 and 3 to 5 round 15.

**Limits** as in S050.

**Observations** (indications):

- *The start works now:* nearly every battle ends (15 of 2 200 did not), three against three takes 6 to 7 rounds instead of 12 to 16, and trees fall in about half of the battles. The change is the announced attack at Qi Gathering together with the rises of the start; this series does not separate the two.
- *One against one and three against one are short:* about a fifth and a quarter of them end before round 3.
- *Catching is easier:* 1 of 5 wild monsters in one against one, 1 of 2 at two or three against one, about 1 of 10 in an even battle of three.
- *The second side wins more often* in the even rows at Qi Gathering 1 (111 against 88, 115 against 85); not at Foundation 1.
- *The falling edge would touch few battles:* fewer than 1 of 10 reach round 10.

## S053 · 2026-12-07 · the Thorn Hide that is moved, Sprites without a cap, the step out of an announced attack

**Battle:** announce and push, single player. **Asked by the user:** one against one and three against three after the changes of the day: a Thorn Hide hurts whoever is moved, a caller has any number of Sprites and each fades after 3 rounds, a step out of an announced attack paid with AP takes all the AP left, Bristling as the mastery of the Thornback. “Before” is the state of commit `4c03ef3`, “after” the state of commit `8d5d86c`; the same seeds in both. `godot/tools/sim.gd`; two tamers, nobody catches; 200 battles per row (8 seeds of 25), 40 rounds at most; the first 3 rises of every monster learn skills.

| State | Rank | Team | Board | Battles | Ended | Mean rounds | Under 3 | Over 5 | Side 1 wins | Side 2 wins | Trees fallen |
|---|---|---|---|---|---|---|---|---|---|---|---|
| before | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.3 | 49 | 51 | 88 | 110 | 79 |
| after | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.4 | 46 | 53 | 83 | 116 | 86 |
| before | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.8 | 46 | 26 | 98 | 102 | 37 |
| after | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.9 | 41 | 31 | 104 | 95 | 43 |
| before | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 70 | 17 | 105 | 95 | 57 |
| after | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 79 | 19 | 103 | 97 | 58 |
| before | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 5.8 | 1 | 100 | 84 | 115 | 97 |
| after | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 6.5 | 2 | 118 | 89 | 110 | 105 |
| before | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 6.3 | 1 | 108 | 95 | 103 | 83 |
| after | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 6.6 | 1 | 119 | 97 | 99 | 92 |
| before | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.5 | 9 | 39 | 102 | 97 | 80 |
| after | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.6 | 9 | 44 | 96 | 103 | 80 |

| Row | Collisions | Thorns | Thorn Hide | Damage per battle | Announced: uses per battle | Announced: damage per use | Brood uses |
|---|---|---|---|---|---|---|---|
| 1 against 1, Qi Gathering 1, before / after | 18 % / 18 % | 3 % / 3 % | 6 % / 6 % | 23.0 / 23.1 | 3.4 / 3.5 | 2.8 / 2.9 | 0 / 0 |
| 1 against 1, Foundation 1 | 27 % / 26 % | 4 % / 4 % | 7 % / 9 % | 21.6 / 22.1 | 1.9 / 2.0 | 2.6 / 2.6 | 25 / 31 |
| 1 against 1, Immortal 1 | 22 % / 19 % | 3 % / 3 % | 4 % / 7 % | 27.2 / 27.3 | 2.2 / 2.0 | 3.1 / 3.3 | 31 / 42 |
| 3 against 3, Qi Gathering 1 | 22 % / 21 % | 7 % / 7 % | 4 % / 6 % | 54.9 / 57.2 | 7.4 / 8.1 | 2.3 / 2.2 | 0 / 0 |
| 3 against 3, Foundation 1 | 26 % / 24 % | 7 % / 7 % | 4 % / 6 % | 62.6 / 64.7 | 5.5 / 5.6 | 2.1 / 2.3 | 63 / 177 |
| 3 against 3, Immortal 1 | 22 % / 20 % | 6 % / 6 % | 4 % / 6 % | 79.7 / 80.3 | 4.8 / 5.0 | 2.7 / 2.6 | 119 / 191 |

Damage of announced attacks counts what they deal to Trees of Life too.

**Limits:** the AI was not changed: it finds a pushed Thornbush or a called Sprite only where its search of one turn shows the damage, and it does not plan a step out of an announced attack beyond that turn. One of eleven monsters has a Thorn Hide of its own, one Kin calls Sprites, and Bristling is one mastery of one monster. A row of 200 battles is good for about ± 7 points of a share.

**Observations** (indications):

- *Nearly nothing moved.* Mean rounds, the battles under 3 and over 5 rounds and the wins of the sides stay inside the noise in one against one; three against three at Qi Gathering 1 is a little longer (6.5 against 5.8 rounds, 118 against 100 battles over 5 rounds).
- *Thorn Hide deals a little more:* 6 to 9 % of the damage instead of 4 to 7 %, and collisions a little less.
- *Sprites are called more often* where a monster can call them (177 against 63 uses at Foundation 1, three against three); no row shows battles that do not end.
- *Announced attacks hit no more often than before:* the damage per announcement is the same. The step out of one rarely costs anything while a monster still has Tempo, and one against one ends after 3 to 4 rounds.
- *One against one stays short:* 41 to 79 of 200 battles end before round 3, most at Immortal 1.

## S054 · 2026-12-07 · Rocks that can be pushed

**Battle:** announce and push, single player. **Asked by the user:** the rows of S053 again after a push or a pull moves a Rock one square and a Current carries it (commit `6dee1eb`). “Before” and “S053” are the two states of S053, “now” the new one; the same seeds in all three. `godot/tools/sim.gd`; two tamers, nobody catches; 200 battles per row (8 seeds of 25), 40 rounds at most; the first 3 rises of every monster learn skills.

| State | Rank | Team | Board | Battles | Ended | Mean rounds | Under 3 | Over 5 | Side 1 wins | Side 2 wins | Trees fallen |
|---|---|---|---|---|---|---|---|---|---|---|---|
| before | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.3 | 49 | 51 | 88 | 110 | 79 |
| S053 | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.4 | 46 | 53 | 83 | 116 | 86 |
| now | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.6 | 41 | 61 | 85 | 115 | 91 |
| before | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.8 | 46 | 26 | 98 | 102 | 37 |
| S053 | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.9 | 41 | 31 | 104 | 95 | 43 |
| now | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.9 | 39 | 31 | 106 | 92 | 46 |
| before | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 70 | 17 | 105 | 95 | 57 |
| S053 | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 79 | 19 | 103 | 97 | 58 |
| now | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 78 | 18 | 102 | 98 | 68 |
| before | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 5.8 | 1 | 100 | 84 | 115 | 97 |
| S053 | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 6.5 | 2 | 118 | 89 | 110 | 105 |
| now | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 6.5 | 2 | 118 | 94 | 104 | 119 |
| before | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 6.3 | 1 | 108 | 95 | 103 | 83 |
| S053 | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 6.6 | 1 | 119 | 97 | 99 | 92 |
| now | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 6.4 | 1 | 107 | 95 | 104 | 95 |
| before | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.5 | 9 | 39 | 102 | 97 | 80 |
| S053 | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.6 | 9 | 44 | 96 | 103 | 80 |
| now | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.7 | 9 | 49 | 99 | 100 | 78 |

| Row, now | Collisions | Thorns | Thorn Hide | Damage per battle | Announced: uses per battle | Announced: damage per use |
|---|---|---|---|---|---|---|
| 1 against 1, Qi Gathering 1 | 17 % | 3 % | 6 % | 23.8 | 3.6 | 2.9 |
| 1 against 1, Foundation 1 | 26 % | 4 % | 8 % | 22.6 | 2.0 | 2.8 |
| 1 against 1, Immortal 1 | 19 % | 3 % | 7 % | 28.1 | 2.1 | 3.6 |
| 3 against 3, Qi Gathering 1 | 22 % | 6 % | 5 % | 57.8 | 8.1 | 2.1 |
| 3 against 3, Foundation 1 | 25 % | 7 % | 6 % | 63.8 | 5.5 | 2.2 |
| 3 against 3, Immortal 1 | 21 % | 6 % | 6 % | 80.3 | 4.9 | 2.6 |

**Limits** as in S053. The tool does not count how often a Rock is moved, and a collision with a Rock is not told from other collisions. The AI shoves a Rock only with an enemy beside it; Wall was used 34 times in 1 200 battles.

**Observations** (indications):

- *Rocks that can be pushed change nothing that can be measured here.* Mean rounds, the battles under 3 and over 5 rounds, the wins of the sides and the share of collisions (17 to 26 %) are those of S053 within the noise.
- *Collisions did not grow,* which was the worry with a Rock as a thing to throw.
- *One against one is as short as before:* 39 to 78 of 200 battles end before round 3.
- *Trees fell a little more often* in three of six rows (91 against 86, 68 against 58, 119 against 105); it may be noise.

## S055 · 2026-12-07 · a Tree of Life without HP

**Battle:** announce and push, single player. **Asked by the user:** the rows of S054 again after a Tree of Life has no HP and falls to one announced attack, its fall costs 2 / 3 / 4 / 5 damage by the stage of its side, and the tamer has four passives for it (commit `21bc07e`). “S054” is the state of S054, “now” the new one; the same seeds. `godot/tools/sim.gd`; two tamers, nobody catches; 200 battles per row (8 seeds of 25), 40 rounds at most; the first 3 rises of every monster learn skills.

| State | Rank | Team | Board | Battles | Ended | Mean rounds | Under 3 | Over 5 | Side 1 wins | Side 2 wins | Trees fallen |
|---|---|---|---|---|---|---|---|---|---|---|---|
| S054 | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.6 | 41 | 61 | 85 | 115 | 91 |
| now | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.3 | 46 | 46 | 95 | 104 | 219 |
| S054 | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.9 | 39 | 31 | 106 | 92 | 46 |
| now | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.9 | 43 | 24 | 103 | 95 | 104 |
| S054 | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 78 | 18 | 102 | 98 | 68 |
| now | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 72 | 11 | 103 | 96 | 95 |
| S054 | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 6.5 | 2 | 118 | 94 | 104 | 119 |
| now | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 6.3 | 1 | 116 | 90 | 110 | 211 |
| S054 | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 6.4 | 1 | 107 | 95 | 104 | 95 |
| now | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 5.9 | 4 | 107 | 92 | 106 | 120 |
| S054 | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.7 | 9 | 49 | 99 | 100 | 78 |
| now | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.3 | 21 | 44 | 96 | 104 | 101 |

| Row, S054 / now | Trees fallen per battle | Share of the fall of a tree | Share of announced attacks | Share of Thorn Hide | Damage per battle | Announced: uses per battle |
|---|---|---|---|---|---|---|
| 1 against 1, Qi Gathering 1 | 0.46 / 1.09 | 6 % / 12 % | 44 % / 27 % | 6 % / 9 % | 23.8 / 18.1 | 3.6 / 3.3 |
| 1 against 1, Foundation 1 | 0.23 / 0.52 | 3 % / 8 % | 25 % / 14 % | 8 % / 9 % | 22.6 / 19.7 | 2.0 / 2.1 |
| 1 against 1, Immortal 1 | 0.34 / 0.47 | 3 % / 10 % | 26 % / 18 % | 7 % / 12 % | 28.1 / 23.8 | 2.1 / 2.1 |
| 3 against 3, Qi Gathering 1 | 0.59 / 1.05 | 5 % / 7 % | 30 % / 25 % | 5 % / 6 % | 57.8 / 51.8 | 8.1 / 7.9 |
| 3 against 3, Foundation 1 | 0.47 / 0.60 | 3 % / 5 % | 19 % / 13 % | 6 % / 7 % | 63.8 / 58.7 | 5.5 / 4.9 |
| 3 against 3, Immortal 1 | 0.39 / 0.51 | 3 % / 7 % | 16 % / 10 % | 6 % / 8 % | 80.3 / 74.2 | 4.9 / 4.6 |

**How to read the shares:** in S054 an announced attack dealt up to 8 damage to a tree with 8 HP, and that counted as its damage; now a strike on a tree counts 1. The lower share of announced attacks and the lower damage per battle are for the most part this change of counting, not weaker attacks. What an announced attack does to monsters alone the tool does not tell apart.

**The passives drawn** by the random tamers (of 400 per row): none at Qi Gathering 1; at Foundation 1 Deep Roots about 145 and Living Tree about 140; at Immortal 1 Deep Roots about 240, Ancient Roots about 80, Living Tree and Thorned Tree about 235 each.

**Limits** as in S053. The AI was changed in one point: it weighs a tree by what its fall would cost.

**Observations** (indications):

- *Trees fall about twice as often without the passives* (Qi Gathering 1: 1.05 to 1.09 per battle against 0.46 to 0.59) and a third more often where most tamers have Deep Roots.
- *The fall of a tree weighs more:* 5 to 12 % of all damage against 3 to 6 %, and no longer less at the higher stages.
- *The AI does not announce more often:* 2.1 to 7.9 announcements per battle, as before or a little fewer.
- *The battles are no longer and a little shorter:* 0.0 to 0.5 rounds; three against three at Immortal 1 has 21 instead of 9 battles under 3 rounds. One against one has as many battles under 3 rounds as before (43 to 72 against 39 to 78).
- *Thorn Hide deals more at Immortal 1* (12 % in one against one), where more than half of the tamers have the Thorned Tree.
- *The second side still wins more often at Qi Gathering 1* in three against three (110 against 90).

**Added to S055: damage per battle by source,** S054 / now. Damage of an announced attack to a tree counted up to 8 per strike in S054 and counts 1 now.

| Row | Announced | At once | Collision | Thorn Hide | Thorns | Fall of a tree | Bolt | Edge | All | Trees fallen |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 against 1, Qi Gathering 1 | 10.5 / 4.9 | 5.3 / 5.0 | 4.0 / 3.5 | 1.5 / 1.5 | 0.6 / 0.6 | 1.4 / 2.2 | — | 0.5 / 0.3 | 23.8 / 18.1 | 0.46 / 1.09 |
| 1 against 1, Foundation 1 | 5.6 / 2.8 | 7.4 / 7.5 | 5.8 / 5.0 | 1.9 / 1.9 | 0.8 / 0.8 | 0.6 / 1.5 | — | 0.5 / 0.1 | 22.6 / 19.7 | 0.23 / 0.52 |
| 1 against 1, Immortal 1 | 7.4 / 4.3 | 9.5 / 7.9 | 5.5 / 4.2 | 1.9 / 2.9 | 0.8 / 0.6 | 1.0 / 2.3 | 2.1 / 1.6 | 0.1 / 0.0 | 28.1 / 23.8 | 0.34 / 0.47 |
| 3 against 3, Qi Gathering 1 | 17.4 / 12.8 | 16.6 / 16.0 | 12.7 / 11.7 | 3.1 / 3.1 | 3.7 / 3.9 | 2.6 / 3.7 | — | 1.6 / 0.6 | 57.8 / 51.8 | 0.59 / 1.05 |
| 3 against 3, Foundation 1 | 12.2 / 7.7 | 23.5 / 23.6 | 15.8 / 15.4 | 4.1 / 4.0 | 4.3 / 4.2 | 2.0 / 3.0 | — | 1.8 / 0.7 | 63.8 / 58.7 | 0.47 / 0.60 |
| 3 against 3, Immortal 1 | 12.6 / 7.8 | 37.2 / 33.7 | 17.3 / 15.4 | 4.6 / 6.1 | 4.8 / 4.6 | 2.2 / 5.4 | 1.3 / 1.0 | 0.3 / 0.1 | 80.3 / 74.2 | 0.39 / 0.51 |

## S056 · 2026-12-07 · shapes on ladders, two steps of shape for announced attacks

**Battle:** announce and push, single player. **Asked by the user:** the rows of S055 again after the shapes stand on ladders and an announced attack has two steps of shape as its second and third upgrade (commit `d9c2ffd`). “S055” is the state of S055, “now” the new one; the same seeds. `godot/tools/sim.gd`; two tamers, nobody catches; 200 battles per row (8 seeds of 25), 40 rounds at most; the first 3 rises of every monster learn skills.

| State | Rank | Team | Board | Battles | Ended | Mean rounds | Under 3 | Over 5 | Side 1 wins | Side 2 wins | Trees fallen |
|---|---|---|---|---|---|---|---|---|---|---|---|
| S055 | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.3 | 46 | 46 | 95 | 104 | 219 |
| now | Qi Gathering 1 | 1 against 1 | 5 | 200 | 200 | 4.3 | 46 | 46 | 95 | 104 | 219 |
| S055 | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.9 | 43 | 24 | 103 | 95 | 104 |
| now | Foundation 1 | 1 against 1 | 5 | 200 | 200 | 3.8 | 43 | 21 | 102 | 96 | 106 |
| S055 | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 72 | 11 | 103 | 96 | 95 |
| now | Immortal 1 | 1 against 1 | 5 | 200 | 200 | 3.2 | 73 | 15 | 101 | 98 | 92 |
| S055 | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 6.3 | 1 | 116 | 90 | 110 | 211 |
| now | Qi Gathering 1 | 3 against 3 | 7 | 200 | 200 | 6.3 | 1 | 116 | 90 | 110 | 211 |
| S055 | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 5.9 | 4 | 107 | 92 | 106 | 120 |
| now | Foundation 1 | 3 against 3 | 7 | 200 | 200 | 5.9 | 4 | 110 | 98 | 101 | 131 |
| S055 | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.3 | 21 | 44 | 96 | 104 | 101 |
| now | Immortal 1 | 3 against 3 | 7 | 200 | 200 | 4.6 | 20 | 43 | 97 | 103 | 101 |

**Damage per battle by source,** S055 / now:

| Row | Announced | At once | Collision | Thorn Hide | Thorns | Fall of a tree | Bolt | All | Announced: uses per battle | Second and third upgrades of announced attacks taken, per battle |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 against 1, Qi Gathering 1 | 4.9 / 4.9 | 5.0 / 5.0 | 3.5 / 3.5 | 1.5 / 1.5 | 0.6 / 0.6 | 2.2 / 2.2 | — | 18.1 / 18.1 | 3.3 / 3.3 | 0.00 |
| 1 against 1, Foundation 1 | 2.8 / 3.0 | 7.5 / 7.4 | 5.0 / 5.0 | 1.9 / 1.9 | 0.8 / 0.9 | 1.5 / 1.6 | — | 19.7 / 19.7 | 2.1 / 2.1 | 0.39 |
| 1 against 1, Immortal 1 | 4.3 / 4.5 | 7.9 / 8.0 | 4.2 / 4.0 | 2.9 / 2.9 | 0.6 / 0.5 | 2.3 / 2.2 | 1.6 / 1.5 | 23.8 / 23.8 | 2.1 / 2.0 | 0.84 |
| 3 against 3, Qi Gathering 1 | 12.8 / 12.8 | 16.0 / 16.0 | 11.7 / 11.7 | 3.1 / 3.1 | 3.9 / 3.9 | 3.7 / 3.7 | — | 51.8 / 51.8 | 7.9 / 7.9 | 0.00 |
| 3 against 3, Foundation 1 | 7.7 / 8.2 | 23.6 / 23.2 | 15.4 / 15.0 | 4.0 / 4.1 | 4.2 / 4.3 | 3.0 / 3.4 | — | 58.7 / 58.7 | 4.9 / 5.0 | 0.98 |
| 3 against 3, Immortal 1 | 7.8 / 7.7 | 33.7 / 34.9 | 15.4 / 15.5 | 6.1 / 6.0 | 4.6 / 4.6 | 5.4 / 5.6 | 1.0 / 1.0 | 74.2 / 75.7 | 4.6 / 4.5 | 2.62 |

**Limits** as in S053, and one that decides this series: the monsters draw their nodes at random, so the changed upgrades are seldom in a battle: none at Qi Gathering 1 (the two rows are the battles of S055 move for move), under one per battle up to Immortal 1 in one against one, 2.6 per battle among six monsters at Immortal 1 in three against three.

**Observations** (indications):

- *This series does not test the change.* Where the upgrades are in play the numbers move within the noise: announced attacks deal 0.2 to 0.5 more per battle in three rows and 0.1 less in one.
- *Nothing broke:* every battle ends, lengths and wins are those of S055.
- *What would test it:* rows in which every monster has an announced attack with both steps of shape, against the same rows without them. The tool cannot set that yet.

## S057 · 2026-12-09 · the statue battle: seven placements, Statues that stand or can be pushed

**Asked for by the user:** to simulate the placements of the statue battle (a test of other rules, [godot/README.md](../godot/README.md#the-statue-battle-a-test)): everything drawn, Statues drawn with Copies around or set by the sides, Statues set by the sides, and variations; each with Statues that stand and Statues that can be pushed and pulled 1 square.

**Setup:** `tools/sim_statues.gd`, seed 57, 200 battles per row, the AI on both sides; monsters drawn at Qi Gathering 3 (rank 2), the first rises on skills; every monster with 2 Copies at one time, 1 at the start, a new one after 2 rounds, a Statue that stands 1 hit. Boards of Blocks and Currents. Among strikes and announced attacks 13 push and 13 pull. What a placement leaves to the sides the AI sets: a Statue as far from the enemy Statues as it can, a Copy as near an enemy Statue as it may. A tie in Tempo goes to side one.

**3 against 3 on 7 × 7:**

| Placement | Statues pushed | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Hits per battle | Copies felled per battle | Squares Statues were moved per battle |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| two rows | no | 200 | 4.5 | 11 | 47 | 109 / 90 / 1 | 0 | 2.3 | 14.3 | 8.0 | 4.1 | 0.0 |
| all drawn | no | 200 | 3.4 | 43 | 11 | 102 / 97 / 1 | 0 | 2.0 | 10.6 | 7.1 | 2.7 | 0.0 |
| Statues drawn, Copies around | no | 200 | 3.4 | 52 | 14 | 111 / 89 / 0 | 0 | 2.0 | 10.3 | 7.1 | 3.0 | 0.0 |
| Statues drawn and mirrored, Copies around | no | 200 | 3.6 | 38 | 14 | 108 / 91 / 1 | 0 | 2.0 | 10.8 | 7.3 | 3.1 | 0.0 |
| Statues drawn, Copies set anywhere | no | 200 | 3.2 | 68 | 9 | 107 / 88 / 5 | 0 | 2.0 | 9.9 | 6.5 | 2.2 | 0.0 |
| Statues drawn, Copies set near | no | 200 | 3.5 | 34 | 10 | 119 / 78 / 3 | 0 | 2.0 | 10.6 | 7.2 | 2.8 | 0.0 |
| Statues set, Copies around | no | 200 | 3.7 | 42 | 18 | 116 / 84 / 0 | 0 | 2.2 | 10.8 | 7.1 | 3.2 | 0.0 |
| two rows | yes | 200 | 5.0 | 4 | 61 | 112 / 83 / 5 | 0 | 2.5 | 15.8 | 8.9 | 5.0 | 2.9 |
| all drawn | yes | 200 | 3.7 | 32 | 20 | 107 / 87 / 6 | 0 | 2.0 | 11.0 | 7.3 | 3.1 | 4.6 |
| Statues drawn, Copies around | yes | 200 | 3.9 | 35 | 29 | 117 / 83 / 0 | 0 | 2.1 | 11.3 | 7.8 | 3.7 | 5.0 |
| Statues drawn and mirrored, Copies around | yes | 200 | 4.1 | 19 | 31 | 116 / 84 / 0 | 0 | 2.1 | 12.1 | 7.8 | 3.8 | 5.3 |
| Statues drawn, Copies set anywhere | yes | 200 | 3.7 | 58 | 27 | 122 / 76 / 2 | 0 | 2.0 | 10.6 | 7.0 | 2.9 | 5.0 |
| Statues drawn, Copies set near | yes | 200 | 3.8 | 17 | 15 | 112 / 87 / 1 | 0 | 2.1 | 11.4 | 7.7 | 3.5 | 5.1 |
| Statues set, Copies around | yes | 200 | 4.3 | 18 | 40 | 118 / 81 / 1 | 0 | 2.3 | 12.9 | 8.1 | 4.2 | 5.1 |

**3 against 1 on 7 × 7:**

| Placement | Statues pushed | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Hits per battle | Copies felled per battle | Squares Statues were moved per battle |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| two rows | no | 200 | 2.5 | 129 | 3 | 200 / 0 / 0 | 0 | 2.4 | 3.8 | 2.0 | 0.8 | 0.0 |
| all drawn | no | 200 | 2.3 | 170 | 3 | 197 / 3 / 0 | 0 | 2.1 | 3.5 | 2.0 | 0.6 | 0.0 |
| Statues drawn, Copies around | no | 200 | 2.3 | 167 | 3 | 197 / 3 / 0 | 0 | 2.1 | 3.7 | 2.2 | 0.8 | 0.0 |
| Statues drawn and mirrored, Copies around | no | 200 | 2.4 | 158 | 4 | 191 / 9 / 0 | 0 | 2.1 | 3.8 | 2.3 | 0.9 | 0.0 |
| Statues drawn, Copies set anywhere | no | 200 | 2.1 | 188 | 1 | 195 / 4 / 1 | 0 | 2.0 | 3.3 | 1.7 | 0.4 | 0.0 |
| Statues drawn, Copies set near | no | 200 | 2.2 | 174 | 1 | 193 / 7 / 0 | 0 | 2.1 | 3.5 | 2.1 | 0.7 | 0.0 |
| Statues set, Copies around | no | 200 | 2.6 | 130 | 6 | 190 / 10 / 0 | 0 | 2.5 | 4.1 | 2.3 | 1.1 | 0.0 |
| two rows | yes | 200 | 2.6 | 122 | 6 | 196 / 4 / 0 | 0 | 2.5 | 4.1 | 2.1 | 0.9 | 0.7 |
| all drawn | yes | 200 | 2.3 | 158 | 4 | 199 / 1 / 0 | 0 | 2.2 | 3.6 | 1.9 | 0.6 | 1.2 |
| Statues drawn, Copies around | yes | 200 | 2.6 | 144 | 6 | 194 / 4 / 2 | 0 | 2.3 | 4.3 | 2.4 | 1.1 | 1.8 |
| Statues drawn and mirrored, Copies around | yes | 200 | 2.4 | 151 | 4 | 193 / 6 / 1 | 0 | 2.2 | 3.9 | 2.2 | 0.8 | 1.7 |
| Statues drawn, Copies set anywhere | yes | 200 | 2.2 | 178 | 2 | 193 / 5 / 2 | 0 | 2.0 | 3.4 | 2.0 | 0.6 | 1.1 |
| Statues drawn, Copies set near | yes | 200 | 2.3 | 164 | 2 | 196 / 4 / 0 | 0 | 2.1 | 3.7 | 2.2 | 0.8 | 1.6 |
| Statues set, Copies around | yes | 200 | 2.8 | 113 | 6 | 195 / 5 / 0 | 0 | 2.6 | 4.4 | 2.2 | 1.1 | 1.5 |

**1 against 1 on 7 × 7:**

| Placement | Statues pushed | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Hits per battle | Copies felled per battle | Squares Statues were moved per battle |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| two rows | no | 200 | 4.2 | 17 | 35 | 87 / 107 / 6 | 0 | 4.2 | 4.7 | 2.0 | 0.9 | 0.0 |
| all drawn | no | 200 | 2.8 | 135 | 9 | 89 / 104 / 7 | 0 | 2.8 | 2.4 | 1.5 | 0.5 | 0.0 |
| Statues drawn, Copies around | no | 200 | 3.0 | 104 | 10 | 105 / 89 / 6 | 0 | 3.0 | 2.7 | 1.8 | 0.8 | 0.0 |
| Statues drawn and mirrored, Copies around | no | 200 | 3.4 | 71 | 23 | 94 / 103 / 3 | 0 | 3.4 | 3.4 | 2.0 | 0.9 | 0.0 |
| Statues drawn, Copies set anywhere | no | 200 | 2.5 | 142 | 4 | 106 / 88 / 6 | 0 | 2.5 | 1.9 | 1.4 | 0.3 | 0.0 |
| Statues drawn, Copies set near | no | 200 | 2.8 | 114 | 8 | 96 / 92 / 12 | 0 | 2.8 | 2.4 | 1.7 | 0.7 | 0.0 |
| Statues set, Copies around | no | 200 | 3.5 | 69 | 22 | 98 / 102 / 0 | 0 | 3.5 | 3.5 | 1.8 | 0.8 | 0.0 |
| two rows | yes | 200 | 4.2 | 20 | 38 | 92 / 104 / 4 | 0 | 4.2 | 4.6 | 1.9 | 0.9 | 0.6 |
| all drawn | yes | 200 | 2.9 | 118 | 7 | 88 / 101 / 11 | 0 | 2.9 | 2.5 | 1.5 | 0.5 | 0.8 |
| Statues drawn, Copies around | yes | 200 | 3.3 | 84 | 16 | 99 / 88 / 13 | 0 | 3.3 | 3.2 | 1.9 | 0.8 | 1.3 |
| Statues drawn and mirrored, Copies around | yes | 200 | 3.7 | 46 | 28 | 97 / 99 / 4 | 0 | 3.7 | 3.9 | 2.0 | 1.0 | 1.1 |
| Statues drawn, Copies set anywhere | yes | 200 | 2.6 | 133 | 5 | 82 / 92 / 26 | 0 | 2.6 | 2.0 | 1.5 | 0.4 | 0.9 |
| Statues drawn, Copies set near | yes | 200 | 3.0 | 97 | 11 | 88 / 84 / 28 | 0 | 3.0 | 2.7 | 1.8 | 0.7 | 1.3 |
| Statues set, Copies around | yes | 200 | 3.7 | 39 | 24 | 100 / 99 / 1 | 0 | 3.7 | 3.9 | 1.9 | 0.9 | 1.2 |

**1 against 1 on 5 × 5:**

| Placement | Statues pushed | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Hits per battle | Copies felled per battle | Squares Statues were moved per battle |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| two rows | no | 200 | 3.1 | 45 | 7 | 92 / 108 / 0 | 0 | 3.1 | 2.7 | 1.8 | 0.8 | 0.0 |
| all drawn | no | 200 | 2.7 | 135 | 7 | 89 / 99 / 12 | 0 | 2.7 | 2.3 | 1.6 | 0.5 | 0.0 |
| Statues drawn, Copies around | no | 200 | 2.6 | 145 | 6 | 90 / 91 / 19 | 0 | 2.6 | 2.1 | 1.8 | 0.7 | 0.0 |
| Statues drawn and mirrored, Copies around | no | 200 | 3.2 | 108 | 18 | 92 / 99 / 9 | 0 | 3.2 | 3.0 | 1.9 | 0.9 | 0.0 |
| Statues drawn, Copies set anywhere | no | 200 | 2.8 | 134 | 8 | 69 / 114 / 17 | 0 | 2.8 | 2.5 | 1.7 | 0.6 | 0.0 |
| Statues drawn, Copies set near | no | 200 | 2.7 | 136 | 5 | 77 / 101 / 22 | 0 | 2.7 | 2.4 | 1.7 | 0.6 | 0.0 |
| Statues set, Copies around | no | 200 | 3.3 | 99 | 17 | 94 / 100 / 6 | 0 | 3.3 | 3.3 | 2.0 | 1.0 | 0.0 |
| two rows | yes | 200 | 3.4 | 23 | 9 | 89 / 109 / 2 | 0 | 3.4 | 3.0 | 1.7 | 0.7 | 0.7 |
| all drawn | yes | 200 | 2.7 | 128 | 6 | 70 / 96 / 34 | 0 | 2.7 | 2.1 | 1.7 | 0.5 | 1.0 |
| Statues drawn, Copies around | yes | 200 | 2.8 | 123 | 8 | 92 / 85 / 23 | 0 | 2.8 | 2.4 | 1.7 | 0.6 | 1.2 |
| Statues drawn and mirrored, Copies around | yes | 200 | 3.2 | 87 | 13 | 92 / 87 / 21 | 0 | 3.2 | 3.0 | 1.9 | 0.8 | 1.4 |
| Statues drawn, Copies set anywhere | yes | 200 | 2.7 | 134 | 7 | 61 / 100 / 39 | 0 | 2.7 | 2.2 | 1.7 | 0.5 | 1.1 |
| Statues drawn, Copies set near | yes | 200 | 2.7 | 132 | 6 | 78 / 86 / 36 | 0 | 2.7 | 2.2 | 1.7 | 0.5 | 1.2 |
| Statues set, Copies around | yes | 200 | 3.0 | 98 | 11 | 90 / 87 / 23 | 0 | 3.0 | 2.7 | 1.9 | 0.8 | 1.3 |

**Limits:** the AI does not keep a Copy back as a guard and sets Copies only to attack; passives and upgrades that speak of damage do nothing in this battle; one seed and 200 battles per row, so a difference of under about 15 battles between two rows is noise. Why draws rise with Statues that can be pushed was not traced.

**Observations** (indications):

- *It is a race in every placement.* With Statues that stand 1 hit the first one falls in round 2.0 to 2.5 in three against three, whatever the placement.
- *Placements without two sides are shorter, not longer.* Three against three: 11 of 200 battles end before round 3 with two rows, 34 to 68 with the other placements; one against one on 7 × 7: 17 against 69 to 142. A drawn Statue often stands within reach of an enemy Copy from the start.
- *Of the placements without sides,* Statues set by the sides and Statues mirrored hold longest (one against one on 7 × 7: 69 and 71 battles under 3 rounds, against 104 to 142 for the rest); Copies set anywhere are the shortest.
- *5 × 5 is not mended by them:* 87 to 145 of 200 battles end before round 3 in every placement but two rows (45 and 23), which this board had been closed for.
- *A Statue that can be pushed 1 square* lengthens the battles a little (three against three: 0.3 to 0.6 rounds, 4 to 24 fewer battles under 3 rounds) and is used: about 5 squares per battle in three against three. In one against one it brings more draws (up to 39 of 200 on 5 × 5).
- *Three against one does not stand:* the single monster loses 190 to 200 of 200 battles, 113 to 188 of them before round 3.
- *Side one,* which wins every tie in Tempo, wins more often in three against three (102 to 122 against 76 to 97).
- *What was not varied:* the hits a Statue stands, the Copies at the start, a least distance between a Statue and the enemy at the start.

## S058 · 2026-12-09 · the statue battle: Statues set by Tempo on a board that is not mirrored, by stage

**Asked for by the user:** three against three on 7 × 7 and one against one on 5 × 5, with a board whose Blocks and Currents are drawn anywhere, Statues set by hand and Copies that come beside their Statue, at every stage.

**Setup:** `tools/sim_statues.gd -- set_tempo+drawn`, seed 58, 200 battles per row, the AI on both sides, monsters at the first step of each stage (ranks 0, 4, 8, 12), the first rises on skills. Statues are set in the order of Tempo, the highest first; the AI sets one as far from the enemy Statues as it can. A Copy comes on the first free square north, west, south, east of its Statue, or not at all. As in [S057](#s057--2026-12-09--the-statue-battle-seven-placements-statues-that-stand-or-can-be-pushed): 2 Copies at one time, 1 at the start, a new one after 2 rounds, a Statue that stands 1 hit and cannot be moved; a push moves the whole row, which S057 did not have yet.

| Battle | Stage | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Hits per battle | Copies felled per battle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 against 3, 7 × 7 | Qi Gathering 1 | 200 | 3.7 | 42 | 18 | 98 / 101 / 1 | 0 | 2.2 | 10.7 | 6.8 | 3.1 |
| 3 against 3, 7 × 7 | Foundation 1 | 200 | 3.8 | 34 | 24 | 118 / 81 / 1 | 0 | 2.1 | 10.8 | 7.3 | 3.4 |
| 3 against 3, 7 × 7 | Core 1 | 200 | 3.8 | 42 | 28 | 119 / 81 / 0 | 0 | 2.1 | 11.6 | 7.4 | 3.5 |
| 3 against 3, 7 × 7 | Immortal 1 | 200 | 3.8 | 35 | 20 | 105 / 95 / 0 | 0 | 2.2 | 11.8 | 7.7 | 3.7 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | 200 | 2.8 | 120 | 7 | 109 / 85 / 6 | 0 | 2.8 | 2.2 | 1.9 | 0.9 |
| 1 against 1, 5 × 5 | Foundation 1 | 200 | 2.8 | 112 | 4 | 108 / 85 / 7 | 0 | 2.8 | 2.3 | 1.9 | 0.9 |
| 1 against 1, 5 × 5 | Core 1 | 200 | 2.8 | 112 | 6 | 94 / 95 / 11 | 0 | 2.8 | 2.7 | 1.8 | 0.8 |
| 1 against 1, 5 × 5 | Immortal 1 | 200 | 2.8 | 117 | 5 | 91 / 103 / 6 | 0 | 2.8 | 2.5 | 1.8 | 0.7 |

**Limits:** as in S057; one seed and 200 battles per row; the tool does not write down which side set first, so the worth of Tempo in setting is not in these rows. No battle was traced.

**Observations** (indications):

- *Three against three holds the length the user named:* 3.7 to 3.8 rounds in the mean at every stage, 34 to 42 of 200 battles under 3 rounds and 18 to 28 over 5. The first Statue still falls in round 2.1 to 2.2.
- *One against one on 5 × 5 stays short:* 2.8 rounds at every stage, 112 to 120 of 200 battles under 3 rounds. Setting the Statue by hand does not mend that board.
- *The stage changes next to nothing:* length, hits and Copies felled are the same from Qi Gathering to Immortal. What a monster gains with its stages (HP, damage, auras, most passives) does nothing in this battle, and nothing has taken its place yet.
- *Side one* wins more often at Foundation and Core in three against three (118 and 119 against 81) and not at Qi Gathering and Immortal (98 against 101, 105 against 95); in one against one it leads at the first two stages (109 and 108 against 85).

## S059 · 2026-12-09 · the statue battle: stages against each other

**Asked for by the user:** whether the stages make a difference: Qi Gathering against Foundation, Core and Immortal. That a battle is no longer at a higher stage is fine; a lower stage must not win easily against a higher one.

**Setup:** as [S058](#s058--2026-12-09--the-statue-battle-statues-set-by-tempo-on-a-board-that-is-not-mirrored-by-stage), with two changes: the Statue of the slowest monster is set first and that of the fastest last, and the two sides may stand at different ranks. `tools/sim_statues.gd -- set_tempo+drawn … <rank a>:<rank b>`, seed 59, 200 battles per row; every pair of stages in both seatings. A tie in Tempo goes to side one.

| Battle | Side one | Side two | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Hits per battle | Copies felled per battle | The side that set last won |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 against 3, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | 200 | 3.9 | 36 | 24 | 113 / 87 / 0 | 0 | 2.1 | 11.1 | 7.4 | 3.4 | 142 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Immortal 1 | 200 | 3.7 | 49 | 21 | 102 / 98 / 0 | 0 | 2.1 | 11.7 | 7.4 | 3.3 | 114 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Foundation 1 | 200 | 3.7 | 43 | 18 | 65 / 135 / 0 | 0 | 2.2 | 10.7 | 7.2 | 3.4 | 131 of 200 |
| 3 against 3, 7 × 7 | Foundation 1 | Qi Gathering 1 | 200 | 3.8 | 36 | 25 | 129 / 71 / 0 | 0 | 2.2 | 11.4 | 7.3 | 3.3 | 143 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Core 1 | 200 | 3.6 | 44 | 13 | 53 / 147 / 0 | 0 | 2.2 | 10.5 | 7.0 | 3.2 | 137 of 200 |
| 3 against 3, 7 × 7 | Core 1 | Qi Gathering 1 | 200 | 3.6 | 41 | 16 | 153 / 47 / 0 | 0 | 2.1 | 11.2 | 7.0 | 3.0 | 155 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Immortal 1 | 200 | 3.5 | 44 | 10 | 40 / 160 / 0 | 0 | 2.1 | 10.2 | 6.7 | 2.9 | 155 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Qi Gathering 1 | 200 | 3.5 | 44 | 13 | 171 / 28 / 1 | 0 | 2.1 | 11.2 | 6.9 | 3.1 | 169 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Qi Gathering 1 | 200 | 2.9 | 111 | 9 | 106 / 92 / 2 | 0 | 2.9 | 2.5 | 1.9 | 0.8 | 141 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Immortal 1 | 200 | 3.0 | 111 | 14 | 96 / 99 / 5 | 0 | 3.0 | 3.2 | 1.8 | 0.7 | 104 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Foundation 1 | 200 | 3.0 | 102 | 13 | 85 / 108 / 7 | 0 | 3.0 | 2.7 | 1.9 | 0.9 | 134 of 200 |
| 1 against 1, 5 × 5 | Foundation 1 | Qi Gathering 1 | 200 | 2.9 | 119 | 8 | 112 / 78 / 10 | 0 | 2.9 | 2.4 | 2.0 | 0.9 | 145 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Core 1 | 200 | 2.8 | 111 | 6 | 63 / 127 / 10 | 0 | 2.8 | 2.6 | 1.8 | 0.7 | 124 of 200 |
| 1 against 1, 5 × 5 | Core 1 | Qi Gathering 1 | 200 | 3.0 | 109 | 15 | 116 / 71 / 13 | 0 | 3.0 | 2.8 | 1.9 | 0.9 | 126 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Immortal 1 | 200 | 2.7 | 126 | 7 | 59 / 135 / 6 | 0 | 2.7 | 2.4 | 1.8 | 0.8 | 130 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Qi Gathering 1 | 200 | 2.8 | 121 | 7 | 135 / 55 / 10 | 0 | 2.8 | 2.2 | 1.9 | 0.8 | 131 of 200 |

**The higher stage wins,** both seatings together (400 battles each):

| Qi Gathering 1 against | 3 against 3 | 1 against 1 |
|---|---|---|
| Foundation 1 | 264 of 400 (66 %) | 220 of 400 (55 %) |
| Core 1 | 300 of 400 (75 %) | 243 of 400 (61 %) |
| Immortal 1 | 331 of 400 (83 %) | 270 of 400 (68 %) |

**Limits:** as in S057; one seed and 200 battles per row. What of a higher stage wins (AP, Tempo, more skills, wider shapes) was not taken apart. The side that set last is the side of the fastest monster, which also acts first in every round: the last column cannot tell the two apart.

**Observations** (indications):

- *The stages make a difference, and it grows with the distance:* against Qi Gathering the higher stage wins 66 %, 75 % and 83 % of the battles of three against three, and 55 %, 61 % and 68 % in one against one. A lower stage does not win easily; in one against one it still wins about one battle in three against Immortal.
- *The length does not change with it:* 3.5 to 3.9 rounds in three against three, 2.7 to 3.0 in one against one, in every pairing.
- *Tempo weighs much at the first stage:* with both sides at Qi Gathering 1 the side of the fastest monster, which sets last and acts first, wins 142 of 200 battles in three against three and 141 of 200 in one against one; at Immortal 1 against Immortal 1 it is 114 and 104 of 200.
- *The seat matters little beside the stage:* the higher stage wins on either side (three against three: 135 and 129, 147 and 153, 160 and 171 of 200).

## S060 · 2026-12-09 · the statue battle: who sets last, who acts first

**Asked for by the user,** after [S059](#s059--2026-12-09--the-statue-battle-stages-against-each-other): with equal teams at Qi Gathering 1 the side of the fastest monster won 7 battles of 10; it sets its Statue last and acts first, and the row could not tell the two apart.

**Setup:** as S059, both sides at Qi Gathering 1, seeds 59 and 60, 200 battles per row; once with the order of the game (the slowest sets first, the fastest last) and once turned round for the measurement (`+fastfirst`: the fastest sets first). The order of the turns is the same in both.

| Battle | Seed | The fastest sets | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | The side that set last won | The side of the fastest monster won |
|---|---|---|---|---|---|---|---|---|---|---|
| 3 against 3, 7 × 7 | 59 | last | 200 | 3.9 | 36 | 24 | 113 / 87 / 0 | 0 | 142 of 200 | 142 of 200 |
| 3 against 3, 7 × 7 | 60 | last | 200 | 3.8 | 37 | 27 | 116 / 84 / 0 | 0 | 127 of 200 | 127 of 200 |
| 3 against 3, 7 × 7 | 59 | first | 200 | 3.7 | 48 | 20 | 104 / 96 / 0 | 0 | 85 of 200 | 133 of 200 |
| 3 against 3, 7 × 7 | 60 | first | 200 | 3.8 | 47 | 27 | 103 / 97 / 0 | 0 | 83 of 200 | 134 of 200 |
| 1 against 1, 5 × 5 | 59 | last | 200 | 2.9 | 111 | 9 | 106 / 92 / 2 | 0 | 141 of 200 | 141 of 200 |
| 1 against 1, 5 × 5 | 60 | last | 200 | 2.6 | 129 | 5 | 97 / 91 / 12 | 0 | 126 of 200 | 126 of 200 |
| 1 against 1, 5 × 5 | 59 | first | 200 | 2.8 | 119 | 9 | 107 / 89 / 4 | 0 | 61 of 200 | 135 of 200 |
| 1 against 1, 5 × 5 | 60 | first | 200 | 2.6 | 132 | 7 | 97 / 98 / 5 | 0 | 52 of 200 | 143 of 200 |

**The side of the fastest monster wins,** both seeds together (400 battles each):

| Battle | The fastest sets last | The fastest sets first |
|---|---|---|
| 3 against 3 | 269 of 400 (67 %) | 267 of 400 (67 %) |
| 1 against 1 | 267 of 400 (67 %) | 278 of 400 (70 %) |

**Limits:** as in S057. The AI sets a Statue as far from the enemy Statues as it can and reads nothing more from what stands; a person who sets last may get more out of it.

**Observations** (indications):

- *It is the order of the turns, not the order of setting:* the side of the fastest monster wins two battles of three whether it sets last or first. As the AI sets, setting later is worth nothing that can be measured.
- *Tempo is strong at Qi Gathering 1:* 67 to 70 % for the side that acts first, with equal teams. At Immortal 1 it was 57 and 52 % in S059.
- *Length is the same* in both orders (3.7 to 3.9 rounds, 2.6 to 2.9).

## S061 · 2026-12-09 · the statue battle: Copies with HP

**Asked for by the user:** to try, before the old battle is taken out, Copies with HP: an announced attack deals damage to Copies and a hit to a Statue, and a skill that acts at once deals damage to Copies.

**Setup:** `tools/sim_statues.gd -- <copy hp> …`, seed 61, 200 battles per row, the AI on both sides; the one placement that is left (a board without sides, Statues set by hand with the slowest first, Copies beside their Statue), a push moves the whole row, 2 Copies at one time, 1 at the start, a new one after 2 rounds, a Statue that stands 1 hit and cannot be moved. *One hit:* as in S058 to S060. *Small numbers:* a Copy has a third of the HP of its monster and an announced attack deals half its damage, both rounded up. *Numbers of the cards:* HP and damage as they are. The AI was given the HP of a Copy to weigh and nothing else.

| Battle | Side one | Side two | Copies | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Hits per battle | Copies felled per battle | The side of the fastest monster won |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 against 3, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | one hit | 200 | 4.0 | 34 | 31 | 120 / 80 / 0 | 0 | 2.1 | 11.7 | 7.4 | 3.4 | 139 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | HP, small numbers | 200 | 4.6 | 28 | 52 | 98 / 102 / 0 | 0 | 2.3 | 12.1 | 18.1 | 5.4 | 113 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | HP, numbers of the cards | 200 | 3.8 | 47 | 18 | 112 / 87 / 1 | 0 | 2.1 | 11.3 | 19.2 | 1.6 | 137 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Immortal 1 | one hit | 200 | 3.8 | 38 | 23 | 98 / 101 / 1 | 0 | 2.2 | 11.9 | 7.8 | 3.7 | 105 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Immortal 1 | HP, small numbers | 200 | 4.3 | 25 | 38 | 97 / 103 / 0 | 0 | 2.3 | 11.3 | 22.3 | 5.8 | 90 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Immortal 1 | HP, numbers of the cards | 200 | 3.8 | 44 | 25 | 95 / 104 / 1 | 0 | 2.2 | 12.2 | 28.9 | 2.3 | 97 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Immortal 1 | one hit | 200 | 3.5 | 48 | 17 | 44 / 156 / 0 | 0 | 2.1 | 10.8 | 7.0 | 3.1 | 149 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Immortal 1 | HP, small numbers | 200 | 3.8 | 29 | 18 | 7 / 193 / 0 | 0 | 2.1 | 9.6 | 16.4 | 4.6 | 176 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Immortal 1 | HP, numbers of the cards | 200 | 3.5 | 44 | 10 | 32 / 168 / 0 | 0 | 2.1 | 10.3 | 19.8 | 1.8 | 153 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Qi Gathering 1 | one hit | 200 | 3.7 | 33 | 19 | 156 / 44 / 0 | 0 | 2.1 | 11.2 | 7.2 | 3.3 | 150 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Qi Gathering 1 | HP, small numbers | 200 | 3.6 | 30 | 9 | 192 / 7 / 1 | 0 | 2.2 | 9.3 | 15.3 | 4.1 | 184 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Qi Gathering 1 | HP, numbers of the cards | 200 | 3.8 | 29 | 17 | 180 / 20 / 0 | 0 | 2.2 | 11.6 | 21.9 | 2.2 | 172 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Qi Gathering 1 | one hit | 200 | 2.7 | 113 | 3 | 97 / 97 / 6 | 0 | 2.7 | 2.2 | 1.8 | 0.8 | 140 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Qi Gathering 1 | HP, small numbers | 200 | 3.3 | 89 | 16 | 91 / 107 / 2 | 0 | 3.3 | 2.8 | 3.9 | 1.0 | 116 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Qi Gathering 1 | HP, numbers of the cards | 200 | 2.8 | 111 | 7 | 91 / 103 / 6 | 0 | 2.8 | 2.3 | 3.7 | 0.1 | 141 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Immortal 1 | one hit | 200 | 2.7 | 125 | 7 | 89 / 96 / 15 | 0 | 2.7 | 2.5 | 1.9 | 0.8 | 93 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Immortal 1 | HP, small numbers | 200 | 3.0 | 108 | 11 | 95 / 99 / 6 | 0 | 3.0 | 2.5 | 4.4 | 0.9 | 95 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Immortal 1 | HP, numbers of the cards | 200 | 2.8 | 119 | 4 | 91 / 105 / 4 | 0 | 2.8 | 2.6 | 4.8 | 0.2 | 103 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Immortal 1 | one hit | 200 | 2.8 | 120 | 7 | 52 / 136 / 12 | 0 | 2.8 | 2.4 | 1.8 | 0.8 | 126 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Immortal 1 | HP, small numbers | 200 | 2.8 | 119 | 11 | 40 / 152 / 8 | 0 | 2.8 | 2.3 | 3.8 | 0.8 | 126 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Immortal 1 | HP, numbers of the cards | 200 | 2.8 | 118 | 6 | 57 / 137 / 6 | 0 | 2.8 | 2.5 | 4.5 | 0.2 | 126 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Qi Gathering 1 | one hit | 200 | 2.7 | 117 | 5 | 136 / 58 / 6 | 0 | 2.7 | 2.2 | 1.8 | 0.8 | 131 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Qi Gathering 1 | HP, small numbers | 200 | 2.9 | 102 | 7 | 153 / 41 / 6 | 0 | 2.9 | 2.2 | 3.7 | 1.0 | 131 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Qi Gathering 1 | HP, numbers of the cards | 200 | 2.7 | 113 | 5 | 138 / 54 / 8 | 0 | 2.7 | 2.3 | 4.3 | 0.2 | 131 of 200 |

**Immortal 1 wins against Qi Gathering 1,** both seatings together (400 battles each):

| Copies | 3 against 3 | 1 against 1 |
|---|---|---|
| one hit | 312 of 400 (78 %) | 272 of 400 (68 %) |
| HP, small numbers | 385 of 400 (96 %) | 305 of 400 (76 %) |
| HP, numbers of the cards | 348 of 400 (87 %) | 275 of 400 (69 %) |

**Limits:** as in S057; one seed and 200 battles per row. “Hits per battle” counts every loss of HP with HP and cannot be compared across the three. Neighbouring stages were not set against each other with HP.

**Observations** (indications):

- *With small numbers Copies fall and the battle grows a little:* 5.4 to 5.8 Copies fall per battle of three against three against 3.4 to 3.7 with one hit; the battle takes 4.3 to 4.6 rounds against 3.8 to 4.0, with 25 to 28 of 200 under 3 rounds and 38 to 52 over 5. One against one takes 3.0 to 3.3 rounds against 2.7.
- *With the numbers of the cards Copies hardly fall* (1.6 to 2.3 per battle of three against three, 0.1 to 0.2 in one against one): the battle is that of one hit with Copies that stay.
- *Small numbers take from the lead of Tempo:* with equal teams at Qi Gathering 1 the side of the fastest monster wins 113 of 200 battles of three against three against 139 with one hit, and 116 against 140 in one against one.
- *They widen the gap between the stages:* Immortal against Qi Gathering wins 96 % of three against three with small numbers against 78 % with one hit; in one against one 76 % against 68 %. HP and damage grow with the stage and now count again.
- *The first Statue falls as early as before* (round 2.1 to 2.3 in three against three).

## S062 · 2026-12-09 · the battle after the cut: stages against each other, three against one

**Asked for by the user** as the last step of the rebuild: content anew, then measured, stages against each other and three against one.

**Setup:** `tools/sim.gd -- <team> <size> <battles> <seed> <rank> [tamers]` at commit 146f48a, the AI on both sides; the battle of Statues and Copies with the twelve shapes, the Statue branch (monsters draw its nodes among the others) and the content filled in. 200 battles per row. Rows of three against one, one against one and three against three at Qi Gathering 1: one process, seed 62. The other rows of three against three: four processes of 50 battles, seeds 62 to 65, summed (a first run of them with one process was stopped at a time limit and gave no row). “Losses” counts every loss of HP and every hit on a Statue. The AI lays no terrain with tamer skills, keeps no Copy back as a guard and does not use Quick Hand.

| Battle | Side one | Side two | Tamers | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Losses per battle | Copies felled per battle | Tamer skills per battle | The side of the fastest monster won |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 against 3, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | yes | 200 | 4.4 | 26 | 46 | 100 / 100 / 0 | 0 | 2.3 | 12.4 | 17.9 | 5.2 | 1.0 | 93 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | no | 200 | 4.3 | 31 | 45 | 121 / 78 / 1 | 0 | 2.2 | 12.1 | 17.3 | 5.1 | 0.0 | 114 of 200 |
| 3 against 3, 7 × 7 | Foundation 1 | Foundation 1 | yes | 200 | 4.1 | 38 | 42 | 95 / 105 / 0 | 0 | 2.2 | 12.0 | 20.2 | 5.3 | 2.0 | 106 of 200 |
| 3 against 3, 7 × 7 | Core 1 | Core 1 | yes | 200 | 4.9 | 29 | 60 | 111 / 89 / 0 | 0 | 2.2 | 16.2 | 30.7 | 8.7 | 6.8 | 98 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Immortal 1 | yes | 200 | 5.3 | 13 | 79 | 100 / 100 / 0 | 0 | 2.2 | 19.4 | 36.6 | 10.3 | 8.3 | 101 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Immortal 1 | no | 200 | 5.7 | 3 | 97 | 98 / 101 / 1 | 0 | 2.6 | 19.4 | 40.1 | 10.9 | 0.0 | 105 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Foundation 1 | yes | 200 | 4.0 | 50 | 33 | 40 / 160 / 0 | 0 | 2.3 | 10.8 | 17.1 | 4.6 | 1.5 | 121 of 200 |
| 3 against 3, 7 × 7 | Foundation 1 | Core 1 | yes | 200 | 3.8 | 54 | 34 | 19 / 181 / 0 | 0 | 2.0 | 11.2 | 20.9 | 5.6 | 3.5 | 105 of 200 |
| 3 against 3, 7 × 7 | Core 1 | Immortal 1 | yes | 200 | 4.5 | 25 | 51 | 66 / 134 / 0 | 0 | 2.0 | 15.5 | 29.7 | 8.3 | 6.9 | 114 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Immortal 1 | yes | 200 | 3.0 | 79 | 7 | 2 / 198 / 0 | 0 | 1.9 | 8.2 | 14.6 | 4.0 | 2.8 | 178 of 200 |
| 3 against 3, 7 × 7 | Immortal 1 | Qi Gathering 1 | yes | 200 | 2.9 | 73 | 1 | 199 / 1 / 0 | 0 | 1.9 | 8.8 | 14.4 | 3.8 | 2.8 | 195 of 200 |
| 3 against 1, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | yes | 200 | 2.5 | 134 | 5 | 198 / 2 / 0 | 0 | 2.4 | 4.0 | 4.5 | 1.0 | 0.9 | 170 of 200 |
| 3 against 1, 7 × 7 | Qi Gathering 1 | Foundation 1 | yes | 200 | 2.5 | 140 | 3 | 189 / 11 / 0 | 0 | 2.3 | 4.6 | 5.2 | 1.0 | 1.4 | 131 of 200 |
| 3 against 1, 7 × 7 | Qi Gathering 1 | Core 1 | yes | 200 | 3.6 | 78 | 29 | 139 / 61 / 0 | 0 | 2.5 | 7.3 | 10.3 | 2.9 | 2.8 | 104 of 200 |
| 3 against 1, 7 × 7 | Qi Gathering 1 | Immortal 1 | yes | 200 | 3.7 | 75 | 30 | 123 / 77 / 0 | 0 | 2.2 | 7.5 | 9.9 | 2.7 | 3.0 | 81 of 200 |
| 3 against 1, 7 × 7 | Foundation 1 | Immortal 1 | yes | 200 | 3.5 | 95 | 29 | 136 / 64 / 0 | 0 | 2.1 | 7.4 | 11.0 | 2.9 | 3.4 | 92 of 200 |
| 3 against 1, 7 × 7 | Immortal 1 | Immortal 1 | yes | 200 | 2.1 | 152 | 0 | 198 / 2 / 0 | 0 | 2.0 | 4.8 | 7.0 | 1.2 | 3.9 | 166 of 200 |
| 1 against 1, 5 × 5 | Qi Gathering 1 | Qi Gathering 1 | yes | 200 | 2.9 | 123 | 13 | 100 / 94 / 6 | 0 | 2.9 | 2.6 | 3.7 | 0.8 | 0.9 | 87 of 200 |
| 1 against 1, 5 × 5 | Immortal 1 | Immortal 1 | yes | 200 | 2.6 | 137 | 13 | 114 / 86 / 0 | 0 | 2.6 | 3.7 | 5.8 | 1.2 | 3.5 | 116 of 200 |

**What the rows show:**

- **Every battle ends.** Three against three takes 4.1 to 5.3 rounds with equal stages and grows with the stage: at Immortal 79 of 200 battles last longer than 5 rounds (97 without tamers), at Qi Gathering 46.
- **A higher stage wins clearly,** one stage apart already: Foundation beats Qi Gathering in 160 of 200, Core beats Foundation in 181, Immortal beats Core in 134. Immortal against Qi Gathering: 397 of 400.
- **With equal stages the sides are even** with tamers (100 / 100, 95 / 105, 111 / 89, 100 / 100). Without tamers at Qi Gathering side one won 121 of 200; one row each.
- **Three against one:** the one loses at the same stage (2 of 200, at Qi Gathering and at Immortal) and one stage above (11 of 200). Two and three stages above it wins about a third (61 and 77 of 200).
- **One against one** ends before round 3 in 123 and 137 of 200 battles.
- **The first Statue falls in round 2** in every row of three against three.

**Limits:** one seed, or four small ones, per row: a difference of a few battles between two rows means nothing. The AI plays both sides; nobody played these battles. Indications only, no approval of a rule or a number.

## S063 · 2026-12-09 · Qi Gathering 1 against Core 1, Core 1 against Core 1

**Asked for by the user:** with the rules as they stand, Qi Gathering 1 against Core 1 and Core 1 against Core 1, one against one and three against three.

**Setup:** `tools/sim.gd -- <team> <size> 50 <seed> <rank> tamers` at commit 66fc8f4, the AI on both sides, with tamers; four processes of 50 battles per row, seeds 63 to 66, summed. Since [S062](#s062--2026-12-09--the-battle-after-the-cut-stages-against-each-other-three-against-one): a Statue trait for every Kin, the special shapes (Wail, Slam and Slash have one), a step out of an announced attack costs as any step, Aloft means “cannot be held”. The AI does not set Chosen Call, lays no terrain with tamer skills, keeps no Copy back as a guard and does not use Quick Hand.

| Battle | Side one | Side two | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Losses per battle | Copies felled per battle | Tamer skills per battle | The side of the fastest monster won |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 against 1, 5 × 5 | Qi Gathering 1 | Core 1 | 200 | 2.3 | 160 | 4 | 30 / 168 / 2 | 0 | 2.3 | 1.9 | 3.2 | 0.7 | 1.9 | 116 of 200 |
| 1 against 1, 5 × 5 | Core 1 | Core 1 | 200 | 3.0 | 117 | 16 | 109 / 91 / 0 | 0 | 3.0 | 3.6 | 5.7 | 1.2 | 3.2 | 115 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Core 1 | 200 | 3.2 | 68 | 10 | 6 / 194 / 0 | 0 | 2.0 | 9.2 | 15.6 | 4.1 | 2.7 | 142 of 200 |
| 3 against 3, 7 × 7 | Core 1 | Core 1 | 200 | 5.1 | 21 | 74 | 98 / 100 / 2 | 0 | 2.2 | 16.3 | 31.8 | 9.2 | 6.9 | 103 of 200 |

**What the rows show:**

- **Every battle ends.**
- **Core 1 against Core 1:** one against one takes 3.0 rounds and 117 of 200 battles end before round 3; three against three takes 5.1 rounds and 74 of 200 last longer than 5. The sides are even (109 / 91 and 98 / 100).
- **Qi Gathering 1 against Core 1:** Core wins 168 of 200 one against one and 194 of 200 three against three. The lower stage wins more often with one monster (30 of 200) than with three (6 of 200).
- **Against S062** (Core 1 against Core 1, three against three: 4.9 rounds, 60 over 5): 5.1 rounds and 74 over 5; within what one row of 200 can move.

**Limits:** four seeds of 50 battles per row; the AI plays both sides; nobody played these battles. Indications only, no approval of a rule or a number.

## S064 · 2026-12-09 · after the mending of the progression: Qi Gathering 1 and Core 1, one against one and three against three

**Asked for by the user,** after the agent mended what its review of the progression found.

**Setup:** `tools/sim.gd -- <team> <size> 50 <seed> <rank> tamers` at commit 99331ff with the changes of the mending not yet committed, the AI on both sides, with tamers; four processes of 50 battles per row, seeds 64 to 67, summed; the means are the means of the four rows. Since [S063](#s063--2026-12-09--qi-gathering-1-against-core-1-core-1-against-core-1): every monster has the announced attack of its Element from the start, without a place; Vanguard and Firm Stone open at Foundation, Third Copy and Quick Call at Core; every Copy a Statue misses comes together; Retaliation, Last Call and Wrath act on a hit and the traits changed their Elements; skills and upgrades mended; Now! acts on Copies only, Again! gives no turn after an announcement, a second use of a tamer skill opens at Core. The AI does not set Chosen Call, lays no terrain with tamer skills, keeps no Copy back as a guard and does not use Quick Hand.

| Battle | Side one | Side two | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Not ended | First Statue falls (mean round) | Announced per battle | Losses per battle | Copies felled per battle | Tamer skills per battle | The side of the fastest monster won |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 against 1, 5 × 5 | Qi Gathering 1 | Qi Gathering 1 | 200 | 3.1 | 104 | 19 | 91 / 102 / 7 | 0 | 3.1 | 3.0 | 3.8 | 0.9 | 1.0 | 105 of 200 |
| 1 against 1, 5 × 5 | Core 1 | Core 1 | 200 | 2.6 | 140 | 5 | 102 / 95 / 3 | 0 | 2.6 | 2.6 | 4.8 | 0.9 | 3.3 | 110 of 200 |
| 3 against 3, 7 × 7 | Qi Gathering 1 | Qi Gathering 1 | 200 | 4.7 | 24 | 55 | 92 / 107 / 1 | 0 | 2.3 | 13.4 | 19.9 | 6.2 | 1.1 | 93 of 200 |
| 3 against 3, 7 × 7 | Core 1 | Core 1 | 200 | 4.8 | 27 | 60 | 97 / 102 / 1 | 0 | 2.5 | 15.9 | 32.5 | 9.4 | 6.9 | 105 of 200 |

**What the rows show:**

- **Every battle ends,** and the sides are even in every row.
- **One against one at Qi Gathering 1:** 3.1 rounds, 104 of 200 under 3 and 19 over 5 (S062, one seed: 2.9, 123 and 13).
- **One against one at Core 1:** 2.6 rounds, 140 of 200 under 3 and 5 over 5 (S063: 3.0, 117 and 16): shorter than before, against what is wanted. The series does not say which change did it.
- **Three against three:** 4.7 rounds at Qi Gathering 1 (24 under 3, 55 over 5; S062: 4.4, 26 and 46) and 4.8 at Core 1 (27 under 3, 60 over 5; S063: 5.1, 21 and 74).
- **Less than one Copy is felled** per battle of one against one, as before.

**Limits:** four seeds of 50 battles per row, other seeds than in S062 and S063; the AI plays both sides; nobody played these battles. Indications only, no approval of a rule or a number.

## S065 · 2026-12-10 · before the rework of the progression: every stage, the species, the Statue nodes

**Asked for by the user,** as the base for the rework of the progression of the monsters.

**Setup:** `tools/sim.gd -- 1 5 <battles> <seed> <rank> [tamers] detail` at commit 8d9124f, the tool already with its new options; one against one on 5 × 5, the AI on both sides, monsters and nodes drawn at random; many processes with different seeds, summed.

| Rank | Tamers | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw |
|---|---|---|---|---|---|---|
| 0 (Qi Gathering 1) | no | 1600 | 2.65 | 1043 | 45 | 884 / 681 / 35 |
| 4 (Foundation 1) | no | 1600 | 2.81 | 963 | 77 | 805 / 745 / 50 |
| 8 (Core 1) | no | 1600 | 2.92 | 894 | 104 | 827 / 714 / 59 |
| 12 (Immortal 1) | no | 1600 | 2.87 | 899 | 83 | 732 / 822 / 46 |
| 0 | yes | 800 | 2.56 | 558 | 17 | 406 / 374 / 20 |
| 4 | yes | 800 | 2.69 | 536 | 31 | 402 / 375 / 23 |
| 8 | yes | 800 | 2.69 | 514 | 33 | 413 / 370 / 17 |
| 12 | yes | 800 | 2.53 | 582 | 27 | 391 / 398 / 11 |

**What the rows show:**

- **Most battles end in round 2** at every stage: 56 to 65 of 100 without tamers, up to 73 with tamers at Immortal 1, where 7 battles ended in round 1.
- **The side of the fastest monster won** 1150 of 1600 battles at rank 0.
- **Species by wins, rank 0:** Driftwisp 74.7 of 100, Galewing 72.9, Emberfang 67.9, Emberspit 56.6, Mirefang 50.3, all others 35 to 37: the order of their Tempo. Rank 8: Driftwisp 66, Emberfang 60, Mirefang 38.5, Brinemaw 37, Stoneward 30. Rank 12: Driftwisp 60, Stoneward 34, Brinemaw 28.
- **Stat branches** all between 44 and 51 of 100; blueprint Swift 51 to 53, Sturdy 42 to 45.
- **Statue nodes taken, rank 8:** none 39.9 of 100 wins, one 49.0, two 57.8, three 66.3. Rank 12: none 40.5, two 58.3, four 73.7.
- **Single nodes, share of wins of those who took them:** Vanguard 61 to 64, Quick Call 62 to 63, Third Copy 63, Hale Call 65, Firm Stone 55 to 58, Loose Plinth 41 to 44, Sworn Plinth 43.5, Surefooted 39, Stubborn 47.
- **Skills hardly used by the AI:** Recall never, Wall 25 uses in 390 battles that carried it, Rend 40 in 248, Slam 45 in 160.

**Limits:** the AI plays both sides and looks one turn ahead; the share of a node also holds the worth of the stage and of what else was drawn; nobody played these battles. Indications only, no approval of a rule or a number.

## S066 · 2026-12-10 · the worth of a point of HP, AP and Tempo; other base values tried

**Asked for by the user:** measure what a point of each stat is worth before the start stats are set.

**Setup:** `tools/sim.gd -- 1 5 <battles> <seed> <rank> mirror give=<what>` at commit 8d9124f: both sides fight with the same monster, one side gets the gift for nothing, the side changes with every battle. An even share is half of the battles that are no draw, 47.5 to 49 of 100. Rows with `both=` give the gift to both sides. 1200 battles per row at rank 0, 600 at rank 8.

| Rank | Gift | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | The side with the gift won (of 100) |
|---|---|---|---|---|---|---|---|
| 0 | none | 1200 | 2.57 | 836 | 39 | 851 / 310 / 39 | — |
| 0 | +1 HP of a Copy | 1200 | 2.53 | 846 | 32 | 848 / 309 / 43 | 48.6 |
| 0 | +1 AP | 1200 | 2.51 | 876 | 25 | 838 / 322 / 40 | 54.6 |
| 0 | +1 Tempo | 1200 | 2.57 | 838 | 42 | 559 / 604 / 37 | 74.1 |
| 0 | +2 Tempo | 1200 | 2.55 | 835 | 38 | 558 / 604 / 38 | 75.2 |
| 0 | +1 announced damage | 1200 | 2.57 | 837 | 40 | 862 / 300 / 38 | 48.6 |
| 0 | +1 damage at once | 1200 | 2.65 | 806 | 47 | 811 / 350 / 39 | 52.0 |
| 8 | none | 600 | 3.33 | 271 | 68 | 380 / 193 / 27 | — |
| 8 | +1 HP of a Copy | 600 | 3.34 | 273 | 64 | 358 / 212 / 30 | 55.3 |
| 8 | +1 AP | 600 | 3.10 | 301 | 49 | 382 / 195 / 23 | 57.0 |
| 8 | +1 Tempo | 600 | 3.33 | 274 | 70 | 300 / 272 / 28 | 63.8 |
| 8 | +1 damage at once | 600 | 3.34 | 285 | 79 | 365 / 199 / 36 | 55.3 |
| 8 | +1 announced damage | 600 | 3.31 | 271 | 67 | 383 / 190 / 27 | 48.7 |

Other base values, given to both sides (the last column stays empty):

| Rank | Both sides | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | The side with the gift won (of 100) |
|---|---|---|---|---|---|---|---|
| 0 | a Statue stands 2 announced attacks | 600 | 3.71 | 55 | 52 | 419 / 171 / 10 | — |
| 8 | a Statue stands 2 announced attacks | 600 | 4.59 | 42 | 177 | 384 / 169 / 47 | — |
| 0 | +1 damage at once | 600 | 2.81 | 384 | 41 | 417 / 160 / 23 | — |
| 0 | +2 damage at once | 600 | 3.08 | 352 | 63 | 394 / 180 / 26 | — |
| 8 | +1 damage at once | 600 | 3.36 | 276 | 78 | 403 / 166 / 31 | — |
| 0 | 2 Copies at the start | 600 | 2.23 | 509 | 6 | 414 / 168 / 18 | — |
| 0 | 2 Copies at the start, monsters drawn for each side | 600 | 2.28 | 482 | 2 | 345 / 245 / 10 | — |

**What the rows show:**

- **The side that moves first wins about 70 of 100 even battles,** at every base value tried. The first point of Tempo decides who that is and is worth 26 of 100 at rank 0 and 16 at rank 8; a second point adds 1.
- **A point of HP is worth nothing at Qi Gathering** (a Copy is rarely felled before the battle ends) and 7.5 of 100 at Core; **a point of AP** 6 and 9.
- **Announced damage is worth nothing** with the AI: one hit fells a Statue whatever the number says. Damage at once is worth 3.5 and 7.
- **A Statue that stands 2 attacks** makes the battle longer (3.7 and 4.6 rounds, 177 of 600 over 5 at Core) and leaves the first mover where it was; more damage at once changes little; 2 Copies at the start make it shorter.

**Limits:** one species per battle on both sides; the AI looks one turn ahead and may waste what a player would use; nobody played these battles. Indications only, no approval of a rule or a number.

## S067 · 2026-12-10 · the worth of the Kin passives, the Statue traits and the Statue nodes

**Asked for by the user,** within the rework of the progression.

**Setup:** as [S066](#s066--2026-12-10--the-worth-of-a-point-of-hp-ap-and-tempo-other-base-values-tried), at rank 8, on a copy with the numbers as they act (a Copy has the HP of its monster, an announced attack deals its damage) and the old content; the passive, trait or node is banned for both and given to one side. A Kin passive and a Statue trait were measured with one species of that Kin or Element on both sides.

| Gift | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | The side with the gift won (of 100) |
|---|---|---|---|---|---|---|
| Braced | 600 | 3.67 | 183 | 93 | 328 / 248 / 24 | 50.3 |
| Aloft | 600 | 2.32 | 470 | 2 | 342 / 203 / 55 | 45.2 |
| Heavy | 600 | 2.92 | 333 | 43 | 403 / 183 / 14 | 45.2 |
| Thorned Grasp, with Snare | 600 | 3.29 | 303 | 70 | 500 / 75 / 25 | 51.8 |
| Bodiless | 600 | 3.06 | 275 | 41 | 339 / 239 / 22 | 50.2 |
| Skitter | 600 | 3.78 | 212 | 108 | 405 / 166 / 29 | 49.2 |
| Blood Scent | 600 | 2.75 | 393 | 24 | 452 / 129 / 19 | 54.0 |
| Barbed Grip | 600 | 2.97 | 304 | 32 | 365 / 206 / 29 | 51.5 |
| Wrath | 600 | 3.83 | 173 | 107 | 332 / 243 / 25 | 48.0 |
| Bodyguard | 600 | 3.89 | 199 | 110 | 407 / 164 / 29 | 56.5 |
| Splinter | 600 | 3.05 | 310 | 43 | 397 / 191 / 12 | 51.5 |
| Retaliation | 600 | 3.77 | 211 | 106 | 385 / 179 / 36 | 50.3 |
| Far Call | 600 | 2.33 | 475 | 6 | 328 / 201 / 71 | 47.3 |
| Last Call | 600 | 3.09 | 295 | 49 | 342 / 242 / 16 | 50.0 |
| Fresh Call | 600 | 3.41 | 225 | 71 | 391 / 197 / 12 | 57.2 |
| Firm Stone | 600 | 3.26 | 274 | 56 | 361 / 221 / 18 | 68.7 |
| Firm Stone and Unbroken Stone | 600 | 3.51 | 253 | 77 | 346 / 239 / 15 | 75.7 |
| Vanguard | 600 | 2.31 | 516 | 13 | 334 / 257 / 9 | 75.7 |
| Vanguard and Third Copy | 600 | 2.29 | 516 | 12 | 325 / 266 / 9 | 78.8 |
| Vanguard, Third Copy, Lasting Copies | 600 | 2.29 | 516 | 12 | 325 / 266 / 9 | 78.8 |
| Third Copy alone | 600 | 2.94 | 347 | 35 | 354 / 227 / 19 | 58.8 |
| Lasting Copies alone | 600 | 3.03 | 347 | 48 | 350 / 228 / 22 | 49.3 |
| Quick Call | 600 | 2.91 | 347 | 47 | 357 / 224 / 19 | 62.0 |
| Quick Call and Hale Call | 600 | 2.85 | 351 | 42 | 336 / 244 / 20 | 64.8 |
| Hale Call alone | 600 | 2.99 | 349 | 47 | 334 / 247 / 19 | 53.0 |
| Loose Plinth | 600 | 3.01 | 342 | 53 | 331 / 238 / 31 | 44.3 |
| Loose and Sworn Plinth | 600 | 3.06 | 345 | 58 | 337 / 241 / 22 | 49.5 |
| Loose, Sworn and Striding Plinth | 600 | 3.07 | 340 | 57 | 340 / 241 / 19 | 49.8 |

How a side spends its rises (mirror; side one : side two):

| Rank | Plans | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw |
|---|---|---|---|---|---|---|
| 8 | Statue nodes first : no Statue node | 600 | 2.73 | 383 | 31 | 484 / 104 / 12 |
| 12 | Statue nodes first : no Statue node | 600 | 2.74 | 399 | 34 | 472 / 118 / 10 |
| 8 | the stat branch first : no stat node | 600 | 2.78 | 351 | 18 | 359 / 231 / 10 |

**What the rows show:**

- **A Statue node is worth two to three stat nodes:** Firm Stone 20 of 100, Vanguard 27, Quick Call 14, a stat node 7 to 9. Rises spent on the Statue first win four of five battles against rises spent on the Copies alone; side one is ahead without any plan too, as the last row shows.
- **Kin passives and Statue traits** are worth 0 to 9 of 100, most of them nothing with the AI.
- **The Plinth is worth nothing,** and a Loose Plinth costs 4 of 100; Lasting Copies do nothing in one against one.

**Limits:** as S066; a trait or a passive the AI does not play toward reads as worth nothing. Indications only, no approval of a rule or a number.

## S068 · 2026-12-10 · the reworked progression, first state

**Asked for by the user,** within the rework of the progression.

**Setup:** `tools/sim.gd -- 1 5 30 <seed> <rank> …`, 20 or 30 processes per row, on the working tree after the rework and before its last step: numbers as they act, start stats with HP and Tempo adding up to 6, the blueprint of one point per stage, third skills, the new own skills and masteries, the traits on one trigger, every node of the Stone, Host and Call paths at 2 rises and their masteries at 1 (Vanguard 2). One against one on 5 × 5, the AI on both sides.

| Battle | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw |
|---|---|---|---|---|---|
| rank 0, no tamers | 900 | 2.79 | 556 | 44 | 463 / 401 / 36 |
| rank 4, no tamers | 900 | 2.86 | 516 | 47 | 458 / 410 / 32 |
| rank 8, no tamers | 900 | 2.93 | 478 | 49 | 436 / 433 / 31 |
| rank 12, no tamers | 900 | 2.83 | 501 | 36 | 451 / 420 / 29 |
| rank 0, tamers | 600 | 2.73 | 384 | 31 | 300 / 283 / 17 |
| rank 8, tamers | 600 | 2.63 | 419 | 24 | 319 / 274 / 7 |
| rank 12, tamers | 600 | 2.43 | 445 | 11 | 281 / 309 / 10 |
| rank 4 against rank 0 | 600 | 2.72 | 382 | 29 | 402 / 178 / 20 |
| rank 0 against rank 4 | 600 | 2.78 | 369 | 35 | 238 / 347 / 15 |
| rank 8 against rank 4 | 600 | 2.78 | 347 | 20 | 445 / 137 / 18 |
| rank 4 against rank 8 | 600 | 2.85 | 337 | 28 | 170 / 417 / 13 |
| rank 12 against rank 8 | 600 | 2.81 | 345 | 26 | 364 / 220 / 16 |
| rank 8 against rank 12 | 600 | 2.84 | 324 | 26 | 257 / 332 / 11 |
| rank 8, mirror, Statue nodes first : no Statue node | 600 | 3.10 | 274 | 46 | 438 / 149 / 13 |
| rank 8, mirror, no Statue node : Statue nodes first | 600 | 3.15 | 310 | 58 | 221 / 362 / 17 |
| rank 12, mirror, Statue nodes first : no Statue node | 600 | 2.94 | 334 | 45 | 463 / 125 / 12 |
| rank 12, mirror, no Statue node : Statue nodes first | 600 | 3.06 | 325 | 56 | 204 / 384 / 12 |

One side given something for nothing (mirror, as in S066):

| Gift | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | The side with the gift won (of 100) |
|---|---|---|---|---|---|---|
| rank 0, none | 600 | 2.68 | 405 | 26 | 419 / 154 / 27 | — |
| rank 0, +1 HP | 600 | 2.54 | 417 | 18 | 408 / 164 / 28 | 52.7 |
| rank 0, +1 AP | 600 | 2.40 | 466 | 8 | 404 / 177 / 19 | 61.3 |
| rank 0, +1 Tempo | 600 | 2.69 | 398 | 26 | 295 / 279 / 26 | 72.7 |
| rank 8, none | 600 | 3.39 | 270 | 73 | 384 / 184 / 32 | — |
| rank 8, +1 HP | 600 | 3.29 | 276 | 65 | 383 / 188 / 29 | 50.8 |
| rank 8, +1 AP | 600 | 3.21 | 287 | 65 | 394 / 179 / 27 | 54.3 |
| rank 8, +1 Tempo | 600 | 3.40 | 265 | 74 | 270 / 299 / 31 | 67.3 |
| rank 8, Firm Stone, where the Element has the path | 600 | 3.60 | 227 | 99 | 330 / 251 / 19 | 56.5 |
| rank 8, Third Copy, where the Element has the path | 600 | 3.09 | 333 | 63 | 372 / 207 / 21 | 52.8 |
| rank 8, Quick Call, where the Element has the path | 600 | 3.10 | 320 | 64 | 383 / 199 / 18 | 53.5 |
| rank 8, Sworn Plinth, where the Element has the path | 600 | 3.10 | 313 | 56 | 373 / 207 / 20 | 48.8 |

**What the rows show:**

- **Still a race:** 53 to 62 of 100 battles end in round 2 without tamers, 64 to 74 with them; the first mover of an even battle wins 419 to 154 at rank 0.
- **Species by wins, rank 0:** Driftwisp 70.9 of 100, Emberfang 63.7, Emberspit 63.4, Galewing 62.9, Hivemite 46.9, Mirefang 45.0, Stormhorn 38.5, Brinemaw 35.5, Stoneward 33.5, Hookvine 33.5, Thornback 32.1. Rank 12: Driftwisp 64.3, Hivemite 59.2, Galewing 55.4, the others 46 to 49, Thornback 37.3, Stoneward 28.8.
- **A point of AP is now worth 13 of 100 at rank 0** and 7 at rank 8, a point of HP 5 and 3, the first point of Tempo 25 and 19.
- **A stage up wins** 62 of 100 (Foundation against Qi Gathering), 72 (Core against Foundation) and 58 (Immortal against Core).
- **Statue nodes first still beats no Statue node:** 67 of 100 at rank 8 and 71 at rank 12. A Statue node given where the Element has its path is worth 4 to 9 of 100 over all battles of the row.

**Limits:** the AI plays both sides and looks one turn ahead; a thing it does not play toward reads as worth nothing; the share of a species also holds what it drew; nobody played these battles. Indications only, no approval of a rule or a number.

## S069 · 2026-12-10 · the reworked progression, with prices of 2 and 3 rises and the slow species at 4 AP

**Asked for by the user,** within the rework of the progression.

**Setup:** as [S068](#s068--2026-12-10--the-reworked-progression-first-state), 15 to 30 processes per row, on the working tree as committed after it: Firm Stone and Vanguard cost 3 rises, Third Copy and Quick Call 2, the Statue masteries of the pool and of single monsters 2 or 3; Stoneward, Thornback and Stormhorn have 4 AP; Driftwisp has 3 HP and a Tempo of 3. Three against three on 7 × 7 with 10 battles per process.

| Battle | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw |
|---|---|---|---|---|---|
| rank 0, no tamers | 900 | 2.62 | 622 | 30 | 451 / 415 / 34 |
| rank 4, no tamers | 900 | 2.79 | 555 | 45 | 454 / 417 / 29 |
| rank 8, no tamers | 900 | 2.79 | 543 | 40 | 477 / 408 / 15 |
| rank 12, no tamers | 900 | 2.85 | 494 | 37 | 460 / 419 / 21 |
| rank 0, tamers | 600 | 2.50 | 438 | 14 | 292 / 290 / 18 |
| rank 12, tamers | 600 | 2.40 | 462 | 11 | 332 / 265 / 3 |
| rank 4 against rank 0 | 450 | 2.64 | 298 | 16 | 297 / 143 / 10 |
| rank 0 against rank 4 | 450 | 2.68 | 291 | 15 | 178 / 258 / 14 |
| rank 8 against rank 4 | 450 | 2.76 | 274 | 16 | 323 / 113 / 14 |
| rank 4 against rank 8 | 450 | 2.77 | 275 | 21 | 145 / 295 / 10 |
| rank 12 against rank 8 | 450 | 2.85 | 259 | 29 | 265 / 174 / 11 |
| rank 8 against rank 12 | 450 | 2.82 | 248 | 13 | 183 / 254 / 13 |
| rank 8, mirror, Statue nodes first : no Statue node | 600 | 3.10 | 291 | 43 | 409 / 178 / 13 |
| rank 8, mirror, no Statue node : Statue nodes first | 600 | 3.16 | 301 | 63 | 219 / 349 / 32 |
| rank 12, mirror, Statue nodes first : no Statue node | 600 | 2.93 | 328 | 37 | 459 / 129 / 12 |
| rank 12, mirror, no Statue node : Statue nodes first | 600 | 3.13 | 311 | 62 | 180 / 405 / 15 |
| 3 against 3, rank 0 | 150 | 3.27 | 46 | 7 | 69 / 81 / 0 |
| 3 against 3, rank 8 | 150 | 4.20 | 24 | 27 | 76 / 71 / 3 |

**What the rows show:**

- **The length did not change:** 2.6 to 2.9 rounds, 55 to 69 of 100 battles under 3 without tamers, 73 and 77 with them. The rework did not end the race.
- **Species by wins, rank 0:** Driftwisp 67.4 of 100, Stormhorn 62.6, Galewing 58.9, Emberfang 58.9, Emberspit 53.6, Hivemite 43.2, Thornback 42.9, Stoneward 38.6, Mirefang 38.4, Brinemaw 32.9, Hookvine 27.5. Rank 8: from Driftwisp 60.3 to Brinemaw 38.4. Rank 12: Driftwisp 60.3, seven species between 48 and 54, Mirefang 42.9, Stoneward 40.0, Thornback 37.1. Before the rework (S065) the spread at rank 12 was 28 to 60, at rank 0 35 to 75.
- **Statue nodes taken, share of wins:** rank 8: none 46.9, one 49.1, two 58.7; rank 12: none 46.9, one 49.0, two 53.8, three 61.9 (21 battles). In S065 the same rows ran from 40 to 66 and 74.
- **Statue nodes first against no Statue node:** 63 of 100 at rank 8 and 72 at rank 12: a monster without any Statue node still loses clearly.
- **A stage up wins** 62 of 100 (Foundation against Qi Gathering), 69 (Core against Foundation) and 58 (Immortal against Core).
- **Stat branches, rank 12:** Runner 51.2, Balanced 50.8, Striker 50.5, Bulwark 42.6; blueprints Swift 52.0, Even 52.0, Tireless 51.3, Sturdy 40.4: HP is the weak stat.
- **Three against three:** 3.3 rounds at rank 0 (46 of 150 under 3, 7 over 5) and 4.2 at rank 8 (24 and 27).

**Limits:** the AI plays both sides and looks one turn ahead; a thing it does not play toward reads as worth nothing; the share of a species also holds what it drew; nobody played these battles. Indications only, no approval of a rule or a number.

## S070 · 2026-12-10 · Immortal against Core, with masteries that cost a rise and with masteries that cost none

**Asked for by the user:** build masteries that cost no rise and measure whether the step to Immortal weighs more.

**Setup:** `tools/sim.gd -- 1 5 30 <seed> <rank a>:<rank b>`, 15 processes per row (20 for the rows of one rank), one against one on 5 × 5, the AI on both sides, no tamers, all 64 species. “Before”: commit e82dda3. “After”: the same with a mastery that costs no rise, unless it carries a price of its own (Vanguard, Deep Stone, Brood and the Statue masteries of single monsters).

| Battle | State | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw |
|---|---|---|---|---|---|---|
| Immortal 1 against Core 1 | before | 450 | 2.71 | 271 | 16 | 259 / 178 / 13 |
| Core 1 against Immortal 1 | before | 450 | 2.65 | 286 | 14 | 182 / 252 / 16 |
| Immortal 1 against Core 1 | after | 450 | 2.80 | 254 | 14 | 280 / 152 / 18 |
| Core 1 against Immortal 1 | after | 450 | 2.80 | 261 | 19 | 166 / 274 / 10 |
| Immortal 4 against Core 4 | before | 450 | 2.80 | 253 | 18 | 263 / 176 / 11 |
| Core 4 against Immortal 4 | before | 450 | 2.80 | 250 | 11 | 180 / 257 / 13 |
| Immortal 4 against Core 4 | after | 450 | 2.78 | 254 | 16 | 286 / 155 / 9 |
| Core 4 against Immortal 4 | after | 450 | 2.74 | 264 | 16 | 164 / 266 / 20 |
| Immortal 1 against Immortal 1 | before | 600 | 2.77 | 365 | 30 | 284 / 298 / 18 |
| Immortal 1 against Immortal 1 | after | 600 | 2.83 | 338 | 29 | 324 / 261 / 15 |

**What the rows show:**

- **Immortal 1 beats Core 1** in 511 of 900 battles before (57 of 100) and in 554 of 900 after (62 of 100); Immortal 4 beats Core 4 in 520 and in 552 of 900 (58 and 61 of 100). The step weighs 4 to 5 of 100 more and stays below the step from Foundation to Core (69 of 100 in S069).
- **The length does not change:** 2.65 to 2.83 rounds in every row.
- **Masteries by the share of wins of those who took them, Immortal 1, after:** Vanguard 69.6 (23 battles), Deep Stone 66.7 (24), Unbroken Stone 61.9, Fierce of a Kin 55.8, Relentless of the pool 55.4; at the other end Raptor of a Kin 37.7, Evasive of the pool 41.1, Overdrive 43.4, Long Stride of a Kin 43.5, Killer Instinct 44.1.

**Limits:** 450 battles per row, so a share is good for about 3 of 100 either way; the AI plays both sides and looks one turn ahead; nobody played these battles. Indications only, no approval of a rule or a number.

## S071 · 2026-12-24 · Which skills and which stats weigh most (for balancing the trees)

**Asked for by the user:** find out which skills and skill types are strongest and how much each stat matters, to balance the progression trees better; not final.

**Setup:** `tools/sim.gd`, AI on both sides, no tamers, 5 × 5, all 64 species drawn at random. (A) Spread: one against one at rank 8 and rank 12 with `detail` (32 processes × 250 battles each), three against three at rank 8 (32 × 100). (B) Gifts: one against one at rank 8, `mirror` (both sides the same monster), `give=` to one side, seed 7: 16 stat gifts with 600 battles each, and `skill:<id>` for each of the 129 skills with 240 battles each. In a gift row the side given wins about 47 of 100 with a gift of nothing, since about 6 of 100 end in a draw; read a gift against 47, not against 50.

| Battle | Battles | Mean rounds | Under 3 rounds | Over 5 rounds |
|---|---|---|---|---|
| 1 against 1, rank 8 | 8000 | 2.75 | 4888 | 319 |
| 1 against 1, rank 12 | 8000 | 2.85 | 4568 | 391 |
| 3 against 3, rank 8 | 3200 | 3.04 | 1159 | 94 |
| Gift rows, 1 against 1, rank 8 (mirror) | 600 each | 2.5 to 3.4 | about 56 of 100 | about 7 of 100 |

**Stats and numbers, share of wins of the side given (baseline about 47; ±2 of 100 at 600 battles):**

| Gift | Share |
|---|---|
| Statue hits +1 | 69.7 |
| Copies at the start +1 | 67.5 |
| Tempo +1 / +2 | 63.2 / 62.5 |
| Copy rounds −1 (faster replacement) | 53.0 |
| AP +1 / +2 | 52.8 / 52.5 |
| Copies +1 | 50.5 |
| Announced damage +1 / +2 (all announced skills) | 45.8 / 45.8 |
| HP +1 / +2 / +3 | 45.7 / 47.8 / 48.5 |
| Copy HP more +1 / +2 | 45.7 / 47.8 |
| Instant damage +1 | 49.0 |

**Skills as a gift (129, 240 battles each, ±3 of 100):** best Shift 67.5, Feint 62.5, Gale 58.3, Scurry 57.5, Gust 56.7, Shove 56.2, Swarm Out 55.0, Tackle 54.6, Poltergeist 54.2, Thrash 53.8; worst Rampart 39.6, Second Wind 40.0, Thunder Roll 40.4, Wall 40.8, Thousand Cuts 40.8, Shell Spin 40.8, then Upheaval, Tusk Charge, Stampede, Recall, Rampage, Gravehop, Gather, Galerush, Dustdive, Dive, Deathroll, Avalanche (41.2). By group (mean of the skills): skills that push 52.3 against 45.1 for those that do not move anyone and 47.6 for pulls; strikes 50.6, dashes 51.1, announced surges 45.3, leaps 42.3, terrain 41.2; cost 1: 48.6, cost 2: 45.9, cost 3: 42.9; damage 0: 49.9, damage 1: 48.1, 2: 45.2, 3: 44.7, 4 and 5: about 42.

**Spread without gifts (1 against 1, rank 8 / rank 12):** Kin: Winged 55.3 / 51.4, Swarm 55.1 / 51.7, Spirit 53.2 / 54.0 down to Stone 42.5 / 45.3 and Aquatic 41.0 / 41.6. Element: Shadow 58.3 / 58.2, Wind 54.4 / 51.7 down to Thunder 44.2 / 45.2 and Earth 38.2 / 39.8. Species: Duskbat 69.1, Driftwisp 64.4 (66.7 at rank 12), Seedspinner 62.8, Tombwarrior 62.5, Leechtide 61.6 at rank 8; Cragboar 31.0, Stoneward 31.7, Kilnguard 33.1, Siltjaw 33.9, Dunecrawler 34.7. Stat branches 47.6 to 48.9 at rank 8 (Bulwark 46.5 against Balanced 49.8 at rank 12); blueprints: Sturdy 45.4 / 46.6 against Swift 49.9 / 50.2. Statue nodes taken at rank 12: none 42.4, one 44.1, two 54.2, three 56.4, four 61.0 (rank 8: 44.6, 50.1, 54.1). Nodes of the strongest: Ghostwind, Seedstorm, Leechtide, Feint and Shift upgrades (64 to 72, 60 to 80 battles each).

**What the rows show:**

- **Moving beats damage.** Skills that push, swap or slip (Shift, Feint, Gale, Gust, Shove, Scurry) lead; the more damage a skill carries and the more it costs, the worse it does; announced attacks, leaps and terrain are at the foot. Damage on announced skills is worth nothing in this test (45.8 against a baseline of 47).
- **Tempo and Statue strength weigh most; HP is near nothing.** Tempo +1 is worth 16 of 100, a Statue hit more 23, a Copy more at the start 20; AP +1 about 6; HP and Copy HP are within noise of nothing at 1 to 3 points. Both stat branches and blueprints that give HP (Bulwark, Sturdy) come out the lowest. This fits S069 (HP is the weak stat).
- **Statue nodes matter more than the stat branch:** four Statue nodes 61 against none 42; the four stat branches lie within 3 of 100 of each other.
- **Weak spots for the trees:** the earth-and-stone side (Earth, Stone, Aquatic, Scaled with their slow, heavy, costly announced skills) and Thunder; strong: Shadow (Shift, Feint), Wind and Winged/Swarm.

**Limits:** one seed per gift row, 240 battles per skill (±3 of 100), so only differences of 6 or more are real; a gift says what a thing adds to a monster that already has all it has, not what it is worth at its place in a tree; the AI plays both sides and looks one turn ahead and does not use Quick Hand, so a thing it cannot play toward reads as worthless; the share of a species or a skill without a gift also holds the species that carry it; nobody played these battles. Indications only, no approval of a rule or a number.

**Correction to S071 (2026-12-24):** the line “HP is near nothing” holds only for these short battles: 0.5 to 0.7 Copies fall per battle in 2.5 to 3 rounds, and the AI never clears the Copies of the other side to make announced attacks sure. HP and damage act through dead Copies, so this test hardly shows their use; it does not show that they are worth nothing. Damage on announced skills reading as nothing fits their purpose (they fell Statues). Follow-up in T103.

## S072 · 2026-12-26 · The new Kins, Elements and stat branches, and 128 monsters

**Asked for by the user:** test, decide and refine alone, then finish the other monsters.

**Setup:** `tools/sim.gd`, AI on both sides, one against one on 5 × 5, all species drawn at random, no tamers unless said. Each state was measured, changed and measured again; the rows below are the state built at the end, those before it are named “before”. About 6 of 100 battles without tamers are draws at the lowest rank and 3 at the highest, so an even share is 47 to 48 of 100.

| Battle, the state at the end | Battles | Mean rounds | Under 3 rounds | Over 5 rounds |
|---|---|---|---|---|
| rank 1 | 6400 | 3.69 | 2496 | 1095 |
| rank 5 | 6400 | 3.12 | 3317 | 583 |
| rank 8 | 6400 | 3.18 | 3235 | 615 |
| rank 13 | 6400 | 3.01 | 3362 | 456 |
| rank 8, both sides the same monster | 1600 | 3.30 | 814 | 197 |
| rank 9, with tamers | 1600 | 2.82 | 937 | 84 |
| rank 9, with tamers, **every Statue stands 1 hit more** | 1600 | 4.38 | 66 | 338 |
| before: the build with 72 monsters, rank 8 | 1200 | 3.64 | 483 | 187 |
| before: all 128 monsters, no number changed, rank 8 | 6400 | 3.73 | 2427 | 1088 |

Single rows of a state just before the end (800 each, rank 9, tamers): 7 × 7 in place of 5 × 5 gives 3.91 rounds (257 under 3, 161 over 5); two Copies at the start 2.54 (568 under 3, 23 over 5). Three against three on 7 × 7 with tamers, 320 each: rank 5 4.46 rounds (49 under 3, 79 over 5), rank 11 5.16 (28 under 3, 129 over 5). Rank 8 against 4, 9 against 8 and 12 against 8 (800 each): the higher rank wins 73, 55 and 65 of 100 (3.03, 3.16, 3.06 rounds; 433, 412, 439 under 3; 67, 78, 74 over 5).

**What a gift is worth** (same monster on both sides, 1600 battles a row, the build with 72 monsters, rank 2 / rank 8; points of 100 above a gift of nothing; mean rounds 3.4 to 5.0, 276 to 894 battles under 3, 238 to 572 over 5):

| Gift | Points | Gift | Points |
|---|---|---|---|
| AP +1 | 20 / 18 | HP +1, +2 | 7, 13 / 8, 14 |
| Speed +10, +20, +40 | 18 / 19, all alike | Movement +1, +2, +3 | 10, 17, 23 / 10, 17, 22 |
| Copy at the start +1 | 18 / 20 | Statue hit +1 | 12 / 15 |
| Copies +1 | 13 / 12 | Copies a round sooner | 15 / 14 |
| Damage at once +1 | 3 / 4 | Damage announced +1 | 0 / 0 |

Later, at rank 6 (800 each): damage at once +3 gives 2 points, no more than +1.

**What was changed for it:**

- **The stat “damage at once” is gone;** it was worth next to nothing, and its branches trailed by up to 20 of 100. Four stats, six branches. The first step of Movement gives 2; steps of Speed are cheaper.
- **Retaliation** hurt who announced: at 1 HP it felled every attacker, and battles took 6.1 rounds (its side won 33 of 100). It now gives its Copies 1 AP.
- **Burn Out** gave 23 points: 1 AP in place of 2. **Wall, Riptide, Snare, Claw Grip** deal 1 damage; **Whet, Bloom** give more.
- **Imprints** gave 0 to 1 point for 30 SP: they work on every skill at once and cost 20. **Run-up and Rooted Weight** gave nothing and are new.
- **Own skills:** rushes are shorter, skills around the Copy cost 1 AP (they hold the own Statue on this board), single ones were moved.

**The state at the end,** wins of 100, ranks 1 / 5 / 8 / 13:

- **Stat branches:** Warden 51 / 50 / 52 / 51, Bulwark 51 / 50 / 49 / 49, Skirmisher 50 / 49 / 49 / 47, Schemer 46 / 48 / 47 / 49, Runner 46 / 48 / 47 / 50, Brawler 39 / 44 / 44 / 45.
- **Kins at rank 8:** Beast 52, Swarm 52, Aquatic 49, Flora 48, Scaled 48, Stone 46, Spirit 45, Winged 45. **Elements:** Shadow 50, Fire 50, Metal 50, Wood 49, Thunder 48, Wind 47, Earth 46, Water 45.
- **Species, all four ranks together (about 400 battles each):** 37 to 60, with a standard deviation of 4.8 (before: 19 to 64). Top: Nightpanther 60, Gatelion 59, Embermoths 58, Stormhorn, Duskmoths, Thunderram 57. Foot: Rootpillar 37, Zephyrkite 39, Kitespirit 39, Windcairn, Bellwarden, Marshheron 40.

**What the rows show besides:**

- **Half of the battles end in round 2:** announced in round 1, hit at the start of round 2. The other side has had one turn. With tamers it is 59 of 100. A second hit of every Statue brings it to 4 of 100 and most battles into rounds 3 to 5.
- **Acting first is the largest single advantage:** with the same monster on both sides the first side wins 1095 to 434. On a tie in Speed that is always side one; the amount of Speed above the other does not matter.
- **Imprints and most Kin passives still read as next to nothing** (0 to 5 points).

**Limits:** about 2.5 of 100 of the spread between species is chance; the AI looks one turn ahead and does not plan with Flows, Blocks, markers or saved AP, so what lives by them reads too low; nobody played these battles. Indications only, no approval of a rule or a number.

## S073 · 2026-12-26 · Free training of the stats, Voidgazer and the new masteries

**Asked for by the user** after the free training of the stats, Speed point by point and the end of AP at 5.

**Setup:** as [S072](#s072--2026-12-26--the-new-kins-elements-and-stat-branches-and-128-monsters): AI on both sides, one against one on 5 × 5, monsters drawn and grown at random, no tamers unless said. Nothing was changed for it.

| Battle | Battles | Mean rounds | Under 3 rounds | Over 5 rounds |
|---|---|---|---|---|
| rank 1 | 6400 | 4.08 | 2078 | 1459 |
| rank 5 | 6400 | 3.23 | 3170 | 679 |
| rank 8 | 6400 | 3.04 | 3466 | 516 |
| rank 13 | 6400 | 2.80 | 3869 | 313 |
| rank 8, both sides the same monster | 1600 | 3.30 | 845 | 200 |
| rank 9, with tamers | 1600 | 2.72 | 1004 | 69 |
| three against three on 7 × 7, rank 9, with tamers | 320 | 4.58 | 33 | 93 |
| Voidgazer against any monster, rank 5 | 800 | 4.37 | 177 | 204 |
| the same, rank 8 | 800 | 3.79 | 237 | 133 |
| the same, rank 13 | 800 | 3.47 | 293 | 91 |

**Length:** against S072 the battles over 5 rounds go from 17 to 23 of 100 at rank 1, 9 to 11 at rank 5, 10 to 8 at rank 8, 7 to 5 at rank 13; those under 3 rounds from 39 to 32, 52 to 50, 51 to 54 and 53 to 60.

**Speed:** two random monsters have the same Speed in 9, 8, 5 and 3 of 100 pairs (ranks 1 / 5 / 8 / 13, 1200 monsters each). Side one wins 2963 to 2840, 3151 to 3019, 3132 to 3036 and 3163 to 3060; the side with the faster monster wins 57, 57, 54 and 56 of 100. With the same monster on both sides side one still wins 1052 to 464.

**What a gift is worth** (same monster on both sides, 1600 battles a row, ranks 2 / 8; points of 100 above a gift of nothing; mean rounds 2.9 to 4.5, 30 to 63 of 100 battles under 3, 7 to 30 over 5):

| Gift | Points |
|---|---|
| HP +1 | 10 / 11 |
| HP +2 | 17 / 17 |
| AP +1 | 16 / 13 |
| Movement +1 | 10 / 6 |
| Movement +2 | 19 / 11 |
| Speed +1 | 18 / 18 |
| Speed +5 | 18 / 18 |
| Speed +10 | 18 / 18 |
| Speed +20 | 18 / 19 |
| Speed +40 | 18 / 19 |
| Riposte, for monsters of Metal | 1 / 2 |

**The same SP in one strength or the other** (rank 8, same monster and stat branch, wins of the decided battles of 100):

| One side | The other | Wins | Battles | Mean rounds | Under 3 | Over 5 |
|---|---|---|---|---|---|---|
| Speed +40 (60 SP) | HP +4 (58 SP) | 51 : 49 | 1600 | 3.34 | 780 | 218 |
| Speed +40 (60) | Movement +4 (64) | 50 : 50 | 1600 | 3.32 | 781 | 195 |
| Speed +50 (90) | AP +2 (75) | 41 : 59 | 1600 | 3.10 | 840 | 151 |
| HP +5 (80) | AP +2 (75) | 42 : 58 | 1600 | 2.96 | 903 | 115 |
| HP +4 (58) | Movement +4 (64) | 42 : 58 | 1600 | 3.02 | 882 | 125 |
| AP +2 (75) | Movement +4 (64) | 52 : 48 | 1600 | 2.45 | 1244 | 49 |

**New masteries as a gift** (rank 13, any monster, 800 battles a row, points above nothing; mean rounds 2.7 to 3.0, 61 to 70 of 100 battles under 3, 5 to 9 over 5): Haunt +11, Last Sting +5, Monolith +1, Hunt +0, First Blow +0, Reserve -1, Sky Dance -1, Fixed Point (the passive of the Void) -11. Deep Roots, Dead Weight and Trample only work with a Kin passive or a rush and were not measured by this.

**Stat branches,** wins of 100, ranks 1 / 5 / 8 / 13: Warden 44 / 47 / 51 / 54, Brawler 46 / 48 / 47 / 53, Bulwark 44 / 48 / 52 / 50, Schemer 49 / 49 / 47 / 50, Runner 44 / 50 / 47 / 47, **Skirmisher 45 / 47 / 45 / 38.** At rank 13 a Skirmisher has a mean of 1.4 HP and Speed 6; Warden, Brawler and Bulwark have 4.4 to 4.7 HP.

**Kins at rank 8:** Beast 53, Swarm 50, Winged 48, Scaled 48, Aquatic 47, Spirit 47, Stone 46, Flora 46. **Elements at rank 8:** Thunder 51, Fire 50, Shadow 50, Metal 48, Earth 47, Water 47, Wood 47, Wind 46.

**Species, all four ranks together (about 400 battles each):** 35 to 61, standard deviation 4.7. Top: Gatelion 61, Flashswift 59, Embermoths 57, Duneants 57. Foot: Rootpillar 35, Bellwarden 37, Kitespirit 39, Galethistle 39.

**Voidgazer** wins 438 to 296 at rank 5, 348 to 415 at rank 8, 394 to 382 at rank 13; at rank 1 it won 27 of 100 (105 battles only).

**What the rows show:**

- **Speed is worth its price now, but as an order only:** one point more than the other is worth as much as 40. It weighs as much as HP or Movement for the same SP.
- **AP is the strongest buy:** for about the same SP it beats HP and Speed 58 or 59 to 41 or 42, Movement 52 to 48.
- **HP is the weakest buy** for a Warden, who does better with Movement.
- **Skirmisher falls behind at the end;** probably because nothing makes it sturdy or fast, and further AP and Movement find little use.
- **Fixed Point seems to hurt its own side:** who pushes an attacker away no longer moves the attack off its own Statue.

**Limits:** as in S072. A single row of 800 is good for about 4 points, of 1600 for 3; monsters train at random, a player would not. Indications only, no approval of a rule or a number.

## S074 · 2026-12-26 · Three against three on 7 × 7

**Asked for by the user:** S073 was nearly all one against one.

**Setup:** the state of S073; AI on both sides, three against three on 7 × 7, monsters drawn and grown at random.

| Battle | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Round 9 or later | Draws | Side one / side two |
|---|---|---|---|---|---|---|---|
| rank 1 | 640 | 6.43 | 23 | 398 | 191 | 144 | 258 / 238 |
| rank 5 | 640 | 5.18 | 55 | 244 | 67 | 59 | 297 / 284 |
| rank 8 | 640 | 4.80 | 69 | 205 | 49 | 41 | 306 / 293 |
| rank 13 | 640 | 4.28 | 86 | 135 | 20 | 18 | 310 / 312 |
| rank 1, with tamers | 640 | 6.44 | 22 | 416 | 178 | 130 | 272 / 238 |
| rank 5, with tamers | 640 | 4.76 | 86 | 216 | 50 | 44 | 324 / 272 |
| rank 8, with tamers | 640 | 4.92 | 61 | 227 | 44 | 35 | 296 / 309 |
| rank 13, with tamers | 640 | 4.21 | 93 | 126 | 20 | 15 | 304 / 321 |

- **Long at the start:** at rank 1 more than 6 of 10 battles take over 5 rounds; the share falls with the rank.
- **Round 9** is the second fall of the edge, which leaves 3 × 3: many battles of rank 1 last until then and many end in a draw.
- **The faster monster** decides less than one against one: its side wins 43 to 53 of 100.

**Limits:** as in S073; a row of 640 is good for about 4 points of 100. Indications only.

## S075 · 2026-12-26 · Before and after the rework of the progression

**Asked for by the user:** how S073 and S074 compare with the state before the rework.

**Setup:** “before” is commit dc6bc1c (64 monsters, blueprints, Tempo), measured anew with the same tool, seeds and ranks; “now” are the rows of S073 and S074. AI on both sides. In brackets: of 100 battles.

| Battle | State | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw | Copies felled per battle |
|---|---|---|---|---|---|---|---|
| one against one, 5 × 5, rank 1 | before | 6400 | 2.48 | 4697 (73) | 112 (2) | 3476 / 2760 / 164 | 0.5 |
| one against one, 5 × 5, rank 1 | now | 6400 | 4.08 | 2078 (32) | 1459 (23) | 2963 / 2840 / 597 | 2.6 |
| one against one, 5 × 5, rank 5 | before | 6400 | 2.55 | 4618 (72) | 191 (3) | 3471 / 2736 / 193 | 0.4 |
| one against one, 5 × 5, rank 5 | now | 6400 | 3.23 | 3170 (50) | 679 (11) | 3151 / 3019 / 230 | 1.7 |
| one against one, 5 × 5, rank 8 | before | 6400 | 2.65 | 4185 (65) | 200 (3) | 3241 / 2927 / 232 | 0.3 |
| one against one, 5 × 5, rank 8 | now | 6400 | 3.04 | 3466 (54) | 516 (8) | 3132 / 3036 / 232 | 1.6 |
| one against one, 5 × 5, rank 13 | before | 6400 | 2.78 | 3910 (61) | 274 (4) | 3193 / 2976 / 231 | 0.4 |
| one against one, 5 × 5, rank 13 | now | 6400 | 2.80 | 3869 (60) | 313 (5) | 3163 / 3060 / 177 | 1.3 |
| three against three, 7 × 7, rank 1 | before | 640 | 3.19 | 216 (34) | 33 (5) | 335 / 304 / 1 | 2.4 |
| three against three, 7 × 7, rank 1 | now | 640 | 6.43 | 23 (4) | 398 (62) | 258 / 238 / 144 | 13.1 |
| three against three, 7 × 7, rank 5 | before | 640 | 3.22 | 222 (35) | 34 (5) | 322 / 309 / 9 | 2.2 |
| three against three, 7 × 7, rank 5 | now | 640 | 5.18 | 55 (9) | 244 (38) | 297 / 284 / 59 | 9.1 |
| three against three, 7 × 7, rank 8 | before | 640 | 3.47 | 165 (26) | 50 (8) | 327 / 308 / 5 | 2.3 |
| three against three, 7 × 7, rank 8 | now | 640 | 4.80 | 69 (11) | 205 (32) | 306 / 293 / 41 | 9.2 |
| three against three, 7 × 7, rank 13 | before | 640 | 3.78 | 122 (19) | 67 (10) | 327 / 307 / 6 | 2.9 |
| three against three, 7 × 7, rank 13 | now | 640 | 4.28 | 86 (13) | 135 (21) | 310 / 312 / 18 | 7.5 |
| three against three, 7 × 7, tamers, rank 1 | before | 640 | 3.10 | 226 (35) | 18 (3) | 328 / 312 / 0 | 2.2 |
| three against three, 7 × 7, tamers, rank 1 | now | 640 | 6.44 | 22 (3) | 416 (65) | 272 / 238 / 130 | 13.2 |
| three against three, 7 × 7, tamers, rank 5 | before | 640 | 3.17 | 227 (35) | 27 (4) | 302 / 333 / 5 | 2.1 |
| three against three, 7 × 7, tamers, rank 5 | now | 640 | 4.76 | 86 (13) | 216 (34) | 324 / 272 / 44 | 8.0 |
| three against three, 7 × 7, tamers, rank 8 | before | 640 | 3.62 | 121 (19) | 45 (7) | 304 / 331 / 5 | 2.6 |
| three against three, 7 × 7, tamers, rank 8 | now | 640 | 4.92 | 61 (10) | 227 (35) | 296 / 309 / 35 | 9.7 |
| three against three, 7 × 7, tamers, rank 13 | before | 640 | 3.81 | 128 (20) | 71 (11) | 327 / 307 / 6 | 2.8 |
| three against three, 7 × 7, tamers, rank 13 | now | 640 | 4.21 | 93 (15) | 126 (20) | 304 / 321 / 15 | 7.7 |

- **Every row is longer now** but one against one at rank 13, which is as long as before; the gap is largest at rank 1 and closes with the rank.
- **Before, battles grew longer with the rank; now they grow shorter.**
- **Far more Copies fall now;** probably a main reason for the length: with 1 HP a Copy is often felled before its announced attack acts.
- **Side one and side two** are closer together now one against one.

**Limits:** as in S074. The two states differ in nearly everything (monsters, skills, stats, prices), so no single cause is shown. Indications only.

## S076 · 2026-12-27 · All 129 own skills

**Asked for by the user:** runs with the one aim of completing the progression and finding an own skill for every monster; one against one and three against three above all.

**Setup:** AI on both sides, monsters drawn and grown at random; one against one on 5 × 5, three against three on 7 × 7; no tamers. The states, one after the other:

- **A:** commit a7d6c46, the new division with 16 own skills, the other 112 with an older announced attack.
- **B:** all 129 own skills as first drafted; upgrades of Kin and Element skills that are no number; the AI sets its later Statues as far from the enemy as possible, on the edge too (commit 7a4f121).
- **C:** the attacks of the Elements begin a step larger (Shadow not), HP cheaper, 25 or so skills changed; the AI keeps to the edge only when a side has one Statue (commit 2dc85af).

| Battle | State | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / side two / draw |
|---|---|---|---|---|---|---|
| one against one, rank 1 | A | 1600 | 2.82 | 959 | 94 | not kept |
| one against one, rank 5 | A | 1600 | 2.95 | 870 | 99 | not kept |
| one against one, rank 9 | A | 1600 | 2.84 | 908 | 80 | not kept |
| one against one, rank 13 | A | 1600 | 2.73 | 941 | 48 | not kept |
| one against one, rank 1 | B | 1920 | 4.04 | 362 | 491 | 992 / 924 / 4 |
| one against one, rank 5 | B | 1920 | 4.15 | 345 | 530 | 981 / 922 / 17 |
| one against one, rank 9 | B | 1920 | 3.69 | 510 | 313 | 948 / 955 / 17 |
| one against one, rank 13 | B | 1920 | 3.41 | 658 | 227 | 992 / 909 / 19 |
| one against one, rank 1 | C | 2880 | 3.60 | 877 | 476 | 1505 / 1371 / 4 |
| one against one, rank 5 | C | 2880 | 3.67 | 782 | 467 | 1446 / 1418 / 16 |
| one against one, rank 9 | C | 2880 | 3.38 | 992 | 299 | 1470 / 1384 / 26 |
| one against one, rank 13 | C | 2880 | 3.18 | 1147 | 222 | 1464 / 1400 / 16 |
| three against three, rank 1 | A | 320 | 4.80 | 29 | 108 | not kept |
| three against three, rank 5 | A | 320 | 4.35 | 34 | 63 | not kept |
| three against three, rank 9 | A | 320 | 4.12 | 47 | 55 | not kept |
| three against three, rank 1 | B | 96 | 5.64 | 0 | 72 | 32 / 45 / 19 |
| three against three, rank 5 | B | 96 | 5.59 | 0 | 65 | 34 / 48 / 14 |
| three against three, rank 9 | B | 96 | 5.15 | 1 | 48 | 29 / 49 / 18 |
| three against three, rank 13 | B | 96 | 4.82 | 7 | 38 | 33 / 52 / 11 |
| three against three, rank 1 | C | 384 | 4.52 | 35 | 95 | 179 / 194 / 11 |
| three against three, rank 5 | C | 384 | 4.62 | 32 | 114 | 188 / 184 / 12 |
| three against three, rank 9 | C | 384 | 4.10 | 53 | 65 | 178 / 201 / 5 |
| three against three, rank 13 | C | 384 | 3.89 | 47 | 38 | 184 / 194 / 6 |

**Wins of 100 in state C,** all four ranks together:

| | One against one | Three against three |
|---|---|---|
| Monsters, lowest to highest | 35 (Stormhorn) to 66 (Steelshrike), about 180 battles each | 33 (Lavagolem, Stormhorn) to 68 (Duskmoths), about 75 each |
| Kins | Aquatic 47 to Spirit 55 | Flora 44 to Spirit 56 |
| Elements | Water 46 to Metal 54 | Thunder 44 to Shadow 53 |
| Stat branches | Brawler 42 · Warden 48 · Bulwark 50 · Runner 51 · Schemer 52 · Skirmisher 55 | Brawler, Runner, Warden, Schemer 48 · Bulwark 50 · Skirmisher 51 |
| Kinds of own skills | hunters of Statues 45 · of Copies 50 · tricks 51 · bodies 53 (the first sixteen apart: 49) | 47 · 50 · 50 · 50 (45) |

**What a stat is worth,** between B and C: one side of two equal ones gets it for nothing; 480 battles each, one against one; mean rounds 3.2 to 3.9.

| Gift | Wins of 100 at rank 1 | rank 5 | rank 13 | Under 3 rounds (ranks 1, 5, 13) | Over 5 rounds |
|---|---|---|---|---|---|
| 2 HP | 57 | 50 | 51 | 104, 93, 165 | 90, 93, 54 |
| 1 AP | 74 | 69 | 57 | 172, 157, 193 | 61, 73, 41 |
| 2 Movement | 70 | 69 | 54 | 202, 184, 195 | 57, 69, 46 |
| 20 Speed | 59 | 57 | 62 | 103, 93, 161 | 101, 115, 58 |

- **Fewer attacks on Statues make battles longer:** in B 84 monsters lost their second announced attack; the larger first step of the Element attacks took most of that back.
- **In state B most battles of three were decided by the fall of the edge** in round 6, as all Statues of the AI stood on it.
- **HP is worth least** for its price; made cheaper, it still leaves Brawler behind one against one.
- **Rarely used by the AI** one against one: Nourish (0.04 uses a battle), Undertow (0.17), Leaf Omen (0.19), Eruption (0.23).

**Changed after C and measured alone** (one against one, 480 battles each against drawn monsters, ranks 1, 5, 9, 13 together): Mirefang 44 of 100 (mean 3.38 rounds, 37 of 100 under 3, 14 over 5), Leafspecter 53 (3.86; 23; 19), Steelshrike 57 (3.11; 46; 9).

**Limits:** a monster one against one is good for about 8 points of 100, three against three for about 12. The AI plans one turn ahead. Indications only.

## S077 · 2026-12-27 · Loner, Pair and Flock

**Asked for by the user:** the three kinds of monsters by how their Copies come, one against one and three against three.

**Setup:** commit 8322d26, with the option `company=` of `tools/sim.gd` added; AI on both sides, no tamers, ranks 1, 5, 9 and 13 in equal parts. Loner: 1 Copy at the start and at one time, back in the next round, 2 HP and 1 AP more. Pair: 1 and 2, back after 2 rounds. Flock: 2 and 3, back after 2 rounds, 2 HP at most. During the series the AI was held to 60 actions of a turn (with free steps its search had no end); the 10 of 792 runs that had met this were run again.

**Kind against kind:** `mirror`, both sides the same drawn monsters, only the kind of the Copies differs; each kind half of the time side one.

One against one, 5 × 5:

| First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | at ranks 1 / 5 / 9 / 13 |
|---|---|---|---|---|---|---|---|---|
| Loner | Pair | 1920 | 3.43 | 683 | 283 | 1051 / 856 / 13 | 55 | 62 / 56 / 53 / 48 |
| Loner, back after 2 rounds | Pair | 1920 | 3.43 | 707 | 278 | 1039 / 872 / 9 | 54 | 63 / 55 / 54 / 45 |
| Loner without HP and AP on top | Pair | 1920 | 3.64 | 535 | 312 | 727 / 1182 / 11 | 38 | 41 / 35 / 36 / 40 |
| Flock | Pair | 1920 | 3.15 | 871 | 209 | 1411 / 494 / 15 | 73 | 73 / 76 / 75 / 69 |
| Flock, 1 HP at most | Pair | 1920 | 3.23 | 828 | 252 | 1263 / 652 / 5 | 66 | 64 / 67 / 68 / 64 |
| Flock, 2 Copies at one time | Pair | 1920 | 3.15 | 906 | 228 | 1351 / 562 / 7 | 70 | 73 / 68 / 70 / 70 |
| Flock, 1 Copy at the start | Pair | 1920 | 3.67 | 532 | 306 | 1017 / 892 / 11 | 53 | 54 / 55 / 53 / 50 |
| Loner | Flock | 1920 | 3.10 | 879 | 198 | 703 / 1210 / 7 | 37 | 46 / 34 / 34 / 33 |
| Loner, back after 2 rounds | Flock | 1920 | 3.05 | 906 | 163 | 683 / 1231 / 6 | 36 | 43 / 35 / 34 / 30 |
| Pair | Pair | 1920 | 3.73 | 525 | 373 | 957 / 951 / 12 | 50 | 50 / 51 / 47 / 51 |
| Loner | Loner | 1920 | 3.62 | 738 | 516 | 999 / 911 / 10 | 52 | 53 / 49 / 54 / 52 |
| Flock | Flock | 1920 | 3.21 | 871 | 243 | 966 / 945 / 9 | 50 | 52 / 51 / 50 / 49 |

Three against three, 7 × 7:

| First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | at ranks 1 / 5 / 9 / 13 |
|---|---|---|---|---|---|---|---|---|
| Loner | Pair | 384 | 3.98 | 63 | 64 | 262 / 116 / 6 | 68 | 79 / 67 / 69 / 58 |
| Loner, back after 2 rounds | Pair | 384 | 4.02 | 72 | 75 | 219 / 156 / 9 | 57 | 65 / 69 / 56 / 39 |
| Loner without HP and AP on top | Pair | 384 | 4.57 | 35 | 104 | 105 / 267 / 12 | 27 | 23 / 30 / 29 / 27 |
| Flock | Pair | 384 | 3.96 | 83 | 69 | 308 / 65 / 11 | 80 | 74 / 81 / 81 / 84 |
| Flock, 1 HP at most | Pair | 384 | 4.46 | 59 | 104 | 260 / 111 / 13 | 68 | 72 / 73 / 66 / 60 |
| Flock, 2 Copies at one time | Pair | 384 | 4.28 | 68 | 90 | 253 / 114 / 17 | 66 | 74 / 58 / 69 / 62 |
| Flock, 1 Copy at the start | Pair | 384 | 4.45 | 45 | 91 | 192 / 181 / 11 | 50 | 51 / 48 / 55 / 46 |
| Loner | Flock | 384 | 4.00 | 63 | 70 | 140 / 234 / 10 | 36 | 42 / 39 / 38 / 28 |
| Loner, back after 2 rounds | Flock | 384 | 3.90 | 75 | 59 | 124 / 249 / 11 | 32 | 45 / 27 / 29 / 28 |
| Loner, Pair and Flock together | Pair | 384 | 4.34 | 57 | 90 | 245 / 128 / 11 | 64 | 68 / 55 / 66 / 67 |
| Pair | Pair | 384 | 4.56 | 43 | 109 | 181 / 197 / 6 | 47 | 47 / 40 / 50 / 52 |
| Loner | Loner | 384 | 4.04 | 81 | 81 | 186 / 187 / 11 | 48 | 46 / 54 / 48 / 46 |
| Flock | Flock | 384 | 4.34 | 73 | 101 | 186 / 184 / 14 | 48 | 51 / 47 / 50 / 46 |

**Hunters of Copies:** drawn monsters as Pairs against drawn monsters of one kind. Wins of 100 of the side of Pairs, one against one by the monster, three against three by each monster of the team:

| Against | Battles 1 : 1 | Mean rounds | Under 3 | Over 5 | All | Own skill hunts Copies (26 monsters) | Battles 3 : 3 | Mean rounds | Under 3 | Over 5 | All | Hunts Copies |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Pair | 4800 | 3.41 | 1645 | 558 | 50 | 52 | 384 | 4.24 | 43 | 75 | 50 | 51 |
| Loner | 4800 | 3.22 | 1958 | 506 | 43 | 39 | 384 | 3.84 | 69 | 52 | 37 | 37 |
| Loner, back after 2 rounds | 4800 | 3.28 | 1889 | 528 | 44 | 43 | 384 | 3.99 | 64 | 61 | 45 | 45 |
| Flock | 4800 | 3.04 | 2354 | 420 | 30 | 32 | 384 | 3.88 | 82 | 60 | 18 | 20 |

**The six monsters** one against one against drawn monsters, with their kind and as Pairs:

| Monster | Kind | Battles | Mean rounds | Under 3 | Over 5 | Wins of 100 | As a Pair: wins of 100 | Mean rounds | Under 3 | Over 5 |
|---|---|---|---|---|---|---|---|---|---|---|
| Riverclaw | Loner | 800 | 3.37 | 278 | 108 | 55 | 49 | 3.70 | 222 | 129 |
| Cragboar | Loner | 800 | 3.08 | 312 | 44 | 56 | 42 | 3.31 | 282 | 76 |
| Lancefin | Pair | 800 | 3.29 | 292 | 79 | 47 | 44 | 3.23 | 311 | 80 |
| Tombwarrior | Pair | 800 | 3.55 | 242 | 124 | 46 | 46 | 3.52 | 239 | 108 |
| Sparkflies | Flock | 800 | 3.04 | 413 | 83 | 67 | 40 | 3.55 | 257 | 126 |
| Razorcrow | Flock | 800 | 2.91 | 441 | 65 | 66 | 54 | 3.29 | 315 | 92 |

**What the rows show:**

- **The Flock is far too strong,** by its second Copy at the start: with one it is even with a Pair. A lower limit of HP or 2 Copies at one time do not hold it enough.
- **The Loner** is near a Pair one against one and too strong three against three; back after 2 rounds it comes closer there, and falls off with the rank.
- **Hunters of Copies gain little by a longer wait:** about 3 points against a Loner one against one, three against three no more than everybody.

**Limits:** a row of 1920 battles is good for about 2 points of 100, of 800 for 3 to 4, of 384 for 5. The AI plans one turn ahead. Indications only.

## S078 · 2026-12-28 · The Nodes for the Copies

**Asked for by the user:** build the nodes, measure them, tune until fair. **Stopped by the user** before the end; half of the CPU.

**Setup:** the working tree after d1c6819; `mirror`, both sides the same drawn monsters, only the nodes for their Copies differ (`company=`), learned first, the other SP spent at random; no tamers; 5 × 5 one against one, 7 × 7 three against three; AI on both sides. Every monster starts with 1 Copy, 1 at one time, back after 2 rounds, no HP or AP on top.

**A, the draft:** Loner: Lone Strength 40 SP, Great Body 20. Pair: Second Copy 40, starts with 2 Copies 40. Flock: Second Copy 40, Third Copy 40.

| Teams | First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | by rank |
|---|---|---|---|---|---|---|---|---|---|
| 1 : 1 | Flock | Loner | 640 | 3.45 | 227 | 92 | 260 / 378 / 2 | 41 | 1: 31 · 5: 40 · 9: 42 · 13: 49 |
| 1 : 1 | Flock | Pair | 640 | 3.49 | 222 | 104 | 286 / 349 / 5 | 45 | 1: 54 · 5: 53 · 9: 41 · 13: 31 |
| 1 : 1 | Loner | Pair | 780 | 3.33 | 306 | 120 | 415 / 360 / 5 | 53 | 1: 68 · 5: 52 · 9: 46 · 13: 37 |
| 1 : 1 | Pair | the same without these nodes | 640 | 3.30 | 256 | 82 | 374 / 266 / 0 | 58 | 1: 44 · 5: 53 · 9: 67 · 13: 70 |
| 3 : 3 | Flock | Loner | 160 | 4.16 | 29 | 34 | 77 / 80 / 3 | 48 | 1: 48 · 5: 42 · 9: 42 · 13: 60 |
| 3 : 3 | Flock | Pair | 160 | 4.43 | 30 | 37 | 60 / 95 / 5 | 38 | 1: 45 · 5: 50 · 9: 35 · 13: 20 |
| 3 : 3 | Loner | Pair | 160 | 4.13 | 23 | 32 | 80 / 77 / 3 | 50 | 1: 58 · 5: 62 · 9: 45 · 13: 35 |

**C, Second Copy for 20 SP,** ranks 1 and 5:

| Teams | First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | by rank |
|---|---|---|---|---|---|---|---|---|---|
| 1 : 1 | Loner | Pair | 400 | 3.76 | 105 | 75 | 206 / 193 / 1 | 52 | 1: 53 · 5: 50 |
| 3 : 3 | Loner | Pair | 96 | 4.75 | 10 | 28 | 47 / 43 / 6 | 49 | 1: 56 · 5: 42 |

**B, Side by Side (1 AP beside another Copy of its Statue) in place of the second Copy at the start,** Second Copy still at 40 SP, ranks 9 and 13; stopped early:

| Teams | First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | by rank |
|---|---|---|---|---|---|---|---|---|---|
| 1 : 1 | Flock | Loner | 150 | 3.18 | 64 | 14 | 66 / 83 / 1 | 44 | 9: 36 · 13: 60 |
| 1 : 1 | Flock | Pair | 200 | 3.40 | 72 | 20 | 98 / 101 / 1 | 49 | 9: 48 · 13: 50 |
| 1 : 1 | Loner | Pair | 200 | 3.23 | 83 | 18 | 114 / 85 / 1 | 57 | 9: 60 · 13: 54 |
| 3 : 3 | Flock | Loner | 36 | 3.94 | 7 | 5 | 18 / 17 / 1 | 50 | 9: 38 · 13: 75 |
| 3 : 3 | Flock | Pair | 48 | 4.04 | 7 | 9 | 33 / 15 / 0 | 69 | 9: 67 · 13: 71 |
| 3 : 3 | Loner | Pair | 48 | 3.81 | 11 | 8 | 34 / 13 / 1 | 71 | 9: 88 · 13: 54 |

**What the rows show:**

- **A Pair that starts with 2 Copies is far too strong** late.
- **With Second Copy at 20 SP** Loner and Pair are level at low ranks.
- **With Side by Side** the kinds are near each other one against one; three against three the Pair falls behind, on 48 battles a row.

**Limits:** what is built joins B and C, which were not measured together. A row of 640 battles is good for about 4 points of 100, of 200 for 7, of 48 for 14. The AI plans one turn ahead. Indications only.

## S079 · 2026-12-29 · Copies for HP, a Better Statue for the Loner

**Asked for by the user:** go on measuring to find the best nodes for the Copies, first with the levers of Statue and Copies, then with less HP as the price of a Copy. Up to 75 % of the CPU.

**Setup:** copies of the working tree after 60db895 with other nodes; else as [S078](#s078--2026-12-28--the-nodes-for-the-copies): `mirror`, `company=`, no tamers, 5 × 5 one against one, 7 × 7 three against three, AI on both sides, seeds from 11000. Quick Call and Hale Call are banned on both sides (`ban=st_rounds:st_rounds`) but where the row says so. A Copy has at least 1 HP. Against a Pair a Flock is measured at ranks 9 and 13 alone: before Core they are the same.

**A, built after it.** Loner: a Copy back 1 round sooner (20 SP), 1 hit more for the Statue (40). Pair: Second Copy for 2 HP less (20), no second node. Flock: the same, and Third Copy for 2 HP less again (40).

| Teams | First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | by rank |
|---|---|---|---|---|---|---|---|---|---|
| 1 : 1 | Flock | Pair | 200 | 3.54 | 72 | 34 | 92 / 107 / 1 | 46 | 9: 44 · 13: 48 |
| 1 : 1 | Loner | Flock | 200 | 3.90 | 43 | 40 | 108 / 90 / 2 | 54 | 9: 56 · 13: 54 |
| 1 : 1 | Loner | Pair | 400 | 3.76 | 94 | 71 | 185 / 210 / 5 | 47 | 1: 49 · 5: 36 · 9: 50 · 13: 54 |
| 3 : 3 | Flock | Pair | 64 | 4.50 | 7 | 14 | 28 / 34 / 2 | 45 | 9: 48 · 13: 42 |
| 3 : 3 | Loner | Flock | 64 | 5.17 | 3 | 24 | 29 / 30 / 5 | 49 | 9: 45 · 13: 53 |
| 3 : 3 | Loner | Flock, with Quick Call | 32 | 4.50 | 6 | 10 | 16 / 16 / 0 | 50 | 9: 50 · 13: 50 |
| 3 : 3 | Loner | Pair, with Quick Call | 64 | 4.66 | 7 | 19 | 31 / 31 / 2 | 50 | 9: 44 · 13: 56 |
| 3 : 3 | Loner | Pair | 128 | 4.99 | 12 | 47 | 53 / 65 / 10 | 45 | 1: 44 · 5: 44 · 9: 48 · 13: 45 |

**B:** as A, but Second Copy costs no HP, and the Third Copy of the Flock (40 SP, 2 HP less) also lets it start with 2.

| Teams | First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | by rank |
|---|---|---|---|---|---|---|---|---|---|
| 1 : 1 | Flock | Pair | 200 | 3.04 | 97 | 16 | 123 / 77 / 0 | 62 | 9: 56 · 13: 67 |
| 1 : 1 | Loner | Pair | 400 | 3.77 | 91 | 71 | 170 / 225 / 5 | 43 | 1: 45 · 5: 30 · 9: 44 · 13: 52 |
| 3 : 3 | Flock | Pair | 64 | 4.14 | 13 | 11 | 49 / 13 / 2 | 78 | 9: 75 · 13: 81 |
| 3 : 3 | Loner | Pair | 128 | 4.91 | 11 | 39 | 50 / 73 / 5 | 41 | 1: 39 · 5: 47 · 9: 33 · 13: 45 |

**A with 3 HP more in the first node of the Loner, which then costs 40 SP;** ended early:

| Teams | First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | by rank |
|---|---|---|---|---|---|---|---|---|---|
| 1 : 1 | Loner | Pair | 300 | 3.85 | 65 | 67 | 143 / 157 / 0 | 48 | 1: 39 · 5: 49 · 9: 55 · 13: 48 |
| 3 : 3 | Loner | Pair | 96 | 4.81 | 7 | 30 | 41 / 52 / 3 | 44 | 1: 46 · 5: 46 · 9: 48 · 13: 38 |

**B with the same Loner;** ended early:

| Teams | First | Second | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | First / second / draw | First wins of 100 | by rank |
|---|---|---|---|---|---|---|---|---|---|
| 1 : 1 | Loner | Pair | 300 | 3.83 | 63 | 61 | 142 / 158 / 0 | 47 | 1: 39 · 5: 51 · 9: 51 · 13: 49 |
| 3 : 3 | Loner | Pair | 96 | 4.96 | 7 | 34 | 32 / 59 / 5 | 36 | 1: 42 · 5: 29 · 9: 44 · 13: 29 |

**Before these,** ended early, few battles: levers without any HP (Loner as in A, Pair with a Second Copy without a price) left the Loner behind three against three, 0 wins of 16 at rank 9.

**What the rows show:**

- **In A all pairings lie between 45 and 54 of 100.** The lowest single value is the Loner against the Pair one against one at rank 5, 36 on 100 battles.
- **In B the Flock is far too strong** three against three.
- **3 HP on top do not help the Loner** measurably at 40 SP.
- **Quick Call tips nothing** in A; a Loner that learned it had no use of it.

**Limits:** a row of 400 battles is good for about 5 points of 100, of 200 for 7, of 128 for 9, of 64 for 12, of 32 for 17. Not measured: Sturdy Copies, which a Loner has since in place of Quick Call; tamers. The AI plans one turn ahead. Indications only.

## S080 · 2026-12-29 · Points and slots: length, two ways, seat

**Asked for by the user,** 30 minutes at most on 75 % of the CPU: three of four cores, 26 minutes, one battle run cut off at the end and not counted.

**Setup:** `tools/sim.gd` in the branch `statue-power` on top of commit 52f068a, committed together with this entry; the AI on both sides; all monsters full-grown (rank 7), one Copy for each Statue, 3 Blocks and 3 Flows on 7 × 7. **Ways** are the two written down for each of the 12 monsters: the first moves and hunts Copies, the second strikes Statues. In the rows with ways set against each other the sides change from run to run.

| Row | Teams | Board | Tamers | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / two / draw | First Statue falls (mean round) | Copies felled per battle |
|---|---|---|---|---|---|---|---|---|---|---|
| Base: the 12, one of their ways at random | 3 : 3 | 7 × 7 | yes | 28 | 5.21 | 0 | 11 | 8 / 20 / 0 | 2.9 | 4.1 |
| As base, every Statue with 1 Power less (2 at the start) | 3 : 3 | 7 × 7 | yes | 26 | 3.77 | 2 | 0 | 15 / 11 / 0 | 2.0 | 4.1 |
| The same monsters, first way against second | 3 : 3 | 7 × 7 | yes | 26 | 4.88 | 0 | 7 | 11 / 14 / 1 | — | 4.1 |
| Any of the 129, slots at random | 3 : 3 | 7 × 7 | yes | 14 | 5.86 | 1 | 9 | 5 / 9 / 0 | — | 5.1 |
| One monster, first way against second | 1 : 1 | 5 × 5 | no | 168 | 5.14 | 0 | 95 | 41 / 126 / 1 | 5.1 | 1.3 |

Before the series a probe of 6 battles as the base row: 5.0 rounds, 1 under 3, 3 over 5.

**The two ways against each other:**

| Row | First way wins | Second way wins | Draw |
|---|---|---|---|
| 3 : 3, the same monsters | 13 | 12 | 1 |
| 1 : 1, all 12 | 96 | 71 | 1 |

One against one by monster, first : second, 12 or 16 battles each: Emberfang 12 : 4 · Riverclaw 7 : 9 · Cragboar 15 : 1 · Galehound 8 : 8 · Emberspit 8 : 7 · Raincrane 6 : 10 · Dustvulture 12 : 0 · Drownlily 4 : 8 · Seedspinner 5 : 7 · Rootcrag 5 : 7 · Kilnguard 9 : 3 · Bellwarden 5 : 7.

**Ways in mixed teams** (monsters on the winning side of those that went this way): with 3 Power the first 45 of 91, the second 39 of 77; with 2 Power the first 36 of 88, the second 42 of 68.

**What the rows show:**

- **Battles are longer than the aim of 2 to 4 rounds** with 3 Power; with 2 they lie within it and none went over 5.
- **With 2 Power the way of the Statues gains:** one announced attack then fells a Statue that has no point in Power. With 3 both ways were level.
- **Three against three neither way is ahead** when the same monsters meet. One against one it depends on the monster; Cragboar and Dustvulture have a clearly better way.
- **One against one with the same monster, side two wins 126 of 168.** On the same Speed side one acts first: acting first was a drawback there. Three against three this does not show clearly (39 to 54 in all four rows together).
- **Who lost two Statues first lost the battle** in 86 of 94 battles three against three.

**Limits:** the rows three against three are 14 to 28 battles, good for about 18 to 26 points of 100: only the length of the battles is clear from them, not who is stronger. The monsters of one side win and lose together, so their counts say less than their number. Only rank 7. The counter of tamer skills (18 a battle) also counts the uses Bond gives and is not used here. The AI plans one turn ahead. Indications only.

## S081 · 2026-12-30 · Hunting Copies: a Strike for all and 2 Power for a fallen Copy

**Asked for by the user,** 30 minutes at most on 75 % of the CPU: three of four cores, 28.6 minutes, probes included.

**Setup:** a copy of commit c38f176 outside the repository with switches for the variants, not committed. Three against three on 7 × 7, a side loses with two fallen Statues, the 12 species of Random Battle, no tamers. Both sides have the same monsters and builds; one AI is weighted to hunt Copies, the other is the built scoring (Statues). Every pairing is played twice with the seats changed, with the same seeds for all variants. The search differs from the built one: squares first, then skills, 500 tries a turn. **Strike:** 2 AP, the square ahead, 2 damage, 3 from Immortal on, nothing to a Statue, for both sides.

| Row | Rank | Battles | Hunter / Statue / draw | Hunter wins (of 100, 95 % range) | Mean rounds | Under 3 rounds | Over 5 rounds | Side one / two |
|---|---|---|---|---|---|---|---|---|
| Rules as built | 3 | 100 | 29 / 70 / 1 | 30 ± 8 | 4.77 | 0 | 33 | 50 / 49 |
| Rules as built | 15 | 54 | 25 / 29 / 0 | 46 ± 14 | 4.11 | 4 | 10 | 28 / 26 |
| Strike, 2 Power for a fallen Copy | 3 | 104 | 50 / 52 / 2 | 49 ± 9 | 4.62 | 0 | 25 | 48 / 54 |
| Strike, 2 Power for a fallen Copy | 15 | 62 | 28 / 33 / 1 | 46 ± 12 | 3.82 | 5 | 8 | 30 / 31 |
| The same, replacement after 3 rounds | 3 | 114 | 62 / 51 / 1 | 55 ± 9 | 4.66 | 0 | 26 | 55 / 58 |
| The same, replacement after 3 rounds | 15 | 62 | 31 / 31 / 0 | 50 ± 12 | 3.76 | 5 | 4 | 32 / 30 |

Share of the Power taken by fallen Copies in the battles the hunter won, rank 3 / 15: as built 26 / 12 of 100, Strike and 2 Power 54 / 43, with replacement after 3 rounds 51 / 39.

**Preselection,** other seeds, ranks 3 and 15 together, 22 to 28 battles a row (hunter wins of 100, mean rounds, under 3, over 5): Strike alone 48, 4.50, 0, 4 · 2 Power alone 45, 4.36, 0, 2 · Stamina (1 AP, 1 + a third of what is left) 39, 4.68, 0, 5 · Stamina and 2 Power 50, 4.17, 0, 3 · Strike and 2 Power 50, 4.19, 0, 2 · with replacement after 1 round 50, 4.17, 0, 1 · after 3 rounds 61, 4.21, 0, 3. Good for 12 to 21 points either way. The rules as built are missing here by a mistake at the start.

**What the rows show:**

- **At rank 3 hunting Copies is behind as built** and level with Strike and 2 Power: 18 points more on the same 50 pairings (± 12).
- **At rank 15 the hunter is not clearly behind as built, but wins by striking Statues;** with the change its Copies count for 43 of 100 of the Power taken.
- **At rank 3 battles stay longer than the aim** of 2 to 4 rounds in every row.
- **An AI without a set aim still prefers Statues:** Copies take 12 of 100 of the Power as built (rank 3, 15 battles), 25 and 22 with the change (rank 3 and 15, 16 and 10 battles).

**Limits:** the weights of the hunting AI were set by hand; it looks one turn ahead and does not coordinate. The other AI fells Copies too when it suits. At rank 15 about half of the searches ran out of tries. Not settled: replacement after 2 or 3 rounds, Stamina against a fixed Attack, the share of Strike and of the 2 Power. No tamers, nobody played it. Indications only.

## S082 · 2026-12-30 · The three levels of the new AI

**Asked for by the user** as the check after the AI was rebuilt (search, value of a missing Copy, three styles): 15 minutes, three of four cores.

**Setup:** `tools/sim.gd`, `drawn fallen=2 swap`, on the working tree on top of commit c38f176, not committed; the rules as built. Three against three on 7 × 7, no tamers, the 12 species of Random Battle, both sides the same style and the same monsters, every pairing twice with the seats changed.

| Levels | Rank | Style | Battles | Better level / other / draw | Mean rounds | Under 3 rounds | Over 5 rounds | Copies felled per battle |
|---|---|---|---|---|---|---|---|---|
| Hard against Normal | 15 | free | 18 | 12 / 6 / 0 | 3.3 | 4 | 0 | 1.2 |
| | 15 | hunter | 20 | 13 / 7 / 0 | 3.7 | 2 | 1 | 1.5 |
| | 15 | statue | 20 | 15 / 5 / 0 | 3.5 | 1 | 2 | 1.1 |
| | 3 | free | 52 | 27 / 22 / 3 | 4.3 | 2 | 7 | 1.3 |
| | 3 | hunter | 62 | 25 / 35 / 2 | 4.4 | 5 | 14 | 1.8 |
| | 3 | statue | 66 | 33 / 33 / 0 | 3.7 | 2 | 5 | 1.0 |
| Normal against Easy | 15 | free | 38 | 38 / 0 / 0 | 2.6 | 18 | 0 | 0.4 |
| | 15 | hunter | 38 | 31 / 5 / 2 | 3.0 | 10 | 0 | 0.7 |
| | 15 | statue | 38 | 29 / 9 / 0 | 2.8 | 16 | 0 | 0.4 |
| | 3 | free | 42 | 27 / 12 / 3 | 4.0 | 1 | 6 | 1.2 |
| | 3 | hunter | 50 | 34 / 15 / 1 | 4.0 | 6 | 6 | 1.4 |
| | 3 | statue | 52 | 36 / 16 / 0 | 3.6 | 1 | 2 | 0.8 |

**What the rows show:**

- **Normal beats Easy** at both ranks: 98 of 114 at rank 15, 97 of 144 at rank 3.
- **Hard beats Normal at rank 15** (40 of 58), **not at rank 3** (85 to 90, 5 draws). There Normal has nearly seen all there is: Hard ran out of tries in 2 of 1693 turns, Normal in 315 of 1698.
- **Hunters fell the most Copies,** those keen on Statues the fewest, in every pair of levels.
- **Time a turn at rank 15:** Hard 1.4 to 1.6 seconds, Normal about 0.5, Easy 0.1; at rank 3 Hard is hardly slower than Normal (0.21 to 0.28 against 0.22 to 0.24).

**Limits:** 18 to 66 battles a row, good for about 12 to 23 points either way; the two battles of a pairing are not independent. Hunter against Statue was not played, so nothing here says which way wins. Indications only.

## S083 · 2026-12-30 · Hunting Copies again with the new AI: a first choice on Normal

**Asked for by the user:** S081 again with the AI of S082, a first choice among variants on Normal, then the best on Hard. The run on Hard was put off by the user until the AI is finished. 15 minutes, probes included, three of four cores.

**Setup:** a copy of the working tree of S082 (on top of commit c38f176) outside the repository with switches for the variants, not committed. `drawn mirror fallen=2 swap style=hunter:statue level=normal`: three against three on 7 × 7, no tamers, both sides the same monsters and builds, every pairing twice with the seats changed, the same seeds for all variants. **Strike:** 2 AP, the square ahead, 2 damage, 3 from Immortal on, nothing to a Statue. **Stamina:** the same Strike for 1 AP, 1 damage and 1 more for every 3 of what is left of 2 × Movement + 1; a step costs 2, the Strike uses up the rest. The weights of the AI are unchanged; it counts the HP of a Copy in blows of the Strike.

| Row | Rank | Battles | Hunter / Statue / draw | Hunter wins (of 100, 95 % range) | Mean rounds | Under 3 rounds | Over 5 rounds | Power by fallen Copies (of 100, both sides) | Side one / two |
|---|---|---|---|---|---|---|---|---|---|
| Rules as built | 3 | 24 | 7 / 17 / 0 | 29 ± 15 | 4.17 | 2 | 1 | 10 | 13 / 11 |
| | 15 | 24 | 10 / 14 / 0 | 42 ± 20 | 3.54 | 5 | 2 | 9 | 10 / 14 |
| Strike | 3 | 22 | 10 / 12 / 0 | 45 ± 16 | 4.55 | 1 | 3 | 15 | 11 / 11 |
| | 15 | 24 | 15 / 8 / 1 | 65 ± 20 | 3.88 | 3 | 2 | 16 | 10 / 13 |
| 2 Power for a fallen Copy | 3 | 22 | 7 / 15 / 0 | 32 ± 15 | 4.27 | 2 | 3 | 19 | 12 / 10 |
| | 15 | 24 | 10 / 13 / 1 | 44 ± 12 | 3.50 | 3 | 1 | 11 | 9 / 14 |
| Strike, 2 Power | 3 | 24 | 13 / 10 / 1 | 56 ± 15 | 4.17 | 2 | 5 | 23 | 11 / 12 |
| | 15 | 30 | 15 / 15 / 0 | 50 ± 19 | 3.03 | 7 | 0 | 23 | 14 / 16 |
| Strike, 2 Power, replacement after 3 rounds | 3 | 22 | 9 / 12 / 1 | 43 ± 19 | 4.09 | 2 | 4 | 24 | 10 / 11 |
| | 15 | 28 | 13 / 15 / 0 | 46 ± 16 | 3.18 | 5 | 0 | 26 | 11 / 17 |
| Stamina | 3 | 18 | 9 / 8 / 1 | 53 ± 21 | 4.44 | 1 | 4 | 21 | 10 / 7 |
| | 15 | 24 | 8 / 16 / 0 | 33 ± 18 | 3.50 | 4 | 1 | 15 | 12 / 12 |
| Stamina, 2 Power | 3 | 20 | 9 / 11 / 0 | 45 ± 27 | 4.10 | 2 | 3 | 33 | 13 / 7 |
| | 15 | 24 | 13 / 11 / 0 | 54 ± 19 | 3.42 | 4 | 1 | 28 | 11 / 13 |

**What the rows show:**

- **At rank 3 hunting Copies is behind as built,** as in S081 (29 here, 30 there). Strike and 2 Power is 27 points above it on the same 12 pairings (± 24).
- **Nearest to an even share at both ranks:** Strike and 2 Power, then Stamina and 2 Power, then Strike and 2 Power with replacement after 3 rounds. The order of the last two is chance.
- **The hunter still takes more Power by attacks than by Copies** in every row.

**Limits:** 18 to 30 battles a row, good for 12 to 27 points either way; nearly all differences between variants lie within chance. Normal, not Hard: a choice of what to measure, no answer. No tamers, nobody played it. Indications only.

**Correction to S082:** its rows ran without `mirror`. Each level kept its own team through both battles of a pairing, so the two sides did not have the same monsters, and its results are less certain than stated there.

## S084 · 2026-12-30 · Hard thinks of the answer

**Asked for by the user** as the check after Hard was changed: it stops a search that finds nothing better for 400 tries, and plays up to six of its best turns on until its Copy has its next turn. 15 minutes, three of four cores.

**Setup:** `tools/sim.gd`, `drawn mirror fallen=2 swap level=hard:normal`, on the working tree on top of commit c38f176, not committed; the rules as built. Three against three on 7 × 7, no tamers, the 12 species of Random Battle, both sides the same style, monsters and builds, every pairing twice with the seats changed.

| Rank | Style | Battles | Hard / Normal / draw | Hard wins (of 100, 95 % range over pairings) | Mean rounds | Under 3 rounds | Over 5 rounds |
|---|---|---|---|---|---|---|---|
| 3 | free | 22 | 13 / 8 / 1 | 61 ± 18 | 4.36 | 0 | 4 |
| 3 | hunter | 22 | 15 / 6 / 1 | 70 ± 24 | 4.68 | 0 | 5 |
| 3 | statue | 24 | 17 / 5 / 2 | 75 ± 18 | 4.33 | 0 | 5 |
| 3 | all | 68 | 45 / 19 / 4 | 69 ± 11 | 4.46 | 0 | 14 |
| 15 | free | 18 | 10 / 8 / 0 | 56 ± 26 | 3.83 | 3 | 2 |
| 15 | hunter | 14 | 7 / 6 / 1 | 54 ± 35 | 5.21 | 0 | 6 |
| 15 | statue | 24 | 16 / 8 / 0 | 67 ± 14 | 3.50 | 3 | 1 |
| 15 | all | 56 | 33 / 22 / 1 | 60 ± 13 | 4.04 | 6 | 9 |

**What the rows show:**

- **Hard beats Normal at rank 3.** At rank 15 it is ahead, but the range still holds an even split.
- **Time a turn,** three processes at once: Hard 1.9 to 2.4 seconds at rank 15 (longest 6.0) and 1.4 to 1.6 at rank 3 (longest 3.6), Normal about 0.5 and 0.2.
- **Stopping early,** on 83 positions of rank 15 and 116 of rank 3 without playing on: 0.76 in place of 1.6 seconds and 0.27 in place of 0.35. The turn found was worse in 16 and in 4 of them, by more than 3 points in 7 and in 4.

**Limits:** 14 to 24 battles a row. [S082](#s082--2026-12-30--the-three-levels-of-the-new-ai) was played without `mirror`, so each level had teams of its own there; the two are not to be compared closely. The answer is the one a short look likes best, not every answer. No tamers. Indications only.

## S085 · 2026-12-30 · The new growth over all four stages

**Asked for by the user** as a short look for gross errors, such as battles that end in round 2, before playing. 13 minutes, three of four cores.

**Setup:** `tools/sim.gd`, `3 7 1000 8501 <rank> drawn mirror fallen=2 swap style=hunter:statue level=normal`, on a frozen copy of the working tree on top of commit c38f176, not committed. The rules as built: every species begins with 2 HP, 2 AP, 1 Movement and 1 Power, knows one attack at the start, Strike 1 and announced attack 2 damage, a fallen Copy costs 1 Power, five steps a stage. Three against three on 7 × 7, no tamers, the 12 species of Random Battle, both sides the same monsters and builds, every pairing twice with the seats changed.

| Rank | Battles | Hunter / Statue / draw | Hunter wins (of 100 decided, 95 % range over pairings) | Mean rounds | Under 3 rounds | Over 5 rounds | Power the hunter took by attacks / by Copies |
|---|---|---|---|---|---|---|---|
| 0 | 258 | 95 / 157 / 6 | 38 ± 5 | 3.46 | 48 | 17 | 143 / 146 |
| 3 | 204 | 88 / 115 / 1 | 43 ± 6 | 3.60 | 26 | 13 | 189 / 88 |
| 8 | 112 | 61 / 48 / 3 | 56 ± 8 | 4.41 | 1 | 23 | 263 / 169 |
| 13 | 50 | 28 / 22 / 0 | 56 ± 14 | 4.08 | 2 | 7 | 100 / 91 |
| 18 | 44 | 23 / 19 / 2 | 55 ± 15 | 4.00 | 5 | 5 | 104 / 65 |

**What the rows show:**

- **No gross error in length:** 3.5 to 4.4 rounds on average, no battle longer than nine. The start is the shortest: 19 of 100 battles at rank 0 and 13 at rank 3 end in round 2.
- **Hunting Copies is behind in Qi Gathering** (rank 0 and 3) and level with the other way within chance from rank 8 on.
- **The hunter takes about half of its Power or more by attacks** at every rank: the style leans to Copies, it does not leave Statues alone.

**A row that is missing:** rank 3 with 2 Power at the start was planned. The call lacked `power=2`, so the row repeated rank 3 as built and is left out. Whether 1 or 2 Power is better at the start has not been measured.

**Limits:** Normal, not Hard: a first look. 44 and 50 battles at the two late ranks, good for about 15 points either way. No tamers; nobody has played it. Indications only.

## S086 · 2026-12-30 · Steps and trades, Movement as a store, fixed places

**Asked for by the user** to see whether the changes were good, what the average is, and which skills and upgrades are far too weak or strong (diversity is welcome). 75 minutes, 16 processes on half of 32 cores, below normal priority.

**Setup:** `tools/sim.gd` on the working tree on top of commit 7191a00, not committed. The rules as built: a training is a step or two for one; at most 10 HP, 10 Movement, 5 AP, 5 Power; Movement a store; start 2 HP, 2 AP, 3 Movement, 2 Power; the aptitude gives one step at Foundation; fixed places for the first Minor, the third and the mastery; the own skill and the Statue trait take no passive place. Three against three on 7 × 7, `fallen=2`, no tamers.

- **A:** `3 7 100000 <8600+rank> <rank> drawn mirror fallen=2 swap style=hunter:statue level=normal time=4500`, as S085.
- **B and C:** `3 7 100000 <seed> <rank> fallen=2 level=normal detail time=4500`, all 129 species, own teams, free against free, random plans (species with ways go one of them).
- **D:** `3 7 100000 <8750+rank> <rank> drawn mirror fallen=2 swap level=hard time=4500`, free against free.

| Row | Rank | Battles | Wins side one / side two / draw | Mean rounds | Under 3 rounds | Over 5 rounds |
|---|---|---|---|---|---|---|
| A hunter / Statue | 0 | 4654 | 1982 / 2517 / 155 | 4.5 | 379 | 1380 |
| A hunter / Statue | 3 | 1894 | 506 / 1099 / 289 | 5.9 | 17 | 1068 |
| A hunter / Statue | 7 | 1006 | 378 / 586 / 42 | 4.9 | 13 | 313 |
| A hunter / Statue | 11 | 674 | 262 / 377 / 35 | 5.4 | 6 | 308 |
| A hunter / Statue | 15 | 614 | 227 / 361 / 26 | 5.1 | 4 | 223 |
| B free | 0 | 3964 | 1858 / 1863 / 243 | 4.9 | 212 | 1644 |
| B+C free | 3 | 2596 | 1096 / 1110 / 390 | 6.0 | 13 | 1512 |
| B+C free | 7 | 1639 | 760 / 752 / 127 | 5.3 | 33 | 722 |
| B+C free | 11 | 1269 | 602 / 586 / 81 | 5.4 | 14 | 579 |
| B+C free | 15 | 1170 | 549 / 560 / 61 | 5.2 | 18 | 461 |
| D Hard, free | 3 | 296 | 148 / 118 / 30 | 5.4 | 2 | 110 |
| D Hard, free | 15 | 154 | 82 / 70 / 2 | 4.4 | 4 | 24 |

(A: side one is the hunter, by team with `swap`; D: by seat.)

**What the rows show:**

- **Battles are longer than before and than the goal of 2 to 4 rounds:** 4.5 to 6.0 rounds on Normal against 3.5 to 4.4 in S085; at rank 3 more than half go over 5 rounds and 15 of 100 are draws. Hard is shorter (4.4 at rank 15, 16 of 100 over 5 rounds), rank 3 stays long (5.4, 37 of 100).
- **Hunting Copies is behind at every rank:** 44, 32, 39, 41 and 39 of 100 decided at ranks 0, 3, 7, 11, 15 (S085: 38 to 56). Rank 3 lies outside the frame of 40 to 60.
- **Training (B+C, by win share of the monster's side, base 46):** every kind lies between 43 and 48; giving up Power is lowest (43), plain HP and Movement highest (48). No training stands out.
- **Upgrades and Majors** lie between 44 and 50: Long Stride 44, the mastery 48, damage of the Strike 48 and 50.
- **Outliers:** knowing both attacks (the missing one learned: 52 to 58; Needles 58); Metal 50 and Stone 50 against Thunder 42 and Swarm 42; the side skills of the Elements that give tempo or Movement (Jolt, Ebb, Quicken, Pilfer, Tailwind, Gather, Bloom, Long Wind) 40 to 44; Swarm and Winged skills (Thousand Stings 40, Split 41, Swoop 41, Vault 41) low, Shift 52 and Shove 51 high. Species from 32 (Flashswift) to 60 (Bellwarden); seven of the ten best are of Metal.

**Limits:** Normal makes mistakes on purpose, and S085 was played on the old Normal, so the two compare roughly only. Plans are random, so a node's share says how it does in a random build, not in a good one; the three monsters of a side share every result, so about 3 points either way are chance in the tallies of nodes and 5 in those of species. No tamers; nobody has played it. Indications only.

## S087 · 2026-12-30 · No natural Power at Foundation

**Asked for by the user** as the short check after the natural Power at Foundation was taken out. 20 minutes, 15 processes on 32 cores, below normal priority.

**Setup:** as row A of [S086](#s086--2026-12-30--steps-and-trades-movement-as-a-store-fixed-places), on the same working tree with that one change: `3 7 100000 <8600+rank+100k> <rank> drawn mirror fallen=2 swap style=hunter:statue level=normal time=1200`, three seeds a rank (k = 0, 1, 2), the first as in S086. Rank 0 is not changed by the rule and stands as a control.

| Rank | Battles | Hunter / Statue / draw | Hunter wins (of 100 decided) | Mean rounds | Under 3 rounds | Over 5 rounds | S086: hunter, mean rounds |
|---|---|---|---|---|---|---|---|
| 0 | 4152 | 1757 / 2258 / 137 | 44 | 4.53 | 336 | 1300 | 44, 4.5 |
| 3 | 2092 | 814 / 1202 / 76 | 40 | 4.43 | 161 | 535 | 32, 5.9 |
| 7 | 1118 | 491 / 615 / 12 | 44 | 3.70 | 120 | 112 | 39, 4.9 |
| 11 | 750 | 326 / 418 / 6 | 44 | 4.10 | 48 | 121 | 41, 5.4 |
| 15 | 668 | 259 / 400 / 9 | 39 | 4.03 | 47 | 101 | 39, 5.1 |

**What the rows show:**

- **Battles are about a round shorter from rank 3 on** (3.7 to 4.4 rounds), with far fewer over 5 rounds and few draws; rank 0, unchanged, is now the longest (4.5, 31 of 100 over 5).
- **The hunter gains 4 to 8 points at ranks 3 to 11,** to 40 to 44, at the lower edge of the frame; at rank 15 it stays at 39.

**Limits:** Normal with its mistakes; 668 to 4152 battles a row, a few points either way are chance, more for the pairings of the 12 species. No tamers; nobody has played it. Indications only.

## S088 · 2026-12-30 · Power at the start and the win rule

**Asked for by the user:** Power 1 or 2 at the start, and whether a side loses with its second fallen Statue of three or with its last. 64 runs of 7 minutes, 16 processes on 32 cores, below normal priority.

**Setup:** the working tree of [S087](#s087--2026-12-30--no-natural-power-at-foundation), `3 7 100000 <8800+rank+100k> <rank> drawn mirror swap style=hunter:statue level=normal time=420` with four seeds a rank (k = 0 to 3) and one of four variants. `power=` moves the Power of every Statue by the same amount at every rank, so `power=1` is 1 less at every rank, not only at the start.

| Variant | Power | Lost with | Rank | Battles | Mean rounds | Under 3 rounds | Over 5 rounds | Draws | Hunter wins (of 100 decided) |
|---|---|---|---|---|---|---|---|---|---|
| A | 2 | second Statue | 0 | 1936 | 4.53 | 141 | 614 | 54 | 44 |
| A | 2 | second Statue | 3 | 1002 | 4.28 | 109 | 229 | 30 | 39 |
| A | 2 | second Statue | 7 | 530 | 3.69 | 65 | 47 | 7 | 47 |
| A | 2 | second Statue | 15 | 324 | 4.16 | 21 | 61 | 6 | 43 |
| B | 1 | second Statue | 0 | 2742 | 2.80 | 1552 | 187 | 84 | 48 |
| B | 1 | second Statue | 3 | 1432 | 2.90 | 744 | 113 | 30 | 46 |
| B | 1 | second Statue | 7 | 794 | 2.45 | 516 | 6 | 3 | 49 |
| B | 1 | second Statue | 15 | 454 | 3.06 | 171 | 21 | 7 | 42 |
| C | 1 | last Statue | 0 | 2178 | 4.58 | 448 | 828 | 185 | 46 |
| C | 1 | last Statue | 3 | 1102 | 4.73 | 166 | 383 | 119 | 42 |
| C | 1 | last Statue | 7 | 614 | 3.83 | 115 | 97 | 8 | 45 |
| C | 1 | last Statue | 15 | 336 | 4.60 | 24 | 103 | 22 | 38 |
| D | 2 | last Statue | 0 | 1722 | 6.50 | 14 | 1179 | 454 | 43 |
| D | 2 | last Statue | 3 | 884 | 6.28 | 7 | 546 | 216 | 35 |
| D | 2 | last Statue | 7 | 472 | 5.21 | 9 | 179 | 43 | 43 |
| D | 2 | last Statue | 15 | 278 | 5.54 | 0 | 123 | 27 | 43 |

**What the rows show:**

- **A** repeats S087 within chance (3.7 to 4.5 rounds).
- **B, 1 Power less with the second Statue:** the shortest, 2.5 to 3.1 rounds and few over 5, but over half the battles end in under 3 rounds (rank 0: 1552 of 2742; rank 7: 516 of 794). The hunter rises to 42 to 49.
- **C, 1 Power less with the last Statue:** about as long as A (3.8 to 4.7 rounds), with more draws at ranks 0 and 3 (185 and 119).
- **D, the last Statue with Power as now:** the longest, 5.2 to 6.5 rounds, 37 to 68 of 100 over 5, many draws at rank 0 (454 of 1722); the hunter at 35 to 43.

**Limits:** Normal with its mistakes; 278 to 2742 battles a row, a few points either way are chance. No tamers; nobody has played it. Indications only.

## S089 · 2026-12-31 · How differently the monsters play, with and without ghosts

**Asked for by the user:** 60 minutes at half the CPU with the monsters that have ways written down: is there still room for 128 distinct monsters, and do the skills keep the rules?

**Setup:** `godot/tools/playstyle.gd` ([tools](../godot/tools/README.md#how-a-monster-plays)) on the working tree of commit 157b3b6, 2 processes on 4 cores at the lowest priority. 17 species with two ways each (34 builds), drawn at random, 3 against 3 on 7 × 7, no tamers, Movement per turn, lost with the last Statue. Both sides look as deep as Normal but without its mistakes. “Turns” are those of one monster; the numbers of a monster are its sums of a battle divided by its turns, then compared in standard deviations. The tool did not write down which way a monster went; the ways were drawn again afterwards from the same seeds, and all 6636 rows matched. It writes them now.

| Row | Ghosts | Rank | Styles | Battles | Mean rounds | Under 3 | Over 5 | Draws | Taken squares | Squares in reach of a turn |
|---|---|---|---|---|---|---|---|---|---|---|
| g12a | yes | 12 | free | 164 | 4.07 | 12 | 27 | 5 | 8.7 | 31 (with g12b) |
| g12b | yes | 12 | free | 145 | 4.08 | 8 | 23 | 0 | 8.5 | — |
| n12 | no | 12 | free | 178 | 4.06 | 11 | 23 | 3 | 10.2 | 21 |
| g3 | yes | 3 | free | 194 | 4.60 | 7 | 47 | 7 | 8.3 | 20 |
| n3 | no | 3 | free | 281 | 4.37 | 21 | 64 | 7 | 10.0 | 14 |
| hs | yes | 12 | hunter against Statue | 144 | 4.24 | 14 | 30 | 5 | 8.6 | 31 |

**What the rows show:**

- **Told apart:** half the battles of a build find its other half among 34 in 72 to 95 of 100 cases (chance: 3), the more the more battles a build has.
- **In few ways:** the differences lie in about five independent directions: runs, leaps, moving enemies, terrain, and damage at once against announced; moving the own follows. Power by Strikes, distance to the enemy and to the own Statue hardly differ.
- **Two ways of one species lie nearly as far apart as two species:** 2.4 against 2.8 (rank 12, ghosts), so the choice shapes the play about as much as the species.
- **Close pairs across species (rank 12, ghosts with hs):** Emberspit Swooper and Sparkflies Thunderhead 0.5, Drownlily Flood and Raincrane Tide 0.6, Kilnguard Breaker and Reedtoad Snap 0.7.
- **Kin and Element:** builds of one Kin lie 2.6 apart, of one Element 2.8, of neither 3.0 (81, 52 and 428 pairs, chance not taken out): both shape the play little, the Element least.
- **Ghosts:** a monster reaches about 45 of 100 squares more in a turn; length and differences between the monsters stay as they are.
- **Hunter against Statue:** 73 to 66 of 139 decided battles; both ways win.
- **Far off at rank 12 with ghosts (hs included):** Bladesoul Blade Fence wins 68 of 100 (76 battles), Sparkflies Sting Cloud 67 (72); Galehound Gale 29 (68), Emberspit Artillery 39 (83).

**Rules:** 547 battles of random legal actions (273 with ghosts) and those above. No healing, no Power taken at once, no figure off the board, no preview that differed from what came. Two faults, both in Rain Hook and repaired after the run: it laid a Block instead of a Flow under a Copy that a Flow had carried round a corner (with and without ghosts), and a Flow under a Copy that stood on a ghost. Passage and Walking Roots can still set a ghost on a Flow (T125).

**Limits:** about 24 to 80 battles a build and row, so single wins of 100 are rough; which numbers were kept decides which differences are seen; a bot does not play for a plan of its own. 17 of 129 species: room for 128 is not shown by this. Announced attacks at random never aimed well, so uses that changed nothing say little. Nobody has played it. Indications only.

## S090 · 2026-12-31 · What each effect is worth on the same Surge

**Asked for by the user:** a small series to find how the effects of the [skill kit](analyses/2026-12-31-skill-kit.md) are best shared out: which are worth much on the announced attack (Surge), which do nothing, and what Thunder and Wind could take.

**Setup:** a copy of the working tree on top of commit 15c26b84 outside the repository, with switches for the effects, not committed. `tools/sim.gd`, `3 7 <40 or 16> <seed> <3 or 12> drawn mirror swap detail both=surge:plain give=surge:<effect>`: three against three on 7 × 7, the 16 species of Random Battle, no tamers, AI free and Hard on both sides. **Every** monster's Element attack is replaced by one plain Surge (2 AP, 2 damage, 1 Power, Swath); one side's has one effect on top. Damage upgrades still count, shape upgrades and second effects of the Element do not. Both sides have the same monsters, every battle is fought twice with the seats changed, and the rows of a rank use the same seeds, shorter rows fewer of them. Without an effect a pair is the same battle twice, so exactly 50. Seeds 9101 to 9103 (rank 3) and 9201 to 9204 (rank 12). 4160 battles, 152 processes, at most 28 at a time, 34 minutes; no errors. Speed and AP “as it announces” were added after a first look, and the rows that were still open got more battles.

**The effects.** Wins: of the side with the effect, in decided battles; ± is the 95 % range, taken over pairs. “Takes hold”: times in 100 announcements.

| Effect | When | Rank | Battles | Mean rounds | Under 3 | Over 5 | Draws | Wins | Of 100 | Takes hold |
|---|---|---|---|---|---|---|---|---|---|---|
| Turn | as it announces | 3 | 120 | 4.12 | 16 | 22 | 2 | 95 of 118 | 81 ± 7 | 37 |
| Turn | as it announces | 12 | 48 | 3.50 | 13 | 3 | 1 | 32 of 47 | 68 ± 16 | 41 |
| Hold | as it announces | 3 | 120 | 3.84 | 15 | 10 | 1 | 92 of 119 | 77 ± 8 | 65 |
| Hold | as it announces | 12 | 48 | 3.04 | 22 | 3 | 0 | 38 of 48 | 79 ± 12 | 61 |
| Speed −20 | as it announces | 3 | 120 | 3.80 | 15 | 11 | 2 | 87 of 118 | 74 ± 7 | 92 |
| Speed −20 | as it announces | 12 | 64 | 3.53 | 11 | 3 | 0 | 44 of 64 | 69 ± 13 | 106 |
| Speed −10 | as it announces | 3 | 80 | 3.79 | 10 | 9 | 0 | 59 of 80 | 74 ± 9 | 96 |
| Speed −10 | as it announces | 12 | 32 | 3.31 | 9 | 1 | 0 | 23 of 32 | 72 ± 13 | 119 |
| AP −1 | as it announces | 3 | 120 | 3.98 | 11 | 12 | 1 | 85 of 119 | 71 ± 8 | 75 |
| AP −1 | as it announces | 12 | 64 | 3.69 | 10 | 4 | 1 | 38 of 63 | 60 ± 12 | 85 |
| Thorns | while it waits | 3 | 120 | 4.21 | 7 | 18 | 0 | 72 of 120 | 60 ± 7 | 54 |
| Thorns | while it waits | 12 | 48 | 3.38 | 14 | 2 | 0 | 34 of 48 | 71 ± 12 | 72 |
| Step 1 | as it announces | 3 | 120 | 3.73 | 14 | 11 | 2 | 86 of 118 | 73 ± 7 | 65 |
| Step 1 | as it announces | 12 | 64 | 3.64 | 17 | 9 | 0 | 35 of 64 | 55 ± 10 | 58 |
| Block | as it announces | 3 | 120 | 4.05 | 6 | 12 | 2 | 67 of 118 | 57 ± 8 | 99 |
| Block | as it announces | 12 | 64 | 3.62 | 13 | 2 | 0 | 37 of 64 | 58 ± 10 | 97 |
| Cover | as it announces | 3 | 120 | 4.02 | 8 | 15 | 1 | 75 of 119 | 63 ± 7 | 33 |
| Cover | as it announces | 12 | 64 | 3.97 | 13 | 8 | 1 | 33 of 63 | 52 ± 11 | 50 |
| HP 1, 2 at most | as it announces | 3 | 120 | 4.17 | 9 | 19 | 3 | 65 of 117 | 56 ± 8 | 83 |
| HP 1, 2 at most | as it announces | 12 | 64 | 3.77 | 10 | 6 | 0 | 33 of 64 | 52 ± 11 | 84 |
| Flow | as it acts | 3 | 120 | 4.36 | 7 | 21 | 5 | 66 of 115 | 57 ± 7 | 82 |
| Flow | as it acts | 12 | 64 | 3.69 | 12 | 7 | 0 | 31 of 64 | 48 ± 10 | 89 |
| Light mark | as it acts | 3 | 120 | 4.16 | 7 | 17 | 2 | 56 of 118 | 47 ± 7 | 11 |
| Light mark | as it acts | 12 | 64 | 3.58 | 15 | 4 | 0 | 33 of 64 | 52 ± 10 | 4 |
| Cover | once it has acted | 3 | 80 | 4.25 | 2 | 10 | 2 | 42 of 78 | 54 ± 7 | 20 |
| Cover | once it has acted | 12 | 32 | 3.38 | 10 | 1 | 0 | 18 of 32 | 56 ± 8 | 20 |
| Push 1 | who it strikes | 3 | 120 | 4.21 | 8 | 19 | 4 | 58 of 116 | 50 ± 6 | 14 |
| Push 1 | who it strikes | 12 | 48 | 3.56 | 11 | 5 | 0 | 22 of 48 | 46 ± 8 | 9 |
| Hold | who it strikes | 3 | 80 | 4.14 | 2 | 11 | 0 | 40 of 80 | 50 ± 0 | 15 |
| Hold | who it strikes | 12 | 32 | 3.31 | 10 | 2 | 0 | 17 of 32 | 53 ± 6 | 9 |
| Speed −20 | who it strikes | 3 | 120 | 4.31 | 5 | 22 | 0 | 56 of 120 | 47 ± 5 | 15 |
| Speed −20 | who it strikes | 12 | 48 | 3.52 | 11 | 2 | 0 | 26 of 48 | 54 ± 6 | 9 |
| Speed −10 | who it strikes | 3 | 80 | 4.29 | 2 | 13 | 0 | 39 of 80 | 49 ± 2 | 14 |
| Speed −10 | who it strikes | 12 | 32 | 3.31 | 10 | 1 | 0 | 17 of 32 | 53 ± 6 | 9 |
| AP −1 | who it strikes | 3 | 120 | 4.45 | 4 | 23 | 5 | 53 of 115 | 46 ± 4 | 15 |
| AP −1 | who it strikes | 12 | 48 | 3.50 | 12 | 2 | 0 | 23 of 48 | 48 ± 4 | 9 |

What was counted: Turn, attacks turned · Hold, Speed and AP, enemy Copies affected (can be several an attack) · Thorns, times one ran into them · Step, steps taken · Block, Blocks laid, not whether they stopped anyone · Cover, skills absorbed · HP, HP gained · Flow, Copies carried by a square it had laid, either side's · Light mark, enemy Copies struck (own ones: 2 and 5) · Push, enemy Copies moved. Slowing by 10 as it announces changed the order against an enemy 21 and 26 times in 100 announcements (rank 3, rank 12), slowing by 20 changed it 32 and 25 times.

**The Elements in their own shapes,** each against the same plain Swath, so shape and effect together:

| Element | Attack | Rank | Battles | Mean rounds | Under 3 | Over 5 | Draws | Wins | Of 100 |
|---|---|---|---|---|---|---|---|---|---|
| Metal, today and draft | Swath, Thorns | 3 | 40 | 3.85 | 2 | 3 | 0 | 26 of 40 | 65 ± 13 |
| Metal, today and draft | Swath, Thorns | 12 | 16 | 3.38 | 6 | 1 | 0 | 12 of 16 | 75 ± 19 |
| Fire, today and draft | Swath, light mark | 3 | 40 | 4.00 | 3 | 6 | 1 | 21 of 39 | 54 ± 12 |
| Fire, today and draft | Swath, light mark | 12 | 16 | 3.56 | 3 | 0 | 0 | 10 of 16 | 62 ± 16 |
| Water, today and draft | Pike, Flow | 3 | 40 | 4.20 | 2 | 5 | 1 | 22 of 39 | 56 ± 15 |
| Water, today and draft | Pike, Flow | 12 | 16 | 4.19 | 4 | 3 | 1 | 6 of 15 | 40 ± 27 |
| Wood, today and draft | Lance, HP | 3 | 80 | 4.36 | 2 | 15 | 2 | 34 of 78 | 44 ± 11 |
| Wood, today and draft | Lance, HP | 12 | 32 | 3.97 | 5 | 5 | 1 | 11 of 31 | 35 ± 16 |
| Earth, today and draft | Star, Block | 3 | 40 | 3.70 | 4 | 2 | 0 | 13 of 40 | 32 ± 13 |
| Earth, today and draft | Star, Block | 12 | 16 | 3.88 | 2 | 2 | 0 | 9 of 16 | 56 ± 22 |
| Shadow today | Ring, Turn, 1 damage | 3 | 80 | 4.86 | 3 | 23 | 5 | 28 of 75 | 37 ± 11 |
| Shadow today | Ring, Turn, 1 damage | 12 | 32 | 3.97 | 7 | 5 | 2 | 13 of 30 | 43 ± 21 |
| Shadow draft | Ring, Turn, 2 damage | 3 | 80 | 4.85 | 6 | 26 | 3 | 26 of 77 | 34 ± 10 |
| Shadow draft | Ring, Turn, 2 damage | 12 | 32 | 3.94 | 4 | 4 | 1 | 12 of 31 | 39 ± 18 |
| Thunder today | Volley, light mark on a chosen square | 3 | 80 | 4.54 | 4 | 19 | 2 | 25 of 78 | 32 ± 10 |
| Thunder today | Volley, light mark on a chosen square | 12 | 32 | 3.94 | 5 | 6 | 1 | 13 of 31 | 42 ± 21 |
| Wind today | Volley, first square chosen | 3 | 80 | 4.10 | 6 | 10 | 2 | 39 of 78 | 50 ± 11 |
| Wind today | Volley, first square chosen | 12 | 32 | 4.00 | 4 | 7 | 0 | 14 of 32 | 44 ± 18 |
| Candidate | Volley, Speed −20 as it announces | 3 | 80 | 4.44 | 3 | 16 | 3 | 42 of 77 | 55 ± 12 |
| Candidate | Volley, Speed −20 as it announces | 12 | 32 | 4.06 | 2 | 7 | 0 | 16 of 32 | 50 ± 20 |
| Candidate | Volley, AP −1 as it announces | 3 | 80 | 4.41 | 4 | 16 | 3 | 39 of 77 | 51 ± 11 |
| Candidate | Volley, AP −1 as it announces | 12 | 32 | 3.81 | 6 | 4 | 0 | 18 of 32 | 56 ± 18 |
| Candidate | Volley, Cover as it announces | 3 | 80 | 4.19 | 7 | 17 | 0 | 39 of 80 | 49 ± 11 |
| Candidate | Volley, Cover as it announces | 12 | 32 | 4.19 | 7 | 7 | 1 | 14 of 31 | 45 ± 19 |
| Candidate | Volley, Step 1 as it announces | 3 | 80 | 4.26 | 6 | 14 | 2 | 41 of 78 | 53 ± 11 |
| Candidate | Volley, Step 1 as it announces | 12 | 32 | 3.59 | 8 | 3 | 0 | 18 of 32 | 56 ± 20 |

**What the rows show:**

- **When an effect acts decides more than which one it is.** On who is struck, Hold, Speed, AP and Push stay at 46 to 54: in 100 announcements the attack strikes 16 to 28 enemy Copies, and only 9 to 16 survive to feel it. The same Hold, Speed and AP on whoever stands in the squares as it is announced win 60 to 79.
- **Strongest:** Turn, Hold and Speed as it announces, at both ranks. The attack then also strikes more Copies (Hold 49, Speed 37 at rank 3, against 21 to 29 in the other rows).
- **Middle:** AP as it announces and Thorns. Step is strong at rank 3 and not told from nothing at rank 12.
- **Not told from nothing at rank 12:** Block, Cover, HP, Flow, light mark. At rank 3 Cover as it announces is worth something; HP, Flow and Block at most a little; the light mark nothing.
- **Slowing by 20 is not seen to be better than by 10.**
- **On Thunder's and Wind's Volley** the four candidates cannot be told apart (45 to 56): two squares hold fewer Copies than six. Thunder's present attack is below them at rank 3 (32 against 49 to 55), Wind's is not.
- **Elements off:** Thunder and Shadow lie low at rank 3, Metal high. Shadow gains nothing by 2 damage in place of 1, and Turn is strong on a Swath, so its Ring is the likely cause. Wood lies low at rank 12. Earth is low at rank 3 alone, where it is announced half as often.

**Limits:** 32 to 120 battles a row; with this many rows a few lie outside their range by chance, and the Elements with 16 battles say next to nothing. A Swath favours effects on whoever stands in its squares. The AI's valuation knows Hold (and that who is held is struck more often), the order of turns, a lost AP, Cover, HP, a turned attack and a light mark. It gives no value to a Flow or a Block as such or to the ground its own Thorns guard, and sees what happens as its attack acts only by playing on its six best turns; so Flow, Block, Thorns and all effects on who is struck may be worth more to a player. It also walks into Thorns often, where a player may stay out. For Block the copy lets the AI announce in all four directions, which the built AI does not try; it looks at two squares for the Block. A bot neither bluffs nor plans for a teammate's push. Nobody has played it. Indications only.

## S091 · 2027-01-01 · Basic skills and upgrades: where the battle stands

**Asked for by the user:** where we stand after the change to basic skills and 16 pools: length at several ranks, how the marks are spread and used, what needs changing.

**Setup:** commit 51234852 in a copy outside the repository; `tools/sim.gd` with lines for each monster and battle added, no rule or number changed. Three against three on 7 × 7, all 129 species, tamers drawn at random, AI free and Hard on both sides, lost with the last Statue, start 2 HP and 2 Power. No ⌂ entries. Rank rows: choices by the two ways, as in Random Battle. Mark rows: choices at random, so that who took an entry can be set against who was offered it and did not. ± is twice the standard error, a draw counts half; the three monsters of a side share one result, so the true noise of rows by monster is somewhat larger. About 75 minutes, 24 processes. Shortened for time: ranks 6 and 9, all rows after the marks; a row on Speed was dropped.

**By rank:**

| Rank | Battles | Mean rounds | Under 3 | Over 5 | Draws | Ended by the edge | Power taken: announced / fallen Copies / Strike on an exposed Statue / edge (of 100) |
|---|---|---|---|---|---|---|---|
| 0 | 240 | 7.11 ± 0.20 | 0 | 204 | 52 | 60 | 45 / 33 / 7 / 14 |
| 3 | 240 | 7.04 ± 0.20 | 0 | 195 | 39 | 61 | 57 / 23 / 8 / 13 |
| 6 | 228 | 6.41 ± 0.23 | 0 | 152 | 32 | 40 | 53 / 24 / 14 / 8 |
| 9 | 120 | 6.49 ± 0.32 | 1 | 89 | 19 | 23 | 58 / 20 / 13 / 10 |
| 12 | 240 | 5.75 ± 0.25 | 11 | 137 | 25 | 29 | 59 / 22 / 13 / 5 |
| 3, the 16 of Random Battle | 72 | 6.22 ± 0.42 | 0 | 44 | 8 | 10 | 62 / 24 / 6 / 8 |
| 12, the 16 of Random Battle | 72 | 6.32 ± 0.45 | 0 | 49 | 12 | 15 | 64 / 20 / 9 / 8 |
| 3, choices at random | 540 | 6.93 ± 0.14 | 0 | 424 | 98 | 135 | 57 / 22 / 7 / 14 |
| 12, choices at random | 540 | 6.34 ± 0.16 | 5 | 361 | 82 | 94 | 57 / 21 / 15 / 7 |

Of the 1,068 battles of the first five rows 128 ended in 2 to 4 rounds.

**What changes the length** (the rows with another start fight with the seeds of the rank rows):

| Change for both sides | Rank | Battles | Mean rounds | Under 3 | Over 5 | Draws | Battles in which a Copy came back |
|---|---|---|---|---|---|---|---|
| none | 0 | 240 | 7.11 ± 0.20 | 0 | 204 | 52 | 127 |
| 1 Power less (2 HP, 1 Power) | 0 | 120 | 5.07 ± 0.30 | 6 | 43 | 6 | 0 |
| 1 HP less (1 HP, 2 Power) | 0 | 120 | 6.54 ± 0.35 | 1 | 83 | 25 | 98 |
| none | 3 | 240 | 7.04 ± 0.20 | 0 | 195 | 39 | 94 |
| 1 Power less | 3 | 120 | 5.26 ± 0.35 | 6 | 43 | 11 | 11 |
| 1 HP less | 3 | 120 | 6.86 ± 0.31 | 0 | 90 | 14 | 75 |
| a fallen Copy costs 2 Power | 3 | 72 | 6.62 ± 0.41 | 0 | 49 | 14 | — |
| 1 AP more | 3 | 72 | 6.53 ± 0.41 | 0 | 50 | 12 | — |
| 1 damage more on announced attacks | 3 | 72 | 6.54 ± 0.39 | 0 | 49 | 11 | — |
| none | 12 | 240 | 5.75 ± 0.25 | 11 | 137 | 25 | 74 |
| 1 Power less | 12 | 120 | 4.35 ± 0.32 | 18 | 30 | 4 | 7 |
| a fallen Copy costs 2 Power | 12 | 72 | 5.07 ± 0.43 | 6 | 32 | 4 | — |
| 1 AP more | 12 | 72 | 5.38 ± 0.45 | 1 | 31 | 6 | — |
| 1 damage more on announced attacks | 12 | 72 | 5.68 ± 0.46 | 1 | 39 | 7 | — |

**Why battles are long:** of 100 announced attacks that acted, 35 to 46 struck an enemy Statue and 8 to 15 an enemy Copy; so about half struck no enemy. 10 to 16 attacks were announced a battle, for 12 Power on the board. Two to three Copies fell a battle. S088 had the same picture: 2 Power and the last Statue 6.3 to 6.5 rounds at ranks 0 and 3, 1 Power 4.6 to 4.7.

**Marks,** choices at random, 540 battles a rank. “Unused”: cards of 100 that were not used once in a battle. “Score”: of the monsters that have the mark on a card (all of its Kin or Element), with draws as half.

| Mark | Offered / taken at rank 3 | Unused, 3 | Uses a card, 3 | Score, 3 | Offered / taken at rank 12 | Unused, 12 | Uses a card, 12 | Score, 12 |
|---|---|---|---|---|---|---|---|---|
| Beast, Charging | 345 / 143 | 28 | 1.6 | 49 ± 5 | 1279 / 526 | 32 | 1.5 | 53 ± 5 |
| Winged, Flitting | 329 / 136 | 23 | 1.8 | 45 ± 5 | 1172 / 507 | 29 | 1.6 | 46 ± 5 |
| Scaled, Running | 260 / 109 | 19 | 2.0 | 51 ± 5 | 1205 / 465 | 29 | 1.7 | 49 ± 5 |
| Stone, Shoving | 293 / 135 | 29 | 1.5 | 48 ± 5 | 1029 / 463 | 36 | 1.4 | 53 ± 5 |
| Flora, Rooted | 307 / 135 | 28 | 1.7 | 53 ± 5 | 1252 / 489 | 31 | 1.6 | 52 ± 5 |
| Spirit, Trading | 371 / 154 | 25 | 1.8 | 56 ± 5 | 1333 / 576 | 34 | 1.5 | 50 ± 5 |
| Swarm, Sending | 338 / 149 | 19 | 2.0 | 49 ± 5 | 1369 / 586 | 27 | 1.7 | 49 ± 5 |
| Aquatic, Dragging | 269 / 111 | 16 | 2.1 | 49 ± 5 | 1056 / 463 | 28 | 1.6 | 48 ± 5 |
| Fire, Wide | 365 / 143 | 19 | 1.9 | 54 ± 5 | 1293 / 548 | 24 | 1.8 | 56 ± 5 |
| Wind, Reaching | 344 / 151 | 22 | 1.8 | 48 ± 5 | 1383 / 585 | 29 | 1.6 | 50 ± 5 |
| Water, Flowing | 341 / 144 | 28 | 1.5 | 48 ± 5 | 1216 / 523 | 34 | 1.4 | 48 ± 5 |
| Earth, Walling | 367 / 153 | 33 | 1.4 | 49 ± 5 | 1222 / 529 | 42 | 1.1 | 45 ± 5 |
| Wood, Growing | 307 / 116 | 14 | 2.1 | 52 ± 5 | 1236 / 522 | 15 | 2.1 | 51 ± 5 |
| Metal, Thorned | 326 / 128 | 20 | 2.0 | 51 ± 5 | 1231 / 532 | 30 | 1.6 | 52 ± 5 |
| Thunder, Quick | 350 / 148 | 24 | 1.9 | 48 ± 5 | 1500 / 661 | 30 | 1.7 | 47 ± 5 |
| Shadow, Covered | 335 / 141 | 14 | 1.9 | 50 ± 5 | 1386 / 620 | 22 | 1.8 | 52 ± 5 |

**Kins and Elements over all rows without a changed rule** (2,148 battles, about 1,600 monsters each, ± 2 to 3): Fire 54, Metal, Shadow, Spirit and Flora 52, Swarm 51, Stone, Scaled, Beast, Aquatic, Wood and Wind 50, Thunder and Water 48, Earth and Winged 47. First attack: Strike 50, Surge 50; mark of the Kin 50, of the Element 50 (± 1).

**Basic skills,** choices at random (rank 3 / 12):

| | Uses a card | Unused | Who took one against who was offered it and did not |
|---|---|---|---|
| Strike | 1.3 / 1.6 | 35 / 31 | −2 ± 7 / +1 ± 4 |
| Surge | 2.0 / 1.7 | 21 / 30 | −4 ± 7 / 0 ± 4 |
| Push | 2.0 / 1.4 | 18 / 34 | +3 ± 6 / −1 ± 4 |
| Pull | 1.8 / 1.4 | 19 / 31 | +6 ± 6 / +3 ± 4 |
| Move | 2.2 / 1.8 | 12 / 21 | −1 ± 6 / +2 ± 4 |

- **Hardly used** (not once in so many of 100 battles, rank 3 / 12): Surge with Shoving 60 / 70, Surge with Trading 56 / 64, Strike with Walling 49 / 43, with Rooted 53 / 44, with Thorned 55 / 40, with Quick 51 / 42; at rank 12 Pull with Walling 49, Push with Flowing 46, Push with Walling 45, Push with Charging 44.
- **Used most:** everything with Growing, Move with Wide, Trading, Thorned and Covered.

**Masteries and a second Copy:** the own mastery taken against not, rank 12: 52 ± 3 to 49 ± 2. For six species the one own mastery offered is a second Copy: taken 83 ± 12 (42 monsters), not taken 58 ± 10 (96). One second Copy for every monster of one side in pairs of equals: won 90 of 96 (score 94 ± 5), 4.11 ± 0.29 rounds, 13 under 3, 12 over 5, no draw. Split, taken 39 ± 11, not taken 51.

**What a stat is worth:** every monster of one side gets one step more, the same monsters on both sides, 96 battles a row.

| Step | Score, 3 | Score, 12 | Mean rounds 3 / 12 | Under 3 | Over 5 | Draws |
|---|---|---|---|---|---|---|
| 1 AP | 82 ± 7 | 61 ± 9 | 6.27 / 5.68 | 0 / 9 | 63 / 49 | 14 / 15 |
| 1 Movement | 71 ± 8 | 57 ± 9 | 6.82 / 6.05 | 0 / 9 | 76 / 59 | 24 / 19 |
| 1 Power | 70 ± 7 | 64 ± 9 | 7.30 / 6.45 | 0 / 3 | 79 / 68 | 40 / 19 |
| 2 HP | 68 ± 8 | 60 ± 9 | 7.03 / 6.36 | 0 / 1 | 75 / 66 | 29 / 19 |

Chosen in a tree at rank 12 (taken against offered and not): Power 53 to 46, AP 51 to 48, HP 51 to 49, Movement 48 to 54 (each ± 2 to 3).

**What the rows show:**

- **Battles are too long at every rank,** 5.8 to 7.1 rounds against a target of 2 to 4, and a quarter of those at the start are ended by the edge. By far the strongest lever tried is the Power: 1 less takes 1.4 to 2 rounds off. 1 HP less, 1 AP more, 1 damage more and a dearer fall do 0 to 0.7.
- **2 Power buys the return of Copies:** with 1 Power at rank 0 none ever comes back.
- **A second Copy is far stronger than any other single thing.**
- **Marks are close to each other in wins.** Fire lies above, Earth and Winged below the middle, by 3 to 4 points. Their use differs more than their wins.
- **At rank 3 AP is worth more than the other steps, at rank 12 the four cannot be told apart.**
- **Strike or Surge at the start, and whose mark is on it, makes no difference in wins.**

**Limits:** with about 200 comparisons some lie outside their range by chance; single upgrades and masteries have 30 to 100 monsters and are not reported but for the two above. The AI values no Flow or Block as such, so Flowing and Walling may be worth more to a player, and it does not plan with its partners (Sending, Relay). Nobody has played it. Indications only.

## S092 · 2027-01-01 · Weaker start, stronger Strikes, why Surges miss, the body entries, a second Copy with a price

**Asked for by the user:** the start with 1 Power and with 1 HP, Strikes of 2 damage, whether Surges miss because their area is smaller or because there are more ways to get away, and the new steps of the body. 2 to 4 rounds are not an aim that must be met.

**Setup:** commit 21212948 in a copy outside the repository; lines added that count, no rule or number of the build changed but by the options of `tools/sim.gd`. Ten battles with the seeds of the first cell were also fought by the untouched build: the same result. Three against three on 7 × 7, all species, tamers at random, AI free and Hard on both sides, lost with the last Statue. No ⌂ entries. Cells of the start: choices by the two ways, the same seeds for all cells of a rank. Other rows: start 2 HP, 2 Power, Strike 1. ± is twice the standard error, a draw counts half. About 80 minutes, 28 processes, 5,400 battles. Shortened for time: rank 6 with three cells of 80 battles.

**Start and Strike** (“2 / 1 / 2” is 2 HP, 1 Power, Strikes of 2; `strike=` also raises the own attacks at once):

| Rank | HP / Power / Strike | Battles | Mean rounds | Under 3 | Over 5 | Draws | Ended by the edge | A Copy came back in | The side acting first won |
|---|---|---|---|---|---|---|---|---|---|
| 0 | 2 / 2 / 1 | 160 | 7.18 ± 0.25 | 0 | 129 | 40 | 46 | 96 | 49 ± 7 |
| 0 | 2 / 1 / 1 | 160 | 5.61 ± 0.29 | 1 | 78 | 14 | 14 | 0 | 50 ± 8 |
| 0 | 1 / 1 / 1 | 160 | 4.73 ± 0.29 | 12 | 48 | 10 | 11 | 0 | 48 ± 8 |
| 0 | 2 / 2 / 2 | 160 | 6.86 ± 0.27 | 0 | 120 | 35 | 40 | 130 | 62 ± 7 |
| 0 | 2 / 1 / 2 | 160 | 4.62 ± 0.28 | 12 | 43 | 5 | 7 | 0 | 50 ± 8 |
| 0 | 1 / 1 / 2 | 160 | 4.56 ± 0.28 | 13 | 39 | 9 | 10 | 0 | 48 ± 8 |
| 3 | 2 / 2 / 1 | 160 | 7.00 ± 0.28 | 0 | 123 | 36 | 41 | 90 | 51 ± 7 |
| 3 | 2 / 1 / 1 | 160 | 5.31 ± 0.30 | 6 | 69 | 12 | 13 | 35 | 46 ± 8 |
| 3 | 1 / 1 / 1 | 160 | 5.03 ± 0.30 | 8 | 55 | 10 | 14 | 8 | 49 ± 8 |
| 3 | 2 / 2 / 2 | 160 | 6.88 ± 0.24 | 0 | 124 | 27 | 33 | 120 | 61 ± 7 |
| 3 | 2 / 1 / 2 | 160 | 5.12 ± 0.29 | 12 | 57 | 11 | 10 | 38 | 53 ± 8 |
| 3 | 1 / 1 / 2 | 160 | 5.09 ± 0.30 | 5 | 59 | 12 | 15 | 14 | 53 ± 8 |
| 6 | 2 / 2 / 1 | 80 | 6.56 ± 0.37 | 0 | 55 | 14 | 17 | 31 | 45 ± 10 |
| 6 | 2 / 1 / 1 | 80 | 5.62 ± 0.40 | 1 | 43 | 7 | 6 | 16 | 42 ± 11 |
| 6 | 2 / 1 / 2 | 80 | 4.96 ± 0.42 | 5 | 27 | 5 | 6 | 26 | 48 ± 11 |
| 12 | 2 / 2 / 1 | 160 | 6.10 ± 0.33 | 8 | 96 | 24 | 26 | 75 | 52 ± 7 |
| 12 | 2 / 1 / 1 | 160 | 5.81 ± 0.34 | 7 | 79 | 22 | 26 | 52 | 54 ± 7 |
| 12 | 1 / 1 / 1 | 160 | 5.92 ± 0.35 | 8 | 91 | 22 | 26 | 61 | 53 ± 7 |
| 12 | 2 / 2 / 2 | 160 | 5.34 ± 0.31 | 13 | 72 | 10 | 13 | 86 | 64 ± 7 |
| 12 | 2 / 1 / 2 | 160 | 5.25 ± 0.36 | 22 | 66 | 15 | 21 | 62 | 63 ± 7 |
| 12 | 1 / 1 / 2 | 160 | 5.04 ± 0.35 | 19 | 62 | 13 | 16 | 60 | 59 ± 7 |

“Won in the end”: of the decided battles, those won by the side that had lost the first Copy or the first Power. Strikes: cards `strike_…` alone. Damage: HP taken from Copies by Strikes, Pushes and Pulls (they count as one kind), of 100.

| Rank | HP / Power / Strike | Power taken: announced / fallen Copies / exposed / edge (of 100) | Won in the end after the first lost Copy | After the first lost Power | Uses a Strike card | Strikes unused (of 100) | Surges unused (of 100) | Damage |
|---|---|---|---|---|---|---|---|---|
| 0 | 2 / 2 / 1 | 43 / 33 / 7 / 17 | 29 of 115 | 32 of 120 | 1.3 | 32 | 20 | 52 |
| 0 | 2 / 1 / 1 | 46 / 47 / 0 / 6 | 29 of 125 | 29 of 146 | 0.9 | 45 | 33 | 53 |
| 0 | 1 / 1 / 1 | 26 / 70 / 0 / 4 | 36 of 147 | 33 of 150 | 0.7 | 53 | 51 | 64 |
| 0 | 2 / 2 / 2 | 29 / 51 / 8 / 11 | 26 of 124 | 26 of 125 | 1.3 | 35 | 29 | 66 |
| 0 | 2 / 1 / 2 | 29 / 69 / 0 / 3 | 26 of 149 | 28 of 155 | 0.8 | 49 | 52 | 70 |
| 0 | 1 / 1 / 2 | 25 / 71 / 0 / 4 | 31 of 148 | 31 of 151 | 0.7 | 51 | 55 | 69 |
| 3 | 2 / 2 / 1 | 50 / 26 / 9 / 16 | 33 of 118 | 27 of 124 | 1.3 | 36 | 22 | 54 |
| 3 | 2 / 1 / 1 | 55 / 35 / 4 / 6 | 33 of 123 | 32 of 148 | 0.9 | 46 | 31 | 59 |
| 3 | 1 / 1 / 1 | 65 / 27 / 1 / 7 | 24 of 96 | 27 of 150 | 0.7 | 53 | 38 | 56 |
| 3 | 2 / 2 / 2 | 40 / 38 / 11 / 11 | 35 of 128 | 32 of 133 | 1.4 | 33 | 31 | 69 |
| 3 | 2 / 1 / 2 | 42 / 48 / 5 / 5 | 40 of 143 | 39 of 149 | 0.9 | 47 | 42 | 71 |
| 3 | 1 / 1 / 2 | 50 / 41 / 3 / 6 | 31 of 125 | 25 of 148 | 0.8 | 51 | 44 | 67 |
| 6 | 2 / 2 / 1 | 48 / 22 / 14 / 12 | 16 of 64 | 17 of 66 | 1.7 | 30 | 21 | 60 |
| 6 | 2 / 1 / 1 | 53 / 26 / 10 / 7 | 18 of 62 | 22 of 73 | 1.3 | 38 | 23 | 58 |
| 6 | 2 / 1 / 2 | 40 / 36 / 14 / 6 | 15 of 67 | 15 of 75 | 1.2 | 39 | 30 | 76 |
| 12 | 2 / 2 / 1 | 40 / 24 / 19 / 9 | 30 of 129 | 38 of 136 | 1.7 | 30 | 33 | 64 |
| 12 | 2 / 1 / 1 | 45 / 25 / 13 / 10 | 32 of 119 | 34 of 138 | 1.3 | 38 | 34 | 61 |
| 12 | 1 / 1 / 1 | 44 / 26 / 12 / 11 | 42 of 127 | 47 of 138 | 1.2 | 43 | 34 | 59 |
| 12 | 2 / 2 / 2 | 33 / 30 / 26 / 3 | 44 of 149 | 45 of 150 | 1.6 | 35 | 43 | 74 |
| 12 | 2 / 1 / 2 | 38 / 32 / 17 / 8 | 33 of 140 | 29 of 145 | 1.2 | 42 | 46 | 75 |
| 12 | 1 / 1 / 2 | 36 / 33 / 20 / 5 | 31 of 146 | 31 of 147 | 1.2 | 45 | 47 | 74 |

What is missing to 100 in the Power at ranks 6 and 12 was taken by tamer skills and other effects.

**What becomes of an announced attack.** “Now”: choices at random, 400 battles a rank (rank 3: 7.24 ± 0.16 rounds, 0 under 3, 345 over 5, 87 draws; rank 12: 6.45 ± 0.18, 3, 279, 59). “Before”: the tag `fixpoint-2026-12-31`, its own species choices, with 2 Power, 120 battles a rank (6.12 ± 0.31, 0, 73, 11; 5.84 ± 0.31, 0, 68, 8). Attacks still waiting at the end of a battle are left out. Of 100 announced:

| | Now, rank 3 | Before, rank 3 | Now, rank 12 | Before, rank 12 |
|---|---|---|---|---|
| Attacks counted | 4,605 | 1,128 | 5,571 | 1,533 |
| Squares, mean | 1.9 | 4.1 | 2.4 | 4.6 |
| With 1 square | 57 | 5 | 45 | 3 |
| Nobody stood there as it was announced | 18 | 10 | 8 | 4 |
| **Struck an enemy** | **43 ± 1** | **56 ± 3** | **37 ± 1** | **39 ± 2** |
| Struck an enemy Statue / Copy | 37 / 10 | 49 / 12 | 32 / 8 | 32 / 11 |
| The attacker fell first | 16 | 14 | 15 | 16 |
| The attack was broken off | 0 | 0 | 11 | 13 |
| Struck, if somebody stood there | 47 | 59 | 38 | 40 |
| Struck, with the hit rates of now and the sizes of before | 49 | | 41 | |

Hit rate by number of squares (± about 2 to 6 for 1 to 4, and for 6; the rest has few attacks):

| Squares | 1 | 2 | 3 | 4 | 6 | 9 |
|---|---|---|---|---|---|---|
| Now, rank 3 | 38 | 48 | 51 | 49 | 54 | 64 |
| Before, rank 3 | 60 (52 attacks) | 49 | 46 | 57 | 60 | 73 (30) |
| Now, rank 12 | 34 | 34 | 38 | 43 | 47 | 54 |
| Before, rank 12 | 40 (40) | 31 | 35 | 33 | 46 | 46 |

What became of the targets that stood in the squares as the attack was announced (of 100):

| | Statues, now 3 | Statues, before 3 | Statues, now 12 | Statues, before 12 | Copies, now 3 | Copies, before 3 | Copies, now 12 | Copies, before 12 |
|---|---|---|---|---|---|---|---|---|
| struck | 45 | 52 | 25 | 24 | 9 | 11 | 9 | 10 |
| the attacker was moved away | 33 | 24 | 37 | 28 | 3 | 2 | 1 | 2 |
| the attacker was turned | 1 | 3 | 2 | 6 | 0 | 0 | 0 | 1 |
| the attacker fell | 17 | 13 | 14 | 17 | 20 | 18 | 14 | 16 |
| broken off | 0 | 0 | 11 | 13 | 0 | 0 | 9 | 13 |
| the target had fallen | 3 | 4 | 3 | 3 | 6 | 9 | 7 | 11 |
| it walked off by its own steps | — | — | — | — | 36 | 40 | 26 | 30 |
| it went by a card of its own | — | — | — | — | 10 | 5 | 12 | 4 |
| its own side moved it (cards) | 0 | 1 | 1 | 1 | 4 | 2 | 5 | 3 |
| the enemy side moved it (cards) | — | — | — | — | 5 | 3 | 8 | 3 |
| stood there unhurt | 1 | 0 | 6 | 7 | 1 | 2 | 2 | 3 |

- Of the attackers moved off a target, 74 of 100 (rank 3) and 63 (rank 12) were moved by a card of the enemy; of those cards 76 and 78 were basic Pushes and Pulls. Before, all were own skills, as there were no basic ones.
- Of 100 attacks of now that struck nobody, rank 3 / 12: nobody stood there 24 / 10, the attacker was moved or turned 34 / 43, it fell 24 / 21, it was broken off 0 / 15, the target walked off 8 / 3, had fallen 4 / 4, was moved by others 3 / 2, left by a card of its own 2 / 1.
- With the start 2 / 1 / 1 and 2 / 1 / 2 at rank 3, 37 and 38 of 100 struck an enemy; nobody stood there in 20 and 23.

**Entries of the body.** “Against”: score of those who took it less that of those who were offered it, could take it and did not, choices at random (2,400 monsters a rank). “Gift”: one side has it on top, the same monsters on both sides, 100 battles a row. “Chosen”: how often the two ways take it when it is open.

| Entry | Chosen, 3 / 12 | Against, 3 | Against, 12 | Gift, 3 | Gift, 12 |
|---|---|---|---|---|---|
| +3 HP | 64 / 78 | +6 ± 9 | +4 ± 6 | | |
| +1 AP | 69 / 79 | +9 ± 10 | −8 ± 6 | | |
| +1 Movement +1 HP | 38 / 52 | +9 ± 9 | 0 ± 6 | | |
| +1 Power +1 HP | 39 / 47 | −2 ± 9 | +1 ± 7 | | |
| +2 AP −1 Movement −1 HP | 68 / 74 | −3 ± 7 | −4 ± 6 | 70 ± 8 | 56 ± 9 |
| +5 HP −1 Movement | 63 / 70 | −6 ± 7 | +6 ± 5 | 58 ± 8 | 66 ± 8 |
| +2 Movement −1 HP | 35 / 48 | 0 ± 7 | −3 ± 5 | 64 ± 9 | 61 ± 8 |
| +2 Power −1 HP | 32 / 49 | −3 ± 7 | +2 ± 5 | 56 ± 7 | 62 ± 8 |
| +1 AP +1 Movement −2 HP | — / 84 | — | +2 ± 8 | | |
| Limit: +2 AP, HP at most 4 | — / 88 | — | −18 ± 13 | (89 ± 5) | 41 ± 9 |

| Gift row | Mean rounds 3 / 12 | Under 3 | Over 5 | Draws |
|---|---|---|---|---|
| +2 AP −1 Movement −1 HP | 6.12 ± 0.33 / 6.18 ± 0.41 | 0 / 4 | 58 / 63 | 11 / 17 |
| +5 HP −1 Movement | 7.39 ± 0.33 / 6.65 ± 0.40 | 0 / 2 | 82 / 77 | 33 / 20 |
| +2 Movement −1 HP | 6.42 ± 0.35 / 6.33 ± 0.41 | 0 / 3 | 67 / 60 | 19 / 26 |
| +2 Power −1 HP | 8.09 ± 0.26 / 7.00 ± 0.39 | 0 / 2 | 95 / 81 | 53 / 29 |
| Limit | 5.49 ± 0.37 / 5.50 ± 0.39 | 0 / 4 | 44 / 44 | 10 / 10 |

Body knots are the 2nd, 5th and 8th; the limit stands at the 8th alone, so its gift at rank 3 is no case of the game. By the two ways +5 HP −1 Movement at rank 3 scored 38 ± 6 taken against 56 ± 8 not. Monsters with 0 Movement at rank 3, choices at random: 45 ± 3 (672), with 1: 52 ± 3.

**A second Copy with its price** (HP at most 3, 1 AP less) for every monster of one side in pairs of equals, 120 battles a row: rank 12: 54 ± 9 (5.26 ± 0.38 rounds, 10 under 3, 50 over 5, 8 draws); rank 3: 28 ± 7 (6.97 ± 0.29, 0, 95, 27). In a tree it can come at the 12th knot alone, so rank 3 is no case of the game. Without the price it was 94 ± 5 (S091). In drawn trees 53 monsters of 2,400 had it: 44 ± 13.

**Kins and Elements,** choices at random, both ranks, about 600 monsters each, ± 4: Swarm 54, Spirit 53, Aquatic and Beast 51, Flora and Stone 50, Scaled 46, Winged 45; Metal 55, Shadow and Wood 51, Wind 50, Water and Thunder 49, Fire 48, Earth 47. Who took a card with the mark against who was offered it and did not, rank 3 / 12: Swarm 59 ± 10 to 54 ± 8 / 53 ± 6 to 59 ± 14; Thunder 47 ± 8 to 47 ± 10 / 50 ± 6 to 47 ± 17.

**What the rows show:**

- **1 Power less is again what shortens battles at the start:** 1.6 and 1.7 rounds at ranks 0 and 3. At rank 12 the cells with Strikes of 1 cannot be told apart.
- **1 HP less on top of it** takes 0.9 rounds off at rank 0 and nothing that can be told at ranks 3 and 12. At rank 0 fallen Copies then take 70 of 100 Power and half of the Surges are never used.
- **With 1 Power no Copy comes back at rank 0,** and seldom at rank 3.
- **Strikes of 2 do not make Strikes used more often.** They do more of the damage, announced attacks become fewer and take less of the Power, and the side that acts first wins 61 to 64 of 100 with 2 HP and 2 Power at all three ranks and with 2 HP and 1 Power at rank 12.
- **1 HP does not make acting first decide** (48 to 53 with Strikes of 1).
- **First blood decides much in every cell, the present one too:** who loses the first Copy loses 67 to 83 of 100 decided battles. A weaker start does not change that visibly.
- **Surges strike less than before at rank 3, and about half of the difference comes with the smaller area;** the other half stays when the sizes are made equal, and there the attacker is moved away more often. At rank 12 the difference is too small to be told from nothing.
- **A Surge fails at its attacker more than at its target:** the attacker is pushed or pulled away or felled. Statues do not walk off; Copies do, and are rarely struck in either build.
- **The entries of the body are close to each other.** Two marks: the limit is weak at the only rank it can come at, and 2 Power lengthen battles and bring draws.
- **The second Copy with its price is near the aim at the only rank it can come at.**

**Limits:** who loses the first Copy may be behind already, so “decides” does not mean “causes”. “Before” differs in more than area and basic skills (trees, stats, own skills), and the share of one half rests on a difference of 13 ± 3. With about 150 comparisons some lie outside their range by chance; the three monsters of a side share one result, so the noise of rows by monster is somewhat larger than given. Gifts ignore the caps of the trees (5 AP). The AI values no Flow or Block as such and does not plan with its partners. In 10 of 540 processes, all at rank 12, the rules ran into an endless recursion (`_shove_on`), which the engine broke off; the battles went on, the push then moved nobody. Nobody has played it. Indications only.
