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

Handover of 2026-12-27.

- **Read first:** [vision.md](vision.md). Priority: the battle and the two progressions. The rebuild in a new repository ([architecture.md](architecture.md)) comes once the overworld is designed and built in `godot/` (T72, T67).
- **The progression is an experiment, all of it working values** ([monsters.md](battle/monsters.md)): Kin is position, the Element brings the announced attack, **every one of the 129 monsters has an own skill of four kinds** with upgrades and masteries (T114, T113); stats are trained freely, two builds (T107, T109). Built after the review (T115, T116) and **neither measured nor played:** three prices, four stat branches, a fuller first stage; **one mastery for a monster,** the weak ones reworked; at home the first fitting thing opens a branch, the second takes 25 % off; one monster can be bound to the Heart. Three against three is the main battle. **The state before that was measured with the AI on 2026-12-27 (S076):** every monster wins 35 to 66 of 100 one against one; mean rounds 3.2 to 3.7 one against one, 3.9 to 4.6 three against three. Weak spots: HP and with it Brawler; Nourish. **No more measuring until the user asks for it.**
- **The rules are working values for the most part, open to change:** the game is being planned and worked through with the user piece by piece. After a review of the whole game the user settled how its parts feed each other (rows of 2026-12-27 in [decisions.md](decisions.md), Overworld): Qi, steps, breakthroughs, pills, a lost battle, the first quest, moving, talismans. Of it only moving in the inner world is built (T117).
- **The build:** setup, random battle, an AI battle, a show board, the overview, the overworld demo, the inner world ([godot/README.md](../godot/README.md)); one progression (`Growth`) for all; `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **The models** (T63, T75, T79): 41 species are 3D models (`look/figures/monsters/*.glb`, Git LFS). **Motion is made in the model file with Blender, Godot code for it is kept small** ([raw/README.md](../raw/README.md)). None played. Ironmane, Galehound, Bladetail, Boilcrab, Cinderwasps and Mirefang are rigged by hand and seen as still frames only.
- **The look of the screens:** lacquer and bronze everywhere (`UiTheme`); the pictures of the monsters come from `tools/portraits.gd`.
- **The look of the world (T101):** muted pixel art, style 1 (sage, olive, slate), camera at **60°**, working values; the user likes it on the map (`world_demo.tscn`, Overworld → a look). [pixel_style.md](concept_art/pixel_style.md).
- **Pictures (T104):** in the inner world plain blocks with names and plain grounds stand in (`overworld/placeholder.gd`); a picture put into the folder takes its place (`tools/picture_rules.gd`, `tools/picture_intake.gd`).
- **Rooms (T105, T74):** **two smithies stand in the game** (map, east along the path); **farther east a street, a square with the auction hall and a walled compound** stand to walk, closed (T74); the guild's has a store room, an upper storey and a grinding room as a test; smithy, alchemy workshop and reception hall have a chosen mood and a file with all parts as prompts ([rooms](concept_art/overworld/rooms/README.md)). Village, city and closed grounds differ ([overworld.md](concept_art/overworld.md#places)).
- **The inner world** (T86, T90, T91): growing is built there to try; battle and setup use the same growth. Crafts: [crafts.md](inner_world/crafts.md).
- **Raw files** lie in `raw/` beside `godot/` ([raw/README.md](../raw/README.md)); the originals of 11 models are still on the user's Windows machine (T79).
- **Next, in this order:**
  1. **User:** plays the new division three against three, the first 16 monsters to begin with (T114, T113), at Immortal for the masteries (T116); plays with two builds (T107); growing in the inner world (T91), T90 and T96 later.
  2. **Agent:** after the user has played, reworks the own skills and T109 by what the user says. Prompts for the 65 new monsters once it is clear they stay (T111).
  3. **Agent,** once T118 and T119 are decided and the user says so: a small circle to try growing in earnest: monsters of the inner world fight, a won battle gives Qi, Qi a step, a step SP (T91, T96).
  4. **User:** walks the street and the compound on the map and says what is off (T74, T73); makes further buildings and stalls ([outside.md](concept_art/overworld/buildings/outside.md), [stalls.md](concept_art/overworld/buildings/stalls.md)). **Agent:** builds them in.
  5. **Agent,** later: the grounds and landmarks of the inner world (T104, T86); the things inside the smithy, the alchemy workshop (T105): breadth before depth.
- **Not looked through:** T63, T67, T72 and T84.
- **Tests:** 150 cases, all pass, run on 2026-12-27, headless.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Battle: what a Copy may be safe from at once (damage, being moved, being held) | who takes no damage at the moment can always be moved | T119 |
| 2 | Battle: how Copies come: when a fallen one is replaced, and whether swarms start with 2 | 2 rounds after it fell, as it is; swarms yes, by Brood | T118 |
| 3 | Progression and economy: whether the tamer and each monster get all the Qi of a battle or share it; what the first quest is; amounts; what a Training Ground costs | each all of it; 6 wood and 4 stone; the rest no draft yet | T96 |
| 4 | Catching: the kinds of Seal and what each does | Paper, Jade, Golden, Heavenly; no stage, no second Seal | T97 |
| 5 | Inner world: what a fitting home gives, time, yield and arrays of parts, and the plain grounds (path, paving, gravel, garden grass), talked over together | ground the economy, zone the growth; arrays of parts with slots by grade | T90, T92, T93 |
| 6 | Crafts: what a sect's own craft offers beside the guild | a recipe or pattern the guild does not have, for a rank with the sect | T94 |
| 7 | Inner world: how breeding works | a Bonded array or the Kin's landmark; eggs in the pagoda | T92 |
| 8 | Inner world: its name in the game | Inner World or Grotto Heaven | T86 |
| 9 | Frame: the 16 parts of the milestones; skills for the overworld | the examples in the task | T67 |
| 10 | Inner world: how decorations get variants | a key in the build mode, saved per thing | T100 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| The two smithies (on the map, east along the path: Smithy, Guild Smithy) | Whether walls, furnace, fire and the two floors hold the chosen mood; the size of the room and of the furnaces; the tamer in it; whether things now sit in the room (one light, shadows); in the guild's: doors, stairs, the fade between rooms and storeys | T105 |
| The street, the square and the compound (Overworld → a look, along the path to the far east) | Whether the houses sit well wall to wall, their size against the tamer, the way through the gate, whether the main hall impresses | T74, T73 |
| The previews of the other rooms | Whether each feels of a wuxia world; whether the pictures stay straight | T74 |
| The first new pictures in the inner world | Whether the look holds there too, whether a landmark of 2 × 2 fits a home | T101, T98, T104 |
| The inner world, second build (Overworld → map, key I or pause menu) | What else is to change (the user has more, not yet named); laying land, painting grounds, arrays, homes with a monster | T86 |
| Growing in the inner world (key E beside a monster or the Heart; Buildings in the build view) | Whether everything is large enough; whether opening the branches by buildings makes one want to build or holds one up; whether 25 % off by the second thing is worth it; binding a monster to the Heart; whether the three prices are easy to picture; whether the wishes are fun or a chore; whether three are too many; moving buildings and monsters, making a home larger; whether a Lotus Pool for each monster is worth its land; whether the bond annoys | T91 |
| Catching with the Seal (Battle → Wild Monster) | The Seal button in the right panel: whether 1 square for one turn catches at all, whether a catch asks for more than a win, the wild side keeping off it | T97 |
| Keys in the settings (Settings → Keys) | Changing a key, cancelling with the pause key, “Reset” | T89 |
| A wild battle from the map (World → walk into a wild monster) | Whether the example team against one wild monster plays well, the way back to the map, a beaten monster gone | T85 |
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; whether the faster monster simply wins; whether one loses without having acted; the small numbers (HP 1 to 6); the traits that answer an announcement; Statue nodes against nodes for the Copies;  whether Copies come back too fast; the tamer from round 2; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The four grounds of the board ([board.md](concept_art/board.md#ground)) | Whether each stays quiet under monsters, Flow and marks | T83 |
| The new division, all 129 monsters; good to begin with (Battle → choose monster, “Grow”): Lancefin, Cragboar, Tombwarrior, Hookvine, Razorcrow, Thornback, Ashbloom, Sparkflies, Stoneward, Stormhorn, Magmascale, Mistray, Windwraith, Driftwisp, Leechtide, Raincrane | Whether each Kin has a plan one feels and can answer an attack; whether the attacks of the Elements are told apart, light marks and Flow arrows readable; whether damage at once makes pushing pointless; whether battles last 2 to 4 rounds; which own skills are fun, which are dull or not understood | T114, T113 |
| Monsters at Immortal, each with one mastery (rank by “Monsters: …” in the setup) | Whether the mastery changes how one plays the monster; which are too strong | T116 |
| The training of the stats | Whether everyone ends at the same Speed; whether 1 HP is a risk one likes; whether hastening and announcing in one turn is too cheap; Build 1 and 2 | T107, T109 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The bodies at board size (“Show Board”), the overview; the look of lacquer and bronze in the battle and the menus: large enough, the board still easy to read | T63 |
| The overworld demo after the ground rules | The map in the editor (`world_demo.tscn`: painting grounds, moving things); whether the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| Further 3D models | Whether the dark models replace the paper figure; a swarm, a floating and a rooted monster as a model; turns, rushes, Cast and Charge natural and quick; the HP number enough without a name | T63, T79 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T97 | [Catching With the Seal](todo/to-clarify/battle/T97-catching-with-the-seal.md) | to-clarify | battle |
| T118 | [How Copies Come](todo/to-clarify/battle/T118-how-copies-come.md) | to-clarify | battle |
| T119 | [What Protects a Copy](todo/to-clarify/battle/T119-what-protects-a-copy.md) | to-clarify | battle |
| T86 | [The Inner World](todo/to-clarify/inner_world/T86-the-inner-world.md) | to-clarify | inner_world |
| T90 | [Ground, Zone and Landmark: Who Does What](todo/to-clarify/inner_world/T90-grounds-and-feng-shui.md) | to-clarify | inner_world |
| T92 | [Life in the Inner World](todo/to-clarify/inner_world/T92-life-in-the-inner-world.md) | to-clarify | inner_world |
| T93 | [Arrays and Their Zones](todo/to-clarify/inner_world/T93-arrays.md) | to-clarify | inner_world |
| T94 | [Crafts as Occupations](todo/to-clarify/inner_world/T94-crafts-as-occupations.md) | to-clarify | inner_world |
| T100 | [Variants of decorations](todo/to-clarify/inner_world/T100-variants-of-decorations.md) | to-clarify | inner_world |
| T67 | [The Frame of a Collection That Lasts](todo/to-clarify/overworld/T67-the-frame-of-a-collection-that-lasts.md) | to-clarify | overworld |
| T84 | [The Legacy of the First Beast Master](todo/to-clarify/overworld/T84-the-legacy-of-the-first-beast-master.md) | to-clarify | overworld |
| T96 | [Progression and Economy](todo/to-clarify/project/T96-progression-and-economy.md) | to-clarify | project |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T83 | [The Board of Each Region](todo/waiting/battle/T83-the-board-of-each-region.md) | waiting | battle |
| T87 | [Alchemy](todo/waiting/inner_world/T87-alchemy.md) | waiting | inner_world |
| T88 | [Smithing](todo/waiting/inner_world/T88-smithing.md) | waiting | inner_world |
| T91 | [Buildings of the Inner World](todo/waiting/inner_world/T91-buildings-of-the-inner-world.md) | waiting | inner_world |
| T98 | [Things that sit in the world](todo/waiting/inner_world/T98-things-sit-in-the-world.md) | waiting | inner_world |
| T107 | [Two Builds for a Monster with a Fitting Home](todo/waiting/inner_world/T107-two-builds-for-a-monster.md) | waiting | inner_world |
| T109 | [Stats from the Stat Branch](todo/waiting/monsters/T109-stats-from-the-stat-branch.md) | waiting | monsters |
| T113 | [An Own Skill for Every Monster](todo/waiting/monsters/T113-an-own-skill-for-every-monster.md) | waiting | monsters |
| T114 | [First State of the New Division, to Play](todo/waiting/monsters/T114-first-state-of-the-new-division.md) | waiting | monsters |
| T116 | [Masteries, and What Opens a Branch at Home](todo/waiting/monsters/T116-masteries-and-what-opens-a-branch.md) | waiting | monsters |
| T73 | [Ground Rules of the Overworld Look](todo/waiting/overworld/T73-ground-rules-of-the-overworld-look.md) | waiting | overworld |
| T74 | [Buildings of a Wuxia World](todo/waiting/overworld/T74-buildings-of-a-wuxia-world.md) | waiting | overworld |
| T85 | [The First Wild Battle](todo/waiting/overworld/T85-the-first-wild-battle.md) | waiting | overworld |
| T95 | [A Monster Tree for the Overworld](todo/waiting/overworld/T95-a-monster-tree-for-the-overworld.md) | waiting | overworld |
| T105 | [How a Room Is Shown](todo/waiting/overworld/T105-how-a-room-is-shown.md) | waiting | overworld |
| T63 | [The Look of the Screens and Figures](todo/waiting/project/T63-the-look-ink-on-paper.md) | waiting | project |
| T72 | [The Rebuild in a New Repository](todo/waiting/project/T72-the-rebuild-in-a-new-repository.md) | waiting | project |
| T89 | [Keys in the Settings](todo/waiting/project/T89-keys-in-the-settings.md) | waiting | project |
| T99 | [Things move in the world](todo/open/inner_world/T99-things-move-in-the-world.md) | open | inner_world |
| T101 | [The style of the world next to the monsters](todo/open/inner_world/T101-the-style-of-the-world-next-to-the-monsters.md) | open | inner_world |
| T104 | [Every picture in the pixel look](todo/open/inner_world/T104-every-picture-in-the-pixel-look.md) | open | inner_world |
| T79 | [Motion Baked into the Model Files](todo/open/monsters/T79-motion-baked-into-the-models.md) | open | monsters |
| T111 | [Pictures and Models of the 65 New Monsters](todo/open/monsters/T111-pictures-and-models-of-the-64-new-monsters.md) | open | monsters |

Closed: T66, T68, T69, T71, T75–T78, T80–T82, T102, T103, T106, T108, T110, T112, T115, T117 ([todo/done/](todo/done/)).
<!-- tasks:end -->
