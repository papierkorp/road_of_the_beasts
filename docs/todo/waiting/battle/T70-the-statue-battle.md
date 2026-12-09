# T70 · The Statue Battle

**Decided:** the statue battle replaces the battle; the progression of a monster gets two paths, the Statue and the Copies. Its rules so far: only announced attacks hit a Statue; a board without sides; Statues set by hand, the slowest first; a Copy comes beside its Statue; a push moves the whole row; the edge falls; when a Statue falls its Copies stay and no more come; as many pulls as pushes; a tie in Tempo goes to side one; 2 to 4 rounds are right and one against one may be shorter; a higher stage shall win clearly. Of the old battle passives (reworked) and tamer skills stay, auras go. The order: Copies with HP are tried first, then the old battle is taken out ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** the battle as [godot/README.md](../../../../godot/README.md#the-statue-battle-a-test) describes it, beside the old one: two menu entries, switches in the setup, a rule sheet, an AI. Copies with HP as a switch. Measured with the AI only, [S057](../../../simulation_log.md) to [S061](../../../simulation_log.md): three against three takes 3.7 to 4.0 rounds with one hit and 4.3 to 4.6 with small HP; the first Statue falls in round 2; with equal teams at Qi Gathering the side that acts first wins 2 battles of 3 with one hit and 57 % with small HP; Immortal wins 78 % against Qi Gathering with one hit and 96 % with small HP; three against one is lost by the one. Nobody has played it.
**Waiting for:** play by the user, with “Copies: HP, small numbers” and with one hit.
**Sources:** [battle.md](../../../battle.md), T66, T68.

## For the user to decide

After playing:

- The numbers of Copies with HP (working values: a third of the HP of the monster, half the damage of an announced attack).
- Is it a race of who announces first, as the AI plays it, or can a person answer an announced attack on a Statue? Statues that stand 2 or 3 hits were not measured.
- Whether a Statue can always be pushed and pulled 1 square.
- Do Copies come back too fast or too slowly?
- What makes three against one stand.
- The two paths of the progression: what the Statue path holds (Copies at the start, rounds to the next, Copies at one time, hits) and what the Copy path (skills, Tempo, AP; HP and damage if Copies have HP), and where each hangs (Kin, Element, the monster).
- An upgrade by which the Copies of a fallen Statue stay for good and cannot be felled (idea of the user).
- The shapes: a fixed set with names and ladders (draft of the agent: 12 shapes in four families of three), and how many upgrades a skill keeps.
- The tamer in the new battle: which of its skills and passives make sense with Statues and Copies.
- A void to push into: wanted or not.

## To confirm (chosen without the user)

- **The values of the menu entries:** 2 Copies at one time, 1 at the start, a new one after 2 rounds, a Statue stands 1 hit and cannot be moved, a Copy has HP in small numbers (one hit is a switch in the setup). The setup sets them for all monsters at once; they are not yet stats or nodes of a monster.
- **Setting:** on a tie in Tempo side two sets first, then the later slot; a Statue stands on a Plain square inside the outermost ring; the AI sets one far from the enemy's. A Copy that finds no square beside its Statue stays due and is tried at the start of every round.
- **The board:** 6 Blocks and 4 Currents on 7 × 7, 2 and 2 on 5 × 5, anywhere, the outermost ring too; 5 × 5 for one against one.
- **Copies with HP as tried:** the two sizes; Steadfast and Evasive take 1 off; every skill with damage hurts Copies, whatever its kind; nothing heals but what healed before.
- **A Statue that can be moved is heavy:** 1 square per action, in a row or alone; a swap moves it too, and a Current carries it on.
- **The row:** a pull moves none; a Block ends it and is not moved by it; a rush moves a row too.
- **Which skills pull now:** Squall, Tidal Wave, Thrash, Wingbeat, Landslide and Boulder were turned from a push; Jolt and Needle Rain got a pull of 1. Counted are strikes and announced attacks (13 and 13); the five rushes and Dive push and are not counted.
- **The look:** a Statue on a square plinth with a slab in the colour of its side, its name in capitals, a diamond per hit.
- **A hit is a hit, whoever stands there:** an announced attack fells Copies and Statues of its own side too.
- **Left out so far:** tamers, passives that do nothing here, Harm Ground and Springs with the skills that lay them. A monster without an announced attack takes that of its Element. Sprites stay, without an aura.

## To do

In this order; the first step that needs the user is the play named above.

1. Agent, after the user's choice on HP: take the old battle out of the build and the tests (auras, the Tree of Life, Wardens, damage for a collision, Harm Ground, Springs), make the statue battle the battle, write [battle.md](../../../battle.md) anew.
2. Agent, with the user: the shapes with names and ladders.
3. Agent, with the user: the progression on two paths, [monsters.md](../../../monsters.md) anew; passives reworked.
4. Agent, with the user: the tamer in the new battle ([tamer.md](../../../tamer.md), T68).
5. Agent: content anew, then measured: stages against each other, three against one.

**Done when:** the statue battle is the only battle of the build and of the rule files, with a progression on two paths.
