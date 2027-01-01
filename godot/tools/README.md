# Tools

Headless tools of the Godot project. Call them from the project folder:

```
<godot> --headless --path godot -s tools/<tool>.gd -- <arguments>
```

| File | Purpose |
|---|---|
| `tasks.gd` | Writes and checks the task table of [docs/temp_todo.md](../../docs/temp_todo.md) from the folders under `docs/todo/` ([Task folder](#task-folder)). |
| `measure_figures.gd` | Measures how much room every species takes as a figure and writes `battle/board/figure_room.gd`, by which the board keeps each figure in its square. Run it after a new species, model, body from code, or clip `Idle` or `Charge`. It renders, so it needs a display: without `--headless`, with `--fixed-fps 10`. |
| `portraits.gd` | Working pictures: renders the body of every species, with the sign of its Element, to `look/figures/monsters/<id>.png`. A picture that is there stays unless `-- all` is given; `-- models` renders every species with a 3D model anew, after a model came or changed. Needs a real renderer, not `--headless`; then import the project once so that the `.import` files exist. |
| `picture_intake.gd` | Takes in a generated picture of one thing on a plain coloured background: `-- <sent picture> <picture to write> [lift]` cuts the background out (also between branches), takes its colour off the rim, crops to the thing, so that its foot is the lower edge, and holds it to the rules of `picture_check.gd`; a ground and a wall are taken as they are and only checked; a joint along the edge of a ground is found as a seam: cut it to one line and shift the picture round first. `lift` brightens a picture that is only too dark up to the range. `WARN` says what is off. The folder and name of the picture to write say what it is. |
| `picture_check.gd` | Prints the checks of `picture_rules.gd` (`PictureRules`, the one place of the rules and their ranges): the pictures of the map, the house and the inner world (a thing: margins, pixels a square, light (of a building only from the side: dark tiles over pale plaster say nothing of it), brightness, colour, nearly black; a ground: brightness, colour, calm, the seam between copies) and their prompts in `docs/concept_art/` (every prompt is complete, with the same view, light and style sentences and no gap to fill in) against [pixel_style.md](../../docs/concept_art/pixel_style.md) and rule 14 of [overworld.md](../../docs/concept_art/overworld.md#ground-rules). Changes nothing; `-- pictures` or `-- prompts` runs one half; exit code 1 on a missing sentence. The same rules run as the test `tests/content/test_picture_rules.gd`, without exceptions. A new class needs one `--import` before the tool finds it. A `GameSettings` error comes from `-s` mode and is harmless. |
| `sim.gd` | Measuring: the AI (`NxAi`) sets the Statues and plays both sides of battles with monsters drawn at random. Runs only when the user asks for a series. |
| `playstyle.gd` | Measures how a monster plays and whether every action keeps the rules ([How a monster plays](#how-a-monster-plays)). Runs only when the user asks for a series. |
| `tree_trial.gd` | Counts what the [drawn trees](../../docs/battle/monsters.md#6-growth) offer, with the generator of the game, for every species and every talent: `-- [<trees a species and talent> [<seed>]]` (20 and 1 when left out). Shows a Blessed tree of Emberfang (with an own pool) and of Cinderape (without), then lines `PAIRS` (pairs of basic skill and first mark a monster can be offered, by pool), `TALENT` (entries of the skill knots with and without ⌂, the same basic skill twice in a knot, upgrade knots by open and by all entries, ● left out, entries of the mastery knot, different body knots), `FAULT` (a tree without Power at the first two body knots) and `ALIKE` (how many entries two trees share: of one species, of one Kin and Element, any two). Runs no battles and changes nothing. |

## Task folder

`tasks.gd` reads `docs/todo/<status>/<epic>/T<n>-<slug>.md`:

- `-- generate` writes the task table between the marks in `docs/temp_todo.md`.
- `-- check` changes nothing and reports errors (exit code 1) and warnings: a missing head line, a task in two folders, a broken link, a file over its guideline, a task in `to-clarify/` without a question in the table.
- `-- next` names the next free number.

## Measuring series

`sim.gd -- <team> <size> <battles> <seed> [<rank> [tamers]]` plays `<battles>` battles and prints one line that starts with `ROW`: team (`3`, `1`, `3:1`), the rank (0 to 12: three steps for each of the four stages; `a:b`: side one at rank a against side two at rank b; 12 when left out), board (`<size>`: 5 or 7), whether the sides have tamers (the word `tamers`: each side a tamer of the same stage, drawn at random), battles, mean rounds, battles under 3 and over 5 rounds, wins of side one / side two / draws, battles not ended, the mean round of the first fall of a Statue, per battle the announcements, the losses, the Copies felled (up to S080 with those that vanished with their Statue) and the tamer skills used, and how often the side that set last won and the side of the fastest monster. Options after the rank, in any order, stand at the head of `sim.gd`: `mirror` (both sides the same monsters), `species=`, `kin=` and `element=` (only monsters of that Kin or Element), `tried` (only monsters with ways written down), `drawn` (only those of Random Battle), `talent=`, `plan=` (how a side chooses in its trees: `any`, `way1`, `way2`, `random`), `take=` and `ban=` (entries of the trees a side takes or leaves, see below), `give=` (one side gets a stat, a trait or a skill for nothing; the side changes with every battle and the row says how often it won), `both=` (the same for both sides), `trace`, `detail` (lines `TALLY` and `USE` with wins by species, way, Kin, Element and entry chosen, and the uses of every skill). An unknown option is an error. The lines `SUM` (the row as numbers, to add up over processes) and `HIST` (battles by rounds) always come. Several processes with different seeds run side by side; full CPU use is allowed. The rows of S057 to S060 and the series before them were written by earlier forms of the tool and of the battle.

- **The AI that plays:** `style=` says what it is keen on (`free`, `hunter`, `statue`), `level=` how thoroughly it looks (`easy`, `normal`, `hard`), both `a:b` for two sides. Without them both sides play `free` and `hard`: that is the yardstick for what a decision rests on; `normal` is for a first look, but it makes mistakes on purpose, as `easy` does (`slip` in `NxAi.LEVELS`), so its rows from S086 on do not compare with earlier ones. `hard` alone plays its best turns on to see how they are answered. To compare two styles or levels add `mirror` to `swap`: else each has a team of its own in both battles of a pair, and the luck of the draw stays in the row. With `swap` a line `PAIR <pair> <team that won> <rounds>` stands for each battle. Hunter against Statue shows whether both ways win, free against free which way is chosen.
- **`swap`** fights every battle twice with the seats changed; `a:b` then means team A and B. Take the pairs, not the battles, for the range of chance. The lines `TEAM` give wins, Copies felled and Power taken by announcements and by felled Copies. `EXPOSED` gives Power taken by Strikes on exposed Statues separately.
- **`take=<id>+<id>[:…]`** has every monster of a side take these entries of its tree, whatever the plan says; the other knots go by the plan. The ids are those of the lines `TALLY entry` of `detail`: an entry of the body (`body_ap2`, see `NxStats.BODY`), a basic skill with its first mark (`strike/Charging`), a mark on a card (`strike/Charging/Fierce`), a mastery by its pool and name (`emberfang/Terrible Roar`). Each mention is one knot.
  - **Not offered:** the tree is drawn anew, for the same species and talent, until it offers them all up to its rank. So every monster is one the rules allow, but the battles are not those of a call without `take=`: compare within one call.
  - **Not possible for a species at this rank:** it plays without the entry. `TAKEN <side or team> <id> <with it> <monsters>` counts who has it.
  - **⌂ and ★:** ⌂ entries stay shut, as nobody has a home here; the same entries are ordinary ones in other trees.
- **`ban=<id>+<id>[:…]`** keeps a side from taking entries; an id that ends in `*` bans all that begin so (`strike/*`). A tree with nothing else at a knot is drawn anew.
- **An entry against its absence:** `mirror swap take=x: ban=:x` gives both teams the same monsters and trees, one with x and one without.
- **Errors before the first battle:** an unknown id, an id in both options of a side, an entry to take that no species drawn can have at this rank, entries that no tree has together.
- **`time=<s>`** begins no more battles after so many seconds. Every battle has its own seed from `<seed>` and its number, so two calls that differ in the AI alone fight the same battles.
- **Another base value for both sides:** `hp=` and `power=` (what a monster begins with, 1 at least; the trees are drawn for that start), `fall=` (the Power a fallen Copy takes), `strike=` (the damage of every Strike before its marks), `replace=` (the rounds until the next Copy comes). Without them the rules as they stand: 2, 1, 1, 1, 2; a species with another start in its data keeps it.
- **`REACH`** counts, by side or team, the battles in which 0, 1, 2 or 3 of its monsters carry an attack that takes Power from a Statue, then the wins and the rounds of each group. A side with 0 can win by felling Copies alone.
- **`FALLS`** tells, three against three, how battles went on after a side had lost its second one: how many, the mean round of that fall and of the end, how often that side lost, how often it won.
- **Only on request** of the user, and reported with the mean rounds and the number of battles under 3 and over 5 rounds ([CLAUDE.md](../../CLAUDE.md)); entries go to [docs/simulation_log.md](../../docs/simulation_log.md).
- **What it cannot show:** the AI lays no terrain with tamer skills, sets no marker, keeps no Copy back as a guard and does not use Quick Hand. A thing it does not use reads as the cost of carrying it.
- **Indications only:** no approval of a rule or a number.

## How a monster plays

- `playstyle.gd -- play <seconds> <seed> <rank> [level=steady] [style=a:b]` lets the AI play monsters of the test set, three against three on 7 × 7. `steady` looks as deep as Normal, without its mistakes.
- `playstyle.gd -- fuzz <seconds> <seed>` does random legal actions with monsters of every species, to test the skills.
- **Lines:** `F` names the numbers, `I` is one monster in one battle (sums over its turns), `B` one battle, `S` a skill and its uses, `X` a broken rule with the skill that acted, `Z` a skill, its uses and those that changed nothing. The head of the file has the details.
- For orders, reports and limits the same holds as for `sim.gd`.

## Models

`models/check_glb.gd` and `models/lift_check.gd` compare a finished model with its original; the scripts that make a model: [raw/README.md](../../raw/README.md).
