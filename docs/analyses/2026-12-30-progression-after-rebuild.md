# Does the rebuilt progression hold?

Independent design review, 30 December 2026, of the four-step growth on `statue-power`, commit `3d28464`. A snapshot, no rules. The review of the state before the rebuild: [2026-12-30-progression.md](2026-12-30-progression.md). Current rules: [Monsters](../battle/monsters.md), [Battle](../battle/battle.md), [The Inner World](../inner_world/inner_world.md).

**Evidence.** Documents, code and data were read; own scripts counted real offers (`Growth.offers`) for all 129 species. The 233 rule tests pass; 2 picture tests failed at first because the test copy lacked `docs/`, and passed once it was there. **Not done:** no play, no simulation, no window. Moves between homes were computed with the conditions of a home, not in the scene.

**Marks:** [C] fact from the code · [K] own calculation · [G] guess.

## 1. Verdict

**It holds, with changes.** The frame is good: 16 steps, one choice a step, small numbers, two kinds of attack. Three things work against the goals: the start has hardly an answer to an attack, many Majors do nothing, and the home punishes raising a monster. All three are cheap to mend. For 50 hours a reason to raise the fourth monster is still missing.

## 2. Strengths and problems

**Strengths**

1. **Damage and HP stay in proportion.** Among the presets of Random Battle a Copy falls to about two blows at every stage [K].
2. **One species really becomes two.** Two Emberfang, grown by real offers, ended at 2 HP / 4 AP / 4 Movement / 3 Power as a hunter of Copies and at 7 / 3 / 2 / 3 with an announced attack of 4 damage as a hunter of Statues [K].
3. **The third Minor specialises,** so a role is within reach at Common talent too.

**Problems**

1. **The start cannot answer.** Only 16 of 129 species can push, turn or stop an attacker at the start, 19 when counted generously [K]. On `main` every one could, by the first skill of its Kin.
2. **Raising is worse than catching.** A Galehound raised at home to rank 15 lost 15 of its 16 choices on the pasture; one caught wild loses none [K].
3. **Dead Majors.** 48 species have a passive own skill, which takes their only passive place until Core. With fitting ground and zone, for 62 % of them nothing offered at the first Major worked before Core. At the end at least one of their four Majors cannot be used, except with very good feng shui [K].

## 3. Played through

Own paths with real offers [K]:

| Monster, home | Course | End (HP / AP / Movement / Power) |
|---|---|---|
| Emberfang, Hunter, Heart | Endurance twice, Strike of 2 from rank 3, Discipline at rank 9 | 2 / 4 / 4 / 3 |
| Emberfang, Guardian, ground and zone | 4 damage at rank 4, Bond at rank 9 | 7 / 3 / 2 / 3 |
| Rootcrag, Guardian, **zone alone** | rank 3: Eager or Long Stride, both without effect until Core; rank 14: only Wall left | 14 / 3 / 1 / 2 |
| Rootcrag, Guardian, **ground alone** | Strike of 3 on a line of 3 from rank 7 | 14 / 3 / 1 / 2 |
| Raincrane, Hunter, Training Ground | Strike of 3 from rank 7, a second Copy at the end | 4 / 4 / 4 / 2 |
| Kilnguard, Keeper, Blessed | an attack on 3 × 3 squares at rank 0 | 5 / 3 / 2 / 4 |

- **A real choice:** rank 4 (specialising) and the trades from Core on.
- **Little choice:** the last two or three Minors. A monster learns 8 of about 17 and carries 5 or 6 active skills at most.
- **One answer:** damage, whenever it is offered. In a home with the zone alone 2 Minors are left on average at the last pick, in 24 % of cases one.
- **Dead end:** outside the Heart Voidgazer learns 8 of its 12 choices; its Kin has no ground.

### Aptitudes

- All four are alike at ranks 0 to 2; Strategist and Keeper are identical up to rank 10 [C].
- From rank 3 to 10 the Guardian beats every spread of stats of these two [K].
- At the end a Guardian beats 94 % of the spreads of a Hunter, who keeps only the highest Movement [K].
- So the Guardian is too often the best and the Hunter mostly the weakest. HP do not protect the Statue, which softens this [G].

### Stats by rank

Averages of the presets of Random Battle; the Strike of the hunting preset, the announced attack of the other [K]:

