# T63 · The Look: Ink on Paper

**Decided:** the style: ink on paper ([decisions.md](../../../decisions.md), Overworld).
**Built/Measured:** the theme of every control, two fonts, the paper ground, the painted board of the battle with its terrain, auras and announced attacks, and the bodies of the monsters from code with their movements ([godot/README.md](../../../../godot/README.md#look-ink-on-paper)). Seen as screenshots at 1920×1080 only.
**Waiting for:** the user looks through the screens on a PC and on the phone, and at the battle on the 2D board and on the 3D board (switch “2D board”), to say which of the two the battle takes, and at the Emberfang as a painted figure and as a model (switch “Painted figures (2D)”).
**Sources:** [vision.md](../../../vision.md) (phone in landscape and PC); [concept_art/](../../../concept_art/README.md).

## To confirm (chosen without the user)

- Titles use a serif (Shippori Mincho); a brush hand was tried and dropped because its capitals were hard to read.
- The bodies of the monsters and their movements: the shapes, which body each species has, the pale flash of a hit, the speed of the movements; whether a body still reads at board size and whether the many small parts cost too much on a phone.
- The Tree of Life is drawn with a body of the Flora Kin and the Sprite with a small wisp, both in the colour of their side.
- The colours of terrain, auras and announced attacks on the board.
- The grounds from pictures: how dark they are laid (a grey tint so the paper does not burn out), Plain over 3 squares and Thorns over 2, no glow on Thorns any more, the arrow kept over the picture of a Current.
- The models of the Rock and the plate: both laid darker than their texture so they stand out from the paper, the Rock narrower than its square and turned by quarter turns, the plate stretched flat to the size of the board.
- The Thornbush as a flat picture that always faces the viewer instead of a model, without a shadow; seen from above it shows its side.
- The 2D board: it is on at the start; the name at the top of the square and the HP as a bar at its foot; own figures seen from behind, the others from the front; the figures are the 3D bodies rendered into pictures; no zoom or shift of the board; the switch took the place of “Flat board, seen from above”.
- Painted figures from a sheet of nine poses (the Emberfang is the first): its size on a square (1.05 squares a cell), which pose stands for which movement, the red tint of a hit, mirrored poses for the other directions; on at the start.
- Models of monsters (the Emberfang is the first): without bones, so the legs do not move and the body moves as a whole; its size (1.15 squares long); the ink line around it.

## Open

- The board that is not taken is deleted once the user has chosen; a 2D battle needs painted figures.
- Not drawn: a picture per species (prompts: [concept_art/](../../../concept_art/README.md)), transitions between screens, sounds.
- Not seen on a phone since the battle was rebuilt; the installed build is older.

**Done when:** the user has seen the screens and decided the points above.
