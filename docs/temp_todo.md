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

Handover of 2026-12-29, branch `statue-power` (its own worktree `../road_of_the_beasts_statue_power`). `main` holds the battle before the trial; another session works there on the overworld with uncommitted changes, which are not to be touched.

- **Read first:** [vision.md](vision.md), then T122. Priority: the battle and the two progressions. The rebuild in a new repository ([architecture.md](architecture.md)) comes after the overworld (T72, T67).
- **At hand: the trial “Points and slots”** (T122): the Power of a Statue in place of hits, one Copy for each Statue, Movement new in every turn, a Speed for each species, damage at once of 1; a monster grows by 4 points and 4 slots (6 at most) filled from four small pools; the home offers the pools, very good feng shui a fifth slot. An earlier form with three bodies and 16 rises was turned down by the user: too full a board, no choice left. Built in all parts, checked by rule tests, measured once, not played.
- **Measured (S080), indications:** three against three takes 5.2 rounds with 3 Power (28 battles, 0 under 3, 11 over 5; the aim is 2 to 4), 3.8 with 2 Power (26 battles, 2 under 3, 0 over 5), but then striking Statues gains; with 3 both ways are level. Cragboar and Dustvulture have one far better way; one against one with the same monster acting first is a drawback. **No more measuring until the user asks for it.**
- **The monsters:** 129 with own skills (T113, T114); 12 have two ways written down, and random battles draw from these.
- **The overworld and the inner world:** how the parts feed each other is settled as working values ([overworld.md](overworld/overworld.md)); of it only moving in the inner world is built. The first great city stands on the map; what of it is open: T74, T105, T121. Look: muted pixel art at 60° (T101), placeholders until a picture comes (T104).
- **Models** (T63, T75, T79): 41 species, motion made in Blender ([raw/README.md](../raw/README.md)); the originals of 11 are on the user's Windows machine.
- **Next, in this order:**
  1. **User:** plays the trial (T122): Random Battle, then one monster in both its ways; says whether the board is easy to read, the ways feel different and four slots are a good decision.
  2. **Agent:** reworks what the user says; with it drafts for the length of the battles (3 or 2 Power, or another way) and for the weaker ways of Cragboar and Dustvulture.
  3. **User:** decides whether the branch goes into `main`, whole or in parts. **Agent:** then the clean-up named in T122.
  4. **User:** then the own skills (T114, T113) and growing in the inner world (T91).
  5. **Agent,** once the user says so: a small circle to try growing in earnest: a won battle gives Qi, Qi a step, a step a point or a slot (T91, T96); prompts for the 65 new monsters once they stay (T111).
  6. **User:** walks the great city and says what is off (T74, T73). **Agent:** places the pictures still missing, builds the shimmer of the arena (T121).
- **Not looked through:** T63, T67, T72 and T84; T87, T91, T96, T107, T113, T114, T116 and T120 still speak of skill points, branches or masteries of the growth before the trial.
- **Tests:** 158 cases, all pass, run on 2026-12-29, headless.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Skills: where the nodes go that fit no category well, and whether gaps of the Kins and Elements are closed | they stay where they are; the gaps stay until played | T120 |
| 2 | Progression and economy: whether the tamer and each monster get all the Qi of a battle or share it; what the first quest is; amounts; what a Training Ground costs | each all of it; 6 wood and 4 stone; the rest no draft yet | T96 |
| 3 | Inner world: what a fitting home gives, time, yield and arrays of parts, and the plain grounds (path, paving, gravel, garden grass), talked over together | ground the economy, zone the growth; arrays of parts with slots by grade | T90, T92, T93 |
| 4 | Crafts: what a sect's own craft offers beside the guild | a recipe or pattern the guild does not have, for a rank with the sect | T94 |
| 5 | Inner world: how breeding works | a Bonded array or the Kin's landmark; eggs in the pagoda | T92 |
| 6 | Inner world: its name in the game | Inner World or Grotto Heaven | T86 |
| 7 | Frame: the 16 parts of the milestones; skills for the overworld | the examples in the task | T67 |
| 8 | Inner world: how decorations get variants | a key in the build mode, saved per thing | T100 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| The two smithies (on the map, east along the path: Smithy, Guild Smithy) | Whether walls, furnace, fire and the two floors hold the chosen mood; the size of the room and of the furnaces; the tamer in it; whether things now sit in the room (one light, shadows); in the guild's: doors, stairs, the fade between rooms and storeys | T105 |
| The great city (Overworld → a look, along the path to the east; from the street south to the market square and the city gate) | Whether it feels like a great city; the paving and its kerb; the city wall with its bastions; the size of statue, pagoda, wall and booths; walking through the city gate; whether the way in from the west should close, so that one enters by the gate; whether the houses sit well wall to wall, their size against the tamer, the way through the gate, whether the main hall impresses | T74, T73 |
| The previews of the other rooms | Whether each feels of a wuxia world; whether the pictures stay straight | T74 |
| The first new pictures in the inner world | Whether the look holds there too, whether a landmark of 2 × 2 fits a home | T101, T98, T104 |
| The inner world, second build (Overworld → map, key I or pause menu) | What else is to change (the user has more, not yet named); laying land, painting grounds, arrays, homes with a monster | T86 |
| Growing in the inner world (key E beside a monster or the Heart; Buildings in the build view) | Whether everything is large enough; whether opening the branches by buildings makes one want to build or holds one up; binding a monster to the Heart; whether the wishes are fun or a chore; whether three are too many; moving buildings and monsters, making a home larger; whether a Lotus Pool for each monster is worth its land; whether the bond annoys | T91 |
| Catching with the Seal (Battle → Wild Monster) | The Seal button in the right panel: whether 1 square for one turn catches at all, whether a catch asks for more than a win, the wild side keeping off it | T97 |
| Keys in the settings (Settings → Keys) | Changing a key, cancelling with the pause key, “Reset” | T89 |
| A wild battle from the map (World → walk into a wild monster) | Whether the example team against one wild monster plays well, the way back to the map, a beaten monster gone | T85 |
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; whether the faster monster simply wins; whether one loses without having acted; the small numbers; the traits that answer an announcement; whether Copies come back too fast; the tamer from round 2; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The four grounds of the board ([board.md](concept_art/board.md#ground)) | Whether each stays quiet under monsters, Flow and marks | T83 |
| The new division, all 129 monsters; good to begin with (Battle → choose monster, “Grow”): Lancefin, Cragboar, Tombwarrior, Hookvine, Razorcrow, Thornback, Ashbloom, Sparkflies, Stoneward, Stormhorn, Magmascale, Mistray, Windwraith, Driftwisp, Leechtide, Raincrane | Whether each Kin has a plan one feels and can answer an attack; whether the attacks of the Elements are told apart, light marks and Flow arrows readable; whether damage at once makes pushing pointless; whether battles last 2 to 4 rounds; which own skills are fun, which are dull or not understood | T114, T113 |
| The trial “Points and slots” (branch `statue-power`; Random Battle; Battle, three against three, with the two ways of a monster; once with “Two fallen Statues end it”) | Whether the board is easy to read; whether hunting Statues and hunting Copies both win; whether the two ways of one monster feel different; whether filling four slots is a decision one enjoys; whether the one behind can still turn a battle; whether battles are too long; whether very good feng shui is worth the trouble for a slot | T122 |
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
