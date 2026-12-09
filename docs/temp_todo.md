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

Handover of 2026-12-08; statue battle 2026-12-09.

- **Read first:** [vision.md](vision.md), the frame of the game: a monster collector with a save that lasts, an overworld to walk as in Pokémon, the Sovereign beast as the goal.
- **One battle:** announce and push ([battle.md](battle.md)), with a progression of the monsters (four branches, a stat blueprint, skills carried) and of the tamer ([tamer.md](tamer.md)). The old battle, the multiplayer battle and everything of the roguelike (hub, Ways, lifespan, void) were removed from the build and from the documents on 2026-12-05; git holds them up to commit 6f45522, with their tasks, decisions and measurements.
- **Monsters on a grid (2026-12-06):** a monster is a member of a Kin and of an Element ([monsters.md](monsters.md)); their branches are built by one rule, every skill has three upgrades, a Kin ends in a mastery chosen from three, talent sets how much a monster draws from the special pool. About 100 monsters are the aim; eleven exist, at least one for each of the 8 Kins and 8 Elements. A monster starts with its own skill alone, a push or a pull at once; each special thing has one home among the Kins and Elements. Nothing of it is played or measured.
- **The priority:** the battle and the two progressions, everything that can reach into the battle. Decisions about them are made without regard to the overworld; the overworld follows when they stand.
- **The build** holds the battle alone: the setup (monsters, branches, tamer), a battle drawn at random, a battle the AI plays alone, the overview of the content ([godot/README.md](../godot/README.md)). All content is test content with invented names and numbers.
- **Measured on this day** ([S050–S052](simulation_log.md)), bots only: after the changes of the day (3 rises at the start, the announced attack of an Element at Qi Gathering, own skills with damage, boards by Element) nearly every battle ends; three against three takes 6 to 7 rounds at the first ranks, one against one on 5 × 5 about 5, and a fifth of those ends before round 3. Bots catch 1 of 5 wild monsters in one against one, 1 of 2 at three against one, 1 of 10 in an even battle of three. The second side wins more often at Qi Gathering 1. The setup takes 1 to 3 monsters on each side.
- **Measured before it** with bots only ([simulation_log.md](simulation_log.md), S047–S049): announced attacks seldom hit; what pushes at once and stands firm leads; Tempo and the Bolt are weak; with the Tree of Life 2 % of the battles still do not end. Nobody has played the battle since the first try of the user.
- **Nothing stands against a push:** no aura or passive makes immune; Lifesap, Ramming and Stubborn took the places. Second Wind fills the Tempo. Not measured.
- **The board** holds more Blocks and Harm Ground and a pair of Wardens that belong to no side; Wall and Riptide can lay a cup. Its terrains have neutral names since 2026-12-08: Harm Ground, Block, Warden.
- **The look of the board (2026-12-08):** 2D in two layers; Harm Ground, Block and Warden have a look per Element (what a monster lays takes its Element, the rest that of the board, a board without one draws it). A stain says what a square does: cinnabar hurts, jade heals; red is damage and no side, the sides are ink blue and amber, the opponent's disc has a rim of points instead of a colour-blind mode. “Show Board” in the start menu shows everything once. Seen by the agent in screenshots only.
- **Grown in one day:** the Tempo store, the Tree of Life, four branches, the special pool, blueprints, skills carried, 14 tamer skills and 7 passives. Nothing more should be added before the user has played.
- **Concept art:** [concept_art/](concept_art/README.md) holds one 2D prompt per thing of the battle, in the style the user chose from generated examples: 64 monsters, one for every square of the grid (53 of them names and looks only, written ahead for pictures), the Tree of Life, the Sprite and the board. The board is painted in two layers, the grounds and what stands on a disc ([board.md](concept_art/board.md#two-layers)); Harm Ground, Block and Warden have a look per Element, of which 5 pictures are missing (T69). Of the generated things the grounds Plain, Spring and Seal, nineteen looks of Harm Ground, Block and Warden and the Emberfang (a model without bones, moved as a whole like every body) are in the game, marked Done above their prompts.
- **The statue battle replaces the battle (decided 2026-12-09):** every monster has a Statue that calls Copies of it; only announced attacks hit a Statue; the side whose last Statue falls has lost ([godot/README.md](../godot/README.md#the-statue-battle-a-test), T70). It still runs beside the old battle (menu entries “Statue Battle (test)”, “Statue Auto Battle (test)”, switches in the setup); the order of the rebuild stands in T70. One placement is left: a board without sides, Statues set by hand, Copies beside them. Copies with HP are a switch to be tried. Measured with the AI only ([S057](simulation_log.md) to [S061](simulation_log.md)): three against three takes about 4 rounds; a higher stage wins clearly; three against one does not stand. Nobody has played it.
- **Next, in this order:**
  1. **User:** plays the statue battle with “Copies: HP, small numbers” and with one hit (“Waiting for the User” below).
  2. **User:** chooses between the two; then the agent takes the old battle out (T70, “To do”).
  3. **Agent:** nothing without the user; a new measuring series only when asked.
- **Not checked by anyone:** the battle on a phone (the installed build is older and holds the old game), the two-finger gestures of the board, Placement, Quick Hand and the Reserve by hand. Agent checks were rule tests and screenshots.
- **The edge falls** from round 10 on, so that every battle ends by round 20; not measured.
- **Tests:** 112 cases, 0 failures (full run of `res://tests`).
- **Not looked through:** T66 (6188 characters, guideline 6000); only its terrain names were replaced.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| — | none: every open point waits for play | | |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether announced attacks hit when a person sets them; whether the fuller board with its Wardens is dangerous enough; whether the step out of an announced attack (all AP left, or Tempo) makes them hit; whether Blocks that can be pushed add to the play or only to the collisions; whether a pushed Warden or Sprite makes one against one easier and whether Sprites without a cap fill the board; starting with the own skill alone; the Tree of Life without HP (one announced attack fells it; damage by stage) and the board size; Tempo as a store of steps; the branches of Kin and Element, the masteries, talent and the special pool, the skills carried beside the own one; the strong things (Armoured, Tackle, Charge) and the weak (Swift, Needle Rain, Brood); the Current, the Sprite, the marker | T66 |
| Statue battles (Statue Battle, Statue Auto Battle, the switch in the setup) | Copies with HP (“Copies: HP, small numbers”) against one hit: which reads and plays better; whether an announced attack on a Statue can be answered or it is a race; setting the Statues by hand; the row that a push moves; whether Statues and Copies can be told apart at a glance | T70 |
| Battles with the tamer | Its stages, the 14 skills, their upgrades and the passives, the four of the Tree of Life among them; how many are carried and used; Again!, Stillness and the Bolt; Placement, Quick Hand, the Reserve; catching on Seal Ground (switch “Wild monsters”) | T68 |
| A look through the screens, PC and phone | The Emberfang painted or as a model (switch “Painted figures”): which of the two the monsters take; the bodies at board size, the colours of the board (stains, amber opponent, the rim of points; “Show Board”), the overview | T63 |
| Pictures for the looks of the board | Generate them from the prompts in [concept_art/board.md](concept_art/board.md#the-looks) (5 are missing); which to take, and whether a rule is still known in every look | T69 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T66 | [Play the Battle](todo/waiting/battle/T66-play-the-battle.md) | waiting | battle |
| T68 | [The Progression of the Tamer](todo/waiting/battle/T68-the-progression-of-the-tamer.md) | waiting | battle |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T67 | [The Frame of a Collection That Lasts](todo/waiting/overworld/T67-the-frame-of-a-collection-that-lasts.md) | waiting | overworld |
| T63 | [The Look: Ink on Paper](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T69 | [The Looks of Harm Ground, Block and Warden](todo/waiting/project/T69-the-looks-of-harm-ground-block-and-warden.md) | waiting | project |

Closed: none.
<!-- tasks:end -->
