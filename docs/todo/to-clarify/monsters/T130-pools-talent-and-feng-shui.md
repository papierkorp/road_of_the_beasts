# T130 · Pools, Talent and Feng Shui of the Tree

**Decided:** the directions: talent gives more entries at every skill knot (2, 3, 4); learned skills take upgrades, offered by what was chosen ([decisions.md](../../../decisions.md)).
**Built/Measured:** the signs of the categories in the learning tree; the prototype of the qi vein.
**Prerequisites:** nothing is built before the tree is played (T127).
**Sources:** T127, T91, [monsters.md §4](../../../battle/monsters.md#4-pools-and-shapes), [inner_world.md §3](../../../inner_world/inner_world.md#3-feng-shui).

The large picture first, numbers after it (the user).

**How it is now:** 40 skills to learn, 3 a Kin and 2 an Element; none deals damage by itself. By main category: Moving others 13, Attack 6, Movement 6, Hindering 5, Terrain 4, Tempo 3, Protection 2, Statue and Copies 1. The signature skills are mixed: 33 announced attacks, 26 at once with damage, 22 at once without, 48 passives.

The smallest first step without code: write the cards of the 16 of the test set in the words of the kit and see whether each is clear.

## For the user to decide

1. **The kit for skills** ([kit and sorting](../../../analyses/2026-12-31-skill-kit.md), [allocation and the 16 cards](../../../analyses/2026-12-31-skill-kit-cards.md)). Decided: its direction; Strike, Surge, Technique; one own thing for each monster, which may use every effect, Kins and Elements only theirs; everyday and special monsters; few conditions. Open:
   - **When an effect acts.** S090: on who is struck an effect does next to nothing (9 to 16 of 100 announcements), as it announces Hold, Turn, Speed and AP are strong. Draft: the effect of an Element acts as it announces, on whoever stands in its squares; the damage comes a turn later.
   - **Which effects are whose.** Draft without a clash: the Kins Push/Pull, Swap, Step, Hold, Root; the Elements Light mark (Fire), Flow (Water), HP (Wood), Block (Earth), Thorns (Metal), Turn (Shadow), Speed (Thunder), Cover (Wind; AP does as well there, but Shadow has it with Pilfer); Call, Rise, AP for monsters alone. The light mark of Fire showed no worth.
   - **A part the kit lacks:** whom an effect meets (itself, who is struck, an own Copy, the Statue, the ground). How long it lasts is said for each effect only.
   - **An own thing is no second Strike:** 7 of the 16 only deal damage at once. Draft: a Technique always does something besides damage, without a condition.
2. **Where learned Techniques come from.** Draft, after the point above: those of the Kins from their five effects, those of an Element from its own and from what strengthens its Surge. By the main session's count about 11 of 40 would change.
3. **What negative feng shui does.** Draft: neutral opens the ⌂ entries of ground and zone, positive all, negative none; what was learned stays. Others: it only takes away a like; it opens an entry of another kind, with a price; it weakens the monster.
4. **The puzzle of the inner world.** The aim (the user): a small puzzle by which the inner world can be made better and better; it need not act on monsters, though that makes most sense; arrays for Elements and grounds for Kins may go. Decided: the qi vein, which was fun to play, joined with wish lists; homes move freely. The vein alone stands as a prototype (`godot/overworld/qi_vein/`): with homes moved freely it nearly solves itself, the wishes are to change that. Open: whether the mixture does.
5. **What the overworld gives a tree:** an entry found, a knot drawn anew, a choice made anew, stats. Draft: the first three.
6. **An own entry at Foundation:** none now. Draft: the third upgrade of the signature skill at the damage knot (33 species have one).

**Done when:** the six points are decided and written into monsters.md and inner_world.md, and what is to be built has a task.
