# Tools

Headless tools of the Godot project. Call them from the project folder:

```
<godot> --headless --path godot -s tools/<tool>.gd -- <arguments>
```

| File | Purpose |
|---|---|
| `tasks.gd` | Writes and checks the task table of [docs/temp_todo.md](../../docs/temp_todo.md) from the folders under `docs/todo/` ([Task folder](#task-folder)). |
| `portraits.gd` | Working pictures: renders the body of every species, with the sign of its Element, to `assets/monster/<id>.png`. A picture that is there stays (painted ones are not overwritten) unless `-- all` is given. Needs a real renderer, not `--headless`; then import the project once so that the `.import` files exist. |
| `sim.gd` | Measuring: the AI (`NxAi`) sets the Statues and plays both sides of battles with monsters drawn at random. Runs only when the user asks for a series. |

## Task folder

`tasks.gd` reads `docs/todo/<status>/<epic>/T<n>-<slug>.md`:

- `-- generate` writes the task table between the marks in `docs/temp_todo.md`.
- `-- check` changes nothing and reports errors (exit code 1) and warnings: a missing head line, a task in two folders, a broken link, a file over its guideline, a task in `to-clarify/` without a question in the table.
- `-- next` names the next free number.

## Measuring series

`sim.gd -- <team> <size> <battles> <seed> [<rank> [tamers]]` plays `<battles>` battles and prints one line that starts with `ROW`: team (`3`, `1`, `3:1`), the rank (0 to 15: stage and step; `a:b`: side one at rank a against side two at rank b; 2 when left out), board (`<size>`: 5 or 7), whether the sides have tamers (the word `tamers`: each side a tamer of its rank, drawn at random), battles, mean rounds, battles under 3 and over 5 rounds, wins of side one / side two / draws, battles not ended, the mean round of the first fall of a Statue, per battle the announcements, the losses, the Copies felled and the tamer skills used, and how often the side that set last won and the side of the fastest monster. What a monster gives its Statue comes from the nodes it drew. Options after the rank, in any order, stand at the head of `sim.gd`: `mirror` (both sides the same monsters), `species=`, `nature=`, `blueprint=`, `talent=`, `plan=` (how a side spends its rises), `take=` and `ban=` (nodes), `give=` (one side gets a stat, a trait, a node or a skill for nothing; the side changes with every battle and the row says how often it won), `both=` (the same for both sides), `trace`, `detail` (lines `SUM`, `HIST`, `TALLY`, `USE` with wins by species, Kin, Element, node and the uses of every skill). Several processes with different seeds run side by side; full CPU use is allowed. The rows of S057 to S060 and the series before them were written by earlier forms of the tool and of the battle.

- **Only on request** of the user, and reported with the mean rounds and the number of battles under 3 and over 5 rounds ([CLAUDE.md](../../CLAUDE.md)); entries go to [docs/simulation_log.md](../../docs/simulation_log.md).
- **What it cannot show:** the AI lays no terrain with tamer skills, sets no marker, keeps no Copy back as a guard and does not use Quick Hand. A thing it does not use reads as the cost of carrying it.
- **Indications only:** no approval of a rule or a number.
