# T101 · The style of the world next to the monsters

**Decided:** a test without a rebuild: three pictures in a darker style, set beside the monsters. The world feels too cute for the dark monsters and a brutal wuxia world; the style Bright is open again for this reason.
**Built/Measured:** the dark stele, lantern and jar and a dark ground (`ground_grass_dark.png`, garden grass of the inner world only) are in the game, as a test; the light pictures are backed up outside the project (`pictures_light_before_dark`, the old stele, lantern and jar) and the light ground is still `ground_grass.png` of the meadow. The dark ground shows large blotches that repeat every two squares in the build view (the softer mip level makes them).
**Waiting for:** the user looks at the build view (Overworld → map, key I) beside a monster and says which look fits, the dark or the bright.
**Prerequisites:** none.
**Sources:** user feedback: almost everything is still a little too cute. The prompts for the test lie in the chat of the session; the whole of each is the current prompt of the stele, the lantern or the jar with the changes below.

## For the user to decide

1. **After the test:** the world turns darker (prompts of all things, the ground, the colours), stays Bright, or a mix (dark things on a calmer ground).

## To confirm (chosen without the user)

- **The changed sentences:** the Style sentence reads “stylized hand-painted dark fantasy as in a gritty wuxia game: heavy, weathered and worn forms, angular and sharp shapes instead of round soft ones, muted earthy colours with little saturation, deep shadows and strong contrast, chipped edges, cracks, scratches and old stains, an ancient and serious mood; fine dark outlines round the thing and its main parts; not cute, not chibi, not photographic”; the light reads “hard daylight from the upper left with deep shadows”; each subject gets a worn detail (a cracked stele weathered by many centuries, a lantern with a chipped cap and a weak flame, a cracked jar with a half-withered lotus). The view and the other sentences stay.

## To do

1. Judge the dark world beside a monster; if it stays, tune the ground (the values `calm` and `colour_kept`, the blotches) and make path and water in the same style, then the prompts of all things.
2. If the bright look stays: take the dark pictures out again (the backups) and `GROUND_PICTURES` back to `ground_grass.png`.

**Done when:** the user has decided the direction; the decision stands in the style rows of `docs/decisions.md`.
