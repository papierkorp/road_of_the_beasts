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

Handover of 2026-12-09, after the cut.

- **Read first:** [vision.md](vision.md), the frame of the game: a monster collector with a save that lasts, an overworld to walk as in Pokémon, the Sovereign beast as the goal.
- **One battle:** Statues and Copies ([battle.md](battle.md)). Every monster is the mould of a Statue; the Statue calls Copies that fight; a side has lost when its last Statue has fallen. Skills alone hurt: a Copy loses HP to every skill, a Statue takes a hit from an announced attack only. A push moves the whole row, a Statue is never moved, a skill hits the own side too, nothing heals.
- **The cut (2026-12-09):** the battle of announce and push as it stood is out of build, tests, data and rule files: auras, the Tree of Life, Wardens, Harm Ground, Springs, damage for a collision, Sprites, the Seal with wild monsters, Placement and the Reserve. Git holds them up to commit 1e10c9d.
- **The tamer** came along ([tamer.md](tamer.md)): nine skills and five passives, chosen by the agent, not played and not measured.
- **The content** ([monsters.md](monsters.md)) is test content: every Kin has a passive and three masteries again, drafts of the agent.
- **The priority:** the battle and the two progressions. Decisions about them are made without regard to the overworld. How a monster is caught is not defined since the Seal went.
- **The build:** the setup (three monsters a side, branches, tamer, what a monster gives its Statue), a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)).
- **Measured after the cut** ([S062](simulation_log.md)), with the AI only: every battle ends; three against three takes 4.1 to 5.3 rounds with equal stages and is even with tamers; a stage above wins clearly (Immortal against Qi Gathering 397 of 400); three against one is lost by the one unless it stands two stages higher (then it wins a third); one against one mostly ends before round 3.
- **Measured last** ([S063](simulation_log.md)), with the AI only: Core 1 against Core 1 takes 3.0 rounds one against one (117 of 200 under 3) and 5.1 three against three (74 of 200 over 5); Core 1 beats Qi Gathering 1 in 168 of 200 one against one and 194 of 200 three against three.
- **Played by the user (2026-12-09):** an announced attack on an own Statue can be answered; the traits of a Statue are read on the board by the pointer. A battle shall take 2 to 4 rounds; **one against one is the main battle,** three against three the exception.
- **Next, in this order:**
  1. **User:** plays the battle (“Waiting for the User” below) and decides the question below.
  2. **Agent:** nothing without the user; a measuring series only when asked.
- **Not checked by anyone:** the battle on a phone (the installed build is older), Quick Hand by hand. Agent checks were rule tests, battles played through the screen by a script and screenshots.
- **The shapes (2026-12-09):** twelve in four families of three, each a ladder, and a fifth family of four special shapes without a ladder, all with short names ([monsters.md §4](monsters.md#4-the-rule-of-the-branches)); the names and the last step of Around are drafts.
- **The Statue belongs to the Element (2026-12-09):** the Statue branch is dissolved. An Element branch holds the Statue trait, two of the four numbers (Vanguard or Firm Stone, Third Copy or Quick Call) and the three masteries; the Kin keeps passive, skills, slot and mastery ([monsters.md §5](monsters.md#5-the-statue)). About 35 nodes and the special branch. Which Element has what was chosen by the agent with a free hand, with the mended skills and nodes (T70, “To confirm”); not measured, not played.
- **Tests:** 24 cases, 0 failures (full run of `res://tests`).
- **Concept art:** [concept_art/](concept_art/README.md) holds prompts for 64 monsters and for the board (Plain, Current, the Block in 8 looks); the Block of Wind has no picture (T63).

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Is a Copy that is held back and called on demand built? | No: a Copy on the board sooner is nearly always better, so the choice would seldom be used; it needs a button and a rule for when to call. Heir stands in its place for now | T70 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; setting the Statues by hand; the row that a push moves; whether Copies come back too fast; the HP of Copies and the halved announced damage; the tamer skills on Copies, the Bolt on a Statue, Quick Hand; the Statue in the Element branch: two numbers and a trait per Element (Bodyguard, Splinter, Chosen Call by a tap on the own Statue), and whether an Element without Vanguard or Firm Stone is weaker; whether Statues and Copies can be told apart at a glance | T70 |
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
