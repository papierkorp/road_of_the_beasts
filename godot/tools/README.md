# Tools

Headless tools of the Godot project. Call them from the project folder:

```
<godot> --headless --path godot -s tools/<tool>.gd -- <arguments>
```

| File | Purpose |
|---|---|
| `tasks.gd` | Writes and checks the task table of [docs/temp_todo.md](../../docs/temp_todo.md) from the folders under `docs/todo/` ([Task folder](#task-folder)). |
| `portraits.gd` | Working pictures: renders the body of every species, with the sign of its Element, to `figures/monsters/<id>.png`. A picture that is there stays (painted ones are not overwritten) unless `-- all` is given. Needs a real renderer, not `--headless`; then import the project once so that the `.import` files exist. |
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

## Models in Blender

`tools/blender/` makes the motion of a monster in its `.glb` ([T79](../../docs/todo/open/monsters/T79-motion-baked-into-the-models.md)). `motion.py` holds the helpers (read the clips, turn bones about a direction of the world, write new keys, export; `still` starts a new clip from the first pose of another, `sway` leans and waves bones, `posed` makes a clip from key poses, as an attack, `unturn` takes a turn of the parents off the armature); one script per model sits beside it (`nightcoil.py`). A part a model lacks is added there as a mesh on bones of its own: the tongue of `reedtoad.py`, drawn in to a speck in every clip but Attack, coloured by a small texture (the game lights a model by its texture; Godot lays it beside the model on import, `reedtoad_tongue.png`); its `.import` has no LODs, which Godot picks by the speck at rest. `attacks.py` holds the attack of every model on the ground (T76), one function per model; a model with a script of its own calls it, the others run it: `-- <in> <out> <model>`. `casts.py` makes `Cast` (a style per model) and `Charge` (the held wind-up of the model's `Attack`) of every model (T80); it runs on the finished file, replaces only these two clips, and runs again after a model's own script: `-- <in> <out> <model>`. Blender 4.5 (the scripts use `action.fcurves`, which Blender 5 no longer has).

- Make: `blender -b --python tools/blender/<model>.py -- figures/monsters/<model>.glb <out.glb>`; write to a temporary file first, never over the original before the check.
- Look: `blender -b --python tools/blender/preview.py -- <glb> <clip> <out_prefix> top|side|x|-x <frames>` renders frames of a clip; `side` looks at the front of the model, `x` at its left side (`ORTHO` and `CZ` in the environment set the frame).
- Check: `godot --headless --path godot --script res://tools/blender/check_glb.gd -- <a.glb> <b.glb>` prints bones, size, textures and the clips with their biggest turn; the size, bones and texture must stay as they were, the clips must carry the standard names (`MonsterBody.CLIPS`). A model whose armature Tripo turned (abysskraken, ashbloom, silkbrood) comes out of the export with x and z of its size swapped though it stands the same in every clip: then compare where its bones are in a clip, not the size.
- Then copy over the model, run `godot --headless --path godot --import`, look at it in the game.
- `hang.py` lifts a model that flies or floats (`-- <in> <out> <lift> <bob> [walk_beats]`); `lift_check.gd -- <original> <new>` shows the lift per clip.
- `rig.py` makes a rig from a mesh by hand (`hookvine.py`, `bladebamboo.py`, `rootcrag.py`, `seedspinner.py`): the bones are given as a table, the weights come from the distance along the surface (points of a seam count as one, since a hook and a claw touch). `hookvine.py` rigs a mesh without bones (the file of Tripo before its rigger), `bladebamboo.py` takes the mesh of a file whose Tripo rig is wrong (stalk bones of a tenth of the length, its legs in one line) and rigs it anew; all make `Idle`, `Walk`, `Hit` and `Death`, and `Attack`, `Cast` and `Charge` come from `attacks.py` and `casts.py`. `-- <file.glb> <out.glb>`; the files they started from lie in `road_of_the_beasts_model_sources` as `hookvine_original.glb`, `bladebamboo_original.glb`, `rootcrag_original.glb` and `seedspinner_original.glb`. A piece of the mesh that no bone reaches along the surface (floating foliage) takes its weights by the straight line. Check stretched edges per clip before the pictures (a point bound to the wrong bone shows as a long thin streak).
- `tip_path.py` measures how far the end of a bone travels in a clip; use it to keep a wave small (the turns of a chain add up).
- The original of a model is the input of its script; a script run on its own result applies the motion twice. The originals of the models made so far lie in `C:\Users\markus\Documents\road_of_the_beasts_model_sources\` (outside the repository) and in Git LFS, in the last commit before their script ran: `git show <commit>:godot/assets/monster/<model>.glb | git lfs smudge > <file>`; driftwisp `75d763d`, windwraith `968a3d7`, bladesoul `7f526a7`, nightcoil and bloomwing `813f80e`, abysskraken and ashbloom `cc395fb`, gravecrawler, silkbrood and mistray `f2a5d55`. Reedtoad `7854b5c`. Thornback, tidestele and raincrane are as received in `32ffea7`; dunecrawler (`dunecrawler.py`: skeleton moved into the mesh, new weights, all clips; then `casts.py`) lies as received in the sources folder; dustvulture (`dustvulture.py`: from the FBX in the sources folder `dustvulture/`, skeleton, weights, clips, lighter texture; then `casts.py`); razorcrow (`razorcrow.py`: the clips of dustvulture.py on its own joints and weights; then `casts.py`; the received `.glb` lies in the sources folder); the models with only an attack are as received in the commit before T76. Of duskbat and emberspit only the made file is in the repository (`32ffea7`): `duskbat.py --wings-only` and `emberspit.py` take that. Copy a model there before its script runs over it.
