# Concept Art Prompts

Prompts for an image generator, **one 2D prompt per thing of the battle, and for every monster a second one for a sheet of poses**, each a complete code block to copy: it carries the shared style, so nothing has to be pasted together.

**Status: draft.** Nothing here is a rule, and what is in the game carries a line **Done** above its prompt and needs nothing more: so far the five grounds of a square, the Rock, the Thornbush and the board plate (`godot/assets/board/`) and the Emberfang (`godot/assets/monster/`). Everything else the game shows is built in code ([godot/README.md](../../godot/README.md#look-ink-on-paper)).

## Files

| File | What |
|---|---|
| [monsters.md](monsters.md) | 64 monsters, one for every square of the grid of Kin and Element (11 of them built), each with a portrait and a sheet of poses; the Tree of Life and the Sprite |
| [board.md](board.md) | the terrain of a square, the Rock, the Thornbush and the board plate |

Only the battle so far: the overworld, screens and effects have no prompts.

## The Look

The style the user chose from generated examples (2026-12-05): **ink-wash creature portraits on aged paper,** one creature per picture.

- **Ink on paper:** warm rice paper, sumi ink lines and washes; accents in cinnabar, jade and ochre.
- **Genre:** xuanhuan first, with wuxia and xianxia; hard and epic, never cute.
- **Monsters:** dark-toned beasts with horns, fangs, claws, aged bronze and gold; glowing eyes and qi as the only bright spots.
- **No team colours in a picture:** the game marks the side (blue `#335C8F`, cinnabar `#B4352B`) with a ring under the figure.

| Colour | Hex |
|---|---|
| Paper | `#EFE6D2` |
| Ink | `#1F1C19` |
| Cinnabar | `#B4352B` |
| Jade | `#33806B` |
| Ochre | `#8F6319` |

## From the Picture to the Model

The battle is a 3D board the player turns all the way round, so everything that stands on it needs a 3D model in the end. The way there: **first the 2D picture, then the model made from that picture.**

- **That is why every prompt asks for** the whole figure in frame with nothing cropped, a three-quarter view, one figure only and no scenery behind it: a picture like that can be turned into a model.
- **Pick the picture with the clearest outline,** not the one with the richest background.
- **For the model** (phone first; one square is 1 × 1 unit): the line above each prompt gives the triangles and the texture size of its model, between 600 and 6 000 triangles. Delivered as glTF binary (`.glb`), origin at the bottom centre, no ground plane, no baked light. A monster is 1 unit long, looks toward +z and is saved as `godot/assets/monster/<species id>.glb`: the game then takes it by itself. It needs no bones and no animation of its own ([godot/README.md](../../godot/README.md#look-ink-on-paper)).
- **The squares stay flat:** the terrain pictures are textures seen from above and need no model.

## The Sheet of Poses

The second prompt of a monster asks for one picture with nine poses in 3 × 3 cells: the figure of the 2D board made from pictures instead of a model ([godot/README.md](../../godot/README.md#look-ink-on-paper)). Whether the battle takes painted figures or models is open (T63).

- **The cells:** top row seen from the front (standing, attacking, recoiling), middle row the same seen from behind, bottom row gathering power from the front and from behind, then fallen.
- **Pick the sheet** whose nine cells are equally large, whose figure is the same in every cell and reaches into no neighbouring cell, and whose middle row is truly seen from behind.
- **A flat paper ground** without mist, texture or shadow: it is cut away before the sheet goes into the game as `godot/assets/monster/<species id>_sheet.png`.
- **A generator that refuses the prompt** may take it with the bottom row left out (a 3 × 2 grid).
