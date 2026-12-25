# T105 · How a Room Is Shown

**Decided:** the room of the demo is made anew; its earlier pictures are deleted ([decisions.md](../../../decisions.md), Overworld).
**Built/Measured:** six complete prompts, one for each way to show a room, with the same furniture, colours and view ([room_views.md](../../../concept_art/overworld/meadow/room_views.md)): the back wall only, walls cut low all round, all four walls leaning out, an open hall with posts, the roof taken off on the map, an island in the mist. Untried. The room in the game (`interior_demo`) shows placeholders of the size of each thing.
**Waiting for:** the user makes the six previews and chooses a way, or names what to mix.
**Prerequisites:** none; the look of the world (T101).
**Sources:** the user: the house is terrible; there were tests of which walls one sees, nothing was settled.

## To confirm (chosen without the user)

- The six ways, and that they differ only in walls and surroundings; colours and mood of the room are tried after that.
- The furniture (T104, the group of the house) waits for this choice.

## To do

1. After the choice: the prompts of wall, floor and furniture in [interior.md](../../../concept_art/overworld/meadow/interior.md) fitted to it, and the room laid out as a scene in the editor instead of in code (`interior_demo.gd`).

**Done when:** a way is chosen, stands in [overworld.md](../../../concept_art/overworld.md), and the user has walked through a room built that way.
