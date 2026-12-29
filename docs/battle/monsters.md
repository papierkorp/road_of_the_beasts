# Monsters

What a monster is and how it grows. The battle: [battle.md](battle.md).

- **Status:** built; all of it working values that can change until played (T109, T114).

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body, and **position:** who stands where | fixed; shared with every monster of that Kin |
| **Element** | the power, and **the announced attack** | fixed; shared with every monster of that Element |
| **Its own skill** | what no other monster has | the monster |
| **Talent, stat branch, special branch** | what differs between two of one kind | drawn at spawn, seen when it is caught |

- **A monster is the mould of a Statue** whose Copies fight as it ([battle.md §2](battle.md#2-statue-and-copies)).
- **129 monsters:** two for each pair of Kin and Element, and Voidgazer of the Void, which has no Element.
- **An attack asks, a Kin answers:** a monster starts with three skills, the attack of its Element, the first of its Kin, which acts at once, and its own; the others are learned. Only own skills deal damage at once.
- **An own skill is of one of four kinds:** a hunter of Statues (one more announced attack, of an odd shape) · a hunter of Copies (damage at once, 1 at first) · a body (more of a stat) · a trick (a rule of its own). The two monsters of a pair are of different kinds.
- **Every monster starts with the same stats** and trains them ([§6](#6-growth)).
- **How many Copies it has comes from nodes:** every Statue starts with 1 Copy, has 1 at one time and calls a fallen one again after 2 rounds. One or two nodes in the monster's own branch change that, by its body; Statue nodes add to it ([§5](#5-the-statue)). Loner, Pair and Flock are words for sorting, no rule; a Pair is the norm. Flocks: the whole Kin Swarm, Razorcrow, Duskbat, Gloomcap. Loners, single giants: Abysskraken, Bellwarden, Cinderdrake, Cragboar, Lavagolem, Mossback, Quarrybear, Riverclaw, Rootcrag, Stormjiao, Thunderroc, Tidewyrm, Voidgazer.

| | From Qi Gathering | From Core | With all |
|---|---|---|---|
| **Loner** | Swift Return (20 SP): a fallen Copy is back 1 round sooner | Hard Statue (40 SP): the Statue stands 1 more announced attack | 1 Copy, back in the next round; 2 hits |
| **Pair** | Second Copy (20 SP): 1 more at one time, its Copies have 2 HP less | — | 2 Copies at one time, 2 HP less |
| **Flock** | Second Copy (20 SP), as a Pair | Third Copy (40 SP): 1 more, 2 HP less again | 3 Copies at one time, 4 HP less |

The HP a node takes counts for every Copy of the monster; a Copy never has less than 1.

A wild monster learns them first.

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

**The Void is an exception:** no Element; it holds a waiting attack back a turn (Stasis), takes it over (Usurp) or nails it to its squares (its passive Fixed Point); its own skill chooses its direction only as it acts. Its Kin gives its Statue Last Call and the paths Stone and Call.

## 3. Elements

The Element gives **the announced attack,** always with its monster: 2 AP, 2 damage, the second step of its family of shapes ([§4](#4-the-rule-of-the-branches)); Shadow begins with the first and 1 damage. Its two more skills deal no damage. It also gives **the Statue** a trait and two paths ([§5](#5-the-statue)).

| Element | Family | What its attack does besides | Two more skills | Statue trait | Statue paths |
|---|---|---|---|---|---|
| Fire | Broad | a light mark on the squares of its next larger shape | a step larger · AP for its Copy | Ashes | Host, Call |
| Metal | Broad | who runs or is moved into it takes 1, once a turn | who runs in takes more · cannot be turned | Retaliation | Stone, Call |
| Water | Ahead | leaves Flows the way it faces | turns every Flow · a step after announcing | Wrath | Stone, Plinth |
| Wood | Ahead | 1 HP as it announces, 3 at most | larger for the battle · AP for the next turn | Bodyguard | Host, Stone |
| Wind | Far | begins at the second or third square | a square further · Movement | Far Call | Host, Plinth |
| Thunder | Far | a light mark on a second square of its choice, 2 from its shape at most | slows · hastens | Fresh Call | Call, Plinth |
| Earth | Around | lays a Block beside its Copy as it announces | lays Blocks · cover against a blow | Splinter | Stone, Host |
| Shadow | Around | turns a waiting attack in its squares a quarter turn to the right as it announces | turns one at once · steals AP | Last Call | Stone, Call |

**One trigger for the traits that answer:** an enemy Copy announces an attack whose squares hold the Statue (Splinter, Retaliation, Last Call; Wrath lasts while such an attack waits).

## 4. The Rule of the Branches

**Every skill has up to three upgrades,** the same for every monster that can learn it. The first opens with the skill, the second a stage later, the third two stages later. The attack of an Element: a larger shape, a change of its own, then 1 damage (Water and the Void have two).

**Twelve shapes in four families of three,** each a ladder: a shape upgrade is the next step and holds the squares of the one before.

| Family | First step | Second step | Third step |
|---|---|---|---|
| Ahead | Jab: the square ahead | Lance: a line of 2 | Pike: a line of 3 |
| Broad | Sweep: the 3 squares ahead | Swath: a block of 3 × 2 | Flood: a block of 3 × 3 |
| Far | Shot: the second square ahead | Volley: the second and third | Cross: a cross, two squares ahead |
| Around | Ring: the 4 squares around | Star: 2 squares in all 4 directions | Burst: every square within 2 steps |

**Special shapes** stand on no ladder. Circle: the 8 squares around · Hammer: the square ahead and the 3 behind it · Claws: the 4 squares on the diagonals · Hook: 3 squares ahead and 1 to the side · Cup: 3 sides of the second square ahead, for terrain alone. Own skills have more; their cards name the squares.

| Branch | Nodes | What stands in it |
|---|---|---|
| **Kin** | up to 12 | its passive (Qi Gathering) · its skills (the second at Foundation, the special one at Core) and their upgrades · 1 skill slot (Immortal) · three masteries: for its first skill, its special one, its passive |
| **Element** | up to 12 | the upgrades of its attack · 2 skills (Qi Gathering, Core) and their upgrades · its Statue: a trait, two paths, each with a mastery ([§5](#5-the-statue)) |
| **The monster itself** | up to 5 | the upgrades of its own skill · one or two nodes for its Copies ([§1](#1-a-monster)) · two masteries ([§8](#8-the-monsters)) |
| **Stat branch** | the trainings | the four stats ([§6](#6-growth)) · three masteries; one of four branches, drawn |
| **Special branch** | 3 to 6 | own skills of other monsters ([§7](#7-talent-and-the-special-pool)); opens at Core; no mastery |

- **A monster has one mastery,** chosen from all its branches at Immortal; it is free and changes how the monster is played. That of a Statue path needs the node before it, no other needs any. A rare pill allows a second (not built, T87).

## 5. The Statue

The Statue and the Copies **share the skill points** of their monster. The Element branch holds the nodes of the Statue: a trait at Foundation and two of four paths.

| Path | Foundation | Immortal: its mastery |
|---|---|---|
| Stone | Firm Stone (60 SP): the Statue stands 2 announced attacks | Unbroken Stone: it stands one more |
| Host | Further Copy (40 SP): 1 more Copy at one time | Vanguard: 2 more Copies stand at the start |
| Call | Quick Call (40 SP): the missing Copies come after 1 round; a Loner has Sturdy Copies (20 SP) in its place: its Copies have 3 HP more | Hale Call: its Copies have 5 HP more |
| Plinth | Sworn Plinth (20 SP): its own side can push and pull the Statue, 1 square per action | Striding Plinth: it goes as far as the skill moves and stands one more hit |

Hits add up without a limit: a Loner with Hard Statue, Firm Stone and Unbroken Stone has a Statue of 4.

## 6. Growth

Four stages (Qi Gathering, Foundation, Core, Immortal) with 4 steps each, as for the tamer.

- **Skill points (SP)** are the one currency of growth, for monsters and the tamer alike. A new monster has 50; **each step inside a stage gives 15,** each stage reached 20: 290 in all. The overworld gives 50 to 150 more ([overworld.md §1](../overworld/overworld.md#1-what-is-set)).
- **A node has one of three prices,** by what it does, a training its own (below). At home a branch must be opened, and a second fitting thing takes 25 % off ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)):

| Price | What costs it | Full | 25 % off |
|---|---|---|---|
| Normal | every node not named below | 20 | 15 |
| Strong | a skill slot, Further Copy, Quick Call, Third Copy, Hard Statue | 40 | 30 |
| Greatest | Firm Stone | 60 | 45 |

- **A wild monster and one of another tamer** have every branch open and pay the full price, those of tamers of later regions 25 % less. A caught one keeps its rank and what it has learned.
- **Skills carried:** 2 at Qi Gathering and Foundation, 3 at Core and Immortal; one more by the slot of its Kin. **Its own skill and the attack of its Element are always with it and take no place;** the first skill of its Kin takes one. Which skills it carries is chosen before the battle.

**Training the stats:** every monster can train all four from the start, as often as its SP allow, by 1 each; the more it has of a stat, the dearer the next training. Its **stat branch,** one of four, drawn when it spawns, makes its **strengths** cheap: Drive AP alone · Warden HP and Movement · Brawler HP and Speed · Runner Movement and Speed.

| Stat | Start | Ends at, talent included | A strength, SP | Another stat, SP |
|---|---|---|---|---|
| HP | 1 | 13 | 5, then 1 more each time | 8, then 2 more |
| AP | 2 | **5** as a strength, else 4 | 30, then 15 more | 45, then 20 more |
| Movement | 0 | 8 | 12, then 4 more | 18, then 6 more |
| Speed | 1 | 100 | 1, and 1 more after every 20 | 2, and 1 more after every 10 |

**Two builds:** a monster whose home fits its Kin and its Element in all four things ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)), or that is bound to the Heart, keeps two builds and changes between them; the same SP are spent a second time in the other.

## 7. Talent and the Special Pool

**Talent** is drawn when a monster spawns and seen when it is caught. Gifted has 1 more of its first strength for nothing (of Speed 10), Blessed of both; Drive has only one.

| Talent | Nodes drawn from the pool | SP on top, once, when the special branch opens | Of 100 monsters |
|---|---|---|---|
| Common | 3 | 0 | 60 |
| Gifted | 4 | 15 | 30 |
| Blessed | 6 | 30 | 10 |

- **The special branch opens at Core,** at home only by a [Lotus Pool](../inner_world/inner_world.md#growing-at-home).
- **The pool holds own skills of other monsters alone,** in a weaker form: without upgrades and mastery, a body with a smaller leap in its stat.

## 8. The Monsters

The overview shows each. **An own mastery** is a skill (without upgrades), a passive, a change to its own skill or something for its Statue (one more hit, safety beside it, more Copies, Copies sooner or with 5 HP more). Where its Element has the path of Stone, no own mastery gives a hit.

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
