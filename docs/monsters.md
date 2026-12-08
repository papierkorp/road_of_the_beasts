# Monsters

What a monster is made of and how it grows. The battle itself: [battle.md](battle.md).

- **This file owns** the two axes of a monster (Kin and Element), the rule every branch is built by, the upgrades of a skill, talent, blueprint and the skills a monster carries.
- **Status: working values,** built and waiting for play; what is open stands in T66. Every name and number of the content is a draft.

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body: Scaled, Winged, Stone … | fixed for the monster; shared with every monster of that Kin |
| **Element** | the power: Fire, Water, Wood … | fixed for the monster; shared with every monster of that Element |
| **Its own skill** | a skill no other monster has: a push or a pull at once, with one thing of its own | the monster |
| **Start stats, one aura, look** | HP, AP, Tempo; one of the two auras of its Element | the monster |
| **Talent, stat branch, blueprint, special branch** | what differs between two monsters of one kind | drawn when the single monster spawns, and seen when it is caught |

- **About 100 monsters** are the aim: 8 Kins by 8 Elements, with two monsters in some squares of that grid and none in others. Every Kin and every Element has at least one.
- **A monster starts with its own skill alone;** every other skill is taken with a rise. **Every own skill is a push or a pull at once** with one thing of its own (its shape, its reach, a rush, some damage), so every monster can do from its first battle what the battle turns on.

## 2. Kins

The Kin gives **what the body does for itself:** a passive, body skills and the masteries.

| Kin | Passive | Skills (Qi Gathering, Foundation) | Masteries (one of three) |
|---|---|---|---|
| Scaled | Armoured: no collision damage when it is the one moved | Ram, Charge | Juggernaut · Ramming · Bulwark |
| Winged | Aloft: Harm Ground does not hurt it | Gust, Vault | Raptor · High Flight · Evasive |
| Stone | Heavy: never moved more than 1 square | Shove, Slam | Stubborn · Crushing · Steadfast |
| Flora | Barbed: a monster pushed into it takes 1 more | Thrash, Snare | Regrowth · Springfed · Bark |
| Spirit | Bodiless: no damage when a monster is pushed into it | Shift, Recall | Evasive · Steadfast · Untouchable |
| Swarm | Skitter: its first step of a turn costs nothing | Bite, Brood | Fierce · Relentless · Long Stride |
| Beast | Blood Scent: 1 more damage to a monster below half its HP | Maul, Pounce | Raptor · Fierce · Pack Leader |
| Aquatic | Barbed Grip: an enemy it pulls at once takes 1 | Claw Grip, Whirlpool | Surefooted · Springfed · Juggernaut |

**The masteries:** Juggernaut: its skills push and pull 1 further · Ramming: a monster its skills move into something takes 1 more collision damage · Stubborn: after it was pushed, pulled or carried, its first step of its next turn costs nothing · Bulwark: allies on the 4 squares around it take no collision damage · Raptor: its rushes deal 2 more · High Flight: no collision damage at all · Evasive: 1 less damage from skills at once · Steadfast: 1 less from announced attacks · Crushing: a monster pushed into it takes 2 more · Regrowth: heals 1 HP at the start of its turn below half its HP · Springfed: a Spring heals it 3 · Bark: 1 less from collisions and Harm Ground · Untouchable: Harm Ground does not hurt it, a Current does not carry it · Fierce: 1 more damage at once · Relentless: each skill twice in a turn · Long Stride: a paid step carries one square further · Pack Leader: allies on the 4 squares around it deal 1 more at once · Surefooted: a Current does not carry it.

## 3. Elements

The Element gives **what the monster radiates:** its aura, and the skills of that power.

