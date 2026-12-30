# Monsters

What a monster is and how it grows. The battle: [battle.md](battle.md).

- **Status:** built; all of it working values that can change until played (T122).

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body, and **position:** who stands where | fixed; shared with every monster of that Kin |
| **Element** | the power, and **the announced attack** | fixed; shared with every monster of that Element |
| **Its own skill** | what no other monster has | the monster |
| **Talent and foreign skills** | what differs between two of one kind | drawn at spawn, seen when it is caught |
| **Training and equipment** | how it is played | chosen by the player, changed for nothing ([§6](#6-growth)) |

- **A monster is the mould of a Statue** whose Copies fight as it ([battle.md §2](battle.md#2-statue-and-copies)).
- **129 monsters:** two for each pair of Kin and Element, and Voidgazer of the Void, which has no Element.
- **An attack asks, a Kin answers:** a monster starts with three skills, the attack of its Element, the first of its Kin, which acts at once, and its own; the others are learned. Only own skills deal damage at once.
- **An own skill is of one of four kinds:** a hunter of Statues (one more announced attack, of an odd shape) · a hunter of Copies (1 damage at once, often under a condition) · a body (more of a stat) · a trick (a rule of its own). The two monsters of a pair are of different kinds.
- **The species fixes two numbers:** its Speed, 1 to 100, and the HP it begins with: 5 for the single giants, 3 for the Kin Swarm, Razorcrow, Duskbat and Gloomcap, 4 for all others. No point raises Speed; a few skills and masteries change it.
- **One Statue, one Copy.** Only a few own masteries and the Split of the Swarm bring a second.

## 2. Kins

The Kin says **who stands where:** a passive and three skills of position, one of them no other Kin has. They deal no damage.

| Kin | Its plan | Its skills: first · second · special | Passive |
|---|---|---|---|
| Scaled | runs into others | Ram pushes in a run · Coil holds · Shed steps away, leaves a Block | Run-up: rushes 1 further |
| Winged | comes, pushes, is gone | Gust pushes from 2 away · Swoop runs, pushes, is back · Vault over others | Fly-by: a free step after its first skill on an enemy |
| Stone | stands, moves the others | Shove pushes 2 · Overthrow throws behind itself · Stand, once a battle: nothing moves it | Rooted Weight: 1 AP more after a turn with 1 step at most |
| Flora | pulls close and holds | Thrash pulls · Snare holds · Runner: its next skill goes out from its Statue or another own Copy | Roots: a Kin skill that would reach nobody goes out from its Statue |
| Spirit | changes places | Shift swaps · Mistway lays a Flow · Passage, once a battle: swaps with its Statue | Bodiless: no damage from its own side, steps through others |
| Swarm | strong side by side | Jostle pushes 1, and 1 for each own Copy beside it · Regroup joins an own Copy or Statue · Split makes two Copies of 1 HP | Brood: a new Copy comes where one fell |
| Beast | stays on its prey | Maul pushes and follows · Pounce leaps, pushes all around · Drive pushes on and on | Pursuit: a free step after who it pushed |
| Aquatic | draws in, lets nobody go | Claw Grip pulls · Current lays a Flow toward itself · Drag takes someone along | Suction: an enemy beside it pays 1 more for a step |

**The Void is an exception:** no Element; it holds a waiting attack back a turn (Stasis), takes it over (Usurp) or nails it to its squares (its passive Fixed Point); its own skill chooses its direction only as it acts. Its Kin gives its Statue Last Call.

## 3. Elements

The Element gives **the announced attack,** always with its monster: 2 AP, 3 damage, the second step of its family of shapes ([§4](#4-pools-and-shapes)), Water the third; Shadow begins with the first and 2 damage. Its two more skills deal no damage. It also offers **the Statue** a trait ([§5](#5-the-statue)).

| Element | Family | What its attack does besides | Two more skills | Statue trait |
|---|---|---|---|---|
| Fire | Broad | a light mark on the squares of its next larger shape | a step larger · AP for its Copy | Ashes |
| Metal | Broad | who runs or is moved into it takes 1, once a turn | who runs in takes more · cannot be turned | Retaliation |
| Water | Ahead | leaves Flows the way it faces | turns every Flow · a step after announcing | Wrath |
| Wood | Ahead | 1 HP as it announces, 2 at most | larger for the battle · AP for the next turn | Bodyguard |
| Wind | Far | begins at the second or third square | a square further · Movement | Far Call |
| Thunder | Far | a light mark on a second square of its choice, 2 from its shape at most | slows · hastens | Fresh Call |
| Earth | Around | lays a Block beside its Copy as it announces | lays Blocks · cover against a blow | Splinter |
| Shadow | Around | turns a waiting attack in its squares a quarter turn to the right as it announces | turns one at once · steals AP | Last Call |

**One trigger for the traits that answer:** an enemy Copy announces an attack whose squares hold the Statue (Splinter, Retaliation, Last Call; Wrath lasts while such an attack waits).

## 4. Pools and Shapes

A monster learns from four pools. What it learns stays in storage until forgotten. See [Growth](#6-growth).

| Pool | Entries | What stands in it |
|---|---|---|
| **Its own** | 9 | six shared arts ·  two upgrades of its own skill · its mastery (Immortal) |
| **Kin** | 5 | two skills · two upgrades · its passive |
| **Element** | 6 | two skills · three upgrades · a trait for its Statue ([§5](#5-the-statue)) |
| **Foreign** | 1 to 3 | own skills of other monsters ([§7](#7-talent-and-foreign-skills)); one at most is taken |

- **An upgrade of a pool goes on a skill the player chooses:** one of the Element on any announced attack, one of the Kin on any skill at once that moves someone. A skill takes two upgrades at most, those of its own among them.
- **The upgrades of an Element:** a change of its own, a wider shape (Water: a longer Flow), 1 more damage. **Those of a Kin:** more push or a wider shape, and an effect besides. The card names them.
- **A mastery** changes how the monster is played; it costs a Major.

**Twelve shapes in four families of three,** each a ladder: a shape upgrade is the next step and holds the squares of the one before.

| Family | First step | Second step | Third step |
|---|---|---|---|
| Ahead | Jab: the square ahead | Lance: a line of 2 | Pike: a line of 3 |
| Broad | Sweep: the 3 squares ahead | Swath: a block of 3 × 2 | Flood: a block of 3 × 3 |
| Far | Shot: the second square ahead | Volley: the second and third | Cross: a cross, two squares ahead |
| Around | Ring: the 4 squares around | Star: 2 squares in all 4 directions | Burst: every square within 2 steps |

**Special shapes** stand on no ladder. Circle: the 8 squares around · Hammer: the square ahead and the 3 behind it · Claws: the 4 squares on the diagonals · Hook: 3 squares ahead and 1 to the side · Cup: 3 sides of the second square ahead, for terrain alone. Own skills have more; their cards name the squares.

## 5. The Statue

The pool of the Element holds one trait for the Statue ([§3](#3-elements)). It takes a slot and is there for whoever plays from the Statue.

## 6. Growth

Qi Gathering, Foundation, Core and Immortal each give four choices.

| Milestone | Choice | Automatic gain |
|---|---|---|
| Lower | Minor | At hatching, two fixed skills including an attack |
| Middle | Training only | — |
| High | Minor | — |
| Breakthrough | Major | Enter the next stage and gain one battle slot |
| Immortal Peak | Major | Complete the last stage in place of another breakthrough |

Each breakthrough and Peak also gives +1 HP or +1 Speed, alternating. Species starting at 5 HP gain HP first, others Speed. AP starts at 2 and rises to 3 at Core. Movement starts at 1, Statue Power at 3.

**Training.** Four regular choices plus up to two extra from the overworld (simulated in setup). A wild monster draws a permanent aptitude with species weights. All can train every stat. Guardian gains more HP, Hunter more Movement, Strategist pays less HP for AP and Keeper less HP for Power. Some options repeat up to two or three times. AP and Power each appear from Core and can each be taken once. Training respects 2 HP minimum, Movement 1–3, Speed 1–100 and AP at most 4.

**Learning.** Eight Minors cover skills and ordinary upgrades. Four Majors cover mastery, strong passives, the Statue trait or extra announced damage. Upgrades require a known target, equipped or stored. Common, Gifted and Blessed draw up to 2, 3 and 4 eligible options respectively. A home can add one. Reopening the same choice with the same prerequisites preserves the draw. Declined options can return. Forgetting refunds the choice and removes dependent upgrades.

**Battle slots.** Start with three active and one passive, including fixed skills. Foundation adds an active slot, Core a passive and Immortal an active. Very good feng shui adds a flexible slot. Change equipment on the card. A caught monster keeps its rank and learned entries.

**One monster, several ways:** the same species can hunt Copies with Movement and pushes or stand back and strike Statues. Fifteen species have two presets in setup. Random Battle draws from twelve, including Duskviper, Reedtoad and Razorgrass. Both presets of these three spend their first slot to bring a 1-damage immediate attack down to 1 AP.

**Two builds:** a monster whose home fits its Kin and its Element in all four things ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)), or that is bound to the Heart, keeps two builds and changes between them.

## 7. Talent and Foreign Skills

**Talent** is drawn when a monster spawns and seen when it is caught. It is more choice, not more strength: whatever the talent, a monster takes **one** foreign skill at most.

| Talent | Foreign skills to choose from | Of 100 monsters |
|---|---|---|
| Common | 1 | 60 |
| Gifted | 2 | 30 |
| Blessed | 3 | 10 |

- **A foreign skill** is the own skill of another monster in a weaker form: without its upgrades and mastery, a body with a smaller leap in its stat.
- **A Lotus Pool in the zone of an Element** adds the two skills of that Element to choose from ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)).

## 8. The Monsters

The overview shows each. **An own mastery** is a skill (without upgrades), a passive, a change to its own skill or something for its Statue (more Power, safety beside it, a second Copy, Copies sooner or with more HP).

## 9. Categories

**Every skill and node has a category and a part of it,** the tamer's counted apart and those of the Seal without one, by what it adds: “a push costs 1 AP less” is Tempo. A second one only where it does two things. More of what a skill does (further, wider) is the skill's own category.

| Category | Parts |
|---|---|
| Attack | announced · at once · more damage · larger shape |
| Tempo | more AP · cheaper · more uses · Speed |
| Protection | no damage · less damage · not moved · more HP |
| Movement | steps · runs · leaps |
| Moving others | push · pull (taking along too) · change of places |
| Statue and Copies | more Copies · Copies sooner · a safer Statue |
| Hindering | hold · steal AP · slow · waiting attacks |
| Terrain | Block · Flow |
