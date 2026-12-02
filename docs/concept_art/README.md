# Concept Art and Asset Prompts

Prompts for an image and 3D generator, one copy-ready code block per asset. Every block is complete: it carries the shared style, so nothing has to be pasted together.

**Status: draft.** The prompts are proposals; nothing here is a rule, and no generated asset is in the game yet. What the game shows today is built in code ([godot/README.md](../../godot/README.md), “Look: ink on paper”): monster bodies in `godot/shared/monster_body.gd`, props in `godot/battle/view/prop_body.gd`, squares by `godot/assets/shaders/tile.gdshader`.

## Files

| File | What | Kind |
|---|---|---|
| [monsters.md](monsters.md) | the 16 monsters: a 3D model and a card portrait each | 3D + 2D |
| [props.md](props.md) | the props on the board | 3D |
| [board.md](board.md) | the board plate, the textures of the grounds and zones | 3D + 2D |
| [hub.md](hub.md) | the hub screen, its buildings, the nest and eggs, the Ways, pills, the gates | 2D |
| [screens.md](screens.md) | title, new game, game over, the Sovereign beast, the app icon | 2D |
| [vfx.md](vfx.md) | effects in the battle as flipbook sheets | 2D |

## The Look in Short

- **Ink on paper:** warm rice paper, sumi ink lines and washes; accents in cinnabar, jade and ochre.
- **Genre:** xuanhuan first, with wuxia and xianxia; hard and epic, never cute.
- **Monsters:** dark-toned beasts with horns, fangs, claws, aged bronze and gold, glowing eyes and qi flames.
- **Props:** weathered and hard but quieter than the monsters; glow only where a prop acts by itself; no qi fire, no horns.
- **No team colours on a model:** the game marks the side (blue `#335C8F`, cinnabar `#B4352B`) with a ring under the figure.

| Colour | Hex |
|---|---|
| Paper | `#EFE6D2` |
| Ink | `#1F1C19` |
| Cinnabar | `#B4352B` |
| Jade | `#33806B` |
| Ochre | `#8F6319` |

## 2D or 3D

The battle is a 3D board seen by an orthographic camera that the player turns all the way round and tilts between 15° and 88°. **Everything that stands on the board must be a 3D model;** everything off the board (hub, screens, cards, effects) is a 2D image.

## Triangle Budgets (phone first)

A battle shows up to about 8 monsters and 20 props at once on a phone. One board square is 1 × 1 unit.

| Asset | Triangles | Texture |
|---|---|---|
| Monster, normal size | 4 000 – 6 000 (max 8 000) | 1024², albedo + normal + emissive |
| Monster, large (Colossus, Treant, Maw) | 6 000 – 10 000 | 1024² |
| Swarm (mites, wasps): the whole group | 4 000 – 6 000 together | 1024² |
| Prop, small or flat (traps, runes, urns) | 200 – 800 | 512² |
| Prop, normal | 800 – 1 500 | 512² |
| Prop, tall or detailed (Pagoda Column, Peach Tree) | 1 500 – 2 500 | 512² or 1024² |
| Board plate | 2 000 – 4 000 | 1024² |

## Delivery

- **3D:** glTF binary (`.glb`), metres, 1 unit = 1 square, origin at the bottom centre, facing +Z, no ground plane, no baked light. Monsters in a neutral pose so they can be rigged later.
- **2D:** PNG; sizes are given in each prompt. Transparent background where the prompt asks for it.
- **Icons stay SVG:** the signs in `godot/assets/icons` are white vector shapes tinted by the game; a raster image does not replace them.
