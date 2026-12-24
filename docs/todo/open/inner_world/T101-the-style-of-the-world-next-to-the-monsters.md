# T101 · The style of the world next to the monsters

**Decided:** the camera at 60° and muted pixel art as the direction, in pixel style 1 (sage, olive, slate), all working values ([decisions.md](../../../decisions.md), Overworld: the camera at 60°, the look of the world, the world is not made dark).
**Built/Measured:** the trial map `world_demo.tscn` (Overworld → a look) has three regions side by side: the old look (house of the earlier trial), pixel style 1 and pixel style 2, each with its pictures and grounds (`overworld/map/pictures/style_1/`, `style_2/`), the figures rendered at 45° and not stretched, in every place (`WorldMeasure`; `WorldDemo.regions`, `region_names`), in four looks (`BodyFigure.LOOKS`: smooth, for comparison; fine pixels; everything in pixels, the figures with muted colours and a dark line; the same in finer pixels, keys `world_look` and `world_look_back`); the pictures are cut from the generated ones and the grounds mended (water drift out, path band mirrored, path colour muted in style 1). The calmer grass, water and path of the second try are in both pixel regions (rendered and viewed: moss reads calm and natural, sage stays pale; trees, rocks and tall grass are very dark on the lighter grounds; grey remains of the cut-out show between the branches of the trees and shrubs). The dark stele, lantern, jar and ground of the earlier test are still in the inner world.
**Waiting for:** the user steps through the looks of the figures (L, Shift + L) while walking and picks one.
**Prerequisites:** none.
**Sources:** [pixel_style.md](../../../concept_art/pixel_style.md); the user's feedback: the pixel houses are liked in both looks, the grass is restless in both, and it is dark again.

## For the user to decide

1. **The monsters beside pixel pictures:** whether the look with everything in pixels is taken, and in which size of pixels (third or fourth look); how dark the figures and their line are. The user sees potential in it.
2. **Houses, trees and shrubs:** they stay pictures, or become 3D models. Draft recommendation: pictures, as they never turn; a model only for what turns or moves.

## To confirm (chosen without the user)

- The sizes in the trial map: rock 1.8, bush 1.4, sign 0.9 squares wide; one ground picture over 5 squares (`WorldMap.LOOK_SPAN`); the edge of a rise is the path picture; the grounds mended as listed in [pixel_style.md](../../../concept_art/pixel_style.md); tall grass the beige-black one.
- The pixels of 2 (rounded to whole pixels of the screen); the figures in 85 % of their colour, lit from above; the camera glides after the tamer by whole pixels of the screen and comes to rest soon (a quarter of a second after a short step) (`WorldDemo._glide`; stopping at once made the user dizzy, gliding by parts of a pixel made the pictures crawl for a second; the interior and the inner world still do); a dark line one pixel wide; paper figures stay smooth.

## To do

1. Prompts for lighter trees, shrubs, rocks and tall grass in style 1; the grey remains between the branches out of the pictures in use.
2. Once a look is picked: the other looks and their keys deleted. The pictures of the world made again at 60° in style 1 (things, grounds, house sizes), the ground rules of [concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules) and T73 and T98 rewritten for it.
3. If a calmer ground is not enough: a shader that lifts and calms the ground (blend toward a mid-tone), tried without new pictures.
4. A pixel grid for everything (one pixel size for houses, grounds, figures).
5. The regions and pictures of the looks not chosen deleted, once style 1 is confirmed in the game.

**Done when:** the user has confirmed the look and chosen the monsters' treatment, and the decision stands in the style rows of `docs/decisions.md`.
