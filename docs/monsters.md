# Monsters

What a monster is made of and how it grows. The battle itself: [battle.md](battle.md).

- **This file owns** the two axes of a monster (Kin and Element), the rule every branch is built by, the shapes and upgrades of a skill, the Statue, talent, blueprint and the skills a monster carries.
- **Status: working values,** built and waiting for play; what is open stands in T70. Every name and number of the content is a draft.

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body: Scaled, Winged, Stone … | fixed for the monster; shared with every monster of that Kin |
| **Element** | the power: Fire, Water, Wood … | fixed for the monster; shared with every monster of that Element |
| **Its own skill** | a skill no other monster has: an announced attack that neither pushes nor pulls | the monster |
| **Start stats, look** | HP, AP, Tempo | the monster |
| **Talent, stat branch, blueprint, special branch** | what differs between two monsters of one kind | drawn when the single monster spawns, and seen when it is caught |

- **A monster is the mould of a Statue** whose Copies fight as it ([battle.md §2](battle.md#2-statue-and-copies)).
- **About 100 monsters** are the aim: 8 Kins by 8 Elements, with two monsters in some squares of that grid and none in others. Every Kin and every Element has at least one.
- **A monster starts with its own skill alone;** every other skill is taken with a rise. **Every own skill is an announced attack without a push or a pull,** as is a skill taught by an own mastery; they differ by shape, reach or a rush. Pushing and pulling are learned.

## 2. Kins

The Kin gives **what the body does for itself:** a passive for its Copies, body skills and the masteries.

| Kin | Passive | Skills (Qi Gathering, Foundation) | Masteries (one of three) |
|---|---|---|---|
| Scaled | Braced: 1 less damage from skills while its own announced attack waits | Ram, Charge | Juggernaut · Raptor · Stubborn |
| Winged | Aloft: cannot be held, and a Current does not carry it | Gust, Vault | Relentless · Evasive · Long Stride |
| Stone | Heavy: never moved more than 1 square | Shove, Slam | Stubborn · Steadfast · Juggernaut |
| Flora | Thorned Grasp: an enemy Copy it holds takes 1 | Snare, Thrash | Steadfast · Surefooted · Stubborn |
| Spirit | Bodiless: no damage from the skills of the Copies of its own side | Shift, Recall | Evasive · Steadfast · Surefooted |
| Swarm | Skitter: its first step of a turn costs nothing | Bite, Swarm Out | Fierce · Relentless · Long Stride |
| Beast | Blood Scent: 1 more damage to a Copy that has already lost HP | Maul, Pounce | Raptor · Fierce · Pack Leader |
| Aquatic | Barbed Grip: an enemy Copy it pulls takes 1 | Claw Grip, Whirlpool | Surefooted · Juggernaut · Fierce |

**The masteries:** Juggernaut: its skills push and pull 1 further · Stubborn: after it was pushed, pulled or carried, its first step of its next turn costs nothing · Raptor: its rushes deal 2 more · Evasive: 1 less damage from skills at once · Steadfast: 1 less from announced attacks · Fierce: 1 more damage at once · Relentless: each skill twice in a turn · Long Stride: a paid step carries one square further · Pack Leader: allies on the 4 squares around it deal 1 more at once · Surefooted: a Current does not carry it.

## 3. Elements

The Element gives **the skills of its power,** the first its announced attack, and **the Statue:** a trait and two paths ([§5](#5-the-statue)).

| Element | Skills (Qi Gathering: its announced attack; Foundation) | Statue trait | Statue paths |
|---|---|---|---|
| Fire | Blaze, Spark | Chosen Call | Host, Call |
| Water | Tidal Wave, Riptide | Wrath | Stone, Plinth |
| Wood | Lash, Gather | Bodyguard | Host, Stone |
| Earth | Landslide, Wall | Splinter | Stone, Host |
| Metal | Needle Rain, Slash | Retaliation | Stone, Call |
| Wind | Wind Blade, Squall | Far Call | Host, Plinth |
| Shadow | Wail, Feint | Last Call | Stone, Call |
| Thunder | Thunderstrike, Jolt | Fresh Call | Call, Plinth |

A trait that acts on a hit stands with the path of the Stone.

## 4. The Rule of the Branches

**Every skill has up to three upgrades,** the same for every monster that can learn it: one that makes it stronger, one that makes it wider or longer, and a twist (cheaper, or something of its own); a skill has fewer where a step makes no sense. The first opens with the skill, the second a stage later, the third two stages later.

**Twelve shapes in four families of three,** each family a ladder, the same for every skill: a shape upgrade is the next step, and every step holds the squares of the one before. A shape has a short name and a small picture.

| Family | First step | Second step | Third step |
|---|---|---|---|
| Ahead | Jab: the square ahead | Lance: a line of 2 | Pike: a line of 3 |
| Broad | Sweep: the 3 squares ahead | Swath: a block of 3 × 2 | Flood: a block of 3 × 3 |
| Far | Shot: the second square ahead | Volley: the second and third | Cross: a cross, two squares ahead |
| Around | Ring: the 4 squares around | Star: 2 squares in all 4 directions | Burst: every square within 2 steps |

Every skill may climb to the last step of its family.

**Two hits to a Statue** are rare: the Maw of the Mirefang deals them, and Thunderstrike by its last upgrade.

**Special shapes** stand on no ladder: a skill has one or not. Circle: the 8 squares around · Hammer: the square ahead and the 3 behind it · Claws: the 4 squares on the diagonals · Cup: 3 sides of the second square ahead, for terrain alone.

| Branch | Nodes | What stands in it |
|---|---|---|
| **Kin** | up to 11 | its passive (Qi Gathering) · 2 skills with their upgrades · 1 skill slot (Foundation) · at Immortal a mastery: **one of three,** the other two are gone for this monster |
| **Element** | up to 14 | its skills with their upgrades, the first an announced attack · its Statue: a trait and two paths ([§5](#5-the-statue)) |
| **The monster itself** | up to 5 | the 3 upgrades of its own skill · its own mastery (Immortal), **one of two:** a strong skill of its own, a passive, or a change to its own skill |
| **Stat branch** | 8 | HP, AP, Tempo and damage for all skills; one of four (Bulwark, Runner, Striker, Balanced), drawn |
| **Special branch** | 3 to 6 and the upgrades of its skills | drawn from the pool ([§7](#7-talent-and-the-special-pool)); opens at Core |

- **One home for every special thing;** the pool hands them out. Scaled: the rush that pushes · Winged: the leap over · Stone: the heavy push for little AP · Flora: holding · Spirit: marker and swap · Beast: damage near, with a pounce · Aquatic: pulls that hurt · Earth: Blocks · Water: Currents · Shadow: turning an announced attack · Fire: the widest announced area · Thunder: announced at a distance · Wind: the longest push and pull · Metal: damage near · Wood: AP saved for the next turn.
- **Stats stand in the stat branch only** (and a few in the pool): Kin and Element give no stat node. A stat node is named by its stat: Vitality (HP), Swiftness (Tempo), Drive (AP), numbered inside a branch.
- **A skill known from the start** needs no node; its upgrades open as for any skill.
- **More nodes than rises** is meant: 15 to 17 rises do not reach for all.

## 5. The Statue

A monster grows on two sides that **share its rises:** a rise spent on the Statue is missing for the Copies. The Statue stands in the Element branch and raises what the monster gives it ([battle.md §2](battle.md#2-statue-and-copies)): a trait at Foundation, one per Element (the overview of the game shows what each does), and two of four paths.

| Path | Foundation | Core | Immortal: its mastery |
|---|---|---|---|
| Stone | Firm Stone: the Statue stands 2 announced attacks | — | Unbroken Stone: it stands one more |
| Host | Vanguard: 2 Copies stand at the start | Third Copy: 3 Copies at one time | Lasting Copies: once the Statue has fallen, its Copies cannot be felled; the falling edge takes them all the same |
| Call | — | Quick Call: the missing Copies come after 1 round | Hale Call: its Copies have 1 HP more |
| Plinth | Loose Plinth: either side can push and pull the Statue, 1 square per action, in a row or alone | Sworn Plinth: only its own side moves it | Striding Plinth: it goes as far as the skill moves |

- **A path is a chain:** a node needs the one before it.
- **A path ends in a mastery, and a Statue takes one:** an Element walks two paths ([§3](#3-elements)), so the choice is one of two, among the paths walked to their end.
- **Its own side** is that of the Copy whose skill acts.

## 6. Growth

Four stages (Qi Gathering, Foundation, Core, Immortal) with 4 steps each, as for the tamer.

- **A monster starts with 3 rises:** it has begun to cultivate. **A step between two stages gives 1 rise,** 15 in all. A rise takes one node. A wild monster has spent its first 3 rises on skills, as far as one was open.
- **A stage opens the next tier of every branch** and adds the stats of the blueprint.
- **Skills carried beside its own:** 2 at Qi Gathering and Foundation, 3 at Core and Immortal; one more by the slot of its Kin, one more by the slot of the pool. **Its own skill is always with it and takes no place.** Which skills it carries is chosen before the battle.

**The stat blueprint** is drawn when a monster spawns, more often the one its Kin leans to:

| Blueprint | Foundation | Core | Immortal | Kins that lean to it |
|---|---|---|---|---|
| Sturdy | +2 HP | +2 HP | +2 HP | Scaled, Stone |
| Swift | +1 Tempo | +1 HP, +1 Tempo | +1 Tempo | Winged, Swarm, Beast |
| Tireless | +1 HP | +1 AP | +1 HP | Spirit |
| Even | +1 HP, +1 Tempo | +1 HP | +1 HP, +1 Tempo | Flora, Aquatic |

## 7. Talent and the Special Pool

**Talent** is drawn when a monster spawns and seen when it is caught.

| Talent | Nodes drawn from the pool | Rises on top, once, when the special branch opens | Of 100 monsters |
|---|---|---|---|
| Common | 3 | 0 | 60 |
| Gifted | 4 | 1 | 30 |
| Blessed | 6 | 2 | 10 |

- **The special branch opens at Core.** Its nodes are drawn at spawn from the whole pool and are seen from then on.
- **A node of the pool may shut out a Kin or an Element.** A skill of the pool brings its upgrades.
- **The pool** holds passives (Long Stride, Surefooted, Eager), a skill slot, stats (HP, AP, Tempo, damage), skills of its own (Tackle, Rend, Scurry, Swoop, Flare, Shade Step, Overdrive: two turns in the next round, Second Wind: ends the turn and fills its Tempo, Immortal) and the things that have a home, shut for the members of that home: Feint, Vault, Recall, Shift, Snare, Wall, Riptide, Gather.

## 8. The Monsters

| Monster | Kin | Element | Its own skill | Its mastery, one of two |
|---|---|---|---|---|
| Thornback | Scaled | Wood | Shell Spin: the squares around | 2 more damage · passive: Steadfast |
| Mirefang | Scaled | Water | Undertow: a line of 2 | skill: Maw, 2 hits to a Statue · 2 more damage |
| Galewing | Winged | Wind | Wingbeat: a block of 3 × 2 | skill: Dive, an announced rush · 2 more damage |
| Emberspit | Winged | Fire | Fire Spit: the second square ahead | skill: Firestorm, a cross at a distance · 2 more damage |
| Stoneward | Stone | Earth | Heave: a line of 2 | skill: Boulder, a line of 3 · 2 more damage |
| Hookvine | Flora | Wood | Hook: the second and third square ahead | passive: Barbed Grip · 2 more damage |
| Driftwisp | Spirit | Shadow | Ghost Wind: the second and third square ahead, for 1 AP | passive: Relentless · 2 more damage |
| Hivemite | Swarm | Metal | Burrow Charge: an announced rush | passive: Raptor · passive: Evasive |
| Emberfang | Beast | Fire | Searing Roar: the 3 squares ahead | 2 more damage · passive: Eager |
| Stormhorn | Beast | Thunder | Stampede: a long announced rush | 3 more damage · passive: Long Stride |
| Brinemaw | Aquatic | Water | Tail Sweep: the squares around | passive: Braced · 2 more damage |
