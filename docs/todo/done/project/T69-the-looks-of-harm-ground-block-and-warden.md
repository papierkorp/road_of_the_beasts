# T69 · The Looks of Harm Ground, Block and Warden

**Closed:** dropped: Harm Ground and the Warden went with the old battle; the Block of Wind without a picture stands in T63.
**Decided:** the three rules have neutral names and a look for each of the 8 Elements; what a monster lays takes the look of its Element, what a board holds the look of the Element of the board ([decisions.md](../../../decisions.md), Battle; [battle.md §4](../../../battle/battle.md#4-the-board)).
**Built/Measured:** the prompts for all 24 looks ([concept_art/board.md](../../../concept_art/board.md#the-looks)); the names in the rules, the texts and the code; the battle remembers whose look a square takes and the board draws it. In the game: Harm Ground of every Element but Wind and Thunder, the Block of every Element but Wind, the Warden of every Element but Shadow and Thunder; a Warden is drawn in the look of the board, or in its own on the show board (`NxUnit.look`).
**Waiting for:** the user generates the 5 missing pictures and a stronger one for the ice (Harm Ground of Wind and Thunder; the Block of Wind; the Warden of Shadow and Thunder) and looks at a battle with the looks.

## To confirm (chosen without the user)

- The material of every look (table in [concept_art/board.md](../../../concept_art/board.md#the-looks)); Water, Wind and Thunder are the least sure.
- What a tamer lays takes the look of the board.
- Spring, Seal Ground and Current have one look for every Element.
- Every Block is a painted picture; the model of the rock is gone, the painted rock stands for Earth.
- The new ideas behind the prompts the user was not content with, guessed from the pictures: Harm Ground of Wind as wind sickles, of Thunder as ground lightning; the Block of Wind as a mushroom rock with ribbons; the Current as three chevrons; the Warden of Shadow as a bone cairn, of Thunder as a storm crystal.
- An Element without a picture is shown as Wood (Harm Ground, Warden) or Earth (Block).
- The names of skills and upgrades keep their material (Thornseed, Raise Rock, Twin Rocks, Sudden Thorns, Thorn Field), and so does the aura Thorn Hide.
- The damage of Harm Ground and of a Thorn Hide share one kind in the code (`&"thorns"`), as the passives against them do.
- The strength of the stains and the jade green of the one that heals (`STAIN_HARM`, `STAIN_HEAL` in `nx_board_2d.gd`).
- The second sign of the opponent's side: a rim of 14 points on its disc. Auras and announced attacks of the two sides still differ by colour and by how far in their frame lies.
- A board without an Element draws one look for the whole board, among the Elements that have a picture; not a look per square.

## To do

- Agent: put every new picture in (the paper of a Block and a Warden cut away, imported with mipmaps).

**Done when:** every look in the game has its picture, and the user has seen a battle with squares of two Elements on one board.
