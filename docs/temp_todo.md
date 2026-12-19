# Task Overview

The entry point of every session. Rules live in the rule files ([battle.md](battle/battle.md), [monsters.md](battle/monsters.md), [tamer.md](battle/tamer.md), [overworld.md](overworld/overworld.md)) under the frame of [vision.md](vision.md), decisions in [decisions.md](decisions.md). **Open questions, alternatives and handovers live here and in the task files only.**

## How the Task Folder Works

The folder under `docs/todo/` is the status of a task and says who can act next. Epics: `battle`, `skills`, `monsters`, `overworld`, `project`.

- `to-clarify/<epic>/`: the user can decide at least one point today.
- `waiting/<epic>/`: nothing can be decided or worked on; all of it waits for a test by the user, a measurement or something outside.
- `open/<epic>/`: the agent can work without asking; a task that waits for another task stays here and names it under “Prerequisites”.
- `in-progress/<epic>/`: only for work that outlasts a session.
- `done/<epic>/`: closed, with a `Closed:` line: fulfilled, dropped or replaced. A closed task is not taken back; a new cause gets a new task.
- **One task, one file:** `T<number>-<slug>.md`; numbers are never reused (the next free one is T74). A status change moves the file with `git mv`, then the script writes the table ([CLAUDE.md](../CLAUDE.md)).
- **A task file holds** what is decided (as links), what is built, what it waits for, the open points and “Done when”. A decision goes to [decisions.md](decisions.md), a rule to its rule file; neither stays in the task.

## Current State

Handover of 2026-12-19, after the models of the Mistray, Silkbrood, Gravecrawler, Drownlily and Kilnguard, statues and a house interior in the overworld demo.

