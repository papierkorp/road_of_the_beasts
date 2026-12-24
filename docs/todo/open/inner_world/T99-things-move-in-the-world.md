# T99 · Things move in the world

**Decided:** the world is too still (only the monsters move); effects are written as reusable code outside the inner world, so any scene can use them.
**Waiting for:** nothing.
**Prerequisites:** none; the sun of T98 (`_set_sun`) and the game clock later drive the wind.
**Sources:** user feedback on the build view: nothing stirs except the monsters (fire in the furnace, swaying flowers were named as examples).

## To confirm (chosen without the user)

- **Where:** a folder `godot/effects/` with one small script or shader per effect, no knowledge of the inner world; the inner world only attaches them to a picture node by the id of the thing.
- **The first set:** wind sway (a vertex shader: the foot stays, the top swings, a phase per thing; bamboo, plum tree, bonsai, banners of the wind gate), flicker (a light that pulses; furnace, lantern), three particle effects (smoke of the incense, steam of the teapot and the cauldron, ripples and leaves on water).
- **Strength:** quiet; motion draws the eye, so nothing moves fast or wide.

## To do

1. Write the effects in `godot/effects/` with parameters (strength, speed, phase) and a short comment each.
2. A table in `inner_world.gd` (or a data file): id of a thing → its effects.
3. Look at it in the build view; tune the strengths with screenshots (a window is allowed only when the user allows it).
4. Add the effects folder to the README of Godot.

**Done when:** the first set runs on the things named above and the user says the world feels alive enough, or names what is missing.
