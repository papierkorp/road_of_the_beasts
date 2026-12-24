# T104 · Every picture in the pixel look

**Decided:** every picture of the world is brought into the look of [pixel_style.md](../../../concept_art/pixel_style.md) once, piece by piece with new prompts and pictures; from then on only pictures that fit in style and view come in ([decisions.md](../../../decisions.md), Overworld).
**Built/Measured:** the game shows every picture in pixels of one size (`Pixels`) and the earlier ones with 60 % of their colour. Tried on six earlier pictures: 16 colours each, or pixels 1.7 times as large, change little; the soft painted shading, the pale stone and the view stay. So the pictures have to be made again, not filtered.
**Prerequisites:** none; the look is a working value (T101), so the first group is small and looked at in the game before the next.
**Sources:** the user: most things in the inner world still look sharp; a plan is needed so that pictures fit in the future.

## To confirm (chosen without the user)

- **The way of a picture into the game** in five steps ([pixel_style.md](../../../concept_art/pixel_style.md#the-way-of-a-picture-into-the-game)), and the order of the groups below.
- A picture that fits by eye stays, even if it is an earlier one.

## To do

1. **The intake** (the agent, before group 1 is built in): one tool that cuts a picture out, crops it, brings it to its size in squares, measures it and lays it on a sheet in the game beside the reference things and the tamer. The rules of `godot/tools/picture_rules.gd` changed from 45° and Bright to this look, and widened from the inner world to the map and the house; every earlier picture stands in the list of exceptions (`KNOWN`), which only shrinks.
2. **One template for the prompts:** the prompts of `docs/concept_art/inner_world/` and `overworld/` rewritten group by group from the template, each checked by the test for the sentences of view, light, background and style.
3. **The groups,** each: prompts, pictures by the user, intake, a look in the game:

| Group | What | Prompts |
|---|---|---|
| 1 | Map: pine, broadleaf tree, shrub, boulder, tall grass | written |
| 2 | House: wall, rug; then the furniture that does not fit by eye | wall and rug written |
| 3 | Grounds of the inner world: cliff, scree, soil, heath, forest, sand, moss, paving, gravel | to write |
| 4 | Landmarks (8) and the array anchor: the palest and smoothest | to write |
| 5 | Buildings of the inner world (14) | to write |
| 6 | Decorations (14) | to write |

4. At the end: `COLOUR_KEPT` and the pictures of the earlier look deleted.

**Done when:** every picture of the map, the house and the inner world passes the rules without an exception, and the user has seen each group in the game.
