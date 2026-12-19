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

Handover of 2026-12-19, after the ground rules of the overworld, free walking, the switch of looks, the buildings of a wuxia world and a test of the style.

- **Decided 2026-12-16 and 17:** the rules of battle, monsters and tamer are settled and the specification of a rebuild, the numbers stay working values; the rule files lie in `docs/battle/` and `docs/overworld/`; the game is rebuilt in a new repository the user creates, by [architecture.md](architecture.md), once the overworld is designed and built in `godot/` (T72, T67).
- **Read first:** [vision.md](vision.md). **One battle:** Statues and Copies ([battle.md](battle/battle.md)); one against one is the main battle and shall take 2 to 4 rounds. The priority is the battle and the two progressions, without regard to the overworld.
- **The rework, all of it a draft** (T70, “To confirm”; [monsters.md](battle/monsters.md)): numbers as they act, start stats with HP and Tempo adding up to 6, a blueprint of one point per stage, a mastery choice at the end of every branch, a third skill for every Kin and Element, new own masteries, stronger Kin passives. **64 monsters** are built (one per pair of Kin and Element), the 53 new ones drafts of the agent, not measured and not played.
- **Measured** ([S065 to S070](simulation_log.md)), AI only: one against one takes 2.6 to 2.9 rounds, 55 to 69 of 100 battles end in round 2 (2.85 rounds, 494 of 900 under 3, 37 over 5 at Immortal 1); with tamers 73 to 77 of 100. The side that moves first wins about 70 of 100 even battles; slow species stay behind; the Bulwark branch and the Sturdy blueprint are the weak ones. These are indications, not approvals.
- **The build:** the setup, a battle drawn at random, a battle the AI plays alone, a show board, the overview with the rule sheet ([godot/README.md](../godot/README.md)); `tools/sim.gd` ([tools/README.md](../godot/tools/README.md#measuring-series)).
- **Trial of the look** (T63): 18 species are in the game as rigged 3D models (`assets/monster/*.glb`), made with SeaArt and Tripo; ink on paper stays decided until the user judges it. New: Mistray, Silkbrood, Gravecrawler, Drownlily, Kilnguard. Repaired by the agent: the Silkbrood's turn (so it faces +z), the white patches of the Gravecrawler, the Kilnguard's turn, skin weights and torn triangles at the arms. **Drownlily and Kilnguard have no Tripo clips:** their rigs are custom or could not be retargeted, so the agent built `Idle`, `Walk`, `Attack`, `Hit` and `Death` by hand; first drafts, checked by numbers only, not seen in the game. Open: the Gravecrawler's riders move with the body's wave instead of on their own (re-rig with bones for the riders, or a smaller wave); whether the Silkbrood now faces the way it walks.
- **Overworld demo** (all of it a trial, nothing in it settled; T73): ground rules 1–13 on trial ([concept_art/overworld.md](concept_art/overworld.md#ground-rules)): 2D world with 3D figures, one oblique view at 45°, the tamer about 1 square high, monsters in four sizes, free movement (a thing stops only its base, inside as outside), steps 1 square high, light from the upper left, outlines through houses and trees, rooms as outside, a xianxia and wuxia world and not Japan. **The map is laid out in the editor** (`world_demo.tscn`: a TileMapLayer for the grounds, one for the style of each square, ReferenceRects for rises, a node per thing, markers; [godot/README.md](../godot/README.md)), as three like blocks side by side: the game's pictures, Day, Dark. `world_look` (L, Shift + L back) steps through 7 ways of setting the figures apart: as they are, the light of the world, an ink line, a stronger shadow, a pale rim, ink line with pale rim, all four. The mountains are off the map. The houses of the demo are stand-ins, not kept.
- **The style of the world pictures:** the present ones are softer and more colourful than the monsters. **Day and Dark are two candidate styles for the whole world, not times of day:** there is no day and night; the test finds which style the world gets. A test set (grass, path, water, tree, bush, rock, a townhouse) in two variants, Day and Dark, is written ([style_test.md](concept_art/overworld/style_test.md)); the user makes them and picks one of several pictures each. Grass, path and tree of both lie in `godot/assets/overworld/day/` and `dark/` and stand on the map beside the pictures of the game (the grasses are one quarter repeated four times, so a patch recurs every square; the ruts of the paths run left to right, also where a path runs up and down).
- **Prompts:** one folder per region (`outside.md`, `interior.md`) and `overworld/buildings/` (T74): street houses wall to wall, alchemist, smithy, stalls, auction hall, trading house, training hall, compound, main hall, city gate, pagoda, colossal statue; rooms of training, workshops and trade; the meadow dwelling with rugs and dividers. All untried and in the bright style sentence, to be set to the chosen style.
- **Next, in this order:**
  1. **User:** makes the rest of the test sets Day and Dark (water, bush, rock, townhouse; [style_test.md](concept_art/overworld/style_test.md)); **Agent:** judges which of each batch fits, cuts them out, puts them in `godot/assets/overworld/day/` and `dark/` and sets them on the map (T73, “To do”).
  2. **User:** chooses the style and the way the figures are set apart; **Agent:** sets the style sentence of every prompt to it.
  3. **User:** makes buildings and rooms (T74); plays one against one (“Waiting for the User”); looks at the new models and their clips.
- **Not checked by anyone:** the reworked content by hand; the battle on a phone; the overworld demo played (screenshots and probes only).
- **Tests:** 32 cases, 0 failures, run on 2026-12-19 after Shift + L. Headless checks only.

## Open Questions for the User

Only what can be decided today without a test. Every recommendation is a draft.

None: nothing can be decided today without playing or looking.

## Waiting for the User

| Event | What to watch | Tasks |
|---|---|---|
| Battles (Battle, Random Battle, Auto Battle) | Whether an announced attack on a Statue can be answered or it is a race, and whether the faster monster simply wins; the smaller numbers (HP 2 to 5, damage 1 to 4); own skills that hold, leave Blocks or Currents or give AP; the traits that answer an announcement (Kindle, Splinter, Retaliation, Last Call, Wrath); the price of Statue nodes against nodes for the Copies; the mastery choices of the stat and the special branch; the third skills; whether Copies come back too fast; the tamer skills on Copies, Quick Hand; the edge from round 6; whether Statues and Copies can be told apart at a glance | T70 |
| The new repository | After the overworld is designed and built in `godot/` (T67): the user creates it and names its path; the agent then builds the rebuild in it | T72 |
| A look through the screens, PC and phone | The paper figure of the Cragboar in a battle; the bodies at board size, the colours of the board (“Show Board”), the overview | T63 |
| The overworld demo after the ground rules | The three styles side by side beside the monsters, and the ways of setting the figures apart (`world_look`, L), to choose one; the map in the editor (`world_demo.tscn`: painting grounds and styles, moving things); whether the 45° view (and the views of things with a direction, rule 12, once their pictures are in), the tamer at 1 square, the four sizes of monsters, free walking and the outlines behind houses hold; free walking round the base of things, inside and out; the table of sizes | T73 |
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
