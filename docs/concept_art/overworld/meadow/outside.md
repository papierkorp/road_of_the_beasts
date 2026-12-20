# The Overworld: Meadow

Prompts of the first region of the overworld, the meadow of the map in the game; each is a complete code block to copy. The look, the base tile and how the game lays the pictures: [overworld.md](../../overworld.md).

**Status: draft.** Grass, path, water, tall grass, the trees, the bush, the rocks and the ledge are in the game, in the look of the overworld, under the names given here in `godot/overworld/map/pictures/`; the sign in the game is an earlier picture; everything from the houses on is untried.

| Reference | What |
|---|---|
| [reference_sunny.png](../reference_sunny.png) | the sunny screen: path, pond with a jetty, rise with stairs, the jade shrine |
| [reference_glade.png](../reference_glade.png) | the glade: deeper greens, light falling from the upper left, drifting motes, the shrine on a rise |

- **Every prompt with a reference as the style reference,** the one liked more; both are about the feel, not the view (the screens are seen at an angle, the game straight from the front).
- **Made in turn:** the grass first, then everything else with the grass as a second reference.
- **Calmer than the screens:** a ground repeats over the whole map, so it carries fewer flowers and details than the screens; the life comes from what stands on it.

## Base Tile · Grass · `ground_grass.png`

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in the painting style, colours and brushwork of the reference picture. Short fresh meadow grass: soft painted clumps of blades in two or three fresh saturated greens, a few lighter tips catching the sun, very few tiny wild flowers in cinnabar red and gold scattered far apart. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even and calm over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Light: warm sunlight from straight above, no cast shadows. No objects, no stones, no border, no text, no frame, no signature, no watermark.
```

## Path · `ground_path.png`

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in the painting style, colours and brushwork of the reference pictures. A trodden earth path that fills the whole picture from edge to edge, with no grass at its sides: warm sandy light-brown earth, softly painted, with a few small flat grey stones, each with a fine dark outline, and a few faint worn tracks running from left to right. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even and calm over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Light: warm sunlight from straight above, no cast shadows. No grass, no objects, no border, no text, no frame, no signature, no watermark.
```

## Water · `ground_water.png`

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in the painting style, colours and brushwork of the reference pictures. The still water of a clear pond filling the whole picture: a deep fresh blue-teal, lighter where the sky shows, a few soft painted ripple rings and light streaks, no shore, no plants, no leaves. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even and calm over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Light: warm sunlight from straight above. No objects, no border, no text, no frame, no signature, no watermark.
```

## Tall Grass · `tallgrass.png`

One clump stands on each square of tall grass and hides the lower half of a monster in it.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: one dense clump of tall wild grass, about knee-high, a little wider than tall, made of many broad blades that bend slightly outward, fresh saturated greens, deeper at the base and lighter at the sunlit tips, fine dark outlines on the outer blades; its base the green of the short grass so that it grows out of it. Thick, solid blades in clear groups, no hair-thin strands. View: the oblique view of a classic top-down role-playing game, the clump seen straight from the front, flat parallel projection with no perspective, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Light: warm sunlight from the upper left. Background: one flat even neutral mid-grey, everywhere; no ground, no shadow under it, no flowers, no other plants, no scenery. No text, no frame, no signature, no watermark.
```

## Tree · `tree.png`, `tree_2.png`

