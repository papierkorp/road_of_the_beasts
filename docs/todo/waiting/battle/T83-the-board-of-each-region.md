# T83 · The Board of Each Region

**Decided:** one Block look per board, following the region of the battle ([concept_art/board.md](../../../concept_art/board.md#the-looks)); each region its own obstacle with its own form; the plain ground and the Current are in the game, the four Blocks are made (trunk, ice shards, cactus, stone lantern), the meadow's is shown.
**Waiting for:** the regions of the overworld (T67, T73): until a battle is fought in a region, every board shows the meadow.
**Prerequisites:** T67.

## To confirm (chosen without the user)

- Which regions there are (T84); snow and mountain were chosen by the agent, the user made their pictures.

## For the user to decide

- Whether the plain ground changes with the region too (snow, sand, rock), or one ground stays for every board.

## To do

- Once a battle knows its region: the board takes its look from the region instead of drawing an Element (`NxBattle.board_look`, `NxBoard2D.random_look`), the pictures named by region.

**Done when:** every region with battles has its Block (and, if decided, its ground) in the game, and the board takes its look from the region.
