# The Inner World

Prompts of the pictures of the inner world ([rules](../../inner_world/inner_world.md)). The look, the views and the sizes: [overworld.md](../overworld.md).

**Status: draft, untried.** The file names are a draft; the pictures lie in `godot/overworld/inner_world/pictures/`. Until a picture is in, the game shows coloured squares and blocks.

**Made:** each prompt says **Done** (its picture is in the game) or **Open**.

- **Reference picture:** every prompt gets `godot/overworld/map/pictures/ground_grass.png` as the style reference.
- **View:** set by the prompt alone, no reference picture of the view; a picture in the wrong view is generated again. The standard of the pictures is rule 14 of [overworld.md](../overworld.md#ground-rules), checked by `godot/tools/picture_check.gd`.
- **Already there:** garden grass, path and water are the meadow's `ground_grass.png`, `ground_path.png`, `ground_water.png`.

## Files, in the Order to Make Them

| Order | File | What | Placeable in the build | Pictures done |
|---|---|---|---|---|
| 1 | [grounds.md](grounds.md) | 9 grounds | yes | 9 of 9 |
| 2 | [buildings.md](buildings.md), 1 and 2 | cauldron, forging furnace | yes | 2 of 2 |
| 3 | [arrays.md](arrays.md) | the array anchors, one for each zone | yes | 1 of 11 |
| 4 | [landmarks.md](landmarks.md) | 8 landmarks | yes | 8 of 8 |
| 5 | [buildings.md](buildings.md), from 3 | the other 12 buildings | yes | 12 of 12 |
| 6 | [deco.md](deco.md) | decoration | all | 14 of 14 |
