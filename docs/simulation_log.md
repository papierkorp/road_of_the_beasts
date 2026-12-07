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
