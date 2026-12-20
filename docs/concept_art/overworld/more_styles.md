# The Overworld: Further Styles to Test

Four more candidate styles for the whole world, beyond Day and Dark ([style_test.md](style_test.md)), to find one that fits beside the realistic monsters (T73). Day and Dark differ mostly in brightness; these differ in the way of painting and in the colours. Each prompt is a complete code block to copy.

**Status: draft.** Grass, path and tree of all four sets are made and stand on the map as blocks of their own, beside the game's pictures, Day and Dark; water, bush, rock and the rest come from the game's pictures. A set's pictures go to `assets/overworld/<set>/` under the names below.

| Set | Idea | Why it might work |
|---|---|---|
| **Ink** · `ink/` | Chinese ink-wash painting with light colour on rice paper | the screens of the game are ink on paper already; the world and the screens would share one hand, the dark models stand out as solid things on a light, airy ground |
| **Painted** · `painted/` | hand-painted gouache, large simple shapes, a calm ground | a ground with little detail and contrast lets every figure read without an outline or a rim |
| **Mineral** · `mineral/` | classical Chinese blue-and-green painting: malachite, azurite, gold on silk | a palette of its own instead of a darker or lighter green; solemn and clearly xianxia |
| **Autumn** · `autumn/` | the realism of Day in warm autumn colours: straw gold, ochre, rust, olive | the dark, cool monsters stand out from a warm ground by hue, not only by brightness |

- **Made in turn:** the grass first in each set, then the path with it as the reference picture, then the tree. Three pictures are enough to judge a set; the rest follows for the one chosen.
- **No monster as a style reference** in Ink, Painted and Mineral: it would pull the picture back to realism. Autumn may take one, as Day.
- **Several pictures per prompt,** the one chosen that sits best beside the monsters.

## Ink · `ink/`

**Grass** · `ink/ground_grass.png`

**Done.**

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon. Short wild meadow grass painted as small dabs and flicks of a fine brush: grey-green and pale olive washes, scattered tiny strokes of black ink for single blades, a few dry ochre touches, the warm paper showing through between them. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even over the whole picture, light and quiet, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: traditional Chinese ink-wash painting with light colour on warm rice paper: confident brush strokes of black ink in many shades from wet grey to dry black, soft graded washes of muted green, ochre and grey-blue, the paper grain visible, much empty light space; elegant, sparse and serious, never cute, not cartoon, not glossy, not photographic, not digital-smooth. Light: even, no cast shadows. No objects, no border, no seal, no calligraphy, no text, no frame, no signature, no watermark.
```

**Path** · `ink/ground_path.png`

**Done.**

With the grass of the set as the reference picture.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, brushwork, paper, scale and light as the reference picture. A trodden earth path that fills the whole picture from edge to edge, with no grass and no empty paper margin above or below it: a pale ochre wash with dry broken brush strokes for packed earth over all of it, a few small stones drawn as quick ink rings with a grey wash, two faint cart ruts as long dry strokes. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: traditional Chinese ink-wash painting with light colour on warm rice paper: confident brush strokes of black ink in many shades from wet grey to dry black, soft graded washes of muted green, ochre and grey-blue, the paper grain visible, much empty light space; elegant, sparse and serious, never cute, not cartoon, not glossy, not photographic, not digital-smooth. Light: even, no cast shadows. No objects, no border, no seal, no calligraphy, no text, no frame, no signature, no watermark.
```

**Tree** · `ink/tree.png`

