# T86 · The Inner World

**Decided:** working values to be tried in the game ([inner_world.md](../../../inner_world/inner_world.md)): the tamer and its own monsters only; pieces from blueprints and materials or bought; upgrades as choices at the tamer's stage rises; larger with every stage rise, by an upgrade and by pills; feng shui by the five phases; growth by Kin and Element.
**Built/Measured:** a first build ([godot/README.md](../../../../godot/README.md)): a land of 16 × 9 squares laid out in the editor (`inner_world.tscn`), entered and left with `inner_world` or the pause menu from the map and from the house; grass, path and water painted square by square; three placeholder buildings without a function (Monster Upgrades, Pill Cauldron, Smithing Forge); the tamer walks; kept in `user://inner_world.cfg`. Checked headless and by a picture, not played.
**Waiting for:** the user tries the first build (to confirm below).
**Prerequisites:** none; what a battle gives and what a rise costs stay with T67.
**Sources:** the inner world before the cut (git `b02a6d0^:docs/overworld.md` §4: a coarse grid, structures with size and level, habitats by Kin, neighbours with small gains, a stage of its own that sets its size).

## For the user to decide

Each recommendation is a draft. Grounds and feng shui: T90; buildings and sections: T91; plants, breeding and the rest: T92.

1. **The land grows by plots the player chooses (recommended):** the land is a grid of plots of 4 × 4 squares; it starts with 3 × 2 plots round the heart of the world, and each widening opens plots that touch the land, where the player wants. So two worlds of the same size have different shapes; a plot may hold a ground found in a region (a lake, a rock face). Against it: a rectangle that grows on every side, simpler and the same for everyone.
2. **How much it grows (draft):** 2 plots at every stage rise (6 → 8 → 10 → 12 → 14 at Immortal), 2 more for the upgrade “Wide Heaven” at a stage rise, 1 for a World-Widening Pill, at most one such pill a stage.
3. **The upgrades of the inner world** at a stage rise, one of two each (draft): Wide Heaven (2 plots) or Deep Roots (every field yields one more); Spirit Vein (the heart feeds every neighbour, as if of every phase) or Second Hearth (a cauldron and a forge may stand twice); Tamed Wilds (a section holds one more monster) or Quiet Heart (refining in the meditation hall costs less).
4. **The name in the game:** “Inner World”, or a name of the genre: Grotto Heaven (dongtian), Sea of Consciousness, Mustard-Seed World.

## To confirm (chosen without the user)

- The land 16 × 9 squares, all of it in view; the key `I` (`inner_world`), place with the left and take away with the right mouse button (`inner_place`, `inner_remove`).
- Each building once, 3 × 2 (Monster Upgrades) or 2 × 2 squares; moving one is taking it away and placing it anew, for free; no building on water, no water under a building or the tamer.
- Back to where the tamer stood on the map; from the house back to its door.
- The buildings are coloured blocks with their name until pictures are made.

## To do

- The monsters of the tamer roam the inner world (Agent, once a collection exists; until then the example team of T85).

**Done when:** the points to decide are decided and written into the rule files, and the first build is confirmed or replaced.
