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

State of 2026-12-30. Work goes on in the main folder on the branch `statue-power`, by the user's wish; `main` stays untouched. The state before the rebuild is commit 56607b7; the rebuild lies in the two commits after it. Read T123 and T91 first, then battle/battle.md §2, battle/monsters.md §6 and inner_world/inner_world.md §5.

- **Goal:** simple tactical 3 vs 3, 2–4 rounds on average, two full ways to win, the same species playable in different ways, lasting progression with the inner world and feng shui.
- **Rebuilt** after an [independent review](analyses/2026-12-30-progression.md), whose recommendations the user took as a whole: four steps a stage, 16 ranks; natural growth by aptitude and one training plan for all; the third Minor specialises; a Kin Strike takes 1 Power from a Statue without a Copy (marked “!”); the home favours pools, extra trainings come from the Training Ground, monsters catch up at home, learned choices rest instead of being lost; practice battles from the Heart.
- **The AI:** Easy and Normal now make mistakes on purpose, Normal combines two skills instead of three; Hard is as it was.
- **Played:** the user has no chance against the AI, even on Normal; that was before the mistakes. Whether it was early or late, and to what the user loses, is not known. The pull of Thrash was not understood: it moves nobody from the square ahead.
- **Measured:** nothing of the rebuild. S085 and everything before it measured older rules.
- **Checked:** 233 gdUnit tests pass headless; the growth card, the overview and the way from the inner world into a practice battle and back run headless. The new growth card and overview have not been looked at in a window by an agent.
- **Save:** the inner world writes `inner_world_paths.cfg`; older files are read and stay. Old trainings are given back to be chosen anew.
- **Next, in this order:**
  1. **User:** let a new agent review the progression, with the prompt from the chat; its report goes to [analyses/](analyses/).
  2. **User:** play against Easy, then Normal, early (ranks 0 to 3) and late (12 to 15), grow a monster at home and spar with it; what to watch is in T123 and T91.
  3. **Agent:** measure the new rules, once the user orders it: hunter against Statue at every stage, then the four aptitudes against each other.
  4. **Agent:** adjust what review, play and measurement ask for; if the early ranks are lost to the first hit, try 2 Power at the start.
  5. **User:** decide on bringing `statue-power` into `main`. Later T96 for Qi, T113/T114 for species, T111 for art, T74/T73/T121 for the city.
