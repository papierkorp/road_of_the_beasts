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
| 1 | Map: pine, broadleaf tree, shrub, two boulders, tall grass, sign | [meadow/outside.md](overworld/meadow/outside.md), 1 to 7 |
| 2 | House: wall, plain wall, rug, floor, then the furniture | [meadow/interior.md](overworld/meadow/interior.md), 1 to 14 |
| 3 | Grounds of the inner world | [inner_world/grounds.md](inner_world/grounds.md), 1 to 9 |
| 4 | Landmarks, and the plain array anchor | [inner_world/landmarks.md](inner_world/landmarks.md), 1 to 8; [inner_world/arrays.md](inner_world/arrays.md), 1 |
| 5 | Buildings of the inner world | [inner_world/buildings.md](inner_world/buildings.md), 1 to 14 |
| 6 | Decorations | [inner_world/deco.md](inner_world/deco.md), 1 to 13 |

What stands behind these numbers in a file is marked: in the look already, or not in the game yet.

## The way of a picture into the game

**Status: draft** (T104); the tool of steps 3 and 4 is not built.

1. **A complete prompt,** copied as it stands: view, light, background and style are the same sentences in each, only the thing and its colours change; a test finds a prompt without one of them or with a gap to fill in.
2. **Pictures:** four per prompt; the one whose view fits best is taken, not the most beautiful one. A wrong view is made again, never corrected.
3. **Intake by one tool:** cut out, cropped to the foot, brought to its size in squares, always the same way.
4. **Measured:** brightness and colour within the range of the reference things (house, sign, path), the light from the upper left, a dark rim, no remains of the background, enough pixels for its size. What is off does not come in.
5. **Seen in the game:** a sheet with the thing beside the reference things and the tamer on the grass. The view cannot be measured safely; it is judged here: the top of a thing shows about as much more than its front as that of the house does.

## What the Generators Did

- **Camera:** Nano Banana 2 holds 60° and the straight front view well for single things; a room cut open comes out as an isometric corner; "isometric" and "top-down" prompts drift (a block diorama, a flat map sheet). Z Image Turbo ignored the camera. Pine prompts give bonsai.
- **Grounds:** a path picture can be a band with dark edges, which does not tile (use its middle, mirrored); a water picture can carry a brightness drift from top to bottom (remove it).
- **Pixel size:** a picture has far more pixels than its square: at small widths rocks and signs turn to mush, so the map draws a rock 1.8, a bush 1.4 and a sign 0.9 squares wide and lets one ground picture cover 5 squares (`WorldThing.WIDE`, `WorldMap.GROUND_SPAN`).
- **Picks in the game:** house 1, pines 2 and 1, rocks 1 and 4, shrub 1, sign 1, tall grass 1; grass 4 (darkened to 82 %, as sent it looks like frost), water 1 (brightness drift taken out), path 2 (also the face of a rise).
