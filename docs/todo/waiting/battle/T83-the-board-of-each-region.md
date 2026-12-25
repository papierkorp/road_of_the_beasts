# T83 · The Board of Each Region

**Decided:** one ground and one Block look per board, the frame lacquer and bronze everywhere, following the region of the battle ([concept_art/board.md](../../../concept_art/board.md#the-looks)); each region its own obstacle with its own form; the grounds in the muted pixel look, their prompts written, a ground is loaded by its region as soon as its picture lies in the folder; the Flow is in the game, the four Blocks are made (trunk, ice shards, cactus, stone lantern), the meadow's is shown.
**Waiting for:** the pictures of the four grounds (user); the regions of the overworld (T67, T73): until a battle is fought in a region, every board shows the meadow.
**Prerequisites:** T67.

## To confirm (chosen without the user)

- Which regions there are (T84); snow and mountain were chosen by the agent, the user made their pictures.
- What each ground shows (short grass, trodden snow, packed sand, bedrock) and that snow stays without blue and sand without gold, so Flow and the two sides stand out.

## To do

- When a ground is sent: install it, look at it with all monsters and marks on it, drop the tint of the old ground for it; delete `plain.png` when all four are in.
- With the first new ground: judge whether the painted Flow and Blocks still fit on it or are made anew.
- Once a battle knows its region: the board takes its look from the region (`NxBattle.board_look`, `NxBoard2D.LOOKS`) instead of `LOOK_DEFAULT`.

**Done when:** every region with battles has its Block and its ground in the game, and the board takes its look from the region.
