# The Pixel Look of the World (trial)

**Status: trial, draft.** Nothing here is a rule. Two candidate looks of muted pixel art for the overworld, tried in `world_demo.tscn` (three regions side by side); which one is chosen, if either, is open (T101). Made with Nano Banana 2 (Tripo), four pictures per prompt.

## What is shared

- **Camera:** 60° above the horizon looking north, orthographic, buildings straight on and not rotated, a large roof over a short front wall, no side walls, no diagonal lines.
- **A thing:** one thing centred on a plain flat uniform grey background, no ground, no shadow, no scenery; the game cuts it out.
- **A ground:** a tile seen from straight above, flat, no shadow, no object, no horizon, edge to edge; it should be seamless.
- **Not cute without being dark:** angular shapes, muted colours, thin or no outline, worn materials. Dark is only one lever; the grounds of the first try were nearly black and too busy.

## The two style sentences

**Style 1 (olive and slate)**
```
detailed 32-bit pixel art, fine pixels, desaturated dark olive and slate palette, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

**Style 2 (black, bone, moss, one vermilion accent)**
```
pixel art with a restrained palette of ink black, charcoal, bone beige, muted moss green and a single vermilion accent, fine pixels, subtle texture, angular shapes, no bright colors, mature tone
```

## A thing

Replace `THING` and end with one style sentence. Things made: a traditional Chinese wooden house with a curved tiled roof (a small vermilion detail at the door in style 2), a pine tree (two), a mossy boulder (two), a low shrub, a weathered signpost with an empty board (a vermilion cloth in style 2), a clump of tall grass.

```
a single THING for a wuxia / xianxia game, orthographic high-angle view, fixed camera 60 degrees above the horizon looking north, as in Zelda A Link to the Past and Hyper Light Drifter, the whole thing centered with space around it, on a plain flat uniform grey background, no ground, no grass, no shadow on the ground, no scenery, no characters, no text, no UI, STYLE SENTENCE
```

For the house add: `the house faces the camera straight on and is not rotated, the roof is large and the front wall is a short strip with a door and two windows, no side walls, no diagonal lines`.

## The grounds, calmer and lighter (second try)

The first grounds were too dark and too busy: stones, earth patches and blades as large as the figures, all at the same strength, so that figures vanish in them. These ask for a mid-value, low contrast and few details.

**Grass, style 1**
```
a seamless tileable ground texture of short even grass in muted sage green and soft stone grey, mid-value like an overcast day, very low contrast, only a few tiny scattered pebbles, soft large patches of slightly lighter and darker grass, seen from straight above, flat evenly lit, no shadows, no objects, no horizon, fills the whole image edge to edge, detailed 32-bit pixel art, fine pixels, subtle dithering, calm and quiet, desaturated but not dark
```

**Grass, style 2**
```
a seamless tileable ground texture of short even grass in muted moss green with a few bone beige dry patches, mid-value like an overcast day, very low contrast, only a few tiny scattered pebbles, soft large patches of slightly lighter and darker grass, seen from straight above, flat evenly lit, no shadows, no objects, no horizon, fills the whole image edge to edge, pixel art, fine pixels, subtle texture, calm and quiet, muted but not dark
```

**Water (both)**
```
a seamless tileable ground texture of calm pond water in muted blue-grey, mid-value like an overcast day, faint soft ripples, low contrast, seen from straight above, flat evenly lit, no objects, no horizon, no shore, fills the whole image edge to edge, pixel art, fine pixels, subtle dithering, calm and quiet, muted but not dark
```

**Path (both)**
```
a seamless tileable ground texture of packed earth in muted warm grey-brown, mid-value like an overcast day, very low contrast, only a few tiny scattered pebbles, evenly covering the whole image, no stripe, no edges, no large stones, seen from straight above, flat evenly lit, no shadows, no objects, no horizon, fills the whole image edge to edge, pixel art, fine pixels, subtle texture, calm and quiet, muted but not dark
```

**Picks of the second try:** grass style 1: 4 (darkened to 82 %, as sent it looks like frost); grass style 2: 4 (tufts and pebbles taken out, large patches weakened, because they repeat); water, both styles: 1 (brightness drift taken out); path, both styles: 2 (not in the game yet, the full-size picture is missing).

## What the generators did

- **Camera:** Nano Banana 2 holds 60° and the straight front view well for single things; a room cut open comes out as an isometric corner; "isometric" and "top-down" prompts drift (a block diorama, a flat map sheet). Z Image Turbo ignored the camera. Pine prompts give bonsai.
- **Things on grey** cut out cleanly (flood fill from the edge). Use two pines and two rocks for variety.
- **Grounds:** a path picture can be a band with dark edges, which does not tile (use its middle, mirrored); a water picture can carry a brightness drift from top to bottom (remove it); grass in style 2 came out as camouflage.
- **Pixel size:** a picture has far more pixels than its square: at the old widths rocks and signs turn to mush, so the trial map draws rock 1.8, bush 1.4 and sign 0.9 squares wide and lets one ground picture cover 5 squares (`WorldMap.LOOK_SPAN`).
- **Red accent** of style 2 leaks into trees, grass and rocks; it cannot be steered to doors and cloth only.
- **Picks:** style 1: house 1, pines 2 and 1, rocks 1 and 4, shrub 1, sign 1, tall grass 1. Style 2: house 1, pines 1 and 2, rocks 1 and 3, shrub 1, sign 1, tall grass (beige and black). Grounds: see the second try.
