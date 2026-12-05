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
