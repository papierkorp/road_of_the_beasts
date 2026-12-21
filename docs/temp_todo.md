# Task Overview

The entry point of every session. Rules live in the rule files ([battle.md](battle/battle.md), [monsters.md](battle/monsters.md), [tamer.md](battle/tamer.md), [overworld.md](overworld/overworld.md)) under the frame of [vision.md](vision.md), decisions in [decisions.md](decisions.md). **Open questions, alternatives and handovers live here and in the task files only.**

## How the Task Folder Works

The folder under `docs/todo/` is the status of a task and says who can act next. Epics: `battle`, `skills`, `monsters`, `overworld`, `inner_world`, `project`.

- `to-clarify/<epic>/`: the user can decide at least one point today.
- `waiting/<epic>/`: nothing can be decided or worked on; all of it waits for a test by the user, a measurement or something outside.
- `open/<epic>/`: the agent can work without asking; a task that waits for another task stays here and names it under “Prerequisites”.
- `in-progress/<epic>/`: only for work that outlasts a session.
- `done/<epic>/`: closed, with a `Closed:` line: fulfilled, dropped or replaced. A closed task is not taken back; a new cause gets a new task.
- **One task, one file:** `T<number>-<slug>.md`; numbers are never reused (the next free one is T83). A status change moves the file with `git mv`, then the script writes the table ([CLAUDE.md](../CLAUDE.md)).
- **A task file holds** what is decided (as links), what is built, what it waits for, the open points and “Done when”. A decision goes to [decisions.md](decisions.md), a rule to its rule file; neither stays in the task.

## Current State

Handover of 2026-12-22, after the second build of the inner world (T86) got its pictures, ground shader, two views, collision at the bases, ghost outlines, the random and the showcase world in the cheat menu, and the first look of arrays (lines of light, a sky for each zone).

