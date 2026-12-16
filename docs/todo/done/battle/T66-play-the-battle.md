# T66 · Play the Battle

**Closed:** replaced by T70: the battle it waited to be played was taken out.
**Decided:** the battle of announce and push is the battle of the game; the old battle and the multiplayer battle are removed ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** the rules of [battle.md](../../../battle/battle.md) as the game plays them ([godot/README.md](../../../../godot/README.md)): setup, a battle drawn at random, a battle the AI plays alone, the overview. Checked by rule tests and screenshots. The user's first play: announced attacks hit, and it is the pushing that makes them hit; the cause of every damage is clear. Measured: [S047](../../../simulation_log.md), [S048](../../../simulation_log.md) (1 200 AI battles: announced attacks seldom hit; 2 to 8 % do not end), [S049](../../../simulation_log.md) (with the Tree of Life).
**Waiting for:** play by the user.
**Sources:** [battle.md](../../../battle/battle.md).

## For the user to decide

After playing:

- The step out of an announced attack: do announced attacks hit more often, and is it fair to slow monsters? Bristling without a brake: worth taking, or too much?
- Blocks that can be pushed: more to do, or too many collisions?
- The Thorn Hide that is moved and Sprites without a cap: is one against one easier, does 5 × 5 fill up? Should a Sprite turn into Harm Ground when it goes, as an upgrade?

- Three against one is short and one-sided: what makes a single wild monster stand (rank, HP)?
- The falling edge: are rounds 10, 15 and 20 right, and is it fair that a monster on the ring falls outright?
- The board of 5 × 5 for one against one, and which board two against two takes.
- The board: is it dangerous enough with three pairs of Blocks, three of Harm Ground and the pair of Wardens, or too full?
- The homes of the special things ([monsters.md §4](../../../battle/monsters.md#4-the-rule-of-the-branches)): do Kins and Elements feel different by them?
- Announced attacks with two steps of shape: do they hit more, and is a block of 3 × 3 too much on 5 × 5?
- The tree without HP: are announced attacks worth using now, does the battle turn too much around the trees, and do 2 / 3 / 4 / 5 damage and 3 rounds hold?
- The grid of Kin and Element: do the branches read well, and do monsters of one Kin or one Element still feel different? Nothing was measured since it was built.
- The numbers of the branches (Kin 11 nodes, Element 10, the monster 4, three upgrades per skill) and of talent (3 / 4 / 6 nodes, 0 / 1 / 2 rises).
- Which strong things move to a later tier, and what lifts the weak ones? S049 named Armoured, Tackle and Charge as strong and Tempo, the Bolt, Needle Rain and Brood as weak.
- Skills carried beside the own one (2 / 2 / 3 / 3): right, or more at Immortal?
- Do the numbers of damage hold (announced 4–8, at once 1–2)?
- The Current and the marker: keep, change or drop each.
- The switch “Steps cost AP”: is it used, and is it enough?

## To confirm (chosen without the user)

Every rule is a working value. Chosen while writing and building:

- **The marker lies on the square the monster stands on.** **The Sprite** has 2 HP and the aura Thorn Hide.
- **The tree** comes back on the free square nearest to its own; wild monsters have one too, with the stage of the monsters. Only the damage of an announced attack or a Bolt counts as a strike on it, not a collision during one; a Guard on it holds. The AI weighs a tree by what its fall would cost.
- **Which Kin and Element each of the eleven monsters has,** its aura, its own skill and its mastery (a skill, a passive or a change). A skill won as mastery brings no upgrades and takes a place among the carried skills.
- **The falling edge** as built: what stands on the ring falls whatever guards it, nothing on it is caught, a tree that fell with it stands again inside and its fall costs its side the damage of its stage.
- **Blocks:** an announced rush (Dive) stops before a Block and does not break it; the Bolt breaks none. Moved: by every push and pull of a skill in whose squares it lies, also around a landing or a return; not by a rush, not by the Nudge of the tamer; what lies under a broken Block shows again. On the board it jumps to its new square without a movement. The AI shoves one only with an enemy beside it.
- **What each Element lays on its board,** the least every board holds, and a home advantage of one square of Harm Ground and one Warden per point. Three rises of a wild monster go to skills first.
- **The Warden:** 4 HP, one pair, drawn by the seed of the board; the AI leaves it alone.
- **The Thorn Hide that is moved:** a Sprite called beside an enemy hurts it at once; a rush, a leap, a swap and a return of the own monster count as being moved; nothing limits how often an enemy is hurt in a turn. The AI was not changed.
- **The step out of an announced attack:** the mark of a Bolt does not count; a free step (Skitter, Slipstream, Long Stride) stays free. **Bristling** is the mastery of the Thornback, in place of Quake, which is gone.
- **A Sprite fades** after 3 rounds, the round of the call counted; Lasting Brood (2 more) took the place of Second Brood.
- **The cup** is the third upgrade of Wall and of Riptide; with the user in its mouth it is still a full cage.
- **Every skill of the Kins and Elements** and all their numbers.
- **The three upgrades of a skill are made by one rule** from its kind; terrain, swap, marker, Gather and Overdrive got effects of their own.
- **The ladders of the shapes:** Distance joins the Line at a line of 3; a line of 4 and a block of 3 × 3 ahead are new; Ghost Wind widens to a line of 3. Whirlpool and Dive keep their upgrades.
- **The 15 masteries** and the six new auras.
- **The three new kinds of skill** as built: Feint (turn), Snare (hold, enemies only; in place of Lash in the Flora branch), Vault (leap over).

## To do

- Agent, when the AI is next worked on: find out why the second side won more often at Qi Gathering 1 in [S052](../../../simulation_log.md) (115 against 85).
- Agent, after the user's play: bring the decisions into the rule files and the content.

**Done when:** the user has played the battle and decided the points above; the rule files, the content and the build follow.
