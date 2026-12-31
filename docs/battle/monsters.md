# Monsters

What a monster is and how it grows. The battle: [battle.md](battle.md).

- **Status:** built; all of it working values that can change until played (T122).

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body, and **position:** who stands where | fixed; shared with every monster of that Kin |
| **Element** | the power, and **the announced attack** | fixed; shared with every monster of that Element |
| **Its signature skill** | what no other monster has | the monster |
| **Talent, aptitude and foreign skills** | what differs between two of one kind | drawn at spawn, seen when it is caught |
| **Training and equipment** | how it is played | chosen by the player, changed for nothing ([§6](#6-growth)) |

- **A monster is the mould of a Statue** whose Copies fight as it ([battle.md §2](battle.md#2-statue-and-copies)).
- **129 monsters:** two for each pair of Kin and Element, and Voidgazer of the Void, which has no Element.
- **Two attacks:** the Element gives the announced attack, which can hit a guarded Statue; the Kin gives the Strike, which hurts Copies at once and takes 1 Power from an exposed Statue. A species knows one from the start; the other is a Minor. By its signature skill it may have both ways, or the same way twice. A monster always carries one.
- **A signature skill is of one of four kinds:** a hunter of Statues (one more announced attack, of an odd shape) · a hunter of Copies (damage at once, as much as a Strike, or 1 under a condition) · a body (more of a stat) · a trick (a rule of its own). The two monsters of a pair are of different kinds.
- **Every species begins alike:** 2 HP, 2 AP, 1 Movement, 1 Power. Its Speed, 1 to 100, is its own.
- **One Statue, one Copy.** Only a few own masteries and the Split of the Swarm bring a second.

## 2. Kins

The Kin says **who stands where:** a Strike, a passive and three skills of position, one of them no other Kin has. Those three deal no damage.

**The Strike:** 2 AP, once a turn, at once, damage and exposure by [battle.md §5](battle.md#5-skills).

| Kin | Strike | What it does |
|---|---|---|
| Scaled | Fang Rush | runs up to 2 squares and strikes who is next |
| Winged | Talon Pass | strikes ahead, then has 1 free step |
| Stone | Stone Fist | strikes ahead and pushes 1 |
| Flora | Thorn Whip | strikes a line of 2 |
| Spirit | Ghost Touch | strikes the 3 squares ahead |
| Swarm | Thousand Stings | strikes the 4 squares around |
| Beast | Tear Down | strikes ahead and takes the square of who falls |
| Aquatic | Dragging Bite | strikes the first on a line of 2 and pulls it 1 |
| Void | Rift | strikes ahead |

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

**The Void is an exception:** no Element; it holds a waiting attack back a turn (Stasis), takes it over (Usurp) or nails it to its squares (its passive Fixed Point); its signature skill chooses its direction only as it acts. Its Kin gives its Statue Last Call.

## 3. Elements

The Element gives **the announced attack:** 2 AP, 2 damage, the second step of its family of shapes ([§4](#4-pools-and-shapes)), Water the third; Shadow begins with the first and 1 damage. Its two more skills deal no damage. It also offers **the Statue** a trait ([§5](#5-the-statue)).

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
| **Its own** | up to 8 | up to four shared arts · two upgrades of its signature skill · one of its two masteries (Immortal) |
| **Kin** | 9 plus a missing Strike for ordinary Kins | three skills · two upgrades · three upgrades of its Strike · its passive |
| **Element** | 7 plus a missing attack | two skills · four upgrades · a trait for its Statue ([§5](#5-the-statue)) |
| **Foreign** | 1 to 3 | signature skills of other monsters ([§7](#7-talent-and-foreign-skills)); one at most is taken |

- **An upgrade of a pool goes on a skill the player chooses:** one of the Element on any announced attack, one of the Kin on its Strike or any skill that moves someone. A skill takes three upgrades at most, those of its own among them.
- **The upgrades of a Strike:** a wider shape or 1 square further (Minor), and damage ([§6](#6-growth)); damage goes on an instant signature attack too.
- **The upgrades of an Element:** a change of its own, a wider shape (Water: a longer Flow), two damage upgrades. **Those of a Kin:** more push or a wider shape, and an effect besides. The card names them.
- **A mastery** changes how the monster is played; it costs a Major. Each species has two and takes one.

**Twelve shapes in four families of three,** each a ladder: a shape upgrade is the next step and holds the squares of the one before.

| Family | First step | Second step | Third step |
|---|---|---|---|
| Ahead | Jab: the square ahead | Lance: a line of 2 | Pike: a line of 3 |
| Broad | Sweep: the 3 squares ahead | Swath: a block of 3 × 2 | Flood: a block of 3 × 3 |
| Far | Shot: the second square ahead | Volley: the second and third | Cross: a cross, two squares ahead |
| Around | Ring: the 4 squares around | Star: 2 squares in all 4 directions | Burst: every square within 2 steps |

**Special shapes** stand on no ladder. Circle: the 8 squares around · Hammer: the square ahead and the 3 behind it · Claws: the 4 squares on the diagonals · Hook: 3 squares ahead and 1 to the side · Cup: 3 sides of the second square ahead, for terrain alone. Signature skills have more; their cards name the squares.

## 5. The Statue

The pool of the Element holds one trait for the Statue ([§3](#3-elements)). It takes no slot and is there for whoever plays from the Statue.

## 6. Growth

New monsters of the eight test species use the [drawn tree](drawn_tree.md) for attacks and learning. The learning rules below apply to monsters without a tree.

Four stages of four steps. Lower and High give a Minor, Middle a training, the breakthrough a Major with the growth and the slot of the next stage; the last step, Immortal Completion, gives the fourth Major. In all 8 Minors, 4 trainings, 4 Majors.

**A step** of a stat is 2 HP, 1 Movement, 1 AP or 1 Power. **At most** a monster has 10 HP, 3 Movement, 5 AP and 4 Power, whatever gives it; what goes beyond is lost.

**Natural growth** is the same for all: Foundation 1 HP, Core 1 HP and 1 AP, Immortal 1 HP. **Aptitude** is permanent, drawn with the species' weights, and gives one step of its stat at Foundation. The values below are HP / AP / Movement / Power before training and skills. Stat bonuses of the innate body start at Foundation. Its other traits work from birth.

| Aptitude | Its step | Qi Gathering | Foundation | Core | Immortal |
|---|---|---|---|---|---|
| Guardian | 2 HP | 2/2/1/1 | 5/2/1/1 | 6/3/1/1 | 7/3/1/1 |
| Hunter | 1 Movement | 2/2/1/1 | 3/2/2/1 | 4/3/2/1 | 5/3/2/1 |
| Strategist | 1 AP | 2/2/1/1 | 3/3/1/1 | 4/4/1/1 | 5/4/1/1 |
| Keeper | 1 Power | 2/2/1/1 | 3/2/1/2 | 4/3/1/2 | 5/3/1/2 |

**Training:** one step on a stat, or a trade: two steps on one stat for one step of another. Any of them can be chosen at every training. A trade is paid from natural stats and training alone, down to the start (2 HP, 2 AP, 1 Movement, 1 Power); nothing is trained beyond the most a stat can be at Immortal. A training can wait. A [Training Ground](../inner_world/inner_world.md#growing-at-home) can support two additional choices.

**Damage** against Copies can rise by one as a Minor from Foundation and by one as a Major, for the Strike and the announcement alike. Power loss is separate.

**Speed** is not trained. Some upgrades add or take up to 3 while the monster carries their skill.

**Learning.** A Minor is a skill or an ordinary upgrade, a Major the mastery, a strong passive, the Statue trait or 1 more damage. An upgrade needs a skill the monster knows. Common, Gifted and Blessed draw up to 2, 3 and 4 options; a home can add one and favour pools. Only what can work now is offered: a passive only while a passive place is free. **Fixed places** stand beside the draw: the first Minor offers every skill of its Kin, the third Minor the missing basic attack and every fitting upgrade of the Strike and the Element, a Major from Immortal on its two masteries. Where nothing can work, the choice waits. The same choice shows the same draw; what was declined can return. Forgetting gives the choice back and takes its upgrades along.

**Battle slots.** Start with three active and one passive. Its signature skill always takes an active one if it is a card; as a passive it takes none, nor do its upgrades, its mastery and the trait of its Statue. The player fills the others from storage and cannot put the last attack away. Foundation adds an active slot, Core a passive and Immortal an active. Very good feng shui adds a flexible slot. Change equipment on the card. A caught monster keeps its rank and learned entries.

**One monster, several ways:** the same species can hunt Copies with its Strike or hit Statues with its announced attack. Seventeen species, every Kin and Element among them, have a preset for each in the setup.

**Two builds:** a monster whose home fits ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)), or that is bound to the Heart, keeps two builds and changes between them.

## 7. Talent and Foreign Skills

**Talent** is drawn when a monster spawns and seen when it is caught. It widens the skill draws ([§6](#6-growth)) and the choice of foreign skills, never the stats; a monster takes **one** foreign skill at most.

| Talent | Foreign skills to choose from | Of 100 monsters |
|---|---|---|
| Common | 1 | 60 |
| Gifted | 2 | 30 |
| Blessed | 3 | 10 |

- **A foreign skill** is the signature skill of another monster in a weaker form: without its upgrades and mastery, a body with a smaller leap in its stat.
- **A Lotus Pool in the zone of an Element** adds the two skills of that Element to choose from ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)).

## 8. The Monsters

The overview shows each. **An own mastery** is a skill (without upgrades), a passive, a change to its signature skill or something for its Statue (more Power, safety beside it, a second Copy, Copies sooner or with more HP).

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
