# T73 · Ground Rules of the Overworld Look

**Decided:** the ground rules as a trial, the basis of the next tests and not settled ([concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules), [decisions.md](../../../decisions.md), Overworld): the world seen at 60°, muted pixel art, the figures rendered at 45° and shown without a stretch. Everything in the overworld demo is a trial; what is built is no argument for a rule.
**Built/Measured:** the rules on the map ([godot/README.md](../../../../godot/README.md)): the tamer about 1 square high and walking freely, four sizes of monsters, one house of 4 × 3 squares, outlines of figures behind houses and trees, rises without side faces, a standing thing stopping only its base, figures on a stronger shadow; laid out in the editor (`world_demo.tscn`). The user has walked it and likes the overworld.
**Waiting for:** the user judges the single rules and the sizes, with houses and a town in this look (T74).
**Prerequisites:** the look and the camera of the world (T101); the real build of the overworld (T67) waits for these rules.
**Sources:** [concept_art/overworld.md](../../../concept_art/overworld.md).

## To confirm (chosen without the user)

- The table of sizes ([Sizes](../../../concept_art/overworld.md#sizes)); the widths of the things of the map (`WorldThing.WIDE`: tree 2.5, rock 1.4, bush 1.0, sign 0.65, house 4.0 squares).
- The size of each species with a model: small Bloomwing, Driftwisp, Leechtide, Reedtoad; large Gravecrawler, Kilnguard, Magmascale, Mistray, Mossback; huge Abysskraken; the others medium.
- 7 rows on screen; the tamer's speed of 4 squares a second; its monster 0.95 squares behind it.
- Tall grass as three clumps a square, about 0.6 high.
- The outline of a figure behind a house or a tree: faint and dark, only where the picture in front is not clear.
- The base that stops: a tree 0.5 × 0.3, a bush 0.65 × 0.35, a rock 0.8 × 0.45, a sign 0.3 × 0.2, a statue 0.75 × 0.45; inside 0.85 of a thing's width and a depth for each (`DEEP`).
- The shadow of a figure: 0.85 the size of the soft shadow, fully dark, with two darker cores at 0.6 and 0.4.
- The map: one block (a house with a sign, a pond, paths, tall grass with wild monsters, a rise with stairs, trees, bushes, rocks), trees round the edge.
- Which things need which views (rule 12), at their prompts; the names `_back` and `_side`, a side looking left.

## To do

- The prompts of the mountains, the desert, the snow and the town buildings written again in this look: with T104.
- The room inside a house: T105.

## Open

- Paper figures and wild monsters without a model still step from square to square.
- Behind the trees of the bottom border the tamer is mostly hidden: a map built at these sizes needs room in front of tall things.

**Done when:** the user has judged the rules in the demo and they are kept, changed or dropped.
