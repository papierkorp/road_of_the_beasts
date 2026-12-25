# T98 · Things that sit in the world

**Decided:** the world must look like one family, not only the decorations: one view (60°), one light, one look for every picture, and what the game can do is done in the game ([overworld.md](../../../concept_art/overworld.md#ground-rules) rule 14, a working value). Pictures that do not fit are taken out ([decisions.md](../../../decisions.md), Overworld).
**Built/Measured:** in the inner world, as drafts: a soft cast shadow under every building, landmark and decoration, driven by a sun (`SUN_*`, `SHADOW_*` in `inner_world.gd`), a dark line of the same weight on screen round each of them (`thing_outline.gdshader`, `OUTLINE_WIDTH`), everything in pixels of one size (`Pixels`), and a ground that keeps its size (`WANDER`). The likely causes of the misfit: the earlier pictures were painted smoothly and seen from about 10° to 75°, many nearly from the front, so that a thing with a footprint of 2 × 2 squares showed no depth. They are deleted; all things of the inner world are placeholders.
**Waiting for:** the first new pictures of the inner world (T104), looked at in the build view.
**Prerequisites:** the look and the camera of the world (T101).
**Sources:** the user: decorations look out of place, though better since the look was changed; the landmarks fit the homes neither in style nor in size.

## To confirm (chosen without the user)

- The dark line of 1.5 pixels at 85 %, not round fences and anchors.
- The shadow driven by a sun (`_set_sun(dir, reach, dark)`): default to the lower right (rule 8), reach 0.30, darkness 1.0. Nothing calls it yet; the day and night clock will.

## To do

1. What ties the rooms together (T105: one light over everything, dark where a thing meets the ground, a thing that goes on into its surroundings instead of ending on them) carried over to the inner world, once the user likes it in the smithy.
2. **The size of the landmarks:** 2 × 2 squares and about 1.6 high cover about three rows of a home of 4 × 4 on screen. Looked at with the first new landmark; then the user decides whether the landmark, the smallest home or the height changes.
3. When the game clock exists, call `_set_sun` from it.

**Done when:** the user says that decorations, landmarks and buildings belong together in the build view, or that the remaining difference is accepted.
