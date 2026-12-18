# Task Overview

The entry point of every session. Rules live in the rule files ([battle.md](battle/battle.md), [monsters.md](battle/monsters.md), [tamer.md](battle/tamer.md), [overworld.md](overworld/overworld.md)) under the frame of [vision.md](vision.md), decisions in [decisions.md](decisions.md). **Open questions, alternatives and handovers live here and in the task files only.**

## How the Task Folder Works

The folder under `docs/todo/` is the status of a task and says who can act next. Epics: `battle`, `skills`, `monsters`, `overworld`, `project`.

- `to-clarify/<epic>/`: the user can decide at least one point today.
- `waiting/<epic>/`: nothing can be decided or worked on; all of it waits for a test by the user, a measurement or something outside.
- `open/<epic>/`: the agent can work without asking; a task that waits for another task stays here and names it under “Prerequisites”.
- `in-progress/<epic>/`: only for work that outlasts a session.
- `done/<epic>/`: closed, with a `Closed:` line: fulfilled, dropped or replaced. A closed task is not taken back; a new cause gets a new task.
- **One task, one file:** `T<number>-<slug>.md`; numbers are never reused (the next free one is T73). A status change moves the file with `git mv`, then the script writes the table ([CLAUDE.md](../CLAUDE.md)).
- **A task file holds** what is decided (as links), what is built, what it waits for, the open points and “Done when”. A decision goes to [decisions.md](decisions.md), a rule to its rule file; neither stays in the task.

## Current State

Handover of 2026-12-11, after the seventh monster of the trial of 3D models; amended 2026-12-17 and 18.

- **Decided 2026-12-16 and 17:** the rules of battle, monsters and tamer are settled and the specification of a rebuild, the numbers stay working values; the eleven points where code and files differed are decided (T71, closed; decisions.md, Battle) and four changed rules are built with rule tests; the rule files lie in `docs/battle/` and `docs/overworld/`; the game is rebuilt in a new repository the user creates, by [architecture.md](architecture.md) (decided as the plan), the battle apart from the overworld and a monster defined once, once the overworld is designed and built in `godot/` (T72).

- **Read first:** [vision.md](vision.md), the frame of the game.
- **One battle:** Statues and Copies ([battle.md](battle/battle.md)). **One against one is the main battle** and shall take 2 to 4 rounds.
- **The priority:** the battle and the two progressions, without regard to the overworld. How a monster is caught is not defined.
- **The rework, all of it a draft** (T70, “To confirm”; [monsters.md](battle/monsters.md)): numbers as they act (a Copy has the HP of its monster, an announced attack deals its damage); start stats with HP and Tempo adding up to 6; a blueprint of one point per stage; a mastery choice at the end of every branch, the stat and the special branch too; a third skill for every Kin and Element; own skills that do one thing besides; new own masteries, four of them for the Statue; stronger Kin passives; Statue traits on one trigger; Statue nodes that cost 2 or 3 rises; Loose Plinth and Lasting Copies gone.
- **Breadth:** about 50 nodes are open to a monster, against 15 to 17 rises. **64 monsters** are built, one per pair of Kin and Element; the 53 new ones are drafts of the agent, not measured and not played, each with a working picture (`assets/monster/`).
- **Measured** ([S065 to S069](simulation_log.md)), with the AI only: one against one takes 2.6 to 2.9 rounds at every stage, and 55 to 69 of 100 battles end in round 2 (2.62 rounds, 622 of 900 under 3, 30 over 5 at Qi Gathering 1; 2.85, 494 and 37 at Immortal 1); with tamers 73 to 77 of 100. The rework did not change that.
- **Decided after the rework:** the order by starting Tempo and Tempo as a store of steps stay, the switch that paid steps with AP is gone; the Bolt hits no Statue (built, not measured); the Plinth stays; a point of HP is 2 HP in a Vitality node and a blueprint (built, not measured); no Copy is held back; a mastery costs no rise (Immortal against Core: 57 of 100 before, 62 after, [S070](simulation_log.md)); rises may later be earned in the overworld, so far more nodes than rises are wanted; the share of short battles and the edge of a higher stage are right.
- **What the measuring found, with the Bolt still hitting Statues:** the side that moves first wins about 70 of 100 even battles, so the first point of Tempo is worth 25 of 100 and a point of HP 3 to 5; slow species stay behind (27 to 67 of 100 wins at Qi Gathering 1, 37 to 60 at Immortal 1); the Bulwark branch and the Sturdy blueprint are the weak ones; a monster without any Statue node loses 63 to 72 of 100; the Plinth is worth nothing; a stage up wins 58 to 69 of 100.
- **The build:** the setup, a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)). `tools/sim.gd` has options to give one side a stat, a trait or a node ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **A trial of the look** (T63): seven monsters are in the game as rigged 3D models in a dark, realistic style, made with SeaArt and Tripo ([concept_art/model_3d.md](concept_art/model_3d.md)): the Reedtoad (strikes with a tongue built in code), the Driftwisp (upright; its clips cut and its arms changed with Blender, outside the project), the Riverclaw, the Mossback, the Ashbloom (a rooted Flora), the Emberfang (a new model; the old one is deleted) and the Abysskraken. They play their clips and roam the small overworld freely; the plain ground of the board is laid as dark stone. Ink on paper stays decided until the user judges it. Most Tripo exports needed repairs outside the project ([concept_art/model_3d.md](concept_art/model_3d.md)). The switches “Painted figures” and “Pose sheets” are gone: a model goes before a paper figure (chosen by the agent). On the board a figure carries no name, only the number of a Copy and the mark of an announcement at its HP.
- **Cragboar model (2026-12-18):** from Tripo; skin weights and `Idle` rebuilt by the agent, not yet looked at in the game.
- **Movement on the board,** chosen by the agent and not judged (T63): a body turns on the spot before a skill; a rush is run, faster than a step.
- **Next, in this order:**
  1. **User:** plays one against one at several stages (“Waiting for the User”) and says what holds.
  2. **User:** makes further models from the prompts, a swarm among them, and the picture of the stone ground; looks at the overworld in its new look (meadow and mountains with terraces, the tamer as a model); makes an `Idle` for the tamer in Tripo ([concept_art/overworld.md](concept_art/overworld.md)); looks at them in a battle and in the overworld.
  3. **Agent:** once the tamer's `Idle` is there, puts it into `tamer.glb` in place of the held pose (T63).
  4. **User:** starts the design of the overworld (T67); it is then built in `godot/`, apart from the battle (T72), before the rebuild.
