# Battle Rules

**Announce and push:** turn-based, deterministic, nothing hidden.

- **Status:** [built](../../godot/README.md). Decided: announce and push (§1), Statues as ghosts (§2), three against three on 7 × 7, the loss with the last Statue (§4), Movement new in every turn (§3), no healing, auras or traps (§5). All else: working values (T123).

## 1. The Idea

- **Each monster has a Statue with Power.** Who loses the last one loses the battle (§4).
- **Two ways to fell a Statue:** announce attacks on it, or fell its Copies and follow up with a Strike. Both take its Power.
- **A push or Strike acts at once.** An announced attack acts at the start of its Copy's next turn: others can leave, or push the attacker or someone into its squares.

## 2. Statue and Copies

A Statue has one Copy. Split and a few masteries allow a second. For Split the Statue needs the Power to survive the loss of the first Copy.

**The Statue:**

- **It is a ghost:** one Copy at a time, own or enemy, may stand on it. An announced attack strikes both. Steps, pushes, pulls, Flows and leaps go onto and over it. A rush or shot at once passes over a Statue it cannot strike. No Block or Flow is laid under a Statue, and a Flow vanishes where one comes to stand.
- It has no turn. Only masteries let its own side push or pull it, one square per action ([monsters.md §5](monsters.md#5-the-statue)).
- **It has Power,** and at 0 it falls:

| What happens | Power it loses |
|---|---|
| An announced attack strikes it | what its card says, 1 or more |
| A Strike hits it while it is **exposed** (marked !): no living Copy of its own | exactly 1 |
| One of its own Copies falls | 1; the Copies that came of a Split cost none, the Copy that splits does |

- Simultaneous hits check protection together; a rush going on past a fallen Copy checks anew.
- Nothing else takes its Power; the falling edge fells it at once.
- **It calls its Copy** after placement. One fallen in round 3 returns in round 5.
- **When it falls, its Copies vanish** and their attacks lapse. A fallen Statue never calls replacements.
- **Starting Power** is 1 for a new monster, so its Statue falls with its first Copy, and increases with growth ([monsters.md §6](monsters.md#6-growth)).

**A Copy** is the monster as it fights: its skills, its passives and four stats.

| Stat | What it does |
|---|---|
| HP | 2 before growth. At 0 the Copy falls and leaves the board |
| AP | 2 at first: what a turn may spend on steps and skills |
| Movement | 1 at first: free steps, new in every turn ([§3](#3-round-and-turn)) |
| Speed | 1 to 100, of the species, changed by [upgrades](monsters.md#4-pools-and-shapes): the higher acts earlier ([§3](#3-round-and-turn)) |

- **A Copy comes on its Statue,** if a Copy stands there on the first free square north, west, south, east of it. If all are taken, it tries again each round.
- When one is due the Statue calls all its missing Copies.

**Placement:** before round 1, set Statues one at a time on free Plain squares, including the edge. Lowest Speed first, ties side two first, then later slot first. Then each Statue calls its Copies.

## 3. Round and Turn

- **A round:** each living Copy acts once, highest Speed first. Ties: side one, then team order, then earlier Copy.
- **Speed changes** of up to ±20 apply next round only.
- **An extra turn** (by a trait) comes at the end of the round, after every Copy has had its own. **Nothing is announced in it:** nobody could answer the attack.
- **Round start:** the edge may fall, then due Copies come.
- **The start of a turn, in this order:** a Flow under it carries it · its announced attack acts, from where it now stands · a Bolt of its tamer strikes ([tamer.md](tamer.md)) · it gets its AP and its Movement.
- **In a turn,** in any order and as often as the AP allow:
  - **Step:** onto a free neighbouring square, paid with **1 Movement while the Copy has any left, then with 1 AP.**
  - **Skill:** the AP on its card; each card once per turn, if it does not say otherwise; several Strikes too.
  - **End the turn.** AP and Movement left over are lost; Movement given outside its own turn counts in its next one.
- **Four directions only,** for steps, skills, pushes and pulls.

## 4. The Board

**Three monsters a side are the main battle,** on 7 × 7 squares; only one against one takes 5 × 5. The board has no sides. Plain or Flow can hold one Block or Copy; a Statue stands on Plain and shares its square with a Copy.

| Terrain | What it does |
|---|---|
| Plain | nothing |
| Block | blocks steps and pushes; skills pass over it. **A push or a pull moves it,** always 1 square, if the square behind it is free. What lies under it stays, and Flows carry it on as they carry a Copy. An announced attack breaks every Block in its squares, before anyone is moved |
| Flow | has a direction. **A Copy that enters is carried its way, at once, and from Flow to Flow, until the Flows end or something is in the way,** and stays there. **Each Flow carries it once per action,** so a ring ends. No row moves. A Move ends where a Flow takes it in. A Copy on a Flow at the start of its own turn is carried the same way, before its announced attack acts. Flow Step prevents this only on voluntary steps. A Flow carries no Statue. Announced attacks clear uncovered Flows in their shape, not in light marks, before their effects |

- **What lies on a board** (working values): 3 Blocks and 3 Flows on 7 × 7, 2 and 2 on 5 × 5, each on a random square of its own.

**The edge falls:** at the start of round 6 and every third round after it the outermost ring falls with all on it, Statues too, whatever guards it: 7 × 7 becomes 5 × 5, then 3 × 3, then one square; 5 × 5 becomes 3 × 3, then one square. The ring is marked in the round before.

**Victory:** a side loses with its last Statue. Both sides losing together is a draw.

## 5. Skills

| Word | What it is |
|---|---|
| ▲ Strike | a basic Strike |
| ◆ Surge | a basic Surge |
| ● Skill | every other card, an own announced attack too |
| ○ Passive | what always works, without a card |

[The basic skills, the marks on them](monsters.md#1-a-monster) and the [shapes](monsters.md#4-pools-and-shapes).

| Kind | When it acts | What it does |
|---|---|---|
| **At once** | at once | a push, a pull or damage on everyone in its shape |
| **Announced attack** | at the start of its Copy's next turn | damage and perhaps a push or pull; **announcing it ends the turn** |
| **Rush** | at once | the Copy runs straight up to its range and enters every square on the way; it strikes the first in the way and stops |
| **Terrain** | at once | free Plain squares of its shape become a Block, or a Flow the way the skill faces; or every Flow on the board turns that way |
| **Moving many** | at once | every other Copy on the board, or every own one, the way it faces |
| **Changing place** | at once | with an own Copy or a Block, anywhere |
| **Line, Flows** | at once | enemy Copies in a straight line between its Copy and its Statue or another own Copy; or every enemy Copy on a Flow |
| **Turn** | at once | the announced attack of every Copy in its shape now faces the way this skill faces |
| **Delay** | at once | the announced attack of every enemy in its shape acts a turn later, once; its Copy has a turn meanwhile, but announces nothing |
| **Take over** | at once | the announced attack of the first enemy in its shape is now the user's, facing the way of this skill; ends the turn |
| **Hold** | at once | an enemy Copy in its shape cannot step in its next turn; it can still be moved and use skills. Of three turns at most one is held |
| **Break off** | at once | the announced attack of every enemy in its shape is gone |
| **Self** | at once | for its own Copy, or for every other own Copy: Movement, HP, Thorns or Roots; or two Copies in place of one |
| **As it announces** | at once, as its Copy announces | with an own attack, or as a passive with any: enemy Copies in its squares are pushed, pulled, held, turned or slowed |

**Effects:**

- **Its next attack one size larger:** the next Strike or Surge of this Copy, or its own attack; lost when the Copy falls.
- **Thorns** of a Copy, until its next turn: an enemy Copy that comes beside it, or is moved there, takes their damage, once a turn.
- **Cover:** the next skill that strikes the Copy deals nothing.
- **HP** given to a Copy raise what it has and its most.
- **A free step** after announcing takes the squares along.

**Roots:** nothing moves the Copy until its next turn.

**Damage:**

- **A Strike and an own attack at once** deal 1 to every Copy they strike. Only their upgrades add to it. Only a Strike can take Power at once (§2).
- **All else that hurts at once** deals 1.
- **An announced attack** deals its damage, usually 2 before upgrades, to every Copy in its squares and takes Power from every Statue in them.
- **A light mark,** with some own attacks, is a part of an announced attack that deals 1 damage to a Copy and takes no Power.
- **A skill hits everyone in its squares, the own side too.**
- **Nothing heals,** and there are no auras and no traps.
- **Nothing else hurts,** no push, no ground, but a few passives and masteries do.
- **Stealing:** AP and Movement are missing in the next turn of the struck, AP 1 a turn at most.
- **From elsewhere:** a few skills go out from the own Statue, from Copy and Statue, or from every own Copy; an announced one follows that body and lapses when either falls.
- **The own Copy as the price:** once the skill has acted, its Copy falls, which takes 1 Power as any fall. It needs a Statue with more than that, so not with the starting Power; the card says so.
- **Once a battle** counts for all Copies of a monster together.
- **One size larger** is the next shape of the ladder, for a rush 1 square. Beyond the largest shape an own attack deals 1 more damage, a basic skill gains nothing.

**The announced attack:**

- Its squares show its damage until it acts, arrows the Flows it will leave.
- **It belongs to its Copy, not to the squares:** it keeps its direction, moves with the Copy, whoever moves that, and lapses when it falls.
- Some skills turn it, even if its Copy cannot move, delay it, take it over or break it off.

**Push and pull:**

- A struck Copy moves away from the user, the way the skill faces; a skill that takes the squares around its user pushes outward, and who stands on a diagonal there is struck and not moved. A pull moves toward the user.
- **A push moves a row one square at a time;** if anything stops it, nobody advances that step.
- **A pull moves no row:** what stands between the pulled Copy and the user blocks.
- **What holds a Copy against a push, a pull and a Flow:** for a turn Roots and the upgraded Guard ([tamer.md](tamer.md)); a few passives and masteries.
- **Who takes no damage can always be moved:** while a Copy takes none, from all skills or one kind, only the upgraded Guard holds it.
- **Order inside a skill:** damage first, the fallen leave, then the others move, the one furthest along first.

**Who fells it:** a few masteries strike back at the enemy Copy that fells a Copy of theirs, with any skill, Thorns or Barbs: it takes damage · goes back to its Statue, or the first free square beside it as for calling · goes onto the square of the fallen, if free. A red seal over the HP shows it.

It happens once the skill has ended, in the order of falling, unless who felled is gone too. A held Copy is moved; one that nothing can move stays, but takes the damage. A fall by the edge, a tamer skill or as the price has nobody who felled.

## 6. What Makes a Monster Its Own

See [monsters.md](monsters.md).

## 7. The Tamer

See [tamer.md](tamer.md).

## 8. Opponents

Settings → Battle AI changes how it plans from the next turn, never stats or rules. A turn has one skill on Easy, without tamer, two on Normal, one by the tamer at most, all on Hard; steps are free. **Easy and Normal overlook things,** Easy more, never a win in reach. Hard overlooks nothing and thinks of the answer.
