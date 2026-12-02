# Board

- **The board plate** is a **3D model**: the camera turns round the board and sees its sides.
- **Grounds and zones** are **2D textures**: a square is a flat plane; `tile.gdshader` and `zone.gdshader` paint it today with a colour wash, an ink edge, a pattern and one sign for the moment it acts. A texture would replace only the pattern, so it must have **no edge, no grid, no sign and no text**; it must tile seamlessly and stay readable at about 60 pixels on a phone.
- The grounds and what they do: [content.md §1](../content.md#1-ground). Grounds of the multiplayer battle (Entry/Exit/Stay …) keep the shader patterns and get no texture here.

## Board Plate

**3D model** · 2 000 – 4 000 triangles · one module, repeated

```text
Game-ready 3D model of a modular edge piece for the board of a turn-based tactics game, seen from above by an orthographic camera that rotates freely around it and tilts between steep and flat views. The board is a square of 1x1 unit squares lying on a thick slab, like an old stone altar or a weathered game board carved from dark stone: this piece is one straight edge segment, 1 unit long, 0.4 units high, 0.3 units deep, with a top lip that sits flush with the playing surface, a bevelled carved rim with a meander (key-fret) band, cracked corners, moss and ink-dark stains, and a separate matching corner piece. Style: dark xuanhuan / wuxia fantasy, weathered, hard and quiet: old stone and bronze worn by time; stylized hand-painted textures with a subtle sumi ink-wash feel and dark ink outlines painted into the texture; dark grey-brown stone with faint ochre and jade traces; no glow. No text, no ground plane, no baked lighting. Technical: two meshes (straight segment and corner), about 1200 triangles each (hard maximum 2000 each), tileable along X without seams, origin at the bottom of the inner top edge, one shared 1024x1024 PBR texture set (albedo, normal), glTF binary.
```

## Ground Textures

### Plain

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: plain packed earth and worn flagstone dust, very quiet, a few fine cracks and specks, mostly empty so other grounds stand out against it. Style: ink on paper: sumi-e brush texture and light ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19) only in thin lines; muted, low contrast, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No objects, no characters.
```

### Rubble

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: broken stones and shattered roof tiles of grey stone and faded cinnabar clay piled loosely on dust, a hard ground to cross. Style: ink on paper: sumi-e brush outlines and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), accents in faded cinnabar (#B4352B) and ochre (#8F6319); clear shapes, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Lava

**2D texture** · 2D is enough · may carry an emissive map

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a crust of black cooling rock split by a network of glowing orange-red cracks, small pools of molten light in the wider cracks, a little ash. Deliver a second matching image with only the glowing cracks on black for an emissive map. Style: ink on paper: thick sumi ink crust on warm rice paper (#EFE6D2) showing through as pale ash, glowing cracks in cinnabar (#B4352B) to orange; strong contrast, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Thornbed

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a dense mat of dry, dark bramble stems with long sharp thorns pointing in all directions over dusty earth, a few dead leaves. Style: ink on paper: sharp sumi-e brush strokes on warm rice paper (#EFE6D2), deep ink black (#1F1C19) thorns, accents in ochre (#8F6319) and dull olive; clear spiky pattern, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Binding Vines

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: thick, dark green vines coiled into tight loops and knots that lie in wait on the ground, a few tendrils curling upward like snares, little earth showing between them. Style: ink on paper: rounded sumi-e brush loops on warm rice paper (#EFE6D2), deep ink black (#1F1C19) outlines, washes of dark jade (#33806B); clear looping pattern, readable at small size and distinct from a thorn texture. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Mossbed

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: soft, deep cushions of moss in several greens with tiny ferns and a few pale flowers, a restful, healing ground. Style: ink on paper: soft dabbed sumi-e brush marks on warm rice paper (#EFE6D2), washes of jade (#33806B) and lighter green, thin ink (#1F1C19) only for small details; calm, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Springwater

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a very shallow clear spring over smooth pebbles, concentric ripples spreading from small welling points, a few reed tips at the edge. Style: ink on paper: fine sumi-e ripple lines on warm rice paper (#EFE6D2), pale blue-jade washes (#33806B lightened), thin ink (#1F1C19) for pebble outlines; calm, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Shifting Sand

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: loose pale sand blown into fine wavy ridges that seem to move, a few half-buried pebbles, nothing could stand firm on it. Style: ink on paper: flowing thin sumi-e lines on warm rice paper (#EFE6D2), light ochre washes (#8F6319 lightened); quiet but clearly wavy, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Seal Ground

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: smooth pale stone inlaid with a pattern of interlocking cinnabar seal lines and bronze nail heads, like a binding formation drawn on the floor, a few strips of talisman paper pressed into it; wild monsters are caught here. Style: ink on paper: precise brush lines in cinnabar (#B4352B) and ink (#1F1C19) on warm rice paper (#EFE6D2), small ochre (#8F6319) bronze points; ordered, ritual, readable at small size. No readable characters, only abstract brush marks. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Dragon Vein

**2D texture** · 2D is enough · may carry an emissive map

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: dark veined marble through which a thick river of golden qi runs like a buried dragon, with branching side veins and faint scale shapes along the main vein. Deliver a second matching image with only the golden veins on black for an emissive map. Style: ink on paper: dark sumi ink washes on warm rice paper (#EFE6D2), veins in gold and ochre (#8F6319 brightened); powerful, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### Voidscar

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: ground that has been torn open: jagged black rifts with nothing inside, edges curling up like burnt paper, cold violet-white light only at the rims, ash scattered around. Style: ink on paper: the rifts as pure ink black (#1F1C19), warm rice paper (#EFE6D2) torn and burnt around them, a thin violet-white line along the tears; unsettling, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

### No-Prop Ground

**2D texture** · 2D is enough

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a grating of parallel iron bars set over a shallow dark pit, rust and soot on the bars, nothing could be set up on it. Style: ink on paper: strong straight sumi ink bars (#1F1C19) on warm rice paper (#EFE6D2), rust in ochre (#8F6319); clear parallel bar pattern, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, symbols or text. No characters.
```

