# T71 · Code and Rule Files Agree

**Decided:** the battle and both progressions stay as they are; their rule files become the specification of the rebuild once code and files agree ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** a comparison of [battle.md](../../../battle/battle.md), [monsters.md](../../../battle/monsters.md) and [tamer.md](../../../battle/tamer.md) with `godot/battle/` and `godot/data/`: about 90 % agree; all tables and numbers of Kins, Elements, shapes, Statue paths, talent, pool and tamer stages agree.
**Prerequisites:** none.
**Sources:** `godot/battle/nx_battle.gd`, `nx_content.gd`, `nx_build.gd`, `godot/data/`.

## For the user to decide

Each point: the code does one thing, the rule file says another. Every recommendation is a draft.

1. **Extra turns (Overdrive, Last Call)** come at the end of the round; a Copy that announces in such a turn may act again first in the next round, so nobody answers its attack. Recommendation: no announcing in an extra turn, as for Again!
2. **Self kinds (Gather, Second Wind, Overdrive)** are not in the table of skill kinds; Second Wind fills Tempo again, against “Tempo spent does not come back”. Recommendation: a row “Self” in the table; Second Wind gives AP, not Tempo.
3. **An announced rush** stops at a Block instead of breaking it, against “an announced attack breaks every Block in its squares”. Recommendation: it breaks them, as every announced attack.
4. **A Current carries as a push of 1:** it moves the whole row ahead, and Heavy, Braced and the Plinth act on it. Recommendation: the rule file says so.
5. **Guard:** only its upgrade holds against a push; such a Copy then ends a row like a Statue. Recommendation: the rule file says so.
6. **Quick Hand** acts after the enemy's start of turn (its announced attack, Bolt and Current have acted), before its first action, and counts as a use. Recommendation: the rule file says so.
7. **Bond** is lost while the tamer has used nothing yet, and the falling edge sets it off. Recommendation: always one use more, only on a hit by an announced attack.
8. **A Nudge moves a Plinth Statue** in a row (with Quick Hand even the enemy's), against “a tamer skill does not move a Statue”. Recommendation: it never does.
9. **Bodyguard** fells a guarded Copy in place of a hit. Recommendation: allowed, the rule file says that Guard does not stop it.
10. **The upgrade rule:** seven skills break “stronger · wider · twist” (Rend, Spark, Ghostwind, Needles: two shape upgrades; Gather, Overdrive, Recall), and most skills reach only the second step of their family. Recommendation: the rule stays; the data of the rebuild follows it; “may climb to the last step” becomes “a shape upgrade is the next step”.
11. **The price of Statue nodes:** Unbroken Stone adds a hit for no rise; Quick Call and six own masteries cost 2 though they only bring Copies sooner. Recommendation: the rule file says “a node says its price” and lists none.

## To do

Text only, after the decisions above or without them:

- battle.md: 4 AP at first with a Tempo of 1 or 2 ([monsters.md §1](../../../battle/monsters.md#1-a-monster)); the falling edge fells a Statue too (§1, §2 say “nothing else”); a Statue is never moved except by its Plinth.
- monsters.md: 3 rises at the start and 12 from steps; the node counts of the branches counted one way; the extra Statue hit among the own masteries (§8).
- The rule page of the overview (`NxOverview.rules()`): a Block is terrain, not an occupant; the Statue can fall to the edge; the tie order inside a side. First Move: the text names the tie of both sides.
- Stale comments and dead code (`stepped`, the tamer `stage`, the shape `square`, the event `heal`) go with the rebuild (T72), not here.

**Done when:** every point is decided, the rule files say what the battle does, and the status of the rule files says they are the specification.
