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

Handover of 2026-12-09, after the review of the progression.

- **Read first:** [vision.md](vision.md), the frame of the game.
- **One battle:** Statues and Copies ([battle.md](battle.md)); the old battle went with the cut (git holds it up to commit 1e10c9d). **One against one is the main battle** and shall take 2 to 4 rounds.
- **The priority:** the battle and the two progressions, without regard to the overworld. How a monster is caught is not defined.
- **Decided by the user (2026-12-09), built, not measured, not played:** the own skill of every monster is an announced attack and its only skill at the start (the eleven kept name and shape; their numbers are drafts); the edge falls from round 6 on, every third round.
- **Mended by the agent after its review,** on the user's order, all of it a draft (T70, “To confirm”): Vanguard and Firm Stone open at Foundation, Third Copy and Quick Call at Core; every Copy a Statue misses comes together; the traits that acted on the fall of a Statue act on a hit and went to the Elements with Firm Stone; upgrades that could never act went; Now! acts on Copies only, Again! gives no turn after an announcement, a second use of a tamer skill opens at Core.
- **The content** ([monsters.md](monsters.md), [tamer.md](tamer.md)) is test content of the agent: 32 to 35 nodes a monster and the special branch, against 15 to 17 rises.
- **Measured last** ([S064](simulation_log.md)), with the AI only, after the mending and before the two decisions above: one against one takes 3.1 rounds at Qi Gathering 1 (104 of 200 under 3, 19 over 5) and 2.6 at Core 1 (140 under 3, 5 over 5: shorter than in S063); three against three takes 4.7 and 4.8 rounds (24 and 27 under 3, 55 and 60 over 5). Every battle ends; the sides are even.
- **The build:** the setup, a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)).
- **The pictures** are Git LFS files; `godot/assets/.gitattributes` was missing in the repository and is there now. Without it a clone holds pointers and a battle stops at the ground picture.
- **Next, in this order:**
  1. **User:** plays the battle (“Waiting for the User” below) and decides the question below; may ask for the four rows of S064 again, since a start without a push is not measured.
  2. **Agent:** nothing without the user; a measuring series only when asked.
- **Not checked by anyone:** “Random Battle” by hand after the pictures came back; the battle on a phone (the installed build is older); Quick Hand by hand. Agent checks were rule tests.
- **Tests:** 25 cases, 0 failures (full run of `res://tests`).
- **Concept art:** [concept_art/](concept_art/README.md) holds prompts for 64 monsters and for the board; the Block of Wind has no picture (T63).

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Is a Copy that is held back and called on demand built? | No: a Copy on the board sooner is nearly always better, so the choice would seldom be used; it needs a button and a rule for when to call | T70 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; setting the Statues by hand; the row that a push moves; whether Copies come back too fast; the HP of Copies and the halved announced damage; the tamer skills on Copies, the Bolt on a Statue, Quick Hand; the Statue in the Element branch: two numbers and a trait per Element (Bodyguard, Splinter, Chosen Call by a tap on the own Statue), and whether an Element with Vanguard or one with Firm Stone is weaker; a start with an announced attack and no push; Copies that come together; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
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
