# T70 · The Statue Battle

**Decided:** the battle of Statues and Copies is the battle ([battle.md](../../../battle/battle.md)); Copies have HP; a Statue is never moved; a skill hits the own side too; no healing; the tamer came along in the cut; twelve shapes in four families, up to three upgrades; the Statue stands in the Element branch and shares the skill points with the Copies; a higher stage shall win clearly; 2 to 4 rounds are right; three against three is the main battle; a monster knows the attack of its Element, the first skill of its Kin and its own from the start; Speed says who acts first, Movement is the store of steps; one hit for a Statue at first, 3 as an exception; the Statue has upgrade paths; an own mastery is one of two; the edge falls from round 6; the agent reworks the progression of the monsters with a free hand, as a draft; the Bolt hits no Statue; the Plinth stays; no Copy is held back; a mastery costs no rise ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** one battle in build, tests, data and rule files ([godot/README.md](../../../../godot/README.md#the-battle-in-the-code)), with tamers; the reworked progression; checked by rule tests. Measured with the AI only ([S062 to S070](../../../simulation_log.md)).
**Waiting for:** the user plays three against three at several stages.
**Replaces:** T66, T68.
**Sources:** [battle.md](../../../battle/battle.md), [monsters.md](../../../battle/monsters.md), [tamer.md](../../../battle/tamer.md).

## For the user to decide

After playing:

- Whether three against three on 7 × 7 holds as the main battle: over 5 rounds, of 100, 25, 30, 17, 10 at ranks 1, 5, 9, 13 (S076, before the new prices and branches).
- Do Copies come back too fast or too slowly? What makes three against one stand?
- The tamer: which skills, upgrades and passives stay, and are 180 SP right for them?
- A void to push into: wanted or not.

## To confirm (chosen without the user)

The reworked progression ([monsters.md](../../../battle/monsters.md)):

- **Numbers as they act:** a Copy has the HP of its monster, an announced attack deals the damage on its card; every number was made smaller for it (Vitality 1 HP, Weight and Edge 1, the Bolt 3).
- **The price of each kind of node** ([monsters.md §6](../../../battle/monsters.md#6-growth)); Unbroken Stone costs 60 SP; every node of the tamer is normal, 20 SP.
- **The first skill of the Kin takes a carried slot.**
- **The older own skills of 56 monsters,** one per pair of Kin and Element, with the names of the concept art: for each its own skill (no two alike in kind, shape, cost, damage, reach and what it does besides) and its two masteries; the sign of its Element on its test body. The 13 new skills of an own mastery (3 AP most, 2 to 6 damage), and which passive each replaced.
- **Own masteries of the first eleven:** all pairs; a plain damage mastery stayed with Emberspit alone; Galewing, Stoneward, Hivemite and Brinemaw raise their Statue.
- **Statue traits:** one trigger, an enemy announces an attack on the Statue, for Splinter, Retaliation (1 damage), Last Call; Wrath lasts while such an attack waits; Far Call always acts.
- **Statue paths and prices:** Firm Stone and Vanguard cost 60 SP, Third Copy and Quick Call 40, the masteries nothing; the Statue masteries of Galewing, Hivemite and Brinemaw cost 40 or 60; Third Copy comes before Vanguard; Hale Call gives 1 HP; Loose Plinth and Lasting Copies are gone, the Plinth moves for its own side from its first node.

Chosen before, still open:

- **Skills:** the skills of an own mastery have no upgrades; two hits: the Maw, Doomfall and Tomb Cleave.
- **Two paths per Element:** which; **every Copy a Statue misses** comes together.
- **Left as it is, to be looked at:** Stillness with Hush holds Break; Raptor counts announced rushes; the AI hardly uses Wall.
- **Setting and board:** on a tie in Speed side two sets first; 6 Blocks and 4 Flows on 7 × 7, 2 and 2 on 5 × 5.
- **Damage:** Steadfast and Evasive take 1 off; the falling edge takes everything; both sides without a Statue is a draw.
- **The tamer:** Opening Hand is a passive of tier 3; Raise Rock and the Bolt do not count as skills on own Copies; the second use of Stillness needs a third use, from Bond, so its node may go; which nine skills stayed; a second use opens at Core; Now! acts on Copies only; Again! gives no turn after an announcement; Bond counts a hit; skills per stage 2 : 3 : 3 : 1.
- **Catching is gone from the battle;** [vision.md](../../../vision.md) still names it among the tamer skills (T67).
- **The shapes:** their names; which skill has which special shape. **The AI:** its weights.

## To do

Nothing before the user has played or decided.

**Done when:** the battle has a progression on two paths and content built for it, and the user has played it.
