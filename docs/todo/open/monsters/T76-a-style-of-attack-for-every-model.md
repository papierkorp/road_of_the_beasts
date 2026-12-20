# T76 · A Style of Attack for Every Model

**Decided:** every monster gets an attack of its own, made in its model file ([T79](T79-motion-baked-into-the-models.md)), in the style of the table below; the lunge forward and back goes into each clip, and the code lunge of `attack()` is taken out once all 24 have their style ([decisions.md](../../../decisions.md), Way of Working).
**Built/Measured:** nothing yet; every model gets the same code lunge in `MonsterBody.attack()` (back 0.1, forward 0.3, tip) on top of its one clip, the same for every skill.
**Prerequisites:** T79 (the way the motion is made)
**Sources:** audit of the 24 models; the column “Now” is the biggest turn of a bone in the present clip

## To do

Build the styles group by group in Blender, each looked at as a picture before it goes in; then take the code lunge out of `MonsterBody.attack()`.

| #  |                 Model                 |         Now (clip)        |             Style             |                     Made in the file by                      |
|----|---------------------------------------|---------------------------|-------------------------------|--------------------------------------------------------------|
|  1 | emberfang (tiger)                     | jaw 26°, forelegs         | Pounce and bite               | crouch, root forward, jaw snaps, forelegs reach              |
|  2 | riverclaw (beast)                     | legs 29°                  | Claw swipe                    | rears, one forepaw after the other sweeps                    |
|  3 | mossback (bear)                       | neck 16°                  | Rear up and slam              | spine rises, both forepaws come down                         |
|  4 | cragboar (boar)                       | head 23°                  | Ram                           | head down, short charge, forelegs dig                        |
|  5 | thornback (tortoise)                  | neck 23°                  | Shell bash                    | head draws in, shell tips forward and bumps                  |
|  6 | tidestele (stele turtle)              | neck 22°                  | Stomp                         | forelegs rise, stamp together, the stele shakes              |
|  7 | magmascale (lizard)                   | tail 35°                  | Tail whip                     | body half turn, tail lashes across                           |
|  8 | reedtoad (toad)                       | head 21° + tongue in code | Tongue lash                   | crouch, jaw opens, tongue out (see To confirm)               |
|  9 | nightcoil (cobra)                     | head 17°                  | Strike from the coil          | coil draws back into an S, head snaps forward, recoils       |
| 10 | duskbat (bat)                         | thighs 57°                | Dive                          | rises, folds, drops forward with the claws first             |
| 11 | bloomwing (moth)                      | strike arms 56°, head 53° | Scythe                        | both strike arms cross in front of the body                  |
| 12 | emberspit (moth)                      | wings 41°                 | Spit fire                     | rears back, wings flare, head thrusts forward                |
| 13 | raincrane (crane)                     | neck 46°                  | Beak stab                     | neck coils into an S, spears forward                         |
| 14 | mistray (ray)                         | wings 23°                 | Tail sting                    | wings fold, the tail arcs over the body and stings           |
| 15 | bladesoul (spirit)                    | both arms 59°             | Cross slash                   | one arm slashes diagonally, then the other                   |
| 16 | windwraith (spirit)                   | right arm 62°             | Whirl                         | spins on its axis, arm and tail sweep round                  |
| 17 | driftwisp (spirit)                    | arms 157°                 | Soul push                     | leans back, both palms thrust forward                        |
| 18 | kilnguard (golem)                     | both arms 140°            | Double hammer (the reference) | slower wind-up, arms overhead, slam, body leans in           |
| 19 | drownlily (flower, same preset as 18) | both arms 150°            | Water lash                    | torso twists, arms whip sideways one after the other         |
| 20 | ashbloom (bush)                       | vines 40°                 | Vine lash                     | the vines lash forward, one after another                    |
| 21 | gravecrawler (centipede)              | body 19°                  | Rear and crash                | front of the body rises, crashes down, riders lash           |
| 22 | silkbrood (spider)                    | head 25°, legs            | Venom bite                    | rears on the hind legs, front legs spread, head strikes down |
| 23 | leechtide (neck swarm)                | necks 13°                 | Fan of bites                  | eight necks strike forward, one after another                |
| 24 | abysskraken (kraken)                  | arms 37°                  | Tentacle slam                 | tentacles rear up and slam down in turn                      |

## To confirm (chosen without the user)

- **What a clip of attack is:** about 1 s long, starts and ends at the rest pose, wind-up in the first third, the blow at 36 % of its length (the game plays it within 0.42 s and shows the effect 0.15 s in: `CLIP_TIME`, `strike_time`).
- **Reedtoad's tongue** is built in code now (`look_strike`). In the file it needs a tongue mesh with bones; until then it stays an exception.
- One style for all skills of a monster; announcing is T77.
- Order of work: fliers and spirits (already hanging), then beasts, then the rest.

**Done when:** all 24 strike in their style from their file, the code lunge is gone, and the user has seen them in the game.
