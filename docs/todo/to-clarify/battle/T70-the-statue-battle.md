# T70 · The Statue Battle

**Decided:** the battle of Statues and Copies is the battle ([battle.md](../../../battle.md)); Copies have HP; a Statue is never moved; a skill hits the own side too; no healing; no Sprites; the tamer came along in the cut; twelve shapes in four families with names, the block of 3 × 3 for every skill, up to three upgrades; a higher stage shall win clearly; 2 to 4 rounds are right and one against one may be shorter. The steps of the rebuild: the cut, then the shapes, then the progression on two paths (Statue, Copies), then content anew and measured ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** the cut: one battle in build, tests, data and rule files ([godot/README.md](../../../../godot/README.md#the-battle-in-the-code)), with tamers; checked by rule tests, battles played through the screen by a script and a screenshot. Measured before the cut with the AI only, without tamers ([S057](../../../simulation_log.md) to [S061](../../../simulation_log.md)): three against three takes 4.3 to 4.6 rounds with Copies with HP, the first Statue falls in round 2, the side that acts first wins 57 % at Qi Gathering, Immortal wins 96 % against Qi Gathering, three against one is lost by the one. Nothing was measured since the cut. The user played the test once and chose HP.
**Waiting for:** play by the user after the shapes (see “After playing”).
**Replaces:** T66, T68.
**Sources:** [battle.md](../../../battle.md), [monsters.md](../../../monsters.md), [tamer.md](../../../tamer.md).

## For the user to decide

Today, the progression (the questions stand in [temp_todo.md](../../../temp_todo.md)):

- The two paths: what the Statue path holds (Copies at the start, rounds to the next, Copies at one time, hits, perhaps a Statue that can be moved) and what the Copy path (skills, Tempo, AP, HP and damage), and where each hangs (Kin, Element, the monster).
- An upgrade by which the Copies of a fallen Statue stay for good and cannot be felled (idea of the user).
- Which passives the Kins get in place of those that went.

After playing:

- The numbers of Copies with HP (a third of the HP of the monster, half the damage of an announced attack).
- Is it a race of who announces first, or can a person answer an announced attack on a Statue? Statues that stand 2 or 3 hits were not measured.
- Do Copies come back too fast or too slowly? What makes three against one stand?
- The tamer: which skills, upgrades and passives stay, and are 12 points right for them?
- A void to push into: wanted or not.

## To confirm (chosen without the user)

- **What every monster gives its Statue:** 2 Copies at one time, 1 at the start, a new one after 2 rounds, 1 hit; set in the setup for all monsters at once, not yet stats or nodes.
- **Setting:** on a tie in Tempo side two sets first, then the later slot; a Plain square inside the outermost ring; a Copy that finds no square beside its Statue stays due.
- **The board:** 6 Blocks and 4 Currents on 7 × 7, 2 and 2 on 5 × 5, anywhere; 5 × 5 for one against one only.
- **Damage:** Steadfast and Evasive take 1 off for a Copy; every skill with damage hurts Copies, whatever its kind; the falling edge takes everything, guarded or not; both sides without a Statue is a draw.
- **The row:** a pull moves none; a Block ends it and is not moved by it; a rush moves a row too.
- **The tamer in the battle:** which nine skills stayed; Mend, Springwater, Thorn Field, Second Wind, the Seal, Placement, the Reserve, the passives of the tree, Hard Landing and the Bolt that leaves Harm Ground went. A tamer skill acts on Copies only; the Bolt is an announced attack (half damage to Copies, a hit to a Statue, the own too); Guard does not hold a Statue; Bond counts a fallen Statue; skills opened per stage are 2 : 3 : 3 : 1.
- **Catching is gone from the battle** with the Seal and the wild monsters; [vision.md](../../../vision.md) still names catching among the tamer skills. How a monster is caught waits for the overworld (T67).
- **Holes in the content:** Scaled, Winged, Flora and Spirit have no passive; Flora has no mastery and the other Kins one to three; Wood and Swarm have one skill; Gather, Second Wind and some others have fewer than three upgrades; Thornback has no mastery. They are filled when the progression is rebuilt.
- **Pictures deleted:** Harm Ground, Spring, Seal and the Wardens but the thornbush (a body of the Flora Kin).
- **The shapes:** their names (Jab, Lance, Pike; Sweep, Swath, Flood; Shot, Volley, Cross; Ring, Star, Burst). Around runs 4 around → 2 in all 4 directions → every square within 2 steps, not over “the 8 around” as asked: so every step holds the one before. Who stands on a diagonal of Star or Burst is struck and not moved, since nothing moves diagonally. The picture of a shape shows on the card once its skill is picked. Skills that grew from the square ahead to the 3 ahead now grow to a line of 2; where a ladder ended, an upgrade was turned into push or damage or dropped.
- **Which skills pull:** Squall, Tidal Wave, Thrash, Wingbeat, Landslide and Boulder were turned from a push; Jolt and Needle Rain got a pull of 1.
- **The AI:** its weights; it keeps no Copy back as a guard, lays no terrain with tamer skills and does not use Quick Hand.

## To do

1. Agent, with the user: the progression on two paths, [monsters.md](../../../monsters.md) anew; passives reworked.
2. Agent: content anew, then measured: stages against each other, three against one.

**Done when:** the battle has a progression on two paths and content built for it, and the user has played it.
