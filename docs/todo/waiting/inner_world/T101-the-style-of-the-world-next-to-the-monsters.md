# T101 · The style of the world next to the monsters

**Decided:** the camera at 60° and muted pixel art as the direction, both working values; the style is not chosen between the two palettes ([decisions.md](../../../decisions.md), Overworld: the camera at 60°, the direction of the look, the world is not made dark).
**Built/Measured:** the trial map `world_demo.tscn` (Overworld → a look) has three regions side by side: the old look (house of the earlier trial), pixel style 1 and pixel style 2, each with its pictures and grounds (`overworld/map/pictures/style_1/`, `style_2/`), the figures at 60° (`WorldDemo.pitch`, `regions`, `region_names`); the pictures are cut from the generated ones and the grounds mended (water drift out, path band mirrored, path colour muted in style 1). The calmer grass, water and path of the second try are in both pixel regions (rendered and viewed: moss reads calm and natural, sage stays pale; trees, rocks and tall grass are very dark on the lighter grounds; grey remains of the cut-out show between the branches of the trees and shrubs). The dark stele, lantern, jar and ground of the earlier test are still in the inner world.
**Waiting for:** the user walks the three regions and says which look, and whether the smooth 3D monsters fit beside the pixel pictures.
**Prerequisites:** none.
**Sources:** [pixel_style.md](../../../concept_art/pixel_style.md); the user's feedback: the pixel houses are liked in both looks, the grass is restless in both, and it is dark again.

## For the user to decide

1. **Which look:** style 1, style 2 or the old one; or a mix (things of one, grounds of the other).
2. **The monsters beside pixel pictures:** the 3D figures stay smooth, or they are pixelated (a low render size and a fixed palette, a shader without new pictures). Draft recommendation: try the shader on one monster first.
3. **The red accent** of style 2: kept where it falls, or asked for at doors and cloth only.

## To confirm (chosen without the user)

- The sizes in the trial map: rock 1.8, bush 1.4, sign 0.9 squares wide; one ground picture over 5 squares (`WorldMap.LOOK_SPAN`); the edge of a rise is the path picture; the grounds mended as listed in [pixel_style.md](../../../concept_art/pixel_style.md); tall grass the beige-black one.
- The old look in the trial map keeps the house with lanterns (`house.png`) and, at 60°, figures made for pictures at 45°.

## To do

1. After the user's choice: `VIEW_PITCH` to 60 for all places, the pictures of the world made again at 60° in the chosen look (things, grounds, house sizes), the ground rules of [concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules) and T73 and T98 rewritten for it.
2. If a calmer ground is not enough: a shader that lifts and calms the ground (blend toward a mid-tone), tried without new pictures.
3. A pixel grid for everything (one pixel size for houses, grounds, figures), once the look is chosen.

**Done when:** the user has chosen the look and the monsters' treatment, and the decision stands in the style rows of `docs/decisions.md`.
