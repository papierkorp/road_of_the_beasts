# T129 · Old Models of Replaced Monsters

**Decided:** the files of the nine replaced monsters are kept until the new models stand ([decisions.md](../../../decisions.md), Overworld).
**Waiting for:** the models of the seven new apes, the Emberscorpions and the Dustcentipedes (T128).
**Prerequisites:** none.
**Sources:** T128, [raw/README.md](../../../../raw/README.md).

The game no longer uses them. They lie in `godot/look/figures/monsters/` (with their `.import` files), the originals in `raw/models/`, the scripts in `raw/blender/`.

| Old monster | Replaced by | Files | Size |
|---|---|---|---|
| Thicketmammoth | Grovegibbon | model, textures, picture, original, script | 15.0 MB |
| Thunderram | Thunderape | the same | 13.3 MB |
| Rapidskimmer | Moongibbon | the same | 8.4 MB |
| Gloomstalker | Maskape | the same | 7.9 MB |
| Bronzeguard | Forgeape | the same | 3.2 MB |
| Embermoths | Emberscorpions | picture | 0.11 MB |
| Zephyrkite | Galegibbon | picture | 0.08 MB |
| Termitehost | Dustcentipedes | picture | 0.08 MB |
| Lavagolem | Cinderape | picture | 0.07 MB |

## To do

- Once a new model stands, delete the files of the monster it replaced, or give the old model to another species.
- Mind the scripts: `raw/README.md` names all five, and `gloomstalker.py` is described there as the pattern for other rigs.

**Done when:** no file of the nine lies in the project without a use.