- **Not checked by anyone:** the reworked content by hand (new skills, masteries, traits, the price of a node in the setup); the battle on a phone; Quick Hand by hand. Agent checks: rule tests, a headless start of the screens.
- **Tests:** 32 cases, 0 failures (full run of `res://tests`).
- **Overworld look, decided 2026-12-17:** bright painted realism; the short grass is the base tile and every other ground is made with it as the reference; the game makes the transitions; tall grass stands as a clump; the tamer is a 3D model (`tamer.glb`, from Tripo; its `Idle` is for now a pose of its walk, held) ([concept_art/overworld.md](concept_art/overworld.md), T63).
- **Concept art:** every prompt in [concept_art/](concept_art/README.md) (64 monsters, board) asks for the dark, realistic look of the 3D models, those of the overworld for its brighter look; only those of the seven monsters with a model ([concept_art/monsters.md](concept_art/monsters.md) marks them) and of the plain ground of the board are tried. The game loads models of monsters and of the tamer (T63).

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

None: nothing can be decided today without playing.

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Currents or give AP; the traits that answer an announcement (Kindle, Splinter, Retaliation, Last Call, Wrath); the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The paper figure of the Cragboar in a battle; the bodies at board size, the colours of the board (“Show Board”), the overview | T63 |
| Further 3D models and the picture of the stone ground | Whether the dark, realistic models replace the paper figure; whether a swarm and a floating or rooted monster work as a model; whether the export of Tripo is broken again; the Reedtoad, the Driftwisp, the Riverclaw and the Mossback in a battle and roaming the overworld; whether a turn before a skill and the run of a rush look natural and do not slow the battle; whether the marks of the zoomed board stay under the panels; whether the number at the HP is enough without a name | T63 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T67 | [The Frame of a Collection That Lasts](todo/waiting/overworld/T67-the-frame-of-a-collection-that-lasts.md) | waiting | overworld |
| T63 | [The Look: Ink on Paper](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T72 | [The Rebuild in a New Repository](todo/waiting/project/T72-the-rebuild-in-a-new-repository.md) | waiting | project |

Closed: T66, T68, T69, T71 ([todo/done/](todo/done/)).
<!-- tasks:end -->
