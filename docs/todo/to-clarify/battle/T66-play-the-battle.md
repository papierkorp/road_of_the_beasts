# T66 · Play the Battle

**Decided:** the battle of announce and push is the battle of the game; the old battle and the multiplayer battle are removed ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** the rules of [battle.md](../../../battle.md) as the game plays them ([godot/README.md](../../../../godot/README.md)): setup, a battle drawn at random, a battle the AI plays alone, the overview. Checked by rule tests and screenshots. The user's first play: announced attacks hit, and it is the pushing that makes them hit; the cause of every damage is clear. Measured: [S047](../../../simulation_log.md), [S048](../../../simulation_log.md) (1 200 AI battles: announced attacks seldom hit; 2 to 8 % do not end), [S049](../../../simulation_log.md) (with the Tree of Life).
**Waiting for:** play by the user, for all but the two points of today.
**Sources:** [battle.md](../../../battle.md).

## For the user to decide

Today:

- **A step out of an announced attack** (idea of the user): a step that starts in a marked square and is paid with AP takes all the AP left; paid with Tempo it costs as always. Draft: build it to be tried, for every marked square, for steps only.
- **Damage by the own step of a Thorn Hide:** a node of the Wood branch, a mastery, or the pool? Draft: a mastery, the same enemy once per turn.

After playing:

- The Thorn Hide that is moved and Sprites without a cap: is one against one easier, does 5 × 5 fill up? Should a Sprite turn into Thorns when it goes, as an upgrade?

- Three against one is short and one-sided: what makes a single wild monster stand (rank, HP)?
- The falling edge: are rounds 10, 15 and 20 right, and is it fair that a monster on the ring falls outright?
- The board of 5 × 5 for one against one, and which board two against two takes.
- The board: is it dangerous enough with three pairs of Rocks, three of Thorns and the pair of Thornbushes, or too full? Should the Tree of Life get an aura?
- The homes of the special things ([monsters.md §4](../../../monsters.md#4-the-rule-of-the-branches)): do Kins and Elements feel different by them?
- The Tree of Life: do its numbers hold (8 HP, 3 damage, back after 3 rounds), and is 7 × 7 still the right board with two more things on it? In S049 2 % of the battles still did not end.
- The grid of Kin and Element: do the branches read well, and do monsters of one Kin or one Element still feel different? Nothing was measured since it was built.
- The numbers of the branches (Kin 11 nodes, Element 10, the monster 4, three upgrades per skill) and of talent (3 / 4 / 6 nodes, 0 / 1 / 2 rises).
- Which strong things move to a later tier, and what lifts the weak ones? S049 named Armoured, Tackle and Charge as strong and Tempo, the Bolt, Needle Rain and Brood as weak.
- Skills carried beside the own one (2 / 2 / 3 / 3): right, or more at Immortal?
- Do the numbers of damage hold (announced 4–8, at once 1–2)?
- The Current and the marker: keep, change or drop each.
- The switch “Steps cost AP”: is it used, and is it enough?

## To confirm (chosen without the user)

Every rule is a working value. Chosen while writing and building:

- **The player walks step by step** and chooses the way; **announcing ends the turn,** and a monster holds one announced attack at a time, which moves with it, hits allies and lapses when it falls.
- **The marker lies on the square the monster stands on.** **The Sprite** has 2 HP and the aura Thorn Hide.
- **The tree stands** in front of the middle start square and comes back on the free square nearest to it; wild monsters have one too.
- **Which Kin and Element each of the eleven monsters has,** its aura, its own skill and its mastery; the seven own skills made new as pushes and pulls (Shell Spin, Undertow, Wingbeat, Fire Spit, Heave, Ghost Wind, Burrow Charge), and which monster got a skill, a passive or a change as its mastery. A skill won as mastery brings no upgrades and takes a place among the carried skills.
- **The falling edge** as built: what stands on the ring falls whatever guards it, nothing on it is caught, a tree that fell with it stands again inside and its fall costs its side 3 HP; the last ring leaves one square.
- **Breaking Rocks:** an announced rush (Dive) stops before a Rock and does not break it; the Bolt of the tamer breaks none; the AI does not aim at Rocks.
- **What each Element lays on its board,** the numbers of the least every board holds, and that a home advantage is one square of Thorns and one Thornbush per point; the setup sets it by hand (0 to 2). Three rises of a wild monster go to skills first.
- **The Thornbush:** 4 HP, one pair, drawn by the seed of the board; the AI leaves it alone.
- **The Thorn Hide that is moved:** a Sprite called beside an enemy hurts it at once; a rush, a leap, a swap and a return of the own monster count as being moved; nothing limits how often an enemy is hurt in a turn. The AI was not changed.
- **A Sprite fades** after 3 rounds, the round of the call counted; Lasting Brood (2 more) took the place of Second Brood.
- **Second Wind** (pool): 1 AP, ends the turn, Tempo full again; upgrades heal and give AP.
- **The cup** stands around the second square ahead and is the third upgrade of Wall and of Riptide; it took the place of Vast Wall and Savage Riptide. A cup of Rocks with the user in its mouth is still a full cage.
- **Which thing is at home where,** and that an own skill may borrow (Hook, Undertow pull outside Aquatic).
- **Every skill of the Kins and Elements** and all their numbers.
- **The three upgrades of a skill are made by one rule** from its kind; terrain, swap, marker, Gather and Overdrive got effects of their own.
- **The 15 masteries,** which three each Kin offers, and the six new auras with what their stronger form does.
- **The three new kinds of skill** as built: Feint (turn), Snare (hold, enemies only; in place of Lash in the Flora branch), Vault (leap over).
- **The pool** has 28 nodes, all from Core on; it has to grow much for 100 monsters.

## To do

- Agent, when the AI is next worked on: find out why the second side won more often at Qi Gathering 1 in [S052](../../../simulation_log.md) (115 against 85); the order of a round follows Tempo, the side decides ties only, and the AI holds back Tempo a little and never uses “Steps cost AP”.
- Agent, after the user's play: bring the decisions into the rule files and the content.

**Done when:** the user has played the battle and decided the points above; the rule files, the content and the build follow.
