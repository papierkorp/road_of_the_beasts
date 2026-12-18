# Road of the Beasts — Godot project

The build holds the battle alone: rules in [docs/battle/battle.md](../docs/battle/battle.md), [docs/battle/monsters.md](../docs/battle/monsters.md) and [docs/battle/tamer.md](../docs/battle/tamer.md), the frame of the game in [docs/vision.md](../docs/vision.md). Godot 4.7, GDScript.

```
battle/      the battle
             nx_battle.gd    the whole state and every rule; knows no view (NxBattle, with NxUnit)
             nx_content.gd   reads data/ and names shapes, passives, blueprints, stages (NxContent)
             nx_build.gd     from a species and what a monster drew and took to the monster that fights; the
                             tamer; growth by rank (NxBuild)
             nx_ai.gd        the opponent: sets the Statues and tries a Copy's turns on clones of the battle (NxAi)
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
| Battle | the setup: the tamer (rank, passives, skills learned and carried, upgrades) and three monsters (which monster, stat branch, talent, blueprint, special branch, skills carried, nodes, those of the Statue in the Element branch among them), then the battle. “Random” draws all of it anew at the rank set |
| Random Battle | everything drawn at random, the rank too; the player plays at once |
| Auto Battle | everything drawn at random and the AI plays both sides |
| Show Board | a board set by hand, for looking at figures and the board: Copies and Statues of any monster for either side, Blocks in every look, Currents; a Copy has endless AP and Tempo |
| Overworld (a look) | a small map seen from above to walk on, with a monster that follows and wild monsters as paper figures: a picture to judge the look by, without any rule of the overworld |
| Overview | first the page “Battle rules”: every rule of the battle in short points (`NxOverview.rules()`, kept in step with [docs/battle/battle.md](../docs/battle/battle.md) by hand), which the button “Rules” of the battle shows too; then tables of all content, read from `data/`, with a filter (a word chosen from a list or typed: only the rows and sections that hold it are shown): the monsters in their grid of Kin and Element, the Kins, the Elements, stat branches, the Statue branch, the special pool, growth with talent and blueprints, every skill with its upgrades, the shapes on their ladders as small pictures (`NxOverview.shape_picture`), passives and the board, the tamer |

## The battle screens

- **Setup:** “Monsters: …” with − and + sets the rank of all monsters of both sides: its steps are the rises, its stage opens the tiers of the trees and adds the stats of the blueprint. A node says what it is first (`NEW SKILL`, `PASSIVE`, `STAT`, `STATUE`, `SKILL CHANGE`, `SKILL SLOT`, `ALL SKILLS`, `MASTERY`) and the stage that opens it; of the masteries of a Kin one can be taken. “1 against 1” to “3 against 3” with − and + set how many monsters fight on each side (also 3 against 1); one against one takes the board of 5 × 5. “Two players at this device” plays both sides by hand.
- **Battle:** first the Statues are set: tap one of the marked squares for the Statue the card names. Then tap a neighbouring square to step; choose a skill, tap a square on the side it shall face (the preview appears), tap again or “Confirm”. A tamer skill is aimed at a square. `battle_cancel` drops the aim, `battle_confirm` confirms it. A tapped Copy or Statue keeps the card: the card comes back to it when the pointer leaves the board, stays on it while “Look” is on, and lets go when another Copy's turn begins. The card is short: stats, passives and one line per skill; the full texts stand in the overview. The pointer on a square (or a tap that does nothing else) shows who stands there, the terrain and the announced attacks that will take it.
- **Quick Hand** stops before an enemy's turn until a skill is used or “Let it act”.
- **The opponent** has the monsters set and a tamer of the player's ranks, drawn at random.

## The battle in the code

- **Statue and Copies** (`NxBattle.create`): a monster built by `NxBuild` is a mould (`NxUnit.mould`); its Statue and every Copy are units made from it. What it gives its Statue: `copies`, `copies_start`, `copy_rounds`, `statue_hits`, `statue_moves`, `statue_strides`, `copy_hp_more`, raised by the nodes of the Statue paths (`data/trees/statue.tres`, `NxContent.STATUE_TREE`) and by some own masteries. A node may cost more than one rise (`rises` of the node; `NxBuild.spent` counts). A node may do a second thing (`more`), and an announced attack one thing besides when it acts (`also` of the skill, `NxContent.ALSO`).
- **Setting the Statues:** `NxBattle.placing` holds what is still to be set, `place_squares` where, `place` sets one; after the last one `start` runs. The AI sets a Statue as far from the enemy Statues as it can (`NxAi.place`).
- **A push moves the whole row** in `_push` and `_shove_on`; every damage goes through `_damage`.
- **The look:** a Statue stands on a square plinth with a slab in the colour of its side, its name in capitals and a diamond for every hit it still stands; a Copy stands on the round disc with a number after its name and its HP as a bar.
- **The AI** (`NxAi.score`) counts Statues before Copies, weighs an announced attack on its own Statue above one on an enemy's and walks toward the nearest enemy Statue; it does not keep Copies back as a guard, lays no terrain with tamer skills and does not use Quick Hand.

## Adding content

Everything under `data/` is loaded by folder; a new file is picked up by itself, and `NxContent.problems()` names what is wrong (the test `test_the_content_is_sound` fails on it).

| To add | Do this |
|---|---|
| **Skill** | an `NxSkill` in `data/skills/`: `kind` (strike, surge, dash, leap, terrain, marker, swap, jump, turn, hold, gather, overdrive, wind), cost, damage, push, shape (one of `NxContent.SHAPES`), reach, lays (`block` or `current`), `hits` (an announced attack: the hits it deals to a Statue; an upgrade with the effect `hits` adds to it), and up to three `upgrades` `{name, effect, value}` in the order stronger, wider, twist |
| **Monster** | an `NxSpecies` in `data/species/`: stats, `kin` and `element` (a `kin_*` and an `elem_*` branch), `signature` (its own skill, the only one it starts with: an announced attack or an announced rush, without a push or a pull), `masteries`, two of `{name, effect, value}` of which it takes one (at Immortal: `learn` with a skill id, `trait` with a passive, or a change to its own skill), and its look (`look_kin`, `look_body`, `look_color`) |
| **Kin** | an `NxTree` in `data/trees/` named `kin_*`: `passive` (or none), its `skills`, its `masteries` (traits of `NxContent.TRAITS`) |
| **Element** | an `NxTree` named `elem_*`: its `skills`, the first an announced attack; `statue_trait` (what its Statue does, a node at Foundation) and `statue_paths` (the two paths of the Statue its monsters walk: `stone`, `host`, `call`, `plinth`) |
| **Statue nodes** | the nodes of `data/trees/statue.tres`, no branch of their own: each has a `path`, and an Element branch takes the nodes of its two paths; a node `needs` the one before it, and the last of a path is a mastery (they share a `group`); effects `copies`, `copies_start`, `copy_rounds`, `copy_hp`, `statue_hits`, `statue_moves`, `statue_sworn`, `statue_strides`, `statue_lasting` |
| **Stat branch** | an `NxTree` named `nature_*` with its `nodes` `{id, name, needs, effect, target, value, tier}` |
| **Node of the special pool** | a node in `data/trees/special_pool.tres`; `not_for` names the Kin and Element branches it shuts out |
| **Tamer skill** | an `NxSkill` in `data/tamer_skills/` (`tier`: the stage from which it is learned); its upgrades are nodes of `data/trees/tamer.tres` with the skill as `target`, a passive of the tamer has the effect `passive` |
| **A new kind of skill, effect or passive** | needs code: the rule in `nx_battle.gd`, its text in `nx_content.gd` |

The nodes of a Kin, an Element and a monster are not written down: `NxContent.tree_nodes` and `own_nodes` make them from the fields above, by the rule of [docs/battle/monsters.md §4](../docs/battle/monsters.md#4-the-rule-of-the-branches). Effects of a node: hp, ap, tempo, learn, damage, push, cost, reach, shape, limit, trait, slot, all_instant, all_announced.

**Exported fields of a packed array type** (`PackedStringArray`, `PackedInt32Array`, …) never take an array literal as default (`= []`, `= ["x"]`): the export of Godot 4.7 then drops the value stored in the `.tres` or `.tscn`, and the exported game runs with the default, while the editor and the tests still read the right value. Declare such a field as a typed array (`Array[String] = []`), without a default, or with a constructor (`= PackedStringArray()`). `tests/shared/test_export_fields.gd` fails on the lossy spelling.

**Keys:** every key and mouse button is an action of the Input Map (`project.godot`); code asks for actions, and key names in texts come from `UiTheme.key_text(action)`.

**Large files:** pictures, models and sounds under `assets/` (`png`, `jpg`, `glb`, `ogg`, `wav`, `mp3`) lie in Git LFS (`assets/.gitattributes`). A fresh clone needs `git lfs install` once; without it the files are small text pointers and Godot cannot import them. Fonts and SVG signs stay in plain Git.

## Look: ink on paper

- **Theme:** `shared/ui_theme.gd` holds the palette (paper, ink, ochre accent, cinnabar, jade, the two side colours `UiTheme.SIDE`), the theme of every control and the fonts (`assets/fonts`: Shippori Mincho for titles, Source Sans 3 for text, both under the SIL Open Font License). No colour of the look is written anywhere else.
- **Paper:** `assets/shaders/paper.gdshader` paints the ground of every screen.
- **Board:** in 2D. The wheel zooms it around the pointer, up to 2.5 times its whole view (`camera_zoom_in`, `camera_zoom_out`), and the middle button shifts the zoomed board (`camera_drag`). **The ground** is one sheet under all squares (a trial as dark stone: `plain_stone.png` if it is there, else `plain.png`, its paper laid dark and cool by `GROUND_TINT`), the squares thin pale lines on it. A Current has no picture: it is a sweep of the brush drawn in code (`_draw_current`), three strokes that swell toward a head, so its form is the way it carries. **What stands** takes its square upright with a shadow: a Copy on a disc in the colour of its side (the opponent's with a rim of points: no meaning hangs on colour alone), a Statue on a plinth, a Block on stone grey. A Block is a painted picture with the paper cut away (a `Sprite2D`), one per Element, `assets/board/block_<element>.png` (`_block_picture`); the battle says whose look a square takes (`NxBattle.look`: the Element of the monster whose Copy laid it, else of the board), and an Element without a picture falls back to `LOOK_DEFAULT`. A board draws its look (`board_look`, `NxBoard2D.random_look`). Every figure without a painted sheet is a 3D body rendered into a picture by a small view of its own (`BodyFigure.make_view`). **Show board:** “Show Board” in the start menu sets `NxSession.showcase`: the battle screen lays a Block in every look and the four Currents (`_lay_showcase`) and starts without monsters. Three lists in the left panel say what a tap on a square does (`_bench_tap`): play, set a Copy or a Statue of the chosen monster for the chosen side (nodes drawn at random at the rank drawn, every skill it knows), lay a Block in the look of an Element, a Current or Plain ground, or clear the square (what stands there, else what lies there). Both sides are played by hand, nothing ends the battle and the edge does not fall (`NxBattle.endless`), a Statue set there calls no Copies, and after every action the Copy whose turn it is has its AP and Tempo filled and may use each skill again. Markers, Bolts and announced attacks come from the skills, as in a battle. Announced attacks and marked squares are lines over the ground, the name of a figure stands at the top of its square and the HP of a Copy as a bar at the foot. No camera: the board fills the room between the panels. The pictures are imported with mipmaps.
- **Painted figures:** a species without a model that has a file `assets/monster/<species id>_paper.png` (two cells: front and back; a paper figure that makes every movement with the one picture) or, without one, `<species id>_sheet.png` (nine poses) is shown on the 2D board from that picture (`shared/sheet_figure.gd`), else as its body. The sheet holds nine poses in 3 × 3 cells of 340 pixels, the paper cut away, every pose looking to the right with its feet 324 pixels below the top of its cell: standing, striking and hit seen from the front, the same from behind, gathering from the front and from behind, fallen. The movement between the poses is code, the same for every sheet: the picture breathes and sways, ducks and stretches from its feet for a hop, a blow and a landing, leans, squeezes thin for a turn and flashes when hit. A generated sheet is cut and laid out before it is saved (outside the project).
- **Overworld, a look:** `overworld/world_demo.gd` holds a map as rows of letters, walked square by square with the actions `world_north`, `world_south`, `world_west`, `world_east` or by a tap (`world_walk`, the shortest way). The tamer has a monster behind it and wild monsters take a step now and then; walking into one only says that a battle would begin. The wild monsters are, in turn, every species with a model (`BodyFigure`, the body of the battle rendered into a picture) and then every species with a paper figure (`SheetFigure.of_picture`); the first paper figure follows the tamer. A wild model walks freely over the whole map, not from square to square (`_roam`: a few strides, each a little off the way of the last, then a rest); a wild paper figure steps from square to square near its place. Every other thing is drawn in code as a shape cut from paper, until a picture of it lies in `assets/overworld/`: the grounds come from pictures alone: `ground_grass` (the base tile), `ground_path` and `ground_water`, each laid over 2 × 2 squares by the shader `overworld/ground.gdshader` from a map of one pixel per square, which makes every transition (grass over the uneven edge of a path, a wet bank with foam round drifting water); east of the column `MOUNTAIN_FROM` names in each row lie the mountains, whose pictures `mountain_<thing>` (`mountain_ground` the base tile) stand in for the meadow's, and the grounds of the two regions fray into each other over `BORDER_WIDE` squares; a rise (`RISES`, rectangles that each lift the ground a step, so that they stack to terraces) is drawn by the shader from the rectangles themselves, so that its form runs on across the squares: a face a square high under its lower edge from the picture `ledge` (a grassy bank, the meadow) or `mountain_ledge` (rock), each seamless both ways and read at the scale of the grounds, read by steps of light: a lighter top with a lit rim of grass hanging over the face, a dark line under the rim, the face calmer than the ground (soft, half its contrast) from mid light to dark, the darkest line at its foot; its sides narrow pieces of face, lit on the left and in shade on the right; its corners rounded, its outline wandering; a shadow to its right and a little behind it, and stairs (`=`, a second map `stairs_tex`) cut into the face; nobody crosses a face or a side but by stairs (`_passes`, which walking, the shortest way and the wild monsters keep to); a soft shadow made in code lies under everything that stands and under every figure (`_shadow`, `SHADOW`), and a house darkens the ground at its walls and casts its outline back and to the right as by a sun on the upper left (`BOX_SHADOW`, `_box_shadow`, `_cast`); tall grass is the cut-out clump `tallgrass`, two to a square, standing in front of the lower half of whoever is in it; what stands `tree`, `bush`, `rock`, `sign`, `house` (the grey of the generated picture cut away, its foot at the bottom of the picture; further looks of a thing as `<name>_2`, `<name>_3` are taken in turn) and the tamer: its model `tamer.glb` (`BodyFigure.of_model`, `PERSON_SIZE`; clips `Walk` and `Idle` like a monster's), else its paper figure `tamer_paper` (two cells like a monster). Prompts: [docs/concept_art/overworld.md](../docs/concept_art/overworld.md).
- **Models of monsters:** a species with a file `assets/monster/<species id>.glb` (1 unit long, its foot at 0) is shown as that model, every other one as its body from code (`MonsterBody.of_species`). A broad model is made smaller, so that none takes more ground than a slim one (`MODEL_GROUND`). The camera of a body stands 6° to its side (`BodyFigure.CAM_YAW`), so that a body looks the way it moves. Every body that looks to the far side of the camera is turned toward it (`view_yaw`): looking left shows as much of its front as looking right. A model without bones has its head toward +z. A model with bones and clips is turned by its bones `head` and `hips` (an upright one, its head above its hips, faces +z as it is) and plays its clips, by name (`MonsterBody.CLIPS`): `Idle` standing, `Walk` or `Hop` for a step, `Attack`, `Hit`, `Death`; a movement without a clip is made in code. A `Hop` is one step and is played within it. A `Walk` is one round of all legs: a step shows half of it, at most `GAIT_FASTEST` times as fast as made, a step that follows another goes on where that one ended, and the trunk turns, rolls and rises with the legs in code (`GAIT_SWAY`); the overworld moves such a model evenly, without a halt between its strides (`walks_evenly`). A species may name what its model strikes with in place of its clip (`NxSpecies.look_strike`): `tongue` builds a tongue in code that shoots out of the mouth (below the bone `head`) for an attack. A dark texture of a model is shown brighter than painted, until its mean brightness reaches `MODEL_TONE` and at most `MODEL_LIGHT` times; a light one stays as painted. The texture a model brings is laid beside it on import; its size is limited in the `.import` file of the picture (`process/size_limit`). A body turns at a limited rate (`TURN_RATE`) and steps through a larger turn on the spot, with its clip `Walk` or `Hop`; before a skill the board gives the turn its time (`MonsterBody.turn_time`), a walk turns as it goes. A square of a skill that carries its user (the event `dash`) is run: it takes `DASH_TIME` instead of `STEP_TIME`, the legs move `RUN_PACE` times as fast and the body leans in. `shared/monster_body.gd` is the one place of all movements, the same for every body: standing (breathing or floating), walking, attack, cast, hit, pushed, healed, defeated. A model without bones moves as a whole; every model gets the ink line, and a hit lights it up.
- **Bodies:** `shared/monster_body.gd` builds a body from code, two or three per Kin (`MonsterBody.BODIES`), with an ink line and movements for walking, attacking, casting, being hit, pushed, healed and defeated. A species names its body in `look_body`.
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
- *Battle:* a skill button shows a tag of its kind (ANN in red for announced, else PUSH, PULL, DMG, MOVE, LAND, SELF, TURN, HOLD), name and AP; the card and, once picked, the hint say what it does. “Info” beside the left panel puts it away and brings it back; while “Look” is on, a tap on a square only shows what is there (what a pointer does by resting on it). A tap does what a click does; one finger turns the camera, two fingers zoom and shift it. There are no tooltips on a touch screen.
- *Setup:* the bar wraps, and the columns scroll as a whole in both directions; the lists inside them do not scroll on their own there.
- **Checked on a phone:** the main menu and the setup (the bar, scrolling by a drag). Not checked there: the battle, the board of 5 × 5, the gestures of the board.
