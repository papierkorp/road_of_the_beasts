# Road of the Beasts — Godot project

The build holds the battle alone: rules in [docs/battle.md](../docs/battle.md), [docs/monsters.md](../docs/monsters.md) and [docs/tamer.md](../docs/tamer.md), the frame of the game in [docs/vision.md](../docs/vision.md). Godot 4.7, GDScript.

```
battle/      the battle
             nx_battle.gd    the whole state and every rule; knows no view (NxBattle, with NxUnit)
             nx_content.gd   reads data/ and names shapes, auras, passives, blueprints, stages (NxContent)
             nx_build.gd     from a species and what a monster drew and took to the monster that fights; the
                             tamer; growth by rank (NxBuild)
             nx_ai.gd        the opponent: tries a monster's turns on copies of the battle (NxAi)
             nx_session.gd   what the menu and the setup hand to the battle (NxSession)
             nx_board_2d.gd  the board, in 2D: squares from above, figures upright, the events of a battle
             nx_setup_screen.gd, nx_battle_screen.gd, nx_overview.gd   the three screens
             nx_skill.gd, nx_species.gd, nx_tree.gd   the Resource classes of data/
game/        main menu, settings (autoload GameSettings), the phone layout (autoload Handheld)
shared/      UiTheme (palette, theme, fonts), MonsterBody and InkFigure (bodies drawn from code), SheetFigure (a
             figure of the 2D board from a painted sheet)
data/        all content as Resource files, one folder per kind: species/ skills/ trees/ tamer_skills/
tests/       gdUnit4: tests/battle (one case per rule, a battle the AI plays to its end), tests/shared
tools/       headless tools (tools/README.md): tasks.gd (the task table), sim.gd (measuring series)
```

## The menu

