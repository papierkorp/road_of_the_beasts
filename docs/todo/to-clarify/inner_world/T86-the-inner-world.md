# T86 · The Inner World

**Decided:** working values to be tried in the game ([inner_world.md](../../../inner_world/inner_world.md)): the tamer and its own monsters only; pieces from blueprints and materials or bought; upgrades as choices at the tamer's stage rises; larger with every stage rise, by an upgrade and by pills; feng shui by the five phases; growth by Kin and Element.
**Built/Measured:** a second build ([godot/README.md](../../../../godot/README.md)), scope set by the user: land by pieces, the 8 Kin grounds and 4 plain ones, arrays by two corners with tinted zones, homes of 8 squares or more, a monster for every 8, with any species to choose (all species, to test), landmarks, two buildings; all free, no effect yet, no feng shui (second build). Checked headless by a probe (pieces, grounds, arrays, homes, a monster, a landmark, a building, kept and read again, taken away) and by a picture; tests 32 of 32; not played.
**Waiting for:** the user tries the second build (to confirm below) and makes the pictures from [the prompts](../../../concept_art/inner_world/README.md).
**Prerequisites:** none; what a battle gives and what a rise costs stay with T67.
**Sources:** the inner world before the cut (git `b02a6d0^:docs/overworld.md` §4: a coarse grid, structures with size and level, habitats by Kin, neighbours with small gains, a stage of its own that sets its size).

## For the user to decide

Each a draft. Working values: the land by pieces, systems opening with the tamer's stages, alchemy and smithing from the start ([inner_world.md §2](../../../inner_world/inner_world.md#2-building-it-out)).

1. **The name in the game:** “Inner World”, or Grotto Heaven (dongtian), Sea of Consciousness, Mustard-Seed World.

## To confirm (chosen without the user)

- The user's pictures in the build: a ground without transitions to its neighbours; Heart of the World (3 × 3, placeable anywhere, not fixed yet), Meditation Pavilion, Drying Loft, Spirit Spring, Spirit Field, Lotus Pool, Tempering Pit and Incubation Pagoda (2 × 2), Storehouse (3 × 2), Wind Gate (2 × 1) and Hall of the Legacy (4 × 3) added as buildings; the anchor 0.55 squares wide, half tinted by its zone; the seam of the cliff rock faded out, the light of the paving evened.
- Two views (asked for by the user): the walk view is entered first; `B` (`inner_view`) switches; home edges and the info only in the build view; zoom limits.
- The start land 16 × 10 squares of garden grass; 5 squares round the land kept in view; the key `I` (`inner_world`), lay with the left and take away with the right mouse button (`inner_place`, `inner_remove`), turn a piece with `R` (`inner_rotate`).
- Three pieces offered at a time, one replaced when laid; a piece's new squares are garden grass.
- An array laid by clicking two opposite corners; anchors 1 square each, on land, not on water or a home; sides 3 to 8 squares (until a part sets the size, T93); the tint of each zone. Its look: lines of light on the border, a faint tint only while building, and the zone's sky drifting over it: a shape and movement of its own for each zone (flames, rain, leaves, rocks, swords, gusts, lightning, dark wisps, clocks, clouds).
- A home takes the patch that fits from the clicked square, Kin and Element first, then Kin alone, then Element alone; its squares stay as marked (ground painted beside it later does not join); Time and Seclusion zones make no home; painting the ground of a home's squares is not allowed while it stands. A home for one swaps its monster on a choice. With Tamed Wilds (6 squares) a monster for every 6 is assumed, not written.
- A landmark 2 × 2 on the squares of one home, which then roams on the rest; any Kin's landmark on any home (a tick shows when it fits).
- The pictures of the inner world in the look Bright of the overworld, with the meadow's grass, path and water; monsters without a model stand still; models roam inside their home.
- Back to where the tamer stood on the map; from the house back to its door. Buildings, anchors and landmarks are coloured blocks until pictures are made.

- The ground is one shader over the land: each ground's picture over 2 × 2 squares, a higher ground grows over the edge of a lower one in an uneven line (the order of `PRIORITY`), moving water with a foam line, the edge of the land frayed over the void; not yet seen by the agent (no render here).
- What stops the feet is the base of a thing (a share 0.55 of the depth of its footprint, at most 1.6 squares, 0.15 narrower on each side), so one walks behind and beside it; a figure behind a building or landmark shows as an outline, as in the overworld.
- In the walk view no bar and no text; the pause menu has “Build / walk around”.
- A random inner world to look at (cheat menu key `toggle_cheats`, the pause menu; the rules are the draft at the top of `inner_world_generator.gd`): not read, not kept; the main menu (Overworld) has a button “Inner World” to start here.

- Decoration, any number of each: lantern, incense burner, stone table (2 × 2), scholar's rock, bamboo clump, plum tree (2 × 2), potted pine, flower jar, stele, training dummy and bench (turned with `R`, 2 squares) stand on squares; their widths are worked out from the height each prompt names against the tamer (about 1.07 squares), the eight newest cut from a grey ground by a one-off script and not yet seen in the game. A fence goes on the line nearest the pointer and is taken away there; its picture of a line down is put together from the parts of the front picture.

## To do

- Put the remaining pictures into the build (Agent, once they are made): the zone anchors (only once T93 says what an array is made of).
- The monsters of the tamer live in the inner world (Agent, once a collection exists; until then every species to choose).

**Done when:** the points to decide are decided and written into the rule files, and the first build is confirmed or replaced.
