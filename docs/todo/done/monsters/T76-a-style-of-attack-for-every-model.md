# T76 · A Style of Attack for Every Model

**Closed:** fulfilled: the user accepted the motions as built; what strikes later gets a new task.
**Decided:** every monster gets an attack of its own, made in its model file ([T79](../../open/monsters/T79-motion-baked-into-the-models.md)), in the style of the table below; the lunge forward and back goes into each clip, the code lunge of `attack()` is taken out ([decisions.md](../../../decisions.md), Way of Working).
**Built/Measured:** all 24 strike in their style from their file (the scripts of the fliers and spirits, `attacks.py` for the rest; [tools/README.md](../../../../godot/tools/README.md#models-in-blender)); `MonsterBody.attack()` plays the clip alone, the code lunge is left only for bodies without a model and the tongue of the reedtoad. Each looked at as pictures from the front and the side at wind-up, blow and after; not played.
**Prerequisites:** —
**Sources:** audit of the 24 models

## To confirm (chosen without the user)

- **What a clip of attack is:** 1 s long, starts and ends at the rest pose, wind-up ending near 25 %, the blow at 36 % (the game plays it within 0.42 s and shows the effect 0.15 s in: `CLIP_TIME`, `strike_time`).
- The sizes of every movement are guesses by eye; bladesoul's second slash comes more from the side than from above; thornback draws its head in only a little; drownlily's and reedtoad's attacks are small.
- **Reedtoad's tongue** stays in code (`look_strike`), with its code lunge; its clip `Attack` is not played. In the file it would need a tongue mesh with bones.
- One style for all skills of a monster; announcing is T77.

| Model | Style | Made in the file by |
| --- | --- | --- |
| emberfang (tiger) | Pounce and bite | crouch, root forward, jaw snaps, forelegs reach |
| riverclaw (beast) | Claw swipe | rears, one forepaw after the other sweeps |
| mossback (bear) | Rear up and slam | spine rises, both forepaws come down |
| cragboar (boar) | Ram | head down, short charge, forelegs dig |
| thornback (tortoise) | Shell bash | head draws in, shell tips forward and bumps |
| tidestele (stele turtle) | Stomp | forelegs rise, stamp together, the stele shakes |
| magmascale (lizard) | Tail whip | body half turn, tail lashes across |
| reedtoad (toad) | Tongue lash | crouch, jaw opens, tongue out (see To confirm) |
| nightcoil (cobra) | Strike from the coil | coil draws back into an S, head snaps forward, recoils |
| duskbat (bat) | Dive | rises, folds, drops forward with the claws first |
| bloomwing (moth) | Scythe | both strike arms cross in front of the body |
| emberspit (moth) | Spit fire | rears back, wings flare, head thrusts forward |
| raincrane (crane) | Beak stab | neck coils into an S, spears forward |
| mistray (ray) | Tail sting | wings fold, the tail arcs over the body and stings |
| bladesoul (spirit) | Cross slash | one arm slashes diagonally, then the other |
| windwraith (spirit) | Whirl | spins on its axis, arm and tail sweep round |
| driftwisp (spirit) | Soul push | leans back, both palms thrust forward |
| kilnguard (golem) | Double hammer (the reference) | slower wind-up, arms overhead, slam, body leans in |
| drownlily (flower, same preset as 18) | Water lash | torso twists, arms whip sideways one after the other |
| ashbloom (bush) | Vine lash | the vines lash forward, one after another |
| gravecrawler (centipede) | Rear and crash | front of the body rises, crashes down, riders lash |
| silkbrood (spider) | Venom bite | rears on the hind legs, front legs spread, head strikes down |
| leechtide (neck swarm) | Fan of bites | eight necks strike forward, one after another |
| abysskraken (kraken) | Tentacle slam | tentacles rear up and slam down in turn |

**Done when:** the user has seen the attacks of the 24 in the game and the styles stand.
