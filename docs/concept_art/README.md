# Concept Art Prompts

Prompts for an image generator, **one prompt per thing of the battle**, each a complete code block to copy: it carries the shared style, so nothing has to be pasted together.

**Status: trial, draft.** Nothing here is a rule. The prompts of the monsters ask for the dark, realistic look of the 3D models, those of the board for stylized hand-painted fantasy ([board.md](board.md)), those of the overworld and the inner world for muted pixel art ([pixel_style.md](pixel_style.md)); all are untried, except those of the monsters whose models are in the game ([monsters.md](monsters.md) and [monsters_second.md](monsters_second.md) mark them), and that of the plain ground of the board. What the game shows otherwise is the ink look: pictures of the board and the overworld, the paper figures of the Cragboar and the tamer, and everything built in code ([godot/README.md](../../godot/README.md#look)).

## Files

| File | What |
|---|---|
| [monsters_second.md](monsters_second.md) | The second monster of each of the 64 squares, each with the prompt of the reference picture of its 3D model (draft; those with a model in the game are marked, the others are untried) |
| [monsters.md](monsters.md) | 64 monsters, one for every square of the grid of Kin and Element (all built as data; a working picture of each but the two marked draft lies in `godot/look/figures/monsters/`, rendered from its test body), each with the prompt of the reference picture of its 3D model (trial) |
| [board.md](board.md) | the two layers of the board, in the look of the overworld: the ground of stone, and what stands on it; the Block with a look for each of the 8 Elements |
| [overworld.md](overworld.md) | the overworld: what every region shares (look, base tile, how the game lays the pictures) and the tamer as a 3D model; the prompts of each region in a folder of its own under [overworld/](overworld/meadow/outside.md), outside and inside a house: meadow (outside in the game), mountains, desert, snow; the buildings, stalls and signs of a xianxia and wuxia town ([buildings/](overworld/meadow/buildings/outside.md)) and the rooms inside ([rooms/](overworld/rooms/README.md)) |
| [inner_world/](inner_world/README.md) | the inner world: home and Heart, landmarks, array anchor, spring, buildings, grounds, decoration, in the order to make them |
| [pixel_style.md](pixel_style.md) | the look of the world as a working value: muted pixel art at 60°, the order in which the prompts are made, the way of a picture into the game, what the generators did |
| [model_3d.md](model_3d.md) | a trial: a monster as a rigged 3D model instead of a paper figure; from its prompt to the file in the game, step by step with the Reedtoad |

Screens and effects have no prompts.

## The Look of the Monsters

**Dark, realistic paintings of a xianxia and wuxia world:** the look the user chose from generated examples for the trial of the 3D models ([model_3d.md](model_3d.md)).

- **Real forms and materials:** believable anatomy, wet skin, stone, aged bronze and gold; no brush outline.
- **Dark with strong colour:** deep blacks and mid-dark grounds, a few rich saturated accents; a glow only where a prompt names it (eyes, embers, a seal).
- **Genre:** xianxia and wuxia first, with xuanhuan; hard and epic, never cute.
- **Made for a 3D model:** one thing per picture on flat neutral grey in even light, every part thick, solid and attached; nothing drifts off it.
- **No team colours in a picture:** the game marks the side (blue `#335C8F`, amber `#B88020`) with a disc under the figure.

| Accent | Hex |
|---|---|
| Cinnabar | `#B4352B` |
| Jade | `#33806B` |
| Old gold | `#8F6319` |

**The board is brighter:** stylized hand-painted fantasy in fresh colours with fine dark outlines ([board.md](board.md)); **the overworld** is muted pixel art ([pixel_style.md](pixel_style.md)). On the board what lies is flat and quiet, and what stands gets a disc from the game, so no picture paints one ([board.md](board.md#two-layers)).

The screens of the game are dark lacquer with lines of bronze.
