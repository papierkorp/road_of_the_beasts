# T98 · Things that sit in the world

**Decided:** the world must look like one family, not only the decorations: the pictures are checked, the prompts made one pattern, and what the game can do is done in the game ([overworld.md](../../../concept_art/overworld.md#ground-rules) rule 14, a working value).
**Built/Measured:** looked at by the agent in the game with screenshots. In the game, as drafts: a soft cast shadow under every building, landmark and decoration, driven by a sun (`SUN_*`, `SHADOW_*` in `inner_world.gd`; seen at default, noon, dusk and night), a calmer ground (`calm`, `colour_kept` in `inner_ground.gdshader`), a dark line of the same weight on screen round every placed building, landmark and decoration (`thing_outline.gdshader`, `OUTLINE_WIDTH`). Each reads better than before; the line did most for the small things. `godot/tools/picture_check.gd` measures the 38 pictures and checks the 47 prompts. Seen with the eye and measured: the pictures are tight crops (no gap at the foot), but they differ in the view (from about 10° to about 75° above the ground, estimated by eye) and in the texels a square is made of (189 to 1168).
**Built/Measured (pictures):** ten pictures are made again in the 45° view, cut out, installed and pass `picture_check` (`deco_stele`, `rock`, `lantern`, `jar`, `incense`, `dummy`, `table`, `building_wind_gate`, `tempering_pit`, `lotus_pool`); the old ones are backed up outside the project. The check runs as a test (`tests/content/test_picture_rules.gd`).
**Waiting for:** the user looks at the three drafts in the build view (Overworld → map, key I) and says whether buildings and decorations belong together now.
**Prerequisites:** the look and the camera of the world (T101): the camera is 60° now, the rules and pictures here still assume 45°.
**Sources:** screenshots of the build view: decorations, the furnace and the heart pedestal look pressed in and do not belong; the problem is general.

## For the user to decide

1. **Not built:** the feet of things dissolving into the grass; a grade of colour over everything. Each gave a small gain in the pictures; say if one is wanted.

## To confirm (chosen without the user)

- **The standard:** exactly 45° (a cube as two equal squares), 180 to 600 texels a square, a tight crop; the values follow the pictures that already fit. Rule 14 in overworld.md.
- **The sentence added to all 47 prompts** of deco, buildings, landmarks and arrays (the 45° wording). The view is set by the prompt alone; if a picture comes out in the wrong view it is made again.
- **The drafts kept by the user:** the calmer ground (60 % toward its softer mip level, 75 % of the colour, every ground but water), the line (1.2 px, 85 %, not round fences and anchors).
- **The shadow is driven by a sun** (`_set_sun(dir, reach, dark)` in `inner_world.gd`): default to the lower right (rule 8), reach 0.30, darkness 1.0; the shadow of every building, landmark and decoration turns and lengthens with it. Nothing calls it yet; the day and night clock will (working value, running game clock).

## To do

1. The pictures are made again in T104, at 60°, not from the 45° prompts here.
2. When the game clock exists, call `_set_sun` from it.

**Done when:** the user says that decorations and buildings belong together in the build view, or that the remaining difference is accepted.
