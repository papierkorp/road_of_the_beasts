# T75 · Fliers and Floaters Hang in the Air

**Decided:** every new monster is checked for this when its model comes in (flier, floater, or on the ground); the lift is made in the model file, not in code ([T79](../../open/monsters/T79-motion-baked-into-the-models.md)).
**Built/Measured:** seven models hang in the air in every clip of their file (`godot/tools/blender/hang.py`, `bloomwing.py`, `duskbat.py`; driftwisp, windwraith and bladesoul by their own scripts, which also make their glide): emberspit, bloomwing, mistray, driftwisp, windwraith, bladesoul, duskbat. Lift 0.23 to 0.39 of the model (about 1 long), `Idle` rises and sinks, `Death` comes down first (bloomwing got a `Death` of its own). The hips of every clip were measured against the original. The code table `MODEL_HOVER` is gone. Not seen in a battle.
**Waiting for:** the user looks at the seven models in a battle and in the overworld.
**Prerequisites:** —
**Sources:** audit of the 22 models

## To confirm (chosen without the user)

- The heights are guesses by eye of the agent (working values; to change them the script runs again on the original, which lies in `C:\Users\markus\Documents\road_of_the_beasts_model_sources\`).
- Raincrane (a wading crane that walks on legs), abysskraken (aquatic) and thornback (tortoise) stay on the ground.

## To do

- Look at the seven; set the heights.
- Every new model: decide flier, floater or ground at once.

**Done when:** the user has seen the seven hang and float and the heights are set.