| Element | Skills (Qi Gathering: its announced attack; Foundation) | Aura one | Aura two |
|---|---|---|---|
| Fire | Blaze, Spark | Frenzy: allies deal 1 more with skills at once | Scorch: an enemy that starts its turn in it takes 1 |
| Water | Tidal Wave, Riptide | Mire: an enemy pays 1 AP on top for a step that starts in it | Slick: an enemy pushed or pulled in it moves 1 further |
| Wood | Lash, Thornseed | Thorn Hide: an enemy that comes into it takes 1, whoever is moved ([battle.md §6](battle.md#6-auras)) | Lifesap: an ally that starts its turn in it heals 1 HP |
| Earth | Landslide, Wall | Ward: allies take 1 less damage | Bastion: allies take no collision damage |
| Metal | Needle Rain, Slash | Dread: enemies deal 1 less with their skills | Plating: allies take no damage from Harm Ground and Thorn Hide |
| Wind | Wind Blade, Squall | Tailwind: an ally that starts its turn in it has 1 AP more | Slipstream: an ally that starts its turn in it takes its first step for nothing |
| Shadow | Wail, Feint | Chill: an enemy that starts its turn in it has 1 AP less | Gloom: enemies push and pull 1 less |
| Thunder | Thunderstrike, Jolt | Static: an enemy that announces an attack in it takes 1 | Storm Call: allies deal 1 more with announced attacks |

**The stronger aura** counts 2 where the row says 1. Bastion: nor damage from Harm Ground and Thorn Hide · Plating: nor collision damage.

## 4. The Rule of the Branches

**Every skill has exactly three upgrades,** the same for every monster that can learn it: one that makes it stronger, one that makes it wider or longer, and a twist (cheaper, or something of its own). The first opens with the skill, the second a stage later, the third two stages later.

**Shapes stand on ladders,** the same for every skill: a wider shape is the next step and holds the squares of the one before. Breadth: the square ahead → the 3 ahead → a block of 3 × 2 → of 3 × 3 · Line: 2 → 3 → 4 · Distance: the second square → the second and third → a line of 3 → 4 · the cross → a block of 3 × 3 · Around: the 4 around → 2 in all 4 directions. **An announced attack has two steps of shape** in place of the twist; where its ladder ends it pushes further.

| Branch | Nodes | What stands in it |
|---|---|---|
| **Kin** | 11 | its passive (Qi Gathering) · 2 skills with 3 upgrades each · 1 skill slot (Foundation) · at Immortal a mastery: **one of three,** the other two are gone for this monster |
| **Element** | 10 | 2 skills with 3 upgrades each, the first its announced attack, so that a monster can announce from the start · the wider aura (Foundation) · the stronger aura (Immortal) |
| **The monster itself** | 4 | the 3 upgrades of its own skill · its own mastery (Immortal): a strong skill of its own, a passive, or a change to its own skill |
| **Stat branch** | 8 | HP, AP, Tempo and damage for all skills; one of four (Bulwark, Runner, Striker, Balanced), drawn |
| **Special branch** | 3 to 6 and the upgrades of its skills | drawn from the pool ([§6](#6-talent-and-the-special-pool)); opens at Core |

- **Where a skill belongs:** the Kin holds how a body moves and pushes; the Element what its power leaves on the board and how it strikes when announced. Each of the two skills of a branch is a plain one or one that is at home there.
- **One home for every special thing;** every other monster gets it from the pool only. Scaled: the rush · Winged: the leap over · Stone: the heaviest push · Flora: holding · Spirit: marker and swap · Swarm: Sprites · Beast: damage near, with a leap · Aquatic: pulling · Wood: Harm Ground and Springs · Earth: Blocks · Water: Currents · Shadow: turning an announced attack · Fire: the widest announced area · Thunder: announced at a distance · Wind: long pushes · Metal: damage near, in a line. An own skill may borrow from a foreign home. The pool has no limit.
- **Stats stand in the stat branch only** (and a few in the pool): Kin and Element give no stat node. A stat node is named by its stat: Vitality (HP), Swiftness (Tempo), Drive (AP), numbered inside a branch.
- **A skill a monster knows from the start** needs no node; its upgrades are open from the start.
- **More nodes than rises** is meant: about 36 to 39 nodes stand against 15 to 17 rises, and the overworld may give more rises. The branches are working material and change with play and measurement.

## 5. Growth

Four stages (Qi Gathering, Foundation, Core, Immortal) with 4 steps each, as for the tamer.

- **A monster starts with 3 rises:** it has begun to cultivate. **A step between two stages gives 1 rise,** 15 in all. A rise takes one node. A monster met in the wild has spent its first 3 rises on skills, as far as one was open; a tamer spends the rises of an own monster freely.
- **A stage opens the next tier of every branch** and adds the stats of the blueprint.
- **Skills carried beside its own:** 2 at Qi Gathering and Foundation, 3 at Core and Immortal; one more by the slot of its Kin, one more by the slot of the pool. **Its own skill is always with it and takes no place.** Which skills it carries is chosen before the battle.

**The stat blueprint** is drawn when a monster spawns, more often the one its Kin leans to:

| Blueprint | Foundation | Core | Immortal | Kins that lean to it |
|---|---|---|---|---|
| Sturdy | +2 HP | +2 HP | +2 HP | Scaled, Stone |
| Swift | +1 Tempo | +1 HP, +1 Tempo | +1 Tempo | Winged, Swarm, Beast |
| Tireless | +1 HP | +1 AP | +1 HP | Spirit |
| Even | +1 HP, +1 Tempo | +1 HP | +1 HP, +1 Tempo | Flora, Aquatic |

## 6. Talent and the Special Pool

**Talent** is drawn when a monster spawns and seen when it is caught.

| Talent | Nodes drawn from the pool | Rises on top, once, when the special branch opens | Of 100 monsters |
|---|---|---|---|
| Common | 3 | 0 | 60 |
| Gifted | 4 | 1 | 30 |
| Blessed | 6 | 2 | 10 |

- **The special branch opens at Core.** Its nodes are drawn at spawn from the whole pool and are seen from then on.
- **A node of the pool may shut out a Kin or an Element.** A skill of the pool brings its three upgrades.
- **The pool** holds passives (Long Stride, Surefooted, Eager, Regrowth), a skill slot, stats (HP, AP, Tempo, damage), skills of its own (Tackle, Thornspit, Rend, Wellspring, Scurry, Swoop, Flare, Shade Step, Gather: AP now for more in the next turn, Overdrive: two turns in the next round, Second Wind: ends the turn and fills its Tempo, Immortal) and the things that have a home, shut for the members of that home: Feint, Vault, Brood, Recall, Shift, Snare, Wall, Riptide.

## 7. The Monsters

| Monster | Kin | Element | Aura | Its own skill (at once) | Its mastery |
|---|---|---|---|---|---|
| Thornback | Scaled | Wood | Thorn Hide | Shell Spin: the squares around, pushes 2 outward | passive: Bristling, its Thorn Hide also hurts the enemies it steps to |
| Mirefang | Scaled | Water | Mire | Undertow: a line of 2, pulls | skill: Maw, announced, the heaviest blow |
| Galewing | Winged | Wind | Tailwind | Wingbeat: a block of 3 × 2, pushes | skill: Dive, an announced rush |
| Emberspit | Winged | Fire | Scorch | Fire Spit: the second square ahead, pushes | skill: Firestorm, announced, a cross at a distance |
| Stoneward | Stone | Earth | Ward | Heave: a line of 2, pushes 2 | skill: Boulder, announced, a line of 3 |
| Hookvine | Flora | Wood | Lifesap | Hook: pulls from a distance | passive: Barbed Grip |
| Driftwisp | Spirit | Shadow | Chill | Ghost Wind: pushes from a distance, for 1 AP | passive: Relentless |
| Hivemite | Swarm | Metal | Dread | Burrow Charge: a rush that pushes 2 | change: the rush reaches 2 further |
| Emberfang | Beast | Fire | Frenzy | Searing Roar: the 3 squares ahead, pushes 2 | change: 2 more damage |
| Stormhorn | Beast | Thunder | Static | Stampede: a long rush that pushes 2 | change: 3 more damage |
| Brinemaw | Aquatic | Water | Slick | Tail Sweep: the squares around, pushes outward | change: pushes 2 further |

Names and looks for the other squares of the grid stand with the picture prompts ([concept_art/monsters.md](concept_art/monsters.md)); they are no rule.

Every skill, upgrade, node and number is a file under `godot/data`; the overview of the game shows them all.
