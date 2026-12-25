# The Board

What the board shows. Rules: [docs/battle.md §4](../battle/battle.md#4-the-board). Announced attacks and markers are lines the game lays over the squares and need no picture; neither do the bronze frame round the board and the lines between the squares.

**Status: draft.** The grounds follow the overworld into the muted pixel look ([pixel_style.md](pixel_style.md), style 1). The prompts of Flow and Blocks still ask for stylized hand-painted fantasy (fresh colours, fine dark outlines); whether they follow is judged once a new ground lies under them (T83). The monsters keep the look of their models. In the game: one plain ground for all regions, the Flow (Nano Banana 2 with a reference) and the four Blocks of the regions; only the meadow's is shown so far.

**The prompts of Flow and Blocks with a reference picture** as the style reference: [the sunny screen](overworld/reference_sunny.png) or [the glade](overworld/reference_glade.png); the Blocks also with the ground of their region once it is made.

## Two Layers

The board has two layers, and a picture belongs to exactly one of them.

| Layer | What | How it is made | What the game does with it |
|---|---|---|---|
| The ground | what a Copy can step on: the ground of the region, Flow | a flat picture, seen straight from above, quiet and of a middle brightness | lays it as the one sheet under all squares |
| What stands | what takes a square: the Block (and every figure, [monsters.md](monsters.md)) | one object in three-quarter view from slightly above on flat grey; with the grey cut away a picture | stands it on its square with a shadow |

- **The game marks the sides:** a Copy stands on a disc in the colour of its side (the opponent's with a rim of points, so a side is known without its colour), a Statue on a plinth, a Block on stone grey. So no picture paints a disc, a base, a ring or a shadow of its own.
- **The ground stays quiet:** strong colour and light belong to what stands and to the lines of the game; a ground never looks like an obstacle.
- **Red is damage** everywhere in the game and the colour of no side; the sides are ink blue and amber. Blue carries (Flow).

## The Looks

**One ground and one Block per region:** every Block of a battle looks the same ([battle.md §4](../battle/battle.md#4-the-board)); the look follows the region the battle takes place in, so the board changes from region to region and never within a battle. **Each region has an obstacle of its own,** with its own form, not one block in another material: what they share is what makes them a Block, one heavy object about the size of its square, plainly in the way, that could be shoved one square and smashed. Which obstacle belongs to which region is a draft (T83).

| Region | Ground | Block |
|---|---|---|
| Meadow | short trodden grass | broken tree trunk |
| Snow | firm trodden snow | ice shards |
| Desert | hard packed sand | barrel cactus |
| Mountain | worn bedrock | broken stone lantern |

**In the game** a Block is a picture in `godot/battle/board/pictures/`, its ground cut away and its foot near the bottom edge; all four are made; each is `block_<region>.png`; a battle shows the meadow's until it knows its region, the show board all four. A model of a Block is not loaded by the game.

## Ground

The sheet under all squares: nothing happens here, and it must stay quiet so everything else stands out. **One ground per region,** as with the Block; the frame round the board is lacquer and bronze in every region. One picture lies over the whole board (7 × 7 squares).

**In the game** a ground is `godot/battle/board/pictures/ground_<region>.png`; a region without one shows `plain.png`, the grey stone of the earlier look. **Status: draft,** none of the four is made. The colours keep clear of what lies on them: no blue in the snow (Flow, the blue side), no gold in the sand (the amber side), no red.

**No reference picture** for these four: it would pull them back to the painted look.

### Ground: Meadow · `ground_meadow.png`

```text
a seamless tileable ground texture of a short trodden meadow: very short grass in a muted grey sage green, a little olive in soft patches, with a few small worn spots of pale grey-brown earth and a very few tiny pebbles, mid-value like an overcast day, very low contrast, all details tiny, no part that stands out, no lines, no grid, seen from straight above, flat evenly lit, no shadows, no objects, no horizon, fills the whole image edge to edge, detailed 32-bit pixel art, fine pixels, subtle dithering, calm and quiet, desaturated but not dark
```

### Ground: Snow · `ground_snow.png`

```text
a seamless tileable ground texture of firm trodden snow: packed snow in a soft neutral light grey, hardly any blue in it, clearly darker than white, with gentle slightly darker hollows, a few small spots of grey frozen earth and a very few tips of dry grass showing through, mid-value like an overcast day, very low contrast, all details tiny, no part that stands out, no lines, no grid, seen from straight above, flat evenly lit, no shadows, no objects, no horizon, fills the whole image edge to edge, detailed 32-bit pixel art, fine pixels, subtle dithering, calm and quiet, desaturated but not dark
```

### Ground: Desert · `ground_desert.png`

```text
a seamless tileable ground texture of firm desert ground: hard packed sand in a pale greyish beige, not yellow, not orange, with a few soft low ripples made by the wind, fine grain and a very few tiny pebbles, mid-value like an overcast day, very low contrast, all details tiny, no part that stands out, no lines, no grid, seen from straight above, flat evenly lit, no shadows, no objects, no horizon, fills the whole image edge to edge, detailed 32-bit pixel art, fine pixels, subtle dithering, calm and quiet, desaturated but not dark
```

### Ground: Mountain · `ground_mountain.png`

```text
a seamless tileable ground texture of worn mountain rock: one single sheet of old bedrock in a muted slate grey with a faint warm tone, soft patches of lighter and darker stone, fine grit in shallow hollows and a very few tiny specks of dull green lichen, no slabs, no joints, no deep cracks, mid-value like an overcast day, very low contrast, all details tiny, no part that stands out, no lines, no grid, seen from straight above, flat evenly lit, no shadows, no objects, no horizon, fills the whole image edge to edge, detailed 32-bit pixel art, fine pixels, subtle dithering, calm and quiet, desaturated but not dark
```

## Flow

**Done:** in the game as `godot/battle/board/pictures/flow.png` (Nano Banana 2): three arrowheads pointing north, turned the way the Flow carries.

Carries a monster that enters one square on. No water: a mark whose form is the way it carries, so nothing is laid over it. The game turns the picture; in the picture it points to the top. One picture in the middle of its square, the same for every Element.

```text
Flat top-down game icon, 1024x1024, for the board of a turn-based tactics game of a xianxia / wuxia fantasy world, in the painting style of the reference picture. Three V shapes turned upside down, like three roof shapes or three mountain peaks, placed one above the other in a column, each with its tip pointing to the top edge of the picture. The lowest one is the smallest and the faintest; the middle one is larger and brighter; the top one is the largest and the brightest, with a crisp tip. Even gaps between the three, so together they read at a glance as movement toward the top. Only these three shapes, nothing else in the picture. The column is centred, symmetric left to right, and fills about two thirds of the picture; nothing touches the edges and the corners are empty. Style: stylized hand-painted fantasy, streaks of flowing pale blue light with a fine darker blue outline, like qi carried on a current, soft at the tail and sharp at the tip; one colour only, a clear light blue (#73B3E6). Background: one flat even colour, neutral mid-grey, everywhere: no texture, no mist, no shadows. No water, no waves, no border, no frame, no grid, no letters, no text.
```

## Block

Blocks steps and pushes; it can be pushed and an announced attack breaks it. It stands on its square on a stone-grey disc.

### Block: Meadow: broken tree trunk

**Done:** in the game as `block_meadow.png` (Nano Banana 2).

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: an obstacle for the board, a broken old tree trunk. A short, thick piece of an old fallen trunk lying on its side, broken off at both ends into jagged pale splinters, hollow at one end, the bark grey-brown and deeply furrowed, green moss on its top, a small shelf fungus and a few blades of grass growing from a crack. About one and a half times as wide as it is tall, heavy, lying on its own: it could be rolled or shoved, it is not rooted. View: the whole object in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the object and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the object lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the object: no base, no disc, no rubble.
```

### Block: Snow: ice shards

**Done:** in the game as `block_snow.png` (Nano Banana 2), on the show board; in a battle once it knows its region (T83).

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: an obstacle for the board, a cluster of ice shards. A tight cluster of thick, jagged ice crystals pointing up and outward from one frozen lump, clear pale blue with white frosted edges, cloudy inside with frozen air bubbles, a cap of snow in the hollows between the shards. About as wide as it is tall, heavy, standing on its own: one solid piece that could be shoved, not a wall. View: the whole object in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the object and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the object lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the object: no base, no disc, no rubble.
```

### Block: Desert: barrel cactus

**Done:** in the game as `block_desert.png` (Nano Banana 2), on the show board; in a battle once it knows its region (T83).

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: an obstacle for the board, a barrel cactus. One fat, squat barrel cactus of three or four round lobes pressed together, deep green with paler ribs, long pale yellow spines in neat rows, two or three small red flowers on its crown. About as wide as it is tall, heavy, standing on its own with no pot and no sand: one solid piece. View: the whole object in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the object and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the object lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the object: no base, no disc, no rubble.
```

### Block: Mountain: broken stone lantern

**Done:** in the game as `block_mountain.png` (Nano Banana 2), on the show board; in a battle once it knows its region (T83).

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: an obstacle for the board, a broken stone lantern. An old Chinese stone lantern of grey granite, its roof cracked and one corner broken off, the light chamber empty and dark, lichen in yellow-green patches, its foot a heavy square plinth. Squat and solid, about one and a quarter times as tall as it is wide, standing on its own: one heavy piece that could be shoved, not a wall. View: the whole object in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the object and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the object lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the object: no base, no disc, no rubble.
```
