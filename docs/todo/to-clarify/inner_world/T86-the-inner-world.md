# T86 · The Inner World

**Decided:** working values to be tried in the game ([inner_world.md](../../../inner_world/inner_world.md)): the tamer and its own monsters only; pieces from blueprints and materials or bought; upgrades as choices at the tamer's stage rises; larger with every stage rise, by an upgrade and by pills; feng shui by the five phases; growth by Kin and Element.
**Built/Measured:** a second build ([godot/README.md](../../../../godot/README.md)), scope set by the user: land by pieces, the 8 Kin grounds and 4 plain ones, arrays by two corners with tinted zones, homes of 8 squares with any species to choose (all species, to test), landmarks, two buildings; all free, no effect yet, no feng shui (second build). Checked headless by a probe (pieces, grounds, arrays, homes, a monster, a landmark, a building, kept and read again, taken away) and by a picture; tests 32 of 32; not played.
**Waiting for:** the user tries the second build (to confirm below).
**Prerequisites:** none; what a battle gives and what a rise costs stay with T67.
**Sources:** the inner world before the cut (git `b02a6d0^:docs/overworld.md` §4: a coarse grid, structures with size and level, habitats by Kin, neighbours with small gains, a stage of its own that sets its size).

## For the user to decide

Each a draft. Working values: the land by pieces, systems opening with the tamer's stages, alchemy and smithing from the start ([inner_world.md §2](../../../inner_world/inner_world.md#2-building-it-out)).

1. **The name in the game:** “Inner World”, or Grotto Heaven (dongtian), Sea of Consciousness, Mustard-Seed World.

## To confirm (chosen without the user)

- The start land 16 × 10 squares of garden grass; 5 squares round the land kept in view; the key `I` (`inner_world`), lay with the left and take away with the right mouse button (`inner_place`, `inner_remove`), turn a piece with `R` (`inner_rotate`).
- Three pieces offered at a time, one replaced when laid; a piece's new squares are garden grass.
- An array laid by clicking two opposite corners; anchors 1 square each, on land, not on water or a home; sides 3 to 8 squares (until a part sets the size, T93); the tint of each zone.
- A home is found from the clicked square outward (the first 8 squares that fit), Kin and Element first, then Kin alone, then Element alone; Time and Seclusion zones make no home; painting the ground of a home's squares is not allowed while it stands.
- A landmark 2 × 2 on the squares of one home, which then roams on the rest; any Kin's landmark on any home (a tick shows when it fits).
- Monsters without a model stand still; models roam inside their home.
- Back to where the tamer stood on the map; from the house back to its door. Buildings, anchors and landmarks are coloured blocks until pictures are made.

## To do

- The monsters of the tamer live in the inner world (Agent, once a collection exists; until then every species to choose).

**Done when:** the points to decide are decided and written into the rule files, and the first build is confirmed or replaced.
