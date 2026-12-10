# T63 · The Look: Ink on Paper

**Decided:** the style: ink on paper; the board of the battle is 2D ([decisions.md](../../../decisions.md), Overworld and Battle).
**Built/Measured:** the theme of every control, two fonts, the paper ground, the painted board of the battle with its terrain and announced attacks, and the bodies of the monsters from code with their movements ([godot/README.md](../../../../godot/README.md#look-ink-on-paper)). Seen as screenshots at 1920×1080 only.
**Waiting for:** the user looks through the screens on a PC and on the phone, and at the Emberfang as a painted figure and as a model (switch “Painted figures”), to say which of the two the monsters take.
**Sources:** [vision.md](../../../vision.md) (phone in landscape and PC); [concept_art/](../../../concept_art/README.md).

## To confirm (chosen without the user)

- Titles use a serif (Shippori Mincho); a brush hand was tried and dropped because its capitals were hard to read.
- The bodies of the monsters and their movements: the shapes, which body each species has, the pale flash of a hit, the speed of the movements; whether a body still reads at board size and whether the many small parts cost too much on a phone.
- A Statue on a square plinth with a slab in the colour of its side, its name in capitals and a diamond per hit; a Copy on the round disc with a number after its name.
- The colours of terrain and announced attacks on the board.
- Plain from a picture: how dark it is laid (a grey tint so the paper does not burn out), one picture over 3 squares.
- The Block as a painted picture with a look per Element, on stone grey; the material of every look ([concept_art/board.md](../../../concept_art/board.md#the-looks)); what a tamer lays takes the look of the board. The Block of Wind has no picture yet and is shown as that of Earth.
- The Current: three strokes and a head in one blue for every board; it does not move.
- The 2D board: the name at the top of the square and the HP as a bar at its foot; own figures seen from behind, the others from the front; no zoom or shift of the board; the plate under the board went with the 3D board.
- Painted figures from a sheet of nine poses (the Emberfang is the first): its size on a square (1.05 squares a cell), which pose stands for which movement, the red tint of a hit, mirrored poses for the other directions; on at the start.
- Paper figures from two views, front and back, in one picture (`<species id>_paper.png`; the Cragboar is the first, and it has a sheet of nine poses too; the switch “Pose sheets” in the battle chooses between the two): every movement is made with the one picture, it tips over when it falls; the pale paper edge is cut into the picture.
- Models of monsters (the Emberfang is the first): without bones, so the legs do not move and the body moves as a whole; its size (1.15 squares long); the ink line around it.

## Open

- Painted figures (a sheet of nine poses, or a paper figure of two views) or 3D bodies rendered into pictures: what is not taken is deleted once the user has chosen. The same figure shall serve the overworld and the battle.
- Not drawn: a picture per species (prompts: [concept_art/](../../../concept_art/README.md)), transitions between screens, sounds.
- Not seen on a phone since the battle was rebuilt; the installed build is older.

**Done when:** the user has seen the screens and decided the points above.
