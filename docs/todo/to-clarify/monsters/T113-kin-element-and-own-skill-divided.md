# T113 · Kin, Element and Own Skill, Divided Anew

**Decided:** the aim (2 to 4 rounds, both sides can react); Kin is position, Element the announced attack; damage at once belongs to own skills; a family of shapes for each Element; what each announced attack does besides; Swarm gives up a Copy; the special branch holds own skills alone; Copy and Statue change places ([decisions.md](../../../decisions.md), Battle).
**Built/Measured:** nothing; the game and the rule files hold the state before it. No building and no measuring until the user says so.
**Prerequisites:** —
**Sources:** [battle.md](../../../battle/battle.md), [monsters.md](../../../battle/monsters.md), S073 to S075. The Void is left out.

## The Draft

**An attack asks, a Kin answers.** Test for an Element: what makes its attack hard to answer, seen as it is announced. Test for a Kin: what is its plan with who stands where.

| Element | Family | Its announced attack besides |
|---|---|---|
| Fire | Broad | a glow on the squares of the next step of its shape: 1 damage to Copies, none to a Statue (only to be tried) |
| Metal | Broad | who runs or is moved into its squares takes 1 |
| Water | Ahead | leaves Flows; arrows in the marks show their way |
| Wood | Ahead | as it announces, the Copy gets 1 HP and keeps it, 3 at most |
| Wind | Far | begins at the second or the third square, as it chooses |
| Thunder | Far | a second square of its choice, 2 squares from its shape at most: 1 damage to Copies, none to a Statue (only to be tried) |
| Earth | Around | lays 1 Block on a side of its Copy, as it chooses; 2 by an upgrade |
| Shadow | Around | turns one waiting attack of an enemy in its squares as it announces |

**A light mark** means: 1 damage to Copies, no hit to a Statue; Fire and Thunder share it.

**Own skills are of four kinds:** hunter of Statues · hunter of Copies (damage at once) · body (a leap in a stat) · trick (a passive, or two things in one). In the special branch of others they are weaker: no upgrades, no mastery, a smaller leap in a stat.

Ideas of the user for them: no damage to a Copy in round 1; breaking off the own attack; giving up a Copy for 1 damage around, or for 1 HP to every other own Copy.

## For the user to decide

1. **Damage at once from the start?** Draft: yes for the hunters of Copies, 1 damage to one target close by; 2 damage or more squares from the second stage; in the special branch from Core, where it opens.
2. **Two skills of position and one that fits the Kin?** An idea of the user; draft: yes, the third is the special one. The same around the Copy is an upgrade, no skill of its own (Snare, Shove, Claw Grip). The table is a draft; decided are the second of Swarm and the third of Aquatic:

| Kin | First | Second | Third, its special one |
|---|---|---|---|
| Scaled | Ram: pushes 1 | Charge: runs and pushes 2; upgrade: runs on through | Shed: steps 1 and leaves its skin behind as a Block |
| Winged | Gust: pushes 1 from 2 squares away | Vault: jumps over others | Swoop: runs, pushes 1 and is back |
| Stone | Shove: pushes 2 | Toss: throws who is ahead behind itself | Stand: cannot be moved until its next turn (an exception to “nothing makes a Copy stand”) |
| Flora | Snare: holds | Thrash: pulls the 3 ahead | Runner: its next skill goes out from its Statue or another own Copy |
| Spirit | Shift: changes places | Recall: back to its mark | Copy and Statue change places |
| Swarm | gives up a Copy, pushes all around 1 | a Copy goes beside any other own Copy | Split: gives up a Copy for two with 1 HP and no Movement (idea of the user); they act from the next round, and do not split again |
| Beast | Maul: pushes 1 and follows | Pounce: jumps to a square and pushes all around it 1 (idea of the user) | Drive: pushes on and on and follows |
| Aquatic | Claw Grip: pulls | Current: lays a Flow, under a Copy too (idea of the user) | Drag: takes hold of someone and takes them along on its next steps; needs a new passive |

3. **A Flow carries before the announced attack acts?** Today the attack acts first and the Flow carries after it ([battle.md §3](../../../battle/battle.md#3-round-and-turn)). Draft: the Flow first, so that a Flow under an attacker moves its attack; the answer to it is a Block or a Copy in the way.
4. The two other skills of each Element: today many deal damage at once (Spark, Slash, Jolt); draft: they serve announced attacks (stronger, turned, safer).

Later: how many of the 128 own skills are of which kind (draft: 32 each); what becomes of the skills and traits that no longer fit; prices of HP; whether battles still go beyond 4 rounds.

**Done when:** Kins, Elements and own skills are defined, built as working values, and the rule files say so.
