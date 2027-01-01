# T131 · The Skill Kit in the Game

**Decided:** kit, words, who has which effect, no conditions and no attack that jumps on for now, the own Copy as a price, the line between two own bodies, who fells it, Flows like a river, everyday and special monsters ([decisions.md](../../../decisions.md)).
**Built/Measured:** step 1, the Elements, the Kins, their Techniques and upgrades, and the words, [battle.md §5](../../../battle/battle.md#5-skills), [monsters.md §2, §3](../../../battle/monsters.md#2-kins); step 2, own things for 27 species (the 16 and 11 with the ideas chosen from the old ones), the other 102 have none; Random Battle draws the 27; not played; the screen Skill Kit in the main menu, to put cards together; S090 (effects on one Surge, in a copy; Rise and the own Speed not measured).
**Prerequisites:** none.
**Sources:** [the old own things](../../../analyses/2027-01-01-old-skills.md) (ideas for new ones), [kit and sorting](../../../analyses/2026-12-31-skill-kit.md), [the cards of the 16](../../../analyses/2026-12-31-skill-kit-cards.md); where they differ from the decision, the decision holds.

## To do

One step, one commit; each leaves a game that runs.

1. **Own things for the other 102 species,** in pairs, with upgrades and masteries, from the kit; the first ones until each Kin and Element stands four times.

2. **Usurp** is the last exception of the kit (`progression/definitions/nx_kit.gd`, guarded by a test).

3. **Species without an own thing:** the late upgrade knot has one open entry in about 64 % of Common trees.

## For the user to decide

- **Conditions still in the game,** against “no conditions for now”. Hard to read: Thorn Strike (Thornback, 1 more on who is held), Blood Meadow (Razorgrass, double on who lost HP), Flock (Raincrane, damage if it pulls), Charged (Thundereel, a turn more if first), Anchored and Crag Bark (Rootcrag, few steps), Static (Thunder, round 2 only). Draft: replace these. To be seen on the board or a simple trigger: gains for felling somebody, Thorns, Barbs, Undertow, Wet Feet, Deep Soil, Rubble, first use in a turn. Draft: keep.

- **HP of Wood and “nothing heals”:** Lash, Heartwood and Graft raise the most HP and the present HP alike, so a wounded Copy gets back what a heal would give. Draft: keep it; each is limited to twice.

## To confirm (chosen without the user)

- **New own things:** Crushing Arms, Quagmire, Quicksand, Shut Out, Plague and Heavy Mask hold; Thick Arms, Thick Drumskin, Stout Frame 1 HP; Ashbloom pushes 1; Gale Front pushes 2; Sand Coat gives Cover; Terrible Roar pushes 2, one square further; Wide Spark Dance; Long Stream for the Move of Water; masteries of the Void Unblinking and Event Horizon.
- **Who fells it:** Spiked Shell 2 damage; Tombgate sends back to the Statue, Kitespirit brings onto the square of the fallen; Thorns and Barbs count, the edge, tamer skills and the price do not; the corner cases in [battle.md](../../../battle/battle.md).
- **The price** needs a Statue with more than 1 Power: with 1 Power at the start Ash Burst, Snuff Out and Split cannot be used until a body knot gives Power.
- **Blocks** are pushed 1 square, then carried by Flows like a Copy. What happens as an attack is announced meets enemy Copies alone. A species without an own thing gets one mastery more of its pools.
- **The 16:** Rootcrag (its steps push who stands in the way) and Kilnguard (nothing moves it from announcing until its next turn) got a new Nature, as the old ones equalled Flora and Fire; Reedtoad a Nature that brings its Copy sooner; Leechtide no longer gives up its Copy; Hollowmask turns attacks round and deals 1 damage.
- **Still too alike:** Grass Blades of Razorgrass and Discharge of Thundereel (1 damage around, Cover against a push).
- Growth: an own Surge taken as a foreign skill is a second announced attack, without the effect of an Element.
- All names, numbers and limits of the new Techniques, and their upgrades.

- Step stands twice: Wind, and Winged and Swarm.
- Rise of Fire does not add up and is lost when the Copy falls.
- Kin passives and Statue traits stay as they are, though some use an effect of others: Rooted Weight (AP), Suction, Brood; Fresh Call, Last Call, Far Call and the five other Statue traits.
- Vast Fire takes the last size, so Rise then does nothing; Wide Roots and Long Whip overlap.

## Found while building the screen Skill Kit

- **Fire** has every Surge after the first one size larger, a Flood for the price of a Swath: watch it in play.
- **Scaled** has a way to run and no effect of the 16: its Techniques only run or deal damage, a Nature of its own is not possible.
- **Limits a card needs:** an AP gained at once on a card of 1 AP repeats without end; Rise by damage breaks 1 damage at once; a Pull does nothing in a Ring; a Swap on a wide shape meets the first only.
- **Prices:** triggers and “every own Copy” have no fair one yet; the Surge of Shadow is 1 below the budget with 2 damage, that of Water 1 above.

**Done when:** the last step is built and tested and the user has played with the new cards.
