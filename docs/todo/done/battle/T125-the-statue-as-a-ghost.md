# T125 · The Statue as a Ghost

**Closed:** Statues are ghosts in every battle; the rule stands in battle.md §2, what play has to show and the second Copy in T123.
**Decided:** the ghost is tried with one Copy; nothing is laid on it ([decisions.md](../../../decisions.md), “The Statue as a ghost, a trial”). A trial, no rule yet: [battle.md](../../../battle/battle.md#2-statue-and-copies) describes the Statue that takes its square alone.
**Built:** `NxBattle.ghosts`, on in Random Battle and the setup, where “Statues are ghosts” turns it off ([godot/README.md](../../../../godot/README.md)). Checked by tests; never seen in a window.
**Sources:** T118, T123, S077 to S079 in the [log](../../../simulation_log.md).

**Why:** the board is blocked too much, and a second Copy could come back as an upgrade.

**Taken squares at most, 3 against 3 on 49 squares** (3 Blocks):

| | One Copy | Two for every monster | Three for every monster |
|---|---|---|---|
| Statue as now | 15 | 21 | 27 |
| Ghost | 9 | 15 | 21 |

**What the squares do not solve:** a second Copy is a second turn. Two for every monster are 12 turns a round in place of 6, and twice the waiting attacks to read.

## To confirm (chosen without the user)

1. **Who may stand on it:** every Copy, the enemy's too; one Copy at a time.
2. **What strikes the square strikes both:** an announced attack takes HP from the Copy and Power from the Statue. If the Statue's own Copy falls there, that costs 1 Power more. A Kin Strike takes Power only while the Statue is exposed, as ever.
3. **A Copy comes on its ghost,** if that is taken beside it as before.
4. **Pushes, pulls, Flows and leaps** go onto it and over it. A rush or a shot passes over it, unless it can strike the Statue: then it stops there.
5. **How it is drawn:** the Statue half transparent; under a Copy almost gone, with its Power at the left edge of the square. The card of the square names it.

## To do

- After the test: keep or drop the ghost. If it stays, write it into battle.md §2 and §4 and the battle help, and go through the texts that say “beside its Statue”.
- Passage and Walking Roots can still set a Statue on a Flow, which then carries off who steps on it.
- **The second Copy,** a second step. Draft: not for every monster but for those whose body asks for it, at Core, paid with 2 HP of each Copy (S079: 45 to 54 of 100 between the kinds); the 28 species with such a mastery to begin with.

**Done when:** the user has played the ghost and kept or dropped it, and decided about the second Copy.
