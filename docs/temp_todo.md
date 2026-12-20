# Task Overview

The entry point of every session. Rules live in the rule files ([battle.md](battle/battle.md), [monsters.md](battle/monsters.md), [tamer.md](battle/tamer.md), [overworld.md](overworld/overworld.md)) under the frame of [vision.md](vision.md), decisions in [decisions.md](decisions.md). **Open questions, alternatives and handovers live here and in the task files only.**

## How the Task Folder Works

The folder under `docs/todo/` is the status of a task and says who can act next. Epics: `battle`, `skills`, `monsters`, `overworld`, `project`.

- `to-clarify/<epic>/`: the user can decide at least one point today.
- `waiting/<epic>/`: nothing can be decided or worked on; all of it waits for a test by the user, a measurement or something outside.
- `open/<epic>/`: the agent can work without asking; a task that waits for another task stays here and names it under “Prerequisites”.
- `in-progress/<epic>/`: only for work that outlasts a session.
- `done/<epic>/`: closed, with a `Closed:` line: fulfilled, dropped or replaced. A closed task is not taken back; a new cause gets a new task.
- **One task, one file:** `T<number>-<slug>.md`; numbers are never reused (the next free one is T80). A status change moves the file with `git mv`, then the script writes the table ([CLAUDE.md](../CLAUDE.md)).
- **A task file holds** what is decided (as links), what is built, what it waits for, the open points and “Done when”. A decision goes to [decisions.md](decisions.md), a rule to its rule file; neither stays in the task.

## Current State

Handover of 2026-12-20, after the audit of the 24 3D models, the first motion made in the model files and the weak and missing clips (T78).

