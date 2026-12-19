# The Overworld: Meadow

Prompts of the first region of the overworld, the meadow of the small map in the game; each is a complete code block to copy. The look, the base tile and how the game lays the pictures: [overworld.md](../../overworld.md).

**Status: draft.** Every ground and every thing of this file down to the house is in the game, under the names given here in `godot/assets/overworld/`; water, shore and village are untried.

## Base Tile · Grass · `ground_grass.png`

**Done:** in the game.

Made first; every other picture of this file is fitted to it.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon. Short lush meadow grass: a calm even lawn of fresh medium green, with fine variation between lighter yellow-green and deeper green blades, a few tiny clover leaves and a very few tiny white and yellow flowers, all small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even over the whole picture, with no single object, patch or path that stands out, and it repeats without a visible seam on all four edges. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast, mid-bright in value; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft daylight from straight above, no cast shadows, no light from one side. No objects, no stones, no dirt, no water, no text, no frame, no signature, no watermark.
```

## Path · `ground_path.png`

**Done:** in the game.

With the base tile as the reference picture.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, brushwork, scale and light as the reference picture. A trodden dirt path: packed light warm brown earth with a sandy tone, fine grain, a few very small pebbles and a few faint darker patches, all small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. Close in brightness to the grass of the reference. Only earth, evenly over the whole picture: no grass, no edge, no border, no footprints, no ruts, no single stone that stands out; it repeats without a visible seam on all four edges. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast, mid-bright in value; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft daylight from straight above, no cast shadows, no light from one side. No objects, no text, no frame, no signature, no watermark.
```

## Water · `ground_water.png`

**Done:** in the game.

With the base tile as the reference picture. The game moves it and lays the bank.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, brushwork, scale and light as the reference picture. Clear water of a pond, the same depth everywhere: a clean turquoise to teal blue, with soft lighter bands of light rippling on the surface and a faint sparkle of the sky, all small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. Only open water, evenly over the whole picture: no shore, no sand, no stones, no plants, no fish, no reflection of anything, no foam; it repeats without a visible seam on all four edges. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast, mid-bright in value; it reads clearly as water; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft daylight from straight above, no cast shadows. No text, no frame, no signature, no watermark.
```

## Tall Grass · `tallgrass.png`

**Done:** in the game.

With the base tile as the reference picture. One clump stands on each square of tall grass, on the base tile, and hides the lower half of a monster in it.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one dense clump of tall wild grass, about knee-high, a little wider than tall, made of many broad upright blades that bend slightly outward, in the same fresh greens as the reference picture, a little deeper green at the base and lighter at the tips; the base of the clump is the colour of the short grass of the reference so that it grows out of it. Thick, solid blades in clear groups, no hair-thin strands. View: the oblique view of a classic top-down role-playing game, the clump seen straight from the front, flat parallel projection with no perspective, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no other plants, no flowers, no scenery. No text, no frame, no signature, no watermark.
```

## Tree · `tree.png`

**Done:** in the game (four looks: `tree`, `tree_2` to `tree_4`).

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a sturdy old broadleaf tree with a short thick trunk of warm grey-brown bark, a few strong roots at its foot and a wide round crown of fresh green leaves in large solid clumps, lighter where the sun touches the top. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Bush · `bush.png`

**Done:** in the game (two looks: `bush`, `bush_2`).

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a low round bush, knee-high, with dense fresh green leaves in solid clumps and a few bright red berries. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Rock · `rock.png`

**Done:** in the game (two looks: `rock`, `rock_2`).

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a rounded boulder, waist-high, of light warm grey stone with a few cracks and small patches of green moss on top. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Sign · `sign.png`

