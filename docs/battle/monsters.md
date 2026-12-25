# Monsters

What a monster is made of and how it grows. The battle itself: [battle.md](battle.md).

- **This file owns** the two axes of a monster (Kin and Element), the rule every branch is built by, the shapes and upgrades of a skill, the Statue, talent, blueprint and the skills a monster carries.
- **Status:** the rules are decided and are the specification of the rebuild; the numbers are working values until played (T70). Every name and number of the content is a draft.

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body: Scaled, Winged, Stone … | fixed for the monster; shared with every monster of that Kin |
| **Element** | the power: Fire, Water, Wood … | fixed for the monster; shared with every monster of that Element |
| **Its own skill** | a skill no other monster has: an announced attack that neither pushes nor pulls | the monster |
| **Start stats, look** | HP, AP, Tempo | the monster |
| **Talent, stat branch, blueprint, special branch** | what differs between two monsters of one kind | drawn when the single monster spawns, and seen when it is caught |

- **A monster is the mould of a Statue** whose Copies fight as it ([battle.md §2](battle.md#2-statue-and-copies)).
- **64 monsters are built,** one per pair of Kin and Element; about 100 are the aim.
- **A monster starts with its own skill alone;** every other skill is taken with a rise. **Every own skill is an announced attack without a push or a pull,** as is a skill taught by an own mastery. They differ by shape, reach or a rush, and some do **one thing besides** when they act: hold the Copies struck, leave Blocks or Flows, or give their Copy 1 AP. Pushing and pulling are learned.
- **Start stats:** HP and Tempo add up to 6, with Tempo from 1 to 4; 3 AP, and 4 AP with a Tempo of 1 or 2. HP are the HP of a Copy.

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

**The masteries:** Juggernaut: its skills push and pull 1 further · Stubborn: after it was pushed, pulled or carried, 1 AP more in its next turn · Raptor: its rushes deal 2 more · Evasive: 1 less damage from skills at once · Steadfast: 1 less from announced attacks · Fierce: 1 more damage at once · Relentless: each skill twice in a turn · Long Stride: a paid step carries one square further · Pack Leader: allies on the 4 squares around it deal 1 more at once.

## 3. Elements

The Element gives **the skills of its power,** the first its announced attack, and **the Statue:** a trait and two paths ([§5](#5-the-statue)).

| Element | Skills (Qi Gathering: its announced attack; Foundation; Core) | Statue trait | Statue paths |
|---|---|---|---|
| Fire | Blaze, Spark, Flare | Kindle | Host, Call |
| Water | Tidal Wave, Riptide, Geyser | Wrath | Stone, Plinth |
| Wood | Lash, Gather, Second Wind | Bodyguard | Host, Stone |
| Earth | Landslide, Wall, Rampart | Splinter | Stone, Host |
| Metal | Needle Rain, Slash, Impale | Retaliation | Stone, Call |
| Wind | Wind Blade, Squall, Gale | Far Call | Host, Plinth |
| Shadow | Wail, Feint, Shade Step | Last Call | Stone, Call |
| Thunder | Thunderstrike, Jolt, Overdrive | Fresh Call | Call, Plinth |

**One trigger for the traits that answer:** an enemy Copy announces an attack whose squares hold the Statue (Kindle, Splinter, Retaliation, Last Call; Wrath lasts while such an attack waits). Bodyguard, Far Call and Fresh Call change how its Copies come and fall. The overview of the game shows what each trait does.

## 4. The Rule of the Branches

**Every skill has up to three upgrades,** the same for every monster that can learn it, most often one that makes it stronger, one that makes it wider or longer, and a twist (cheaper, or something of its own); a skill has fewer where a step makes no sense. The first opens with the skill, the second a stage later, the third two stages later.

**Twelve shapes in four families of three,** each family a ladder, the same for every skill: a shape upgrade is the next step, and every step holds the squares of the one before. A shape has a short name and a small picture.

| Family | First step | Second step | Third step |
|---|---|---|---|
| Ahead | Jab: the square ahead | Lance: a line of 2 | Pike: a line of 3 |
| Broad | Sweep: the 3 squares ahead | Swath: a block of 3 × 2 | Flood: a block of 3 × 3 |
| Far | Shot: the second square ahead | Volley: the second and third | Cross: a cross, two squares ahead |
| Around | Ring: the 4 squares around | Star: 2 squares in all 4 directions | Burst: every square within 2 steps |

A shape upgrade takes a skill one step up its family.

**Two hits to a Statue** are rare: the Maw of the Mirefang deals them, and Thunderstrike by its last upgrade.

**Special shapes** stand on no ladder: a skill has one or not. Circle: the 8 squares around · Hammer: the square ahead and the 3 behind it · Claws: the 4 squares on the diagonals · Cup: 3 sides of the second square ahead, for terrain alone.

| Branch | Nodes | What stands in it |
|---|---|---|
| **Kin** | up to 17 | its passive (Qi Gathering) · 3 skills with their upgrades · 1 skill slot (Foundation) · at Immortal a mastery, **one of three** |
| **Element** | up to 17 | its 3 skills with their upgrades, the first an announced attack · its Statue: a trait and two paths, at Immortal a mastery, **one of two** ([§5](#5-the-statue)) |
| **The monster itself** | up to 5 | the 3 upgrades of its own skill · its own mastery (Immortal), **one of two:** a skill of its own, a passive, a change to its own skill, or something for its Statue |
| **Stat branch** | 8 | 7 nodes of HP, AP, Tempo and damage, and at Immortal a mastery, **one of three;** one of four branches, drawn |
| **Special branch** | 5 to 9 and the upgrades of its skills | drawn from the pool ([§7](#7-talent-and-the-special-pool)); opens at Core; at Immortal a mastery, **one of those drawn** |

- **Every branch ends in a choice:** at Immortal it offers masteries, and the monster takes one, for no rise.
- **The masteries of the stat branches:** Bulwark: 4 HP · Steadfast · Evasive. Runner: 2 Tempo · Long Stride · Eager. Striker: 1 more damage of both kinds · 1 AP · Raptor. Balanced: 1 AP · 2 HP and 1 Tempo · 1 more damage of both kinds.
- **One home for every special thing;** the pool hands them out. Scaled: the rush that pushes · Winged: the leap over · Stone: the heavy push · Flora: holding · Spirit: marker and swap · Beast: damage near · Aquatic: pulls that hurt · Earth: Blocks · Water: Flows · Shadow: turning an attack · Fire: the widest announced area · Thunder: announced at a distance · Wind: the longest push · Metal: damage near · Wood: saved AP.
- **A mastery opens with 3 nodes learned in its branch,** an own one with every upgrade of its own skill; that of a Statue needs only the node before it. A working value, built in the inner world alone (T70).
- **Stats stand in the stat branch only** (and a few in the pool): Kin and Element give no stat node. A stat node is named by its stat: Vitality (HP), Swiftness (Tempo), Drive (AP), numbered inside a branch.
- **Far more nodes than can be learned** is meant: about 47 on average, of which about 10 are learned by the steps alone (§6).

## 5. The Statue

A monster grows on two sides that **share its rises:** a rise spent on the Statue is missing for the Copies. The Statue stands in the Element branch and raises what the monster gives it ([battle.md §2](battle.md#2-statue-and-copies)): a trait at Foundation, one per Element ([§3](#3-elements)), and two of four paths.

| Path | Foundation | Immortal: its mastery |
|---|---|---|
| Stone | Firm Stone (3 rises): the Statue stands 2 announced attacks | Unbroken Stone: it stands one more |
| Host | Third Copy (2 rises): 3 Copies at one time | Vanguard (3 rises): 2 Copies stand at the start |
| Call | Quick Call (2 rises): the missing Copies come after 1 round | Hale Call: its Copies have 2 HP more |
| Plinth | Sworn Plinth (1 rise): its own side can push and pull the Statue, 1 square per action; its own side is that of the Copy whose skill acts | Striding Plinth: it goes as far as the skill moves |

- **A node says its price:** most cost 1 rise and a mastery none; nodes of the Statue, and such masteries of the pool and of single monsters, may cost 2 or 3.
- **A path ends in a mastery that needs the node before it; a Statue takes one** of the paths walked.

## 6. Growth

Four stages (Qi Gathering, Foundation, Core, Immortal) with 4 steps each, as for the tamer.

- **Skill points (SP), a working value, built in the inner world, not in the battle (T70):** a rise is paid out as 15 SP, 225 in all; a node costs 20 SP for each rise named in this file, less by the monster's home ([inner_world.md §5](../inner_world/inner_world.md#5-buildings)). More SP are found in the overworld; which: not defined (T67).
- **A monster starts with 3 rises:** it has begun to cultivate. **Each step inside a stage gives 1 rise** (3 a stage; reaching a stage gives none): 12, with the 3 at the start 15 in all. What a node costs: [§5](#5-the-statue). A wild monster has spent its first 3 rises on skills, as far as one was open.
- **A stage opens the next tier of every branch** and adds the stats of the blueprint.
- **Skills carried beside its own:** 2 at Qi Gathering and Foundation, 3 at Core and Immortal; one more by the slot of its Kin, one more by the slot of the pool. **Its own skill is always with it and takes no place.** Which skills it carries is chosen before the battle.

**The stat blueprint** is drawn when a monster spawns, more often the one its Kin leans to:

| Blueprint | Foundation | Core | Immortal | Kins that lean to it |
|---|---|---|---|---|
| Sturdy | +2 HP | +2 HP | +2 HP | Scaled, Stone |
| Swift | +1 Tempo | +2 HP | +1 Tempo | Winged, Swarm, Beast |
| Tireless | +2 HP | +1 AP | +2 HP | Spirit |
| Even | +2 HP | +1 Tempo | +2 HP | Flora, Aquatic |

A stage adds one point. **A point of HP is 2 HP,** in a blueprint as in a Vitality node.

## 7. Talent and the Special Pool

**Talent** is drawn when a monster spawns and seen when it is caught.

| Talent | Nodes drawn from the pool | Masteries drawn from the pool | Rises on top, once, when the special branch opens | Of 100 monsters |
|---|---|---|---|---|
| Common | 3 | 2 | 0 | 60 |
| Gifted | 4 | 2 | 1 | 30 |
| Blessed | 6 | 3 | 2 | 10 |

- **The special branch opens at Core;** its masteries open at Immortal, and the monster takes one of them. All are drawn at spawn from the whole pool and are seen from then on.
- **A node of the pool may shut out a Kin or an Element.** A skill of the pool brings its upgrades.
- **The nodes of the pool:** passives (Long Stride, Surefooted, Eager), a skill slot, stats (HP, Tempo, damage), a skill of its own (Tackle) and skills that have a home in a Kin or an Element, shut for its members.
- **The masteries of the pool:** Overdrive (the skill) · 1 AP · Relentless · Juggernaut · Pack Leader · Fierce · Evasive · Steadfast · Deep Stone (the Statue stands one more attack) · Brood (one more Copy at one time).

## 8. The Monsters

The monsters stand in `godot/progression/data/monsters/`; the overview of the game shows each.

- **An own mastery** is a strong skill of its own (16 monsters have one, such as Maw, Dive, Firestorm; it has no upgrades), a passive, a change to its own skill (it holds, it gives 1 AP, 1 more damage) or something for its Statue (one more hit, one more Copy, 2 Copies at the start, Copies a round sooner, 1 HP more for its Copies).
