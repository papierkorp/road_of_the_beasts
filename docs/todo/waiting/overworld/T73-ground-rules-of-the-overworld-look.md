# T73 · Ground Rules of the Overworld Look

**Decided:** the ground rules as a trial, the basis of the next tests and not settled ([concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules), [decisions.md](../../../decisions.md), Overworld). Everything in the overworld demo is a trial; what is built is no argument for a rule.
**Built/Measured:** the rules in the overworld demo ([godot/README.md](../../../../godot/README.md)): figures at 45° straight from the front and stretched upright, the tamer about 1 square high, four sizes of monsters, the tamer walking freely, houses 4 × 3 and 7 × 3, outlines through houses and trees, rises without side faces, a figure rendered at the pixels it covers so a large one stays sharp, a room of 7 × 5 squares with its furniture grouped; the map laid out in the editor (`world_demo.tscn`, tiles and nodes), one block of 19 × 18 squares in the look Bright, the figures on their stronger shadow; a standing thing stops only its base, and the room is walked freely. Checked by screenshots and the tests only, not played.
**Waiting for:** houses and a town in the look of the overworld (T74): the user likes the demo so far and judges the rules and the sizes with them.
**Prerequisites:** the look and the camera of the world (T101): the camera is 60° now, the rules and pictures here still assume 45°; the real build of the overworld (T67) waits for these rules.
**Sources:** [concept_art/overworld.md](../../../concept_art/overworld.md).

## To confirm (chosen without the user)

- The table of sizes ([Sizes](../../../concept_art/overworld.md#sizes)); trees, bushes and signs set by their pictures (a tree 2.5 high and as wide, a pine 3 high and 2 wide).
- The picture of a figure stretched upward by about 1.41, so that a square of ground is square on screen at 45°.
- The size of each species with a model: small Bloomwing, Driftwisp, Leechtide, Reedtoad; large Gravecrawler, Kilnguard, Magmascale, Mistray, Mossback; huge Abysskraken; the others medium.
- 7 rows on screen instead of 8.5, as the tamer is smaller; the tamer's speed of 4 squares a second; its monster 0.95 squares behind it.
- Tall grass as three clumps a square, about 0.6 high.
- The outline of a figure behind a house or a tree: faint and dark, only where the picture in front is not clear, so what stands beside it stays as it is.
- The base that stops: a tree 0.5 × 0.3, a bush 0.65 × 0.35, a rock 0.8 × 0.45, a sign 0.3 × 0.2, a statue 0.75 × 0.45; inside 0.85 of a thing's width and a depth for each (the bed 1.85, the table 0.75).
- The shadow of a figure: 0.85 the size of the soft shadow, fully dark, with two darker cores at 0.6 and 0.4.
- The map: one block of Bright (a house with a sign, a pond, a path across, tall grass with two wild monsters, a rise with stairs, trees, bushes, rocks), trees round the edge, the two trees and the two rocks in turn; the house and the sign are still the earlier pictures; the mountains are not on the map.
- The room 7 × 5 squares, its things grouped: bed and lamp on the mat, shelf and chest at the back wall, chairs behind the table, stove and jars as a kitchen corner, a screen and a plant by the door; every shadow a soft one at the foot.
- Each region its own room; the prompts of mountains, desert and snow ([concept_art/overworld/](../../../concept_art/overworld/meadow/interior.md)) are untried: dark timber, fur and a stone hearth; clay, wool rugs and a clay oven; a brick bed platform, felt and an iron stove.
- The style sentence of Bright and its calmer grounds; the pictures of it chosen from those sent (two trees and two rocks kept).
- Which things need which views (rule 12), at their prompts; the names `_back` and `_side`, a side looking left.

## To do

- Put in new pictures in the look of the overworld once made (T74), cut out and imported as the others: a thing gets its picture on the map (`Things` in `world_demo.tscn`).
- Lay out the room (`interior_demo.gd`, its things placed in code) in its scene in the editor, like the map.

## Open

- The furniture still lacks back and side pictures; the chair, the bed and the shelf are to be made from the new prompts.
- Paper figures and wild monsters without a model still step from square to square.
- Behind the trees of the bottom border the tamer is mostly hidden: a map built at the new sizes needs room in front of tall things.

**Done when:** the user has judged the rules in the demo and they are kept, changed or dropped.
