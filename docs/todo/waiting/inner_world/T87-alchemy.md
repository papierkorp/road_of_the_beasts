# T87 · Alchemy

**Decided:** working values ([inner_world.md §4](../../../inner_world/inner_world.md#4-crafts)): alchemy has its place in the inner world; pills make monsters and the tamer stronger; recipes are found by trying.
**Waiting for:** the user tries the alchemy prototype; what a battle gives and how a step is gained (T67).
**Prerequisites:** T67, T92 (planting).
**Sources:** the alchemy before the cut (git `b02a6d0^:docs/overworld.md` §6.6 and §7.5).

**Built/Measured:** a prototype to try ([godot/README.md](../../../../godot/README.md)) in a simple form chosen with the user: ingredients ripe for some turns, one property of each seen; four levels of the craft that add the fire, a third ingredient and further properties (harmful ones among them), ingredients that set the fire; not played in this form.

## For the user to decide

Starting points from the old system, each a draft:

1. **How trying works** (draft, as in Elder Scrolls Online): every ingredient has three or four properties, good or bad; two or three ingredients that share a property give a pill with that effect; a property stays unknown until a pill with it was made; the same ingredients always give the same pill; ingredients that share nothing are lost.
2. **What a pill does:** the old list acted outside the battle (growth, a skill slot changed, a breakthrough eased …) and a few in it (warding, swiftness, anchoring); none raised damage. Which effects, and whether any act in a battle.
3. **How many ingredients (draft):** about 24 plants, 6 per stage, each region giving those of its phase; 8 parts of monsters, one per Kin; 6 to 8 properties in all, each ingredient with 3 or 4. That is about as many as in Elder Scrolls Online and enough to keep finding for long. No fixed number per stage was ever decided: the old system named an ingredient by stage, form (plant, ore, beast part, essence) and grade.
4. **How many pills** a monster or the tamer can take: one of each kind a stage, or pill poison (below).
5. **Grades:** whether ingredients and pills have grades.

## Ideas for later

- **Pill poison:** each pill leaves poison that builds up and is cleared by meditating; too much and pills stop working. Genre-typical, one system more; to be discussed once pills are in.

**Done when:** the points are decided and written into a rule file.
