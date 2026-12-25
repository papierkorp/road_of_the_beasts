# T99 · Things move in the world

**Decided:** the world is too still (only the monsters move); effects are written as reusable code outside the inner world, so any scene can use them.
**Built/Measured:** `godot/look/effects/` holds `Effects` (`material`, `padded`), the shaders `wind_sway` and `flicker` and the shared rim line `rim.gdshaderinc`; the inner world sets them by thing id (`MOTION` in `inner_world.gd`): wind on the jar, bamboo, plum tree and bonsai, flicker on the lantern, furnace and cauldron. Seen in a test scene with large sprites (the crowns sway without being cut off); not yet judged by the user in the build view.
**Waiting for:** the new pictures of these things (T104); a placeholder does not move.
**Prerequisites:** none; the sun of T98 (`_set_sun`) and the game clock later drive the wind.
**Sources:** user feedback on the build view: nothing stirs except the monsters (fire in the furnace, swaying flowers were named as examples).

## To confirm (chosen without the user)

- **Where:** a folder `godot/look/effects/` with one small script or shader per effect, no knowledge of the inner world; the inner world only attaches them to a picture node by the id of the thing.
- **The first set:** wind sway (a vertex shader: the foot stays, the top swings, a phase per thing; bamboo, plum tree, bonsai, banners of the wind gate), flicker (a light that pulses; furnace, lantern), three particle effects (smoke of the incense, steam of the teapot and the cauldron, ripples and leaves on water).
- **Strength:** quiet; motion draws the eye, so nothing moves fast or wide.

## To do

1. The three particle effects (smoke of the incense, steam of the teapot and the cauldron, ripples and leaves on water) as the same kind of reusable code in `godot/look/effects/`.
2. The banners of the wind gate (a sway of the banners only, not of the stone) and the strengths: tune with the user's eye in the build view.
3. Add the effects folder to the README of Godot (done in part: the folder and the `MOTION` table).

**Done when:** the first set runs on the things named above and the user says the world feels alive enough, or names what is missing.