- **Read first:** [vision.md](vision.md). The rules of battle, monsters and tamer are settled, the numbers stay working values (decided 2026-12-16 and 17); the game is rebuilt in a new repository the user creates, by [architecture.md](architecture.md), once the overworld is designed and built in `godot/` (T72, T67). The priority is the battle and the two progressions, without regard to the overworld.
- **The rework is a draft** (T70, “To confirm”; [monsters.md](battle/monsters.md)): 64 monsters (one per pair of Kin and Element), the 53 new ones not measured and not played. Measured ([S065 to S070](simulation_log.md)), AI only: one against one takes 2.6 to 2.9 rounds, 55 to 69 of 100 end in round 2; the side that moves first wins about 70 of 100. Indications, not approvals.
- **The build:** setup, random battle, an AI battle, a show board, the overview, the overworld demo ([godot/README.md](../godot/README.md)); one folder per system (`app`, `main_menu`, `ui`, `cheats`, `content`, `data`, `figures`, `battle/…`, `overworld/…`), battle and overworld apart, each startable on its own scene; one pause menu (`pause`, Escape) for both; [architecture.md](architecture.md) plans the rebuild in the same folders; `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **The models** (T63, T75, T79): 24 species are 3D models (`figures/monsters/*.glb`, Git LFS); ink on paper stays decided until the user judges it. **Motion is made in the model file with Blender, Godot code for it is kept small** ([tools/README.md](../godot/tools/README.md#models-in-blender), [decisions.md](decisions.md)). Done: seven fliers and floaters hang in the air (emberspit, bloomwing, mistray, driftwisp, windwraith, bladesoul, duskbat), nightcoil sways, bloomwing and duskbat fly with their wings, duskbat's wing cuffs are cut off, bloomwing and nightcoil have a `Death`; the three spirits glide as `Walk`, abysskraken, gravecrawler, ashbloom and silkbrood walk more strongly, thornback has a `Hit` of its own (T78); every model attacks in its own style from its file, the code lunge is gone for models (T76); the Reedtoad's tongue is in its model. every model has a `Cast` for skills without damage and holds a `Charge` while its announced attack waits (T80). Originals lie in `C:\Users\markus\Documents\road_of_the_beasts_model_sources\` and in Git LFS (commits in [tools/README.md](../godot/tools/README.md#models-in-blender)). All checked by numbers and by rendered pictures, none played. Every new model is checked on arrival: facing +z, hover, weak clips, mesh faults.
- **Overworld demo** (a trial, T73): ground rules 1–13 ([concept_art/overworld.md](concept_art/overworld.md#ground-rules)), the map laid out in the editor (`world_demo.tscn`), one block in the look **Bright** (stylized hand-painted fantasy), the figures set apart by a stronger shadow; every prompt of the overworld is written in it; the tamer walks and runs the same way outside and inside a house (`Walker`); prompts for buildings and rooms are written, untried (T74).
- **The inner world** (T86, T90, T93): [godot/README.md](../godot/README.md) and the task say what is built; everything is a working value, nothing played. Pictures from [the prompts](concept_art/inner_world/README.md): grounds, 11 of 12 buildings, one anchor and three landmarks are in the game; open: the ten zone anchors (prompts in `arrays.md`), the Array Workshop, five landmarks, the decoration. Seen in a rendered picture, not played: the ground shader, the zone skies.
- **Next, in this order:**
  1. **User:** plays the inner world (cheat menu: random world, world with everything) and reports faults; makes the ten zone anchors, the Array Workshop and the missing landmarks from the prompts (T86, T93).
  2. **User:** decides the name of the Current (T82).
  3. **User:** looks at the new board in a battle (painted ground, root-knot Blocks, arrowheads as Currents; Nano Banana 2 with a reference is the tool for pictures of the game).
  4. **User:** makes houses and a town from the prompts in the look of the overworld (T74), then judges the ground rules with them (T73); plays one against one.
- **Not looked through:** T63, T67, T70 and T72 were not touched this session. **Nobody checked:** the reworked content by hand; the battle on a phone; the overworld demo played; the new motions in the game.
- **Tests:** 32 cases, 0 failures, run on 2026-12-22, headless; every scene starts without an error, the pause menu opened and closed in the battle and on the map (pictures). The setup leaves 4 MarginContainers unfreed on quitting (seen, not touched).

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | The artifact in detail: a bell found in the master's tomb, three more stages from beast kings, each weakening the Sovereign beast in the last battle only | as drafted; then what a piece of the legacy gives, how many regions | T84 |
| 2 | The name of the Current (Arrow, Gale and Current do not fit) and whether the three peaks become its picture | Drift; the picture stays the sweep in code until a picture fits the board | T82 |
| 3 | Inner world: what a fitting home gives, time, yield and arrays of parts, talked over together | ground the economy, zone the growth; arrays of parts with slots by grade | T90, T92, T93 |
| 4 | Inner world: plain grounds (path, paving, gravel, garden grass) and fences on edges as decoration | as drafted | T90 |
| 5 | Crafts: the four ranks and their challenge; joining one school of three | as drafted | T94 |
| 6 | Inner world: how breeding works | a Bonded array or the Kin's landmark; eggs in the pagoda | T92 |
| 7 | Inner world: what a landmark gives; buildings with levels or second blueprints | with question 3 | T91 |
| 8 | Inner world: its name in the game | Inner World or Grotto Heaven | T86 |
| 9 | Frame: what a battle gives besides Qi, and the 64 milestones from 16 | as drafted | T67 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| The inner world, second build (Overworld → map, key I or pause menu) | Laying pieces of land (R turns), painting the 12 grounds, arrays by two corners, homes of 8 squares with a monster, landmarks, the two buildings; whether it reads and feels right; kept after a restart | T86 |
| Keys in the settings (Settings → Keys) | Changing a key, cancelling with the pause key, “Reset” | T89 |
| A wild battle from the map (World → walk into a wild monster) | Whether the example team against one wild monster plays well, the way back to the map, a beaten monster gone | T85 |
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Currents or give AP; the traits that answer an announcement (Kindle, Splinter, Retaliation, Last Call, Wrath); the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The paper figure of the Cragboar in a battle; the bodies at board size, the colours of the board (“Show Board”), the overview | T63 |
| The overworld demo after the ground rules | The map in Bright with the figures on their stronger shadow; the map in the editor (`world_demo.tscn`: painting grounds, moving things); whether the 45° view (and the views of things with a direction, rule 12, once their pictures are in), the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| Further 3D models | Whether the dark models replace the paper figure; a swarm, a floating and a rooted monster as a model; the Reedtoad, Driftwisp, Riverclaw and Mossback in battle and overworld; turns, rushes, Cast and Charge natural and quick; the HP number enough without a name | T63, T79 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T82 | [The Name of the Current](todo/to-clarify/battle/T82-the-name-of-the-current.md) | to-clarify | battle |
| T86 | [The Inner World](todo/to-clarify/inner_world/T86-the-inner-world.md) | to-clarify | inner_world |
| T90 | [Ground, Zone and Landmark: Who Does What](todo/to-clarify/inner_world/T90-grounds-and-feng-shui.md) | to-clarify | inner_world |
| T91 | [Buildings of the Inner World](todo/to-clarify/inner_world/T91-buildings-of-the-inner-world.md) | to-clarify | inner_world |
| T92 | [Life in the Inner World](todo/to-clarify/inner_world/T92-life-in-the-inner-world.md) | to-clarify | inner_world |
| T93 | [Arrays and Their Zones](todo/to-clarify/inner_world/T93-arrays.md) | to-clarify | inner_world |
| T94 | [Crafts as Occupations](todo/to-clarify/inner_world/T94-crafts-as-occupations.md) | to-clarify | inner_world |
| T67 | [The Frame of a Collection That Lasts](todo/to-clarify/overworld/T67-the-frame-of-a-collection-that-lasts.md) | to-clarify | overworld |
| T84 | [The Legacy of the First Beast Master](todo/to-clarify/overworld/T84-the-legacy-of-the-first-beast-master.md) | to-clarify | overworld |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T83 | [The Board of Each Region](todo/waiting/battle/T83-the-board-of-each-region.md) | waiting | battle |
| T87 | [Alchemy](todo/waiting/inner_world/T87-alchemy.md) | waiting | inner_world |
| T88 | [Smithing](todo/waiting/inner_world/T88-smithing.md) | waiting | inner_world |
| T73 | [Ground Rules of the Overworld Look](todo/waiting/overworld/T73-ground-rules-of-the-overworld-look.md) | waiting | overworld |
| T74 | [Buildings of a Wuxia World](todo/waiting/overworld/T74-buildings-of-a-wuxia-world.md) | waiting | overworld |
| T85 | [The First Wild Battle](todo/waiting/overworld/T85-the-first-wild-battle.md) | waiting | overworld |
| T95 | [A Monster Tree for the Overworld](todo/waiting/overworld/T95-a-monster-tree-for-the-overworld.md) | waiting | overworld |
| T63 | [The Look: Ink on Paper](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T72 | [The Rebuild in a New Repository](todo/waiting/project/T72-the-rebuild-in-a-new-repository.md) | waiting | project |
| T89 | [Keys in the Settings](todo/waiting/project/T89-keys-in-the-settings.md) | waiting | project |
| T79 | [Motion Baked into the Model Files](todo/open/monsters/T79-motion-baked-into-the-models.md) | open | monsters |

Closed: T66, T68, T69, T71, T75–T78, T80, T81 ([todo/done/](todo/done/)).
<!-- tasks:end -->
