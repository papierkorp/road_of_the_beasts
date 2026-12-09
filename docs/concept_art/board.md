# The Board

What the board shows, as one 2D picture each. Rules: [docs/battle.md §4](../battle.md#4-the-board). Announced attacks and markers are lines the game lays over the squares and need no picture; neither do the plate under the board and the lines between the squares.

## Two Layers

The board has two layers, and a picture belongs to exactly one of them.

| Layer | What | How it is painted | What the game does with it |
|---|---|---|---|
| The ground | what a Copy can step on: Plain, Current | flat, seen straight from above, quiet and pale | lays it as the one sheet of paper under all squares |
| What stands | what takes a square: the Block (and every figure, [monsters.md](monsters.md)) | upright, three-quarter view from slightly above, strong ink and colour; nothing painted under it | cuts the paper away and stands it on its square with a shadow |

- **The game marks the sides:** a Copy stands on a disc in the colour of its side (the opponent's with a rim of points, so a side is known without its colour), a Statue on a plinth, a Block on stone grey. So no picture paints a disc, a base, a ring or a shadow of its own.
- **The ground stays quiet:** strong ink and full colour belong to what stands and to the lines of the game; a ground never looks like an obstacle.
- **Red is damage** everywhere in the game and the colour of no side; the sides are ink blue and amber. Blue carries (Current).

## The Looks

The Block has **a look per Element,** 8 pictures; which look a square takes is a rule ([battle.md §4](../battle.md#4-the-board)). The materials are a draft.

| Element | Block |
|---|---|
| Wood | root knot |
| Fire | basalt block |
| Water | ice block |
| Earth | rock |
| Metal | iron block |
| Wind | wind-worn rock |
| Shadow | black obelisk |
| Thunder | fused stone |

**So that the Block is known in every look,** its form stays and only the material changes: one single squat block, about as wide as it is tall, loose on the ground so it can be pushed and broken; never rooted, never a wall. File: `godot/assets/board/block_<element>.png`.

Those in the game carry a line **Done**. An Element without a picture is shown in the look of Earth. The paper of a Block is cut away before the picture is saved, its foot near the bottom edge.

## Plain

**Done:** in the game as `godot/assets/board/plain.png`; no picture needed any more.

The sheet under all squares: nothing happens here, and it must stay quiet so everything else stands out. One picture lies over 3 × 3 squares.

```text
Seamless tileable top-down texture, 1024x1024, the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: plain packed earth and worn flagstone dust, very quiet, a few fine cracks and specks, mostly empty. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), only in thin lines, on warm rice paper (#EFE6D2); muted and low in contrast. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

## Current

**In the game** as a sweep drawn in code (three strokes and a head); a picture from this prompt would replace it as `godot/assets/board/current.png`.

Carries a monster that enters one square on. No water: brush marks whose form is the way it carries, so nothing is laid over it. The game turns the picture; in the picture it points to the top. The prompt keeps to plain words: an earlier one was refused by the generator each time. One picture in the middle of its square, the same for every Element.

```text
Flat top-down game icon, 1024x1024, painted with a calligraphy brush in blue ink on plain paper. Three V shapes turned upside down, like three roof shapes or three mountain peaks, placed one above the other in a column, each with its tip pointing to the top edge of the picture. The lowest one is the smallest and the lightest blue, with rough dry-brush texture; the middle one is larger and darker; the top one is the largest and the darkest blue, with a crisp tip. Even gaps between the three, so together they read at a glance as movement toward the top. Only these three shapes, nothing else in the picture. The column is centred, symmetric left to right, and fills about two thirds of the picture; nothing touches the edges and the corners are empty. Style: sumi-e ink painting, one colour only, deep slate blue (#28547F), lighter where the brush runs dry; no outline, no other colour. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. No water, no waves, no border, no frame, no grid, no letters, no text.
```

## Block

Blocks steps and pushes; it can be pushed and an announced attack breaks it. It stands on its square on a stone-grey disc.

### Block: Wood (root knot)

**Done:** in the game as `godot/assets/board/block_wood.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single block (root knot) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A massive knot of old roots torn out of the ground, as round and heavy as a boulder: thick roots wound tight into a single lump, bark split by deep cracks, moss in the hollows, the cut root ends pale. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), faint traces of ochre (#8F6319) and moss green (#5C6B3D); weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Block: Fire (basalt block)

**Done:** in the game as `godot/assets/board/block_fire.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single block (basalt block) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat block of black basalt columns fused together, cracked by heat, with dull lava showing deep in two or three seams and ash on its top. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the seams in dull cinnabar red (#B4352B), no bright glow; weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Block: Water (ice block)

**Done:** in the game as `godot/assets/board/block_water.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single block (ice block) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat block of old ice, clouded and cracked, with frozen air bubbles, a rim of frost and a few short icicles on its edges. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the ice in pale blue-grey ink; weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Block: Earth (rock)

**Done:** in the game as `godot/assets/board/block_earth.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single block (rock) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat, weathered boulder: dark grey-brown stone split by deep cracks, moss in the hollows, old chisel marks on one face. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), faint traces of ochre (#8F6319) and jade green (#33806B); weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Block: Metal (iron block)

**Done:** in the game as `godot/assets/board/block_metal.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single block (iron block) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat cast block of old iron like a huge ingot: pitted and rusted, with a row of heavy rivets, a broken lifting ring on top and hammer dents on one face. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the iron in cold grey ink with ochre (#8F6319) rust; weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Block: Wind (wind-worn rock)

```text
Square illustration, 1024x1024, of a single block (wind-worn rock) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat mushroom rock worn by the wind: a broad, heavy cap of hard grey stone on a short thick neck that the blowing sand has eaten thin, its windward side polished smooth and its lee side rough, long streaks scoured across it all in one direction, and three torn prayer ribbons tied around the neck streaming out flat to one side in a strong wind. Not a cube and not sandstone layers; no hole through it. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the stone in mid grey ink, the ribbons in a cool grey-teal (#5E7F7A) with one in faded cinnabar red (#B4352B); weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Block: Shadow (black obelisk)

**Done:** in the game as `godot/assets/board/block_shadow.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single block (black obelisk) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat broken obelisk of black stone, its top snapped off at a slant, worn carvings on its faces, hairline cracks, thin black smoke clinging to it. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the stone in the deepest black with a faint dull violet (#5B4A6B) in the cracks; weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Block: Thunder (fused stone)

**Done:** in the game as `godot/assets/board/block_thunder.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single block (fused stone) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat lump of stone fused to dark glass by lightning: a blistered, glossy surface, branching scorch veins running down from its top, a split through the middle. It is about as wide as it is tall, with a flat base, and lies loose on the ground: one heavy piece that could be pushed, not rooted and not part of a wall. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the veins in pale blue-white, the stone in black ink; weathered, hard and quiet. Three-quarter view from slightly above, the whole block in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under the block: no base, no disc, no rubble, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```
