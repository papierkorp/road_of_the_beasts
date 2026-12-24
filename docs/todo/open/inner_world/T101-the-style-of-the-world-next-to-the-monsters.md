# T101 · The style of the world next to the monsters

**Decided:** the camera at 60° and muted pixel art as the direction, in pixel style 1 (sage, olive, slate), all working values ([decisions.md](../../../decisions.md), Overworld: the camera at 60°, the look of the world, the world is not made dark).
**Built/Measured:** the trial map `world_demo.tscn` (Overworld → a look) has three regions side by side: the old look (house of the earlier trial), pixel style 1 and pixel style 2, each with its pictures and grounds (`overworld/map/pictures/style_1/`, `style_2/`), the figures rendered at 45° and not stretched (`WorldDemo.pitch`, `figure_stretch`, `figure_size`; `regions`, `region_names`); the pictures are cut from the generated ones and the grounds mended (water drift out, path band mirrored, path colour muted in style 1). The calmer grass, water and path of the second try are in both pixel regions (rendered and viewed: moss reads calm and natural, sage stays pale; trees, rocks and tall grass are very dark on the lighter grounds; grey remains of the cut-out show between the branches of the trees and shrubs). The dark stele, lantern, jar and ground of the earlier test are still in the inner world.
**Waiting for:** the user looks at the figures without the stretch, and says whether the smooth 3D monsters fit beside the pixel pictures.
**Prerequisites:** none.
**Sources:** [pixel_style.md](../../../concept_art/pixel_style.md); the user's feedback: the pixel houses are liked in both looks, the grass is restless in both, and it is dark again.

## For the user to decide

1. **The monsters beside pixel pictures:** the 3D figures stay smooth, or they are pixelated (a low render size and a fixed palette, a shader without new pictures). Draft recommendation: try the shader on one monster first.

## To confirm (chosen without the user)

- The sizes in the trial map: rock 1.8, bush 1.4, sign 0.9 squares wide; one ground picture over 5 squares (`WorldMap.LOOK_SPAN`); the edge of a rise is the path picture; the grounds mended as listed in [pixel_style.md](../../../concept_art/pixel_style.md); tall grass the beige-black one.
- The figures: at 60° the stretch 1 / cos(angle) drew them twice as high as rendered and they looked elongated; in the trial map they are rendered at 45°, shown without a stretch and 1.2 times as large, though the pictures are at 60°.

## To do

1. Prompts for lighter trees, shrubs, rocks and tall grass in style 1; the grey remains between the branches out of the pictures in use.
2. Once the figures are confirmed: the same angle, stretch and size for all places (interior, inner world, monster room still stretch by 1.41), the pictures of the world made again at 60° in style 1 (things, grounds, house sizes), the ground rules of [concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules) and T73 and T98 rewritten for it.
3. If a calmer ground is not enough: a shader that lifts and calms the ground (blend toward a mid-tone), tried without new pictures.
4. A pixel grid for everything (one pixel size for houses, grounds, figures).
5. The regions and pictures of the looks not chosen deleted, once style 1 is confirmed in the game.

**Done when:** the user has confirmed the look and chosen the monsters' treatment, and the decision stands in the style rows of `docs/decisions.md`.
