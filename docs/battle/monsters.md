# Monsters

What a monster is and how it grows. The battle: [battle.md](battle.md).

- **Status:** the specification of the rebuild; stat branches, Kins, Elements, own skills and all numbers are working values until played (T109, T114).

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
- **Every monster starts alike:** 1 HP, 2 AP, no Movement, 1 Speed; more is trained ([§6](#6-growth)).

## 2. Kins

The Kin says **who stands where:** a passive, two skills of position and one no other Kin has, by five ways: push · pull · Flow · hold · shift (stands elsewhere at once). They deal no damage.

| Kin | Its plan | Its skills: first · second · special | Passive |
|---|---|---|---|
| Scaled | runs into others | Ram pushes in a run · Coil holds · Shed steps away, leaves a Block | Run-up: rushes 1 further |
| Winged | comes, pushes, is gone | Gust pushes from 2 away · Swoop runs, pushes, is back · Vault over others | Fly-by: a free step after its first skill on an enemy |
| Stone | stands, moves the others | Shove pushes 2 · Overthrow throws behind itself · Stand, once a battle: nothing moves it | Rooted Weight: 1 AP more after a turn with 1 step at most |
| Flora | pulls close and holds | Thrash pulls · Snare holds · Runner: its next skill goes out from its Statue or another own Copy | Roots: a Kin skill that would reach nobody goes out from its Statue |
| Spirit | changes places | Shift swaps · Mistway lays a Flow · Passage, once a battle: swaps with its Statue | Bodiless: no damage from its own side, steps through others |
| Swarm | strong side by side | Jostle pushes 1, and 1 for each own Copy beside it · Regroup joins an own Copy or Statue · Split makes two Copies of 1 HP | Brood (30 SP): 1 more Copy at one time, called where one fell, with 2 HP at most |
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
| **Kin** | up to 12 | its passive (Qi Gathering) · its skills (the second at Foundation, the special one at Core) and their upgrades · 1 skill slot (Foundation) · a mastery, **one of three:** for its first skill, its special one, its passive |
| **Element** | up to 12 | the upgrades of its attack · 2 skills (Foundation, Core) and their upgrades · its Statue: a trait, two paths, a mastery, **one of two** ([§5](#5-the-statue)) |
| **The monster itself** | up to 3 | the upgrades of its own skill · a mastery, **one of two** ([§8](#8-the-monsters)) |
| **Stat branch** | the trainings | the four stats ([§6](#6-growth)) · a mastery, **one of three;** one of six branches, drawn |
| **Special branch** | 3 to 6 | own skills of other monsters ([§7](#7-talent-and-the-special-pool)); opens at Core; no mastery |

- **Every branch but the special one ends in a choice:** the monster takes one of its masteries at Immortal, free but where it says a price.
- **A mastery opens with 3 nodes learned in its branch,** an own one with 1 upgrade of its own skill; that of a Statue needs only the node before it.

## 5. The Statue

The Statue and the Copies **share the skill points** of their monster. The Statue stands in the Element branch and raises what the monster gives it ([battle.md §2](battle.md#2-statue-and-copies)): a trait at Foundation and two of four paths.

| Path | Foundation | Immortal: its mastery |
|---|---|---|
| Stone | Firm Stone (60 SP): the Statue stands 2 announced attacks | Unbroken Stone (60 SP): it stands one more; 3 hits are the exception |
| Host | Third Copy (40 SP): 3 Copies at one time | Vanguard (60 SP): 2 Copies stand at the start |
| Call | Quick Call (40 SP): the missing Copies come after 1 round | Hale Call: its Copies have 1 HP more |
| Plinth | Sworn Plinth (20 SP): its own side can push and pull the Statue, 1 square per action | Striding Plinth: it goes as far as the skill moves |

A Statue takes one mastery of the paths walked. What raises it by hits or Copies costs 40 or 60 SP, masteries of single monsters too.

## 6. Growth

Four stages (Qi Gathering, Foundation, Core, Immortal) with 4 steps each, as for the tamer.

- **Skill points (SP)** are the one currency of growth, for monsters and the tamer alike. A new monster has 50; **each step inside a stage gives 15,** each stage reached 20: 290 in all. More SP from the overworld: not defined (T67).
- **A node has one of five prices,** by what it does, a training its own (below). Each of two things of the monster's home takes a fifth off ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)):

| Price | What costs it | Full | One help | Both |
|---|---|---|---|---|
| Small | more damage of announced skills, a longer push or reach | 15 | 12 | 9 |
| Normal | a skill, a shape, a cheaper skill, more damage of one skill at once, a passive | 20 | 16 | 12 |
| Strong | a skill slot, Brood | 30 | 24 | 18 |
| Great | Third Copy, Quick Call and their like | 40 | 32 | 24 |
| Greatest | a hit more, a Copy more at the start | 60 | 48 | 36 |

- **A wild monster and one of another tamer** pay the full price; their first 3 nodes teach skills, as far as one is open.
- **Skills carried:** 2 at Qi Gathering and Foundation, 3 at Core and Immortal; one more by the slot of its Kin. **Its own skill and the attack of its Element are always with it and take no place;** the first skill of its Kin takes one. Which skills it carries is chosen before the battle.

**Training the stats:** every monster can train all four from the start, as often as its SP allow, by 1 each; the more it has of a stat, the dearer the next training. Its **stat branch,** one of six, drawn when it spawns, makes two of them cheap, its **strengths:** Bulwark HP and AP · Warden HP and Movement · Brawler HP and Speed · Skirmisher AP and Movement · Schemer AP and Speed · Runner Movement and Speed.

| Stat | Start | Ends at, talent included | A strength, SP | Another stat, SP |
|---|---|---|---|---|
| HP | 1 | 13 | 5, then 1 more each time | 8, then 2 more |
| AP | 2 | **5** as a strength, else 4 | 30, then 15 more | 45, then 20 more |
| Movement | 0 | 8 | 12, then 4 more | 18, then 6 more |
| Speed | 1 | 100 | 1, and 1 more after every 20 | 2, and 1 more after every 10 |

**10 trainings of Speed count as one node** for the mastery.

**Two builds:** a monster whose home fits its Kin and its Element in all four things ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)) keeps two builds and changes between them; the same SP are spent a second time in the other.

## 7. Talent and the Special Pool

**Talent** is drawn when a monster spawns and seen when it is caught. Gifted has 1 more of its first strength for nothing (of Speed 10), Blessed of both.

| Talent | Nodes drawn from the pool | SP on top, once, when the special branch opens | Of 100 monsters |
|---|---|---|---|
| Common | 3 | 0 | 60 |
| Gifted | 4 | 15 | 30 |
| Blessed | 6 | 30 | 10 |

- **The special branch opens at Core,** at home only by a [Lotus Pool](../inner_world/inner_world.md#growing-at-home). Its nodes are drawn at spawn and seen from then on.
- **The pool holds own skills of other monsters alone,** in a weaker form: without upgrades and mastery, a body with a smaller leap in its stat.

## 8. The Monsters

The overview shows each. **An own mastery** is a strong skill of its own (without upgrades), a passive, a change to its own skill or something for its Statue (one more hit or Copy, Copies sooner or with 1 HP more).
