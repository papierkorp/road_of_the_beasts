# T101 · The style of the world next to the monsters

**Decided:** the camera at 60° and muted pixel art as the direction, in pixel style 1 (sage, olive, slate), all working values ([decisions.md](../../../decisions.md), Overworld: the camera at 60°, the look of the world, the world is not made dark).
**Built/Measured:** the map `world_demo.tscn` (Overworld → a look) in this look alone, the pictures in `overworld/map/pictures/`; the figures rendered at 45° and not stretched, in every place (`WorldMeasure`); everything in pixels of one size (`Pixels`), the view by `Glide`, in the house, the inner world and the monster room too. The user has walked the map and likes it. The house and the inner world hold no pictures of an earlier look any more, only placeholders and the three grounds of the map.
**Waiting for:** the first new pictures in the inner world and a room (T104, T105), to see whether the look holds there too.
**Prerequisites:** none.
**Sources:** [pixel_style.md](../../../concept_art/pixel_style.md); the user's feedback: the pixel houses are liked; the first grass was restless and dark.

## For the user to decide

1. **The look as a whole:** liked on the map; whether it holds in the house and the inner world once their pictures are made.

## To confirm (chosen without the user)

- The sizes in the trial map: rock 1.4, bush 1.0, sign 0.65 squares wide; one ground picture over 5 squares (`WorldMap.GROUND_SPAN`); the edge of a rise is the path picture; the grounds mended as listed in [pixel_style.md](../../../concept_art/pixel_style.md).
- The map closed at its left and right edge with four trees each, where the regions beside it were.
- The pixels of 1.8 (`Pixels.BLOCK`), as large as in the window the user judged; the figures in 85 % of their colour, lit from above, a dark line one pixel wide; paper figures stay smooth. The view: `Glide.SPEED`, `Glide.END`.

## To do

1. The pictures: T104.
2. Whether the board of the battle follows into this look ([board.md](../../../concept_art/board.md)).
3. If a calmer ground is not enough: a shader that lifts and calms the ground (blend toward a mid-tone), tried without new pictures.

**Done when:** the user has confirmed the look and chosen the monsters' treatment, and the decision stands in the style rows of `docs/decisions.md`.
