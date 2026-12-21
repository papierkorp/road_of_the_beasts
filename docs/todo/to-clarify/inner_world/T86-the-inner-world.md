# T86 · The Inner World

**Decided:** working values to be tried in the game ([inner_world.md](../../../inner_world/inner_world.md)): the tamer and its own monsters only; pieces from blueprints and materials or bought; upgrades as choices at the tamer's stage rises; larger with every stage rise, by an upgrade and by pills; feng shui by the five phases; growth by Kin and Element.
**Built/Measured:** a first build ([godot/README.md](../../../../godot/README.md)): a land of 16 × 9 squares laid out in the editor (`inner_world.tscn`), entered and left with `inner_world` or the pause menu from the map and from the house; grass, path and water painted square by square; three placeholder buildings without a function (Monster Upgrades, Pill Cauldron, Smithing Forge); the tamer walks; kept in `user://inner_world.cfg`. Checked headless and by a picture, not played.
**Waiting for:** the user tries the first build (to confirm below).
**Prerequisites:** none; what a battle gives and what a rise costs stay with T67.
**Sources:** the inner world before the cut (git `b02a6d0^:docs/overworld.md` §4: a coarse grid, structures with size and level, habitats by Kin, neighbours with small gains, a stage of its own that sets its size).

## For the user to decide

Each a draft. Working values: the land by pieces, systems opening with the tamer's stages, alchemy and smithing from the start ([inner_world.md §2](../../../inner_world/inner_world.md#2-building-it-out)).

1. **What opens when (draft):**

   | Stage | Opens |
   |---|---|
   | Qi Gathering | pieces of land, homes (Element arrays and landmarks), the pavilion, the furnace and the forge with the plain materials, feng shui shown and counted |
   | Foundation | Time and Growth arrays, Spirit Fields and planting; the second grade of materials and arrays |
   | Core | the Incubation Pagoda (if breeding comes); the third grade |
   | Immortal | the fourth grade; the strongest upgrade pairs |

   The crafts deepen by the grade of their materials rather than open late.
2. **The upgrades of the inner world** at a stage rise, one of two each: Wide Heaven (2 pieces) or Deep Roots (every field yields one more); Second Hearth (a cauldron and a forge may stand twice) or Old Arrays (every array one grade higher); Tamed Wilds (a home holds one more monster) or Swift Current (time runs faster in the zones of time).
3. **The name in the game:** “Inner World”, or Grotto Heaven (dongtian), Sea of Consciousness, Mustard-Seed World.

## To confirm (chosen without the user)

- The land 16 × 9 squares, all of it in view; the key `I` (`inner_world`), place with the left and take away with the right mouse button (`inner_place`, `inner_remove`).
- Each building once, 3 × 2 (Monster Upgrades) or 2 × 2 squares; moving one is taking it away and placing it anew, for free; no building on water, no water under a building or the tamer.
- Back to where the tamer stood on the map; from the house back to its door.
- The buildings are coloured blocks with their name until pictures are made.

## To do

- The monsters of the tamer roam the inner world (Agent, once a collection exists; until then the example team of T85).

**Done when:** the points to decide are decided and written into the rule files, and the first build is confirmed or replaced.