- **Decided 2026-12-16 and 17:** the rules of battle, monsters and tamer are settled and the specification of a rebuild, the numbers stay working values; the rule files lie in `docs/battle/` and `docs/overworld/`; the game is rebuilt in a new repository the user creates, by [architecture.md](architecture.md), once the overworld is designed and built in `godot/` (T72, T67).
- **Read first:** [vision.md](vision.md). **One battle:** Statues and Copies ([battle.md](battle/battle.md)); one against one is the main battle and shall take 2 to 4 rounds. The priority is the battle and the two progressions, without regard to the overworld.
- **The rework, all of it a draft** (T70, “To confirm”; [monsters.md](battle/monsters.md)): numbers as they act, start stats with HP and Tempo adding up to 6, a blueprint of one point per stage, a mastery choice at the end of every branch, a third skill for every Kin and Element, new own masteries, stronger Kin passives. **64 monsters** are built (one per pair of Kin and Element), the 53 new ones drafts of the agent, not measured and not played.
- **Measured** ([S065 to S070](simulation_log.md)), AI only: one against one takes 2.6 to 2.9 rounds, 55 to 69 of 100 battles end in round 2 (2.85 rounds, 494 of 900 under 3, 37 over 5 at Immortal 1); with tamers 73 to 77 of 100. The side that moves first wins about 70 of 100 even battles; slow species stay behind; the Bulwark branch and the Sturdy blueprint are the weak ones. These are indications, not approvals.
- **The build:** the setup, a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)); `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **Trial of the look** (T63): 18 species are in the game as rigged 3D models (`assets/monster/*.glb`), made with SeaArt and Tripo; ink on paper stays decided until the user judges it. New: Mistray, Silkbrood, Gravecrawler, Drownlily, Kilnguard. Repaired by the agent: the Silkbrood's turn (so it faces +z), the white patches of the Gravecrawler, the Kilnguard's turn, skin weights and torn triangles at the arms. **Drownlily and Kilnguard have no Tripo clips:** their rigs are custom or could not be retargeted, so the agent built `Idle`, `Walk`, `Attack`, `Hit` and `Death` by hand; first drafts, checked by numbers only, not seen in the game. Open: the Gravecrawler's riders move with the body's wave instead of on their own (re-rig with bones for the riders, or a smaller wave); whether the Silkbrood now faces the way it walks.
- **Overworld demo** (a picture to judge the look by, all of it a trial): a statue for every species with a model, called with `world_interact` (E); the inside of a house (`interior_demo`). **Ground rules as a trial** ([concept_art/overworld.md](concept_art/overworld.md#ground-rules), T73): 2D world with 3D figures, one oblique view at 45°, the tamer about 1 square high, monsters in four sizes, free movement (a thing stops only its base, inside as outside), steps 1 square high, light from the upper left, outlines through houses and trees, two looks to compare, rooms as outside, a xianxia and wuxia world and not Japan (rule 13); a table of sizes, a draft. `world_look` (L) steps through the looks: the whole map bright, the bright map with the figures set apart in four ways and all four together, the whole map dark (only a grade of the bright pictures), alone, with ink line and pale rim, and with the figures in its light, alone, with ink line, with pale rim; Shift + L steps back. The houses of the demo are stand-ins and not kept. **Prompts** in one folder per region and `overworld/buildings/` (T74): street houses wall to wall, a house on its own, alchemist, smithy, stalls, auction hall, trading house, training hall, compound, main hall, city gate, pagoda, colossal statue; inside a training hall, workshops and trade; the meadow dwelling with rugs and dividers; all untried and in the bright look.
- **Next, in this order:**
  1. **User:** makes the two test sets of the style ([style_test.md](concept_art/overworld/style_test.md), T73); the agent puts them in as sets of their own under `world_look`; then the user chooses a look and the agent sets every prompt to it.
  2. **User:** makes pictures from the building and room prompts and picks (T74); walks the demo and judges the ground rules and sizes (T73).
  3. **User:** plays one against one at several stages (“Waiting for the User”); looks at the new models and their clips (Silkbrood's facing, the Drownlily and Kilnguard clips, the Gravecrawler's riders, the Kilnguard's shoulder plates).
  4. **Agent:** cuts the new pictures out and puts them in; tunes the clips once the user has judged them.
- **Not checked by anyone:** the reworked content by hand; the battle on a phone; Quick Hand by hand; the models of this session in the game. **Not looked through:** T63 (6290 characters, over the guideline).
- **Tests:** 32 cases, 0 failures, run on 2026-12-19 after free walking inside and the switch of looks. Headless checks only: scripts compile, the statue and the interior scenes start and the walk and the ways work.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

None: nothing can be decided today without playing or looking.

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Currents or give AP; the traits that answer an announcement (Kindle, Splinter, Retaliation, Last Call, Wrath); the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The paper figure of the Cragboar in a battle; the bodies at board size, the colours of the board (“Show Board”), the overview | T63 |
| The overworld demo after the ground rules | The test sets of the style beside the monsters; the looks side by side (`world_look`, L), to choose one; whether the 45° view (and the views of things with a direction, rule 12, once their pictures are in), the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| Further 3D models and the picture of the stone ground | Whether the dark, realistic models replace the paper figure; whether a swarm and a floating or rooted monster work as a model; whether the export of Tripo is broken again; the Reedtoad, the Driftwisp, the Riverclaw and the Mossback in a battle and roaming the overworld; whether a turn before a skill and the run of a rush look natural and do not slow the battle; whether the marks of the zoomed board stay under the panels; whether the number at the HP is enough without a name | T63 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T67 | [The Frame of a Collection That Lasts](todo/waiting/overworld/T67-the-frame-of-a-collection-that-lasts.md) | waiting | overworld |
| T73 | [Ground Rules of the Overworld Look](todo/waiting/overworld/T73-ground-rules-of-the-overworld-look.md) | waiting | overworld |
| T74 | [Buildings of a Wuxia World](todo/waiting/overworld/T74-buildings-of-a-wuxia-world.md) | waiting | overworld |
| T63 | [The Look: Ink on Paper](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T72 | [The Rebuild in a New Repository](todo/waiting/project/T72-the-rebuild-in-a-new-repository.md) | waiting | project |

Closed: T66, T68, T69, T71 ([todo/done/](todo/done/)).
<!-- tasks:end -->
