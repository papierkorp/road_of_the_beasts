# The Pixel Look of the World

**Status: working value** (T101). Muted pixel art in sage green, olive and slate, seen at 60°, for the map, the house and the inner world. Made with Nano Banana 2 (Tripo), four pictures per prompt.

## The Look

- **Camera:** 60° above the horizon looking north, orthographic; things and buildings straight on and not rotated, a large roof over a short front wall, no side walls, no diagonal lines.
- **A thing:** one thing centred on a plain flat background that is not in the thing: light magenta, light cyan for what is pink or violet, light orange for what is pink and blue-green; no ground, no shadow, no scenery. The game cuts it out; grey cannot be told from bark and rock.
- **A ground:** a tile seen from straight above, flat, no shadow, no object, no horizon, edge to edge, at a mid-value, low contrast and few tiny details, so that figures do not vanish in it. One picture covers 5 × 5 squares.
- **Style:** detailed 32-bit pixel art, fine pixels, muted colours, mid-value like an overcast day, subtle dithering, angular shapes, no thick outlines; mature and atmospheric, near Eastward and Hyper Light Drifter.
- **Not cute without being dark:** angular shapes, muted colours, thin or no outline, worn materials; no black areas.

## The Prompts, in the Order to Make Them

Each prompt is complete: copy the block, nothing to fill in, no reference picture.

| Order | What | File |
|---|---|---|
| 1 | Map: made | [meadow/outside.md](overworld/meadow/outside.md), 1 to 11 |
| 2 | Smithy, alchemy workshop, reception hall: first floor and walls, then furnaces and cauldrons, then the things | [rooms/smithy.md](overworld/rooms/smithy.md), [alchemy.md](overworld/rooms/alchemy.md), [reception.md](overworld/rooms/reception.md) |
| 2 | Previews of the other rooms | [rooms/previews.md](overworld/rooms/previews.md) |
| 3 | The home and the Heart of the inner world, its landmarks, the plain array anchor, the spring | in the order of [inner_world/README.md](inner_world/README.md#files-in-the-order-to-make-them) |
| 4 | Buildings of the inner world | [inner_world/buildings.md](inner_world/buildings.md) |
| 5 | Grounds of the inner world | [inner_world/grounds.md](inner_world/grounds.md), 1 to 9 |
| 6 | Decorations | [inner_world/deco.md](inner_world/deco.md), 1 to 10 |
| 7 | The things of a living room, for a hermit's hut at most | [meadow/interior.md](overworld/meadow/interior.md), 1 to 14 |
| 8 | Buildings outside, signs of guilds, sects and cities, stalls; then the single things of trade and training | [buildings/outside.md](overworld/meadow/buildings/outside.md), [signs.md](overworld/meadow/buildings/signs.md), [stalls.md](overworld/meadow/buildings/stalls.md); [trade.md](overworld/rooms/trade.md), [training.md](overworld/rooms/training.md) |
| 9 | The other regions | [mountain](overworld/mountain/outside.md), [desert](overworld/desert/outside.md), [snow](overworld/snow/outside.md) |

What stands behind these numbers in a file is marked: in the look already, or not in the game yet.

## The way of a picture into the game

**Status: draft** (T104); steps 3 and 4 are done by `godot/tools/picture_intake.gd`; the sheet of step 5 is not built.

1. **A complete prompt,** copied as it stands: view, light, background and style are the same sentences in each, only the thing and its colours change; a test finds a prompt without one of them or with a gap to fill in.
2. **Preview and choice:** the user makes four per prompt and sends a preview of them; the agent says which to take, or that none fits and gives a reworked, complete prompt for four new ones. The one whose view fits best is taken, not the most beautiful one; a wrong view is made again, never corrected. The user then sends the chosen one in full size.
3. **Intake by one tool:** cut out, the background's colour taken off the rim, cropped to the foot, always the same way; its size in squares is that of its kind (`WorldThing.WIDE`).
4. **Measured:** a thing by brightness, colour and nearly black parts within the range round the things of the map, the light from the upper left, no remains of the background, a tight crop, enough pixels for its size; a ground by brightness, colour, calm and the seam between two copies. The ranges stand in `godot/tools/picture_rules.gd` alone. What is off does not come in; a test fails on it, without exceptions, and the thing keeps its placeholder.
5. **Seen in the game:** a sheet with the thing beside the reference things and the tamer on the grass. The view cannot be measured safely; it is judged here: the top of a thing shows about as much more than its front as that of the house does.

## What the Generators Did

- **Camera:** Nano Banana 2 holds 60° and the straight front view well for single things; a room cut open holds the front view if the prompt says so (two of four previews straight at times, walls that lean out always in perspective); "isometric" and "top-down" prompts drift (a block diorama, a flat map sheet). Z Image Turbo ignored the camera. The trees are seen more from the front than from 60°, which does not disturb beside the house.
- **Grounds:** a path picture can be a band with dark edges, which does not tile (use its middle, mirrored); a water picture can carry a brightness drift from top to bottom (remove it).
- **Pixel size:** a picture has far more pixels than its square: at small widths rocks and signs turn to mush, so the map draws a rock 1.4, a bush 1.0 and a sign 0.65 squares wide and lets one ground picture cover 5 squares (`WorldThing.WIDE`, `WorldMap.GROUND_SPAN`).
- **Picks in the game:** house 1, sign 4 (the only one not turned), pines 3 and 1, broadleaf tree 4, boulders 4 and 2, shrubs 2 and 1, tall grass 1 (not taken: a pine like a palm, broadleaf trees with thick black outlines and a dark underside); grass 4 (darkened to 82 %, as sent it looks like frost), water 1 (brightness drift taken out), path 2 (also the face of a rise).