| Entry | What it opens |
|---|---|
| Battle | the setup: the tamer (rank, passives, skills learned and carried, upgrades) and four monsters (which monster, stat branch, talent, blueprint, special branch, skills carried, nodes), then the battle. “Random” draws all of it anew at the rank set |
| Random Battle | everything drawn at random, the rank too; the player plays at once |
| Auto Battle | everything drawn at random and the AI plays both sides |
| Statue Battle (test), Statue Auto Battle (test) | [the statue battle](#the-statue-battle-a-test), everything drawn at random: played at once, or played by the AI on both sides |
| Show Board | a random battle on a board that holds every ground and everything that stands, in every look, once |
| Overview | first the page “Battle rules”: every rule of the battle in short points (`NxOverview.rules()`, kept in step with [docs/battle.md](../docs/battle.md) by hand), which the button “Rules” of the battle shows too; then tables of all content, read from `data/`, with a filter (a word chosen from a list or typed: only the rows and sections that hold it are shown): the monsters in their grid of Kin and Element, the Kins, the Elements, stat branches, the special pool, growth with talent and blueprints, every skill with its three upgrades, the shapes on their ladders as small pictures (`NxOverview.shape_picture`), auras, passives and terrain, the tamer |

## The battle screens

- **Setup:** “Monsters: …” with − and + sets the rank of all monsters of both sides: its steps are the rises, its stage opens the tiers of the trees and adds the stats of the blueprint. A node says what it is first (`NEW SKILL`, `PASSIVE`, `STAT`, `AURA`, `SKILL CHANGE`, `SKILL SLOT`, `ALL SKILLS`, `MASTERY`) and the stage that opens it; of the three masteries of a Kin one can be taken. “Steps cost AP” in the battle keeps the Tempo. “1 against 1” to “3 against 3” with − and + set how many monsters fight on each side (also 3 against 1); one against one takes the board of 5 × 5. “Home field” (0 to 2) is the home advantage of wild monsters, who are met on the board of their Element. The fourth monster is the Reserve and shown with that passive. “Two players at this device” plays both sides by hand; “Wild monsters (to catch)” gives the opponents no tamer and lets the Seal catch.
- **Battle:** tap a neighbouring square to step; choose a skill, tap a square on the side it shall face (the preview appears), tap again or “Confirm”. A tamer skill is aimed at a square. `battle_cancel` drops the aim, `battle_confirm` confirms it. A tapped monster keeps the card: the card comes back to it when the pointer leaves the board, stays on it while “Look” is on, and lets go when another monster's turn begins. The card is short: stats, aura, passives and one line per skill; the full texts stand in the overview. The pointer on a square (or a tap that does nothing else) shows the monster there, the terrain, the auras over the square and the announced attacks that will take it.
- **Placement** opens the battle with “Begin the battle”; **Quick Hand** stops before an enemy's turn until a skill is used or “Let it act”; the **Reserve** has a button of its own.
- **Switch:** “Painted figures” shows a monster that has a painted sheet from it.
- **The opponent** has the monsters set and a tamer of the player's ranks, drawn at random.

## The statue battle (a test)

The battle that replaces the one of [docs/battle.md](../docs/battle.md); until the old one is taken out it runs beside it as a test, and no rule file holds it yet. Open points: T70. `NxBattle.create_statues` makes one (`statues` is then set); the button “Rules” of such a battle shows `NxOverview.statue_rules()`.

- **Statue and Copies:** every monster has a Statue. A Statue has no turn; it calls Copies of its monster, and the Copies have the turns. **The side whose last Statue falls has lost;** Copies do not count.
- **Only an announced attack hits,** an announced rush too, and each hit counts 1: it fells a Copy, and a Statue stands as many as its monster gives it. It hits everyone in its squares, the own side too. Nothing else hurts: no strike, no collision, no ground. The numbers of damage on the cards mean nothing.
- **Copies with HP, to be tried** (`NxBattle.copy_hp`, in the setup “Copies: …”): a Copy has HP; an announced attack deals damage to Copies and still a hit to a Statue, and a skill that acts at once deals its damage to Copies. *Small numbers:* a third of the HP of the monster, half the damage of an announced attack, both rounded up. *Numbers of the cards:* HP and damage as they are. Steadfast and Evasive take 1 off again; nothing else hurts in either.
- **What a monster brings** (`NxUnit`): the Copies it may have at one time (`copies`), how many stand at the start (`copies_start`), after how many rounds a missing one comes (`copy_rounds`), the hits its Statue stands (`statue_hits`), whether its Statue can be pushed, pulled, swapped and carried by a Current (`statue_moves`): it is heavy and goes 1 square, whatever moves it. The setup sets them for all monsters of both sides at once; the menu entries take 2, 1, 2, 1 and no.
- **Setting the Statues:** before round 1 the Statues are set by hand, in the order of the Tempo of their monsters, the lowest first (a tie: side two first, then the later slot), on a free Plain square inside the outermost ring (`NxBattle.placing`, `place`). The AI sets one as far from the enemy Statues as it can (`NxAi.place`).
- **A Copy comes** beside its Statue only, on the first free square of north, west, south, east; while all four are taken none comes, and it is tried again at the start of every round. A Statue that misses a Copy calls one at the start of the round `copy_rounds` after the round it began to miss it. When a Statue falls, its Copies stay and no more come.
- **A push moves the whole row** (`NxBattle._shove_on`): what stands in the way of a pushed Copy or Statue is pushed on 1 square, and what stands behind it too; the edge, a Block and a Statue that cannot be moved end the row. A pull moves no row: what stands between blocks. A Statue goes 1 square per action, in a row or alone.
- **The rest is the battle:** round and turn, steps, Tempo, the step out of an announced attack, push and pull, Blocks, the falling edge (a Statue on the ring falls with it; both sides without a Statue is a draw).
- **The board** has no sides: 6 Blocks and 4 Currents on 7 × 7, 2 and 2 on 5 × 5 (one against one), each on a square drawn for it alone.
- **The look:** a Statue stands on a square plinth with a slab in the colour of its side, its name in capitals and a diamond for every hit it still stands; a Copy stands on the round disc, with a number after its name and, without HP, no bar.
- **Left out:** auras, the Tree of Life, Wardens, tamers and the reserve, Harm Ground and Springs, skills that lay Harm Ground or a Spring. A monster without an announced attack takes that of its Element. A tie in Tempo always goes to side one. Passives stay as they are, and those about damage do nothing while a Copy falls to one hit.
- **The AI** (`NxAi._score_statues`) counts Statues, weighs an announced attack on its own Statue above one on an enemy's and walks toward the nearest enemy Statue; it does not keep Copies back as a guard.
- **Tests:** `tests/battle/test_statue_battle.gd`. Measuring: `tools/sim_statues.gd` ([tools/README.md](tools/README.md#measuring-series)).

## Adding content

Everything under `data/` is loaded by folder; a new file is picked up by itself, and `NxContent.problems()` names what is wrong (the test `test_the_content_is_sound` fails on it).

| To add | Do this |
|---|---|
| **Skill** | an `NxSkill` in `data/skills/`: `kind` (strike, surge, dash, leap, terrain, marker, summon, swap, jump, turn, hold, gather, overdrive, wind), cost, damage, push, shape (one of `NxContent.SHAPES`), reach, lays, and its three `upgrades` `{name, effect, value}` in the order stronger, wider, twist |
| **Monster** | an `NxSpecies` in `data/species/`: stats, `kin` and `element` (a `kin_*` and an `elem_*` branch), `aura` (one of the two of its Element), `signature` (its own skill, the only one it starts with: a strike or a rush that pushes or pulls), `mastery` `{name, effect, value}` (at Immortal: `learn` with a skill id, `trait` with a passive, or a change to its own skill), and its look (`look_kin`, `look_body`, `look_color`) |
| **Kin** | an `NxTree` in `data/trees/` named `kin_*`: `passive`, two `skills`, three `masteries` (traits of `NxContent.TRAITS`) |
| **Element** | an `NxTree` named `elem_*`: two `skills`, two `auras` (of `NxContent.AURAS`) |
| **Stat branch** | an `NxTree` named `nature_*` with its `nodes` `{id, name, needs, effect, target, value, tier}` |
| **Node of the special pool** | a node in `data/trees/special_pool.tres`; `not_for` names the Kin and Element branches it shuts out |
| **Tamer skill** | an `NxSkill` in `data/tamer_skills/` (`tier`: the stage from which it is learned); its upgrades are nodes of `data/trees/tamer.tres` with the skill as `target`, a passive of the tamer has the effect `passive` |
| **A new kind of skill, effect, aura or passive** | needs code: the rule in `nx_battle.gd`, its text in `nx_content.gd` |

The nodes of a Kin, an Element and a monster are not written down: `NxContent.tree_nodes` and `own_nodes` make them from the fields above, by the rule of [docs/monsters.md §4](../docs/monsters.md#4-the-rule-of-the-branches). Effects of a node: hp, ap, tempo, learn, damage, push, cost, reach, shape, limit, aura_wide, aura_strong, trait, slot, all_instant, all_announced.

**Exported fields of a packed array type** (`PackedStringArray`, `PackedInt32Array`, …) never take an array literal as default (`= []`, `= ["x"]`): the export of Godot 4.7 then drops the value stored in the `.tres` or `.tscn`, and the exported game runs with the default, while the editor and the tests still read the right value. Declare such a field as a typed array (`Array[String] = []`), without a default, or with a constructor (`= PackedStringArray()`). `tests/shared/test_export_fields.gd` fails on the lossy spelling.

**Keys:** every key and mouse button is an action of the Input Map (`project.godot`); code asks for actions, and key names in texts come from `UiTheme.key_text(action)`.

**Large files:** pictures, models and sounds under `assets/` (`png`, `jpg`, `glb`, `ogg`, `wav`, `mp3`) lie in Git LFS (`assets/.gitattributes`). A fresh clone needs `git lfs install` once; without it the files are small text pointers and Godot cannot import them. Fonts and SVG signs stay in plain Git.

## Look: ink on paper

- **Theme:** `shared/ui_theme.gd` holds the palette (paper, ink, ochre accent, cinnabar, jade, the two side colours `UiTheme.SIDE`), the theme of every control and the fonts (`assets/fonts`: Shippori Mincho for titles, Source Sans 3 for text, both under the SIL Open Font License). No colour of the look is written anywhere else.
- **Paper:** `assets/shaders/paper.gdshader` paints the ground of every screen.
- **Board:** in 2D, in two layers that never mix. **The ground** is one sheet of paper under all squares (`plain.png`, laid a little darker than painted), the squares thin lines on it; what a square can be stepped on as lies painted in that paper, its own paper cut away and its rim running out (`assets/shaders/ground_key.gdshader`): Harm Ground runs on into a neighbour of its kind (`_draw_lay`), Spring and Seal are one round picture (`_draw_round`). A Current has no picture: it is a sweep of the brush drawn in code (`_draw_current`), three strokes that swell toward a head, so its form is the way it carries. **What stands** takes its square upright on a disc with a shadow (`_draw_disc`), and nothing on the ground has one: figures on the colour of their side (the opponent's disc with a rim of points: no meaning hangs on colour alone), a Warden on that of no side, a Block on stone grey. A Block is a painted picture with the paper cut away (a `Sprite2D`); a Warden (the body `thornbush`: its picture on a card) and every figure without a painted sheet are 3D bodies, each rendered into a picture by a small view of its own (`_figure_view`). **Looks:** Harm Ground, Block and Warden have a picture per Element, `assets/board/harm_<element>.png`, `block_<element>.png`, `warden_<element>.png` (`_look_picture`); the battle says whose look a square takes (`NxBattle.look`: the Element of the monster that laid it, else of the board), and an Element without a picture falls back to `LOOK_DEFAULT`. A Warden takes the look of the board, or its own (`NxUnit.look`, set on the show board only; `MonsterBody.set_card_picture`). A board without an Element draws its look (`board_look`, `NxBoard2D.random_look`). Harm Ground grows together with neighbours of its own look only, and a stain says what a square does, the same in every look (`_stain`): `STAIN_HARM` under Harm Ground (cinnabar, the colour of damage and of no side), `STAIN_HEAL` under a Spring. **Show board:** “Show Board” in the start menu sets `NxSession.showcase`, and the battle screen lays every ground and everything that stands, in every look, once (`_lay_showcase`). Auras, announced attacks and marked squares are lines over the ground, the name of a figure stands at the top of its square and its HP as a bar at the foot. No camera: the board fills the room between the panels. The pictures are imported with mipmaps.
- **Painted figures:** a species with a file `assets/monster/<species id>_sheet.png` is shown on the 2D board from that sheet (`shared/sheet_figure.gd`) while the switch “Painted figures” is on, else as its body. The sheet holds nine poses in 3 × 3 cells of 340 pixels, the paper cut away, every pose looking to the right with its feet 324 pixels below the top of its cell: standing, striking and hit seen from the front, the same from behind, gathering from the front and from behind, fallen. The movement between the poses is code, the same for every sheet: the picture breathes and sways, ducks and stretches from its feet for a hop, a blow and a landing, leans, squeezes thin for a turn and flashes when hit. A generated sheet is cut and laid out before it is saved (outside the project). The Emberfang has one.
- **Models of monsters:** a species with a file `assets/monster/<species id>.glb` (1 unit long, its foot at 0, its head toward +z, no bones) is shown as that model, every other one as its body from code (`MonsterBody.of_species`). `shared/monster_body.gd` is the one place of all movements, the same for every body: standing (breathing or floating), walking, attack, cast, hit, pushed, healed, defeated. A model moves as a whole and gets the ink line; a hit lights it up.
- **Bodies:** `shared/monster_body.gd` builds a body from code, two or three per Kin (`MonsterBody.BODIES`), with an ink line and movements for walking, attacking, casting, being hit, pushed, healed and defeated. A species names its body in `look_body`. The Tree of Life and the Sprite are bodies too.
- Open points: T63. Prompts for pictures: [docs/concept_art/](../docs/concept_art/README.md).

## Running the checks

```
godot --headless --path godot --import
godot --headless --path godot -s -d res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -c -a res://tests < /dev/null
```

The tests check the rules, not the game: nothing but play by a person says whether a rule or a number is right. Measuring series: [tools/README.md](tools/README.md).

## Android build

The preset `Android` in `export_presets.cfg` builds a debug APK (arm64, landscape, without `addons/`, `tests/` and
`reports/`). It needs the export templates of the Godot version, OpenJDK 17 and an Android SDK (platform-tools,
build-tools); their paths are set in the editor settings (Export → Android).

```
godot --headless --path godot --export-debug "Android" <path>/road_of_the_beasts-debug.apk
adb install -r <path>/road_of_the_beasts-debug.apk
```

With a phone connected (USB debugging on), the Android button of the editor builds, installs and starts the game.
**On a phone or tablet** (`UiTheme.handheld()`, the export feature `mobile`) the game is the same, with these differences:

- *Size and cutout* (autoload `Handheld`, `game/handheld.gd`): every screen keeps its layout for 1920 × 1080 and is drawn 1.5 times as large. A screen (a Control that fills the window) is moved in from the left and right edge by the camera cutout.
- *Lists:* a finger scrolls a ScrollContainer by dragging anything in it; a button in it is still pressed by a tap.
- *Window:* always fullscreen (`GameSettings.apply`); the settings leave out the two window rows. The back button of the device presses the action `battle_cancel` and never closes the game (`config/quit_on_go_back`).
- *Battle:* a skill button shows a tag of its kind (ANN in red for announced, else PUSH, PULL, DMG, MOVE, LAND, CALL, SELF, TURN, HOLD), name and AP; the card and, once picked, the hint say what it does. “Info” beside the left panel puts it away and brings it back; while “Look” is on, a tap on a square only shows what is there (what a pointer does by resting on it). A tap does what a click does; one finger turns the camera, two fingers zoom and shift it. There are no tooltips on a touch screen.
- *Setup:* the bar wraps, and the columns scroll as a whole in both directions; the lists inside them do not scroll on their own there.
- **Checked on a phone:** the main menu and the setup (the bar, scrolling by a drag). Not checked there: the battle, the board of 5 × 5, the gestures of the board.
