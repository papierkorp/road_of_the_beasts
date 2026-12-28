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

Handover of 2026-12-28.

- **Read first:** [vision.md](vision.md). Priority: the battle and the two progressions. The rebuild in a new repository ([architecture.md](architecture.md)) comes after the overworld (T72, T67).
- **At hand:** battle and progression are to stand in a first form (the user); the kinds of Seal wait (T97). Every monster starts alike with 1 Copy; two nodes of its own branch make it a Loner, a Pair or a Flock (T118): built, not played. The measuring of S078 was stopped by the user; the Pair is too weak late three against three, a new second node for it is proposed (question 1). All nodes have a category, the tamer by itself (T120).
- **The progression** ([monsters.md](battle/monsters.md)) is an experiment of working values, not played since its rework: 129 monsters with own skills (T113, T114), one mastery each (T116), free training (T109), two builds (T107). Lately built: who takes no damage can always be moved; no own mastery takes the place of Unbroken Stone; the tamer's card in parts. **No more measuring until the user asks for it.**
- **How the parts feed each other** (Qi, steps, breakthroughs, pills, a lost battle, the first quest) is settled as working values ([overworld.md](overworld/overworld.md)); of it only moving in the inner world is built.
- **The build:** [godot/README.md](../godot/README.md); one progression (`Growth`) for all; measuring with `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **Looks:** screens in lacquer and bronze (`UiTheme`); the world in muted pixel art at 60° (T101, [pixel_style.md](concept_art/pixel_style.md)); placeholders until a picture comes (T104); a first great city stands on the map: paved streets, market, halls, compound, city wall with gate and towers, the statue on a terrace (T74, T105); pictures of quest hall, scripture pavilion and arena are in but not placed; bench, barrels, crates and well stand on the market square, lantern not placed (T74, T121).
- **Models** (T63, T75, T79): 41 species, motion made in Blender ([raw/README.md](../raw/README.md)); the originals of 11 are on the user's Windows machine.
- **Next, in this order:**
  1. **User:** answers the first three questions below (T118, T120).
  2. **User:** plays the nodes for the Copies (T118), then the new division three against three (T114, T113), at Immortal for the masteries (T116); two builds (T107); growing in the inner world (T91).
  3. **Agent:** builds the second node of a Pair as decided (T118); reworks own skills and T109 by what the user says; prompts for the 65 new monsters once they stay (T111).
  4. **Agent,** once the user says so: a small circle to try growing in earnest: monsters of the inner world fight, a won battle gives Qi, Qi a step, a step SP (T91, T96).
  5. **User:** walks the great city and says what is off, now with towers, piers and the terrace of the statue (T74, T73); then says where quest hall, scripture pavilion and arena stand (or leaves it to the agent) and whether the turned lantern and well are made again. **Agent:** places them, builds the shimmer of the arena (T121), after that the village.
  6. **Agent,** later: grounds and landmarks of the inner world (T104, T86); the things inside the smithy, the alchemy workshop (T105).
- **Not looked through:** T63, T67, T72 and T84.
- **Tests:** 159 cases, all pass, run on 2026-12-28, headless.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Battle: what the second node of a Pair is, which falls behind late three against three | “the second Copy comes in round 2”, in place of 1 AP side by side | T118 |
| 2 | Battle: whether 15 Pairs keep their own mastery for one more Copy, now that a third Copy is what a Flock has as a node | keep them until played | T118 |
| 3 | Skills: where the nodes go that fit no category well, and whether gaps of the Kins and Elements are closed | they stay where they are; the gaps stay until played | T120 |
| 4 | Progression and economy: whether the tamer and each monster get all the Qi of a battle or share it; what the first quest is; amounts; what a Training Ground costs | each all of it; 6 wood and 4 stone; the rest no draft yet | T96 |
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
| The great city (Overworld → a look, along the path to the east; from the street south to the market square and the city gate) | Whether it feels like a great city; the paving and its kerb; the city wall with its bastions; the size of statue, pagoda, wall and booths; walking through the city gate; whether the way in from the west should close, so that one enters by the gate; whether the houses sit well wall to wall, their size against the tamer, the way through the gate, whether the main hall impresses | T74, T73 |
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
| The nodes for the Copies in a monster's own branch: Loner (Riverclaw, Lavagolem, Quarrybear, Abysskraken …), Pair (Lancefin, Tombwarrior …), Flock (every Swarm, Razorcrow, Duskbat, Gloomcap) | Whether each feels its own once the first node is learned; whether Second Copy is bought without thinking; whether one tries to set a Pair side by side; whether 3 Copies fill the board | T118 |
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
| T118 | [How Copies Come](todo/to-clarify/battle/T118-how-copies-come.md) | to-clarify | battle |
| T86 | [The Inner World](todo/to-clarify/inner_world/T86-the-inner-world.md) | to-clarify | inner_world |
| T90 | [Ground, Zone and Landmark: Who Does What](todo/to-clarify/inner_world/T90-grounds-and-feng-shui.md) | to-clarify | inner_world |
| T92 | [Life in the Inner World](todo/to-clarify/inner_world/T92-life-in-the-inner-world.md) | to-clarify | inner_world |
| T93 | [Arrays and Their Zones](todo/to-clarify/inner_world/T93-arrays.md) | to-clarify | inner_world |
| T94 | [Crafts as Occupations](todo/to-clarify/inner_world/T94-crafts-as-occupations.md) | to-clarify | inner_world |
| T100 | [Variants of decorations](todo/to-clarify/inner_world/T100-variants-of-decorations.md) | to-clarify | inner_world |
| T67 | [The Frame of a Collection That Lasts](todo/to-clarify/overworld/T67-the-frame-of-a-collection-that-lasts.md) | to-clarify | overworld |
| T84 | [The Legacy of the First Beast Master](todo/to-clarify/overworld/T84-the-legacy-of-the-first-beast-master.md) | to-clarify | overworld |
| T96 | [Progression and Economy](todo/to-clarify/project/T96-progression-and-economy.md) | to-clarify | project |
| T120 | [Categories of the Nodes](todo/to-clarify/skills/T120-categories-of-the-nodes.md) | to-clarify | skills |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T83 | [The Board of Each Region](todo/waiting/battle/T83-the-board-of-each-region.md) | waiting | battle |
| T97 | [Catching With the Seal](todo/waiting/battle/T97-catching-with-the-seal.md) | waiting | battle |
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
| T121 | [The Shimmer Round the Arena](todo/open/overworld/T121-shimmer-round-the-arena.md) | open | overworld |

Closed: T66, T68, T69, T71, T75–T78, T80–T82, T102, T103, T106, T108, T110, T112, T115, T117, T119 ([todo/done/](todo/done/)).
<!-- tasks:end -->
