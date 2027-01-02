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

State of 2027-01-02 on `main`, pushed. **Uncommitted work of two stopped agents lies in the working tree (T133 steps 3 and 4); it is meant, keep it and finish it.** Read T133 first, then T131, T130 and T127, battle/battle.md, battle/monsters.md, inner_world/inner_world.md. The tag `fixpoint-2026-12-31` holds the state before the drawn tree.

- **Stopped mid-work on order of the user (T133):** (3) Farsighted and Stooping never on one card: `nx_marks.gd`, `test_marks.gd`, `test_drawn_tree.gd`; (4) “Signs on the board” in the battle help, drawn by the board's own code: `nx_board_2d.gd` (a large refactor under way), `battle_help.gd`, `nx_battle_screen.gd`, `test_strikes.gd`, `godot/README.md`. Neither has been compiled or tested as it stands. The last green commit is the one before this handover: gdUnit 262 of 262.
- **The rebuild on marks (T133) is built and committed:** everything that changes a skill is a mark; eight basic skills, three pots, start stats by species, body knots with a choice, the prices of 1 HP and 1 AP of the next turn, a Surge that waits longer. The rule files describe it. Not played, screens not seen (headless renders nothing on Windows).
- **The kit:** every row has one owner (`NxKit.OWNER`, no shared rows); throw is the Stone's, through the Spirit's; rationing holds without exceptions; Hardy (+1 HP) is the general passive in place of Flow Step; Pursuit follows the pushed.
- **Own pools and the test set:** 34 species have an own pool; the 32 of the test set (every Kin and Element four times; Tombgate and Duskviper out, Brinemaw, Ironmane, Mossback, Stormwillow, Gravecrawler, Razorcrow, Bloomwing in) are drawn in Random Battle. Species without an own pool have a fixed start. An own pool for every species is the aim.
- **Goal:** tactical 3 vs 3, two ways to win, 128 distinct monsters and the Void, lasting growth with the inner world.
- **Battle:** announce and push, 3 vs 3 on 7 × 7, no healing, auras or traps, loss with the last Statue, Statues as ghosts, growth never adds a rule to the battle. One exception of the kit is left, Usurp (T131).
- **The Qi Garden** (T132) built, not played. **The overworld waits.** No backward compatibility of saves.
- **Measured:** S092 was before the rebuild; the marks are not measured. The [kit review](analyses/2027-01-01-kit-capacity-and-diversity-review.md) is answered and built.
- **Next, in this order:**
  1. **Agent:** finish T133 steps 3 and 4 from the working tree (read the diff first), whole suite, commit.
  2. **User:** say when the series with the marks runs (ordered, put off by the user): stats that matter, mean rounds, marks, Kins and Elements out of 35–65 %, marks from the kit tried alongside; full CPU allowed.
  3. **User:** look at the screens of T133 and the new signs in the help; about ten Random Battles, half at rank 3 and half at rank 12 (T131, T127, T123); the inner world with the vein (T132).
  4. **Agent:** the 23 mark words of T133; own pools for more species (T131); the tamer for the new system, with the user.
- **Not looked through:** T74. T86, T90, T91, T93 and T107 still speak of arrays, zones and homes of 8 squares; T87 and T96 may refer to older progression; T130 and T131 still name points of the model before the marks.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

