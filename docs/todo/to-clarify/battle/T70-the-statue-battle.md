# T70 · The Statue Battle

**Decided:** the battle of Statues and Copies is the battle ([battle.md](../../../battle.md)); Copies have HP; a Statue is never moved; a skill hits the own side too; no healing; the tamer came along in the cut; twelve shapes in four families, up to three upgrades; the Statue stands in the Element branch and shares the rises with the Copies; a higher stage shall win clearly; 2 to 4 rounds are right; one against one is the main battle; the own skill of a monster is an announced attack and its only skill at the start; the edge falls from round 6; the agent mends what its review of the progression found ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** one battle in build, tests, data and rule files ([godot/README.md](../../../../godot/README.md#the-battle-in-the-code)), with tamers; the mending after the review; checked by rule tests. Measured with the AI only ([S062 to S064](../../../simulation_log.md)).
**Replaces:** T66, T68.
**Sources:** [battle.md](../../../battle.md), [monsters.md](../../../monsters.md), [tamer.md](../../../tamer.md).

## For the user to decide

Today (the question stands in [temp_todo.md](../../../temp_todo.md)): whether a Copy that is held back and called on demand is built.

After playing:

- The numbers of Copies with HP (a third of the HP of the monster, half the damage of an announced attack).
- Whether one against one on 5 × 5 holds as the main battle and how long it takes.
- Do Copies come back too fast or too slowly? What makes three against one stand?
- The tamer: which skills, upgrades and passives stay, and are 12 points right for them?
- A void to push into: wanted or not.
- Is an Element with Vanguard or one with Firm Stone clearly weaker?

## To confirm (chosen without the user)

Mended after the review of the progression:

- **The own skills as announced attacks:** each kept its name, shape and push or pull; their numbers (4 to 6 damage, 2 AP; Ghost Wind 3 for 1 AP; Hook pulls 2; Burrow Charge and Stampede are announced rushes); own masteries that add damage now add announced damage.
- **The Statue numbers:** Vanguard and Firm Stone open at Foundation, Third Copy and Quick Call at Core. **Every Copy a Statue misses comes together** when its rounds are over (one at a time brought a Third Copy without Vanguard in round 5).
- **The Statue traits:** with Vanguard: Fire Chosen Call, Wood Bodyguard, Wind Far Call, Thunder Fresh Call; with Firm Stone: Water Wrath (was Heir), Shadow Last Call, Earth Splinter, Metal Retaliation. Retaliation, Last Call and Wrath act on a hit, not on the fall, which ends one against one. Left: Lasting Copies (idea of the user) acts after the fall only; Far Call acts only when all four squares beside are taken.
- **Skills:** Tidal Wave pulls 1, Ram pushes 2, Spark costs 1 and climbs to the Cross, Snare is the first skill of Flora, Recall hurts without a push. Upgrades that could never act went or changed: pulls further than the shape reaches (Squall, Whirlpool, Undertow), reach beyond the board (Swoop, Stampede, Vault), a Cup that replaced the line (Wall, Riptide); the skills of an own mastery have no upgrades. Pulls and pushes are even at 15, rushes not counted.
- **Passives and masteries:** Aloft also keeps a Current from carrying; Blood Scent counts a Copy that has lost HP; Winged has Relentless for Raptor; the mastery of the Hivemite is Raptor; Might gives 2.
- **The tamer:** a second use opens at Core; Rockfall opens at Qi Gathering; Now! acts on Copies only; Again! gives no turn after an announcement; Bond counts a hit.
- **Left as it is, to be looked at:** the HP of a blueprint that round away; 2 announced damage is 1 on a Copy and nothing on a Statue; Gather with both upgrades; Pack Leader and the masteries of Flora; the Bolt aims at a Statue from anywhere; Stillness with Hush holds Break.

Chosen before:

- **The Statue in the Element branch:** which Element raises which two numbers (Fire, Thunder: Vanguard, Quick Call · Wood, Wind: Vanguard, Third Copy · Earth, Metal: Firm Stone, Third Copy · Water, Shadow: Firm Stone, Quick Call); the three masteries open to every Element; names. With Loose Plinth a swap and a Current do not move the Statue; Lasting Copies are still pushed and still strike.
- **Numbers of the traits:** Retaliation 2 damage, Far Call within 2 steps. Bodyguard takes the first own Copy beside the Statue of north, west, south, east; Chosen Call is set by tapping the own Statue, the AI does not set it.
- **Elements and nodes:** Wind Blade pushes 2; Gather is the second skill of Wood; Needle Rain deals 6; the Maw and Firestorm pull 1; every Vitality node gives 3 HP; Weight gives 2. Two hits: the Maw, and Thunderstrike by its last upgrade.
- **Setting and board:** on a tie in Tempo side two sets first; a Plain square inside the outermost ring; 6 Blocks and 4 Currents on 7 × 7, 2 and 2 on 5 × 5.
- **Damage:** Steadfast and Evasive take 1 off; the falling edge takes everything, guarded or not; both sides without a Statue is a draw.
- **The tamer in the battle:** which nine skills stayed; a tamer skill acts on Copies only; the Bolt is an announced attack; Guard does not hold a Statue; skills opened per stage are 2 : 3 : 3 : 1.
- **Catching is gone from the battle;** [vision.md](../../../vision.md) still names it among the tamer skills. How a monster is caught waits for the overworld (T67).
- **Content filled in:** the passives Braced, Aloft, Thorned Grasp, Bodiless; three masteries for every Kin; Swarm Out.
- **The shapes:** their names; Wail took the Circle, Slam the Hammer, Slash the Claws; Around runs 4 around → 2 in all 4 directions → every square within 2 steps.
- **The AI:** its weights.

## To do

Nothing before the user has played or decided.

**Done when:** the battle has a progression on two paths and content built for it, and the user has played it.
