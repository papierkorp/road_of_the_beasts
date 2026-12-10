# Task Overview

The entry point of every session. Rules live in the rule files ([battle.md](battle.md), [monsters.md](monsters.md), [tamer.md](tamer.md), [overworld.md](overworld.md)) under the frame of [vision.md](vision.md), decisions in [decisions.md](decisions.md). **Open questions, alternatives and handovers live here and in the task files only.**

## How the Task Folder Works

The folder under `docs/todo/` is the status of a task and says who can act next. Epics: `battle`, `skills`, `monsters`, `overworld`, `project`.

- `to-clarify/<epic>/`: the user can decide at least one point today.
- `waiting/<epic>/`: nothing can be decided or worked on; all of it waits for a test by the user, a measurement or something outside.
- `open/<epic>/`: the agent can work without asking; a task that waits for another task stays here and names it under “Prerequisites”.
- `in-progress/<epic>/`: only for work that outlasts a session.
- `done/<epic>/`: closed, with a `Closed:` line: fulfilled, dropped or replaced. A closed task is not taken back; a new cause gets a new task.
- **One task, one file:** `T<number>-<slug>.md`; numbers are never reused (the next free one is T71). A status change moves the file with `git mv`, then the script writes the table ([CLAUDE.md](../CLAUDE.md)).
- **A task file holds** what is decided (as links), what is built, what it waits for, the open points and “Done when”. A decision goes to [decisions.md](decisions.md), a rule to its rule file; neither stays in the task.

## Current State

Handover of 2026-12-10, after the rework of the progression of the monsters by the agent.

- **Read first:** [vision.md](vision.md), the frame of the game.
- **One battle:** Statues and Copies ([battle.md](battle.md)). **One against one is the main battle** and shall take 2 to 4 rounds.
- **The priority:** the battle and the two progressions, without regard to the overworld. How a monster is caught is not defined.
- **The rework, all of it a draft** (T70, “To confirm”; [monsters.md](monsters.md)): numbers as they act (a Copy has the HP of its monster, an announced attack deals its damage); start stats with HP and Tempo adding up to 6; a blueprint of one point per stage; a mastery choice at the end of every branch, the stat and the special branch too; a third skill for every Kin and Element; own skills that do one thing besides; new own masteries, four of them for the Statue; stronger Kin passives; Statue traits on one trigger; Statue nodes that cost 2 or 3 rises; Loose Plinth and Lasting Copies gone.
- **Breadth:** about 50 nodes are open to a monster, against 15 to 17 rises.
- **Measured** ([S065 to S069](simulation_log.md)), with the AI only: one against one takes 2.6 to 2.9 rounds at every stage, and 55 to 69 of 100 battles end in round 2 (2.62 rounds, 622 of 900 under 3, 30 over 5 at Qi Gathering 1; 2.85, 494 and 37 at Immortal 1); with tamers 73 to 77 of 100. The rework did not change that.
- **What the measuring found and the rework could not solve:** the side that moves first wins about 70 of 100 even battles, so the first point of Tempo is worth 25 of 100 and a point of HP 3 to 5; slow species stay behind (27 to 67 of 100 wins at Qi Gathering 1, 37 to 60 at Immortal 1); the Bulwark branch and the Sturdy blueprint are the weak ones; a monster without any Statue node loses 63 to 72 of 100; the Plinth is worth nothing; a stage up wins 58 to 69 of 100.
- **The build:** the setup, a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)). `tools/sim.gd` has options to give one side a stat, a trait or a node ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **Next, in this order:**
  1. **User:** plays one against one at several stages (“Waiting for the User”) and decides the questions below, first the order of the round.
  2. **Agent:** nothing without the user; a measuring series only when asked.
- **Not checked by anyone:** the reworked content by hand (new skills, masteries, traits, the price of a node in the setup); the battle on a phone (the installed build is older); Quick Hand by hand. Agent checks were rule tests and a headless start of the three screens.
- **Tests:** 27 cases, 0 failures (full run of `res://tests`).
- **Concept art:** [concept_art/](concept_art/README.md) holds prompts for 64 monsters and for the board; the Block of Wind has no picture (T63).

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Does the order of the round stay that of the starting Tempo? | No: let the sides take turns Copy by Copy and let Tempo only break ties or pay steps; with the AI the first mover wins about 70 of 100 even battles and no start stat can weigh that up | T70 |
| 2 | Does the Bolt keep hitting a Statue? | No: let it act on Copies as every other tamer skill; with tamers at Immortal 77 of 100 battles end in round 2 | T70 |
| 3 | Does the path of the Plinth stay? | Play it once, then drop it if it is not used: measured it is worth nothing, and three Elements have it as one of their two paths | T70 |
| 4 | Is a Copy that is held back and called on demand built? | No: a Copy on the board sooner is nearly always better, so the choice would seldom be used; it needs a button and a rule for when to call | T70 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Currents or give AP; the traits that answer an announcement (Kindle, Splinter, Retaliation, Last Call, Wrath); the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, the Bolt on a Statue, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| A look through the screens, PC and phone | The Emberfang painted or as a model (switch “Painted figures”): which of the two the monsters take; the bodies at board size, the colours of the board (“Show Board”), the overview | T63 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T70 | [The Statue Battle](todo/to-clarify/battle/T70-the-statue-battle.md) | to-clarify | battle |
| T67 | [The Frame of a Collection That Lasts](todo/waiting/overworld/T67-the-frame-of-a-collection-that-lasts.md) | waiting | overworld |
| T63 | [The Look: Ink on Paper](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |

Closed: T66, T68, T69 ([todo/done/](todo/done/)).
<!-- tasks:end -->
