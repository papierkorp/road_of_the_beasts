# T77 · A Movement for Announcing a Skill

**Closed:** replaced by T80 (a `Charge` loop from announcing until the attack acts, and a `Cast` for skills without damage).
**Decided:** —
**Prerequisites:** — (every model has an `Attack` of its own, T76)
**Sources:** audit of the 22 models; `nx_board_2d.gd` (`announce` calls `cast()`)

`MonsterBody.cast()` never plays a clip: every announcement of every monster is the same squash and hop. Only the event `announce` uses it.

## To confirm (chosen without the user)

- Draft: play the clip `Attack` slowly and only to its wind-up, then hold; or one gathering movement per Kin.

## To do

- Decide between a held wind-up of the attack clip and a gathering movement per Kin; build it.
- The wind-up must not lengthen the battle (`strike_time`, 0.25 s after a cast).

**Done when:** an announcement shows which monster announces and how it will strike, judged by the user.
