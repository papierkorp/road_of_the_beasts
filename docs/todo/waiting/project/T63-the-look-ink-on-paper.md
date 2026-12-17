# T63 · The Look: Ink on Paper

**Decided:** the style: ink on paper; the board of the battle is 2D; a monster is a paper figure of two views ([decisions.md](../../../decisions.md), Overworld and Battle).
**Built/Measured:** the theme of every control, two fonts, the paper ground, the painted board of the battle with its terrain and announced attacks, and the bodies of the monsters from code with their movements ([godot/README.md](../../../../godot/README.md#look-ink-on-paper)). Seen as screenshots at 1920×1080 only.
**Waiting for:** the user looks through the screens on a PC and on the phone; the paper figures of the monsters, which the user generates from the prompts.
**Sources:** [vision.md](../../../vision.md) (phone in landscape and PC); [concept_art/](../../../concept_art/README.md).

## To confirm (chosen without the user)

- Titles use a serif (Shippori Mincho); a brush hand was tried and dropped because its capitals were hard to read.
- The bodies of the monsters and their movements: the shapes, which body each species has, the pale flash of a hit, the speed of the movements; whether a body still reads at board size and whether the many small parts cost too much on a phone.
- A Statue on a square plinth with a slab in the colour of its side, its name in capitals and a diamond per hit; a Copy on the round disc with a number after its name.
- The colours of terrain and announced attacks on the board.
- Plain from a picture: how dark it is laid (a grey tint so the paper does not burn out), one picture over 3 squares.
- The Block as a painted picture with a look per Element, on stone grey; the material of every look ([concept_art/board.md](../../../concept_art/board.md#the-looks)); what a tamer lays takes the look of the board. The Block of Wind has no picture yet and is shown as that of Earth.
- The Current: three strokes and a head in one blue for every board; it does not move.
- Overworld: what each region prompt holds, names `<region>_<thing>.png`, ice in the snow; the path edge, bank, foam, drift of the water; two clumps of tall grass a square; regions fray over 3 squares; pines 1.35 squares wide; a cliff as a row of pieces; the tamer about 1.4 squares high, its walk made to stay on the spot.
- The 2D board: the name at the top of the square and the HP as a bar at its foot; own figures seen from behind, the others from the front; no zoom or shift of the board; the plate under the board went with the 3D board.
- A trial beside the paper figure: a monster as a rigged 3D model in a dark, realistic style ([concept_art/model_3d.md](../../../concept_art/model_3d.md)); the Reedtoad, the Driftwisp, the Riverclaw, the Mossback, the Ashbloom, the Emberfang and the Abysskraken are built. Chosen with the switches for painted figures gone: on the board a model goes before a paper figure, and a paper figure before a sheet of nine poses. Chosen for the Driftwisp: its four clips cut out of the one clip the generator made (no clip for walking), its hands removed from the sleeves, the arms of its standing clip raised most of the way to the spread pose, that clip closed to a loop and slowed, and that only a dark texture is shown brighter. Chosen on the board: no name at a figure, the number of a Copy and the mark of an announcement in a tag at its HP. Chosen: which clip serves which movement and how long each plays, the ink line and the light of the bodies on the model, its texture limited to 1024 px, that the overworld shows models before paper figures, how much smaller a broad model is made, and that every body that looks left is turned to show its front like one that looks right; how a clip `Walk` is played (half a round of the legs per step, at most 2.5 times as fast as made, flowing from step to step, the trunk moved along in code), how fast a body turns and that it steps through a turn on the spot before a skill, which makes such a skill up to half a second longer; how much faster a body runs a square of a skill that carries it than it walks a step; how much brighter a model is shown, the tone of the dark ground with its pale lines and paler Currents until its painted picture is there ([concept_art/board.md](../../../concept_art/board.md#plain)), and how a wild model roams the overworld: freely, off the squares, in strides of a good half square with rests between.
- The paper figure (`<species id>_paper.png`; the Cragboar is the first): its size on a square, how it moves for a step, an attack and a hit, that it tips over when it falls, mirrored for the other directions; the pale paper edge cut into the picture.

## Open

- To delete, now that the paper figure is chosen: the sheets of nine poses with their code (Emberfang, Cragboar; neither is shown); the models stay while the trial of the 3D model runs. The bodies from code stay as working figures until a monster has its paper figure.
- The same figure shall serve the overworld and the battle; the overworld is not built.
- Not drawn: 63 monsters. Their prompts ask for the reference picture of a 3D model, written after that of the Reedtoad and untried; a swarm as a model is not tried ([concept_art/monsters.md](../../../concept_art/monsters.md)). Not drawn in the new look either: the board (ground, Current, 8 Blocks); its prompts are untried, and the game loads no model of a Block or an overworld thing. Transitions between screens, sounds.
- The overworld in its bright look ([concept_art/overworld.md](../../../concept_art/overworld.md)): every ground and thing is in the game, for the user to judge. The tamer is a model (`tamer.glb`); it has no `Idle` of its own yet: a pose of its walk is held.
- Regions: the mountains are in the demo map, east of the meadow; desert and snow prompts untried ([concept_art/overworld.md](../../../concept_art/overworld.md#regions)); not built: still ice, how a height shows. Which regions: T67.
- Not seen on a phone since the battle was rebuilt; the installed build is older.

**Done when:** the user has seen the screens and decided the points above.
