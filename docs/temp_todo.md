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

Handover of 2026-12-10, after the paths of the Statue.

- **Read first:** [vision.md](vision.md), the frame of the game.
- **One battle:** Statues and Copies ([battle.md](battle.md)). **One against one is the main battle** and shall take 2 to 4 rounds.
- **The priority:** the battle and the two progressions, without regard to the overworld. How a monster is caught is not defined.
- **Decided by the user on 2026-12-10, built, not measured, not played:** the own skill of a monster is an announced attack without a push or a pull; the Statue has four upgrade paths (Stone, Host, Call, Plinth), two per Element, each a chain that ends in a mastery ([monsters.md §5](monsters.md#5-the-statue)); every monster has two own masteries and takes one; a Statue may be set on the edge, and the AI avoids it.
- **Chosen by the agent, all of it a draft** (T70, “To confirm”): which paths there are and which Element walks which; Sworn Plinth is the idea of the user, Striding Plinth and Hale Call are new; the skills of an own mastery lost their push or pull too, so that pushes and pulls are even at 9; the second own mastery of every monster.
- **Seen in the review of the progression, not solved:** the own skills differ by shape, damage, cost and rush alone; several Kin passives and Statue traits are small; the start stats (HP 6 to 10, Tempo 1 to 5 by kind) and the blueprint give about as much as the stat branch; no monster has a Statue node of its own; stat branch and special branch are drawn, not chosen.
- **The content** ([monsters.md](monsters.md), [tamer.md](tamer.md)) is test content of the agent: 37 to 40 nodes a monster and the special branch, against 15 to 17 rises. The user wants at least twice as many nodes as rises, rather more.
- **Measured last** ([S064](simulation_log.md)), with the AI only, before everything above: one against one takes 3.1 rounds at Qi Gathering 1 (104 of 200 under 3, 19 over 5) and 2.6 at Core 1 (140 under 3, 5 over 5); three against three takes 4.7 and 4.8 rounds (24 and 27 under 3, 55 and 60 over 5).
- **The build:** the setup, a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)).
- **Next, in this order:**
  1. **User:** hands the review of the whole progression to an agent (skills, start stats, stat worth, how far Kins and Elements differ), which may measure; or decides the question below and plays (“Waiting for the User”).
  2. **Agent:** nothing without the user; a measuring series only when asked.
- **Not checked by anyone:** the new Statue paths and masteries by hand; “Random Battle” by hand; the battle on a phone (the installed build is older); Quick Hand by hand. Agent checks were rule tests and a headless start of the three screens.
- **Tests:** 26 cases, 0 failures (full run of `res://tests`).
- **Concept art:** [concept_art/](concept_art/README.md) holds prompts for 64 monsters and for the board; the Block of Wind has no picture (T63).

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Is the worth of each stat (HP, AP, Tempo) measured first, before start stats and blueprint are cut? | Yes: one series, the same monster with one stat node more against itself, one against one; then the start stats (HP 6 to 10, Tempo 1 to 5 by kind) are set so that the stat branch keeps its weight | T70 |
| 2 | Is a Copy that is held back and called on demand built? | No: a Copy on the board sooner is nearly always better, so the choice would seldom be used; it needs a button and a rule for when to call | T70 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; setting the Statues by hand, on the edge too; the row that a push moves; whether Copies come back too fast; the HP of Copies and the halved announced damage; the tamer skills on Copies, the Bolt on a Statue, Quick Hand; the Statue in the Element branch: a trait and two paths per Element (Bodyguard, Splinter, Chosen Call by a tap on the own Statue), whether an Element is weaker by its paths, and a Plinth that is pushed; a start with an announced attack and no push at all; Copies that come together; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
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
