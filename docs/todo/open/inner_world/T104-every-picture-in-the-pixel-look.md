# T104 · Every picture in the pixel look

**Decided:** every picture of the world is brought into the look of [pixel_style.md](../../../concept_art/pixel_style.md) once, piece by piece with new prompts and pictures; from then on only pictures that fit in style and view come in ([decisions.md](../../../decisions.md), Overworld).
**Built/Measured:** 117 complete prompts for the map, the house and the inner world, checked by a test for the sentences of view, light, background and style and for gaps; tried so far: the trees, the shrub, the boulder and the tall grass of the map, all usable at the first try and in the game (rendered and viewed). The game shows every picture in pixels of one size (`Pixels`) and the earlier ones with 60 % of their colour. Tried on six earlier pictures: 16 colours each, or pixels 1.7 times as large, change little; the soft painted shading, the pale stone and the view stay. So the pictures have to be made again, not filtered.
**Prerequisites:** none; the look is a working value (T101), so the first group is small and looked at in the game before the next.
**Sources:** the user: most things in the inner world still look sharp; a plan is needed so that pictures fit in the future.

## To confirm (chosen without the user)

- **The way of a picture into the game** in five steps ([pixel_style.md](../../../concept_art/pixel_style.md#the-way-of-a-picture-into-the-game)), and the order of the groups below.
- A picture that fits by eye stays, even if it is an earlier one.
- The things and colours in the new prompts: those of the earlier pictures with muted colours; the background light magenta, cyan or orange, whichever is not in the thing; one ground picture over 5 × 5 squares also in the inner world.

## To do

1. **The intake:** `godot/tools/picture_intake.gd` cuts a picture out, crops and measures it; still to do: the range a picture has to lie in. The picture rules of `godot/tools/picture_rules.gd` changed to this look (the prompt rules are), and widened from the inner world to the map and the house; every earlier picture stands in the list of exceptions (`KNOWN`), which only shrinks.
2. **The groups,** each: pictures by the user from the complete prompts, intake, a look in the game; in the order of [pixel_style.md](../../../concept_art/pixel_style.md#the-prompts-in-the-order-to-make-them): map, house, grounds, landmarks and array anchor, buildings, decorations.
3. The prompts of the other regions and of the town buildings (`docs/concept_art/overworld/`: `mountain/`, `desert/`, `snow/`, `buildings/`) are of the earlier look; written again, complete, before a region is made.
4. At the end: `COLOUR_KEPT` and the pictures of the earlier look deleted.

**Done when:** every picture of the map, the house and the inner world passes the rules without an exception, and the user has seen each group in the game.
