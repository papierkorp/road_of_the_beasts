# Review of the branch `statue-power` against `main`

Independent review, 30 December 2026, of the branch `statue-power`: its commits since the branch point `52f068a` plus the uncommitted working tree. A snapshot, no rules. The earlier reviews of the same day: [2026-12-30-progression.md](2026-12-30-progression.md), [2026-12-30-progression-after-rebuild.md](2026-12-30-progression-after-rebuild.md).

**Marks:** [C] checked in a file or with git (file and section or line named) · [R] calculated by me · [V] my guess. Every number or rule proposed here is a **draft**.

**Evidence.** Rule files, task T123, the log entries S080 to S087, the decision lines of 26 to 30 December, and the code under `godot/progression/` and `godot/battle/rules/` on both sides, read with `git diff`, `git show` and the files. **Not done:** no Godot, no test, no simulation, no window. Nobody has played the new state beyond the user's first battles before the last changes ([temp_todo.md](../temp_todo.md), Current State) [C]. Every run in [simulation_log.md](../simulation_log.md) is a bot run with an AI that makes mistakes on purpose on Normal and Easy: indications, no validation of gameplay.

**A note on `git diff main`:** `main` moved on by two commits after the branch point (`6465e72`, `a00e7ac`: the great city, six models, `test_key_bindings.gd`). They touch no rule of the battle or the progression [C `git diff --stat 52f068a main`], but `git diff main` shows them as deletions. Bringing the branch into `main` needs a merge, not a copy of the tree [C].

## Summary

1. **The branch is better in its frame and worse in its detail.** One choice a step, one Copy a Statue, slots and storage, the tamer by rises and a second way to win are easier to read than 290 SP, three prices, rising stat prices and Loner/Pair/Flock [C, monsters.md §6 on both sides].
2. **But almost every simplification was followed by patches.** 56 decision lines in two days, 20 of them already replaced; 37 lines in the file were replaced on those two days [C decisions.md, counted with grep].
3. **Two roots produced most patches:** drawn offers ("Completion", decisions.md:302) and Copies that cost Power ("The Power of a Statue", :281). Each needed four to six follow-up rules [C].
4. **The second way to win is still behind in every bot run:** hunter 39 to 44 of 100 decided (S087, Normal with mistakes; mean rounds 3.70 to 4.53; under 3 rounds 47 to 336, over 5 rounds 101 to 1 300 per row) [C S087]. Indications only.
5. **Leftovers:** 129 second masteries that nothing offers, the Plinth path, Either-or, the five-step save mapping, the resting machinery that a decision already replaced, three wrong texts [C, table below].
6. **Movement went round in a circle:** `main` already had a store; it became "new every turn" for a day and is a store again, with 3 at the start instead of 0 [C decisions.md:199, :283, :319].
7. **My main proposal:** free choice from the open pools instead of draws, with the count of Minors and Majors as the only scarcity (draft). It would remove the fixed places, waits, stable seeds and redrawing.
8. **Keep the branch as the base.** Bring back from `main`: free planning and one sentence for the Statue. Delete the leftovers of the old Statue paths.

## Leftovers

