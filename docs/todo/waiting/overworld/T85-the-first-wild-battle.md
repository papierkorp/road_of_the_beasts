# T85 · The First Wild Battle

**Decided:** wild monsters are seen on the map and walked into ([vision.md](../../../vision.md)); 3 against 1 is the norm, with exceptions ([overworld.md §1](../../../overworld/overworld.md#1-what-is-set)).
**Built/Measured:** walking into a wild monster on the map of the overworld demo starts a battle against it ([godot/README.md](../../../../godot/README.md)); checked headless only (the battle built 3 against 1, played by the AI to its end, back on the map), not played.
**Waiting for:** the user plays a wild battle from the map.
**Prerequisites:** none; how a monster is caught and what a battle gives stay with T67.

## To confirm (chosen without the user)

- The example team: Cragboar, Emberfang and Riverclaw, drawn once at the rank of a battle (5) with branches, nodes and carried skills at random, kept while the game runs; the tamer drawn at random once, as in a random battle.
- The wild monster stands alone on its side at the same rank and has no tamer.
- The board is that of every battle; the region of the place is not passed on (T83).
- After the battle the tamer stands where it met the monster; a beaten monster is gone from the map until the game is started again; after a defeat or “Flee” (pause menu) it stays, and nothing else follows.
- Battles one against one and wild monsters in groups are not on the map yet; which monsters and areas have them is open.

**Done when:** the user has played a wild battle from the map and the points above are confirmed or replaced.
