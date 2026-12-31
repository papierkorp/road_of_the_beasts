# T127 · How a Monster Learns

**Decided:** the drawn tree as the direction, built first for the eight monsters of the test set; one theme for each Kin and Element; 12 knots with stats against stats, a trial; shut entries for the home; no slots and no storage, a trial; the Statue trait as an entry of a passive knot ([decisions.md](../../../decisions.md)). Whether a choice can be changed later does not matter for now (the user).
**Built/Measured:** `godot/tools/tree_trial.gd` draws trees out of the data of today, without battles. How differently the monsters play: S089 in the [log](../../../simulation_log.md).
**Prerequisites:** none.
**Sources:** [monsters.md §4, §6, §7, §9](../../../battle/monsters.md#4-pools-and-shapes), [inner_world.md §5](../../../inner_world/inner_world.md#growing-at-home), S086, S089, T109, T120, T123, T125.

**The tree (draft but for the direction):**

- Every monster has its Strike, its announced attack and its signature skill from the start. Upgrades go on these three alone, so nothing drawn can be useless.
- A knot offers two entries drawn when the monster appears. One is taken; no points and no prices.
- Four stages with a Minor, a body knot and a Major each. A body knot sets two stats against each other (2 HP, 1 AP, 1 Movement or 1 Power); which two is drawn, weighted by the species. Trainings, trades and the aptitude go.
- The measure: two knots for new active skills, so five active skills at most; at most three passives, the signature body and a passive mastery among them.
- Talent: 1, 2 or 3 of the knots have a further entry from the pool of foreign skills (★).
- The home: in each stage one knot has a further entry that is seen but shut (⌂). Two open on the ground of its Kin, two in the zone of its Element; very good feng shui lets the monster take one of them on top of its choice.

**Drawn on trial:** 60 trees for each of the eight, talent 1; means of the eight. The aims are rough: “Copies” prefers Kin, Movement and AP, “Statues” prefers Element, Power and HP. Foreign and shut entries are left out.

| | A: Kin against Element, fixed knots | B: all pools mixed, order of the knots drawn |
|---|---|---|
| Entries that two trees of one species share | 78 % | 74 % |
| Of 12 choices differ, two trees, both after Copies | 4.6 | 5.2 |
| Of 12 choices differ, two trees, both after Statues | 3.1 | 5.5 |
| Of 12 choices differ, one tree, Copies against Statues | 9.6 | 7.6 |
| Of 4 body knots, steps in other stats (choice at random) | 1.8 | 1.8 |
| Of 8 other knots, entries in other categories (choice at random) | 2.5 | 2.5 |

Active skills are always at five (four with a signature body); passives reach four with Raincrane, Rootcrag and Bellwarden, one over the measure, because one upgrade of their signature skill is a passive.

## For the user to decide

1. **Larger pools and a mixed draw.** A species has five skills to draw from (three of its Kin, two of its Element), and a tree shows four of them, a fifth shut: every specimen sees nearly the same skills. Draft: layout B, and four skills for each Kin and each Element, so that two trees share about half. That is 24 more places, to be filled first from the pool of foreign skills by theme.
2. **The themes.** Draft: Beast runs · Winged leaps · Stone pushes · Scaled holds · Aquatic pulls · Spirit changes places · Flora acts from its Statue · Swarm brings Copies back sooner; Fire larger shapes · Metal who comes into it · Water Flow · Wood guards its own · Wind distance · Thunder Speed · Earth Block · Shadow waiting attacks. Doubts: Wood is thin; “back sooner” for Swarm hangs on the one Copy (T125).

## To confirm (chosen without the user)

- What counts among the three passives besides the knots: the signature body, a passive mastery and an upgrade of the signature skill that is a passive. How the tree makes room for them is open; the trial does so for the body alone.

**Open in it:** whether an entry can be drawn anew in the overworld; whether a start with both attacks is too much for a first battle; what happens to an entry of the home when the home goes.

## To do

After the answers: the themes checked against all skills and upgrades of the data, a list of what goes; the tree for the test set; a measurement when the user orders one.

**Done when:** the tree is played with the test set, and system, numbers and themes stand in monsters.md.
