# Battle Rules

**Announce and push:** turn-based and deterministic, with nothing hidden.

- **This file owns** the rules of the battle: Statues and Copies, round and turn, board, skills. The monsters: [monsters.md](monsters.md). The tamer: [tamer.md](tamer.md).
- **Status:** the rules are decided and built ([godot/README.md](../../godot/README.md)) and are the specification of the rebuild; the numbers are working values until played (T70).

## 1. The Idea

- **Every monster has a Statue, and a side has lost when its last Statue has fallen.** A Statue stands still and calls Copies of its monster; the Copies fight.
- **A push acts at once; what fells a Statue is announced.** An announced attack acts at the start of its Copy's next turn: the others can answer it, by leaving, by pushing the attacker, by pushing someone into its squares.
- **Skills alone hurt.** A Copy loses HP to every skill; a Statue takes a hit from an announced attack and from nothing else. Only the falling edge takes everything ([§4](#4-the-board)).
- **Few stats, small numbers:** everything can be counted in the head, and the board shows what will happen.
- **Two moments, no others:** when you do it · at the start of a Copy's turn.

## 2. Statue and Copies

A monster ([monsters.md](monsters.md)) does not stand on the board itself: it gives its side a Statue and the Statue its Copies.

**The Statue:**

- It has no turn and no HP and is **never moved:** a push, a pull, a swap and a Flow leave it where it stands. The path of the Plinth of its monster lets its own side push and pull it, its tamer's Nudge too ([monsters.md §5](monsters.md#5-the-statue)).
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
| Speed | the higher Speed acts earlier in the round ([§3](#3-round-and-turn)) |

- **A Copy comes at the start of a round, beside its Statue:** on the first free square of north, west, south, east. While none of the four is free, no Copy comes; it stays due and is tried at the start of every round.
- **A Copy that falls is replaced:** the set number of rounds later its Statue calls every Copy it misses by then, all at the same start of a round.

**Setting the Statues:** before round 1 the sides set their Statues by hand, one at a time, on any free Plain square, the edge too. The Statue of the monster with the lowest Speed is set first, that of the highest last: who sets later has seen more. On a tie side two sets first, then the later slot. After the last Statue every Statue calls the Copies it starts with.

## 3. Round and Turn

- **A round:** every living Copy has one turn, in the order of Speed, the highest first. **On a tie side one goes first,** in every round; inside a side, the Copy of the earlier monster, then the earlier Copy. A round in which no Copy stands passes.
- **Speed changed by a skill** counts in the next round alone, 20 up or down at most. A strike slows, a skill on oneself hastens. **Hastened, an announced attack may act before the other side has another turn;** AP pay for it.
- **An extra turn** (by a skill or a trait) comes at the end of the round, after every Copy has had its own. **Nothing is announced in an extra turn:** its attack would act before anyone could answer it.
- **The start of a round, in this order:** the edge may fall ([§4](#4-the-board)) · due Copies come.
- **The start of a turn, in this order:** the Copy's announced attack acts · a Bolt of its tamer strikes ([tamer.md](tamer.md)) · a Flow under it carries it · it gets its AP.
- **In a turn,** in any order and as often as the AP allow:
  - **Step:** onto a free neighbouring square, paid with **1 Movement while the Copy has any left, then with 1 AP.**
  - **Skill:** the AP on its card; each skill once per turn.
  - **End the turn.** AP left over are lost.
- **Four directions only:** steps, skills, pushes and pulls go north, east, south or west. There is no diagonal.
- Nothing happens at the end of a turn or of a round.

## 4. The Board

**One monster against one is the usual battle** and fights on 5 × 5 squares; more monsters a side fight on 7 × 7. The board has **no sides.** A square has **one terrain** and at most **one occupant**: a Statue or a Copy. Announced attacks and markers are not part of the square: they belong to their Copy.

| Terrain | What it does |
|---|---|
| Plain | nothing |
| Block | blocks steps and pushes; skills pass over it. **A push or a pull moves it,** always 1 square, if the square behind it is free. What lies under it stays, and a Flow carries it 1 square on. An announced attack breaks every Block in its squares, before anyone is moved |
| Flow | has a direction. A Copy that enters is carried 1 square that way, at once; **a Flow carries a Copy once per action.** It carries the Copy alone: no row moves, and a square that is not free keeps the Copy where it is. A Copy still standing on it at the start of its own turn is carried again. A Flow carries no Statue |

- **What lies on a board** (working values): 6 Blocks and 4 Flows on 7 × 7, 2 and 2 on 5 × 5, each on a square drawn for it alone, anywhere.
- **Every Block of a board has the same look,** the look of the board ([concept_art/board.md](../concept_art/board.md#the-looks)), whoever laid it. A look changes no rule.

**The edge falls:** at the start of round 6 and of every third round after it the outermost ring of the board falls, with all that stands on it, Statues too, whatever guards it: 7 × 7 becomes 5 × 5, then 3 × 3, then one square; 5 × 5 becomes 3 × 3, then one square. The ring is marked in the round before. The new edge blocks like the old one. So no battle outlasts round 12; when the last Statues of both sides fall together, it is a draw.

## 5. Skills

A skill faces one of the four directions and takes the squares of its shape ([monsters.md §4](monsters.md#4-the-rule-of-the-branches)). Whatever its kind, a skill is read by three marks: **when** it acts (at once, announced), **what** it does (damage, push, pull, move, terrain, self, turn, hold) and **where** (near, far, around).

| Kind | When it acts | What it does |
|---|---|---|
| **Strike** | at once | damage and a push or pull on everyone in its shape |
| **Announced attack** | at the start of its Copy's next turn | damage and perhaps a push or pull; **announcing it ends the turn** |
| **Rush** | at once | the Copy runs straight up to its range and enters every square on the way; the first in the way is struck and pushed, and the rush stops |
| **Announced rush** | at the start of its Copy's next turn | a rush that strikes hard; as every announced attack it first breaks the Blocks on its way; announcing it ends the turn |
| **Terrain** | at once | Plain squares of its shape become a Block, or a Flow that carries the way the skill faces. Laid as a cup (3 sides of the second square ahead, open toward the user), Blocks shut that square in and Flows carry back onto it. With damage it strikes an enemy who stands there |
| **Marker** | at once | the first use marks the square the Copy stands on; the next use brings it back there, once, if the square is free |
| **Swap** | at once | changes places with the first Copy in its shape |
| **Leap over** | at once | the Copy lands on the furthest free square within its range, over everything |
| **Turn** | at once | the announced attack of every Copy in its shape now faces the way this skill faces; an ally's too |
| **Hold** | at once | an enemy Copy in its shape cannot step in its next turn; it can still be pushed, pulled and use skills. After that turn nothing can hold it again until its turn after has begun: of three turns at most one is held |
| **Self** | at once, or it ends the turn | for its own Copy alone: AP, Movement or Speed, cover against the next blow, a stronger announced attack, a wider own skill, or two turns in the next round, the second an extra turn ([§3](#3-round-and-turn)) |
| **Offering** | at once | fells the own Copy ahead for an effect; its Statue replaces it as any other |

**Damage:**

- **A skill that acts at once** deals its damage to every Copy it strikes and nothing to a Statue.
- **An announced attack** deals its damage to every Copy in its squares and **one hit to every Statue** in them. It deals the damage on its card, and many skills do one thing besides ([monsters.md §1](monsters.md#1-a-monster)).
- **A skill hits everyone in its squares, the own side too.**
- **Nothing else hurts:** no push, no ground.
- **Stealing:** AP are missing in the next turn of who was struck, 1 a turn at most; Movement is taken only from who has some left.
- **From the Statue:** a few skills go out from the own Statue in place of the Copy, settled as it is used; an announced one still belongs to its Copy.
- **One step wider** is the next shape of the ladder, for a rush 1 square, and where there is no wider shape 1 more damage.

**The announced attack:**

- Its squares are marked on the board with its damage until it acts.
- **It belongs to its Copy, not to the squares:** it keeps its direction and moves with the Copy. Whoever pushes the Copy moves the attack.
- It lapses when its Copy falls.
- It can only be turned or broken off.

**Push and pull:**

- A struck Copy moves away from the user, the way the skill faces; a skill that takes the squares around its user pushes outward, and who stands on a diagonal there is struck and not moved. A pull moves toward the user.
- **A push moves the whole row:** what stands in the way is pushed on, and what stands behind it too, square by square. The edge of the board, a Block, a Statue and a Copy that Guard holds end a row: then nothing of it moves on.
- **A pull moves no row:** what stands between the pulled Copy and the user blocks.
- **Nothing makes a Copy stand against a push or a pull;** only the Guard of the tamer holds one by its upgrade, for a turn ([tamer.md](tamer.md)).
- **Order inside a skill:** damage first, the fallen leave, then the others move, the one furthest along first.

**The own skill of every monster is an announced attack** ([monsters.md §1](monsters.md#1-a-monster)): its Copies can fell a Statue whatever else they carry.

## 6. What Makes a Monster Its Own

A monster is a member of a Kin and of an Element, has a skill of its own and grows through its branches: [monsters.md](monsters.md).

- **Its Copies have** its stats, the passives it took, its own skill and the skills it carries beside it.
- **A passive** changes one rule for its Copies and is shown on their card.

## 7. The Tamer

The tamer reaches into the battle with tamer skills and has a progression of its own: [tamer.md](tamer.md). A tamer skill is used in the turn of an own Copy and costs no AP.

## 8. Content

The monsters, their Kins and Elements: [monsters.md](monsters.md). Every skill, node and number is a file under `godot/progression/data`; the overview of the game shows them all.
