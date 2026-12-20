# T80 · Cast and Charge Clips for Every Model

**Decided:** a model moves by what a skill does, in three clips made in its file: `Attack` for a skill that deals damage (a strike, an announced attack when it acts); `Cast` for a skill without damage (Self, Terrain, Marker, Turn, Hold); `Charge`, a loop held from announcing an attack until it acts. Every model gets a `Cast` of its own ([decisions.md](../../../decisions.md), Way of Working).
**Replaces:** T77
**Prerequisites:** —
**Sources:** `nx_board_2d.gd` (`play`: every `use` plays `attack()`, every `announce` plays `cast()`); `nx_battle.gd` (the events of the Self skills)

## For the user to decide

- The styles of `Cast` in the table below (draft).

## To confirm (chosen without the user)

- **`Charge` is the wind-up of the model's own `Attack`,** held, with a small tremble, so it shows how the monster will strike; no table of its own.
- **`Cast`:** 1 s, from rest to its pose near 40 % and back; played as quickly as `cast()` takes now (about 0.35 s).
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

## To do

- Build `Cast` and `Charge` in the scripts of `tools/blender/` (as `attacks.py`).
- The board chooses the clip by the kind of the skill (the event has to carry it); `MonsterBody` gets `charge()` and keeps a charged body in its loop until its attack acts.

**Done when:** the user has seen Cast and Charge of the 24 in the game and the styles stand.
