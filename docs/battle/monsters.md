# Monsters

What a monster is made of and how it grows. The battle itself: [battle.md](battle.md).

- **This file owns** the two axes of a monster (Kin and Element), the rule every branch is built by, the shapes and upgrades of a skill, the Statue, talent and the skills a monster carries.
- **Status:** the rules are decided and are the specification of the rebuild; the numbers are working values until played (T70). Every name and number of the content is a draft.

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body: Scaled, Winged, Stone … | fixed for the monster; shared with every monster of that Kin |
| **Element** | the power: Fire, Water, Wood … | fixed for the monster; shared with every monster of that Element |
| **Its own skill** | a skill no other monster has: an announced attack that neither pushes nor pulls | the monster |
| **Start stats, look** | HP, AP, Movement, Speed | the monster |
| **Talent, stat branch, special branch** | what differs between two monsters of one kind | drawn when the single monster spawns, and seen when it is caught |

- **A monster is the mould of a Statue** whose Copies fight as it ([battle.md §2](battle.md#2-statue-and-copies)).
- **64 monsters are built,** one per pair of Kin and Element; the aim is about 100.
- **A monster starts with two skills:** the first of its Kin, which acts at once, and its own; every other skill is a node to learn. **Every own skill is an announced attack without a push or a pull,** as is a skill taught by an own mastery. They differ by shape, reach or a rush, and some do **one thing besides** when they act: hold the Copies struck, leave Blocks or Flows, or give their Copy 1 AP.
- **Start stats:** HP and Movement add up to 6, with Movement from 1 to 4; 3 AP, and 4 AP with a Movement of 1 or 2. Speed is 4 to 72, no two monsters alike. HP are the HP of a Copy.

## 2. Kins

The Kin gives **what the body does for itself:** a passive for its Copies, body skills and the masteries.

| Kin | Passive | Skills (Qi Gathering, Foundation, Core) | Masteries (one of three) |
|---|---|---|---|
| Scaled | Braced: while its own attack waits, 1 less damage and moved 1 square at most | Ram, Charge, Rampage | Juggernaut · Raptor · Stubborn |
| Winged | Aloft: not held, not carried, a paid step carries 2 squares | Gust, Vault, Swoop | Relentless · Evasive · Juggernaut |
| Stone | Heavy: moved 1 square at most, 1 less damage at once | Shove, Slam, Quake | Stubborn · Steadfast · Juggernaut |
| Flora | Thorned Grasp: an enemy Copy it holds takes 1 | Snare, Thrash, Briar | Steadfast · Stubborn · Relentless |
| Spirit | Bodiless: no damage from its own side | Shift, Recall, Poltergeist | Evasive · Steadfast · Stubborn |
| Swarm | Skitter: its first two steps of a turn cost nothing | Bite, Swarm Out, Scurry | Fierce · Relentless · Long Stride |
| Beast | Blood Scent: 1 more damage to a hurt Copy | Maul, Pounce, Rend | Raptor · Fierce · Pack Leader |
| Aquatic | Barbed Grip: an enemy Copy it pulls takes 1 | Claw Grip, Whirlpool, Maelstrom | Juggernaut · Fierce · Evasive |

**What each mastery does** stands in the overview of the game.

## 3. Elements

The Element gives **the skills of its power,** the second its announced attack, and **the Statue:** a trait and two paths ([§5](#5-the-statue)).

| Element | Skills (Qi Gathering; Foundation: its announced attack; Core) | Statue trait | Statue paths |
|---|---|---|---|
| Fire | Spark, Blaze, Flare | Kindle | Host, Call |
| Water | Riptide, Tidal Wave, Geyser | Wrath | Stone, Plinth |
| Wood | Gather, Lash, Second Wind | Bodyguard | Host, Stone |
| Earth | Wall, Landslide, Rampart | Splinter | Stone, Host |
| Metal | Slash, Needle Rain, Impale | Retaliation | Stone, Call |
| Wind | Squall, Wind Blade, Gale | Far Call | Host, Plinth |
| Shadow | Feint, Wail, Shade Step | Last Call | Stone, Call |
| Thunder | Jolt, Thunderstrike, Overdrive | Fresh Call | Call, Plinth |

**One trigger for the traits that answer:** an enemy Copy announces an attack whose squares hold the Statue (Kindle, Splinter, Retaliation, Last Call; Wrath lasts while such an attack waits). Bodyguard, Far Call and Fresh Call change how its Copies come and fall. The overview of the game shows what each trait does.

## 4. The Rule of the Branches

**Every skill has up to three upgrades,** the same for every monster that can learn it, most often one that makes it stronger, one that makes it wider or longer, and a twist (cheaper, or something of its own); a skill has fewer where a step makes no sense. The first opens with the skill, the second a stage later, the third two stages later.

**Twelve shapes in four families of three,** each family a ladder, the same for every skill: a shape upgrade is the next step, and every step holds the squares of the one before.

| Family | First step | Second step | Third step |
|---|---|---|---|
| Ahead | Jab: the square ahead | Lance: a line of 2 | Pike: a line of 3 |
| Broad | Sweep: the 3 squares ahead | Swath: a block of 3 × 2 | Flood: a block of 3 × 3 |
| Far | Shot: the second square ahead | Volley: the second and third | Cross: a cross, two squares ahead |
| Around | Ring: the 4 squares around | Star: 2 squares in all 4 directions | Burst: every square within 2 steps |

**Two hits to a Statue** are rare: Maw deals them, and Thunderstrike by its last upgrade.

**Special shapes** stand on no ladder: a skill has one or not. Circle: the 8 squares around · Hammer: the square ahead and the 3 behind it · Claws: the 4 squares on the diagonals · Cup: 3 sides of the second square ahead, for terrain alone.

| Branch | Nodes | What stands in it |
|---|---|---|
| **Kin** | up to 16 | its passive (Qi Gathering) · 3 skills, the first known from the start, with their upgrades · 1 skill slot (Foundation) · at Immortal a mastery, **one of three** |
| **Element** | up to 17 | its 3 skills with their upgrades, the second an announced attack · its Statue: a trait and two paths, at Immortal a mastery, **one of two** ([§5](#5-the-statue)) |
| **The monster itself** | up to 5 | the 3 upgrades of its own skill · its own mastery (Immortal), **one of two:** a skill of its own, a passive, a change to its own skill, or something for its Statue |
| **Stat branch** | 8 | 7 nodes of HP, AP, Movement, Speed and damage, and at Immortal a mastery, **one of three;** one of four branches, drawn |
| **Special branch** | 5 to 9 and the upgrades of its skills | drawn from the pool ([§7](#7-talent-and-the-special-pool)); opens at Core; at Immortal a mastery, **one of those drawn** |

- **Every branch ends in a choice:** at Immortal it offers masteries, and the monster takes one, for no skill points but where it says a price.
- **One home for every special thing;** the pool hands them out. Scaled: the rush that pushes · Winged: the leap over · Stone: the heavy push · Flora: holding · Spirit: marker and swap · Beast: damage near · Aquatic: pulls that hurt · Earth: Blocks · Water: Flows · Shadow: turning an attack · Fire: the widest announced area · Thunder: announced at a distance · Wind: the longest push · Metal: damage near · Wood: saved AP.
- **A mastery opens with 3 nodes learned in its branch,** an own one with 1 upgrade of its own skill; that of a Statue needs only the node before it. A working value.
- **Stats stand in the stat branch only** (and a few in the pool): Kin and Element give no stat node. Vitality is HP, Swiftness Movement, Quickness 10 Speed, Drive AP. Speed is raised in the stat branch alone.
- **Far more nodes than can be learned** is meant: about 46 on average without the masteries, of which about 10 are learned at the full price, about 16 at the lowest (reckoned, §6).

## 5. The Statue

A monster grows on two sides that **share its skill points:** what is spent on the Statue is missing for the Copies. The Statue stands in the Element branch and raises what the monster gives it ([battle.md §2](battle.md#2-statue-and-copies)): a trait at Foundation, one per Element ([§3](#3-elements)), and two of four paths.

| Path | Foundation | Immortal: its mastery |
|---|---|---|
| Stone | Firm Stone (60 SP): the Statue stands 2 announced attacks | Unbroken Stone (60 SP): it stands one more; 3 hits are the exception |
| Host | Third Copy (40 SP): 3 Copies at one time | Vanguard (60 SP): 2 Copies stand at the start |
| Call | Quick Call (40 SP): the missing Copies come after 1 round | Hale Call: its Copies have 2 HP more |
| Plinth | Sworn Plinth (20 SP): its own side can push and pull the Statue, 1 square per action; its own side is that of the Copy whose skill acts | Striding Plinth: it goes as far as the skill moves |

- **What raises a Statue by hits or Copies** costs 40 or 60 SP ([§6](#6-growth)), masteries of the pool and of single monsters too.
- **A path ends in a mastery that needs the node before it; a Statue takes one** of the paths walked.

## 6. Growth

Four stages (Qi Gathering, Foundation, Core, Immortal) with 4 steps each, as for the tamer.

- **Skill points (SP)** are the one currency of growth, for monsters and the tamer, in the battle and in the overworld alike; a working value. A new monster has 30; **each step inside a stage gives 15** (45 a stage; reaching a stage gives none): 210 in all. More SP are found in the overworld; which: not defined (T67).
- **A node has one of five prices,** by what it does; a mastery is free but where it raises the Statue by hits or Copies. Each of two things of the monster's home takes a fifth off ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)):

| Price | What costs it | Full | One help | Both |
|---|---|---|---|---|
| Small | more damage of announced skills, a longer push or reach | 15 | 12 | 9 |
| Normal | a skill, a shape, a cheaper skill, more damage of one skill at once, a passive, HP, Movement, Speed | 20 | 16 | 12 |
| Strong | AP, a skill slot, more damage of all skills at once | 30 | 24 | 18 |
| Great | Third Copy, Quick Call and their like | 40 | 32 | 24 |
| Greatest | a hit more, a Copy more at the start | 60 | 48 | 36 |

- **A wild monster and one of another tamer** pay the full price; their first 3 nodes teach skills, as far as one is open.
- **A stage opens the next tier of every branch** and adds what its stat branch says (below).
- **Skills carried beside its own:** 2 at Qi Gathering and Foundation, 3 at Core and Immortal; one more by the slot of its Kin, one more by the slot of the pool. **Its own skill is always with it and takes no place;** the first skill of its Kin takes one. Which skills it carries is chosen before the battle.

**What the stages add** comes from the stat branch the monster was drawn with, without a price (a draft, as are the start stats and Speed of each monster):

| Stat branch | Foundation | Core | Immortal |
|---|---|---|---|
| Bulwark | +2 HP | +2 HP | +2 HP |
| Runner | +1 Movement | +2 HP | +1 Movement |
| Striker | +2 HP | +1 AP | +2 HP |
| Balanced | +2 HP | +1 Movement | +2 HP |

**A point of HP is 2 HP,** here as in a Vitality node.

## 7. Talent and the Special Pool

**Talent** is drawn when a monster spawns and seen when it is caught.

| Talent | Nodes drawn from the pool | Masteries drawn from the pool | SP on top, once, when the special branch opens | Of 100 monsters |
|---|---|---|---|---|
| Common | 3 | 2 | 0 | 60 |
| Gifted | 4 | 2 | 15 | 30 |
| Blessed | 6 | 3 | 30 | 10 |

- **The special branch opens at Core,** at home only by a [Lotus Pool](../inner_world/inner_world.md#growing-at-home); its masteries, of which it takes one, open at Immortal. All are drawn at spawn and seen from then on.
- **A node of the pool may shut out a Kin or an Element.** A skill of the pool brings its upgrades.
- **The nodes of the pool:** passives, a skill slot, stats, a skill of its own (Tackle) and skills that have a home in a Kin or an Element, shut for its members.

## 8. The Monsters

The monsters stand in `godot/progression/data/monsters/`; the overview of the game shows each.

- **An own mastery** is a strong skill of its own (without upgrades), a passive, a change to its own skill (it holds, it gives 1 AP, 1 more damage) or something for its Statue (one more hit, one more Copy, 2 Copies at the start, Copies a round sooner, 1 HP more for its Copies).
