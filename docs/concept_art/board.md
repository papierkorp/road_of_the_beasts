# The Board

What the board shows. Rules: [docs/battle.md §4](../battle/battle.md#4-the-board). Announced attacks and markers are lines the game lays over the squares and need no picture; neither do the plate under the board and the lines between the squares.

**Status: draft, untried.** The prompts ask for the look of the overworld, stylized hand-painted fantasy ([overworld.md](overworld.md#the-look-of-the-overworld)), so that a battle happens in the same world the tamer walks; the monsters keep the look of their models. The game still shows the pictures of the ink look until a new one replaces it.

**Every prompt with a reference picture** of the overworld as the style reference: [the sunny screen](overworld/reference_sunny.png) or [the glade](overworld/reference_glade.png); the Blocks also with the plain ground once it is made.

## Two Layers

The board has two layers, and a picture belongs to exactly one of them.

| Layer | What | How it is made | What the game does with it |
|---|---|---|---|
| The ground | what a Copy can step on: Plain, Current | a flat picture, seen straight from above, quiet and of a middle brightness | lays it as the one sheet under all squares |
| What stands | what takes a square: the Block (and every figure, [monsters.md](monsters.md)) | one object in three-quarter view from slightly above on flat grey; with the grey cut away a picture | stands it on its square with a shadow |

- **The game marks the sides:** a Copy stands on a disc in the colour of its side (the opponent's with a rim of points, so a side is known without its colour), a Statue on a plinth, a Block on stone grey. So no picture paints a disc, a base, a ring or a shadow of its own.
- **The ground stays quiet:** strong colour and light belong to what stands and to the lines of the game; a ground never looks like an obstacle.
- **Red is damage** everywhere in the game and the colour of no side; the sides are ink blue and amber. Blue carries (Current).

## The Looks

**One look per board:** every Block of a battle looks the same ([battle.md §4](../battle/battle.md#4-the-board)); the look follows the place of the battle (meadow, snow, desert, mountain …), so the board changes from region to region and never within a battle. Which look belongs to which region is not defined; until then a battle draws one of the looks below. The materials are a draft; the first picture needed is one Block for the meadow.

| Look | Block |
|---|---|
| Wood | root knot |
| Fire | basalt block |
| Water | ice block |
| Earth | rock |
| Metal | iron block |
| Wind | wind-worn rock |
| Shadow | black obelisk |
| Thunder | fused stone |

**So that the Block is known in every look,** its form stays and only the material changes: one single squat block, about as wide as it is tall, loose on the ground so it can be pushed and broken; never rooted, never a wall.

**In the game** a Block is a picture, `godot/battle/board/pictures/block_<element>.png`, its ground cut away and its foot near the bottom edge; so far only the root knot (wood) is in, and a look without a picture is shown as wood. A picture from these prompts is laid under the same name. A model of a Block is not loaded by the game.

## Plain

The sheet under all squares: nothing happens here, and it must stay quiet so everything else stands out. One picture lies over the whole board (7 × 7 squares). **Done:** in the game as `godot/battle/board/pictures/plain.png` (Nano Banana 2).

```text
Seamless tileable top-down texture, 1024x1024, the ground of a board in a turn-based tactics game of a xianxia / wuxia fantasy world, seen straight down from directly above, no perspective, no horizon, in the painting style, colours and brushwork of the reference picture. Surface: one single continuous sheet of old weathered bedrock worn smooth, without any slabs, tiles, joints or grid of lines, a soft warm grey with a faint sage-green tone, a few soft patches of lighter and darker stone, a few short fine cracks drawn with thin dark lines, a few tiny tufts of moss and specks of sand, mostly empty and very quiet. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, soft painted brushwork, matte, low in contrast, of a middle brightness (around #8A8C84) so that dark creatures and bright effects both stand out on it; warm, even daylight; no strong highlights, no deep shadows. The game draws the grid of the board itself, so the picture has none. The texture must tile without seams on all four sides. No separate slabs, no joints, no tiles, no border, frame, grid lines, symbols, runes or text. No moss, no water, no objects, no characters.
```

## Current

**Done:** in the game as `godot/battle/board/pictures/current.png` (Nano Banana 2): three arrowheads pointing north, turned the way the Current carries.

Carries a monster that enters one square on. No water: a mark whose form is the way it carries, so nothing is laid over it. The game turns the picture; in the picture it points to the top. One picture in the middle of its square, the same for every Element.

```text
Flat top-down game icon, 1024x1024, for the board of a turn-based tactics game of a xianxia / wuxia fantasy world, in the painting style of the reference picture. Three V shapes turned upside down, like three roof shapes or three mountain peaks, placed one above the other in a column, each with its tip pointing to the top edge of the picture. The lowest one is the smallest and the faintest; the middle one is larger and brighter; the top one is the largest and the brightest, with a crisp tip. Even gaps between the three, so together they read at a glance as movement toward the top. Only these three shapes, nothing else in the picture. The column is centred, symmetric left to right, and fills about two thirds of the picture; nothing touches the edges and the corners are empty. Style: stylized hand-painted fantasy, streaks of flowing pale blue light with a fine darker blue outline, like qi carried on a current, soft at the tail and sharp at the tip; one colour only, a clear light blue (#73B3E6). Background: one flat even colour, neutral mid-grey, everywhere: no texture, no mist, no shadows. No water, no waves, no border, no frame, no grid, no letters, no text.
```

## Block

Blocks steps and pushes; it can be pushed and an announced attack breaks it. It stands on its square on a stone-grey disc.

### Block: Wood (root knot)

**Done:** in the game as `block_wood.png` (Nano Banana 2), the Block of the meadow.

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (root knot) for the board. A massive knot of old roots torn out of the ground, as round and heavy as a boulder, made only of wood, with no stone and no cube inside: thick roots wound tight into a single round lump, bark split by deep cracks, moss in the hollows, the cut root ends pale. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```

### Block: Fire (basalt block)

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (basalt block) for the board. A squat block of black basalt columns fused together, cracked by heat, with dull red lava showing deep in two or three seams and ash on its top. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```

### Block: Water (ice block)

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (ice block) for the board. A squat block of old ice, clouded and cracked, with frozen air bubbles, a rim of frost and a few short thick icicles on its edges. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```

### Block: Earth (rock)

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (rock) for the board. A squat, weathered boulder: dark grey-brown stone split by deep cracks, moss in the hollows, old chisel marks on one face. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```

### Block: Metal (iron block)

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (iron block) for the board. A squat cast block of old iron like a huge ingot: pitted and rusted, with a row of heavy rivets, a broken lifting ring on top and hammer dents on one face. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```

### Block: Wind (wind-worn rock)

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (wind-worn rock) for the board. A squat mushroom rock worn by the wind: a broad, heavy cap of hard grey stone on a short thick neck that the blowing sand has eaten thin, its windward side polished smooth and its lee side rough, long streaks scoured across it all in one direction, and three short prayer ribbons in grey-teal and faded cinnabar red knotted close around the neck. Not a cube and not sandstone layers; no hole through it. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```

### Block: Shadow (black obelisk)

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (black obelisk) for the board. A squat broken obelisk of black stone, its top snapped off at a slant, worn carvings on its faces, hairline cracks with a faint dull violet light deep inside. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```

### Block: Thunder (fused stone)

```text
Game asset for a turn-based tactics game of a xianxia / wuxia fantasy world, one single object, square 1024x1024, in the painting style, colours and brushwork of the reference pictures: a block (fused stone) for the board. A squat lump of stone fused to dark glass by lightning: a blistered, glossy surface, branching pale blue-white scorch veins running down from its top, a split through the middle. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. View: the whole block in three-quarter view from slightly above, centred, nothing cropped. Style: stylized hand-painted fantasy as in a modern hand-painted adventure game, like a painted 2D illustration, not a photograph and not a 3D render: soft painted forms with bold clear simple shapes, a clear dark outline round the block and fine dark lines on its main parts, flat areas of fresh saturated colour with soft painted shading, its material readable at a glance; heavy and solid, not cute, not gloomy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm sunlight from the upper left, the block lighter on its upper left and darker on its lower right; every form readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark. Nothing under the block: no base, no disc, no rubble.
```