**Done:** in the game. Views ([rule 12](../../overworld.md#ground-rules)): front and side.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a wooden signpost, a thick board of warm brown wood on a single sturdy post, with a few carved marks that are not readable letters. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Side** · `sign_side.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a wooden signpost, a thick board of warm brown wood on a single sturdy post, with a few carved marks that are not readable letters. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from its right side with its top a little from above, its front pointing to the left of the picture, its side facing the viewer squarely and not turned, no front and no back visible, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Ledge · `ledge.png`

**Done:** in the game.

The face of the meadow under the edge of a rise, a square high, laid in a long strip; its left and right sides must run on without a seam. The game draws the edge, the foot and the light from top to foot itself, and reads the picture at about the scale of the grounds, not squeezed: hence the same detail as a ground, seamless also from top to bottom, and an even brightness.

```text
Game texture for a top-down monster-collecting adventure game, square 1024x1024, seamless and tileable in both directions, left to right and top to bottom: a steep natural bank of a meadow seen straight on, filling the whole picture from edge to edge, painted at the same scale and with the same fine detail as a ground texture of grass. About two thirds of it short fresh green grass and a little clover in uneven patches; between them warm brown earth shows through, with crumbs of soil, small roots and a few small grey stones. The patches of grass and earth are of many sizes and spread unevenly over the whole picture: no band of grass, no stripes across, no layers, no rows, no denser part at the top or the bottom, no large smooth bulges. Colour: the green of a sunny meadow and a muted mid brown, not red, not orange. The bank runs on past every edge: no top edge, no foot, no sky. Style: painted realism, hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, not smooth like clay or plastic, no outlines. Light: soft flat daylight from the front; the same brightness at the top, the bottom, the left and the right, no lit top, no dark foot, no vignette, no shadow falling across it. No figures, no text, no frame, no signature, no watermark.
```

## Houses

**Status: draft.** In the game: `house.png`, `house_large.png` and `shop.png` at the sizes of the ground rules (T73). The barn is to be made again.

- **Sizes:** [overworld.md](../../overworld.md#sizes); the door is a little taller than the tamer, so a person passes it upright.
- **One shape sentence each:** the prompts share view, style, light and background word for word; only the building changes.
- **Several pictures per prompt,** the one chosen whose door sits in the middle and whose roof overhangs the walls least ([overworld.md](../../overworld.md#one-base-tile-everything-fitted-to-it)).

### Small House · `house.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: a small village house in old Chinese style, about twice as wide as high: clean pale plastered walls framed by warm brown timber posts and beams, a curved roof of red clay tiles, one paper lattice window on each side of the door. The door is tall, of dark wooden boards, and reaches almost up to the beam under the eaves, so that a grown person walks through it upright; the front wall is low, little higher than the door. The roof overhangs the walls only a little at the sides. A low stone step lies before the door, only as wide as the door. View: the oblique view of a classic top-down role-playing game, flat parallel projection with no perspective and no vanishing point: the front wall seen straight on, facing the viewer squarely and parallel to the picture, the roof seen from above behind it, perfectly symmetrical, the door exactly in the middle; only the front wall and the front slope of the roof are visible, no side wall and no gable end at all, centred, its foot a straight line at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no ground, no platform, no paving, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Large House · `house_large.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: a large village house of a wealthy family in old Chinese style, about twice as wide as high: clean pale plastered walls framed by warm brown timber posts and beams, a long curved roof of red clay tiles with a raised ridge, two paper lattice windows on each side of the door, and a shallow veranda along the whole front under the eaves, its roof carried by a row of round red-lacquered wooden posts. The door is a tall double door of dark wooden boards and reaches almost up to the beam under the eaves, so that a grown person walks through it upright; the front wall is low, little higher than the door. The roof overhangs the walls only a little at the sides. Two low stone steps lie before the door, only as wide as the door. View: the oblique view of a classic top-down role-playing game, flat parallel projection with no perspective and no vanishing point: the front wall seen straight on, facing the viewer squarely and parallel to the picture, the roof seen from above behind it, perfectly symmetrical, the door exactly in the middle; only the front wall and the front slope of the roof are visible, no side wall and no gable end at all, centred, its foot a straight line at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no ground, no platform, no paving, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Shop · `shop.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: a small village shop in old Chinese style, about twice as wide as high: warm brown timber posts and beams with a little pale plaster, a curved roof of red clay tiles, and instead of windows a wide open counter on each side of the entrance, its wooden shutters propped up as awnings. Over the entrance hangs a short cloth curtain of faded indigo, split in the middle and without any writing; before the counters stand a few woven baskets and clay jars, close to the wall. The entrance is tall and reaches almost up to the beam under the eaves, so that a grown person walks through it upright; the front wall is low, little higher than the entrance. The roof overhangs the walls only a little at the sides. A low stone step lies before the entrance, only as wide as the entrance. View: the oblique view of a classic top-down role-playing game, flat parallel projection with no perspective and no vanishing point: the front wall seen straight on, facing the viewer squarely and parallel to the picture, the roof seen from above behind it, perfectly symmetrical, the entrance exactly in the middle; only the front wall and the front slope of the roof are visible, no side wall and no gable end at all, centred, its foot a straight line at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no ground, no platform, no paving, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Barn · `barn.png`

It cannot be entered.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: a simple village barn in old Chinese style, about twice as wide as high: walls of weathered warm brown wooden planks between thick timber posts on a low base of fitted fieldstones, a thick roof of golden-brown straw thatch with a straight ridge held by bound bamboo, no windows. In the middle a wide gate of two closed wooden wings with a crossbar, as high as the wall, so that a cart would pass it. The roof overhangs the walls only a little at the sides. View: the oblique view of a classic top-down role-playing game, flat parallel projection with no perspective and no vanishing point: the front wall seen straight on, facing the viewer squarely and parallel to the picture, the roof seen from above behind it, perfectly symmetrical, the gate exactly in the middle; only the front wall and the front slope of the roof are visible, no side wall and no gable end at all, centred, its foot a straight line at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no ground, no platform, no paving, no straw on the ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Water and Shore

Not in the game yet, like everything of the village below. A thing that lies flat on the ground or on water (a bridge, a stepping stone, lily pads) is seen straight down like the grounds, at their scale; the game cuts the grey away.

### Bridge · `bridge.png`

Made (`bridge.png`); not on the map yet.

One square of a bridge whose way runs up and down the map; pieces lie one after another over the water. The way running left and right: `bridge_across.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one square piece of a simple wooden footbridge in old Chinese style, its walkway of weathered warm brown planks running from the top to the bottom of the picture, the planks laid across, a low wooden rail along its left and right edges on short posts; its top and bottom ends are cut straight so that pieces lie one after another. Every detail is small: the piece covers one square of the map and one square is about as wide as a grown person is tall. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Across** · `bridge_across.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one square piece of a simple wooden footbridge in old Chinese style, its walkway of weathered warm brown planks running from the left to the right of the picture, the planks laid across, a low wooden rail along its top and bottom edges on short posts; its left and right ends are cut straight so that pieces lie one after another. Every detail is small: the piece covers one square of the map and one square is about as wide as a grown person is tall. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Reeds · `reeds.png`

With the base tile as the reference picture. A clump on the bank or in shallow water; it blocks nothing.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one dense clump of reeds and bulrushes as they grow at the edge of a pond, about knee-high, tall slender blades in fresh and yellowish greens, a few brown bulrush heads on stiff stems, the foot of the clump a darker wet green. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Lily Pads · `lilypads.png`

A group that floats on water; the game lets it rock a little.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: a small group of five round floating lily pads of fresh green with a narrow cut in each, of different sizes, lying close together, one pink and white water lily open on the largest. Every detail is small: the group covers about one square of the map and one square is about as wide as a grown person is tall. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Stepping Stone · `steppingstone.png`, `steppingstone_2.png`

One flat stone in water or on grass, one per square. The second look: `steppingstone_2.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one flat roundish stepping stone of warm grey-brown stone with a smooth worn top, a little moss at its edge, flat enough to step on. Every detail is small: the stone covers most of one square of the map and one square is about as wide as a grown person is tall. Its colour lies clearly apart from the grey background. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Second look** · `steppingstone_2.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one flat longish, with a soft bend stepping stone of warm grey-brown stone with a smooth worn top, a little moss at its edge, flat enough to step on. Every detail is small: the stone covers most of one square of the map and one square is about as wide as a grown person is tall. Its colour lies clearly apart from the grey background. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Village

### Lantern · `lantern.png`, `lantern_2.png`

About as high as a person. The second look: `lantern_2.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a stone garden lantern of old Chinese style, about as high as a person: a square stone foot, a slim stone pillar, a box for the light with small square openings in which a warm light glows, and a curved stone roof with upturned corners, of warm grey stone with a little moss. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable; no rays and no glow around it. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Second look** · `lantern_2.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a lantern of old Chinese style hanging from a curved wooden post, about as high as a person: a round cream paper lantern with a red tassel, softly glowing, under a small wooden roof, the post on a square stone foot. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable; no rays and no glow around it. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Fence · `fence.png`

One square wide; pieces stand side by side. Views ([rule 12](../../overworld.md#ground-rules)): the front, and `fence_side.png` for a fence that runs up and down the map. A bamboo fence: `bamboo_fence.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one piece of a wooden fence of old Chinese style, one square wide and hip-high: two square posts of warm brown wood at its left and right ends, two crossbars between them and a row of upright slats, weathered; its left and right sides are cut straight through the middle of the posts so that pieces stand side by side. View: the fence seen straight on from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Side** · `fence_side.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one piece of a wooden fence of old Chinese style that runs straight away from the viewer, one square long and hip-high: a square post of warm brown wood at its near end and one at its far end, the far one higher up in the picture, two crossbars and a row of slats between them seen edge-on from the end as narrow upright strips one behind the other, weathered; its near and far ends are cut straight through the middle of the posts so that pieces stand one behind the other. View: the oblique view of a classic top-down role-playing game, the fence seen straight along its length from its near end with its top a little from above, so that it runs from the bottom to the top of the picture, flat parallel projection with no perspective and no vanishing point, not turned, centred, its near foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Bamboo** · `bamboo_fence.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one piece of a bamboo fence, one square wide and hip-high: upright bamboo canes of pale green and straw yellow bound with dark cord to two crossbars; its left and right sides are cut straight so that pieces stand side by side. View: the fence seen straight on from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Well · `well.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a village well of old Chinese style: a round wall of fitted grey and brown stones, knee-high, a small wooden roof of dark tiles on two posts above it, a wooden bucket on a rope hanging from a crossbar. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Bench · `bench.png`

Views ([rule 12](../../overworld.md#ground-rules)): front and side; it has no back rest, so its back is its front.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a simple wooden bench of old Chinese style for two people, a long thick seat of warm brown wood on four sturdy legs, no back, worn smooth. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Side** · `bench_side.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a simple wooden bench of old Chinese style for two people, a long thick seat of warm brown wood on four sturdy legs, no back, worn smooth. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from its right side with its top a little from above, its front pointing to the left of the picture, its side facing the viewer squarely and not turned, no front and no back visible, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Barrels · `barrels.png`, `barrels_2.png`

The second look: `barrels_2.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: two wooden barrels of warm brown staves with dark iron hoops standing close together, one a little taller, a wooden lid on each and a coiled rope leaning against them. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Second look** · `barrels_2.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a stack of three wooden crates of pale brown boards with rope handles, one lid open showing cabbages. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: painted realism, soft hand-painted digital painting with real materials and natural daylight colours, clear and fresh, gentle contrast; friendly and readable, not dark, not gloomy, not cartoon, no outlines. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```