- **Not looked through:** T74. T87, T96, T107, T113, T114, T116 and T120 may still refer to older progression.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Do Wail, Mite Bite and Leech Tide keep 1 announced damage instead of 2? | Leech Tide and Wail yes, they do more besides; look at Mite Bite | T123 |
| 2 | Thrash pulls nobody from the square ahead: another shape, and arrows for every pull in the preview? | a line of 2, after a look at Claw Grip; the arrows in any case | T123 |
| 3 | Skills: where the nodes go that fit no category well, and whether gaps of the Kins and Elements are closed | they stay where they are; the gaps stay until played | T120 |
| 4 | Progression and economy: whether the tamer and each monster get all the Qi of a battle or share it; what the first quest is; amounts; what a Training Ground costs | each all of it; 6 wood and 4 stone; the rest no draft yet | T96 |
| 5 | Inner world: what a fitting home gives, time, yield and arrays of parts, how breeding works, and the plain grounds (path, paving, gravel, garden grass), talked over together | ground the economy, zone the growth; arrays of parts with slots by grade; breeding by a Bonded array or the Kin's landmark | T90, T92, T93 |
| 6 | Crafts: what a sect's own craft offers beside the guild | a recipe or pattern the guild does not have, for a rank with the sect | T94 |
| 7 | Inner world: its name in the game | Inner World or Grotto Heaven | T86 |
| 8 | Frame: the 16 parts of the milestones; skills for the overworld | the examples in the task | T67 |
| 9 | Inner world: how decorations get variants | a key in the build mode, saved per thing | T100 |
| 10 | What does each legacy piece give? | Tamer growth, occasional travel techniques | T84 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| The new growth in Random Battle, setup and at home, early and late | Whether you go for a Copy of your own accord and follow up on the bare Statue; whether “!” is seen; whether 1 Power at the start is too hard; whether one aptitude is always best; whether the chosen role is reached | T123 |
| Points and slots on statue-power (Random Battle) | Hover, arrows, movement, immediate damage, Normal AI, both win paths, distinct presets, slots and feng shui, comebacks and length with two Statues to win | T122 |
| The two smithies (on the map, east along the path: Smithy, Guild Smithy) | Whether walls, furnace, fire and the two floors hold the chosen mood; the size of the room and of the furnaces; the tamer in it; whether things now sit in the room (one light, shadows); in the guild's: doors, stairs, the fade between rooms and storeys | T105 |
| Great city, east of the village | Scale, paving, kerbs, walls, landmarks, gate access, houses, main hall and walking routes | T74, T73 |
| The previews of the other rooms | Whether each feels of a wuxia world; whether the pictures stay straight | T74 |
| The first new pictures in the inner world | Whether the look holds there too, whether a landmark of 2 × 2 fits a home | T101, T98, T104 |
| The inner world, second build (Overworld → map, key I or pause menu) | What else is to change (the user has more, not yet named); laying land, painting grounds, arrays, homes with a monster | T86 |
| Growing at home (E by a monster or the Heart) | Whether you build for a goal or only because the card refuses something; whether favoured pools are felt; resting and returning choices when moving; catching up; practice battles from the Heart | T91 |
| Catching with the Seal (Battle → Wild Monster) | The Seal button in the right panel: whether 1 square for one turn catches at all, whether a catch asks for more than a win, the wild side keeping off it | T97 |
| Keys in the settings (Settings → Keys) | Changing a key, cancelling with the pause key, “Reset” | T89 |
| A wild battle from the map (World → walk into a wild monster) | Whether the example team against one wild monster plays well, the way back to the map, a beaten monster gone | T85 |
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; whether the faster monster simply wins; whether one loses without having acted; the small numbers; the traits that answer an announcement; whether Copies come back too fast; the tamer from round 2; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The four grounds of the board ([board.md](concept_art/board.md#ground)) | Whether each stays quiet under monsters, Flow and marks | T83 |
| All 129 species (Battle → Grow, T114 examples) | Kin plans, counters, distinct Elements, marks and Flow arrows, pushes versus damage, duration, fun and clarity | T114, T113 |
| Monsters at Immortal, each with one mastery (rank by “Monsters: …” in the setup) | Whether the mastery changes how one plays the monster; which are too strong | T116 |
| Build 1 and 2 of a monster | Whether changing between them is worth a fitting home | T107 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The bodies at board size (“Show Board”), the overview; the look of lacquer and bronze in the battle and the menus: large enough, the board still easy to read | T63 |
| The overworld demo after the ground rules | The map in the editor (`world_demo.tscn`: painting grounds, moving things); whether the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| Further 3D models | Whether the dark models replace the paper figure; a swarm, a floating and a rooted monster as a model; turns, rushes, Cast and Charge natural and quick; the HP number enough without a name | T63, T79 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T123 | [Natural Growth, Training and Hunting Copies](todo/to-clarify/battle/T123-training-and-copy-hunting.md) | to-clarify | battle |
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
| T122 | [Points and Slots, a Trial](todo/waiting/battle/T122-points-and-slots.md) | waiting | battle |
| T87 | [Alchemy](todo/waiting/inner_world/T87-alchemy.md) | waiting | inner_world |
| T88 | [Smithing](todo/waiting/inner_world/T88-smithing.md) | waiting | inner_world |
| T91 | [Buildings of the Inner World](todo/waiting/inner_world/T91-buildings-of-the-inner-world.md) | waiting | inner_world |
| T98 | [Things that sit in the world](todo/waiting/inner_world/T98-things-sit-in-the-world.md) | waiting | inner_world |
| T107 | [Two Builds for a Monster with a Fitting Home](todo/waiting/inner_world/T107-two-builds-for-a-monster.md) | waiting | inner_world |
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

Closed: T66, T68, T69, T71, T75–T78, T80–T82, T102, T103, T106, T108–T110, T112, T115, T117–T119 ([todo/done/](todo/done/)).
<!-- tasks:end -->
