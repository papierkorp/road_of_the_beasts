# T104 · Every picture in the pixel look

**Decided:** every picture of the world is brought into the look of [pixel_style.md](../../../concept_art/pixel_style.md) once, piece by piece with new prompts and pictures; from then on only pictures that fit in style and view come in ([decisions.md](../../../decisions.md), Overworld).
**Built/Measured:** the prompts of the overworld (every region, buildings, rooms) and the inner world are complete, in this look at 60°, and checked by a test; the first group, the map, is made and in the game. The pictures of the earlier look are deleted; the rooms (except the first pictures of the smithy) and the inner world show placeholders (`Placeholder`), and a picture put into its folder takes the place of its placeholder. `picture_intake.gd` cuts a picture out and holds it to `PictureRules`, whose ranges are set round the pictures of the map; of the 61 deleted pictures it would have turned away most, all pictures of the map pass. Filters on the earlier pictures changed little, so they have to be made again.
**Prerequisites:** none; the look is a working value (T101), so the first group is small and looked at in the game before the next.
**Sources:** the user: most things in the inner world still look sharp; a plan is needed so that pictures fit in the future.

## To confirm (chosen without the user)

- **The way of a picture into the game** in five steps ([pixel_style.md](../../../concept_art/pixel_style.md#the-way-of-a-picture-into-the-game)), and the order of the groups below.
- The ranges of brightness, colour, calm and seam (`picture_rules.gd`); they are widened if a picture the user likes falls outside.
- The size, height and colour of each placeholder.
- The things and colours in the new prompts: those of the earlier pictures with muted colours; the background light magenta, cyan or orange, whichever is not in the thing; one ground picture over 5 × 5 squares also in the inner world.
- A picture that is only too dark is lifted by the intake (`lift`) instead of made again; so far the dragon furnace and the Den under Roots.
- The prompts not yet made are set to the rules: dark wood and black iron become warm brown or mid-grey; the top of a thing is its lightest part, lit from above, its foot darker; red things on cyan unless they also hold green or teal; a glow stays inside the thing with a hard edge and no halo; slender things are broadened to fill their squares (pagoda, Starfall and pill furnaces, mountain pine 2, snow fir 1). The furniture of the reception hall, chosen dark from a preview, and the dark lacquer of the trade and training rooms are lightened too.
- The Cliff Aerie keeps 27 pixels of background in its nest.
- The paving of the inner world is mended after the intake: its last row shifted by half a slab, the picture rolled by 32 px, so the rows alternate over the seam; the original lies in `raw/pictures/`.

## To do

1. **The groups,** each: pictures by the user from the complete prompts, intake, a look in the game; in the order of [pixel_style.md](../../../concept_art/pixel_style.md#the-prompts-in-the-order-to-make-them): grounds, landmarks and array anchor, buildings, decorations; the house after T105.
2. **Sizes for the things without a place:** the things of mountain, desert and snow, of the alchemy, reception, trade and training rooms, `fire_*`, `smithy_anvil_side` and the elemental anchors have no entry in `WorldThing.WIDE`, `RoomThing.SIZE` or the lists of the inner world, so the intake turns them away; they get one before their pictures are made.

**Done when:** every picture of the map, the house and the inner world passes the rules without an exception, and the user has seen each group in the game.
