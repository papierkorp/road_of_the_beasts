# T73 · Ground Rules of the Overworld Look

**Decided:** the ground rules as a trial, the basis of the next tests and not settled ([concept_art/overworld.md](../../../concept_art/overworld.md#ground-rules), [decisions.md](../../../decisions.md), Overworld). Everything in the overworld demo is a trial; what is built is no argument for a rule.
**Built/Measured:** the overworld demo in `godot/overworld/` follows the earlier trial (tamer 1.4 squares, camera of the figures at 30° and 6° to the side, all monsters about one square, walking square by square, houses 3 squares wide); only the rises show no side faces.
**Prerequisites:** none; the real build of the overworld (T67) waits for these rules.
**Sources:** [concept_art/overworld.md](../../../concept_art/overworld.md).

## To confirm (chosen without the user)

- The table of sizes ([Sizes](../../../concept_art/overworld.md#sizes)).
- At 45° a camera shows fronts and tops at the same scale; so that a square of ground is square on screen, the rendered picture of a figure is stretched upward by about 1.41 (taken as the meaning of “a front as high as a top is deep”).
- The outline of a figure behind a house or a large tree: faint, in a dark tone of the world.

## To do

- Build the rules into the demo: the camera of the figures at 45° and straight in front; the tamer 1 square high; a size step for every species with a model; free movement of the tamer, with obstacles as shapes; the outline through houses and trees; houses, trees and things at the table of sizes.
- A region of the demo in the dark look (rule 10), beside the bright meadow, for the user to compare.

**Done when:** the rules are built into the demo and the user has judged them in it.
