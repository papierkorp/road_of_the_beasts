# The New Battle: Rule Sheet

**Announce and push:** turn-based and deterministic, with nothing hidden.

- **This file owns** the rules of the new battle. It stands beside [battle.md](battle.md) and replaces nothing there.
- **Status: draft.** Every rule and every number is a working value. It is built as a prototype to play ([godot/README.md](../godot/README.md#the-new-battle-draft)); what is open stands in the task T66.

## 1. The Idea

- **A push acts at once; strong damage is announced.** An announced attack acts at the start of its monster's next turn: every other monster has one turn to answer it.
- **Three stats, small numbers:** everything can be counted in the head, and the board shows what will happen.
- **Four sources of damage, each with a cause that can be seen:** a skill, a collision, Thorns, the fall of the own Tree of Life.
- **Three moments, no others:** when you do it · when a square is entered · at the start of a monster's turn.
- **Won when every monster of the other side has fallen.**

## 2. The Monster

| Stat | Range | What it does |
|---|---|---|
| HP | 6 to about 20 | at 0 the monster falls and leaves the board |
| AP | 3–5, rarely 6 | what a turn may spend on steps and skills |
| Tempo | 1 to about 10 | the higher Tempo acts earlier in the round; it is also a store of free steps for the battle ([§3](#3-round-and-turn)) |

A monster also has **one aura** ([§6](#6-auras)) and the skills it carries ([§7](#7-what-makes-a-monster-its-own)).

## 3. Round and Turn

- **A round:** every living monster has one turn, in the order of Tempo. On a tie the sides take turns to go first, side one in round 1; inside a side, the earlier start slot.
- **The start of a turn, in this order:** the monster's announced attack acts · a Bolt of its tamer strikes ([§8](#8-the-tamer)) · a Current under it carries it · a Spring under it heals 1 HP · it gets its AP.
- **In a turn,** in any order and as often as the AP allow:
  - **Step:** onto a free neighbouring square, paid with **1 Tempo while the monster has any left, then with 1 AP.** Tempo spent does not come back in the battle, and the order of the round stays that of the Tempo a monster started with. The player chooses every step, so the way is theirs.
  - **Skill:** the AP on its card; each skill once per turn.
  - **End the turn.** AP left over are lost.
- **Four directions only:** steps, skills, pushes and pulls go north, east, south or west. There is no diagonal.
- Nothing happens at the end of a turn or of a round.

## 4. The Board

7 × 7 squares, mirrored through its centre. A square has **one terrain** and at most **one occupant**: a monster, a Sprite ([§5](#5-skills)) or a Tree of Life. Auras, announced attacks and markers are not part of the square: they belong to their monster.

| Terrain | What it does |
|---|---|
| Plain | nothing |
| Rock | blocks steps and pushes; skills pass over it |
| Thorns | 1 damage to a monster that enters, by a step, a push or a pull |
| Spring | heals 1 HP at the start of the turn of the monster standing on it |
| Seal Ground | laid by the tamer only ([§8](#8-the-tamer)); gone after its rounds, at the start of a round |
| Current | has a direction. A monster that enters is carried 1 square that way, at once; **a Current carries a monster once per action.** A monster still standing on it at the start of its own turn is carried again. A blocked way is a collision |

**The Tree of Life:** every side has one, in front of its middle start square.

- It has 8 HP and no turn. **Only announced attacks hurt it;** it can be pushed and pulled like a monster, by either side.
- **When it falls, every monster of its side takes 3 damage.** It stands again 3 rounds later, on the free square nearest its own.

## 5. Skills

A skill faces one of the four directions and takes the squares of its shape.

| Kind | When it acts | What it does |
|---|---|---|
| **Strike** | at once | damage (0–1, 2 by the tree) and a push or pull on every monster in its shape |
| **Announced attack** | at the start of its monster's next turn | damage (4–8) and perhaps a push or pull; **announcing it ends the turn** |
| **Rush** | at once | the monster runs straight up to its range and enters every square on the way; the first monster in the way is struck (1–2) and pushed, and the rush stops |
| **Announced rush** | at the start of its monster's next turn | a rush that strikes hard (5–7); announcing it ends the turn |
| **Terrain** | at once | Plain squares of its shape become Thorns, a Rock, a Spring or a Current that carries the way the skill faces |
| **Marker** | at once | the first use marks the square the monster stands on; the next use brings it back there, once, if the square is free. Returning is entering |
| **Sprite** | at once | calls a Sprite onto a free square: it has HP and the aura Thorn Hide and **no turn**; it can be struck and moved like a monster. One per caller, more by its tree; the oldest fades for a new one, all when the caller falls. A side with only Sprites left has lost |
| **Swap** | at once | changes places with the first monster in its shape; both enter their new squares |

**The announced attack:**

- Its squares are marked on the board with its damage until it acts.
- **It belongs to its monster, not to the squares:** it keeps its direction and moves with the monster. Whoever pushes the monster moves the attack.
- It hits **everyone** in its squares, allies too.
- It lapses when its monster falls.

**Push and pull:**

- A struck monster moves away from the user, the way the skill faces; a skill that takes the squares around its user pushes outward. A pull moves toward the user.
- It moves square by square and enters each square ([§4](#4-the-board), [§6](#6-auras)).
- **A blocked square is a collision:** the move ends, the moved monster takes 1 damage, and a monster in the way takes 1 too. The edge of the board and a Rock block.
- **Order inside a skill:** damage first, the fallen leave, then the others move, the one furthest along first.

## 6. Auras

Every species has one aura. It lies on the 4 squares around the monster (on all 8 by the tree), is drawn on the board and moves with the monster.

| Aura | What it does |
|---|---|
| Thorn Hide | an enemy that enters the aura takes 1 damage; moving the aura onto an enemy does nothing |
| Mire | an enemy pays 1 AP on top for a step that starts in the aura |
| Ward | allies in the aura take 1 less damage, from every source |
| Tailwind | an ally that starts its turn in the aura has 1 AP more in that turn |
| Dread | enemies in the aura deal 1 less damage with their skills |
| Deep Roots | the monster and the allies in the aura are not pushed or pulled |
| Chill | an enemy that starts its turn in the aura has 1 AP less in that turn |
| Frenzy | allies in the aura deal 1 more damage with skills that act at once |

An aura never helps its own monster, except Deep Roots.

## 7. What Makes a Monster Its Own

Three levels, each with one job:

| Level | What it sets | What follows |
|---|---|---|
| **Kin** | a branch of the tree that all its species share: a passive and the skills of the Kin, which are of one family of effect | what stands in no branch of a monster it never learns; there is no rule of exclusion beside the tree |
| **Species** | its aura, its body, its own branches and **one skill no other species learns** | the reason to catch this species |
| **The single monster** | its stat branch, its special branch and its stat blueprint, all drawn once when it spawns, the nodes it took and the skills it carries | two monsters of one species differ from the start and end up further apart |

**A monster grows as the tamer does:** four stages (Qi Gathering, Foundation, Core, Immortal) with 4 steps each.

- **A step between two stages gives 1 rise,** 12 in all. Each rise takes one node of the tree: the tree has this one currency. Stats, skills, passives and the aura stand in the same tree, so every rise is a choice between them.
- **A stage opens the next tier of the tree** and adds the stats of the monster's blueprint.
- **A node opens** when the node it hangs on is taken and its tier is open. A monster has more than 20 nodes.
- **What a node gives:** +2 HP · +1 AP · +1 Tempo · a new skill · a change to one skill (damage, push, shape, cost, range) · a passive · the wider aura.
- **Every monster has four branches:** that of its species · that of its Kin · a stat branch drawn from four when it spawns (Bulwark, Runner, Striker, Balanced) · a special branch of 6 nodes drawn from a pool; a node of the pool may shut out a Kin. Only the two drawn branches differ between monsters of one species.
- **A monster carries fewer skills than it knows:** 2 at Qi Gathering and Foundation, 3 at Core and Immortal, one more by a node of its Kin branch and one by the pool. Which ones is chosen before the battle.

**The pool of the special branch:** passives (Long Stride: a paid step carries one square further · Surefooted: a Current does not carry it · Eager: 1 AP more in round 1 · Regrowth: heals 1 HP at the start of its turn below half its HP), one more skill carried, +3 Tempo, +1 damage for skills at once or announced, and skills: Tackle, Thornspit, Pounce, Rend, **Gather** (1 AP: 2 AP more in its next turn) and **Overdrive** (3 AP, ends the turn: two turns in the next round, the second after every monster has had one; Immortal).

**The stat blueprint** belongs to the single monster and is drawn when it spawns, more often the one its Kin leans to. It sets what each stage adds; a species sets the stats a monster starts with.

| Blueprint | Foundation | Core | Immortal | Kins that lean to it |
|---|---|---|---|---|
| Sturdy | +2 HP | +2 HP | +2 HP | Scaled, Stone |
| Swift | +1 Tempo | +1 HP, +1 Tempo | +1 Tempo | Winged, Swarm |
| Tireless | +1 HP | +1 AP | +1 HP | Spirit |
| Even | +1 HP, +1 Tempo | +1 HP | +1 HP, +1 Tempo | Flora |

**The Kin branch** holds a passive, shown on the monster's card, and the skills of the Kin's family:

| Kin | Passive | Family and its skills |
|---|---|---|
| Scaled | Armoured: takes no collision damage when it is the one moved | weight: Charge (a rush) |
| Winged | Aloft: Thorns on the ground do not hurt it | movement: Swoop (a long rush), Updraft (lays a Current) |
| Stone | Heavy: is never moved more than 1 square | building: Slam, Wall (lays a Rock) |
| Flora | Barbed: a monster pushed into it takes 1 more damage | growth: Thornseed (lays Thorns), Wellspring (lays a Spring) |
| Spirit | Bodiless: takes no damage when a monster is pushed into it | changing place: Shift (a swap) |
| Swarm | Skitter: its first step of a turn costs nothing | many small things: Scurry (a short, cheap rush) |

## 8. The Tamer

The single-player battle only. The tamer reaches into the battle with tamer skills and has a progression of its own: [battle_next_tamer.md](battle_next_tamer.md).

- **A tamer skill is used in the turn of an own monster** and costs no AP.
- **A Bolt of the tamer** is announced like an attack and strikes at the start of a turn ([§3](#3-round-and-turn)).
- **Catching:** a wild monster that falls to 0 HP while it stands on Seal Ground is caught; nothing is rolled. A monster of a tamer cannot be caught.

## 9. Content of the Prototype

| Species | Kin | Aura | Its own skill |
|---|---|---|---|
| Thornback | Scaled | Thorn Hide | Quake: announced, the squares around, pushes outward |
| Mirefang | Scaled | Mire | Maw: announced, the heaviest blow, three squares ahead |
| Galewing | Winged | Tailwind | Dive: an announced rush |
| Emberspit | Winged | Dread | Firestorm: announced, a cross at a distance |
| Stoneward | Stone | Ward | Boulder: announced, a line of 3, pushes |
| Hookvine | Flora | Deep Roots | Hook: pulls at once from a distance |
| Driftwisp | Spirit | Chill | Recall: the marker |
| Hivemite | Swarm | Frenzy | Brood: the Sprite |

Numbers, skills and trees are the files under `godot/data/next_*`.
