# Battle Rules

**Announce and push:** turn-based, deterministic, nothing hidden.

- **This file owns** the rules of the battle: Statues and Copies, round and turn, board, skills. The monsters: [monsters.md](monsters.md). The tamer: [tamer.md](tamer.md).
- **Status:** built ([godot/README.md](../../godot/README.md)); all of it working values that can change until played (T70, T114).

## 1. The Idea

- **Every monster has a Statue, and a side has lost when its last Statue has fallen.** A Statue stands still and calls Copies of its monster; the Copies fight.
- **A push acts at once; what fells a Statue is announced.** An announced attack acts at the start of its Copy's next turn: the others can answer it, by leaving, by pushing the attacker, by pushing someone into its squares.
- **Skills alone hurt.** A Copy loses HP to every skill; a Statue takes a hit from an announced attack and from nothing else. Only the falling edge takes everything ([§4](#4-the-board)).
- **Few stats, small numbers:** everything can be counted in the head.
- **Two moments, no others:** when you do it · at the start of a Copy's turn.

## 2. Statue and Copies

A monster ([monsters.md](monsters.md)) does not stand on the board itself: it gives its side a Statue and the Statue its Copies.

**The Statue:**

- It has no turn and no HP and is **never moved:** a push, a pull and a Flow leave it where it stands. Only its own side can: by the path of the Plinth, its tamer's Nudge too ([monsters.md §5](monsters.md#5-the-statue)), and by Passage, with which a Copy of a Spirit changes places with it.
- **It stands a number of hits.** An announced attack deals one hit, whatever its damage, and a few rare ones deal two; the last hit fells it. Nothing else hurts it but the falling edge.
- **It calls Copies:** so many at the start, and after so many rounds every Copy it misses, up to so many at one time.
- **When it falls, its Copies stay and no more come.**
- **What a monster gives its Statue** is raised by its Element, which also gives the Statue a trait that changes one of these rules ([monsters.md §5](monsters.md#5-the-statue)).

| What a monster gives its Statue at first (working values, the same for every monster) | Value |
|---|---|
| Announced attacks the Statue stands | 1 |
| Copies at one time | 2 |
| Copies at the start | 1 |
| Rounds until the missing Copies come | 2 |

**A Copy** is the monster as it fights: its skills, its passives and four stats.

| Stat | What it does |
|---|---|
| HP | at 0 the Copy falls and leaves the board. A Copy has the HP of its monster |
| AP | 2 at first, more by the stat branch ([monsters.md §6](monsters.md#6-growth)): what a turn may spend on steps and skills |
| Movement | a store of free steps for the battle ([§3](#3-round-and-turn)) |
| Speed | the higher acts earlier ([§3](#3-round-and-turn)) |

- **A Copy comes at the start of a round, beside its Statue:** on the first free square of north, west, south, east. While none of the four is free, no Copy comes; it stays due and is tried at the start of every round.
- **A Copy that falls is replaced:** the set number of rounds later its Statue calls every Copy it misses by then, all at the same start of a round.

**Setting the Statues:** before round 1 the sides set their Statues by hand, one at a time, on any free Plain square, the edge too. The Statue of the monster with the lowest Speed is set first, that of the highest last: who sets later has seen more. On a tie side two sets first, then the later slot. After the last Statue every Statue calls the Copies it starts with.

## 3. Round and Turn

- **A round:** every living Copy has one turn, in the order of Speed, the highest first. **On a tie side one goes first,** in every round; inside a side, the Copy of the earlier monster, then the earlier Copy.
- **Speed changed by a skill** counts in the next round alone, 20 up or down at most. **Hastened, an announced attack may act before the other side has another turn;** AP pay for it.
- **An extra turn** (by a trait) comes at the end of the round, after every Copy has had its own. **Nothing is announced in an extra turn:** its attack would act before anyone could answer it.
- **The start of a round, in this order:** the edge may fall ([§4](#4-the-board)) · due Copies come.
- **The start of a turn, in this order:** a Flow under it carries it · its announced attack acts, from where it now stands · a Bolt of its tamer strikes ([tamer.md](tamer.md)) · it gets its AP.
- **In a turn,** in any order and as often as the AP allow:
  - **Step:** onto a free neighbouring square, paid with **1 Movement while the Copy has any left, then with 1 AP.**
  - **Skill:** the AP on its card; each skill once per turn.
  - **End the turn.** AP left over are lost.
- **Four directions only,** for steps, skills, pushes and pulls.

## 4. The Board

**Three monsters a side are the main battle,** on 7 × 7 squares; only one against one takes 5 × 5. The board has **no sides.** A square has **one terrain** and at most **one occupant**: a Statue or a Copy. Announced attacks are not part of the square: they belong to their Copy.

| Terrain | What it does |
|---|---|
| Plain | nothing |
| Block | blocks steps and pushes; skills pass over it. **A push or a pull moves it,** always 1 square, if the square behind it is free. What lies under it stays, and a Flow carries it 1 square on. An announced attack breaks every Block in its squares, before anyone is moved |
| Flow | has a direction. A Copy that enters is carried 1 square that way, at once; **a Flow carries a Copy once per action.** It carries the Copy alone: no row moves, and a square that is not free keeps the Copy where it is. A Copy still standing on it at the start of its own turn is carried again, before its announced attack acts. A Flow carries no Statue |

- **What lies on a board** (working values): 6 Blocks and 4 Flows on 7 × 7, 2 and 2 on 5 × 5, each on a square drawn for it alone, anywhere.

**The edge falls:** at the start of round 6 and of every third round after it the outermost ring of the board falls, with all that stands on it, Statues too, whatever guards it: 7 × 7 becomes 5 × 5, then 3 × 3, then one square; 5 × 5 becomes 3 × 3, then one square. The ring is marked in the round before. The new edge blocks like the old one. When the last Statues of both sides fall together, it is a draw.

## 5. Skills

A skill faces one of the four directions and takes the squares of its shape ([monsters.md §4](monsters.md#4-the-rule-of-the-branches)). It is read by three marks: **when** it acts, **what** it does and **where** (near, far, around).

| Kind | When it acts | What it does |
|---|---|---|
| **Strike** | at once | a push or a pull on everyone in its shape, or damage, or both |
| **Announced attack** | at the start of its Copy's next turn | damage and perhaps a push or pull; **announcing it ends the turn** |
| **Rush** | at once | the Copy runs straight up to its range and enters every square on the way; the first in the way is struck and pushed, and the rush stops |
| **Announced rush** | at the start of its Copy's next turn | a rush that strikes hard; as every announced attack it first breaks the Blocks on its way; announcing it ends the turn |
| **Terrain** | at once | Free Plain squares of its shape become a Block, or a Flow that carries the way the skill faces. Some lay a Flow under a Copy too |
| **Throw** | at once | the Copy ahead lands on the square behind the user, if that is free |
| **Drive** | at once | pushes the Copy ahead square by square and follows it |
| **Drag** | at once | takes hold of the Copy ahead: it comes along on every step of this turn |
| **Join** | at once | the Copy goes to a free square beside another own Copy or its own Statue |
| **Swap** | at once | changes places with the first Copy in its shape, or with its own Statue |
| **Leap over** | at once | the Copy lands on the furthest free square within its range, over everything |
| **Turn** | at once | the announced attack of every Copy in its shape now faces the way this skill faces; an ally's too |
| **Delay** | at once | the announced attack of every enemy in its shape acts a turn later, once; its Copy has its turn meanwhile, but announces nothing more |
| **Take over** | at once | the announced attack of the first enemy in its shape is now that of the user, announced the way this skill faces; ends the turn |
| **Hold** | at once | an enemy Copy in its shape cannot step in its next turn; it can still be pushed, pulled and use skills. After that turn nothing can hold it again until its turn after has begun: of three turns at most one is held |
| **Break off** | at once | the announced attack of the first enemy in its shape is gone |
| **Self** | at once | for its own Copy alone: AP, Movement or Speed, cover against the next blow, a stand nothing moves, or something for the next attack of its Element |
| **Giving up** | at once | its own Copy falls for an effect; its Statue replaces it as any other |

**Damage:**

- **A skill that acts at once** deals its damage to every Copy it strikes and nothing to a Statue. No Kin and no Element has such damage; a few own skills do ([monsters.md §1](monsters.md#1-a-monster)).
- **An announced attack** deals its damage to every Copy in its squares and **one hit to every Statue** in them. Many do one thing besides.
- **A light mark** is a part of an announced attack that deals 1 damage to a Copy and no hit to a Statue.
- **A skill hits everyone in its squares, the own side too.**
- **Nothing else hurts,** no push and no ground, but by a few passives and masteries.
- **Stealing:** AP are missing in the next turn of who was struck, 1 a turn at most; Movement is taken only from who has some left.
- **From elsewhere:** a few skills go out from the own Statue or another own Copy; an announced one follows that body and lapses when it or its own Copy falls.
- **Once a battle** counts for all Copies of a monster together.
- **One step wider** is the next shape of the ladder, for a rush 1 square, and where there is no wider shape 1 more damage.

**The announced attack:**

- Its squares are marked on the board with its damage until it acts, where it will act once a Flow has carried its Copy; arrows show the Flows it will leave.
- **It belongs to its Copy, not to the squares:** it keeps its direction and moves with the Copy. Whoever pushes the Copy moves the attack.
- It lapses when its Copy falls.
- It can be turned or broken off; the Void ([monsters.md §2](monsters.md#2-kins)) has ways of its own.

**Push and pull:**

- A struck Copy moves away from the user, the way the skill faces; a skill that takes the squares around its user pushes outward, and who stands on a diagonal there is struck and not moved. A pull moves toward the user.
- **A push moves the whole row:** what stands in the way is pushed on, and what stands behind it too, square by square. The edge of the board, a Block, a Statue and a Copy so held end a row: then nothing of it moves on.
- **A pull moves no row:** what stands between the pulled Copy and the user blocks.
- **What holds a Copy against a push, a pull and a Flow:** for a turn Stand of the Kin Stone and the upgraded Guard of the tamer ([tamer.md](tamer.md)); a few passives and masteries.
- **Who takes no damage can always be moved:** while a Copy takes none, from all skills or from those of one kind, what holds it does not work. The upgraded Guard of the tamer is the exception; cover against a single blow is not meant.
- **Nothing guards against a change of places** nor against its waiting attack being turned.
- **Order inside a skill:** damage first, the fallen leave, then the others move, the one furthest along first.

## 6. What Makes a Monster Its Own

Kin, Element, its own skill and its branches: [monsters.md](monsters.md).

- **Its Copies have** its stats, the passives it took, its own skill, the attack of its Element and the skills it carries beside them.
- **A passive** changes one rule and is shown on the card.

## 7. The Tamer

A tamer skill is used in the turn of an own Copy and costs no AP: [tamer.md](tamer.md).

## 8. Content

Skills, nodes and numbers: `godot/progression/data`, shown in the overview.
