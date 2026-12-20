# T73 · Ground Rules of the Overworld Look

**Decided:** the ground rules as a trial, the basis of the next tests and not settled ([concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules), [decisions.md](../../../decisions.md), Overworld). Everything in the overworld demo is a trial; what is built is no argument for a rule.
**Built/Measured:** the rules in the overworld demo ([godot/README.md](../../../../godot/README.md)): figures at 45° straight from the front and stretched upright, the tamer about 1 square high, four sizes of monsters, the tamer walking freely, houses 4 × 3 and 7 × 3, outlines through houses and trees, rises without side faces, a figure rendered at the pixels it covers so a large one stays sharp, a room of 7 × 5 squares with its furniture grouped; the map laid out in the editor (`world_demo.tscn`, tiles and nodes) as three like blocks side by side in the game's pictures and the test sets Day and Dark (so far grass, path and tree each); `world_look` (L, Shift + L back) steps through the ways of setting the figures apart (as they are, in the light of the world, an ink line, a stronger shadow, a pale rim, ink line and pale rim, all four); a standing thing stops only its base, and the room is walked freely. Checked by screenshots and the tests only, not played.
**Waiting for:** the user to make the two test sets of the style ([style_test.md](../../../concept_art/overworld/style_test.md)) and, if neither fits, one or more of the four further sets (grass, path and tree each; [more_styles.md](../../../concept_art/overworld/more_styles.md)); to compare the styles side by side and the ways of setting the figures apart (`world_look`), and choose one for the next tests; to walk the demo and judge the rules and the sizes.
**Prerequisites:** none; the real build of the overworld (T67) waits for these rules.
**Sources:** [concept_art/overworld.md](../../../concept_art/overworld.md).

## To confirm (chosen without the user)

- The table of sizes ([Sizes](../../../concept_art/overworld.md#sizes)); trees, bushes and signs set by their pictures (a tree 2.5 high and as wide, a pine 3 high and 2 wide).
- The picture of a figure stretched upward by about 1.41, so that a square of ground is square on screen at 45°.
- The size of each species with a model: small Bloomwing, Driftwisp, Leechtide, Reedtoad; large Gravecrawler, Kilnguard, Magmascale, Mistray, Mossback; huge Abysskraken; the others medium.
- 7 rows on screen instead of 8.5, as the tamer is smaller; the tamer's speed of 4 squares a second; its monster 0.95 squares behind it.
- Tall grass as three clumps a square, about 0.6 high.
- The outline of a figure behind a house or a tree: faint and dark, cut to the picture's box, not to its shape.
- The base that stops: a tree 0.5 × 0.3, a bush 0.65 × 0.35, a rock 0.8 × 0.45, a sign 0.3 × 0.2, a statue 0.75 × 0.45; inside 0.85 of a thing's width and a depth for each (the bed 1.85, the table 0.75).
- How the figures are set apart in the bright look: brighter and warmer with a rim light from behind on the left; an ink line 2.5 pixels; a shadow with a darker core; a pale rim 2.5 pixels.
- The style sentences of the two test sets (Day: realistic in daylight, muted colours, firm shading; Dark: as the monsters; two candidate styles, not times of day) and that a monster's picture is added as a style reference.
- The map of the style test: three like blocks of 16 × 14 squares (a house with a sign, a pond, a path across all three, tall grass with a wild monster twice, a rise with stairs, trees, bushes, rocks), a row of statues below, trees round the edge, the tamer starting in the Day block; the grounds of two styles meet within about a square; the Day and Dark blocks take the game's picture where their set has none (water, bush, rock, house, sign, tall grass, the face of a rise); the mountains are not on the map and their pictures `mountain_*` are unused.
- The room 7 × 5 squares, its things grouped: bed and lamp on the mat, shelf and chest at the back wall, chairs behind the table, stove and jars as a kitchen corner, a screen and a plant by the door; every shadow a soft one at the foot.
- Each region its own room; the prompts of mountains, desert and snow ([concept_art/overworld/](../../../concept_art/overworld/meadow/interior.md)) are untried: dark timber, fur and a stone hearth; clay, wool rugs and a clay oven; a brick bed platform, felt and an iron stove.
- The four further candidate styles and their style sentences (Ink, Painted, Mineral, Autumn; [more_styles.md](../../../concept_art/overworld/more_styles.md)); no monster as a style reference in Ink, Painted and Mineral.
- Which things need which views (rule 12), at their prompts; the names `_back` and `_side`, a side looking left.

## To do

- Put in the rest of the test sets (water, bush, rock, townhouse) once made, cut out and imported as the others: grounds take their place by themselves; a thing gets its picture on the map (`Things` in `world_demo.tscn`).
- A further set, once made: a block of its own on the map beside the others, like the Day and Dark blocks.
- Lay out the room (`interior_demo.gd`, its things placed in code) in its scene in the editor, like the map.

## Open

- The furniture still lacks back and side pictures; the chair, the bed and the shelf are to be made from the new prompts.
- Paper figures and wild monsters without a model still step from square to square.
- Behind the trees of the bottom border the tamer is mostly hidden: a map built at the new sizes needs room in front of tall things.

**Done when:** the user has judged the rules in the demo and they are kept, changed or dropped.
