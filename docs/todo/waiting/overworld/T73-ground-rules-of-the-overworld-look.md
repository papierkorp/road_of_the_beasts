# T73 · Ground Rules of the Overworld Look

**Decided:** the ground rules as a trial, the basis of the next tests and not settled ([concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules), [decisions.md](../../../decisions.md), Overworld). Everything in the overworld demo is a trial; what is built is no argument for a rule.
**Built/Measured:** the rules in the overworld demo ([godot/README.md](../../../../godot/README.md)): figures at 45° straight from the front and stretched upright, the tamer about 1 square high, four sizes of monsters, the tamer walking freely, houses 4 × 3 and 7 × 3, outlines through houses and trees, rises without side faces, the furniture of the room at the table of sizes, the mountains in a dark stand-in look. Checked by screenshots and the tests only, not played.
**Waiting for:** the user to walk the demo and judge the rules, the sizes and the two looks.
**Prerequisites:** none; the real build of the overworld (T67) waits for these rules.
**Sources:** [concept_art/overworld.md](../../../concept_art/overworld.md).

## To confirm (chosen without the user)

- The table of sizes ([Sizes](../../../concept_art/overworld.md#sizes)); trees, bushes and signs set by their pictures (a tree 2.5 high and as wide, a pine 3 high and 2 wide).
- The picture of a figure stretched upward by about 1.41, so that a square of ground is square on screen at 45°.
- The size of each species with a model: small Bloomwing, Driftwisp, Leechtide, Reedtoad; large Gravecrawler, Kilnguard, Magmascale, Mistray, Mossback; huge Abysskraken; the others medium.
- 7 rows on screen instead of 8.5, as the tamer is smaller; the tamer's speed of 4 squares a second; its monster 0.95 squares behind it.
- Tall grass as three clumps a square, about 0.6 high.
- The outline of a figure behind a house or a tree: faint and dark, cut to the picture's box, not to its shape.
- The dark look as a grade of the mountain pictures (deeper values, cooler, less colour) and a tint of what stands there, until pictures of that look are made.
- The small house's door on two squares (4 wide), the large house's on one.
- Which things need which views (rule 12), at their prompts; the names `_back` and `_side`, a side looking left.

## Open

- The room is now large for the tamer (12 × 7 squares) and its furniture stand-ins are still seen over a corner.
- Paper figures and wild monsters without a model still step from square to square.
- Behind the trees of the bottom border the tamer is mostly hidden: a map built at the new sizes needs room in front of tall things.

**Done when:** the user has judged the rules in the demo and they are kept, changed or dropped.
