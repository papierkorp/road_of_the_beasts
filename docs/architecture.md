# Architecture of the Rebuild

How the game is built anew in its own repository: modules, data, interfaces, folders, tests and what comes over from `godot/`.

- **This file owns** the structure of the code. The rules stand in [battle/battle.md](battle/battle.md), [battle/monsters.md](battle/monsters.md) and [battle/tamer.md](battle/tamer.md), the frame in [vision.md](vision.md); the code follows them and this file says where each rule lives.
- **Status:** decided as the plan of the rebuild (T72); the rebuild begins once the overworld is designed and built in `godot/`.
- **Engine:** Godot 4.7, GDScript, typed throughout. Offline, single player, PC first.

---

## 1. Principles

1. **One folder per system, dependencies one way:** `app → overworld → progression → battle`, with `look` beside them, on which all may build. A folder holds everything of its system (scripts, scenes, pictures, models) and could be taken into another project with the folders it names. **The battle is told everything it uses:** it defines what a fighter, a tamer and a setup look like (`BattleSetup`), takes them finished and hands back only a result; it does not know how a fighter grew, and no overworld, save or menu. Each of the folders starts on its own scene. A test checks every border (`tests/test_borders.gd`).
   **There is one progression** for monsters and the tamer: the battle uses what it builds, the overworld changes a monster only through it; the inner world only says what helps a monster, the price and the bond are reckoned in `progression`.
