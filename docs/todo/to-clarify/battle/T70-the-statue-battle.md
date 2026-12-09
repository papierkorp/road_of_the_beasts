# T70 · The Statue Battle

**Decided:** the battle of Statues and Copies is the battle ([battle.md](../../../battle.md)); Copies have HP; a Statue is never moved; a skill hits the own side too; no healing; no Sprites; the tamer came along in the cut; twelve shapes in four families with names, the block of 3 × 3 for every skill, up to three upgrades; one Statue branch for every monster that shares the rises, reaching 2 Copies at the start, 3 at one time, 1 round, 2 hits, with a mastery of three; a higher stage shall win clearly; 2 to 4 rounds are right and one against one may be shorter. The steps of the rebuild: the cut, then the shapes, then the progression on two paths (Statue, Copies), then content anew and measured ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** the cut: one battle in build, tests, data and rule files ([godot/README.md](../../../../godot/README.md#the-battle-in-the-code)), with tamers; checked by rule tests, battles played through the screen by a script and a screenshot. Measured before the cut with the AI only, without tamers ([S057](../../../simulation_log.md) to [S061](../../../simulation_log.md)): three against three takes 4.3 to 4.6 rounds with Copies with HP, the first Statue falls in round 2, the side that acts first wins 57 % at Qi Gathering, Immortal wins 96 % against Qi Gathering, three against one is lost by the one. After the cut ([S062](../../../simulation_log.md)): every battle ends, equal stages are even with tamers, three against three takes 4.1 to 5.3 rounds, three against one is lost by the one unless it stands two stages higher. The user played the test once and chose HP.
**Replaces:** T66, T68.
**Sources:** [battle.md](../../../battle.md), [monsters.md](../../../monsters.md), [tamer.md](../../../tamer.md).

## For the user to decide

Today (the question stands in [temp_todo.md](../../../temp_todo.md)): whether a Copy that is held back and called on demand is built.

After playing:

- The numbers of Copies with HP (a third of the HP of the monster, half the damage of an announced attack).
- Is it a race of who announces first, or can a person answer an announced attack on a Statue? Statues that stand 2 or 3 hits were not measured.
- Do Copies come back too fast or too slowly? What makes three against one stand?
- The tamer: which skills, upgrades and passives stay, and are 12 points right for them?
- A void to push into: wanted or not.

## To confirm (chosen without the user)

- **The Statue branch:** the names of its nodes and their tiers (Vanguard at Qi Gathering, Third Copy at Foundation, Quick Call and Firm Stone at Core). A Statue with Loose Plinth goes 1 square per action, in a row or alone; a swap and a Current do not move it. Lasting Copies still fall with the edge, are still pushed and still strike. Unbroken Stone makes 3 hits with Firm Stone. The setup no longer sets these values for all monsters; the tool for measuring takes them from the nodes drawn.
- **The Statue traits:** which Kin has which, their numbers (Retaliation 2 damage, Far Call within 2 steps) and that the node opens at Foundation. Heir (Aquatic) stands where the held Copy was thought of. Bodyguard takes any own Copy beside the Statue, the first of north, west, south, east; Chosen Call is set by tapping the own Statue in an own turn and turns north, east, south, west; the AI does not set it. Last Call and Retaliation do not act when the edge takes the Statue.
- **Setting:** on a tie in Tempo side two sets first, then the later slot; a Plain square inside the outermost ring; a Copy that finds no square beside its Statue stays due.
- **The board:** 6 Blocks and 4 Currents on 7 × 7, 2 and 2 on 5 × 5, anywhere; 5 × 5 for one against one only.
- **Damage:** Steadfast and Evasive take 1 off for a Copy; every skill with damage hurts Copies, whatever its kind; the falling edge takes everything, guarded or not; both sides without a Statue is a draw.
- **The row:** a pull moves none; a Block ends it and is not moved by it; a rush moves a row too.
- **The tamer in the battle:** which nine skills stayed; Mend, Springwater, Thorn Field, Second Wind, the Seal, Placement, the Reserve, the passives of the tree, Hard Landing and the Bolt that leaves Harm Ground went. A tamer skill acts on Copies only; the Bolt is an announced attack (half damage to Copies, a hit to a Statue, the own too); Guard does not hold a Statue; Bond counts a fallen Statue; skills opened per stage are 2 : 3 : 3 : 1.
- **Catching is gone from the battle** with the Seal and the wild monsters; [vision.md](../../../vision.md) still names catching among the tamer skills. How a monster is caught waits for the overworld (T67).
- **Content filled in:** the passives Braced (Scaled), Aloft (Winged), Thorned Grasp (Flora), Bodiless (Spirit); Aloft now means “cannot be held”, chosen when the costly step out of an announced attack went; three masteries for every Kin, taken from those that exist; Root Whip (Wood, pulls) and Swarm Out (Swarm, pushes); Spiked Shell for the Thornback. Some skills have fewer than three upgrades.
- **The shapes:** their names (Jab, Lance, Pike; Sweep, Swath, Flood; Shot, Volley, Cross; Ring, Star, Burst; Circle, Hammer, Claws). Wail took the Circle, Slam the Hammer, Slash the Claws, and lost their shape upgrades; Claws never moves anyone. Around runs 4 around → 2 in all 4 directions → every square within 2 steps, not over “the 8 around” as asked: so every step holds the one before. The picture of a shape shows on the card once its skill is picked. Skills that grew from the square ahead to the 3 ahead now grow to a line of 2; where a ladder ended, an upgrade was turned into push or damage or dropped.
- **The AI:** its weights; it keeps no Copy back as a guard, lays no terrain with tamer skills and does not use Quick Hand.

## To do

Nothing before the user has played or decided.

**Done when:** the battle has a progression on two paths and content built for it, and the user has played it.
