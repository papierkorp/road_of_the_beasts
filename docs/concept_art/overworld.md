# The Overworld, a Look

Prompts for the small map of the overworld ([godot/README.md](../../godot/README.md#look-ink-on-paper)); each is a complete code block to copy. The rules of the overworld are not defined, so this list is no more than what that map shows.

**Status: draft.** Every ground and every thing of this file is in the game, the grounds with the transitions made in code; the tamer still shows its paper figure of the ink look, since the game loads no model of the tamer yet (T63).

## The Look of the Overworld

**Bright painted realism:** the map of a monster-collecting adventure seen from above, in fresh daylight colours, with real materials and believable forms, so that the dark, realistic 3D monsters walk on it without looking pasted in. It is brighter than the battle and the monsters ([README.md](README.md#the-look)): friendly and readable, never gloomy, never cartoon, no outlines.

## One Base Tile, Everything Fitted to It

- **The base tile is the short grass** (`ground_grass.png`): it is made first, and every other picture is fitted to it.
- **Every other ground is made with the base tile as the reference picture** of the generator (in SeaArt the picture given as a reference or for image-to-image, with a strength that keeps the style and lets the content change; the names of these settings are not checked). Its prompt asks for the same painting, scale and light, so palette, brush and grain match.
- **One scale for all:** a picture of a ground covers 2 × 2 squares of the map, and a square is about one pace wide, so every detail of a ground is small. Grounds lie close in brightness, so that one can fade into the other.
- **No edges in a picture:** a ground shows only itself, evenly, without a border, a shore or a second ground. **The game makes every transition:** where grass meets a path the grass grows over the edge in an uneven line; where land meets water the game lays a wet bank and moves the water.
- **What stands** (tall grass, tree, bush, rock, sign, house) is one thing on flat grey in three-quarter view from the front and slightly above, its foot at the bottom; the game cuts the grey away. Its colours come from the same daylight as the grounds.
- **The tamer** is a person for a 3D model with bones, made like a monster ([model_3d.md](model_3d.md)).

## Base Tile · Grass · `ground_grass.png`

**Done:** in the game.

Made first; every other picture of this file is fitted to it.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon. Short lush meadow grass: a calm even lawn of fresh medium green, with fine variation between lighter yellow-green and deeper green blades, a few tiny clover leaves and a very few tiny white and yellow flowers, all small: the picture covers two by two squares of the map and one square is about one pace wide. The pattern is even over the whole picture, with no single object, patch or path that stands out, and it repeats without a visible seam on all four edges. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast, mid-bright in value; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft daylight from straight above, no cast shadows, no light from one side. No objects, no stones, no dirt, no water, no text, no frame, no signature, no watermark.
```

## Path · `ground_path.png`

**Done:** in the game.

With the base tile as the reference picture.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, brushwork, scale and light as the reference picture. A trodden dirt path: packed light warm brown earth with a sandy tone, fine grain, a few very small pebbles and a few faint darker patches, all small: the picture covers two by two squares of the map and one square is about one pace wide. Close in brightness to the grass of the reference. Only earth, evenly over the whole picture: no grass, no edge, no border, no footprints, no ruts, no single stone that stands out; it repeats without a visible seam on all four edges. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast, mid-bright in value; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft daylight from straight above, no cast shadows, no light from one side. No objects, no text, no frame, no signature, no watermark.
```

## Water · `ground_water.png`

**Done:** in the game.

With the base tile as the reference picture. The game moves it and lays the bank.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, brushwork, scale and light as the reference picture. Clear water of a pond, the same depth everywhere: a clean turquoise to teal blue, with soft lighter bands of light rippling on the surface and a faint sparkle of the sky, all small: the picture covers two by two squares of the map and one square is about one pace wide. Only open water, evenly over the whole picture: no shore, no sand, no stones, no plants, no fish, no reflection of anything, no foam; it repeats without a visible seam on all four edges. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast, mid-bright in value; it reads clearly as water; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft daylight from straight above, no cast shadows. No text, no frame, no signature, no watermark.
```

## Tall Grass · `tallgrass.png`

**Done:** in the game.

With the base tile as the reference picture. One clump stands on each square of tall grass, on the base tile, and hides the lower half of a monster in it.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one dense clump of tall wild grass, about knee-high, a little wider than tall, made of many broad upright blades that bend slightly outward, in the same fresh greens as the reference picture, a little deeper green at the base and lighter at the tips; the base of the clump is the colour of the short grass of the reference so that it grows out of it. Thick, solid blades in clear groups, no hair-thin strands. View: the whole clump in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no other plants, no flowers, no scenery. No text, no frame, no signature, no watermark.
```

## Tree · `tree.png`

**Done:** in the game (four looks: `tree`, `tree_2` to `tree_4`).

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a sturdy old broadleaf tree with a short thick trunk of warm grey-brown bark, a few strong roots at its foot and a wide round crown of fresh green leaves in large solid clumps, lighter where the sun touches the top. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Bush · `bush.png`

**Done:** in the game (two looks: `bush`, `bush_2`).

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a low round bush, knee-high, with dense fresh green leaves in solid clumps and a few bright red berries. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Rock · `rock.png`

**Done:** in the game (two looks: `rock`, `rock_2`).

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a rounded boulder, waist-high, of light warm grey stone with a few cracks and small patches of green moss on top. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Sign · `sign.png`

**Done:** in the game.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a wooden signpost, a thick board of warm brown wood on a single sturdy post, with a few carved marks that are not readable letters. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## House · `house.png`

**Done:** in the game.

A house covers 3 squares in width.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a small village house in old Chinese style, wider than tall: clean pale plastered walls with warm brown timber, a curved roof of red clay tiles, a wooden door in the middle and a paper window on each side, a low stone step before the door. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Tamer · `tamer.glb`

The reference picture of the model of the tamer, made like a monster ([model_3d.md](model_3d.md)): rig and a clip `Walk` and one for standing.

```text
Character concept art for a monster-collecting adventure game in a xianxia / wuxia world, one single person as the reference for a 3D model, square 1024x1024. A young wandering beast tamer, the hero of the game, with a clear silhouette that reads from far above: a wide conical straw hat with a cinnabar-red band, a travel robe of deep blue ending above the ankles, a broad cinnabar-red sash, a short sleeveless jacket of brown leather, sturdy cloth boots, a small bedroll and a gourd flask fastened tight on the back, a short staff strapped across the back. Pose: standing upright and relaxed in an A-pose, both arms held straight and well away from the body with open empty hands, legs a little apart, facing forward, face calm and visible under the hat. View: the whole person from the front, at eye level, centred, nothing cropped. Style: painted realism, highly detailed, believable proportions and real cloth, natural daylight colours with rich accents in cinnabar red, deep blue and old gold; brave and friendly, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: no loose strands of hair, no ribbons or cloth flying, nothing drifting off the body. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under the figure, no mist, no scenery. No text, no frame, no signature, no watermark.
```
