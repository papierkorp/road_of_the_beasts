# Battle Rules

**Announce and push:** turn-based and deterministic, with nothing hidden.

- **This file owns** the rules of the battle: turn, board, skills and how auras act. The monsters: [monsters.md](monsters.md). The tamer: [tamer.md](tamer.md).
- **Status: working values.** Every rule and number is built ([godot/README.md](../godot/README.md)) and waits for play; what is open stands in T66.

## 1. The Idea

- **A push acts at once; strong damage is announced.** An announced attack acts at the start of its monster's next turn: every other monster has one turn to answer it.
- **Three stats, small numbers:** everything can be counted in the head, and the board shows what will happen.
- **Four sources of damage, each with a cause that can be seen:** a skill, a collision, Harm Ground, the fall of the own Tree of Life.
- **Three moments, no others:** when you do it · when a square is entered · at the start of a monster's turn.
- **Won when every monster of the other side has fallen.**

## 2. The Monster

| Stat | Range | What it does |
|---|---|---|
| HP | 6 to about 20 | at 0 the monster falls and leaves the board |
| AP | 3–5, rarely 6 | what a turn may spend on steps and skills |
| Tempo | 1 to about 10 | the higher Tempo acts earlier in the round; it is also a store of free steps for the battle ([§3](#3-round-and-turn)) |

A monster also has **one aura** ([§6](#6-auras)), its own skill and the skills it carries ([monsters.md](monsters.md)).

## 3. Round and Turn

- **A round:** every living monster has one turn, in the order of Tempo. On a tie the sides take turns to go first, side one in round 1; inside a side, the earlier start slot.
- **The start of a turn, in this order:** the monster's announced attack acts · a Bolt of its tamer strikes ([§8](#8-the-tamer)) · a Current under it carries it · a Spring under it heals 1 HP · it gets its AP.
- **In a turn,** in any order and as often as the AP allow:
  - **Step:** onto a free neighbouring square, paid with **1 Tempo while the monster has any left, then with 1 AP;** a side may choose to pay its steps with AP and keep the Tempo. Tempo spent does not come back in the battle, and the order of the round stays that of the Tempo a monster started with. The player chooses every step, so the way is theirs. **A step out of an announced attack:** a step that starts in a marked square, whoever marked it, and is paid with AP takes all the AP the monster has left; paid with Tempo it costs as always.
  - **Skill:** the AP on its card; each skill once per turn.
  - **End the turn.** AP left over are lost.
- **Four directions only:** steps, skills, pushes and pulls go north, east, south or west. There is no diagonal.
- Nothing happens at the end of a turn or of a round. At the start of a round Seal Ground may end, a Tree of Life may stand again and the edge may fall ([§4](#4-the-board)).

## 4. The Board

7 × 7 squares, mirrored through its centre; **one monster against one fights on 5 × 5.** A square has **one terrain** and at most **one occupant**: a monster, a Sprite ([§5](#5-skills)), a Warden or a Tree of Life. Auras, announced attacks and markers are not part of the square: they belong to their monster.

| Terrain | What it does |
|---|---|
| Plain | nothing |
| Block | blocks steps and pushes; skills pass over it. **A push or a pull moves it,** always 1 square: it is heavy, has no HP and takes no damage; a monster in its way takes 1 damage and the Block stays. What it comes to stand on lies under it unchanged, and a Current carries it 1 square on. An announced attack breaks every Block in its squares, before anyone is moved |
| Harm Ground | 1 damage to a monster that enters, by a step, a push or a pull |
| Spring | heals 1 HP at the start of the turn of the monster standing on it |
| Seal Ground | laid by the tamer only ([§8](#8-the-tamer)); gone after its rounds, at the start of a round |
| Current | has a direction. A monster that enters is carried 1 square that way, at once; **a Current carries a monster once per action.** A monster still standing on it at the start of its own turn is carried again. A blocked way is a collision |

**What lies on a board,** in pairs mirrored through the centre, between the start rows:

- **Every board:** 2 pairs of Blocks, 2 pairs of Harm Ground and a pair of Wardens; the board of 5 × 5 a pair of Blocks and the Wardens. So there is always something to be pushed against and something that hurts.
- **Its Element adds** 4 pairs (1 on 5 × 5): wild monsters are met on the board of their Element (Wood and Shadow more Harm Ground and Wardens, Earth and Metal more Blocks, Water and Wind Currents). Without an Element the board is even: Harm Ground, a Block, a Spring, a Current.
- **A home advantage** of a wild monster (0 to 2) adds, in the half of the challenger only, one square of Harm Ground and one Warden per point.
- **A way without damage** always leads from one side to the other: no Block, no Harm Ground and no square next to a Warden on it.
- Harm Ground laid in a battle stays; a Block stays, where it is pushed to, until an announced attack breaks it.

**The edge falls:** at the start of round 10 and of every fifth round after it the outermost ring of the board falls, with all that stands on it, whatever guards it: 7 × 7 becomes 5 × 5, then 3 × 3, then one square; 5 × 5 becomes 3 × 3, then one square. The ring is marked in the round before. The new edge blocks like the old one; a Tree of Life that fell with a ring stands again inside. So no battle outlasts round 20.

**Harm Ground, a Block and a Warden have a look by Element** (thorns, lava, ice …; the looks: [concept_art/board.md](concept_art/board.md#the-looks)). What a monster lays takes the look of its Element; what a board holds from the start, and what a tamer lays, takes the look of the Element of the board; a board without one draws the look of an Element at random. A look changes no rule.

**The Warden** belongs to no side and has no turn. It has 4 HP and the aura Thorn Hide ([§6](#6-auras)), which hurts the monsters of both sides; it can be struck and moved by both.

**The Tree of Life:** every side has one, in front of its middle start square.

- It has no HP and no turn. **One announced attack fells it,** whatever its damage; nothing else hurts it. It can be pushed and pulled like a monster, by either side.
- **When it falls, every monster of its side takes damage** by the stage of that side: 2 at Qi Gathering, 3 at Foundation, 4 at Core, 5 at Immortal. It stands again 3 rounds later, on the free square nearest its own.
- **Passives of the tamer** let it stand a second or a third announced attack and give it an aura ([tamer.md §4](tamer.md#4-passives)); the tree of wild monsters has none of them.

## 5. Skills

A skill faces one of the four directions and takes the squares of its shape. Whatever its kind, a skill is read by three marks: **when** it acts (at once, announced), **what** it does (damage, push, pull, move, terrain, summon, self, turn, hold) and **where** (near, far, around).

| Kind | When it acts | What it does |
|---|---|---|
| **Strike** | at once | damage (0–1, 2 by the tree) and a push or pull on every monster in its shape |
| **Announced attack** | at the start of its monster's next turn | damage (4–8) and perhaps a push or pull; **announcing it ends the turn** |
| **Rush** | at once | the monster runs straight up to its range and enters every square on the way; the first monster in the way is struck (1–2) and pushed, and the rush stops |
| **Announced rush** | at the start of its monster's next turn | a rush that strikes hard (5–7); announcing it ends the turn |
| **Terrain** | at once | Plain squares of its shape become Harm Ground, a Block, a Spring or a Current that carries the way the skill faces. Laid as a cup (3 sides of the second square ahead, open toward the user), Blocks shut that square in and Currents carry back onto it |
| **Marker** | at once | the first use marks the square the monster stands on; the next use brings it back there, once, if the square is free. Returning is entering |
| **Sprite** | at once | calls a Sprite onto a free square: it has HP and the aura Thorn Hide and **no turn**; it can be struck and moved like a monster. A caller may have any number. A Sprite fades after 3 rounds, at the start of a round (later by its tree); all fade when the caller falls. A side with only Sprites left has lost |
| **Swap** | at once | changes places with the first monster in its shape; both enter their new squares |
| **Leap over** | at once | the monster lands on the furthest free square within its range, over monsters and Blocks; landing is entering |
| **Turn** | at once | the announced attack of every monster in its shape now faces the way this skill faces; an ally's too |
| **Hold** | at once | an enemy in its shape cannot step in its next turn; it can still be pushed, pulled and use skills. After that turn nothing can hold it again until its turn after has begun: of three turns at most one is held |

**The announced attack:**

- Its squares are marked on the board with its damage until it acts.
- **It belongs to its monster, not to the squares:** it keeps its direction and moves with the monster. Whoever pushes the monster moves the attack.
- It hits **everyone** in its squares, allies too.
- It lapses when its monster falls.

**Push and pull:**

- A struck monster moves away from the user, the way the skill faces; a skill that takes the squares around its user pushes outward. A pull moves toward the user.
- It moves square by square and enters each square ([§4](#4-the-board), [§6](#6-auras)).
- **Nothing makes a monster stand against a push or a pull;** only the Guard of the tamer holds one, for a turn ([tamer.md](tamer.md)).
- **A blocked square is a collision:** the move ends, the moved monster takes 1 damage, and a monster in the way takes 1 too. The edge of the board and a Block block; a monster pushed against a Block does not move it.
- **Order inside a skill:** damage first, the fallen leave, then the others move, the one furthest along first.

## 6. Auras

Every monster has one aura, from its Element ([monsters.md §3](monsters.md#3-elements)). It lies on the 4 squares around the monster, is drawn on the board and moves with the monster.

- **An aura acts on others:** on allies or on enemies standing in it, never on its own monster.
- **Two nodes of the Element branch change it:** the wider aura lies on all 8 squares around; the stronger aura counts twice (2 where it counted 1), or adds what its row says.
- **Thorn Hide acts whoever is moved:** an enemy that comes into it takes its damage, and so does an enemy it is pushed, pulled, carried or called onto, or brought to by a skill of its monster. Only a step of its own monster brings no damage.

## 7. What Makes a Monster Its Own

A monster is a member of a Kin and of an Element, has a skill of its own and grows through five branches: [monsters.md](monsters.md).

- **In a battle it has** its stats, its aura, the passives it took, its own skill and the skills it carries beside it.
- **A passive** changes one rule for its monster and is shown on its card.

## 8. The Tamer

The tamer reaches into the battle with tamer skills and has a progression of its own: [tamer.md](tamer.md).

- **A tamer skill is used in the turn of an own monster** and costs no AP.
- **A Bolt of the tamer** is announced like an attack and strikes at the start of a turn ([§3](#3-round-and-turn)).
- **Catching:** a wild monster that falls to 0 HP while it stands on Seal Ground is caught; nothing is rolled. A monster of a tamer cannot be caught.

## 9. Content

The monsters, their Kins and Elements: [monsters.md](monsters.md). Every skill, node and number is a file under `godot/data`; the overview of the game shows them all.
