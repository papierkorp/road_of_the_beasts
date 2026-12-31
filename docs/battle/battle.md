# Battle Rules

**Announce and push:** turn-based, deterministic, nothing hidden.

- **Status:** [built](../../godot/README.md). Decided: announce and push (§1), Statues as ghosts (§2), three against three on 7 × 7 and the loss with the last Statue (§4), Movement new in every turn (§3), no healing, auras or traps (§5). All else are working values pending play (T123).

## 1. The Idea

- **Each monster has a Statue with Power.** A side that loses its last Statue loses the battle (§4).
- **Two ways to fell a Statue:** announce attacks on it, or fell its Copies and follow up with a Kin Strike. Both take its Power and they add up.
- **A push or Strike acts at once.** An announced attack acts at the start of its Copy's next turn. Others can leave, push the attacker or push someone into its squares.

## 2. Statue and Copies

A Statue has one Copy. Split and a few masteries allow a second. Split requires enough Power for the Statue to survive the loss of the original Copy.

**The Statue:**

- **It is a ghost:** one Copy at a time, own or enemy, may stand on it. An announced attack strikes both. Steps, pushes, pulls, Flows and leaps go onto and over it. A rush or shot at once passes over a Statue it cannot strike; an announced rush stops at any. No Block or Flow is laid under a Statue, and a Flow vanishes where one comes to stand.
- It has no turn. Passage swaps a Spirit Copy with its Statue, unless a Copy stands on it. Wandering Pearl lets its side push or pull it one square per action.
- **It has Power,** and at 0 it falls:

| What happens | Power it loses |
|---|---|
| An announced attack strikes it | what its card says, 1 or more |
| A Kin Strike hits it while it is **exposed** (marked !): no living Copy of its own; a swallowed one counts | exactly 1 |
| One of its own Copies falls | 1; the Copies that came of a Split cost none, the Copy that splits does |

