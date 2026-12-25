# Raw Files

What the game is made from and does not load: the models as they were received, the Blender scripts that make the finished ones, large source pictures. The finished files lie in `godot/`, as Godot loads those (a `.glb` is the file the game shows). Everything goes through Git LFS ([.gitattributes](../.gitattributes)). Call the scripts from the root of the repository.

| Folder | What it holds |
|---|---|
| `models/` | `<species>_original.glb`: a model before its script ran |
| `blender/` | the scripts, one for each model, and their helpers |
| `pictures/` | generated pictures in full size, before they were cut and scaled for the game |

## The Originals (`models/`)

- **The original of a model is the input of its script;** a script run on its own result applies the motion twice. Put a new model here before its script runs.
- **Thornback, Tidestele and Raincrane** are as received. Of **Duskbat and Emberspit** only the made file is there: `duskbat.py --wings-only` and `emberspit.py` take that.
- **Missing** (they lay in `Documents\road_of_the_beasts_model_sources\` of the user's Windows machine; the repository holds only the finished model): Bladebamboo, Dunecrawler, Dustvulture (an FBX, `dustvulture/`), Gloomcap, Hookvine, Mossidol, Razorcrow, Rootcrag, Seedspinner, Stoneward, Tombwarrior.

## Models in Blender (`blender/`)

`raw/blender/` makes the motion of a monster in its `.glb` ([T79](../docs/todo/open/monsters/T79-motion-baked-into-the-models.md)). `motion.py` holds the helpers (read the clips, turn bones about a direction of the world, write new keys, export; `still` starts a new clip from the first pose of another, `sway` leans and waves bones, `posed` makes a clip from key poses, as an attack, `unturn` takes a turn of the parents off the armature); one script per model sits beside it (`nightcoil.py`). A part a model lacks is added there as a mesh on bones of its own: the tongue of `reedtoad.py`, drawn in to a speck in every clip but Attack, coloured by a small texture (the game lights a model by its texture; Godot lays it beside the model on import, `reedtoad_tongue.png`); its `.import` has no LODs, which Godot picks by the speck at rest. `attacks.py` holds the attack of every model on the ground (T76), one function per model; a model with a script of its own calls it, the others run it: `-- <in> <out> <model>`. `casts.py` makes `Cast` (a style per model) and `Charge` (the held wind-up of the model's `Attack`) of every model (T80); it runs on the finished file, replaces only these two clips, and runs again after a model's own script: `-- <in> <out> <model>`. Blender 4.5 (the scripts use `action.fcurves`, which Blender 5 no longer has).

- Make: `blender -b --python raw/blender/<model>.py -- godot/look/figures/monsters/<model>.glb <out.glb>`; write to a temporary file first, never over the original before the check.
- Look: `blender -b --python raw/blender/preview.py -- <glb> <clip> <out_prefix> top|side|x|-x <frames>` renders frames of a clip; `side` looks at the front of the model, `x` at its left side (`ORTHO` and `CZ` in the environment set the frame).
- Check: `godot --headless --path godot --script res://tools/models/check_glb.gd -- <a.glb> <b.glb>` prints bones, size, textures and the clips with their biggest turn; the size, bones and texture must stay as they were, the clips must carry the standard names (`MonsterBody.CLIPS`). A model whose armature Tripo turned (abysskraken, ashbloom, silkbrood) comes out of the export with x and z of its size swapped though it stands the same in every clip: then compare where its bones are in a clip, not the size.
- Then copy over the model, run `godot --headless --path godot --import`, look at it in the game.
- `hang.py` lifts a model that flies or floats (`-- <in> <out> <lift> <bob> [walk_beats]`); `lift_check.gd -- <original> <new>` shows the lift per clip.
- `rig.py` makes a rig from a mesh by hand (`hookvine.py`, `bladebamboo.py`, `rootcrag.py`, `seedspinner.py`): the bones are given as a table, the weights come from the distance along the surface (points of a seam count as one, since a hook and a claw touch). `hookvine.py` rigs a mesh without bones (the file of Tripo before its rigger), `bladebamboo.py` takes the mesh of a file whose Tripo rig is wrong (stalk bones of a tenth of the length, its legs in one line) and rigs it anew; all make `Idle`, `Walk`, `Hit` and `Death`, and `Attack`, `Cast` and `Charge` come from `attacks.py` and `casts.py`. `-- <file.glb> <out.glb>`; the files they started from are `hookvine_original.glb`, `bladebamboo_original.glb`, `rootcrag_original.glb` and `seedspinner_original.glb`. A piece of the mesh that no bone reaches along the surface (floating foliage) takes its weights by the straight line. Check stretched edges per clip before the pictures (a point bound to the wrong bone shows as a long thin streak).
- `tip_path.py` measures how far the end of a bone travels in a clip; use it to keep a wave small (the turns of a chain add up).
