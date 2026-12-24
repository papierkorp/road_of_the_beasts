# Task Overview

The entry point of every session. Rules live in the rule files ([battle.md](battle/battle.md), [monsters.md](battle/monsters.md), [tamer.md](battle/tamer.md), [overworld.md](overworld/overworld.md)) under the frame of [vision.md](vision.md), decisions in [decisions.md](decisions.md). **Open questions, alternatives and handovers live here and in the task files only.**

## How the Task Folder Works

The folder under `docs/todo/` is the status of a task and says who can act next. Epics: `battle`, `skills`, `monsters`, `overworld`, `inner_world`, `project`.

- `to-clarify/<epic>/`: the user can decide at least one point today.
- `waiting/<epic>/`: nothing can be decided or worked on; all of it waits for a test by the user, a measurement or something outside.
- `open/<epic>/`: the agent can work without asking; a task that waits for another task stays here and names it under “Prerequisites”.
- `in-progress/<epic>/`: only for work that outlasts a session.
- `done/<epic>/`: closed, with a `Closed:` line: fulfilled, dropped or replaced. A closed task is not taken back; a new cause gets a new task.
- **One task, one file:** `T<number>-<slug>.md`; numbers are never reused. A status change moves the file with `git mv`, then the script writes the table ([CLAUDE.md](../CLAUDE.md)).
- **A task file holds** what is decided (as links), what is built, what it waits for, the open points and “Done when”. A decision goes to [decisions.md](decisions.md), a rule to its rule file; neither stays in the task.

## Current State

Handover of 2026-12-24, after the talk about the look of the world: camera and style of the overworld were compared with generated pictures and a trial map (T101).

