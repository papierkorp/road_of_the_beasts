# The Pixel Look of the World (trial)

**Status: trial, draft.** Nothing here is a rule. Two looks of muted pixel art for the overworld, tried in `world_demo.tscn` (three regions side by side); style 1 is the working value (T101). Made with Nano Banana 2 (Tripo), four pictures per prompt.

## What is shared

- **Camera:** 60° above the horizon looking north, orthographic, buildings straight on and not rotated, a large roof over a short front wall, no side walls, no diagonal lines.
- **A thing:** one thing centred on a plain flat uniform grey background, no ground, no shadow, no scenery; the game cuts it out.
- **A ground:** a tile seen from straight above, flat, no shadow, no object, no horizon, edge to edge; it should be seamless.
- **Not cute without being dark:** angular shapes, muted colours, thin or no outline, worn materials. Dark is only one lever; the grounds of the first try were nearly black and too busy.

## The two style sentences

**Style 1 (olive and slate)**
```
detailed 32-bit pixel art, fine pixels, desaturated sage green, olive and slate palette, mid-value like an overcast day, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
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

**Picks of the second try:** grass style 1: 4 (darkened to 82 %, as sent it looks like frost); grass style 2: 4 (tufts and pebbles taken out, large patches weakened, because they repeat); water, both styles: 1 (brightness drift taken out); path, both styles: 2 (as sent; also the face of a rise).

## Lighter things for the world (style 1, untried)

The trees, shrubs, rocks and tall grass of the first try are nearly black on the lighter grounds and keep grey remains between their branches. These ask for a mid-value and closed forms; the background is light magenta, as grey cannot be told from bark and rock when the thing is cut out.

**Pine**
```
a single pine tree with a gently bent trunk and five or six broad flat layers of needles, muted sage and olive green needles with pale tips, warm grey-brown bark for a wuxia / xianxia game, orthographic high-angle view, fixed camera 60 degrees above the horizon looking north, as in Zelda A Link to the Past and Hyper Light Drifter, the whole thing centered with space around it, soft daylight from the upper left, no gaps showing small bits of background between the needles, on a plain flat uniform light magenta background, no ground, no shadow on the ground, no scenery, no characters, no text, no UI, detailed 32-bit pixel art, fine pixels, desaturated sage green, olive and slate palette, mid-value like an overcast day, light foliage clearly lighter than the outlines, no black areas, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

**Broadleaf tree**
```
a single old broadleaf tree with a wide rounded but angular crown of dense leaves, muted sage green with lighter olive leaves on top, short thick grey-brown trunk with visible roots for a wuxia / xianxia game, orthographic high-angle view, fixed camera 60 degrees above the horizon looking north, as in Zelda A Link to the Past and Hyper Light Drifter, the whole thing centered with space around it, soft daylight from the upper left, the crown closed without holes, on a plain flat uniform light magenta background, no ground, no shadow on the ground, no scenery, no characters, no text, no UI, detailed 32-bit pixel art, fine pixels, desaturated sage green, olive and slate palette, mid-value like an overcast day, light foliage clearly lighter than the outlines, no black areas, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

**Shrub**
```
a single low dense shrub, waist-high to a person, muted olive green leaves with lighter tips, no berries, no flowers for a wuxia / xianxia game, orthographic high-angle view, fixed camera 60 degrees above the horizon looking north, as in Zelda A Link to the Past and Hyper Light Drifter, the whole thing centered with space around it, soft daylight from the upper left, the shrub closed without holes, on a plain flat uniform light magenta background, no ground, no shadow on the ground, no scenery, no characters, no text, no UI, detailed 32-bit pixel art, fine pixels, desaturated sage green, olive and slate palette, mid-value like an overcast day, light foliage clearly lighter than the outlines, no black areas, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

