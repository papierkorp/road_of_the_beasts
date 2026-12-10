# Concept Art Prompts

Prompts for an image generator, **one prompt per thing of the battle**, each a complete code block to copy: it carries the shared style, so nothing has to be pasted together.

**Status: draft.** Nothing here is a rule, and what is in the game carries a line **Done** above its prompt and needs nothing more: so far the ground Plain and the looks of the Block (`godot/assets/board/`). Everything else the game shows is built in code ([godot/README.md](../../godot/README.md#look-ink-on-paper)).

## Files

| File | What |
|---|---|
| [monsters.md](monsters.md) | 64 monsters, one for every square of the grid of Kin and Element (all built as data; a working picture of each lies in `godot/assets/monster/`, rendered from its test body, until its painted one replaces it), each with the prompt of its paper figure |
| [board.md](board.md) | the two layers of the board: the ground, and what stands on it; the Block with a look for each of the 8 Elements |
| [overworld.md](overworld.md) | what the small map of the overworld shows: four grounds, tree, bush, rock, sign, house and the tamer |

Screens and effects have no prompts.

## The Look

The style the user chose from generated examples (2026-12-05): **ink-wash creature portraits on aged paper,** one creature per picture.

- **Ink on paper:** warm rice paper, sumi ink lines and washes; accents in cinnabar, jade and ochre.
- **Genre:** xuanhuan first, with wuxia and xianxia; hard and epic, never cute.
- **Monsters:** beasts with horns, fangs, claws, aged bronze and gold, in strong saturated colours with bold outlines; glowing eyes and qi.
- **No team colours in a picture:** the game marks the side (blue `#335C8F`, amber `#B88020`) with a disc under the figure.
- **Ground or standing:** what lies on the board is painted flat and quiet; what stands is painted upright and gets a disc from the game, so no picture paints one ([board.md](board.md#two-layers)).

| Colour | Hex |
|---|---|
| Paper | `#EFE6D2` |
| Ink | `#1F1C19` |
| Cinnabar | `#B4352B` |
| Jade | `#33806B` |
| Ochre | `#8F6319` |

## The Paper Figure

A monster is a **paper figure:** one picture with two views side by side, seen from the front (left) and from behind (right). The game moves the one picture for every movement, mirrors it for the other directions and tips it over when the monster falls; the same figure shall serve the battle and the overworld ([godot/README.md](../../godot/README.md#look-ink-on-paper)).

- **Pick the picture** whose two views show the same monster in the same size, whose right view is truly seen from behind, and in which the two do not touch.
- **A flat paper ground** without shadow, mist or texture: it is cut away before the picture goes into the game as `godot/assets/monster/<species id>_paper.png`, two cells side by side. The pale paper edge around the figure is added while cutting, so no prompt asks for one.
- **A generator that takes a reference picture** keeps a monster the same over several runs: give it the picture chosen first and put “the same monster as in the reference image” in front of the prompt.