- **Read first:** [vision.md](vision.md). The rules of battle, monsters and tamer are settled, the numbers stay working values; the game is rebuilt in a new repository the user creates, by [architecture.md](architecture.md), once the overworld is designed and built in `godot/` (T72, T67). The priority is the battle and the two progressions, without regard to the overworld.
- **The rework is a draft** (T70; [monsters.md](battle/monsters.md)): 64 monsters, the 53 new ones not measured and not played; measured with the AI only ([S065 to S070](simulation_log.md)).
- **The build:** setup, random battle, an AI battle, a show board, the overview, the overworld demo, the inner world ([godot/README.md](../godot/README.md)); one folder per system, battle and overworld apart; one pause menu (`pause`, Escape); `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **The models** (T63, T75, T79): 24 species are 3D models (`figures/monsters/*.glb`, Git LFS). **Motion is made in the model file with Blender, Godot code for it is kept small** ([tools/README.md](../godot/tools/README.md#models-in-blender)). All checked by numbers and rendered pictures, none played.
- **The look of the world (T101), this session:** the camera is **60°** (three-quarter front, large roof over a short front wall, much ground), a working value; the look is **muted pixel art, style 1** (sage, olive, slate), a working value. Not cute does not mean dark: the first pixel grounds came out nearly black and too busy. What the generators can and cannot do and the picks are in [concept_art/pixel_style.md](concept_art/pixel_style.md); the rejected looks are in [decisions.md](decisions.md).
- **The map:** `world_demo.tscn` (Overworld → a look) holds this look alone (Bright and style 2 are deleted), pictures in `overworld/map/pictures/`, the figures rendered at 45° without a stretch; laid out in the editor. Everything there, in the house, the inner world and the monster room is shown in pixels of one size (`Pixels`), the view glides (`Glide`); one walks with the keys only.
- **The prompts** (T104): 117 complete prompts to copy as they stand, for the map, the house and the inner world, in the order of [pixel_style.md](concept_art/pixel_style.md#the-prompts-in-the-order-to-make-them); a test finds a gap or a missing sentence. The trees, shrubs, boulders and the tall grass of the map are made and in the game, cut out by `tools/picture_intake.gd`.
- **Overworld demo** (T73) and its pictures (T98, T74): T73 and T98 still speak of the 45° view and the look Bright, as do the prompts of the other regions and the town buildings.
- **The inner world** (T86, T90, T93): [godot/README.md](../godot/README.md) and the task say what is built; everything is a working value.
- **Next, in this order:**
  1. **User:** walks the map, the house and the inner world in the new look and makes the pictures of the sign and the house ([meadow/outside.md](concept_art/overworld/meadow/outside.md), 7 and 8), then those of the room (T101, T104).
  2. **User:** talks over progression and economy (T96).
  3. **User:** plays the inner world, makes the further decorations (T86); the anchors wait for T93.
  4. Agent: takes in the pictures once they are sent, the picture rules of the new look (T104); then the rules of T73 and T98 rewritten.
- **Not looked through:** T63, T67, T70, T72, T73, T74 and T98 were not touched. **Nobody checked:** the reworked content by hand; the battle on a phone; the new motions in the game.
- **Tests:** 36 cases, 0 failures, run on 2026-12-24, headless.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Progression and economy: the first quest; amounts of Qi and spirit stones | no draft yet | T96 |
| 2 | Inner world: what a fitting home gives, time, yield and arrays of parts, talked over together | ground the economy, zone the growth; arrays of parts with slots by grade | T90, T92, T93 |
| 3 | Inner world: plain grounds (path, paving, gravel, garden grass) | as drafted | T90 |
| 4 | Crafts: the four ranks and their challenge; joining one school of three | as drafted | T94 |
| 5 | Inner world: how breeding works | a Bonded array or the Kin's landmark; eggs in the pagoda | T92 |
| 6 | Inner world: what a landmark gives; the variants and upgrades of buildings | with the question of T90 | T91 |
| 7 | Inner world: its name in the game | Inner World or Grotto Heaven | T86 |
| 8 | Frame: the 16 parts of the milestones; more points or skills from the overworld | the examples in the task | T67 |
| 9 | The artifact of the master (later, after progression and economy) | a bell from the master’s tomb, three stages from beast kings | T84 |
| 10 | Inner world: how decorations get variants | a key in the build mode, saved per thing | T100 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| The overworld demo (Overworld → a look) in the pixel look | Whether the look holds, also in the house and the inner world; whether the view glides well; the 60° view | T101 |
| The pictures made again in the 45° view (build view) | Whether they sit in the world now; make the remaining seven | T98 |
| The inner world, second build (Overworld → map, key I or pause menu) | Laying pieces of land (R turns), painting the 12 grounds, arrays by two corners, homes of 8 squares with a monster, landmarks, the two buildings; whether it reads and feels right; kept after a restart | T86 |
| Catching with the Seal (Battle → Wild Monster) | The Seal button in the right panel: whether 1 square for one turn catches at all, whether a catch asks for more than a win, the wild side keeping off it | T97 |
| Keys in the settings (Settings → Keys) | Changing a key, cancelling with the pause key, “Reset” | T89 |
| A wild battle from the map (World → walk into a wild monster) | Whether the example team against one wild monster plays well, the way back to the map, a beaten monster gone | T85 |
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Flows or give AP; the traits that answer an announcement (Kindle, Splinter, Retaliation, Last Call, Wrath); the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The paper figure of the Cragboar in a battle; the bodies at board size, the colours of the board (“Show Board”), the overview | T63 |
| The overworld demo after the ground rules | The map with the figures on their stronger shadow; the map in the editor (`world_demo.tscn`: painting grounds, moving things); whether the view (and the views of things with a direction, rule 12, once their pictures are in), the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Things in the build view (Overworld → map, key I) | The shadow, the calmer ground and the dark line of the same weight round every placed thing: whether buildings and decorations belong together now; which pictures are made again (views too high or too flat, T98) | T98 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| Further 3D models | Whether the dark models replace the paper figure; a swarm, a floating and a rooted monster as a model; the Reedtoad, Driftwisp, Riverclaw and Mossback in battle and overworld; turns, rushes, Cast and Charge natural and quick; the HP number enough without a name | T63, T79 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T86 | [The Inner World](todo/to-clarify/inner_world/T86-the-inner-world.md) | to-clarify | inner_world |
| T90 | [Ground, Zone and Landmark: Who Does What](todo/to-clarify/inner_world/T90-grounds-and-feng-shui.md) | to-clarify | inner_world |
| T91 | [Buildings of the Inner World](todo/to-clarify/inner_world/T91-buildings-of-the-inner-world.md) | to-clarify | inner_world |
| T92 | [Life in the Inner World](todo/to-clarify/inner_world/T92-life-in-the-inner-world.md) | to-clarify | inner_world |
| T93 | [Arrays and Their Zones](todo/to-clarify/inner_world/T93-arrays.md) | to-clarify | inner_world |
| T94 | [Crafts as Occupations](todo/to-clarify/inner_world/T94-crafts-as-occupations.md) | to-clarify | inner_world |
| T100 | [Variants of decorations](todo/to-clarify/inner_world/T100-variants-of-decorations.md) | to-clarify | inner_world |
| T67 | [The Frame of a Collection That Lasts](todo/to-clarify/overworld/T67-the-frame-of-a-collection-that-lasts.md) | to-clarify | overworld |
| T84 | [The Legacy of the First Beast Master](todo/to-clarify/overworld/T84-the-legacy-of-the-first-beast-master.md) | to-clarify | overworld |
| T96 | [Progression and Economy](todo/to-clarify/project/T96-progression-and-economy.md) | to-clarify | project |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T83 | [The Board of Each Region](todo/waiting/battle/T83-the-board-of-each-region.md) | waiting | battle |
| T97 | [Catching With the Seal](todo/waiting/battle/T97-catching-with-the-seal.md) | waiting | battle |
| T87 | [Alchemy](todo/waiting/inner_world/T87-alchemy.md) | waiting | inner_world |
| T88 | [Smithing](todo/waiting/inner_world/T88-smithing.md) | waiting | inner_world |
| T98 | [Things that sit in the world](todo/waiting/inner_world/T98-things-sit-in-the-world.md) | waiting | inner_world |
| T73 | [Ground Rules of the Overworld Look](todo/waiting/overworld/T73-ground-rules-of-the-overworld-look.md) | waiting | overworld |
| T74 | [Buildings of a Wuxia World](todo/waiting/overworld/T74-buildings-of-a-wuxia-world.md) | waiting | overworld |
| T85 | [The First Wild Battle](todo/waiting/overworld/T85-the-first-wild-battle.md) | waiting | overworld |
| T95 | [A Monster Tree for the Overworld](todo/waiting/overworld/T95-a-monster-tree-for-the-overworld.md) | waiting | overworld |
| T63 | [The Look: Ink on Paper](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T72 | [The Rebuild in a New Repository](todo/waiting/project/T72-the-rebuild-in-a-new-repository.md) | waiting | project |
| T89 | [Keys in the Settings](todo/waiting/project/T89-keys-in-the-settings.md) | waiting | project |
| T99 | [Things move in the world](todo/open/inner_world/T99-things-move-in-the-world.md) | open | inner_world |
| T101 | [The style of the world next to the monsters](todo/open/inner_world/T101-the-style-of-the-world-next-to-the-monsters.md) | open | inner_world |
| T104 | [Every picture in the pixel look](todo/open/inner_world/T104-every-picture-in-the-pixel-look.md) | open | inner_world |
| T79 | [Motion Baked into the Model Files](todo/open/monsters/T79-motion-baked-into-the-models.md) | open | monsters |
| T103 | [Balance the Progression Trees from the Gift Measurement](todo/open/monsters/T103-balance-trees-from-s071.md) | open | monsters |

Closed: T66, T68, T69, T71, T75–T78, T80–T82, T102 ([todo/done/](todo/done/)).
<!-- tasks:end -->
