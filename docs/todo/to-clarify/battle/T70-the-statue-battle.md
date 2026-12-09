# T70 · The Statue Battle

**Decided:** the battle of Statues and Copies is the battle ([battle.md](../../../battle.md)); Copies have HP; a Statue is never moved; a skill hits the own side too; no healing; no Sprites; the tamer came along in the cut; twelve shapes in four families with names, the block of 3 × 3 for every skill, up to three upgrades; the Statue stands in the Element branch and shares the rises with the Copies; a higher stage shall win clearly; 2 to 4 rounds are right; one against one is the main battle and three against three the exception. The steps of the rebuild: the cut, then the shapes, then the progression on two paths (Statue, Copies), then content anew and measured ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** the cut: one battle in build, tests, data and rule files ([godot/README.md](../../../../godot/README.md#the-battle-in-the-code)), with tamers; checked by rule tests, battles played through the screen by a script and a screenshot. Measured with the AI only, after the cut ([S062](../../../simulation_log.md)): every battle ends, equal stages are even with tamers, three against three takes 4.1 to 5.3 rounds, three against one is lost by the one unless it stands two stages higher. The user played the test once and chose HP.
**Replaces:** T66, T68.
**Sources:** [battle.md](../../../battle.md), [monsters.md](../../../monsters.md), [tamer.md](../../../tamer.md).

## For the user to decide

Today (the question stands in [temp_todo.md](../../../temp_todo.md)): whether a Copy that is held back and called on demand is built.

After playing:

- The numbers of Copies with HP (a third of the HP of the monster, half the damage of an announced attack).
- Whether one against one on 5 × 5 holds as the main battle: it is short (more than half of the AI's battles end before round 3).
- Do Copies come back too fast or too slowly? What makes three against one stand?
- The tamer: which skills, upgrades and passives stay, and are 12 points right for them?
- A void to push into: wanted or not.
- Is an Element without Vanguard or without Firm Stone clearly weaker?

## To confirm (chosen without the user)

- **The Statue in the Element branch:** which Element raises which two numbers (Fire, Thunder: Vanguard, Quick Call · Wood, Wind: Vanguard, Third Copy · Earth, Metal: Firm Stone, Third Copy · Water, Shadow: Firm Stone, Quick Call), so no monster has both Vanguard and Firm Stone; the three masteries open to every Element; names and tiers. With Loose Plinth a swap and a Current still do not move the Statue; Lasting Copies are still pushed and still strike.
- **The Statue traits:** which Element has which (Fire Retaliation, Water Heir, Wood Last Call, Earth Splinter, Metal Bodyguard, Wind Far Call, Shadow Chosen Call, Thunder Fresh Call), their numbers (Retaliation 2 damage, Far Call within 2 steps). Bodyguard takes the first own Copy beside the Statue of north, west, south, east; Chosen Call is set by tapping the own Statue in an own turn, the AI does not set it. Last Call and Retaliation do not act when the edge takes the Statue.
- **Elements mended:** Wind Blade pushes 2; Gather is the second skill of Wood and shut for it in the pool, Root Whip is gone; Needle Rain deals 6; the Maw and Firestorm pull 1, so pulls and pushes stay even (15 each).
- **Nodes mended:** every Vitality node gives 3 HP, 1 HP of a Copy (a Bulwark reaches 15, was 11); Weight gives 2 announced damage. An upgrade of 2 announced damage is 1 on a Copy and nothing on a Statue: left as it is.
- **Two hits:** the Maw deals them, and Thunderstrike by its last upgrade (Core).
- **Setting:** on a tie in Tempo side two sets first, then the later slot; a Plain square inside the outermost ring; a Copy that finds no square beside its Statue stays due.
- **The board:** 6 Blocks and 4 Currents on 7 × 7, 2 and 2 on 5 × 5, anywhere; 5 × 5 for one against one only.
- **Damage:** Steadfast and Evasive take 1 off for a Copy; every skill with damage hurts Copies, whatever its kind; the falling edge takes everything, guarded or not; both sides without a Statue is a draw.
- **The tamer in the battle:** which nine skills stayed; Mend, Springwater, Thorn Field, Second Wind, the Seal, Placement, the Reserve, the passives of the tree, Hard Landing and the Bolt that leaves Harm Ground went. A tamer skill acts on Copies only; the Bolt is an announced attack (half damage to Copies, a hit to a Statue, the own too); Guard does not hold a Statue; Bond counts a fallen Statue; skills opened per stage are 2 : 3 : 3 : 1.
- **Catching is gone from the battle** with the Seal and the wild monsters; [vision.md](../../../vision.md) still names catching among the tamer skills. How a monster is caught waits for the overworld (T67).
- **Content filled in:** the passives Braced (Scaled), Aloft (Winged), Thorned Grasp (Flora), Bodiless (Spirit); Aloft now means “cannot be held”, chosen when the costly step out of an announced attack went; three masteries for every Kin, taken from those that exist; Swarm Out (Swarm, pushes); Spiked Shell for the Thornback.
- **The shapes:** their names (Jab, Lance, Pike; Sweep, Swath, Flood; Shot, Volley, Cross; Ring, Star, Burst; Circle, Hammer, Claws). Wail took the Circle, Slam the Hammer, Slash the Claws, and lost their shape upgrades; Claws never moves anyone. Around runs 4 around → 2 in all 4 directions → every square within 2 steps, not over “the 8 around” as asked: so every step holds the one before. The picture of a shape shows on the card once its skill is picked. Skills that grew from the square ahead to the 3 ahead now grow to a line of 2; where a ladder ended, an upgrade was turned into push or damage or dropped.
- **The AI:** its weights.

## To do

Nothing before the user has played or decided.

**Done when:** the battle has a progression on two paths and content built for it, and the user has played it.
