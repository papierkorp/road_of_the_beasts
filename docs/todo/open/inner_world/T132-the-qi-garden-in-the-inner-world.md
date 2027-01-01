# T132 · The Qi Garden in the Inner World

**Decided:** the qi vein with wishes is the feng shui of the inner world; homes move freely; new springs are rare, guarded and of the Element of their region; strength comes from regular finds, not from positive homes; pieces and Qi Relics are found, won or bought ([decisions.md](../../../decisions.md)).
**Built/Measured:** the prototype (`godot/overworld/qi_garden/`). By a rough search, of 10 homes positive: 2.5 by adding, 5.2 by moving pieces, 7.1 by moving everything (14 boards, a lower bound). The build in the inner world is begun in a copy outside the repo, `/var/tmp/rotb_garden/proj`; nothing of it is in the repo.
**Prerequisites:** none. What a positive home gives a monster for good: T130.
**Sources:** T86, T90, T91, T93, [inner_world.md §3](../../../inner_world/inner_world.md#3-feng-shui).

## To do

1. **The build in the inner world,** by the plan below: finish or check the copy, run the whole suite there, look at pictures of both views, bring it over, bring inner_world.md to the new state.
2. **A first spring in the overworld:** a place in the demo where Qi rises, with a guard; the battle won, the spring stands in the stock of the inner world. Then a small find that gives strength.
3. **Afterwards** look through T86, T90, T91, T93, T107 and monsters.md §6: homes of 8 squares, arrays, zones, landmarks and the two keys of the ⌂ entries no longer hold.

## The plan of the build (chosen without the user, to confirm)

- **Vein:** on single squares, from a side of the Heart; 1 strength less a square, numbers scaled to the smaller squares. Things with a footprint and the edge of the land stop it, grounds and fences do not; feet walk over it.
- **Springs:** several sources, 1 × 1, each with Element, strength and direction, moved freely. One set of flow rules, shared with the prototypes, which keep working.
- **Homes:** 2 × 2, one monster each, in place of patches of 8 squares. The look is the landmark of its monster's Kin. It wants the vein of its monster's Element, one more like and one dislike are drawn and stay with the home; empty it is neutral.
- **Buildings** have the same three wishes, the Element fixed by the kind of building where it has one.
- **Qi Relics:** Bamboo Clump, Flower Jar, Incense Burner. All other decoration is for the look alone. Grounds are look alone.
- **Arrays, zones** (Time and Seclusion too) and landmarks as extra things leave the inner world; the array workshop prototype stays.
- **A positive home** opens every ⌂ entry and the second build, as a trial; catch-up in any positive home; the Pagoda needs two lived-in homes touching it. Binding to the Heart and the Pavilion stay.
- **Stock:** 1 Bend at the start; each further home brings a Bend or a Fork by turns, the first monster of an Element its Lantern, a home that likes a Relic the player lacks that Relic.
- **“Find (trial)”** stands for the overworld: three random finds, one is taken (a spring, rarely; +2 strength; a piece; a Relic).
- **Look:** in the build view direction, Element, strength, moods and wishes at a glance, and a preview while something is held; in the walk view a quiet stream without signs.
- **Save:** a new file; the old `inner_world_paths.cfg` is read once and never written: land, grounds, buildings, decoration, blueprints and monsters are kept, arrays dropped, monsters without room go to the pasture.

**Done when:** the user has played it in the inner world, the plan is confirmed or changed, and the overworld gives springs and strength.