- **Read first:** [vision.md](vision.md). The rules of battle, monsters and tamer are settled, the numbers stay working values (decided 2026-12-16 and 17); the game is rebuilt in a new repository the user creates, by [architecture.md](architecture.md), once the overworld is designed and built in `godot/` (T72, T67). The priority is the battle and the two progressions, without regard to the overworld.
- **The rework is a draft** (T70, “To confirm”; [monsters.md](battle/monsters.md)): 64 monsters (one per pair of Kin and Element), the 53 new ones not measured and not played. Measured ([S065 to S070](simulation_log.md)), AI only: one against one takes 2.6 to 2.9 rounds, 55 to 69 of 100 end in round 2; the side that moves first wins about 70 of 100. Indications, not approvals.
- **The build:** setup, random battle, an AI battle, a show board, the overview ([godot/README.md](../godot/README.md)); `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **The models** (T63, T75, T79): 24 species are 3D models (`assets/monster/*.glb`, Git LFS); ink on paper stays decided until the user judges it. **Motion is made in the model file with Blender, Godot code for it is kept small** ([tools/README.md](../godot/tools/README.md#models-in-blender), [decisions.md](decisions.md)). Done: seven fliers and floaters hang in the air (emberspit, bloomwing, mistray, driftwisp, windwraith, bladesoul, duskbat), nightcoil sways, bloomwing and duskbat fly with their wings, duskbat's wing cuffs are cut off, bloomwing and nightcoil have a `Death`; the three spirits glide as `Walk`, abysskraken, gravecrawler, ashbloom and silkbrood walk more strongly (T78); thornback audited. Originals lie in `C:\Users\markus\Documents\road_of_the_beasts_model_sources\` and in Git LFS (commits in [tools/README.md](../godot/tools/README.md#models-in-blender)). All checked by numbers and by rendered pictures, none played. Every new model is checked on arrival: facing +z, hover, weak clips, mesh faults.
- **Overworld demo** (a trial, T73): ground rules 1–13 ([concept_art/overworld.md](concept_art/overworld.md#ground-rules)), the map laid out in the editor (`world_demo.tscn`) in seven blocks (the game's pictures, Day, Dark, Ink, Painted, Mineral, Autumn); `world_look` (L) steps through 7 ways of setting the figures apart. Day and Dark are two candidate styles for the whole world ([style_test.md](concept_art/overworld/style_test.md)); grass, path and tree of both stand on the map. Prompts for buildings and rooms are written, untried (T74).
- **Next, in this order:**
  1. **User:** goes through the table of attack styles of the 24 models (T76, “Open Questions”); looks in the game at the seven that hang, the glide of the three spirits, nightcoil's `Death` and the walks of abysskraken, gravecrawler, ashbloom and silkbrood (T75, T78).
  2. **Agent:** builds the attack styles in the files group by group, fliers and spirits first, each as a picture before it goes in (T76 after the answer); thornback's `Hit` and `Idle` (T78).
  3. **User:** makes the rest of the test sets Day and Dark and chooses the style (T73); makes buildings (T74); plays one against one.
- **Not looked through:** T63, T67, T70, T72, T73 and T74 were not touched this session. **Nobody checked:** the reworked content by hand; the battle on a phone; the overworld demo played; the new motions in the game.
- **Tests:** 32 cases, 0 failures, run on 2026-12-20, headless only.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Which attack style does each of the 24 models get? Go through the table in the task. | Take the table as it stands and change what you dislike; the lunge moves into the clips | T76 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Currents or give AP; the traits that answer an announcement (Kindle, Splinter, Retaliation, Last Call, Wrath); the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The paper figure of the Cragboar in a battle; the bodies at board size, the colours of the board (“Show Board”), the overview | T63 |
| The overworld demo after the ground rules | The three styles side by side beside the monsters, and the ways of setting the figures apart (`world_look`, L), to choose one; the map in the editor (`world_demo.tscn`: painting grounds and styles, moving things); whether the 45° view (and the views of things with a direction, rule 12, once their pictures are in), the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| Further 3D models and the picture of the stone ground | Whether the dark, realistic models replace the paper figure; whether a swarm and a floating or rooted monster work as a model; whether the export of Tripo is broken again; the Reedtoad, the Driftwisp, the Riverclaw and the Mossback in a battle and roaming the overworld; whether a turn before a skill and the run of a rush look natural and do not slow the battle; whether the marks of the zoomed board stay under the panels; whether the number at the HP is enough without a name; the seven fliers and floaters (emberspit, bloomwing, mistray, driftwisp, windwraith, bladesoul, duskbat) hanging in the air, the Nightcoil swaying, the Duskbat flying | T63, T75, T79 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T76 | [A Style of Attack for Every Model](todo/to-clarify/monsters/T76-a-style-of-attack-for-every-model.md) | to-clarify | monsters |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T75 | [Fliers and Floaters Hang in the Air](todo/waiting/monsters/T75-fliers-and-floaters-hang-in-the-air.md) | waiting | monsters |
| T67 | [The Frame of a Collection That Lasts](todo/waiting/overworld/T67-the-frame-of-a-collection-that-lasts.md) | waiting | overworld |
| T73 | [Ground Rules of the Overworld Look](todo/waiting/overworld/T73-ground-rules-of-the-overworld-look.md) | waiting | overworld |
| T74 | [Buildings of a Wuxia World](todo/waiting/overworld/T74-buildings-of-a-wuxia-world.md) | waiting | overworld |
| T63 | [The Look: Ink on Paper](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T72 | [The Rebuild in a New Repository](todo/waiting/project/T72-the-rebuild-in-a-new-repository.md) | waiting | project |
| T77 | [A Movement for Announcing a Skill](todo/open/monsters/T77-a-movement-for-announcing.md) | open | monsters |
| T78 | [Weak and Missing Clips of Models](todo/open/monsters/T78-weak-and-missing-clips.md) | open | monsters |
| T79 | [Motion Baked into the Model Files](todo/open/monsters/T79-motion-baked-into-the-models.md) | open | monsters |

Closed: T66, T68, T69, T71 ([todo/done/](todo/done/)).
<!-- tasks:end -->