2. **The rules know no view.** The battle is plain data and code without Nodes: it runs headless, in tests, in the AI and in `sim`.
3. **One definition of each thing.** Each species, skill, branch and tamer skill is one Resource in `data/`, and nothing holds a second copy.
4. **Typed data, not dictionaries.** Cards, nodes, upgrades and events are classes with typed fields; ids are `StringName`, each set listed once ([§3](#3-content-progressiondefinitions)).
5. **One rule, one place.** Each section of the rule files maps to one file of the battle ([§5](#5-battle)). A new kind of skill is one handler, not a branch in a long `match`.
6. **Deterministic.** A seeded `RandomNumberGenerator` is passed in, only for spawning a monster and drawing a board; the battle rolls nothing.
7. **Nothing left over.** What nothing uses is deleted; test switches live in tools and tests.

## 2. Folders

```
project/
  project.godot           Input Map: every key and button is an action
  app/                    the autoloads (settings, phone layout, the save), the start scene and the flow between scenes
  battle/                 the battle, complete in itself
    rules/                the state, the rules and the words of a card: no Node, no view
    ai/                   the opponent, on the public API of the rules
    board/ screen/        the board and the screen: read the state, send actions
    battle_setup.gd       everything a battle is told, and the only way into it
  progression/            monsters, elements, trees, the tamer: used in battle, changed in the overworld
    data/                 one folder per kind: monsters/ skills/ branches/ tamer_skills/
    definitions/          the classes of the data, every set of ids and the registry that loads them
    growth/               the records, skill points and prices, the draw, the builder of a fighter
    screens/              card/ (where nodes are learned), setup/, overview/
  overworld/              world/ map/ player/ interior/ inner_world/ and the crafts, each with its pictures
  look/                   figures/ (bodies, models and pictures of every monster), effects/, ui/ (theme, pause menu)
  tests/                  gdUnit4: battle/, progression/, overworld/, content/ and the borders between the folders
  tools/                  headless tools: sim, tasks, portraits, the converter (until it has run)
raw/                      beside the project: originals of the models, Blender scripts, pictures as they were sent
docs/
.gitattributes            pictures, models and sounds in Git LFS, for the whole repository
```

`look` and `battle` build on nothing but `look`; `progression` builds on `battle`, for the shape of a fighter; `overworld` on `progression`, never on `battle`; `app` wires the rest together. A picture or model lies in the folder of the system that shows it.

## 3. Content (progression/definitions/)

The definitions, loaded once from `data/` by a registry and checked there.

| Class | What it holds |
|---|---|
| `MonsterDef` | id, name, `kin`, `element`, its own skill, its two own masteries, a `LookDef` |
| `LookDef` | the look alone: body, colour, model, paper figure, what its model strikes with. No rule reads it |
| `SkillDef` | id, name, `kind`, cost, damage, push (below 0 a pull), shape, reach, hits to a Statue, `also`, what terrain it lays, up to three `UpgradeDef` |
| `UpgradeDef` | name, `effect`, value |
| `BranchDef` | a Kin, an Element, a stat branch, the Statue paths or the special pool: its kind and its nodes |
| `NodeDef` | id, name, tier, `needs`, `effect`, target, value, price in skill points, whether it is a mastery, the branches it shuts out |
| `TamerSkillDef` | id, name, kind, the stage that opens it, its values; its upgrades are `NodeDef` of the tamer branch |
| `Content` | the registry: `species(id)`, `skill(id)`, `branch(id)`, `tamer_skill(id)`, lists of ids, `problems()` |

- **The nodes of a Kin and an Element** are still made from their fields by the rule of the branches ([monsters.md §4](battle/monsters.md#4-the-rule-of-the-branches)), in one function of `definitions/`, not written into the data.
- **Ids** (`definitions/ids.gd`; those a card is written in belong to the battle): the skill kinds of [battle.md §5](battle/battle.md#5-skills) (`strike`, `announced`, `rush`, `announced_rush`, `terrain`, `throw`, `drive`, `drag`, `join`, `swap`, `leap`, `turn`, `hold`, `break_off`, `self`), the effects of nodes and upgrades, the traits, the shapes, the Statue paths, the tamer kinds. The data names them as `StringName`, readable in a `.tres`; `Content.problems()` reports any id not listed. The names of the code are those of the rule files: “announced”, not “surge”.
- **Read-only in play:** Godot keeps one instance of a loaded Resource, so a change to a loaded `MonsterDef` would change it for everyone; what changes in play lives in a record ([§4](#4-progression-progression)). The registry loads a folder with `ResourceLoader.list_directory`, which works in an exported build too.
- **Texts** of skills, nodes and traits (card, overview) come from one file, `definitions/texts.gd`, never from the rules.
- **Export fields:** never an array literal as the default of a packed array type ([godot/README.md](../godot/README.md#adding-content)); a test checks every class.

## 4. Progression (progression/)

The single monster and the tamer as the save keeps them, and the builder that turns them into what fights.

**Three kinds of data, never mixed:** a definition (`res://data/`, read-only), a record (a Resource in the save, changed in play), a fighter (`RefCounted`, built for one battle and thrown away). The same holds for the tamer: `TamerSkillDef`, `TamerRecord`, `TamerLoadout`.

| Class | What it holds |
|---|---|
| `MonsterRecord` | species id; what it drew at spawn (talent, stat branch, special nodes); its rank; the nodes taken, its mastery; what each branch is bound to; whether it is bound to the Heart; the skills it carries |
| `TamerRecord` | its rank; the skills learned and carried; the upgrades and passives taken |
| `Growth` | stages and steps, skill points, the price of a node, what opens a branch and makes it cheaper, masteries, the bond, slots, the tiers a stage opens ([monsters.md §6](battle/monsters.md#6-growth), [tamer.md §2](battle/tamer.md#2-stages)) |
| `Spawner` | draws a new `MonsterRecord` for a species with a given rng: talent, stat branch, special branch, and for a wild one its first nodes |
| `Builder` | `fighter(record) -> Fighter` and `tamer(record) -> TamerLoadout`; checks the record against growth (skill points, slots, tiers) |

**What the battle gets: `Fighter`** (immutable once built)

- name, species id (for the look), HP, AP, Movement, Speed, traits;
- `skills: Array[SkillCard]`: each skill with its upgrades already applied (cost, damage, push, shape, reach, hits, also), its own skill first;
- `statue: StatueProfile`: hits it stands, Copies at one time, at the start, rounds until they come, HP more for its Copies, its trait, Plinth and Striding Plinth.

**`TamerLoadout`:** the carried tamer skills as `TamerCard` (upgrades applied, uses per battle), uses per battle in all, passives.

- **A record names by id** its species, nodes and skills and embeds no definition: the save stays small, and a changed definition acts on monsters already caught.
- **Only progression changes a record:** its functions (learn a node, empty a branch, add a step, carry a skill, learn a tamer skill) check the rules; the overworld and the setup screen call them, nothing writes a field directly.

The builder is the only code that reads branches and nodes; the battle reads only `Fighter` and `TamerLoadout`. A record of the save, a setup screen, a wild monster and a test all reach the battle the same way.

## 5. Battle

### The interface

```gdscript
class_name BattleSetup              # what the caller gives
var sides: Array[SideSetup]         # two
var board_size := 5                 # 5 one against one, 7 with more
var board: BoardPreset = null       # null: Blocks and Flows drawn from the seed
var seed := 0

class_name SideSetup
var fighters: Array[Fighter]        # 1 to 3
var tamer: TamerLoadout             # may be empty
var control: StringName             # &"human" or &"ai"

class_name BattleResult             # what the caller gets back
var winner := -1                    # 0, 1, or -1 for a draw
var rounds := 0
var fallen: Array[...]              # which Statues and Copies fell, per side
```

- `BattleRunner.start(setup)` opens the battle screen; it emits `finished(result)`. Every caller does so alike; none reaches into the state.
- **The battle changes no progression.** What a battle gives (skill points, a caught monster) is decided by the caller from the result; [overworld.md](overworld/overworld.md) does not define it yet.

### The rules (battle/rules)

**State: `BattleState`**, plain data that can be cloned cheaply (for the AI and the preview):

- the board: size, terrain per square, the look of each Block, the ring that has fallen;
- `StatueState` and `CopyState` as two classes. A Statue has hits, its profile, Copies called and when the next comes; a Copy has HP, AP, Movement left, the turn state (held, guarded, still, used skills) and its announced attack;
- the round, the order of turns and the number of turns in the round (to know an extra turn), the tamers (uses left, Bolts, Quick Hand);
- `over` and `winner`.

**Actions in, events out.** The view and the AI change the state only through actions:

| Action | Rule |
|---|---|
| `PlaceStatue(square)` | setting the Statues ([battle.md §2](battle/battle.md#2-statue-and-copies)) |
| `Step(dir)` | a step ([§3](battle/battle.md#3-round-and-turn)) |
| `UseSkill(index, dir, square)` | a skill ([§5](battle/battle.md#5-skills)); the square only for one that asks for one |
| `UseTamer(index, square, second)` | a tamer skill ([tamer.md](battle/tamer.md)) |
| `EndTurn()`, `LetItAct()` | end the turn; let an enemy act without Quick Hand |

`Battle.legal(state) -> Array[Action]` names every action allowed now, and `Battle.apply(state, action) -> Array[BattleEvent]` carries one out. A `BattleEvent` is typed (kind, unit, from, to, amount, text) and is all the view animates.

**One file per part of the rules:**

| File | Rules |
|---|---|
| `setup.gd` | drawing the board, setting the Statues, the first Copies |
| `turns.gd` | the round, the order by Speed and ties, the start of a turn in its order, extra turns, the end of the battle |
| `movement.gd` | steps, push and pull of a row, Blocks moved, Flows, Statues and the Plinth |
| `damage.gd` | damage and hits, Guard, Bodyguard, falling, the Copies a Statue calls again |
| `skills/` | one handler per kind: area, preview and what it does; a table maps kind to handler |
| `traits.gd` | the passives of Kins and masteries, the Statue traits on their one trigger |
| `tamer.gd` | the tamer skills, their uses, the passives of the tamer, the Bolt |
| `edge.gd` | the falling edge |

A passive or a trait is looked up where its rule acts (`traits.gd` answers “how much does this Copy take”, “may it be carried”), so that a new one does not spread through every file.

### AI and view

- **AI (`battle/ai`)** uses only `legal`, `apply` and clones of the state; it knows no internals. Its weights are one table.
- **View (`battle/board`, `battle/setup`, `battle/screen`, `battle/overview`)**: board, setup, battle screen, card, overview. It reads the state, shows events, sends actions; a preview is `apply` on a clone.
- **The setup screen** builds `MonsterRecord`s and a `TamerRecord` by hand or at random and calls the builder; it replaces the static session of today.

## 6. Overworld

Its rules stand in [overworld.md](overworld/overworld.md). It is designed and built first in `godot/`, apart from the battle in the same way, and comes over with the battle. What the architecture fixes:

- It keeps the collection as `MonsterRecord`s and the player's `TamerRecord`, in the save.
- A wild monster is a `MonsterRecord` the `Spawner` draws when it appears; its look comes from its `MonsterDef`.
- It starts a battle with a `BattleSetup` and books the `BattleResult`.

## 7. Figures and UI

- `figures/`: `MonsterBody` (bodies from code, models, clips, movements), the figures of the board and of the overworld, the models and pictures of every monster. It reads `LookDef`, monster ids and battle events, never a rule. The Kins of a body come from `content/ids.gd`, not from a list of its own.
- `ui/`: the theme (`UiTheme`: palette, fonts, controls, the lacquer of every screen), the shader of the grounds, the settings panel and the one pause menu, which every scene of play adds and fills with its own entries.
- Key names in texts come from `UiTheme.key_text(action)`; no code asks for a key.

## 8. App and Save

- `app/` and `main_menu/`: the main menu, the settings (autoload), the phone layout (autoload), and the flow between screens: menu → setup → battle → back; later menu → overworld → battle → overworld.
- **Save:** `SaveGame`, a Resource with `version`, `Array[MonsterRecord]` and the `TamerRecord`, written with `ResourceSaver.save` and read with `ResourceLoader.load` in `user://`; an older version is rewritten on loading. `app` holds it (autoload); the battle never reads it. A `.tres` in `user://` can carry a script that runs on loading, accepted for an offline game.

## 9. Tests and Tools

- **gdUnit4.** `tests/content`: sound content, the rule of the branches, the export fields. `tests/progression`: growth, the builder. `tests/battle`: one case per rule, named by its section, scenarios from a small helper; a battle the AI plays to its end.
- **The rule tests of today** (`godot/tests/battle/test_battle.gd`, 32 cases) are the first cases to port.
- **Tools:** `sim.gd` (measuring series, only on request), `tasks.gd` (the task table, moves with `docs/`), `portraits.gd`.

## 10. What Comes Over from `godot/`

| Thing | How |
|---|---|
| `data/` (129 monsters, 181 skills, 26 branches, 9 tamer skills) | converted once by a tool that reads the old `.tres` with copies of the old classes; both are deleted afterwards |
| Pictures, models, sounds | copied as they are with their folders, in Git LFS; `.import` files with LF |
| `look/` | taken over and cleaned; the look fields come from `LookDef` |
| `app/` | taken over; the menu calls `BattleRunner` |
| The Input Map, the Android preset | taken over from `project.godot` and `export_presets.cfg` |
| The rules (`nx_battle.gd`, `nx_unit.gd`, `nx_content.gd`, `nx_build.gd`) | written anew against the rule files; the old code is the reference |
| Screens (`nx_setup_screen.gd`, `nx_battle_screen.gd`, `nx_board_2d.gd`, `nx_overview.gd`) | written anew on actions and events |
| The overworld of `godot/` | written anew by [§6](#6-overworld), as the battle; the old code is the reference |

**Left behind:** the static session (`NxSession`), cards and nodes as dictionaries, effects as free strings, the shared class for Statue and Copy, the unused fields and events of today (T72).

## 11. Order of the Build

1. `content/` and the converter: the data loads, `problems()` is empty.
2. `progression/`: records, growth, spawner, builder, with tests.
3. `battle/rules` by the table of [§5](#the-rules-battlerules), the rule tests ported part by part.
4. `battle/ai` and `sim`: battles played to their end.
5. `battle/board`, the screens and `main_menu`: setup, battle, overview, menu; then the phone.
6. The overworld, by what was built and played in `godot/`.