## Zone Textures

A zone lies over the ground for 2 rounds and moves monsters in one direction. The game scrolls the texture in that direction and draws the arrow itself, so the texture shows only the flow.

### Gale (also Push Zone of the multiplayer battle)

**2D texture** · 2D is enough · transparent

```text
Seamless tileable texture, 1024x1024, with a transparent background, for a wind overlay on the squares of a turn-based tactics game board, seen straight from above. Content: long, fast brush streaks of wind all flowing from the bottom edge to the top edge, a few torn leaves and paper scraps caught in them; the streaks thin out to full transparency between them so the ground below stays visible. Style: ink on paper: dry-brush sumi strokes in ink black (#1F1C19) at about 40 percent opacity with pale jade (#33806B) touches; clear direction, readable at small size. Tiles without seams on all four sides, especially in the flow direction. No border, no arrows, no symbols, no text.
```

### Void Pull (also Pull Zone of the multiplayer battle)

**2D texture** · 2D is enough · transparent

```text
Seamless tileable texture, 1024x1024, with a transparent background, for a pulling overlay on the squares of a turn-based tactics game board, seen straight from above. Content: dark, dragging streaks like ink being sucked through water, all flowing from the top edge to the bottom edge, stretched droplets and thin tendrils pulled along, faint violet-white glints; the streaks thin out to full transparency between them so the ground below stays visible. Style: ink on paper: wet sumi ink in black (#1F1C19) at about 50 percent opacity with thin violet-white lines; clear direction, readable at small size, distinct from a wind texture. Tiles without seams on all four sides, especially in the flow direction. No border, no arrows, no symbols, no text.
```
