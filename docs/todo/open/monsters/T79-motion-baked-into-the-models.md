# T79 · Motion Baked into the Model Files

**Decided:** the motion of a monster, its lift and the faults of its mesh are made in its model file; Godot code for models and animations is kept as small as it can be; code only does what depends on the moment ([decisions.md](../../../decisions.md), Way of Working). Python scripts for Blender are allowed in `godot/tools/blender/`. Every model has `Walk` (a flier beats its wings in it); water monsters also get `Swim`; raincrane walks on its feet. The clip names stay the standard ones (`Idle`, `Walk`, `Attack`, `Hit`, `Death`; `Swim` extra).
**Built/Measured:** the way is in [tools/README.md](../../../../godot/tools/README.md#models-in-blender): `motion.py` helpers, `hang.py`, one script per model, `preview.py` (renders frames), `tip_path.py`, `check_glb.gd`, `lift_check.gd`. Done: nightcoil (`Walk` sway, `Idle` curl, `Bite` → `Attack`, a `Death` of its own), duskbat (turned to +z, hung, wings beat once a clip between the rest pose and 8° to 15° above it, black cuffs at the wing tops cut off the mesh), bloomwing (calm `Idle`, `Walk` a hard beat with the legs still, a `Death` of its own, hung), emberspit, mistray (hung), driftwisp, windwraith, bladesoul (hung, a glide as `Walk`), abysskraken, gravecrawler, ashbloom, silkbrood, thornback (T78); every model attacks in its own style (T76). The `Attack`, `Hit` and `Death` of the seven that hang were looked at as pictures: all read and end low; the attacks of emberspit, windwraith and driftwisp are small (T76). Checked by numbers and by pictures, not played. The turns of the bones of a chain add up: a wave needs few degrees a bone and a short wavelength. A bone that looks right in numbers can look wrong: render before it goes in.
**Prerequisites:** —
**Sources:** T75, T76, T77, T78

## To confirm (chosen without the user)

- Snakes: a wave through the whole body in `Walk` and a lazy curl of the tail tip in `Idle`; swarms: the small creatures move on their own, each with its own phase.
- Walks and attacks may be large and plain; the weak clips are raised (T78).
- What cannot be baked: the turn toward a target and the lean into a diagonal step depend on the direction and stay in code; a head that leads the turn is made by code on the bone `head`.
- The originals lie outside the repository (`C:\Users\markus\Documents\road_of_the_beasts_model_sources\`) and in Git LFS ([tools/README.md](../../../../godot/tools/README.md#models-in-blender)); duskbat's first original is lost, its versions are kept.

## To do

- Per model the style of announcing (T77), as far as the file can carry it.
- `Swim` for the water monsters (made, used once water squares exist).

**Done when:** every model hangs, walks and strikes by its own clips from its file, the code only carries it, and the user has seen them.
