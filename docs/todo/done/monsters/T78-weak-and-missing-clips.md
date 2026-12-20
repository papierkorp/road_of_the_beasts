# T78 · Weak and Missing Clips of Models

**Closed:** fulfilled: the user accepted the motions as built; what strikes later gets a new task.
**Decided:** every fault is mended in the model file ([T79](../../open/monsters/T79-motion-baked-into-the-models.md)), with Blender; the clip names stay the standard ones.
**Built/Measured:** a script per model in `godot/tools/blender/`, checked by numbers and rendered pictures, not played: driftwisp gets a `Walk` (a glide: the body leans 16° into the way, legs and arms trail and wave); windwraith and bladesoul get the same glide in place of their `Walk`; nightcoil gets a `Death` (the neck rears, falls forward to the ground, the head rolls on its side, the tail twitches); abysskraken crawls (each arm lifts in a wave, even and odd arms by turns, up to 29°); gravecrawler sends a wave from the head back along the body and its three riders sway each on their own; ashbloom rocks above its roots, nods and swings its vines; silkbrood's four small spiders scurry each on their own (hops, turns to the sides). Thornback is audited (18 bones, all five clips, on the ground, turned to the front by the code) and gets a `Hit` of its own (the head jerks, the body jolts back) and a slow breath of neck and head in `Idle` (`thornback.py`).
**Prerequisites:** —
**Sources:** audit of the 24 models (rotation of every bone against the first key, in degrees)

## To confirm (chosen without the user)

- The sizes of the new motions (lean, waves, degrees in the scripts) are guesses by eye.
- Leechtide's `Walk` is kept: 30 of its bones already turn more than 10°.

**Done when:** every model has a `Walk` that reads as its way of moving, and thornback's `Hit` reads, judged by the user.
