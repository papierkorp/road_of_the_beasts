# T86 · The Inner World

**Decided:** the inner world as the tamer's own place ([vision.md §5](../../../vision.md#5-the-inner-world)).
**Built/Measured:** a first build ([godot/README.md](../../../../godot/README.md)): a land of 16 × 9 squares laid out in the editor (`inner_world.tscn`), entered and left with `inner_world` or the pause menu from the map and from the house; grass, path and water painted square by square; three placeholder buildings without a function (Monster Upgrades, Pill Cauldron, Smithing Forge); the tamer walks; kept in `user://inner_world.cfg`. Checked headless and by a picture, not played.
**Waiting for:** the user tries the first build (to confirm below).
**Prerequisites:** none; what a battle gives and what a rise costs stay with T67.
**Sources:** the inner world before the cut (git `b02a6d0^:docs/overworld.md` §4: a coarse grid, structures with size and level, habitats by Kin, neighbours with small gains, a stage of its own that sets its size).

## For the user to decide

Each recommendation is a draft.

1. **How a piece is found:** a blueprint found in the overworld and built with materials gathered there; bought; won as an upgrade of the inner world; or several ways side by side. Draft: blueprints and materials for buildings, the plain grounds free from the start.
2. **Feng shui, the form:** each building and ground carries one of the five phases (Wood, Fire, Earth, Metal, Water); a neighbour that feeds it (Wood → Fire → Earth → Metal → Water → Wood) gives a bonus, one that overcomes it (Water over Fire, Fire over Metal …) a penalty. Draft; the other three Elements of the monsters (Wind, Shadow, Thunder) would stand outside the cycle or take a place in it.
3. **A fitting section for growth:** what makes a section fit a monster: its Kin (a nest for the Winged, a pond for the Aquatic …), its Element, or both. Draft: its Kin, as habitats.
4. **The size:** whether the land grows, and by what (the tamer's stage, an upgrade of the inner world).

## To confirm (chosen without the user)

- The land 16 × 9 squares, all of it in view; the key `I` (`inner_world`), place with the left and take away with the right mouse button (`inner_place`, `inner_remove`).
- Each building once, 3 × 2 (Monster Upgrades) or 2 × 2 squares; moving one is taking it away and placing it anew, for free; no building on water, no water under a building or the tamer.
- Back to where the tamer stood on the map; from the house back to its door.
- The buildings are coloured blocks with their name until pictures are made.

## To do

- The monsters of the tamer roam the inner world (Agent, once a collection exists; until then the example team of T85).

**Done when:** the points to decide are decided and written into the rule files, and the first build is confirmed or replaced.