| Rank | Question | Recommendation (draft) | Task |
|---|---|---|---|
| 1 | Whether a negative home differs from a neutral one | it rests, without a yield, once there is an economy | T130 |
| 2 | Progression and economy: what the first quest is; amounts; what a Training Ground costs | once the Training Ground has a use again | T96 |
| 3 | Frame: the 16 parts of the milestones; skills for the overworld; what a piece of the legacy gives | the examples in the tasks | T67, T84 |
| 4 | Inner world: how decorations get variants | a key in the build mode, saved per thing | T100 |

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| The screens of the marks (tree of one of the 27 and one of the 102, Overview with a pool and a monster, Skill Kit, a battle card with three marks) | Whether they read at a glance, lines cut off, the last body knot with 3 entries | T133 |
| **Random Battle with the 27 monsters, about ten battles, half at rank 3 and half at rank 12** | Three notes a battle: could I answer, why did I win or lose, what was unclear? Is the whole tree read at a glance, does each choice feel like one, do two trees of one species play differently, do both ways win? | T123, T127, T113 |
| Statues as ghosts, in every battle | Whether Statue and Copy on one square can be read; whether the Copy on its own Statue is a trap | T123 |
| The screens of Random Battle | The short cards, skill marks, previews, help, arrows, Normal AI | T123 |
| The city (Overworld → a look, the path to the east) | Whether it feels like a great city; whether one finds the way by the grid, the canal and the arches; its size, whether streets are too wide or too empty; walking over the bridges, through gate and arches, onto the arena; the size of the halls against the houses; whether the houses repeat too much; whether it runs smoothly | T74, T73 |
| The previews of the other rooms | Whether each feels of a wuxia world; whether the pictures stay straight | T74 |
| The first new pictures in the inner world | Whether the look holds there too, whether a landmark of 2 × 2 fits a home | T101, T98, T104 |
| The inner world with the qi vein (main menu → Overworld → Inner World, `B` to build) | Is the vein read at a glance; does one keep moving things from about eight homes on; do finds make one want to go out | T132, T86 |
| Growing at home (E by a monster or the Heart) | Whether the ⌂ entries make one build for a goal; catching up; practice battles from the Heart | T91 |
| Catching with the Seal (Battle → Wild Monster) | The Seal button in the right panel: whether 1 square for one turn catches at all, whether a catch asks for more than a win, the wild side keeping off it | T97 |
| Keys in the settings (Settings → Keys) | Binding a key twice: whether the warning is seen and understood | T89 |
| A wild battle from the map (World → walk into a wild monster) | Whether the example team against one wild monster plays well, the way back to the map, a beaten monster gone | T85 |
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race; whether the faster monster simply wins; whether one loses without having acted; the small numbers; the traits that answer an announcement; whether Copies come back too fast; the tamer from round 2; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The four grounds of the board ([board.md](concept_art/board.md#ground)) | Whether each stays quiet under monsters, Flow and marks | T83 |
| Monsters at rank 12, each with one mastery | Whether the mastery changes how one plays the monster; which are too strong | T113 |
| Build 1 and 2 of a monster | Whether changing between them is worth a fitting home | T107 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The bodies at board size (“Show Board”), the overview; the look of lacquer and bronze in the battle and the menus: large enough, the board still easy to read | T63 |
| The overworld demo after the ground rules | The map in the editor (`world_demo.tscn`: painting grounds, moving things); whether the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
| Pictures of the buildings and rooms | Whether the street houses stand side by side, the landmarks impress, the rooms of training, workshops and trade feel of a wuxia world and their things belong together | T74 |
| The models of the nine new monsters | Which old files can go once they stand | T129 |
| Further 3D models | Whether the dark models replace the paper figure; a swarm, a floating and a rooted monster as a model; turns, rushes, Cast and Charge natural and quick; the HP number enough without a name | T63, T79 |

## Tasks

<!-- tasks:start -->
| ID | Task | Status | Epic |
|---|---|---|---|
| T90 | [Ground, Zone and Landmark: Who Does What](todo/to-clarify/inner_world/T90-grounds-and-feng-shui.md) | to-clarify | inner_world |
| T92 | [Life in the Inner World](todo/to-clarify/inner_world/T92-life-in-the-inner-world.md) | to-clarify | inner_world |
| T93 | [Arrays and Their Zones](todo/to-clarify/inner_world/T93-arrays.md) | to-clarify | inner_world |
| T100 | [Variants of decorations](todo/to-clarify/inner_world/T100-variants-of-decorations.md) | to-clarify | inner_world |
| T127 | [How a Monster Learns](todo/to-clarify/monsters/T127-how-a-monster-learns.md) | to-clarify | monsters |
| T130 | [Pools, Talent and Feng Shui of the Tree](todo/to-clarify/monsters/T130-pools-talent-and-feng-shui.md) | to-clarify | monsters |
| T67 | [The Frame of a Collection That Lasts](todo/to-clarify/overworld/T67-the-frame-of-a-collection-that-lasts.md) | to-clarify | overworld |
| T84 | [The Legacy of the First Beast Master](todo/to-clarify/overworld/T84-the-legacy-of-the-first-beast-master.md) | to-clarify | overworld |
| T96 | [Progression and Economy](todo/to-clarify/project/T96-progression-and-economy.md) | to-clarify | project |
| T131 | [The Skill Kit in the Game](todo/to-clarify/skills/T131-the-skill-kit-in-the-game.md) | to-clarify | skills |
| T70 | [The Statue Battle](todo/waiting/battle/T70-the-statue-battle.md) | waiting | battle |
| T83 | [The Board of Each Region](todo/waiting/battle/T83-the-board-of-each-region.md) | waiting | battle |
| T97 | [Catching With the Seal](todo/waiting/battle/T97-catching-with-the-seal.md) | waiting | battle |
| T123 | [The Battle as It Plays](todo/waiting/battle/T123-training-and-copy-hunting.md) | waiting | battle |
| T86 | [The Inner World](todo/waiting/inner_world/T86-the-inner-world.md) | waiting | inner_world |
| T87 | [Alchemy](todo/waiting/inner_world/T87-alchemy.md) | waiting | inner_world |
| T88 | [Smithing](todo/waiting/inner_world/T88-smithing.md) | waiting | inner_world |
| T91 | [Buildings of the Inner World](todo/waiting/inner_world/T91-buildings-of-the-inner-world.md) | waiting | inner_world |
| T94 | [Crafts as Occupations](todo/waiting/inner_world/T94-crafts-as-occupations.md) | waiting | inner_world |
| T98 | [Things that sit in the world](todo/waiting/inner_world/T98-things-sit-in-the-world.md) | waiting | inner_world |
| T107 | [Two Builds for a Monster with a Fitting Home](todo/waiting/inner_world/T107-two-builds-for-a-monster.md) | waiting | inner_world |
| T113 | [An Own Skill for Every Monster](todo/waiting/monsters/T113-an-own-skill-for-every-monster.md) | waiting | monsters |
| T129 | [Old Models of Replaced Monsters](todo/waiting/monsters/T129-old-models-of-replaced-monsters.md) | waiting | monsters |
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
| T132 | [The Qi Garden in the Inner World](todo/open/inner_world/T132-the-qi-garden-in-the-inner-world.md) | open | inner_world |
| T79 | [Motion Baked into the Model Files](todo/open/monsters/T79-motion-baked-into-the-models.md) | open | monsters |
| T111 | [Pictures and Models of the 65 New Monsters](todo/open/monsters/T111-pictures-and-models-of-the-64-new-monsters.md) | open | monsters |
| T121 | [The Shimmer Round the Arena](todo/open/overworld/T121-shimmer-round-the-arena.md) | open | overworld |
| T128 | [Groups of Monsters and Their Stories](todo/open/overworld/T128-groups-of-monsters-and-their-stories.md) | open | overworld |
| T133 | [Everything That Changes a Skill Is a Mark](todo/open/skills/T133-skill-changes-are-marks.md) | open | skills |

Closed: T66, T68, T69, T71, T75–T78, T80–T82, T102, T103, T106, T108–T110, T112, T114–T120, T122, T124–T126 ([todo/done/](todo/done/)).
<!-- tasks:end -->
