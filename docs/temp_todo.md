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

Handover of 2026-12-26.

- **Read first:** [vision.md](vision.md). The rules of battle, monsters and tamer are settled, the numbers stay working values; the game is rebuilt in a new repository the user creates, by [architecture.md](architecture.md), once the overworld is designed and built in `godot/` (T72, T67). The priority is the battle and the two progressions, without regard to the overworld.
- **The rework is a draft** (T70; [monsters.md](battle/monsters.md)): 64 monsters, the 53 new ones not measured and not played; measured with the AI only ([S065 to S070](simulation_log.md)).
- **The progression was reviewed and changed (2026-12-26):** Speed and Movement for Tempo, five prices with a fifth off for each help, the first Kin skill from the start ([decisions.md](decisions.md)); built, not played, not measured; S071 and older series compare no longer. **A draft of new Kins, Elements, stat branches and 128 own skills** stands in [content_draft.md](battle/content_draft.md): nothing of it is built; the details are talked over first, without measuring (T108, T109).
- **The build:** setup, random battle, an AI battle, a show board, the overview, the overworld demo, the inner world ([godot/README.md](../godot/README.md)); **the battle is told everything it uses (`BattleSetup`) and there is one progression (`Growth`)**, the borders checked by a test ([architecture.md §1](architecture.md#1-principles)); one pause menu (`pause`, Escape); `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **The models** (T63, T75, T79): 35 species are 3D models (`look/figures/monsters/*.glb`, Git LFS). **Motion is made in the model file with Blender, Godot code for it is kept small** ([raw/README.md](../raw/README.md)). None played.
- **The look of the screens:** lacquer and bronze everywhere (`UiTheme`); the pictures of the monsters come from their models (`tools/portraits.gd -- models`).
- **The look of the world (T101):** muted pixel art, style 1 (sage, olive, slate), camera at **60°**, working values; the user likes it on the map (`world_demo.tscn`, Overworld → a look). Everywhere pixels of one size (`Pixels`) and the gliding view (`Glide`). [pixel_style.md](concept_art/pixel_style.md).
- **Pictures (T104):** in the inner world plain blocks with names and plain grounds stand in (`overworld/placeholder.gd`); a picture put into the folder takes its place. `tools/picture_rules.gd` holds the rules of the pictures, `tools/picture_intake.gd` applies them.
- **Rooms (T105, T74):** **two smithies stand in the game** (map, east along the path); the guild's has a store room, an upper storey and a grinding room as a test; smithy, alchemy workshop and reception hall have a chosen mood and a file with all parts as prompts ([rooms](concept_art/overworld/rooms/README.md)). Village, city and closed grounds differ ([overworld.md](concept_art/overworld.md#places)).
- **The inner world** (T86, T90, T91): growing is built there to try, by skill points, prices by the home, the bond and blueprints with wishes; battle and setup use the same growth, so random monsters learn about 10 nodes. The crafts have a file of their own ([crafts.md](inner_world/crafts.md)).
- **Raw files** lie in `raw/` beside `godot/` ([raw/README.md](../raw/README.md)); the originals of 11 models are still on the user's Windows machine (T79).
- **Next, in this order:**
  1. **User:** looks through [content_draft.md](battle/content_draft.md) and decides T109 and T108; growing in the inner world (T91), T90 and T96 later.
  2. Agent: builds the tamer rule of round 1 (T110); after the decisions the stat branches and the first 8 pairs.
  3. Agent: lays the city out on the map with blocks (gate, square, street, guild halls, trading house); **User:** makes its few large pictures ([outside.md](concept_art/overworld/buildings/outside.md); T74).
  4. Later: the grounds and landmarks of the inner world (T104, T86); the things inside the smithy, the alchemy workshop (T105): breadth before depth.
- **Not looked through:** T63, T67 and T72 were not touched. **Nobody checked:** the reworked content by hand; the battle on a phone; the new motions in the game.
- **Tests:** 48 cases, 0 failures, run on 2026-12-26, headless.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Stats: everyone starts with 2 HP (or 1), 2 AP, 0 Movement, 1 Speed; eight branches with two strengths each, two stats shut out | 2 HP, the eight branches as drafted | T109 |
| 2 | The new Kins, Elements with an imprint and 128 own skills; no announced attack acts before it could be answered; 8 pairs first | as drafted | T108 |
| 3 | Progression and economy: what other tamers pay for nodes; the first quest; amounts of Qi and spirit stones | wild full, middle regions one help, strong tamers both; the rest no draft yet | T96 |
| 4 | Inner world: what a fitting home gives, time, yield and arrays of parts, talked over together | ground the economy, zone the growth; arrays of parts with slots by grade | T90, T92, T93 |
| 5 | Inner world: plain grounds (path, paving, gravel, garden grass) | as drafted | T90 |
| 6 | Crafts: what a sect's own craft offers beside the guild | a recipe or pattern the guild does not have, for a rank with the sect | T94 |
| 7 | Inner world: how breeding works | a Bonded array or the Kin's landmark; eggs in the pagoda | T92 |
| 8 | Inner world: its name in the game | Inner World or Grotto Heaven | T86 |
| 9 | Frame: the 16 parts of the milestones; more points or skills from the overworld | the examples in the task | T67 |
| 10 | Inner world: how decorations get variants | a key in the build mode, saved per thing | T100 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| The two smithies (on the map, east along the path: Smithy, Guild Smithy) | Whether walls, furnace, fire and the two floors hold the chosen mood; the size of the room and of the furnaces; the tamer in it; whether things now sit in the room (one light, shadows); in the guild's: doors, stairs, the fade between rooms and storeys | T105 |
| The previews of the other rooms | Whether each feels of a wuxia world; whether the pictures stay straight | T74 |
| The first new pictures in the inner world | Whether the look holds there too, whether a landmark of 2 × 2 fits a home | T101, T98, T104 |
| The inner world, second build (Overworld → map, key I or pause menu) | What else is to change (the user has more, not yet named); laying land, painting grounds, arrays, homes with a monster | T86 |
| Growing in the inner world (key E beside a monster or the Heart; Buildings in the build view) | Whether everything is large enough; whether a fifth off for each help makes one want to build; whether the five prices are easy to picture; whether the wishes are fun or a chore; whether three are too many; whether a Lotus Pool for each monster is worth its land; whether the bond annoys | T91 |
| Catching with the Seal (Battle → Wild Monster) | The Seal button in the right panel: whether 1 square for one turn catches at all, whether a catch asks for more than a win, the wild side keeping off it | T97 |
| Keys in the settings (Settings → Keys) | Changing a key, cancelling with the pause key, “Reset” | T89 |
| A wild battle from the map (World → walk into a wild monster) | Whether the example team against one wild monster plays well, the way back to the map, a beaten monster gone | T85 |
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; whether one loses without having acted; whether Speed is worth a node; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Flows or give AP; the traits that answer an announcement; the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The four grounds of the board ([board.md](concept_art/board.md#ground)) | Whether each stays quiet under monsters, Flow and marks | T83 |
| The user’s thoughts on the stat branches | What makes them less dull and still easy to read on the opponent | T70 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The bodies at board size (“Show Board”), the overview; the look of lacquer and bronze in the battle and the menus: large enough, the board still easy to read | T63 |
| The overworld demo after the ground rules | The map in the editor (`world_demo.tscn`: painting grounds, moving things); whether the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| Further 3D models | Whether the dark models replace the paper figure; a swarm, a floating and a rooted monster as a model; turns, rushes, Cast and Charge natural and quick; the HP number enough without a name | T63, T79 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T86 | [The Inner World](todo/to-clarify/inner_world/T86-the-inner-world.md) | to-clarify | inner_world |
| T90 | [Ground, Zone and Landmark: Who Does What](todo/to-clarify/inner_world/T90-grounds-and-feng-shui.md) | to-clarify | inner_world |
| T92 | [Life in the Inner World](todo/to-clarify/inner_world/T92-life-in-the-inner-world.md) | to-clarify | inner_world |
| T93 | [Arrays and Their Zones](todo/to-clarify/inner_world/T93-arrays.md) | to-clarify | inner_world |
| T94 | [Crafts as Occupations](todo/to-clarify/inner_world/T94-crafts-as-occupations.md) | to-clarify | inner_world |
| T100 | [Variants of decorations](todo/to-clarify/inner_world/T100-variants-of-decorations.md) | to-clarify | inner_world |
| T108 | [What Sets Kin, Element and Own Skill Apart](todo/to-clarify/monsters/T108-what-sets-kin-element-and-own-skill-apart.md) | to-clarify | monsters |
| T109 | [Stats from the Stat Branch](todo/to-clarify/monsters/T109-stats-from-the-stat-branch.md) | to-clarify | monsters |
| T67 | [The Frame of a Collection That Lasts](todo/to-clarify/overworld/T67-the-frame-of-a-collection-that-lasts.md) | to-clarify | overworld |
| T84 | [The Legacy of the First Beast Master](todo/to-clarify/overworld/T84-the-legacy-of-the-first-beast-master.md) | to-clarify | overworld |
| T96 | [Progression and Economy](todo/to-clarify/project/T96-progression-and-economy.md) | to-clarify | project |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T83 | [The Board of Each Region](todo/waiting/battle/T83-the-board-of-each-region.md) | waiting | battle |
| T97 | [Catching With the Seal](todo/waiting/battle/T97-catching-with-the-seal.md) | waiting | battle |
| T87 | [Alchemy](todo/waiting/inner_world/T87-alchemy.md) | waiting | inner_world |
| T88 | [Smithing](todo/waiting/inner_world/T88-smithing.md) | waiting | inner_world |
| T91 | [Buildings of the Inner World](todo/waiting/inner_world/T91-buildings-of-the-inner-world.md) | waiting | inner_world |
| T98 | [Things that sit in the world](todo/waiting/inner_world/T98-things-sit-in-the-world.md) | waiting | inner_world |
| T107 | [Two Builds for a Monster with a Fitting Home](todo/waiting/inner_world/T107-two-builds-for-a-monster.md) | waiting | inner_world |
| T73 | [Ground Rules of the Overworld Look](todo/waiting/overworld/T73-ground-rules-of-the-overworld-look.md) | waiting | overworld |
| T74 | [Buildings of a Wuxia World](todo/waiting/overworld/T74-buildings-of-a-wuxia-world.md) | waiting | overworld |
| T85 | [The First Wild Battle](todo/waiting/overworld/T85-the-first-wild-battle.md) | waiting | overworld |
| T95 | [A Monster Tree for the Overworld](todo/waiting/overworld/T95-a-monster-tree-for-the-overworld.md) | waiting | overworld |
| T105 | [How a Room Is Shown](todo/waiting/overworld/T105-how-a-room-is-shown.md) | waiting | overworld |
| T63 | [The Look of the Screens and Figures](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T72 | [The Rebuild in a New Repository](todo/waiting/project/T72-the-rebuild-in-a-new-repository.md) | waiting | project |
| T89 | [Keys in the Settings](todo/waiting/project/T89-keys-in-the-settings.md) | waiting | project |
| T110 | [Tamer Skills From Round 2](todo/open/battle/T110-tamer-skills-from-round-2.md) | open | battle |
| T99 | [Things move in the world](todo/open/inner_world/T99-things-move-in-the-world.md) | open | inner_world |
| T101 | [The style of the world next to the monsters](todo/open/inner_world/T101-the-style-of-the-world-next-to-the-monsters.md) | open | inner_world |
| T104 | [Every picture in the pixel look](todo/open/inner_world/T104-every-picture-in-the-pixel-look.md) | open | inner_world |
| T79 | [Motion Baked into the Model Files](todo/open/monsters/T79-motion-baked-into-the-models.md) | open | monsters |
| T103 | [Balance the Progression Trees from the Gift Measurement](todo/open/monsters/T103-balance-trees-from-s071.md) | open | monsters |

Closed: T66, T68, T69, T71, T75–T78, T80–T82, T102, T106 ([todo/done/](todo/done/)).
<!-- tasks:end -->
