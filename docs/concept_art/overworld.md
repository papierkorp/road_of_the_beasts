# The Overworld, a Look

Prompts for the small map that shows how the paper figures look in an overworld ([godot/README.md](../../godot/README.md#look-ink-on-paper)); each is a complete code block to copy. The rules of the overworld are not defined, so this list is no more than what that map shows. The picture goes to `godot/assets/overworld/` under the name given; until it lies there the game draws the thing in code.

- **Grounds** lie flat and must repeat without a seam; a generated picture holds its pattern 2 × 2 times, and one of the four tiles is laid over 2 × 2 squares.
- **In the game:** all ten; the tree has three looks.
- **What stands** is cut from its paper like a monster; a house covers 3 squares in width.
- **The tamer** is a paper figure of two views like a monster ([README.md](README.md#the-paper-figure)).

## Grass · `ground_grass.png`

```text
Seamless tileable ground texture for a top-down 2D game map, square 1024x1024, seen straight from above with no perspective and no horizon: short grass, a calm field of fresh green brush strokes with a few small tufts and tiny flowers. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: ink on warm rice paper: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Tall grass · `ground_tallgrass.png`

```text
Seamless tileable ground texture for a top-down 2D game map, square 1024x1024, seen straight from above with no perspective and no horizon: tall wild grass, dense upright blades in deep jade green, clearly darker and thicker than a mown field; wild monsters live in it. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: ink on warm rice paper: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Path · `ground_path.png`

```text
Seamless tileable ground texture for a top-down 2D game map, square 1024x1024, seen straight from above with no perspective and no horizon: a trodden earth path, warm ochre sand with small pebbles and a few faint footprints. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: ink on warm rice paper: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Water · `ground_water.png`

```text
Seamless tileable ground texture for a top-down 2D game map, square 1024x1024, seen straight from above with no perspective and no horizon: calm clear water of a pond, deep blue-green with a few pale curved ripples drawn with the brush. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: ink on warm rice paper: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Tree · `tree.png`

```text
Game asset, square 1024x1024: one single old broadleaf tree with a short thick trunk and a wide round crown of jade-green leaves, as a flat paper cut-out for a top-down 2D game map in the manner of a classic monster-collecting role-playing game. Seen from the front and slightly from above, the whole thing in frame with empty margin on all sides, centred, its foot at the bottom, nothing cropped. Style: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; a world of dark xuanhuan / wuxia fantasy. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere. No shadow on the ground, no cast shadow, no ground, no grass around it, no mist, no texture, no scenery, no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

## Bush · `bush.png`

```text
Game asset, square 1024x1024: one single low round bush with dense green leaves and a few cinnabar-red berries, as a flat paper cut-out for a top-down 2D game map in the manner of a classic monster-collecting role-playing game. Seen from the front and slightly from above, the whole thing in frame with empty margin on all sides, centred, its foot at the bottom, nothing cropped. Style: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; a world of dark xuanhuan / wuxia fantasy. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere. No shadow on the ground, no cast shadow, no ground, no grass around it, no mist, no texture, no scenery, no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

## Rock · `rock.png`

```text
Game asset, square 1024x1024: one single grey boulder, waist-high, with cracks and a little moss, as a flat paper cut-out for a top-down 2D game map in the manner of a classic monster-collecting role-playing game. Seen from the front and slightly from above, the whole thing in frame with empty margin on all sides, centred, its foot at the bottom, nothing cropped. Style: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; a world of dark xuanhuan / wuxia fantasy. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere. No shadow on the ground, no cast shadow, no ground, no grass around it, no mist, no texture, no scenery, no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

## Sign · `sign.png`

```text
Game asset, square 1024x1024: one single wooden signpost, a weathered board on a single post with a few brush-written marks that are not readable letters, as a flat paper cut-out for a top-down 2D game map in the manner of a classic monster-collecting role-playing game. Seen from the front and slightly from above, the whole thing in frame with empty margin on all sides, centred, its foot at the bottom, nothing cropped. Style: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; a world of dark xuanhuan / wuxia fantasy. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere. No shadow on the ground, no cast shadow, no ground, no grass around it, no mist, no texture, no scenery, no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

## House · `house.png`

```text
Game asset, square 1024x1024: one single small village house in old Chinese style, wider than tall: pale plastered walls with dark timber, a curved roof of cinnabar-red tiles, a wooden door in the middle and a paper window on each side, as a flat paper cut-out for a top-down 2D game map in the manner of a classic monster-collecting role-playing game. Seen from the front and slightly from above, the whole thing in frame with empty margin on all sides, centred, its foot at the bottom, nothing cropped. Style: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; a world of dark xuanhuan / wuxia fantasy. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere. No shadow on the ground, no cast shadow, no ground, no grass around it, no mist, no texture, no scenery, no figures. No text, no frame, no signature, no seal stamp, no watermark.
```

## Tamer · `tamer_paper.png`

```text
Game asset, square 1024x1024: the same person drawn exactly twice, side by side, as flat paper cut-out figures for a top-down 2D game map. A young wandering beast tamer of a dark xuanhuan / hard wuxia fantasy world: a wide conical bamboo hat, a travel-worn deep blue robe with a cinnabar-red sash, a bedroll and a gourd flask on the back, a short staff in one hand, cloth shoes. Left half: the tamer seen from the front in three-quarter view from slightly above, turned toward the lower right, standing ready. Right half: the very same tamer seen from behind in back three-quarter view from slightly above, the back toward the viewer, the head turned away toward the upper right, standing ready. Identical in both: same proportions, clothes, colours and size; each figure centred in its half with empty margin on all sides, both on the same invisible ground line, nothing cropped, the two figures not touching. Style: sumi-e ink brush lines with bold confident outlines and ink washes, deep ink black (#1F1C19), strong saturated colours with clear contrast between light and dark; calm and determined, never cute. Background: one flat even colour, warm rice paper (#EFE6D2), everywhere. No shadow on the ground, no cast shadow, no contact shadow under the feet, no ground, no dust, no mist, no texture, no scenery. No text, no numbers, no frame, no dividing line, no signature, no seal stamp, no watermark.
```
