# T83 · The Board of Each Region

**Decided:** one Block look per board, following the region of the battle ([concept_art/board.md](../../../concept_art/board.md#the-looks)); the plain ground, the Current and the root knot of the meadow are in the game.
**Waiting for:** the regions of the overworld (T67, T73): until a battle is fought in a region, every board shows the meadow.
**Prerequisites:** T67.

## To confirm (chosen without the user)

- Which Block belongs to which region: meadow root knot, snow ice block, desert wind-worn rock, mountain rock; basalt, iron, obelisk and fused stone without a region.

## For the user to decide

- Whether the plain ground changes with the region too (snow, sand, rock), or one ground stays for every board.

## To do

- Once a battle knows its region: the board takes its look from the region instead of drawing an Element (`NxBattle.board_look`, `NxBoard2D.random_look`), the pictures named by region.

**Done when:** every region with battles has its Block (and, if decided, its ground) in the game, and the board takes its look from the region.
