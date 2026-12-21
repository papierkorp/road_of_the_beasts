# T86 · The Inner World

**Decided:** the inner world as the tamer's own place; its pieces from blueprints and materials or bought, its upgrades at the tamer's stage rises; feng shui by the five phases; growth by Kin and Element ([vision.md §5](../../../vision.md#5-the-inner-world)).
**Built/Measured:** a first build ([godot/README.md](../../../../godot/README.md)): a land of 16 × 9 squares laid out in the editor (`inner_world.tscn`), entered and left with `inner_world` or the pause menu from the map and from the house; grass, path and water painted square by square; three placeholder buildings without a function (Monster Upgrades, Pill Cauldron, Smithing Forge); the tamer walks; kept in `user://inner_world.cfg`. Checked headless and by a picture, not played.
**Waiting for:** the user tries the first build (to confirm below).
**Prerequisites:** none; what a battle gives and what a rise costs stay with T67.
**Sources:** the inner world before the cut (git `b02a6d0^:docs/overworld.md` §4: a coarse grid, structures with size and level, habitats by Kin, neighbours with small gains, a stage of its own that sets its size).

## For the user to decide

Each recommendation is a draft.

1. **The size:** whether the land grows, and by what. Draft: by the upgrades of the inner world at the tamer's stage rises.
2. **Which upgrades of the inner world** stand as choices at each stage rise (more land, more monsters that grow at once, a stronger feng shui …).
3. **What a section is:** how a section for a Kin and an Element is made (a habitat building on a ground, a group of grounds and things), and what growth there gives.
4. **Bonus and penalty of feng shui:** what they change (the speed of growth, the yield of the cauldron and the forge …) and how far a neighbour reaches.

## To confirm (chosen without the user)

- The land 16 × 9 squares, all of it in view; the key `I` (`inner_world`), place with the left and take away with the right mouse button (`inner_place`, `inner_remove`).
- Each building once, 3 × 2 (Monster Upgrades) or 2 × 2 squares; moving one is taking it away and placing it anew, for free; no building on water, no water under a building or the tamer.
- Back to where the tamer stood on the map; from the house back to its door.
- The buildings are coloured blocks with their name until pictures are made.

## To do

- The monsters of the tamer roam the inner world (Agent, once a collection exists; until then the example team of T85).

**Done when:** the points to decide are decided and written into the rule files, and the first build is confirmed or replaced.
