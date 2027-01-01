# T131 · The Skill Kit in the Game

**Decided:** kit, words, who has which effect, one own thing for each monster, few conditions, everyday and special monsters ([decisions.md](../../../decisions.md)).
**Built/Measured:** step 1, the Elements, the Kins, their Techniques and upgrades, and the words, [battle.md §5](../../../battle/battle.md#5-skills), [monsters.md §2, §3](../../../battle/monsters.md#2-kins); step 2, one own thing for each of the 16, none with two announced attacks at the start; not played; the screen Skill Kit in the main menu, to put cards together; S090 (effects on one Surge, in a copy; Rise and the own Speed not measured).
**Prerequisites:** none.
**Sources:** [kit and sorting](../../../analyses/2026-12-31-skill-kit.md), [the cards of the 16](../../../analyses/2026-12-31-skill-kit-cards.md); where they differ from the decision, the decision holds.

## To do

One step, one commit; each leaves a game that runs.

1. **16 more monsters first,** so that 32 can be tested, chosen from the groups of one fate; then the other 97. In pairs, with their upgrades and masteries; the nine that do not fit the kit get another own thing, eight stay as exceptions.

2. **A guard for the kit:** one closed list of what the battle knows (effects, whom, when, how long); a test reports every word in the data that is not on it, so that a new one cannot slip in. What stands outside today (many passives and side effects of the older own things) goes onto a list of exceptions that may only get shorter.

## For the user to decide

- **HP of Wood and “nothing heals”:** Lash, Heartwood and Graft raise the most HP and the present HP alike, so a wounded Copy gets back what a heal would give. Draft: keep it; each is limited to twice.

## To confirm (chosen without the user)

- **The 16:** Rootcrag (its steps push who stands in the way) and Kilnguard (nothing moves it from announcing until its next turn) got a new Nature, as the old ones equalled Flora and Fire; Reedtoad a Nature that brings its Copy sooner, its Tongue Snap is now taught by a mastery; Leechtide no longer gives up its Copy; Hollowmask turns attacks round and deals 1 damage.
- **Still too alike:** Grass Blades of Razorgrass and Discharge of Thundereel (1 damage around, Cover against a push); the Nature of Reedtoad and Quick Seeds of Seedspinner.
- Growth: an own Surge taken as a foreign skill is a second announced attack, without the effect of an Element.
- All names, numbers and limits of the new Techniques, and their upgrades.

- Step stands twice: Wind, and Winged and Swarm.
- Rise of Fire does not add up and is lost when the Copy falls.
- Kin passives and Statue traits stay as they are, though some use an effect of others: Rooted Weight (AP), Suction, Brood; Fresh Call, Last Call, Far Call and the five other Statue traits.
- Signatures that lost something: Lure Light of Deepangler, the passive Roots of Flora (helps the Strike almost alone). Blinding Flash and Ball Lightning bring their light mark themselves.
- Vast Fire takes the last size, so Rise then does nothing; Wide Roots and Long Whip overlap.

## Found while building the screen Skill Kit

- **Fire** has every Surge after the first one size larger, a Flood for the price of a Swath: watch it in play.
- **Scaled** has a way to run and no effect of the 16: its Techniques only run or deal damage, a Nature of its own is not possible.
- **Limits a card needs:** an AP gained at once on a card of 1 AP repeats without end; Rise by damage breaks 1 damage at once; a Pull does nothing in a Ring; a Swap on a wide shape meets the first only.
- **Prices:** triggers and “every own Copy” have no fair one yet; the Surge of Shadow is 1 below the budget with 2 damage, that of Water 1 above.

**Done when:** the last step is built and tested and the user has played with the new cards.