| Rank | HP | AP | Power | Strike | Announced |
|---|---|---|---|---|---|
| 0 | 2.0 | 2.0 | 1.0 | 1.0 | 1.9 |
| 3 | 3.9 | 2.0 | 2.0 | 2.2 | 1.9 |
| 7 | 5.1 | 3.0 | 2.0 | 3.0 | 2.7 |
| 11 | 4.0 | 3.7 | 2.7 | 3.0 | 3.3 |
| 15 | 4.6 | 3.7 | 2.7 | 3.0 | 3.3 |

**One stage lower:** Qi Gathering against Foundation is nearly hopeless: one Strike fells the Copy and with it the Statue, the other way it takes about five. From Core on the gaps are small.

### Two ways to win

- **In Qi Gathering** the Strike on an exposed Statue has practically no use: at 1 Power the Statue falls with its Copy.
- **From Foundation on** hunting costs about 6 AP (two blows and the follow-up), striking the Statue 4 AP, but delayed and answerable. The Copy is missing for the rest of the round and the whole next one, long enough for several follow-ups. By the numbers this holds; whether a hunter arrives in time only play can show.

### Why the user had no chance

**1 Power is probably not the main cause:** Random Battle draws the rank, and only 3 of 16 ranks have 1 Power [C]. More likely [G]:

- Three unknown monsters and an unknown tamer each time, while the AI knows every card.
- At rank 0 only 41 % of the presets can answer by moving someone, at rank 4 it is 83 % [K].
- Presets skip the random offers. In Random Battle that holds for both sides, in a practice battle for the opponents alone [C].

### Chance

- **Mastery:** 31 % of Common monsters never see theirs offered, with ground and zone fitting [K].
- **Drawing again:** forgetting is free and changes later offers. In 91 of 128 tries a patient player reached all six wanted Minors, with 18 clicks as the median [K]. Chance costs clicks, not decisions.

### What the log still says

- **S080 to S084** no longer hold as numbers. Still useful: less Power shortens battles and favours the way of the Statues.
- **S085, rank 0,** holds best, since little changed there: hunter 38 of 100, 3.46 rounds on average, 48 of 258 battles under 3 rounds and 17 over 5, on the old Normal.

## 4. Learning it

- **First hour:** about 45 terms when battle, growth and home come together (own count). The help of the battle has 71 lines in 11 parts [C].
- **Choices:** 16 a monster, 160 for 10 and 800 for 50, without equipment and extras. At an assumed 15 seconds each that is 40 minutes and a good 3 hours.
- Growth alone is easy to learn; battle, growth and home rules at once are not.

## 5. Against main

| | `main` | now | better |
|---|---|---|---|
| Start | attack, Kin skill, own skill | own skill and one attack | **main** |
| Currency | 290 points, three prices, rising costs | one choice a step | **now** |
| Planning | free within an open branch | drawn offers | **main** |
| Copies | 1 to 3, by nodes | one a Statue | **now**, easier to read |
| Second way to win | none: a fallen Copy costs the Statue nothing | by Power | **now** |
| Mastery | chosen freely, no price | has to be drawn | **main** |
| Moving | the branch is emptied, points back | choices rest | **now**, though both punish |
| Statue | a trait and two of four paths | one trait | main richer, now simpler |

**The present system is the one to keep,** with two things from `main`: the first Kin skill at the start and a sure choice of the mastery.

## 6. The inner world

**Example, a Galehound (Beast, Wind):** 8 squares of forest floor open its Kin pool. A Wind array over them opens the Element pool and favours it from grade 2 on. A landmark favours its own entries, a Training Ground gives 1 or 2 trainings. **Moved out of the zone,** 4 choices rest and its Wind attack is gone. **On the pasture** 15 of 16 rest, and 9 HP and 3 Movement become 7 and 1. Back home everything returns [K].

| Part | What it is worth today |
|---|---|
| Home, ground, zone | a duty: without them hardly anything is learned |
| Landmark | felt: the mastery is offered to 87 % instead of 69 % |
| Feng shui | a good puzzle; its slot and extra offer are worth much |
| Training Ground | very strong: up to 6 trainings instead of 4 |
| Lotus Pool | a niche |
| Catching up | useful, the best service to a collection |
| Breeding | steers only the aptitude, and aptitudes hardly differ |
| Workshops, Spirit Field, Wind Gate | no effect on growth in the build |

- **The Heart** makes the rest nearly needless for the best monster: every pool, both trainings, the extra slot and two builds without building anything. But it holds one monster.
- **Joy or duty?** Rather a duty before levelling [G]. What would be missed is feng shui and the monsters that roam, not the rules of the pools.
- **Room:** 50 homes need 400 squares; by the rules 160 at the start become about 350 on average, buildings not yet taken off [K]. A large collection can never be ready as a whole.
- **More weight without battle bonuses:** the world should decide *what* can be learned, not what goes on working afterwards.