**Done.**

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one old broadleaf tree of a xianxia and wuxia world, a gnarled trunk drawn with strong dry ink strokes and textured bark strokes, a broad round crown built of layered dabs of ink and grey-green wash, darker inside and lighter at the edge, a few roots at its foot; about two and a half times as high as a grown person. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from the front with its top a little from above, its front facing the viewer squarely, exactly symmetrical and not turned, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: traditional Chinese ink-wash painting with light colour on warm rice paper: confident brush strokes of black ink in many shades from wet grey to dry black, soft graded washes of muted green, ochre and grey-blue, much empty light space; elegant and serious, never cute, not cartoon, not glossy, not photographic, not digital-smooth. Every part thick, solid and attached: nothing loose, no splashes or drips drifting off it. Light: soft, from the upper left, the shadow side darker in ink. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no paper texture in the background, no ground, no shadow under it, no mist, no scenery, no seal, no calligraphy. No text, no frame, no signature, no watermark.
```

## Painted · `painted/`

**Grass** · `painted/ground_grass.png`

**Done.**

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon. Short meadow grass painted as broad soft patches of two or three close greens with a few short brush strokes for blades, a little dry yellow here and there; no single blades in detail. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even and calm over the whole picture, low in contrast, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: hand-painted stylised fantasy illustration like a gouache painting: simple clear shapes grouped into large masses, visible confident brush strokes, little fine detail, rich but slightly muted colours, mid-dark values; the ground quiet so that figures standing on it read clearly; a serious adventure, never cute, not chibi, not cartoon, no outlines, not photographic, not glossy. Light: even from straight above, no cast shadows. No objects, no border, no text, no frame, no signature, no watermark.
```

**Path** · `painted/ground_path.png`

**Done.**

With the grass of the set as the reference picture.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, brushwork, scale and light as the reference picture. A trodden earth path running from left to right: broad patches of two warm browns, a few small stones as simple rounded shapes with one light and one dark side, two faint ruts. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even and calm over the whole picture, low in contrast, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: hand-painted stylised fantasy illustration like a gouache painting: simple clear shapes grouped into large masses, visible confident brush strokes, little fine detail, rich but slightly muted colours, mid-dark values; the ground quiet so that figures standing on it read clearly; a serious adventure, never cute, not chibi, not cartoon, no outlines, not photographic, not glossy. Light: even from straight above, no cast shadows. No objects, no border, no text, no frame, no signature, no watermark.
```

**Tree** · `painted/tree.png`

**Done.**

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one old broadleaf tree of a xianxia and wuxia world, a gnarled trunk, a broad round crown made of a few large leaf clusters each painted as one mass with a light top and a dark underside, a few roots at its foot; about two and a half times as high as a grown person. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from the front with its top a little from above, its front facing the viewer squarely, exactly symmetrical and not turned, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: hand-painted stylised fantasy illustration like a gouache painting: simple clear shapes grouped into large masses of light and shadow, visible confident brush strokes, little fine detail, rich but slightly muted colours, a strong readable silhouette; a serious adventure, never cute, not chibi, not cartoon, no outlines, not photographic, not glossy. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: warm light from the upper left, cool shadows. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no ground, no platform, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```

## Mineral · `mineral/`

**Grass** · `mineral/ground_grass.png`

**Done.**

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon. Short meadow grass as an ordered pattern of small grass tufts, each tuft a few fine strokes, laid in layers of malachite green over a ground of muted blue-green, a few tufts in pale azurite and a few in ochre. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: classical Chinese blue-and-green landscape painting on aged silk: flat layered mineral pigments of malachite green, azurite blue and ochre, fine even lines in dark ink, stylised ordered forms, a faint silk texture, matte; solemn and ornamental, never cute, not cartoon, not glossy, not photographic. Light: even, no cast shadows. No gold in the grass, no objects, no border, no seal, no calligraphy, no text, no frame, no signature, no watermark.
```

**Path** · `mineral/ground_path.png`

**Done.**

With the grass of the set as the reference picture.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, pigments, scale and light as the reference picture. A trodden earth path that fills the whole picture from edge to edge, with no grass, no hills, no mountains and no landscape in it: flat layers of ochre and pale sienna earth over all of it, small stones as rounded shapes outlined in fine ink and filled with grey-blue, two faint ruts. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: classical Chinese blue-and-green landscape painting on aged silk: flat layered mineral pigments of malachite green, azurite blue and ochre, fine even lines in dark ink, stylised ordered forms, a faint silk texture, matte; solemn and ornamental, never cute, not cartoon, not glossy, not photographic. Light: even, no cast shadows. No objects, no border, no seal, no calligraphy, no text, no frame, no signature, no watermark.
```

**Tree** · `mineral/tree.png`

