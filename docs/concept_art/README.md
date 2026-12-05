# Concept Art Prompts

Prompts for an image generator, **one 2D prompt per thing of the battle**, each a complete code block to copy: it carries the shared style, so nothing has to be pasted together.

**Status: draft.** Nothing here is a rule, and no generated picture is in the game. What the game shows today is built in code ([godot/README.md](../../godot/README.md#look-ink-on-paper)).

## Files

| File | What |
|---|---|
| [monsters.md](monsters.md) | 64 monsters, one for every square of the grid of Kin and Element (11 of them built), the Tree of Life and the Sprite |
| [board.md](board.md) | the terrain of a square, the Rock and the board plate |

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
- **For the model** (phone first; one square is 1 × 1 unit): a monster 4 000 to 6 000 triangles with a 1024² texture, a swarm the same for the whole group, the Rock and the Tree of Life 800 to 1 500 with 512². Delivered as glTF binary (`.glb`), origin at the bottom centre, no ground plane, no baked light.
- **The squares stay flat:** the terrain pictures are textures seen from above and need no model.