2.5 squares high and about as wide.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: one old broadleaf tree of a xianxia and wuxia world, a gnarled brown trunk with a few roots at its foot, a broad crown of several rounded masses of leaves in fresh saturated greens, lit and lighter on their upper left, deeper green underneath, fine dark outlines round the masses and the trunk; about two and a half times as high as a grown person. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from the front with its top a little from above, its front facing the viewer squarely, not turned (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Every part thick, solid and attached: nothing loose, no leaves drifting off it. Light: warm sunlight from the upper left, soft shadows in the hollows. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no ground, no grass, no shadow under it, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Bush · `bush.png`

0.7 high, 0.8 wide.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: one low round bush of dense leaves in fresh saturated greens, a few tiny cinnabar-red berries, lit on its upper left, fine dark outline; a little lower than waist-high, about as wide as a grown person is tall. View: the oblique view of a classic top-down role-playing game, seen straight from the front with its top a little from above, flat parallel projection with no perspective, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Every part thick, solid and attached: nothing loose. Light: warm sunlight from the upper left, soft shadows in the hollows. Background: one flat even neutral mid-grey, everywhere; no ground, no shadow under it, no scenery. No text, no frame, no signature, no watermark.
```

## Rock · `rock.png`, `rock_2.png`

About 0.7 high, 1 wide.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: one rounded grey boulder with a few cracks, a little bright moss on its top and a tuft of grass at its foot, lit on its upper left, fine dark outline; about knee-high and as wide as a grown person is tall. View: the oblique view of a classic top-down role-playing game, seen straight from the front with its top a little from above, flat parallel projection with no perspective, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Every part thick, solid and attached: nothing loose. Light: warm sunlight from the upper left, soft shadows in the cracks. Background: one flat even neutral mid-grey, everywhere; no ground, no shadow under it, no scenery. No text, no frame, no signature, no watermark.
```

## Sign · `sign.png`

**In the game,** in an earlier look. Views ([rule 12](../../overworld.md#ground-rules)): front and side.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a wooden signpost, a thick board of warm brown wood on a single sturdy post, with a few carved marks that are not readable letters. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Side** · `sign_side.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a wooden signpost, a thick board of warm brown wood on a single sturdy post, with a few carved marks that are not readable letters. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from its right side with its top a little from above, its front pointing to the left of the picture, its side facing the viewer squarely and not turned, no front and no back visible, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Ledge · `ledge.png`

The face under the edge of a rise, a square high, laid in a long strip; the game draws its edge, foot and light itself, so the picture is seamless both ways and evenly bright.

```text
Game texture for a top-down monster-collecting adventure game, square 1024x1024, seamless and tileable in both directions, left to right and top to bottom, in the painting style, colours and brushwork of the reference pictures: a steep natural bank of a meadow seen straight on, filling the whole picture from edge to edge, painted at the scale of a ground texture: warm brown earth with roots and a few small grey stones, uneven patches of fresh green grass and moss of many sizes spread over all of it; no band of grass, no stripes, no layers, no denser part at the top or the bottom. The bank runs on past every edge: no top edge, no foot, no sky. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, fine dark outlines round the thing and its main parts, warm and lively; never cute, not chibi, not glossy, not photographic. Light: soft flat light from the front, the same brightness everywhere, no lit top, no dark foot, no vignette. No figures, no text, no frame, no signature, no watermark.
```

## Houses

The buildings of every region until it has its own: [buildings/outside.md](../buildings/outside.md). The houses in the demo (`house.png`, `house_large.png`, `shop.png`) are stand-ins and are not kept.

## Water and Shore

Not in the game yet, like everything of the village below. A thing that lies flat on the ground or on water (a bridge, a stepping stone, lily pads) is seen straight down like the grounds, at their scale; the game cuts the grey away.

### Bridge · `bridge.png`

Made in an earlier look and removed; untried in this one.

One square of a bridge whose way runs up and down the map; pieces lie one after another over the water. The way running left and right: `bridge_across.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one square piece of a simple wooden footbridge in old Chinese style, its walkway of weathered warm brown planks running from the top to the bottom of the picture, the planks laid across, a low wooden rail along its left and right edges on short posts; its top and bottom ends are cut straight so that pieces lie one after another. Every detail is small: the piece covers one square of the map and one square is about as wide as a grown person is tall. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Across** · `bridge_across.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one square piece of a simple wooden footbridge in old Chinese style, its walkway of weathered warm brown planks running from the left to the right of the picture, the planks laid across, a low wooden rail along its top and bottom edges on short posts; its left and right ends are cut straight so that pieces lie one after another. Every detail is small: the piece covers one square of the map and one square is about as wide as a grown person is tall. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Reeds · `reeds.png`

With the base tile as the reference picture. A clump on the bank or in shallow water; it blocks nothing.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one dense clump of reeds and bulrushes as they grow at the edge of a pond, about knee-high, tall slender blades in fresh and yellowish greens, a few brown bulrush heads on stiff stems, the foot of the clump a darker wet green. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Lily Pads · `lilypads.png`

A group that floats on water; the game lets it rock a little.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: a small group of five round floating lily pads of fresh green with a narrow cut in each, of different sizes, lying close together, one pink and white water lily open on the largest. Every detail is small: the group covers about one square of the map and one square is about as wide as a grown person is tall. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Stepping Stone · `steppingstone.png`, `steppingstone_2.png`

One flat stone in water or on grass, one per square. The second look: `steppingstone_2.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one flat roundish stepping stone of warm grey-brown stone with a smooth worn top, a little moss at its edge, flat enough to step on. Every detail is small: the stone covers most of one square of the map and one square is about as wide as a grown person is tall. Its colour lies clearly apart from the grey background. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Second look** · `steppingstone_2.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one flat longish, with a soft bend stepping stone of warm grey-brown stone with a smooth worn top, a little moss at its edge, flat enough to step on. Every detail is small: the stone covers most of one square of the map and one square is about as wide as a grown person is tall. Its colour lies clearly apart from the grey background. View: seen straight down from directly above, with no perspective, like the ground it lies on, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft daylight from straight above, no cast shadows. Background: one flat neutral mid-grey, everywhere; no ground, no water, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Village

### Lantern · `lantern.png`, `lantern_2.png`

About as high as a person. The second look: `lantern_2.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a stone garden lantern of old Chinese style, about as high as a person: a square stone foot, a slim stone pillar, a box for the light with small square openings in which a warm light glows, and a curved stone roof with upturned corners, of warm grey stone with a little moss. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable; no rays and no glow around it. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Second look** · `lantern_2.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a lantern of old Chinese style hanging from a curved wooden post, about as high as a person: a round cream paper lantern with a red tassel, softly glowing, under a small wooden roof, the post on a square stone foot. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable; no rays and no glow around it. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Fence · `fence.png`

One square wide; pieces stand side by side. Views ([rule 12](../../overworld.md#ground-rules)): the front, and `fence_side.png` for a fence that runs up and down the map. A bamboo fence: `bamboo_fence.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one piece of a wooden fence of old Chinese style, one square wide and hip-high: two square posts of warm brown wood at its left and right ends, two crossbars between them and a row of upright slats, weathered; its left and right sides are cut straight through the middle of the posts so that pieces stand side by side. View: the fence seen straight on from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Side** · `fence_side.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one piece of a wooden fence of old Chinese style that runs straight away from the viewer, one square long and hip-high: a square post of warm brown wood at its near end and one at its far end, the far one higher up in the picture, two crossbars and a row of slats between them seen edge-on from the end as narrow upright strips one behind the other, weathered; its near and far ends are cut straight through the middle of the posts so that pieces stand one behind the other. View: the oblique view of a classic top-down role-playing game, the fence seen straight along its length from its near end with its top a little from above, so that it runs from the bottom to the top of the picture, flat parallel projection with no perspective and no vanishing point, not turned, centred, its near foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Bamboo** · `bamboo_fence.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one piece of a bamboo fence, one square wide and hip-high: upright bamboo canes of pale green and straw yellow bound with dark cord to two crossbars; its left and right sides are cut straight so that pieces stand side by side. View: the fence seen straight on from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Well · `well.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a village well of old Chinese style: a round wall of fitted grey and brown stones, knee-high, a small wooden roof of dark tiles on two posts above it, a wooden bucket on a rope hanging from a crossbar. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Bench · `bench.png`

Views ([rule 12](../../overworld.md#ground-rules)): front and side; it has no back rest, so its back is its front.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a simple wooden bench of old Chinese style for two people, a long thick seat of warm brown wood on four sturdy legs, no back, worn smooth. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Side** · `bench_side.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a simple wooden bench of old Chinese style for two people, a long thick seat of warm brown wood on four sturdy legs, no back, worn smooth. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from its right side with its top a little from above, its front pointing to the left of the picture, its side facing the viewer squarely and not turned, no front and no back visible, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

### Barrels · `barrels.png`, `barrels_2.png`

The second look: `barrels_2.png` below.

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: two wooden barrels of warm brown staves with dark iron hoops standing close together, one a little taller, a wooden lid on each and a coiled rope leaning against them. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

**Second look** · `barrels_2.png`

```text
Game asset for a top-down monster-collecting adventure game, one single object as the reference for a 3D model, square 1024x1024: a stack of three wooden crates of pale brown boards with rope handles, one lid open showing cabbages. View: the oblique view of a classic top-down role-playing game, its front seen straight on and its top a little from above, flat parallel projection with no perspective and no vanishing point, not turned to show a corner, centred, its foot at the bottom, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game: soft painted forms with clear simple shapes, fresh saturated colours, warm and lively, small lively details, fine dark outlines round the thing and its main parts; friendly and readable, not gloomy, not cute, not chibi, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even daylight from above so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```
