# T80 · Cast and Charge Clips for Every Model

**Closed:** fulfilled: the user saw Cast and Charge in a battle and likes them; the styles stand as built.
**Decided:** a model moves by what a skill does, in three clips made in its file: `Attack` for a skill that deals damage (a strike, an announced attack when it acts); `Cast` for a skill without damage (Self, Terrain, Marker, Turn, Hold); `Charge`, a loop held from announcing an attack until it acts. Every model gets a `Cast` of its own, in the style of the table below ([decisions.md](../../../decisions.md), Way of Working).
**Built/Measured:** all 24 have `Cast` and `Charge` (`tools/blender/casts.py`); the board plays `attack` for a strike, a rush and an announced attack that acts, `charge` for announcing an attack, `cast` for every other skill; a charged body goes back to `Charge` after a hit, ends it when its attack acts, lapses or is broken off, and turns with a Turn skill. Each Cast looked at as pictures at rest, its height and Charge; the change of clips checked headless on the 24 and an auto battle run 40 s without errors; not played.
**Waiting for:** the user sees Cast and Charge in a battle.
**Replaces:** T77
**Prerequisites:** —
**Sources:** `nx_board_2d.gd` (`play`: every `use` plays `attack()`, every `announce` plays `cast()`); `nx_battle.gd` (the events of the Self skills)

## To confirm (chosen without the user)

- **`Charge` is the wind-up of the model's own `Attack`,** held, with a small tremble, so it shows how the monster will strike; no table of its own.
- **`Cast`:** 1 s, its pose reached near 35 % and held to about 60 %; played within 0.42 s, as an attack.
- **`Charge`:** a small tremble of the root, 4 a second; the wind-up taken at 25 % of the attack (other shares for emberfang, cragboar, kilnguard, driftwisp, windwraith, duskbat, mistray: `casts.WIND`). An attack that acts after a charge plays its clip from the start, blended in.
- Kilnguard brings its fists round to the front and then opens its arms (its arms point to the side at rest); driftwisp opens its arms to the side rather than straight up; several casts are small (emberfang, nightcoil, silkbrood, leechtide, mistray, ashbloom).
- **Which clip:** Rush, Leap over and Swap keep their walk or run; the Self skills that end the turn (Tempo full, two turns) play `Cast`, not `Charge`. A charged monster that is pushed or hit goes back to `Charge`; a Turn skill turns it; when its attack acts, it plays `Attack` from the wind-up.
- `cast()` in code stays for bodies without a model.

| Model | Cast style | Made in the file by |
| --- | --- | --- |
| emberfang (tiger) | Roar | head up, jaw open, forepaws planted |
| riverclaw (beast) | Rise and spread | rises on the hind legs, claws spread |
| mossback (bear) | Chest roar | rears a little, chest out, paws apart |
| cragboar (boar) | Paw the ground | one foreleg scrapes, head tosses up |
| thornback (tortoise) | Bristle | rises on its legs, head out and up |
| tidestele (stele turtle) | Hum | head lifts, the body rises and settles twice |
| magmascale (lizard) | Puff up | body raised on the legs, tail lifted, head up |
| reedtoad (toad) | Swell | body rises and swells, head tips back, no tongue |
| nightcoil (cobra) | Hood up | head rises high and sways |
| duskbat (bat) | Spread | wings open wide and hold |
| bloomwing (moth) | Bloom | wings spread, strike arms raised |
| emberspit (moth) | Flare | wings flare high, head back |
| raincrane (crane) | Display | neck up tall, wings half open |
| mistray (ray) | Ripple | wings ripple up and over |
| bladesoul (spirit) | Raise the blade | arm lifts overhead and holds |
| windwraith (spirit) | Open | arms open wide, rises |
| driftwisp (spirit) | Gather | palms to the chest, then open upward |
| kilnguard (golem) | Brace | fists meet at the chest, arms open |
| drownlily (flower) | Rise | arms rise, head back |
| ashbloom (bush) | Unfurl | vines rise and spread |
| gravecrawler (centipede) | Rear and sway | front segments lift and sway, riders raise arms |
| silkbrood (spider) | Wave | front legs rise and wave |
| leechtide (neck swarm) | Fan up | necks rise together and fan out |
| abysskraken (kraken) | Curl | tentacles rise together and curl |

**Done when:** the user has seen Cast and Charge of the 24 in the game and the styles stand.
