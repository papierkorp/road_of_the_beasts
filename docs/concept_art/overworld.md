# The Overworld, a Look

What every region of the overworld shares: its look, the base tile and how the game lays the pictures, and the tamer ([godot/README.md](../../godot/README.md#look)). The prompts of each region stand in a file of their own; each is a complete code block to copy. The rules of the overworld and its regions are not defined (T67).

**Status: draft.** Every prompt of the overworld and of the [inner world](inner_world/README.md) is written in the look below, seen at 60°. The tamer is in the game as a model (T63).

## The Look of the Overworld

**Status: working value.** Muted pixel art in sage green, olive and slate: [pixel_style.md](pixel_style.md). The monsters and the tamer stay 3D models, shown in pixels of the same size.

## Ground Rules

**Status: trial.** The basis of the next tests of the overworld, not settled (T73).

1. **2D world, 3D figures:** grounds, heights, houses, trees and things are painted pictures; the tamer, people and monsters are 3D models rendered into the picture by one camera.
2. **One oblique view for everything,** as in classic top-down role-playing games, at 60° above the horizon: a ground and the top of anything are seen from above, what faces the viewer is seen straight on, and a top shows larger than a front. On screen a square of ground is square. A side or a back never shows; nothing has perspective or is turned over a corner.
3. **The camera of the figures** is orthographic and stands straight in front at 45°, a little flatter than the pictures, so that a face shows; a figure turns only to where it walks or looks.
4. **One measure:** the tamer is about 1 square high, and everything is sized against it ([Sizes](#sizes)).
5. **Monsters in four sizes:** small about 0.6 squares high, medium 1, large 1.6, huge 2.5; every species has one of them. In battle a monster still takes one square ([battle.md](../battle/battle.md)).
6. **Free movement:** the tamer and the monsters move freely, not from square to square; the squares are the measure by which a map is built and sized; inside as outside. A thing that stands stops only its base (a trunk, a plinth, the legs of a table), so that one walks close round it and behind what is tall.
7. **Heights:** a step in the ground is 1 square high; steps stack to terraces, and only stairs lead up and down.
8. **One light from the upper left** for every picture, model and shadow: short shadows to the lower right and back, left edges lighter.
9. **What covers what:** what stands lower on the screen covers what stands higher; a figure behind a house or a large tree shows faintly through it as an outline.
10. **The look:** one look ([The Look of the Overworld](#the-look-of-the-overworld)); a figure is set apart from the world by its shadow (darker than that of a thing, a little smaller, with a darker core) and a dark line one pixel wide.
11. **Inside as outside:** a room keeps the view, the measure, the light and the number of rows on screen.
12. **A thing with a direction has three views:** front, back and side, each seen straight on in the one view; the other side is the side mirrored. A round or symmetric thing has one view; a thing that only stands against a wall has the views of the walls it may stand at.
13. **A xianxia and wuxia world, not Japan,** outside and inside: grand old Chinese architecture of a fantasy world ([buildings](overworld/meadow/buildings/outside.md)). In a town the buildings stand wall to wall in streets; what impresses are a few landmarks much larger than the houses, walled compounds of clans and schools, and wide stairs and squares before the great buildings, while the streets stay short.
14. **One standard for every picture of a thing:** the one view of rule 2, the light of rule 8, a tight crop whose lower edge is the foot of the thing, at least 180 pixels to a square (a building 5 squares wide or high, or more: 85, as many as the game shows), brightness and colour in the range of the things of the map. The game shows all of them in pixels of one size and adds a dark line of the same weight on screen to every placed building, landmark and decoration. `godot/tools/picture_check.gd` measures the pictures and the prompts of the map, the house and the inner world against it; a new prompt holds the same sentences as the others, a new picture passes the check before it is placed. A thing without a picture in this look and view shows a plain block of its size, never an earlier picture.

**Views as files:** the front is `<name>.png`, the back `<name>_back.png`, the side `<name>_side.png`, its front pointing to the left of the picture (`<name>_2_side.png` for a second look). Each view has its own complete prompt at the thing, differing from the front only in its view sentence. Which things need which views stands at their prompts.

### Sizes

**Status: draft** of the agent (T73; the buildings T74). Heights from the ground; widths and depths of what stands on the ground, in squares. The prompts name sizes against a person (knee-high, waist-high), which this table turns into squares.

| Thing | High | Wide × deep |
|---|---|---|
| Tamer, a person | 1 | 0.5 × 0.5 |
| Door | 1.2 | 0.7 |
| Street house, small shop | eaves 1.6 a storey, two storeys about 3.5 with the roof | 2, 3 or 4 × 2, wall to wall |
| House on its own, barn | eaves 1.5, with roof about 2.5 | 3 × 2 |
| Bazaar stall | 1.3 | 1 × 1 |
| Training hall, alchemist's hall, smithy, trading house | about 3, the alchemist's hall about 4, the trading house about 5 | 6 × 3 |
| Hall of the array masters, quest hall, house of beasts | about 3 to 4 | 6 × 3 |
| Scripture pavilion | about 5 | 4 × 3 |
| Arena | 1, its stand about 3 | 8 × 6 |
| Hut of a hermit | about 2.5 | 3 × 2 |
| Tomb entrance | about 3 | 4 × 3 |
| Auction hall | about 4 | 8 × 4 |
| Compound wall, its gate | wall 2; gate about 3.5 | 1 a piece; gate 4 × 2 |
| Main hall of a clan | about 6 with its terrace | 10 × 5 |
| City gate | about 5 | 9 × 3 |
| Pagoda, colossal statue | about 9; about 7 | 4 × 4; 3 × 3 |
| Step in the ground | 1 | — |
| Broadleaf tree | 2.5 | crown 2.5 |
| Pine, fir | 3 | 2 |
| Bush | 0.7 | 0.8 |
| Rock | 0.5 to 1 | 1 |
| Tall grass | 0.5, the lower half of the tamer | 0.5 a clump |
| Sign, fence, bench | 0.6 to 0.8 | sign 0.5, fence and bench 1 |
| Lantern | 1 | 0.5 |
| Well | 0.6 | 1 × 1 |
| Table | 0.45 | 0.8 × 0.8 |
| Chair, stool | 0.6, seat 0.25 | 0.4 × 0.4 |
| Bed | 0.3 | 0.7 × 1.2 |
| Shelf, screen | 1.1 | shelf 1 × 0.4, screen 1.5 |
| Chest, stove, jar, plant | 0.3 to 0.5 | 0.5 to 1 |

## One Base Tile, Everything Fitted to It

- **Every region has a base tile** (the meadow: the short grass, `ground_grass.png`): it is made first, and every other picture of the region has to fit it.
- **One scale for all:** a picture of a ground covers 5 × 5 squares of the map, and a square is about as wide as a grown person is tall, so every detail of a ground is tiny. Grounds lie close in brightness, so that one can fade into the other.
- **No edges in a picture:** a ground shows only itself, evenly, without a border, a shore or a second ground. **The game makes every transition:** where grass meets a path the grass grows over the edge in an uneven line; where land meets water the game lays a wet bank and moves the water.
- **What stands** (tall grass, tree, bush, rock, sign, house, furniture) is one thing on a plain background whose colour is not in it ([pixel_style.md](pixel_style.md#the-look)), in the one view; the game cuts the background away.
- **What lies flat** on the ground or on water (a bridge, a stepping stone, lily pads) is one thing on such a background seen straight down.
- **Shadows:** the game lays every shadow ([Ground Rules](#ground-rules)); no picture brings its own.
- **Several pictures per prompt:** the user makes several pictures of a thing and picks the one whose view fits best.
- **Looks:** a thing may have several looks, `<name>_2`, `<name>_3`, which the game takes in turn; for each a prompt changes one sentence of the shape.
- **Heights:** a rise is ground a step higher, and rises on rises make terraces. The game draws them: the face of rock under the lower edge of a step, a square high, from the strip `<region>_ledge` (seamless from left to right, without top or foot), its sides as no more than the edge of the top, the shade, and stairs cut into the face. Nobody crosses a face or a side but by the stairs.
- **The transitions between two regions** (grass to gravel, grass to sand) are made by the game like those inside a region: the grounds of the two fray into each other over about three squares.
- **The tamer** is a person for a 3D model with bones, made like a monster ([model_3d.md](model_3d.md)).

## Regions

| Region | Base tile | Prompts | Outside in the game |
|---|---|---|---|
| Meadow | short grass | [outside](overworld/meadow/outside.md), [inside a house](overworld/meadow/interior.md) | yes |
| Mountains | sparse mountain grass and gravel | [outside](overworld/mountain/outside.md), [inside a house](overworld/mountain/interior.md) | no |
| Desert | fine sand | [outside](overworld/desert/outside.md), [inside a house](overworld/desert/interior.md) | no |
| Snow | snow | [outside](overworld/snow/outside.md), [inside a house](overworld/snow/interior.md) | no |

**Buildings** of the meadow, the pattern for the other regions ([By Region](#by-region)): [overworld/meadow/buildings/](overworld/meadow/buildings/outside.md): the street houses, the workshops, the buildings of trade, training halls, compounds and landmarks outside. Their rooms: [overworld/rooms/](overworld/rooms/README.md); the stalls: [stalls](overworld/meadow/buildings/stalls.md); the signs of the crafts: [signs](overworld/meadow/buildings/signs.md). The dwelling is furnished by region.

The pictures of the meadow keep the names they have; those of another region begin with its name (`desert_ground.png`, `desert_tree_2.png`).

**Inside a dwelling:** each region has its own room: floor, rug, wall and furniture fitted to its house, in `interior.md` beside its outside prompts. The meadow's pictures are named `interior_<thing>.png`, those of another region `<region>_interior_<thing>.png`; none is in the game.

## Rooms

**Status: working value.**

- **The usual room:** the roof is off; the back wall stands as a band seen from the front, the side walls are thin cut tops, the front wall is a low band with a gap for the entrance. No wall leans or runs together. Doors with a leaf stand in the back wall; a side wall has a gap with two posts instead, for rooms that lie side by side.
- **A place out of the ordinary** (a dream, a tomb, a secret realm): an island in the mist, without walls, its floor fading out at the edges.
- **What rooms are for:** what happens in a wuxia story: workshops (smithing, alchemy, arrays), trade (trading houses, auction houses, a shop for each craft, markets with many stalls), elegant halls where sects and clans receive guests. Beside them: the quest hall and the scripture pavilion of a sect, teahouses, houses of beasts, arenas, the tomb of a master. Living and sleeping rooms are the exception: the hut of a hermit, an expert living alone in the wild, and that seldom. Townhouses, farmhouses and barns are fronts only.

- **The mood of three rooms** is chosen: smithy, alchemy workshop, reception hall ([pictures and parts](overworld/rooms/README.md)); the other kinds have previews to choose from.
- **The heart of a workshop** is one large thing of its own: the furnace of the smithy, the cauldron of the alchemist. There are several kinds, and which one stands there shows how good the workshop is. A fire source is a thing of its own too.
- **Each craft has a sign,** seen on its building and inside, perhaps on robes.

## Places

**Status: working value.**

| Place | Trade | Buildings | Ground |
|---|---|---|---|
| Village | cloths on the ground, handcarts, plain tables; a few traders | farmhouses, a teahouse, a barn, at most a small branch of a craft (the small smithy); no wall, no great halls | packed earth |
| City | rows of fixed booths with roofs and lanterns, shops of the crafts | trading house, auction house, halls of the crafts, quest hall, arena, city gate and wall, pagoda, colossal statue; everything there is, and the grandest | streets and squares paved, green between the houses, no bare earth |
| Closed grounds of a sect, a clan or a school | none; a counter hands out what members have earned | behind a wall with one gate: main hall and reception hall, training hall, scripture pavilion, own workshops | paved like a square |

### By Region

**Status: working value.** Kind, size and place of the door of a building are the same in every region; walls, roof and colours change.

| Region | Walls | Roof |
|---|---|---|
| Meadow | pale plaster, brown timber | charcoal tiles |
| Mountains | grey stone, weathered timber | slate, weighed down with stones |
| Desert | ochre rammed earth | flat, edged with timber beams |
| Snow | dark timber, some plaster | tiles under thick snow |

- **Made anew for a region:** street houses, shop, wall, gate and one landmark of its own.
- **The same everywhere:** the halls of the guilds, so that they are known at once; in the snow with snow on the roof.

## Tamer · `tamer.glb`

**Done:** in the game (picture 2, made a model in Tripo).

The reference picture of the model of the tamer, made like a monster ([model_3d.md](model_3d.md)): rig and a clip `Walk` and one for standing.

```text
Character concept art for a monster-collecting adventure game in a xianxia / wuxia world, one single person as the reference for a 3D model, square 1024x1024. A young wandering beast tamer, the hero of the game, with a clear silhouette that reads from far above: a wide conical straw hat with a cinnabar-red band, a travel robe of deep blue ending above the ankles, a broad cinnabar-red sash, a short sleeveless jacket of brown leather, sturdy cloth boots, a small bedroll and a gourd flask fastened tight on the back, a short staff strapped across the back. Pose: standing upright and relaxed in an A-pose, both arms held straight and well away from the body with open empty hands, legs a little apart, facing forward, face calm and visible under the hat. View: the whole person from the front, at eye level, centred, nothing cropped. Style: painted realism, highly detailed, believable proportions and real cloth, natural daylight colours with rich accents in cinnabar red, deep blue and old gold; brave and friendly, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: no loose strands of hair, no ribbons or cloth flying, nothing drifting off the body. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under the figure, no mist, no scenery. No text, no frame, no signature, no watermark.
```
