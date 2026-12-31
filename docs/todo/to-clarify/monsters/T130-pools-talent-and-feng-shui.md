# T130 · Pools, Talent and Feng Shui of the Tree

**Decided:** the directions: talent gives more entries at every skill knot (2, 3, 4); learned skills take upgrades, offered by what was chosen ([decisions.md](../../../decisions.md)).
**Built/Measured:** the signs of the categories in the learning tree; the prototypes of the qi vein and the Qi Garden.
**Prerequisites:** the kit itself is T131.
**Sources:** T127, T91, [monsters.md §4](../../../battle/monsters.md#4-pools-and-shapes), [inner_world.md §3](../../../inner_world/inner_world.md#3-feng-shui).

The large picture first, numbers after it (the user).

**How it is now:** 40 skills to learn, 3 a Kin and 2 an Element; none deals damage by itself. By main category: Moving others 13, Attack 6, Movement 6, Hindering 5, Terrain 4, Tempo 3, Protection 2, Statue and Copies 1. The signature skills are mixed: 33 announced attacks, 26 at once with damage, 22 at once without, 48 passives.

## For the user to decide

1. **What feng shui gives, and whether it belongs to the growth of monsters.** Draft: yes, but it gives choice and never strength in battle, and most of it goes to the inner world itself.

   | State of a home | Its monster | The inner world |
   |---|---|---|
   | Negative | nothing new; what was learned stays | the home rests: no yield |
   | Neutral | its tree without the ⌂ entries | the usual yield |
   | Positive | may choose the ⌂ entries, has a second build | a better yield |

   - **All homes positive at the same time** count together: at steps of this number the Heart grows stronger and the land larger. That keeps the puzzle going and makes moving one monster after another through one good place not enough.
   - One key for every ⌂ entry, the positive home, in place of ground and zone; one state to read. This replaces the keys of the ⌂ entries in monsters.md §6.
   - Rejected in the draft: a stat or a skill in battle (the inner world would become a duty, and a loss there a punishment); entries that work only while the home is positive (each change would break builds); growth without feng shui at all (then a home says nothing about its monster).
   - Open: whether a yield is worth enough while the economy is not defined (T90, T96).
2. **The puzzle of the inner world.** The aim (the user): a small puzzle by which the inner world can be made better and better; it need not act on monsters, though that makes most sense; arrays for Elements and grounds for Kins may go. Decided: the qi vein, which was fun to play, joined with wish lists; homes move freely. Two prototypes: the vein alone (`godot/overworld/qi_vein/`), which nearly solves itself with homes moved freely, and the Qi Garden (`godot/overworld/qi_garden/`): each home wants the vein of its Element, one drawn like and not one drawn dislike. By a rough search, of 6 homes positive: 2.4 by adding, 4.1 by moving pieces, 4.9 by moving everything (of 10: 2.5, 5.2, 7.1; 14 boards, a lower bound). Open: whether it stays fun from about eight homes on, whether the first two or three are too easy.
3. **What the overworld gives a tree:** an entry found, a knot drawn anew, a choice made anew, stats. Draft: the first three.
4. **An own entry at Foundation:** none now. Draft: the third upgrade of the signature skill at the damage knot (33 species have one).

**Done when:** the four points are decided and written into monsters.md and inner_world.md, and what is to be built has a task.
