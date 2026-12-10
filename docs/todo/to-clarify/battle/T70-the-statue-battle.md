# T70 · The Statue Battle

**Decided:** the battle of Statues and Copies is the battle ([battle.md](../../../battle.md)); Copies have HP; a Statue is never moved; a skill hits the own side too; no healing; the tamer came along in the cut; twelve shapes in four families, up to three upgrades; the Statue stands in the Element branch and shares the rises with the Copies; a higher stage shall win clearly; 2 to 4 rounds are right; one against one is the main battle; the own skill of a monster is an announced attack without a push or a pull and its only skill at the start; the Statue has upgrade paths; an own mastery is one of two; the edge falls from round 6; the agent mends what its review of the progression found ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** one battle in build, tests, data and rule files ([godot/README.md](../../../../godot/README.md#the-battle-in-the-code)), with tamers; the mending after the review; checked by rule tests. Measured with the AI only ([S062 to S064](../../../simulation_log.md)).
**Replaces:** T66, T68.
**Sources:** [battle.md](../../../battle.md), [monsters.md](../../../monsters.md), [tamer.md](../../../tamer.md).

## For the user to decide

Today (the questions stand in [temp_todo.md](../../../temp_todo.md)):

- Whether the worth of each stat (HP, AP, Tempo) is measured first, so that the start stats (HP 6 to 10, Tempo 1 to 5 by kind) and the blueprint leave the stat branch its weight.
- Whether a Copy that is held back and called on demand is built.

After playing:

- The numbers of Copies with HP (a third of the HP of the monster, half the damage of an announced attack).
- Whether one against one on 5 × 5 holds as the main battle and how long it takes.
- Do Copies come back too fast or too slowly? What makes three against one stand?
- The tamer: which skills, upgrades and passives stay, and are 12 points right for them?
- A void to push into: wanted or not.
- Is an Element clearly weaker by its two Statue paths? Is a Loose Plinth worth a rise before it is sworn?

## To confirm (chosen without the user)

Own skills and Statue paths:

- **Own skills:** the skills of an own mastery lost their push or pull too: pushes and pulls stay even, at 9 each. Upgrades that moved further were replaced; Ghost Wind has two. The mastery of the Brinemaw is Braced. The own skills now differ by shape, damage, cost and rush alone.
- **Four paths** ([monsters.md §5](../../../monsters.md#5-the-statue)): which they are; the last node of each is a mastery, one per Statue. New: Sworn Plinth (idea of the user), Striding Plinth, Hale Call. Loose Plinth opens at Foundation; Third Copy needs Vanguard.
- **Two paths per Element** ([monsters.md §3](../../../monsters.md#3-elements)): which; the mastery of a Statue is one of two, not of three; every trait that acts on a hit has the Stone.
- **Its own side** is that of the Copy whose skill acts. No monster has an own Statue node yet.
- **The second own mastery** of every monster ([monsters.md §8](../../../monsters.md#8-the-monsters)): the plain one (2 more damage) beside a skill or passive, a passive beside a damage mastery.

Mended after the review of the progression:

- **The own skills as announced attacks:** each kept its name and shape; their numbers (4 to 6 damage, 2 AP; Ghost Wind 3 for 1 AP); own masteries that add damage now add announced damage.
- **Every Copy a Statue misses comes together** when its rounds are over.
- **The Statue traits:** which Element has which; Retaliation, Last Call and Wrath act on a hit, not on the fall. Left: Lasting Copies (idea of the user) acts after the fall only; Far Call acts only when all four squares beside are taken.
- **Skills:** Tidal Wave pulls 1, Ram pushes 2, Spark costs 1 and climbs to the Cross, Snare is the first skill of Flora, Recall hurts without a push. Upgrades that could never act went or changed; the skills of an own mastery have no upgrades; rushes are not counted among pushes and pulls.
- **Passives and masteries:** Aloft also keeps a Current from carrying; Blood Scent counts a Copy that has lost HP; Winged has Relentless for Raptor; Might gives 2.
- **The tamer:** a second use opens at Core; Rockfall opens at Qi Gathering; Now! acts on Copies only; Again! gives no turn after an announcement; Bond counts a hit.
- **Left as it is, to be looked at:** the HP of a blueprint that round away; 2 announced damage is 1 on a Copy and nothing on a Statue; Gather with both upgrades; Pack Leader and the masteries of Flora; the Bolt aims at a Statue from anywhere; Stillness with Hush holds Break.

Chosen before:

- **The Statue:** with a Plinth a swap and a Current do not move the Statue; Lasting Copies are still pushed and still strike.
- **The traits:** Retaliation 2 damage, Far Call within 2 steps; the AI does not set Chosen Call.
- **Elements and nodes:** Wind Blade pushes 2; Gather is the second skill of Wood; Needle Rain deals 6; every Vitality node gives 3 HP; Weight gives 2. Two hits: the Maw, and Thunderstrike by its last upgrade.
- **Setting and board:** on a tie in Tempo side two sets first; 6 Blocks and 4 Currents on 7 × 7, 2 and 2 on 5 × 5.
- **Damage:** Steadfast and Evasive take 1 off; the falling edge takes everything; both sides without a Statue is a draw.
- **The tamer in the battle:** which nine skills stayed; they act on Copies only; the Bolt is announced; Guard does not hold a Statue; skills per stage 2 : 3 : 3 : 1.
- **Catching is gone from the battle;** [vision.md](../../../vision.md) still names it among the tamer skills (T67).
- **Content filled in:** the passives Braced, Aloft, Thorned Grasp, Bodiless; three masteries for every Kin; Swarm Out.
- **The shapes:** their names; which skill has which special shape; the ladder of Around.
- **The AI:** its weights.

## To do

Nothing before the user has played or decided.

**Done when:** the battle has a progression on two paths and content built for it, and the user has played it.
