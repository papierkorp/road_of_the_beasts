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
- **The content has holes** ([monsters.md](monsters.md)): Kins without a passive, fewer masteries, skills with fewer than three upgrades. Monsters, skills and numbers are test content and are rebuilt with the progression.
- **The priority:** the battle and the two progressions. Decisions about them are made without regard to the overworld. How a monster is caught is not defined since the Seal went.
- **The build:** the setup (three monsters a side, branches, tamer, what a monster gives its Statue), a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)).
- **Measured before the cut,** with the AI only and without tamers ([S057](simulation_log.md) to [S061](simulation_log.md)): three against three takes 4.3 to 4.6 rounds with Copies with HP; a higher stage wins clearly, which is wanted; three against one does not stand. Nothing was measured since.
- **Played:** the user played the test once and chose Copies with HP. The battle as it stands after the cut, with tamers, was played by nobody.
- **Next, in this order:**
  1. **User:** decides the progression on two paths (the questions below).
  2. **Agent:** writes [monsters.md](monsters.md) anew and rebuilds branches, nodes and content.
  3. **Agent:** measures stages against each other and three against one, as the user ordered for this step.
- **Not checked by anyone:** the battle on a phone (the installed build is older), Quick Hand by hand. Agent checks were rule tests, battles played through the screen by a script and screenshots.
- **The shapes (2026-12-09):** twelve in four families of three, each a ladder, with short names ([monsters.md §4](monsters.md#4-the-rule-of-the-branches)); the names and the last step of Around are drafts.
- **Tests:** 19 cases, 0 failures (full run of `res://tests`).
- **Concept art:** [concept_art/](concept_art/README.md) holds prompts for 64 monsters and for the board (Plain, Current, the Block in 8 looks); the Block of Wind has no picture (T63).

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Where does the Statue path hang? | One Statue branch, the same for every monster, beside the branches of Kin, Element and the monster: Copies at the start, Copies at one time, rounds to the next Copy, hits. The stat branch (HP, AP, Tempo, damage) is the Copy path | T70 |
| 2 | Do the two paths share the rises? | Yes, one store of rises: a rise spent on the Statue is missing for the Copies, and that choice is the depth | T70 |
| 3 | How far does the Statue path reach? | From 1 Copy at the start, 2 at one time, 2 rounds, 1 hit up to 2 at the start, 3 at one time, 1 round, 2 hits; each step one node, the tiers spread over the stages | T70 |
| 4 | What ends the Statue path at Immortal? | A mastery, one of three: the Statue can be pushed and pulled 1 square · its Copies stay for good when it falls and cannot be felled (idea of the user) · it stands a third hit | T70 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; setting the Statues by hand; the row that a push moves; whether Copies come back too fast; the HP of Copies and the halved announced damage; the tamer skills on Copies, the Bolt on a Statue, Quick Hand; whether Statues and Copies can be told apart at a glance | T70 |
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