## 7. The long run

All of it guesses. After 5 hours: new species and first roles. After 20: teams and the puzzle of homes. After 50 the drive is missing: a finished monster has nothing left to do. Catching a species again hardly pays, since relearning is free, two builds cover both roles and the aptitudes lie close together.

## 8. Proposals

By use for the effort; every number is a draft, nothing is decided.

| # | Change | Solves | What goes | Decision it would replace |
|---|---|---|---|---|
| 1 | **Mend the Majors:** the own skill takes no passive place; from Immortal on the mastery is always offered | dead choices, bad luck | an exception | “Completion” |
| 2 | **Start with the first Kin skill and 2 Power** | the helpless start, the useless follow-up | an entry of the pool | “A weak start for all”, “One attack at the start” |
| 3 | **What is learned stays;** the home counts only while learning | the punishment for raising, the lack of room | resting, bonds, the warning | “Resting choices” |
| 4 | **Aptitudes felt from Foundation on:** Hunter +1 Movement, Keeper +1 Power, Strategist +1 AP, Guardian +2 HP | equal values up to rank 10 | nothing | values in “Four steps and natural growth” |
| 5 | **The Heart only helps at the start:** every pool, no extras | the Heart beats building | three gifts of the Heart | [inner_world.md §5](../inner_world/inner_world.md#growing-at-home) |

**A bold idea: teachers in place of dice.** A monster learns from where it lives and from its neighbours. The ground gives the Kin, the zone the Element, and a finished monster teaches its own skill to those it lives with. The player chooses freely from what is there.

- **Solves:** the use of the thirtieth monster and of a finished one, drawing again, the role of the inner world.
- **Goes:** random offers, talent, drawn foreign skills, the Lotus Pool, favoured pools.
- **Costs:** one rule, and a new balance of the foreign skills.
- **Related:** passing on genes in Monster Hunter Stories 2, synthesis in Dragon Quest Monsters.

**A series, only if the user orders it:** hunter against Statue at ranks 0, 4, 8 and 15, each with 1 and 2 Power at the start. A short probe would have to tell how long it takes. Best after 1 and 2.

## 9. Against the earlier review

- **Solved:** forced trainings, trades that could not wait, an early role, paths lost by moving, Split at the last Power, the follow-up on a Statue (from Foundation on).
- **Open:** the Heart skips building; the load of a large collection (800 instead of 1,000 choices for 50 monsters); the drive after 50 hours; presets skip the offers.
- **New:** aptitudes nearly alike, resting as a punishment. Not named there: the start without a push and the dead Majors of passive species.
- **Disagreement:** it advised letting learned choices rest. That is milder than losing them but makes caught monsters better than raised ones. It treats chance as a matter of reach; free redrawing seems the greater problem.

## 10. What only play can show

1. Play the same team three times instead of Random Battle. Do you win more often?
2. Rank 0: how often do you see an attack coming and can do nothing?
3. Ranks 4 to 6: do you follow up on the Statue of your own accord once a Copy has fallen?
4. Do you lose more by hits on Statues or by fallen Copies?
5. Can you say at the first Major what it changes at once?
6. Do you build a home for a goal, or only because the card refuses something?
7. Do the mistakes of Easy and Normal look human or silly?

## 11. Errors and contradictions

Lines as of commit `3d28464`.

| Place | What |
|---|---|
| `growth.gd:203` and `:337` against `inner_world.md:107` | Once a wild monster learns **one** Kin entry at home, all its Kin entries learned in the wild rest too when it moves out; in the test its Strike fell from 3 to 1 damage. By the rule they stay. |
| `growth.gd:728` | No passive place until Core for 48 species, yet the card offers passive Majors without a warning. |
| `inner_world.md:77` against `:93` | “Harmony never changes a number of the battle itself”, but it gives a second training. |
| `overworld.md:13` | A raised monster shall have no other advantage; in fact it has a drawback. |
| `inner_world.gd:42` | No ground for the Kin of the Void, hence the dead end of Voidgazer. |
| `training.gd:51` and `:53` | “Bond” and “Stillness” are also a passive and a skill of the tamer (`battle_terms.gd:505`, `tamer.md:49`). |
| `nx_session.gd:87` | Opponents of a practice battle follow written plans without random offers; the player's monster does not. |
