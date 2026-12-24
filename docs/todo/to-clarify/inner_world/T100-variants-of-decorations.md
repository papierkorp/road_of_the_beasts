# T100 · Variants of decorations

**Decided:** a decoration offers several pictures, not one; the unused results of each generation are the first variants.
**Prerequisites:** the pictures of T98 (new view standard), so that variants are made once.
**Sources:** user feedback: one picture per decoration makes little sense.

## For the user to decide

1. **How a variant is chosen:** a key in the build mode steps through the variants of the decoration under the cursor and the choice is saved per placed thing; or the game picks one at random when it is placed. Recommendation (draft): the key, as an action in the Input Map, because the player sets the order.
2. **How many:** two or three per decoration (draft), more for plants.

## To confirm (chosen without the user)

- **The data:** an entry of `DECO` holds a list of pictures (`deco_lantern`, `deco_lantern_2`, …); a variant stays a picture of its own under the same rules (`PictureRules`).

## To do

1. After the decision: the list in `DECO`, the key, the saving of the choice, the shadow and the line per variant.
2. Name and keep the usable extra results of the pictures made again.

**Done when:** every decoration has at least two variants that pass the picture test and the choice is saved.
