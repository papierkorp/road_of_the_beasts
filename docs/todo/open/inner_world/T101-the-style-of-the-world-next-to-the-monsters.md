# T101 · The style of the world next to the monsters

**Decided:** the camera at 60° and muted pixel art as the direction, in pixel style 1 (sage, olive, slate), all working values ([decisions.md](../../../decisions.md), Overworld: the camera at 60°, the look of the world, the world is not made dark).
**Built/Measured:** the trial map `world_demo.tscn` (Overworld → a look) has three regions side by side: the old look (house of the earlier trial), pixel style 1 and pixel style 2, each with its pictures and grounds (`overworld/map/pictures/style_1/`, `style_2/`), the figures rendered at 45° and not stretched, in every place (`WorldMeasure`; `WorldDemo.regions`, `region_names`), and everything in pixels of one size (`Pixels`), the view by `Glide`, in the house, the inner world and the monster room too; the earlier pictures of the house and the inner world with 60 % of their colour (`COLOUR_KEPT`), the inner world on the grass, path and water of style 1; the pictures are cut from the generated ones and the grounds mended (water drift out, path band mirrored, path colour muted in style 1). The calmer grass, water and path of the second try are in both pixel regions (rendered and viewed: moss reads calm and natural, sage stays pale; trees, rocks and tall grass are very dark on the lighter grounds; grey remains of the cut-out show between the branches of the trees and shrubs). The dark stele, lantern, jar and ground of the earlier test are still in the inner world.
**Waiting for:** the user walks the map, the house and the inner world and says whether the look holds everywhere; makes the pictures of the prompts “Lighter things for the world” and “Inside a house”.
**Prerequisites:** none.
**Sources:** [pixel_style.md](../../../concept_art/pixel_style.md); the user's feedback: the pixel houses are liked in both looks, the grass is restless in both, and it is dark again.

## For the user to decide

1. **The look in the house and the inner world:** whether it holds there, or needs new pictures. Draft recommendation: keep the muted pictures, make only the wall and a rug.

## To confirm (chosen without the user)

- The sizes in the trial map: rock 1.8, bush 1.4, sign 0.9 squares wide; one ground picture over 5 squares (`WorldMap.LOOK_SPAN`); the edge of a rise is the path picture; the grounds mended as listed in [pixel_style.md](../../../concept_art/pixel_style.md); tall grass the beige-black one.
- The pixels of 1.8 (`Pixels.BLOCK`), as large as in the window the user judged; the figures in 85 % of their colour, lit from above, a dark line one pixel wide; the earlier pictures in 60 % of theirs; paper figures stay smooth. The view: `Glide.SPEED`, `Glide.END`.

## To do

1. The lighter pictures of the user cut out and built in.
2. The pictures of the world made again at 60° in style 1 (things, grounds, house sizes), the ground rules of [concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules) and T73 and T98 rewritten for it.
3. If a calmer ground is not enough: a shader that lifts and calms the ground (blend toward a mid-tone), tried without new pictures.
4. A pixel grid for everything (one pixel size for houses, grounds, figures).
5. The regions and pictures of the looks not chosen deleted, once style 1 is confirmed in the game.

**Done when:** the user has confirmed the look and chosen the monsters' treatment, and the decision stands in the style rows of `docs/decisions.md`.
