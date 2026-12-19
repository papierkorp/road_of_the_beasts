# T73 · Ground Rules of the Overworld Look

**Decided:** the ground rules as a trial, the basis of the next tests and not settled ([concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules), [decisions.md](../../../decisions.md), Overworld). Everything in the overworld demo is a trial; what is built is no argument for a rule.
**Built/Measured:** the rules in the overworld demo ([godot/README.md](../../../../godot/README.md)): figures at 45° straight from the front and stretched upright, the tamer about 1 square high, four sizes of monsters, the tamer walking freely, houses 4 × 3 and 7 × 3, outlines through houses and trees, rises without side faces, a figure rendered at the pixels it covers so a large one stays sharp, a room of 7 × 5 squares with its furniture grouped, the mountains in a dark stand-in look, switched with `world_look` (L) to the whole map bright, the bright map with the figures set apart (in the light of the world, an ink line, a stronger shadow, a pale rim, all four), or the whole map dark (alone, with ink line and pale rim, with the figures in its light alone, with an ink line and with a pale rim), Shift + L a step back; `world_style` (K) switches between the pictures of the game and the test sets Day and Dark (so far grass, path and tree each); a standing thing stops only its base, and the room is walked freely. Checked by screenshots and the tests only, not played.
**Waiting for:** the user to make the two test sets of the style ([style_test.md](../../../concept_art/overworld/style_test.md)); to compare the looks with `world_look`, the ways of setting the figures apart among them, and choose one for the next tests; to walk the demo and judge the rules and the sizes.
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
- The dark look as a grade of the mountain pictures (deeper values, cooler, less colour) and a tint of what stands there, until pictures of that look are made.
- The room 7 × 5 squares, its things grouped: bed and lamp on the mat, shelf and chest at the back wall, chairs behind the table, stove and jars as a kitchen corner, a screen and a plant by the door; every shadow a soft one at the foot.
- Each region its own room; the prompts of mountains, desert and snow ([concept_art/overworld/](../../../concept_art/overworld/meadow/interior.md)) are untried: dark timber, fur and a stone hearth; clay, wool rugs and a clay oven; a brick bed platform, felt and an iron stove.
- Which things need which views (rule 12), at their prompts; the names `_back` and `_side`, a side looking left.

## To do

- Put in the rest of the test sets (water, bush, rock, townhouse) once made, cut out and imported as the others; they show by themselves under `world_style`.

## Open

- The furniture still lacks back and side pictures; the chair, the bed and the shelf are to be made from the new prompts.
- Paper figures and wild monsters without a model still step from square to square.
- Behind the trees of the bottom border the tamer is mostly hidden: a map built at the new sizes needs room in front of tall things.

**Done when:** the user has judged the rules in the demo and they are kept, changed or dropped.