| File, line | What | Why it is old or contradicts |
|---|---|---|
| `godot/progression/data/monsters/*.tres`, line 17 (all 129) | a second own mastery in every species | `nx_content.gd:219` offers only `masteries[0]`; the second came from `main` (monsters.md §4 and §8 on `main`: two masteries) [C] |
| `godot/progression/definitions/nx_content.gd:443` | `problems()` demands exactly two masteries | keeps the unused data alive [C] |
| `godot/tests/battle/test_own_statues.gd:249`, `test_own_body.gd:296` | tests run both masteries | they test content the game never offers [C] |
| `godot/progression/data/monsters/boulderclam.tres:17` | Wandering Pearl: `statue_moves`, `statue_strides` | the Plinth path of `main` (monsters.md §5 on `main`); `statue_strides` has no code at all; only in the unused second mastery [C] |
| `godot/battle/rules/nx_unit.gd:137`, `nx_battle.gd:1467` and `:2654`, `nx_battle_screen.gd:1170` | the Plinth: an own side moves its Statue | reachable only through the line above; battle.md §2 says only Passage moves a Statue [C] |
| `godot/tests/battle/test_battle.gd:234`, `:574` | tests of the Plinth and of Nudge with a Plinth Statue | they test a rule no species has in play [C] |
| `nx_content.gd:55`, `:553`; `nx_category.gd:117` | `copy_rounds` and `statue_moves` as node effects | `copy_rounds` stands only in second masteries (9 species) [C grep]; the field `NxUnit.copy_rounds` itself is still used for the timing of replacement |
| `godot/progression/growth/growth.gd:292`, `:466` | the `either` test of a node | "Either-or" was replaced (decisions.md:288); no data node has `either` [C grep] |
| `growth.gd:72` to `:78`, `overworld/inner_world/inner_world.gd:2422`, `tests/progression/test_growth.gd:173` | save mapping from four and five steps | the five-step trial lived for a day (decisions.md, “Five steps a stage”); needed only for saves of that day [C] [V: only the user's own save] |
| `growth.gd:150` to `:168`, `:400`, `:590` to `:620`; `growth_card.gd:398` to `:403`, `:534`; `nx_overview.gd:335`; `test_growth.gd:143`, `:347` to `:397` | resting branches, bonds, `broken`, warnings and their tests | “Resting choices” is replaced by “What is learned stays” (decisions.md:464, :466); decided, not built [C T123] |
| `docs/battle/monsters.md:15`; `docs/inner_world/inner_world.md:106`, `:122`, `:125` | “changed for nothing”, resting, release of the Heart | the same: describe the replaced rule [C] |
| `growth.gd:13` | `SLOTS_MOST := 8` | used nowhere [C grep] |
| `godot/battle/rules/nx_unit.gd:136` | `power := 3` as default | the start is 2 Power (battle.md §2; decisions.md:319); left from “One Copy for each Statue” (:290, 3 Power for all) [C] |
| `nx_content.gd:345` to `:349` | Random Battle leaves out Emberspit, Bellwarden, Drownlily “while three immediate attacks are tried” | that trial (decisions.md, “Immediate attacks in Random Battle”, 29 Dec) came before every species got a Strike [C] |
| `godot/progression/growth/training.gd:15` to `:19` | aptitude weights for Cragboar and Dustvulture written in code | species data belong in `godot/progression/data/` (CLAUDE.md, Daten) [C] |
| `godot/progression/screens/overview/nx_overview.gd:291` | “Its announced attack ◆ alone hits a Statue” | an exposed Statue loses Power to a Strike (battle.md §2) [C] |
| `godot/progression/definitions/nx_monster.gd:20` | default `attacks = [strike, announced]` | “One attack at the start” (decisions.md:310); `problems()` does not flag a species with both [C] |
| `nx_content.gd:14`, `training.gd:10` | the Power training is called “Firm Stone” | on `main` Firm Stone was the Statue node “stands 2 announced attacks”; an old name with a new meaning [C] |
| `docs/inner_world/inner_world.md:77` | “Harmony never changes a number of the battle itself” | the same line and §5 give a slot and trainings by harmony [C] |
| `docs/battle/monsters.md:130` | two builds when the home fits “in all four things” | wording of `main`, where each branch had an opening and a cheaper thing; now named differently in inner_world.md §5 [C] |
| `docs/temp_todo.md`, Current State; T123, “Built/Measured” | “Measured: nothing of the rebuild; S085 and earlier” | S086 and S087 measured the rebuild [C simulation_log.md] |
| `docs/vision.md` §6 | “two ways to win (hunting Statues, hunting Copies)” | the frame file was changed by a trial; on `main` it named Loner, Pair, Flock [C `git diff main`]. Whether the user wanted the frame changed is not recorded [V] |

## Main against branch

### Monster growth

| Topic | `main` [C monsters.md] | Branch [C monsters.md, growth.gd] | Verdict | Why |
|---|---|---|---|---|
| Currency | 290 SP, three prices, rising stat prices, discounts at home | one choice a step: 8 Minors, 4 trainings, 4 Majors | **better** | nothing to add up; every step is felt [C] |
| Ranks | 4 stages × 4 steps | the same | same | [C] |
| What is chosen | free, within an open branch | drawn: 2, 3 or 4 options by talent, +1 by very good feng shui, favoured pools, stable seed | **worse** | a plan depends on luck; redrawing by forgetting costs clicks, not decisions (earlier review, median 18 clicks) [C growth.gd `offers`] |
| Fixed places | none needed | first Minor: every Kin skill; third Minor: attacks and their upgrades; Majors from Immortal: the mastery | worse as rules, better than the draw alone | three exceptions, each a patch on the draw (decisions.md:321) [C] |
| “Only what can work” and waiting | prices made the limit | a rule of its own; a choice waits where nothing works | worse | one more rule a player meets as a refusal [C growth.gd `why_not`] |
| Pools | five branches with tiers and masteries | four small pools; upgrades of a pool go on a chosen skill, three per skill | **better** | fewer nodes, real choice of where an upgrade goes [C] |
| Stats | start 1 HP / 2 AP / 0 Movement; trained at rising prices by a stat branch | 2 / 2 / 3 / 2 Power; natural growth; a step, or two for one; caps 10 / 10 / 5 / 5 | **better**, with a cost | the trade is a real decision; the bounds (“down to the start, not above the Immortal most”, cut afterwards) are hard to read [C training.gd `settle`] |
| Aptitude | four stat branches by price | four aptitudes, one step at Foundation | better | felt early, one sentence [C] |
| Talent | more nodes and SP | wider draws, 1 to 3 foreign skills | same | its draw role goes if draws go (proposal 2) |
| Passive places | none | 1, 2 from Core, +1 flexible; own skill and Statue trait take none | worse as rules | two exceptions were needed to stop dead Majors (decisions.md:321, :323) [C] |
| Mastery | one, chosen from all branches, free | the first own mastery, always offered from Immortal | same | the second is in the data and not offered (Leftovers) [C] |
| Storage and equipment | carried 2 to 3 skills, own skill and attack free | storage, 3 to 5 active slots, last attack cannot be put away | **better** | the setup becomes a decision of its own [C] |
| One species, two ways | none | Strike or announced attack as the main way; 15 presets | **better** | the core of the user's wish (decisions.md:291) [C] |
| Code | `growth.gd` 506 lines | 845 lines; `nx_ai.gd` 365 → 880 | worse | size is a sign that the rules grew [C `wc -l`] [V as a sign] |

### Tamer

| Topic | `main` [C tamer.md] | Branch [C tamer.md] | Verdict | Why |
|---|---|---|---|---|
| Growth | 180 SP, upgrades 20 SP, learning free, a cap of learned skills | 16 rises, a skill is a rise, Pavilion +1 or +2 | **better** | one count, no prices |
| Numbers | Rockfall 2/4, Break 2/4, Bolt 3 to 5 | Rockfall 1, Break 1, Bolt 2 to 3 | better | in proportion with 2 HP at the start [R] |
| Plinth with Nudge | own Plinth Statue moves in the row | gone from the text | better | the code stays (Leftovers) [C] |

### Inner world, as far as it feeds the battle

| Topic | `main` [C inner_world.md] | Branch [C inner_world.md §5] | Verdict | Why |
|---|---|---|---|---|
| What a home does | opens a branch; a second thing takes 25 % off | opens a pool; favoured pools steer the draw | same | the discount is gone, a favour came; both are second-order effects [V] |
| Training Ground | opens the stat branch | +1 training from Foundation, +1 from Core with good feng shui; favours Kin on its ground | better | a clear gain [C] |
| Feng shui | cheaper nodes | very good feng shui: a flexible slot and one option more | same | a slot is felt; the sentence “never a number of the battle” now contradicts it [C :77] |
| Leaving a home | the branch is emptied, SP back | choices rest; decided: what is learned stays, not built | branch decision better | `main` and the built branch both punish raising; the decision ends it [C decisions.md:466] |
| Heart | every branch open, 25 % cheaper | every pool, both trainings, the slot, two builds | worse | the Heart beats building for one monster (earlier review); the user put it off (“The Heart stays as it is”) [C] |
| Pagoda, catching up | eggs from breeding, later | trial hatching that favours an aptitude; catching up to High of the stage before | new | catching up serves a collection; hatching only moves the aptitude [V] |

### The battle rules the progression feeds

| Topic | `main` [C battle.md] | Branch [C battle.md, nx_battle.gd] | Verdict | Why |
|---|---|---|---|---|
| Statue | stands 1 announced attack (more by nodes); nothing else hurts it | 2 to 5 Power; an announced attack takes its card's Power, a fallen own Copy 1, an exposed Strike exactly 1 | better as play, **worse** in rules | the Copy now matters for the Statue, so “a missing Copy cannot answer” is felt [V]; but about nine sentences instead of three [R count below] |
| Copies | 1 to 3 by nodes, back after 1 or 2 rounds | 1; a second only by Split and a few masteries | **better** | readable board (decisions.md:290, from play: “the board was full”) [C] |
| Statue falls | its Copies stay, no more come | its Copies vanish; Last Stand keeps them | worse as rules | one exception (decisions.md:298) with no play behind it [C] |
| Damage at once | no Kin or Element; a few own skills | every Kin has a Strike, 1 damage, up to 3 by upgrades | needed for the second way, but it reverses a reasoned decision | “Damage at once belongs to own skills” (decisions.md:236) was taken because felling beat pushing; the branch replaced it (:306) without a play test of that concern [C] |
| Exposed Statue | — | no living Copy at the start of the Strike; a swallowed Copy counts; a Copy felled by the same Strike still protects; exactly 1, also against upgrades and Bodyguard; no Bond | **worse** in rules | five sub-rules for one idea (battle.md §2, T123) [C] |
| Split | makes two Copies of 1 HP | the same, but only with spare Power; the new Copies cost no Power when they fall, the one that split does | worse | two more conditions [C nx_battle.gd:857, :2835] |
| Movement | a store, 0 at the start, nothing refills it | a store, 3 at the start, refilled only by skills and passives, at most 10 | same rule, better start | one day of “new every turn” in between (decisions.md:283) [C] |
| Win | the last Statue | the last, or the second in three against three, on by default, a switch in setup | worse as a rule | an exception by team size, taken to shorten battles (decisions.md:295, S080: 3 Power 5.21 mean rounds, 0 under 3, 11 of 28 over 5) [C] |
| Board | 6 Blocks, 4 Flows | 3 Blocks, 3 Flows; announced attacks clear Flows | better | from play (decisions.md:290, “Flows and steps”) [C] |

**Rules to remember for the Statue** [R, counted from battle.md §2 and §4]: `main` 4 (stands N announced attacks · nothing else hurts it · its Copies come back after N rounds · its Copies stay when it falls). Branch 11 (Power · announced attacks take their card's Power · a fallen Copy takes 1 · Split Copies cost none, the one that splits does · exposed · swallowed counts · snapshot at the start of the Strike · exactly 1 against upgrades and Bodyguard · Split needs spare Power · Copies vanish, Last Stand keeps them · two of three).

**What the numbers say at the start** [R, from monsters.md §6 and battle.md §5]: a Copy has 2 HP, a Strike deals 1, an announced attack 2. Hunting Copies with the Strike alone takes 2 Strikes for the Copy (Power 2 → 1), then 1 exposed Strike: 3 Strikes, 6 AP, at least 3 turns of one Copy, since a skill acts once a turn. One announced attack fells the Copy at once, and if its Statue stands in the same squares the Statue loses 2 Power and falls. So at rank 0 the announced attack does both jobs better; the Strike's only edge is that it cannot be answered. This fits hunter 44 of 100 at rank 0 in S087 (4 152 battles, 4.53 mean rounds, 336 under 3 and 1 300 over 5 rounds; Normal with mistakes; indications only) [C].

### Against the design goal and “beware of growth”

| New mechanic | Reason from play or measurement? | Rules to remember | Verdict |
|---|---|---|---|
| Statue Power, a fallen Copy costs 1 | none: “the user likes the idea” (decisions.md:281) | 3 | a design wish of the user; fair as a trial |
| Strike for every Kin | measurement: S081, S083 (bots) | 2 | has a reason |
| Exposed Statue and its sub-rules | none (decisions.md:317, “let a hunter pursue”) | 5 | **no reason yet** |
| Split needs spare Power | none | 1 | follows from the above |
| Copies vanish, Last Stand | none (“a choice for a slot”, :298) | 2 | **no reason** for the exception |
| Two of three | measurement S080 | 1 + a switch | has a reason, but is an exception |
| One Copy a Statue, smaller board | play (“the board was full”) | −3 | has a reason; removes rules |
| Movement store with 3 | user, no play (:319) | 0 new | the rule of `main` |
| Caps 10 / 10 / 5 / 5 | none (“no maximum had been set”) | 1 | cheap, needed for training |
| Trainings: step or trade | user's wish (:318) | 3 | depth from a decision; keep |
| Drawn offers and talent width | none (:302 “keep builds distinct”) | 4 | **no reason** that the count limit does not give already |
| Fixed places (3), only workable, waiting | counts by script (:321) | 5 | patches on the draw |
| Statue trait and own skill take no place | counts by script (:321, :323) | 2 | patches on passive places |
| No natural Power at Foundation | S086 on Normal (:322) | 0 | rests on a run that the rule “Hard is the standard” (:304) does not allow to carry a decision |
| AI levels with mistakes | play: “no chance even on Normal” | 0 for the player | has a reason |

## Wrong turns

1. **Draws instead of free choice** (decisions.md:291 “Points and slots”, then :302 “Completion”). The reason given was that a full-grown monster learned nearly everything (:291). The count of Minors and Majors already solves that; the draw added luck on top. What followed: dead Majors, a mastery that 31 % never saw, helpless starts, then fixed places (:321), the own skill without a passive place, the Statue trait without a place (:323), “only what can work”, waiting, and redrawing by forgetting [C]. Six patches on one decision.
2. **Copies that cost Power, followed by levelling the two ways** (decisions.md:281). To make hunting Copies a full way, the branch added the Strike for all (:306), exposure (:317), Split with spare Power (:317), Copies that vanish and Last Stand (:298), two of three (:295), and changed the start Power three times (:307, :319, :322). The hunter still trails in every run (S085: 38 to 56; S086: 32 to 44; S087: 39 to 44 of 100) [C]. The idea is good; adding a rule at each shortfall is the trap the CLAUDE.md warns of (“Vorsicht vor dem Zuwachs”).
3. **Damage at once came back without testing the old concern** (decisions.md:236 against :306). That decision had a reason from the numbers of that time (1 HP). The branch has other numbers (2 HP, Strike 1), so the concern may no longer hold [R], but nobody has looked whether pushing is still worth it [V].
4. **Movement in a circle** (decisions.md:199 → :283 → :319). One day lost, little harm: the result is the rule of `main` with a fuller start [C].
5. **Balance decisions on a weakened AI.** “Easy and Normal make mistakes” and “Hard is the standard for measuring” (:304) came the same day; then S085, S086 and S087 all ran on Normal, and :322 was decided from S086 [C]. The temp_todo and T123 still say nothing of the rebuild was measured [C]. The decisions may be right, but they rest on runs the project's own rule does not count.
6. **Many trials at once.** Power, Copies, Strike, growth, training, pools, home and AI changed in two days. No single change can be told apart in a run or in play [V].

## Keep or bring back from `main`

| From `main` | Keep or bring back | Why |
|---|---|---|
| Free choice within what is open | **bring back** (proposal 2) | solves the chain of wrong turn 1 with one rule |
| “An attack asks, a Kin answers”: the first Kin skill at the start | bring back as one sentence, or let free choice do it | the fixed first Minor is the same with an exception around it [C growth.gd `fixed_place`] |
| The Statue in one sentence: only what reaches it takes from it | bring back in spirit (proposal 3) | the branch's eleven rules for the Statue |
| Copies stay when their Statue falls | no | with Power a falling Statue should end its monster; vanishing is clearer [V]; drop Last Stand instead |
| Statue paths (Plinth, Host, Call, Stone) | no; delete their leftovers | they belong to a removed system |
| SP and prices | no | the one choice a step is better |
| Two own masteries | bring back as a choice at Immortal, or delete (question 2) | the data is there |
| Movement as a store | kept already | — |

## Proposed changes

Ranked, the most important first. All drafts.

| # | Change | Solves | Goes away | Costs | Replaces |
|---|---|---|---|---|---|
| 1 | **Build “What is learned stays” and delete the resting machinery** (code, texts, tests, rule files) | raising punished; the largest code leftover | rest branches, bonds, `broken`, warnings, the resting tests in `test_growth.gd`, 4 rule paragraphs | agent work; the three points of question 1 in temp_todo first | decisions.md:464 (already decided by :466) |
| 2 | **Free choice from the open pools, no draws.** A Minor or Major is any entry the monster can take now; the count stays 8 and 4; talent says only how many foreign skills it chooses from | dead or lucky choices, the helpless start, redrawing, the mastery by luck | draws and their seed, width by talent, +1 option by feng shui, favoured pools, the three fixed places, waiting | the inner world loses favoured pools (its role is then: which pools open, trainings, the slot); a monster is less “drawn” | :302 (offer part), :321, :463 (favour part); talent of :293 keeps one meaning |
| 3 | **One sentence for the exposed Statue:** “A Strike that reaches a Statue with no living Copy of its own takes 1 Power.” Drop the snapshot within one Strike and the Bond exception; keep “a swallowed Copy counts” | five sub-rules | the snapshot (for example `nx_battle.gd:2581`), the Bond rule | a Rampage that fells the Copy may then hit the Statue in the same Strike | part of :317 |
| 4 | **Drop Last Stand;** Copies always vanish with their Statue | an exception without a reason | one mastery | a mastery to replace for the species that have it | :298 |
| 5 | **One win rule for all sizes:** “a side loses when more of its Statues have fallen than stand” (1 : 1 at one, 3 : 3 at two) | the exception by team size and its switch | the setup switch | changes battles with uneven teams: a player with three Statues against one wild monster loses at two | :295 |
| 6 | **Delete the leftovers** of the table above: second masteries (if question 2 says so), Plinth, `statue_strides`, `either`, `SLOTS_MOST`, the five-step mapping once the user's save is read, the three wrong texts, `power := 3`, the Random Battle exclusion, the weights in code | readers and tests that follow rules that are gone | about 30 code places, 4 tests | agent work | — |
| 7 | **Measure only on order,** on Hard as decided: hunter against Statue at ranks 0, 7, 15 once proposals 2 to 5 are settled, before more numbers change | decisions on a weakened AI | — | CPU time | marks :322 as resting on Normal until then |
| 8 | **One change at a time after this,** each with a question from play | trials that cannot be told apart | — | slower | — |

## Questions for the user

1. **Offers:** keep drawn offers, or choose freely from the open pools with the count of 8 Minors and 4 Majors as the only limit (proposal 2)? Draft: freely.
2. **The second own mastery** of each species: offer both at the Immortal Major as a choice of two, or delete them from the data? Draft: a choice of two (it was the user's choice on `main`, and the data is there).
3. **Win rule:** keep “the second Statue in three against three” with its switch, or one rule for all, “a side loses when more of its Statues have fallen than stand” (also against a wild monster)? Draft: the one rule, with the wild battle kept at “the last Statue” only if play asks for it.
4. **Exposed Statue and Last Stand:** shorten exposure to one sentence and drop Last Stand (proposals 3 and 4)? Draft: yes to both.
5. **The frame:** vision.md §6 now names the two ways to win in place of Loner, Pair, Flock. Is that the user's own frame? Draft: yes, since the user asked for two ways.

The three points of question 1 in [temp_todo.md](../temp_todo.md) (what is learned stays) stand before proposal 1 and are not repeated here.
