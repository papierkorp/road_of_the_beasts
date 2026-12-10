# The Overworld, a Look

Prompts for the small map that shows how the figures look in an overworld ([godot/README.md](../../godot/README.md#look-ink-on-paper)); each is a complete code block to copy. The rules of the overworld are not defined, so this list is no more than what that map shows.

**Status: trial, draft.** The prompts ask for the dark, realistic look of the 3D models ([model_3d.md](model_3d.md)) and are untried. The game shows the ten pictures of the ink look (the tree has three looks) until a new one replaces it under the same name in `godot/assets/overworld/`.

- **Grounds** lie flat and must repeat without a seam; a generated picture holds its pattern 2 × 2 times, and one of the four tiles is laid over 2 × 2 squares.
- **What stands** is one object on flat grey: the reference of a 3D model, or with the grey cut away a picture, its foot at the bottom; a house covers 3 squares in width. A model of such a thing is not loaded by the game.
- **The tamer** is a person for a 3D model with bones, standing with the arms held away from the body. The game does not load a model of the tamer; it shows the paper figure `tamer_paper.png`.

## Grass · `ground_grass.png`

```text
Seamless tileable ground texture for a top-down game map of a dark xianxia / wuxia fantasy world, square 1024x1024, seen straight from above with no perspective and no horizon: short wild grass, a calm field of deep green blades with a few small tufts and tiny pale flowers. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: realistic digital painting, hand-painted, matte, deep and rich in colour but low in contrast and mid-dark in value; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Tall grass · `ground_tallgrass.png`

```text
Seamless tileable ground texture for a top-down game map of a dark xianxia / wuxia fantasy world, square 1024x1024, seen straight from above with no perspective and no horizon: tall wild grass, dense upright blades in dark jade green, clearly darker and thicker than short grass; wild monsters live in it. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: realistic digital painting, hand-painted, matte, deep and rich in colour but low in contrast and mid-dark in value; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Path · `ground_path.png`

```text
Seamless tileable ground texture for a top-down game map of a dark xianxia / wuxia fantasy world, square 1024x1024, seen straight from above with no perspective and no horizon: a trodden earth path, dark warm ochre soil with small pebbles and a few faint footprints. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: realistic digital painting, hand-painted, matte, deep and rich in colour but low in contrast and mid-dark in value; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Water · `ground_water.png`

```text
Seamless tileable ground texture for a top-down game map of a dark xianxia / wuxia fantasy world, square 1024x1024, seen straight from above with no perspective and no horizon: calm deep water of a pond, dark blue-green with a few pale curved ripples. The pattern is even over the whole picture, with no single object that stands out, and repeats without a visible seam on all four edges. Style: realistic digital painting, hand-painted, matte, deep and rich in colour but low in contrast and mid-dark in value; quiet and flat, so that figures standing on it read clearly. No shadows, no light from one side, no objects, no text, no frame, no signature, no watermark.
```

## Tree · `tree.png`

```text
Concept art for a dark xianxia / wuxia fantasy game, one single object as the reference for a 3D model, square 1024x1024: an old broadleaf tree with a short thick trunk, gnarled roots and a wide round crown of dark jade-green leaves in thick solid clumps. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: realistic digital painting, highly detailed, real materials, dark and moody palette with deep blacks and rich, saturated colour accents; hard and epic, never cute, not cartoon. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Bush · `bush.png`

```text
Concept art for a dark xianxia / wuxia fantasy game, one single object as the reference for a 3D model, square 1024x1024: a low round bush with dense dark green leaves in solid clumps and a few cinnabar-red berries. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: realistic digital painting, highly detailed, real materials, dark and moody palette with deep blacks and rich, saturated colour accents; hard and epic, never cute, not cartoon. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Rock · `rock.png`

```text
Concept art for a dark xianxia / wuxia fantasy game, one single object as the reference for a 3D model, square 1024x1024: a grey boulder, waist-high, with deep cracks and a little moss. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: realistic digital painting, highly detailed, real materials, dark and moody palette with deep blacks and rich, saturated colour accents; hard and epic, never cute, not cartoon. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Sign · `sign.png`

```text
Concept art for a dark xianxia / wuxia fantasy game, one single object as the reference for a 3D model, square 1024x1024: a wooden signpost, a weathered thick board on a single sturdy post with a few carved marks that are not readable letters. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: realistic digital painting, highly detailed, real materials, dark and moody palette with deep blacks and rich, saturated colour accents; hard and epic, never cute, not cartoon. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## House · `house.png`

```text
Concept art for a dark xianxia / wuxia fantasy game, one single object as the reference for a 3D model, square 1024x1024: a small village house in old Chinese style, wider than tall: weathered plastered walls with dark timber, a curved roof of dark cinnabar-red tiles, a wooden door in the middle and a paper window on each side. View: the whole thing in three-quarter view from the front and slightly above, centred, its foot at the bottom, nothing cropped. Style: realistic digital painting, highly detailed, real materials, dark and moody palette with deep blacks and rich, saturated colour accents; hard and epic, never cute, not cartoon. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Tamer · `tamer.glb`

```text
Character concept art for a dark xianxia / wuxia fantasy game, one single person as the reference for a 3D model, square 1024x1024. A young wandering beast tamer: a wide conical bamboo hat, a travel-worn deep blue robe with a cinnabar-red sash, ending above the ankles, a bedroll and a gourd flask on the back, cloth shoes, a short staff strapped across the back. Pose: standing upright and relaxed in an A-pose, both arms held straight and well away from the body with open empty hands, legs a little apart, facing forward. View: the whole person from the front, at eye level, centred, nothing cropped. Style: realistic digital painting, highly detailed, believable proportions and real cloth, dark and moody palette with deep blacks and rich saturated colour accents in jade green, cinnabar red and old gold; hard and epic, never cute, not cartoon. Every part thick, solid and attached: no loose strands of hair, no ribbons or cloth flying, nothing drifting off the body. Light: soft even studio light so every form is readable. Background: one flat neutral mid-grey, everywhere; no ground, no shadow under the figure, no mist, no scenery. No text, no frame, no signature, no watermark.
```
