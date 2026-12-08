# The Board

What the board shows, as one 2D picture each. Rules: [docs/battle.md §4](../battle.md#4-the-board). Auras, announced attacks and markers are lines the game lays over the squares and need no picture; neither do the plate under the board and the lines between the squares.

## Two Layers

The board has two layers, and a picture belongs to exactly one of them.

| Layer | What | How it is painted | What the game does with it |
|---|---|---|---|
| The ground | what a monster can step on: Plain, Harm Ground, Spring, Current, Seal Ground | flat, seen straight from above, quiet and pale; on one flat paper colour, the painted part clear of the edges unless it is meant to run on | cuts the paper away, lets the rim run out and lays the picture into the one sheet of paper under all squares |
| What stands | what takes a square: the Block, the Warden (and every figure, [monsters.md](monsters.md)) | upright, three-quarter view from slightly above, strong ink and colour; nothing painted under it | cuts the paper away and stands it on a disc with a shadow |

- **The disc is the sign:** what stands has a disc under it, in the colour of its side (the opponent's with a rim of points, so a side is known without its colour), of no side (Warden) or stone grey (Block); nothing on the ground has one. So no picture paints a disc, a base, a ring or a shadow of its own.
- **The ground stays quiet:** strong ink and full colour belong to what stands and to the lines of the game; a ground never looks like an obstacle.
- **A stain says what a square does,** drawn by the game under the picture and the same in every look: cinnabar red hurts (Harm Ground), jade green heals (Spring); blue carries (Current). Red is damage everywhere in the game and the colour of no side; the sides are ink blue and amber.
- **One sheet:** only Plain covers its square. Every other ground is a thing painted on that sheet, so its picture has no ground texture of its own.

## The Looks

Harm Ground, the Block and the Warden are one rule each and have **a look per Element,** 24 pictures in all; which look a square takes is a rule ([battle.md §4](../battle.md#4-the-board)). The materials are a draft.

| Element | Harm Ground | Block | Warden |
|---|---|---|---|
| Wood | thorns | root knot | thornbush |
| Fire | lava cracks | basalt block | burning stump |
| Water | ice shards | ice block | ice crown |
| Earth | stone teeth | rock | crystal druse |
| Metal | caltrops and blades | iron block | blade bundle |
| Wind | wind sickles | wind-worn rock | razor wheel |
| Shadow | void cracks | black obelisk | bone cairn |
| Thunder | ground lightning | fused stone | storm crystal |

**So that a rule is known in every look,** its form stays and only the material changes:

| Rule | Always the same | File |
|---|---|---|
| Harm Ground | flat in the paper, jagged and pointed, much open ground between, cinnabar at the points; tiles on all four sides, one picture over 2 × 2 squares | `godot/assets/board/harm_<element>.png` |
| Block | one single squat block, about as wide as it is tall, loose on the ground so it can be pushed and broken; never rooted, never a wall | `godot/assets/board/block_<element>.png` |
| Warden | a low dome about knee-high with points turned outward on all sides, around one core | `godot/assets/board/warden_<element>.png` |

Those in the game carry a line **Done**. An Element without a picture is shown in the look of Wood (Harm Ground, Warden) or Earth (Block); a board without an Element draws its look among the Elements that have a picture. The paper of a Block and a Warden is cut away before the picture is saved, its foot near the bottom edge; a Harm Ground is saved as generated.

## Plain

**Done:** in the game as `godot/assets/board/plain.png`; no picture needed any more.

The sheet under all squares: nothing happens here, and it must stay quiet so everything else stands out. One picture lies over 3 × 3 squares.

```text
Seamless tileable top-down texture, 1024x1024, the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: plain packed earth and worn flagstone dust, very quiet, a few fine cracks and specks, mostly empty. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), only in thin lines, on warm rice paper (#EFE6D2); muted and low in contrast. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

## Spring

**In the game** as `godot/assets/board/spring.png`, of which only the middle is shown; a picture from this prompt would replace it.

Heals the monster standing on it at the start of its turn. One round picture in the middle of its square, the same for every Element.

```text
Top-down illustration, 1024x1024, of one small spring on the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. A single shallow round pool of clear water welling up inside a ring of smooth flat stones, soft concentric ripples, a few small water plants at the rim. The pool is centred and fills about three quarters of the picture; nothing touches the edges and the corners are empty. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the water in pale jade green (#33806B); quiet, lower in contrast than a figure. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. No border, frame, grid lines, symbols or text. No characters.
```

## Current

**In the game** as a sweep drawn in code (three strokes and a head); a picture from this prompt would replace it as `godot/assets/board/current.png`.

Carries a monster that enters one square on. No water: brush marks whose form is the way it carries, so nothing is laid over it. The game turns the picture; in the picture it points to the top. The prompt keeps to plain words: an earlier one was refused by the generator each time. One picture in the middle of its square, the same for every Element.

```text
Flat top-down game icon, 1024x1024, painted with a calligraphy brush in blue ink on plain paper. Three V shapes turned upside down, like three roof shapes or three mountain peaks, placed one above the other in a column, each with its tip pointing to the top edge of the picture. The lowest one is the smallest and the lightest blue, with rough dry-brush texture; the middle one is larger and darker; the top one is the largest and the darkest blue, with a crisp tip. Even gaps between the three, so together they read at a glance as movement toward the top. Only these three shapes, nothing else in the picture. The column is centred, symmetric left to right, and fills about two thirds of the picture; nothing touches the edges and the corners are empty. Style: sumi-e ink painting, one colour only, deep slate blue (#28547F), lighter where the brush runs dry; no outline, no other colour. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. No water, no waves, no border, no frame, no grid, no letters, no text.
```

## Seal Ground

**Done:** in the game as `godot/assets/board/seal.png`; no picture needed any more.

Laid by the tamer: a wild monster that falls here is caught. One round picture in the middle of its square.

```text
Top-down illustration, 1024x1024, of one binding seal painted on the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. A great round seal brushed by hand in cinnabar red: concentric rings and radiating strokes like an old talisman diagram, slightly uneven, a few drips of red at its rim; abstract strokes only, no readable characters. The seal is centred and fills about nine tenths of the picture; nothing touches the edges and the corners are empty. Style: ink on paper: sumi-e brush strokes, the seal in cinnabar red (#B4352B) only. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. No border, frame, grid lines or text. No characters.
```

## Harm Ground

1 damage to a monster that enters. Neighbouring squares of one look grow together, a single square runs out at its rim. Under every square lies **a stain,** a wash of cinnabar red with an uneven rim, the same in every look; the game draws it, so a picture needs none, but its lines must be dark enough to stand on red.

### Harm Ground: Wood (thorns)

**Done:** in the game as `godot/assets/board/harm_wood.png`; no picture needed any more.

```text
Seamless tileable top-down texture, 1024x1024, of thorns lying flat on the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. A loose tangle of thin dark thorny creepers crawling over the ground, long curved thorns, a few dry leaves; low and flat, nothing that stands up like an obstacle, much open ground in between. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the thorn tips in faded cinnabar red (#B4352B); thin lines, lower in contrast than a figure. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

### Harm Ground: Fire (lava cracks)

**Done:** in the game as `godot/assets/board/harm_fire.png`; no picture needed any more.

```text
Seamless tileable top-down texture, 1024x1024, of lava cracks lying flat on the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. A web of narrow cracks in scorched ground with dull lava showing deep inside them, a few embers and flakes of ash, the crust between the cracks dark and broken into sharp plates; low and flat, nothing that stands up like an obstacle, much open ground in between. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the lava in dull cinnabar red (#B4352B) with a little ochre (#8F6319), no bright glow; thin lines, lower in contrast than a figure. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

### Harm Ground: Water (ice shards)

**In the game** as `godot/assets/board/harm_water.png`, too pale on the red stain; a picture from this prompt replaces it.

```text
Seamless tileable top-down texture, 1024x1024, of ice shards on the ground of a board in a turn-based tactics game, seen straight from above like a map, flat even lighting, no perspective. Clusters of frozen spikes: each cluster a burst of six to ten long, sharp ice needles of different lengths shooting outward from one centre like a frost star, with a few broken splinters lying beside it. Every needle is drawn with a firm dark outline and filled with strong colour, dark at its root and lighter toward its point, so that it stays clearly visible on a red ground: nothing white, nothing pale, nothing transparent. Five or six clusters of different sizes, turned differently; much open ground in between. Style: ink on paper: sumi-e brush lines and ink washes, the outlines in deep indigo ink (#1E2F4F), the ice filled with saturated cold blue (#2C6FA8) and teal (#2F8F97), only a thin highlight line of pale blue along one edge of each needle; bold shapes with firm outlines. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows, no frost haze around the clusters. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

### Harm Ground: Earth (stone teeth)

**Done:** in the game as `godot/assets/board/harm_earth.png`; no picture needed any more.

```text
Seamless tileable top-down texture, 1024x1024, of stone teeth breaking through the ground of a board in a turn-based tactics game, seen straight from above like a map, flat even lighting, no perspective. Tight clusters of short, dark, jagged rock spikes that have burst up through the ground: seen from directly above each cluster is a dark, many-pointed star of sharp wedges, five to nine of them, with short cracks running out from its foot and a little rubble around it. Five or six clusters of different sizes, strong and dark, clearly stone and not ice or glass: heavy, matt, rough; much open ground in between. Style: ink on paper: sumi-e brush lines and dark ink washes, deep ink black (#1F1C19), the stone in dark grey-brown ink with ochre (#8F6319) on its faces, the sharpest points in faded cinnabar red (#B4352B); bold shapes with firm outlines. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

### Harm Ground: Metal (caltrops and blades)

**Done:** in the game as `godot/assets/board/harm_metal.png`; no picture needed any more.

```text
Seamless tileable top-down texture, 1024x1024, of caltrops and blades lying flat on the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Iron caltrops and broken sword blades strewn over the ground, points up, rusted and nicked, a few links of chain; low and flat, nothing that stands up like an obstacle, much open ground in between. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the iron in cold grey ink with ochre (#8F6319) rust, the points in faded cinnabar red (#B4352B); thin lines, lower in contrast than a figure. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

### Harm Ground: Wind (wind sickles)

```text
Seamless tileable top-down texture, 1024x1024, of ground cut by blades of wind on a board in a turn-based tactics game, seen straight from above like a map, flat even lighting, no perspective. Small whirls of wind turned to blades: each whirl is three or four bold crescent-shaped brush strokes, like sickles, circling one empty centre as a pinwheel, each crescent thick in its middle and ending in two needle-sharp points, with a short fine gash cut into the ground where a point touches it. Six or seven whirls of different sizes, turning the same way, a few single crescents flying loose between them; much open ground in between. Clearly curved and spinning: no straight parallel strokes, no feathers, no hatching, no flakes of stone. Style: ink on paper: sumi-e brush strokes, deep ink black (#1F1C19) thinning to a cool grey-teal (#5E7F7A) where the brush runs dry, the sharpest points in faded cinnabar red (#B4352B); bold shapes. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

### Harm Ground: Shadow (void cracks)

**Done:** in the game as `godot/assets/board/harm_shadow.png`; no picture needed any more.

```text
Seamless tileable top-down texture, 1024x1024, of void cracks lying flat on the ground of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Ragged black cracks torn into the ground like claw marks, thin wisps of black smoke curling out of them, small bone splinters at their rims; low and flat, nothing that stands up like an obstacle, much open ground in between. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the cracks in the deepest black, a faint dull violet (#5B4A6B) inside them, the splinter tips in faded cinnabar red (#B4352B); thin lines, lower in contrast than a figure. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
```

### Harm Ground: Thunder (ground lightning)

```text
Seamless tileable top-down texture, 1024x1024, of lightning crawling over the ground of a board in a turn-based tactics game, seen straight from above like a map, flat even lighting, no perspective. Short, bold bolts of lightning lying on the ground: each one a thick angular zigzag with three or four sharp bends, like the classic sign for lightning, wide in the middle and ending in a needle point at both ends, with one or two short side forks and a small black scorch mark where each point touches the ground. Seven or eight separate bolts of different sizes, turned in different directions, none touching another; much open ground in between. Clearly angular: no curved lines, no webs, no star-shaped blots, no cracks, no branches like twigs or roots. Style: ink on paper: sumi-e brush strokes, the bolts in strong electric blue (#2F6FB5) with a pale yellow (#E8D27A) core and a thin deep ink black (#1F1C19) outline, a few points in faded cinnabar red (#B4352B); bold shapes. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. The texture must tile without seams on all four sides. No border, frame, grid lines, symbols or text. No characters.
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

## Warden

Stands on a square, belongs to no side and has HP; whoever comes next to it is hurt. It stands on a disc in the colour of no side.

### Warden: Wood (thornbush)

**Done:** in the game as `godot/assets/board/warden_wood.png`, the picture with the paper cut away on a card that faces the viewer; no picture needed any more.

```text
Square illustration, 1024x1024, of a single hostile thing (thornbush) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low, dense bramble: black twisted branches wound into a tight dome, long curved thorns pointing outward on all sides, a few withered leaves, three small cinnabar-red berries deep inside, old bones of a small animal caught in the branches. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), accents in cinnabar red (#B4352B) and moss green (#5C6B3D); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Warden: Fire (burning stump)

**Done:** in the game as `godot/assets/board/warden_fire.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single hostile thing (burning stump) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low charred tree stump bristling with burnt, pointed branch stubs on all sides like spikes, its heart glowing, short flames licking out between the stubs, sparks spitting outward. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the flames and the heart in cinnabar red (#B4352B) and ochre (#8F6319); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Warden: Water (ice crown)

**Done:** in the game as `godot/assets/board/warden_water.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single hostile thing (ice crown) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low cluster of long ice spikes grown from one core and pointing outward on all sides like a frozen burst, the core clouded, the tips clear and needle-sharp, frost on its foot. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the ice in pale blue-grey ink, a few tips in cinnabar red (#B4352B); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Warden: Earth (crystal druse)

**Done:** in the game as `godot/assets/board/warden_earth.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single hostile thing (crystal druse) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low cluster of sharp rock crystals grown from one lump of stone and pointing outward on all sides, the longest in the middle, some broken off, grit at its foot. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the crystals in pale ochre (#8F6319) and grey ink, a few tips in cinnabar red (#B4352B); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Warden: Metal (blade bundle)

**Done:** in the game as `godot/assets/board/warden_metal.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single hostile thing (blade bundle) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low bundle of old swords and spearheads bound together with chain around a short post, every point turned outward on all sides, notched and rusted. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the iron in cold grey ink with ochre (#8F6319) rust, a few points in cinnabar red (#B4352B); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Warden: Wind (razor wheel)

**Done:** in the game as `godot/assets/board/warden_wind.png`; no picture needed any more.

```text
Square illustration, 1024x1024, of a single hostile thing (razor wheel) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A short pole of bleached wood carrying a wheel of thin curved bone blades that spins in the wind, the blades pointing outward on all sides, torn strips of cloth streaming from it. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the blades in pale bone white and grey ink, the cloth in faded cinnabar red (#B4352B); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Warden: Shadow (bone cairn)

```text
Square illustration, 1024x1024, of a single hostile thing (bone cairn) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low grave marker overgrown by a curse: a squat, cracked cairn of black stones with a ring of long curved bone claws and broken ribs growing out of it on every side, their points turned outward and upward like the legs of a dead spider, a single horned animal skull set on top as its core, a dull violet glow in its eye sockets and in the cracks of the stones, thin black smoke rising from it. Solid and heavy, clearly bone and stone: not a bush, no thin vines, no thorny twigs, no wire. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the stones in the deepest black, the bone in pale grey ink, a dull violet (#5B4A6B) glow inside, a few claw tips in cinnabar red (#B4352B); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

### Warden: Thunder (storm crystal)

```text
Square illustration, 1024x1024, of a single hostile thing (storm crystal) for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low storm crystal: a squat lump of scorched black stone split open by lightning, with a crown of thick, jagged, angular shards of blue-white fused glass bursting out of the split on every side, each shard shaped like a zigzag bolt of lightning with a needle point turned outward, a bright electric-blue core glowing in the split, and three short bold arcs of lightning jumping between the points. Solid and heavy, few and thick shapes: no thin rods, no wires, no sticks, no metal. It is about knee-high and as wide as it is tall, a compact dome around one core, so it can stand on one square. Style: ink on paper: sumi-e brush lines and ink washes, deep ink black (#1F1C19), the stone in black ink, the shards in strong electric blue (#2F6FB5) with pale yellow (#E8D27A) edges and firm dark outlines, a few points in cinnabar red (#B4352B); hostile, dry and quiet. Three-quarter view from slightly above, the whole thing in frame with nothing cropped, centred. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere: no paper texture, no stains, no mist, no shadows. Nothing under it: no base, no disc, no ground. No scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```