- Simultaneous hits check protection together; a rush going on past a fallen Copy checks anew.
- Nothing else takes its Power; the falling edge fells it at once.
- **It calls its Copy** after placement. A Copy fallen in round 3 is normally called again at the start of round 5.
- **When it falls, its Copies vanish** and their attacks lapse. A fallen Statue never calls replacements.
- **Starting Power** is 1 for a new monster and increases with growth ([monsters.md §6](monsters.md#6-growth)). Its Element offers it a trait ([monsters.md §5](monsters.md#5-the-statue)).

**A Copy** is the monster as it fights: its skills, its passives and four stats.

| Stat | What it does |
|---|---|
| HP | 2 before growth. At 0 the Copy falls and leaves the board |
| AP | 2 at first: what a turn may spend on steps and skills |
| Movement | 1 at first: free steps, new in every turn ([§3](#3-round-and-turn)) |
| Speed | 1 to 100, set by the species: the higher acts earlier ([§3](#3-round-and-turn)) |

- **A Copy comes on its Statue,** if a Copy stands there on the first free square north, west, south, east of it. If all are taken, try again at each round start.
- When a replacement is due the Statue calls all its missing Copies together.

**Placement:** before round 1, set Statues one at a time on free Plain squares, including the edge. Lowest Speed first, ties side two first, then later slot first. Then each Statue calls its Copies.

## 3. Round and Turn

- **A round:** each living Copy acts once, highest Speed first. Ties favour side one, then team order, then earlier Copy.
- **Speed changes** of up to ±20 apply next round only.
- **An extra turn** (by a trait) comes at the end of the round, after every Copy has had its own. **Nothing is announced in an extra turn:** its attack would act before anyone could answer it.
- **Round start:** the edge may fall, then due Copies come.
- **The start of a turn, in this order:** a Flow under it carries it · its announced attack acts, from where it now stands · a Bolt of its tamer strikes ([tamer.md](tamer.md)) · it gets its AP and its Movement.
- **In a turn,** in any order and as often as the AP allow:
  - **Step:** onto a free neighbouring square, paid with **1 Movement while the Copy has any left, then with 1 AP.**
  - **Skill:** the AP on its card; each skill once per turn.
  - **End the turn.** AP and Movement left over are lost; Movement given outside its own turn counts in its next one.
- **Four directions only,** for steps, skills, pushes and pulls.

## 4. The Board

**Three monsters a side are the main battle,** on 7 × 7 squares; only one against one takes 5 × 5. The board has no sides. Plain or Flow can hold one Block or Copy; a Statue stands on Plain and shares its square with a Copy.

| Terrain | What it does |
|---|---|
| Plain | nothing |
| Block | blocks steps and pushes; skills pass over it. **A push or a pull moves it,** always 1 square, if the square behind it is free. What lies under it stays, and a Flow carries it 1 square on. An announced attack breaks every Block in its squares, before anyone is moved |
| Flow | has a direction. A Copy that enters is carried 1 square that way, at once; **a Flow carries a Copy once per action.** It carries the Copy alone: no row moves, and a square that is not free keeps the Copy where it is. A Copy still standing on it at the start of its own turn is carried again, before its announced attack acts. Flow Step prevents this only on voluntary steps. A Flow carries no Statue. Announced attacks clear uncovered Flows in their shape, not in light marks, before their effects |

- **What lies on a board** (working values): 3 Blocks and 3 Flows on 7 × 7, 2 and 2 on 5 × 5, each on a square drawn for it alone, anywhere.

**The edge falls:** at the start of round 6 and of every third round after it the outermost ring of the board falls, with all that stands on it, Statues too, whatever guards it: 7 × 7 becomes 5 × 5, then 3 × 3, then one square; 5 × 5 becomes 3 × 3, then one square. The ring is marked in the round before.

**Victory:** a side loses with its last Statue. Both sides losing together is a draw.

## 5. Skills

| Word | What it is |
|---|---|
| ▲ Strike | the attack at once of the Kin, a rush with some |
| ◆ Surge | the announced attack of the Element |
| ● Technique | every other card; one that is announced says so |
| ○ Nature | a signature skill without a card: it always works |

The [shapes](monsters.md#4-pools-and-shapes).

| Kind | When it acts | What it does |
|---|---|---|
| **At once** | at once | a push, a pull or damage on everyone in its shape |
| **Announced attack** | at the start of its Copy's next turn | damage and perhaps a push or pull; **announcing it ends the turn** |
| **Rush** | at once | the Copy runs straight up to its range and enters every square on the way; it strikes the first in the way and stops |
| **Announced rush** | at the start of its Copy's next turn | a rush that strikes hard; it first breaks the Blocks on its way; announcing it ends the turn |
| **Terrain** | at once | Free Plain squares of its shape become a Block, or a Flow that carries the way the skill faces. Some lay a Flow under a Copy too |
| **Moving another** | at once | Throw: the Copy ahead lands behind the user, if that is free · Drive: pushes it square by square and follows · Drag: it comes along on every step of this turn · Usher: the nearest other own Copy goes as far as the way is free |
| **Changing place** | at once | Swap: with the first movable Copy in its shape, or an own Copy anywhere · Join: to a free square beside an own Copy or its Statue · Leap over: the furthest free square in range, over everything |
| **Turn** | at once | the announced attack of every Copy in its shape now faces the way this skill faces |
| **Delay** | at once | the announced attack of every enemy in its shape acts a turn later, once; its Copy has a turn meanwhile, but announces nothing |
| **Take over** | at once | the announced attack of the first enemy in its shape is now the user's, facing the way of this skill; ends the turn |
| **Hold** | at once | an enemy Copy in its shape cannot step in its next turn; it can still be moved and use skills. Of three turns at most one is held |
| **Break off** | at once | the announced attack of the first enemy in its shape is gone |
| **Self** | at once | for its own Copy alone, or for the own Copy ahead: Movement, Speed, HP, Cover, Roots, or something for its next Surge |
| **Giving up** | at once | its own Copy falls for an effect; its Statue replaces it as any other |

**The effects of the Elements:**

- **Rise:** once a Surge with it has acted, the next Surge of its Copy is one size larger than its basic shape. It does not add up, stops at the largest size and is lost when the Copy falls.
- **Thorns:** an enemy Copy that runs or is moved into the squares of the waiting Surge, or beside a Copy with Quills, takes 1 damage, once a turn.
- **Cover:** the next skill that strikes the Copy deals nothing.
- **HP** given to a Copy raise what it has and its most.
- **A free step** after announcing takes the squares along.

**Roots,** of the Kin Flora: nothing moves the Copy until its next turn.

**Damage:**

- **A Strike and an instant signature attack** deal 1 to every Copy they strike. Only their upgrades add to it. Pincer deals half the remaining HP, rounded up, before bonuses. Only a Kin Strike can take Power at once (§2).
- **All else that hurts at once** deals 1; the Techniques of Kins and Elements deal none ([monsters.md §2](monsters.md#2-kins)).
- **An announced attack** deals its damage, usually 2 before upgrades, to every Copy in its squares and takes Power from every Statue in them.
- **A light mark,** with some signature skills, is a part of an announced attack that deals 1 damage to a Copy and takes no Power.
- **A skill hits everyone in its squares, the own side too.**
- **Nothing heals,** and there are no auras and no traps.
- **Nothing else hurts,** no push and no ground, but by a few passives and masteries.
- **Stealing:** AP and Movement are missing in the next turn of who was struck, AP 1 a turn at most.
- **From elsewhere:** a few skills go out from the own Statue or another own Copy; an announced one follows that body and lapses when either falls.
- **Once a battle** counts for all Copies of a monster together.
- **One size larger** is the next shape of the ladder, for a rush 1 square, and where there is no larger shape 1 more damage (not by Rise).

**The announced attack:**

- Its squares are marked on the board with its damage until it acts; arrows show the Flows it will leave.
- **It belongs to its Copy, not to the squares:** it keeps its direction, moves with the Copy, whoever moves that, and lapses when it falls.
- Signature skills and the Void can turn it, even if its Copy cannot move, delay it, take it over or break it off.

**Push and pull:**

- A struck Copy moves away from the user, the way the skill faces; a skill that takes the squares around its user pushes outward, and who stands on a diagonal there is struck and not moved. A pull moves toward the user.
- **A push moves a row one square at a time;** if anything stops it, nobody advances that step.
- **A pull moves no row:** what stands between the pulled Copy and the user blocks.
- **What holds a Copy against a push, a pull and a Flow:** for a turn Roots of the Kin Flora and the upgraded Guard of the tamer ([tamer.md](tamer.md)); a few passives and masteries.
- **Who takes no damage can always be moved:** while a Copy takes none, from all skills or those of one kind, what holds it does not work, but for the upgraded Guard.
- **Order inside a skill:** damage first, the fallen leave, then the others move, the one furthest along first.

## 6. What Makes a Monster Its Own

See [monsters.md](monsters.md).

## 7. The Tamer

See [tamer.md](tamer.md).

## 8. Opponents

Settings → Battle AI changes planning from the next turn, with the same stats and rules. Easy uses one skill a turn and no tamer, Normal two with one by the tamer at most, Hard all; steps are free of these limits. **Easy and Normal overlook things,** Easy more often and by more, but always take a win. Hard overlooks nothing and thinks of the answer.