**Done.**

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one old broadleaf tree of a xianxia and wuxia world, a gnarled trunk of brown and ochre with fine ink lines for the bark, a broad round crown of ordered clusters of leaves in malachite green and azurite blue, each cluster outlined in fine dark ink, a thin edge of gold leaf on a few of them, a few roots at its foot; about two and a half times as high as a grown person. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from the front with its top a little from above, its front facing the viewer squarely, exactly symmetrical and not turned, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: classical Chinese blue-and-green landscape painting on aged silk: flat layered mineral pigments of malachite green, azurite blue and ochre, fine even lines in dark ink, gold leaf accents, stylised ordered forms, matte; solemn and ornamental, never cute, not cartoon, not glossy, not photographic. Every part thick, solid and attached: nothing loose, nothing drifting off it. Light: even, the shadow side of each cluster a deeper layer of the same pigment. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no silk texture in the background, no ground, no shadow under it, no mist, no clouds, no scenery, no seal, no calligraphy. No text, no frame, no signature, no watermark.
```

## Autumn · `autumn/`

**Grass** · `autumn/ground_grass.png`

**Done.**

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon. Short wild autumn meadow grass: dense single blades in straw gold, pale ochre and dull olive, some rust-red stems, a little bare brown earth and a few small fallen leaves between them; only a little green left. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: realistic digital painting as in a serious fantasy role-playing game, in warm late-afternoon autumn light: real materials with believable detail and wear, a warm palette of straw gold, ochre, rust red and olive with deep warm shadows, mid values, firm contrast and solid shading in every form; grounded and serious, not cute, not cartoon, not glossy, not soft or blurry, no outlines. Light: warm light from straight above, no cast shadows. No objects, no border, no text, no frame, no signature, no watermark.
```

**Path** · `autumn/ground_path.png`

**Done.**

With the grass of the set as the reference picture.

```text
Seamless tileable ground texture for a top-down monster-collecting adventure game, square 1024x1024, seen straight down from directly above with no perspective and no horizon, in exactly the same painting style, brushwork, scale and light as the reference picture. A trodden earth path: packed reddish-brown earth with small stones and a few cart ruts running from left to right, a little dust and a few dry fallen leaves. Every detail is small: the picture covers two by two squares of the map and one square is about as wide as a grown person is tall. The pattern is even over the whole picture, with no single part that stands out, and it repeats without a visible seam on all four edges. Style: realistic digital painting as in a serious fantasy role-playing game, in warm late-afternoon autumn light: real materials with believable detail and wear, a warm palette of straw gold, ochre, rust red and olive with deep warm shadows, mid values, firm contrast and solid shading in every form; grounded and serious, not cute, not cartoon, not glossy, not soft or blurry, no outlines. Light: warm light from straight above, no cast shadows. No objects, no border, no text, no frame, no signature, no watermark.
```

**Tree** · `autumn/tree.png`

**Done.**

```text
Game asset for a top-down monster-collecting adventure game, one single object, square 1024x1024: one old broadleaf tree of a xianxia and wuxia world in autumn, a gnarled dark trunk with deep bark and a broad round crown of dense leaves in rust red, amber and gold with a few still olive, a few roots at its foot; about two and a half times as high as a grown person. View: the oblique view of a classic top-down role-playing game, the whole thing seen straight from the front with its top a little from above, its front facing the viewer squarely, exactly symmetrical and not turned, all edges straight and parallel (flat parallel projection, no perspective, no vanishing point), centred, its foot at the bottom, nothing cropped. Style: realistic digital painting as in a serious fantasy role-playing game, in warm late-afternoon autumn light: real materials with believable detail and wear, a warm palette of straw gold, ochre, rust red and olive with deep warm shadows, mid values, firm contrast and solid shading in every form; grounded and serious, not cute, not cartoon, not glossy, not soft or blurry, no outlines. Every part thick, solid and attached: nothing loose, no falling leaves drifting off it. Light: warm light from the upper left, deep warm shadows in the hollows. Background: one flat even neutral mid-grey, everywhere, the same tone at the edges as in the middle; no ground, no platform, no shadow under it, no mist, no scenery, no figures. No text, no frame, no signature, no watermark.
```
