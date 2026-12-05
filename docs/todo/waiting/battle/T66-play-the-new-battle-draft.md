# T66 · Play the New Battle Draft

**Decided:** the user is not satisfied with the built battle and wants a new one set up from nothing, built to be tested ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** the rule sheet [battle_next.md](../../../battle_next.md) and a prototype beside the old battle (Battle → “New Battle (draft)”; [godot/README.md](../../../../godot/README.md#the-new-battle-draft)). The board is the 3D board of the old battle, with a switch to see it flat from above. Checked by rule tests and screenshots. The user's first play: announced attacks hit, and it is the pushing that makes them hit; the cause of every damage is clear. Measured: [S047](../../../simulation_log.md), and [S048](../../../simulation_log.md) (1 200 AI battles: announced attacks seldom hit; 2 to 8 % do not end), [S049](../../../simulation_log.md) (with the Tree of Life).
**Waiting for:** more play of the prototype by the user.
**Sources:** [battle_next.md](../../../battle_next.md); [battle.md](../../../battle.md) (the battle it may replace).

## For the user to decide

After playing:

- Does the new battle replace the battle of [battle.md](../../../battle.md), for the ingame battle, the multiplayer battle or both?
- The Tree of Life: do its numbers hold (8 HP, 3 damage, back after 3 rounds), and is 7 × 7 still the right board with two more things on it? In S049 2 % of the battles still did not end.
- Which strong things move to a later tier (S049: Armoured, Thick Scales, Tackle, Charge; the tamer's Again!), and what lifts the weak ones (Tempo and Swift, the Bolt, Stingers, Brood)?
- The special branch: which nodes of the pool stay, how many a monster draws (built: 6 of 14), which Kins a node shuts out.
- Skills carried (2/2/3/3): right, or 4 at Immortal?
- Are 12 rises right for the about 30 nodes of a monster, and do the tiers open the right nodes at each stage?
- Is the blueprint what the user meant: a fixed table of what each stage adds, drawn per monster, with the species setting the start?
- Do the test numbers hold (HP up to 20, announced 4–8, at once 1–2)? Collisions, Thorns, Thorn Hide, Ward and Dread still count 1 and weigh less beside them.
- The Current, the Sprite and the marker: keep, change or drop each.
- Own skills not built yet: turning an enemy's announced attack, a skill that works with the own aura.

## To confirm (chosen without the user)

Every rule of the sheet is a draft. Chosen while writing and building, each to be kept, changed or dropped:

- **The player walks step by step.** An earlier decision let the player pick only the destination ([decisions.md](../../../decisions.md), “The route of a walk”); the wish of the user to choose the way was taken as the new cause.
- **Announcing ends the turn,** and a monster holds one announced attack at a time.
- **An announced attack moves with its monster** and keeps its direction; it hits allies; it lapses when its monster falls.
- **Thorns stay** for the whole battle, also those a skill lays.
- **Springs** as the square worth holding; no Reach, no Wait, no Heal action, no zones, no props, no round-end events.
- **Ties in Tempo:** the sides take turns to go first.
- **Six Kins** for eight species (Scaled and Winged with two each, Stone, Flora, Spirit and Swarm with one), the family and the passive of each: Armoured and Aloft as the old traits had them in essence; Heavy, Barbed, Bodiless (new meaning) and Skitter new.
- **The Current:** once per action instead of once per turn of a monster, and carried again at the start of the own turn instead of the round (the user's rule had both the other way); one pair on every board.
- **The marker lies on the square the monster stands on,** not on a square chosen freely: skills are aimed by direction only. The user asked for a marker placed anywhere.
- **The Sprite stands still,** has 2 HP and the aura Thorn Hide; one per caller.
- **Four blueprints** (Sturdy, Swift, Tireless, Even), their numbers and the Kins that lean to each (3 to 1); the start HP of the species were lowered by 2 to 4 so that a grown monster stays near 20.
- **Every node added to the trees and every tier;** the stat ranges now reach HP about 24, AP 6 and Tempo above 10 at the far end.
- **Every node of the special pool** beside the four the user named, their numbers, tiers and exclusions; Overdrive costs 3 AP and gives its second turn at the end of the round.
- **A Long Stride** makes the square after a paid step free; **Skitter** and it cost neither Tempo nor AP; Mire and a Binding Seal add their AP also to a step paid with Tempo.
- **A slot node** stands in every Kin branch (tier 2) and in the pool.
- **A wild monster** carries its own skill first, the others at random; the AI values Tempo left a little.
- **The tree stands** in front of the middle start square and comes back on the free square nearest to it; Ward lowers what it takes; wild monsters have one too.
- **Scurry pushes 1,** so that Swarm has a push at once.
- **Pushing stays in the four directions;** a thing standing diagonally is reached by a step, by a shape of three squares ahead or by the tamer's Nudge.
- **The AI** never sets a marker.
- **Which skill is the own one of each species.**
- **The six auras and their effects;** Ward lowers damage from every source; an aura does not help its own monster (Deep Roots does).
- **All species, skills and trees** are test content. They lie in `godot/data/next_*` beside the content of the old battle: a second set, against the rule of one set, until one battle is chosen.
- **The opponent:** three random species with random nodes and blueprints; all monsters of both sides have one rank, set in the setup screen.

## To do

- Agent, after the user's play: bring the decisions into the rule files; remove the battle that is not kept, with its content and tests.

**Done when:** the user has played the prototype and decided which battle stays; the rule files, the content and the build follow that decision.
