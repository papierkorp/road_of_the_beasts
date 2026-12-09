# Tools

Headless tools of the Godot project. Call them from the project folder:

```
<godot> --headless --path godot -s tools/<tool>.gd -- <arguments>
```

| File | Purpose |
|---|---|
| `tasks.gd` | Writes and checks the task table of [docs/temp_todo.md](../../docs/temp_todo.md) from the folders under `docs/todo/` ([Task folder](#task-folder)). |
| `sim.gd` | Measuring: the AI (`NxAi`) plays both sides of battles with monsters and tamers drawn at random. Runs only when the user asks for a series. |
| `sim_statues.gd` | Measuring the statue battle (a test, [README](../README.md#the-statue-battle-a-test)): the AI sets what a placement leaves to the sides and plays both. Runs only when the user asks for a series. |

## Task folder

`tasks.gd` reads `docs/todo/<status>/<epic>/T<n>-<slug>.md`:

- `-- generate` writes the task table between the marks in `docs/temp_todo.md`.
- `-- check` changes nothing and reports errors (exit code 1) and warnings: a missing head line, a task in two folders, a broken link, a file over its guideline, a task in `to-clarify/` without a question in the table.
- `-- next` names the next free number.

## Measuring series

`sim.gd -- <rank> <battles> <seed> <outfile> [<team> [<catch> [<size> [<skills first>]]]]` plays `<battles>` battles at `<rank>` (0 to 15: stage and step of monsters and tamers alike) and writes one JSON line per battle: per side its species, blueprints, stat branches, nodes, carried skills, tamer skills and tamer nodes; the winner, the rounds, whether it ended before round 40, the uses of every skill, the damage by cause and what felled the monsters. `<team>` sets the monsters per side (1 to 3, or `3:1`); `<skills first>` lets so many first rises of every monster learn skills. A catching run takes the board of the first wild monster's Element. With `<catch>` (`new`, or `old` for a Seal of one square and 2 rounds) side 1 are wild monsters without a tamer and side 0 tries to catch: it lays the Seal on or next to a hurt monster, puts off felling one beside it and fights to win after round 15; the line then holds `caught`; `none` in its place is a battle of two tamers. `<size>` is the side of the board, 5 or 7. Several processes with different seeds run side by side; full CPU use is allowed.

`sim_statues.gd -- <copy hp> <team> <size> <moves> <battles> <seed> [<rank> [<copies> <at start> <rounds> <hits>]]` plays statue battles and prints one line that starts with `ROW`: `<copy hp>` (`hit`: a Copy falls to one hit; `small` or `cards`: Copies with HP), the rank (`a:b`: side one at rank a against side two at rank b), team (`3`, `1`, `3:1`), board, whether Statues can be pushed (`1` or `0`), battles, mean rounds, battles under 3 and over 5 rounds, wins of side one / side two / draws, battles not ended, the mean round of the first fall of a Statue, per battle the announcements, the hits, the Copies felled and the squares Statues were moved, and how often the side that set last won and the side of the fastest monster. The rows of S057 to S060 were written by earlier forms of the tool, which took a placement in place of `<copy hp>`.

- **Only on request** of the user, and reported with the mean rounds and the number of battles under 3 and over 5 rounds ([CLAUDE.md](../../CLAUDE.md)); entries go to [docs/simulation_log.md](../../docs/simulation_log.md).
- **What it cannot show:** the AI lays no terrain with tamer skills but the Seal against wild monsters, sets no marker, does not place its monsters, does not use Quick Hand or the Reserve. A thing it does not use reads as the cost of carrying it.
- **Indications only:** no approval of a rule or a number.
