# The Board

What a square shows, as one 2D picture each. Rules: [docs/battle.md §4](../battle.md#4-the-board). The grounds are flat textures (2 triangles, no model); what stands needs a model. Auras, announced attacks and markers are laid over the squares by the game and need no picture.

## Plain

**Done:** in the game as `godot/assets/board/plain.png`; no picture needed any more.

Nothing happens here; it must stay quiet so the other squares stand out.

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: plain packed earth and worn flagstone dust, very quiet, a few fine cracks and specks, mostly empty. Style: ink on paper: sumi-e brush texture and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), only in thin lines; muted and low in contrast; clear shapes, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

## Thorns

**Done:** in the game as `godot/assets/board/thorns.png`; no picture needed any more.

1 damage to a monster that enters.

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a dense tangle of dark thorny briars lying flat over dusty earth, long curved thorns pointing in all directions, a few dry leaves. Style: ink on paper: sumi-e brush texture and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), accents in faded cinnabar red (#B4352B) at the thorn tips; clear shapes, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

## Spring

**Done:** in the game as `godot/assets/board/spring.png`; no picture needed any more.

Heals the monster standing on it at the start of its turn.

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a shallow round pool of clear water welling up between smooth stones, soft concentric ripples, small water plants at the rim. Style: ink on paper: sumi-e brush texture and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), accents in jade green (#33806B) in the water; clear shapes, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

## Current

**Done:** in the game as `godot/assets/board/current.png`; no picture needed any more.

Carries a monster that enters one square on. The game lays its own arrow over it, so the flow must run from the bottom edge to the top edge.

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a fast shallow stream of water running straight from the bottom edge to the top edge, long parallel brush strokes of flow, thin white foam lines, a few pebbles under the water. Style: ink on paper: sumi-e brush texture and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), accents in pale blue-grey ink for the water; clear shapes, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

## Seal Ground

**Done:** in the game as `godot/assets/board/seal.png`; no picture needed any more.

Laid by the tamer: a wild monster that falls here is caught.

```text
Seamless tileable top-down texture, 1024x1024, for one square of a board in a turn-based tactics game, seen straight from above, flat even lighting, no perspective. Surface: a great round binding seal painted on bare stone in cinnabar red: concentric rings and radiating strokes like an old talisman diagram, brushed by hand, slightly uneven, with drips of red at the edge; abstract strokes only, no readable characters. Style: ink on paper: sumi-e brush texture and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), the seal in cinnabar red (#B4352B); clear shapes, readable at small size. The texture must tile without seams on all four sides and must not have a border, frame, grid lines, symbols or text. No characters.
```

## Rock

**Done:** in the game as the model `godot/assets/board/rock2.glb`; no picture and no model needed any more.

Blocks steps and pushes; it stands on its square as a block. A picture first, the 3D model from it.

**3D model:** about 800 triangles, 512² texture.

```text
Square illustration, 1024x1024, of a single standing rock for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A squat, weathered boulder about as wide as it is tall, with a flat base so it can stand on one square: dark grey-brown stone split by deep cracks, moss in the hollows, old chisel marks on one face, a ring of small rubble at its foot. Style: ink on paper: sumi-e brush lines and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), faint traces of ochre (#8F6319) and jade green (#33806B); weathered, hard and quiet, no glow. Three-quarter view from slightly above, the whole rock in frame with nothing cropped, centred, on bare paper with only a light wash under it, no scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

## Thornbush

**Done:** in the game as `godot/assets/board/thornbush.png`, the picture with the paper cut away on one card that faces the viewer; no picture and no model needed any more. A generated model failed: thin branches do not survive.

Stands on a square, belongs to no side; whoever comes next to it is hurt.

```text
Square illustration, 1024x1024, of a single thornbush for the board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world. A low, dense bramble about knee-high and as wide as it is tall, with a compact root clump so it can stand on one square: black twisted branches wound into a tight dome, long curved thorns pointing outward on all sides, a few withered leaves, three small cinnabar-red berries deep inside, old bones of a small animal caught in the branches. Style: ink on paper: sumi-e brush lines and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), accents in cinnabar red (#B4352B) and moss green (#5C6B3D); hostile, dry and quiet, no glow. Three-quarter view from slightly above, the whole bush in frame with nothing cropped, centred, on bare paper with only a light wash under it, no scenery and no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

## Board plate

**Done:** in the game as the model `godot/assets/board/board.glb`; no picture and no model needed any more.

The slab the squares lie on.

**3D model:** about 600 triangles, 1024² texture; the slab only, its top left plain: the game lays the squares, and the board has more than one size.

```text
Square illustration, 1024x1024, of the playing board of a turn-based tactics game in a dark xuanhuan / hard wuxia fantasy world, seen from a high three-quarter angle: a thick square slab like an old stone altar, its top one plain, pale, empty surface without a grid or lines, the rim carved with a meander band, cracked corners, moss and ink-dark stains on the sides. Style: ink on paper: sumi-e brush lines and ink washes on warm rice paper (#EFE6D2), deep ink black (#1F1C19), faint traces of ochre (#8F6319) and jade green (#33806B); weathered, hard and quiet, no glow. The whole slab in frame with nothing cropped, centred, on bare paper, nothing standing on the board, no figures. No text, no frame, no signature, no seal stamp, no watermark.
```