**Boulder**
```
a single weathered boulder of mid-grey slate, waist-high to a person, broad angular facets, light grey on top, a little pale sage moss for a wuxia / xianxia game, orthographic high-angle view, fixed camera 60 degrees above the horizon looking north, as in Zelda A Link to the Past and Hyper Light Drifter, the whole thing centered with space around it, soft daylight from the upper left, on a plain flat uniform light magenta background, no ground, no shadow on the ground, no scenery, no characters, no text, no UI, detailed 32-bit pixel art, fine pixels, desaturated sage green, olive and slate palette, mid-value like an overcast day, light foliage clearly lighter than the outlines, no black areas, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

**Tall grass**
```
a single clump of tall wild grass, knee-high to a person, narrow upright blades in muted sage and dry straw green, lighter tips, no red, no flowers for a wuxia / xianxia game, orthographic high-angle view, fixed camera 60 degrees above the horizon looking north, as in Zelda A Link to the Past and Hyper Light Drifter, the whole thing centered with space around it, soft daylight from the upper left, on a plain flat uniform light magenta background, no ground, no shadow on the ground, no scenery, no characters, no text, no UI, detailed 32-bit pixel art, fine pixels, desaturated sage green, olive and slate palette, mid-value like an overcast day, light foliage clearly lighter than the outlines, no black areas, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

## Inside a house (style 1, untried)

The floor, furniture and the pictures of the inner world are of the earlier look, shown with 60 % of their colour, and fit so far; only what looks Japanese is made again: the mat and the wall of paper panels.

**Wall, one piece, tiles from left to right**
```
a straight piece of the back wall of a room in an old Chinese house for a wuxia / xianxia game, seen exactly from the front, flat, no perspective, pale worn plaster between dark brown timber posts, one lattice window in the middle, a timber beam along the top and a low wooden skirting along the bottom, a post on the left edge only so that copies side by side continue, fills the whole image edge to edge, no floor, no furniture, no characters, no text, detailed 32-bit pixel art, fine pixels, desaturated warm brown, bone and slate palette, mid-value like an overcast day, no black areas, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

**Rug**
```
a single rectangular woollen rug for a wuxia / xianxia game, seen from straight above, flat, its edges parallel to the image, two parts wide and three parts high, muted brick red with a border of slate blue and bone, a simple angular cloud pattern, a little worn, centered with space around it, on a plain flat uniform light magenta background, no shadow, no floor, no furniture, no text, detailed 32-bit pixel art, fine pixels, desaturated brick red, slate blue and bone palette, mid-value like an overcast day, no black areas, subtle dithering, angular shapes, no thick outlines, mature and atmospheric, inspired by Eastward and Hyper Light Drifter
```

## The way of a picture into the game

**Status: draft** (T104); the tool of steps 3 and 4 is not built.

1. **Prompt from the template:** view, light, background and style are fixed sentences, only the thing changes; a test finds a prompt without one of them.
2. **Pictures:** four per prompt; the one whose view fits best is taken, not the most beautiful one. A wrong view is made again, never corrected.
3. **Intake by one tool:** cut out, cropped to the foot, brought to its size in squares, always the same way.
4. **Measured:** brightness and colour within the range of the reference things (house, sign, path of style 1), the light from the upper left, a dark rim, no remains of the background, enough pixels for its size. What is off does not come in.
5. **Seen in the game:** a sheet with the thing beside the reference things and the tamer on the grass. The view cannot be measured safely; it is judged here: the top of a thing shows about as much more than its front as that of the house does.

## What the generators did

- **Camera:** Nano Banana 2 holds 60° and the straight front view well for single things; a room cut open comes out as an isometric corner; "isometric" and "top-down" prompts drift (a block diorama, a flat map sheet). Z Image Turbo ignored the camera. Pine prompts give bonsai.
- **Things on grey** cut out cleanly (flood fill from the edge). Use two pines and two rocks for variety.
- **Grounds:** a path picture can be a band with dark edges, which does not tile (use its middle, mirrored); a water picture can carry a brightness drift from top to bottom (remove it); grass in style 2 came out as camouflage.
- **Pixel size:** a picture has far more pixels than its square: at the old widths rocks and signs turn to mush, so the trial map draws rock 1.8, bush 1.4 and sign 0.9 squares wide and lets one ground picture cover 5 squares (`WorldMap.LOOK_SPAN`).
- **Red accent** of style 2 leaks into trees, grass and rocks; it cannot be steered to doors and cloth only.
- **Picks:** style 1: house 1, pines 2 and 1, rocks 1 and 4, shrub 1, sign 1, tall grass 1. Style 2: house 1, pines 1 and 2, rocks 1 and 3, shrub 1, sign 1, tall grass (beige and black). Grounds: see the second try.
