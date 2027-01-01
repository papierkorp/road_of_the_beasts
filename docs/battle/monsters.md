# Monsters

What a monster is, the mould of [Statue and Copies](battle.md#2-statue-and-copies), and how it grows.

- **Status:** built; all of it working values that can change until played (T130).

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body: **who stands where** | fixed; shared with every monster of that Kin |
| **Element** | the power: **what the effect is** | fixed; shared with every monster of that Element |
| **Its own thing** | what no other monster has; most have none | its species |
| **Its two basic skills, its tree and its talent** | what differs between two of one kind | drawn at spawn, seen when it is caught ([§6](#6-growth)) |
| **The choices in its tree** | how it is played | made by the player |

- **129 monsters:** two for each pair of Kin and Element, and Voidgazer of the Void, which has no Element.
- **Few basic skills for all** (below). A Kin and an Element hold no attacks, only what goes onto the basic skills: marks and upgrades; besides passives, masteries, for some a card.
- **Its own thing** is a ◆ announced attack, another ● card or a ○ passive. It bears no mark and has its own upgrades.
- **Every species begins with** 2 HP, 2 AP, 1 Movement, 1 Power. Its Speed, 1 to 100, is its own.
- **One Statue, one Copy.** Only a few masteries bring a second.

**The five basic skills,** without a mark; no monster has one so:

| Skill | AP | Squares | What it does |
|---|---|---|---|
| ▲ **Strike** | 2 | the square ahead | at once: 1 damage; 1 Power from an exposed Statue |
| ◆ **Surge** | 2 | the square ahead | announced: 2 damage; 1 Power from a Statue |
| ● **Push** | 1 | the square ahead | pushes 1 |
| ● **Pull** | 1 | the second square ahead | pulls 1 |
| ● **Move** | 1 | up to 2 straight | its own Copy goes there, over Statues; a Flow takes it in and ends the Move |

## 2. Kins

A mark is the same word on every card, and its second step (II) is more of the same.

| Kin | Theme | Mark | On Strike, Push, Pull | On the Surge | On the Move |
|---|---|---|---|---|---|
| Beast | goes along with whoever it moves | Charging | Strike and Push push 1 and follow; Pull goes back a square and takes it along | as the Strike, as it acts | pushes who is in the way 1 |
| Winged | strikes and is gone | Flitting | then 1 free step | a free step after announcing | then 1 free step |
| Scaled | comes from afar, in a line | Running | first runs up to 2 | first runs up to 2 | through others |
| Stone | stays, shoves others off | Shoving | pushes 1, a Push 2; not on Pull | no mark | pushes who is ahead at the end 1 |
| Flora | acts from its Statue | Rooted | from its Statue, if it reaches no enemy from its own square | nothing moves its Copy while it waits | may jump to its Statue first and go on from there |
| Spirit | trades places | Trading | changes places with who it hits, a Push in place of pushing | no mark | who stands where it ends goes to where it began |
| Swarm | again and again | Swarming | twice a turn, each time for its AP; II: three times | the nearest other own Copy goes 1 as it announces | twice a turn; II: three times |
| Aquatic | draws others in | Dragging | 1 square further, pulls 1 more; not on Push | 1 further, pulls 1 | who stands behind it comes along |
| Void | nails a waiting attack | Nailing | a waiting attack of who it hits stays on its squares | the same | through others |

**The Void** has no Element. It alone can hold a waiting attack back a turn (Stasis) or take it over (Usurp).

## 3. Elements

| Element | Theme | Mark | On Strike, Push, Pull | On the Surge | On the Move |
|---|---|---|---|---|---|
| Fire | wider | Wide | the squares left and right too | the same | its next attack is one size larger |
| Wind | further | Reaching | 1 square further | the same | 1 square further |
| Water | leaves the ground moving | Flowing | a Flow under who it hits | Flows on its squares once it has acted | a Flow where it began |
| Earth | leaves something in the way | Walling | a Block beside the square it stood on | the same as it announces | a Block where it began |
| Wood | grows | Growing | 1 HP, twice a battle | the same as it announces | the same |
| Shadow | cannot be hurt | Covered | Cover: twice a battle on a Strike, once on Push and Pull | twice, as it announces | once a battle |
| Metal | hurts who comes near | Thorned | Thorns beside it until its next turn | while it waits | until its next turn |
| Thunder | stores AP, is sooner | Crackling | 1 AP more in its next turn, twice a battle | 20 Speed next round | 1 AP more in its next turn, twice a battle |

The effects: [battle.md §5](battle.md#5-skills).

## 4. Pools and Shapes

**Growth never adds a rule to the battle.** Every mark, upgrade, passive, mastery and own thing is put together from what the battle knows, and can be said as one line: **what** ([battle.md §5](battle.md#5-skills)) · **on whom** · **when** · **how long or how often**. What needs more is dropped, or argued first as a change of the battle. `progression/definitions/nx_kit.gd` sorts every word of the data so.

**What a card does can be read on the board:** no damage or gain that depends on a condition (“1 more if …”), and no attack that goes on from who it struck to another.

**A pool** is what one Kin or one Element holds. The tree of a monster is drawn from the two of its own, and from its own thing; **never from those it does not have.**

| In a pool | What it is |
|---|---|
| **Mark** | on a card from the start, or put by an upgrade onto a card with the mark of the other side |
| **II** | the second step, for cards that bore the mark when they were learned |
| **Upgrades** | 4 to 6 more, for one basic skill or several: damage, distance, a wider shape, heavy (a Surge, from Core on: 1 AP and 1 damage more, 2 Power) |
| **Cards** | Water, Earth, Wood, Metal, Wind, Flora: one that lays terrain or strengthens its own Copy; no marks, no upgrades |
| **Passives** | one, Scaled two |
| **Masteries** | two |

**Every upgrade changes the Speed of its monster** by −3 to +3, those of the own thing too; a mark only when it is put on by an upgrade. Body knots, passives and masteries change none, and no pool is fast or slow as a whole.

| What an upgrade gives | Speed |
|---|---|
| heavy | −3 |
| 1 damage more | −2 |
| a larger shape | −1 |
| a push, a pull, a step or a run, or more of it | +1 |
| 1 AP less, or something for the next turn: AP, Speed, a larger attack | +2 |
| a leap: over Blocks, to its Statue, beside an own Copy | +3 |
| everything else, and the marks that only widen or lengthen | 0 |

**Shapes of a basic skill:** it grows in one direction only, that of its first step: **wider** (3 squares side by side, then 3 × 2, then 3 × 3), **longer** (a line of 2, then 3) or **around** (the 4 squares, then 2 in each of the 4 directions, then every square within 2). A Pull does the same from the second square.

**Own things** have the same families, one more (Far: the second square ahead, the second and third, a cross) and special ones; the overview draws all.

## 5. The Statue

A few masteries give the Statue more Power, a second Copy, or Copies sooner.

- **A second Copy has a price:** the Copies of a monster with such a mastery have at most 3 HP and 1 AP less (draft).
- **Moving own Statues,** 1 square per action: with Moving Mountain (Stone) the pushes of its monster do it, with Drifting Anchor (Aquatic) its pulls.

## 6. Growth

**Every monster has a tree of its own,** drawn once, when it spawns, and seen whole from the start.

- **It starts with two or three things:** the first attack of its species, a Strike or a Surge with the mark of its Kin or its Element · a second basic skill, by chance, with the mark of the other side · its own thing, if it has one.
- **Twelve ranks, one choice each.** All that is chosen counts in battle.

| Stage | First | Second | Third |
|---|---|---|---|
| Qi Gathering | skill | body | upgrade |
| Foundation | skill | body | upgrade |
| Core | skill | body | upgrade |
| Immortal | skill | upgrade | mastery |

- **Skill:** basic skills with a mark of its Kin or Element, the cards and passives of both, and Flow Step. Never the same basic skill with the same mark twice in a tree; never the same basic skill twice or two passives in one knot. At most three passives are taken.
- **Upgrade:** two for two of the things it starts with, always open; and one (●) for each entry of one earlier skill knot, open if that was chosen. Where that one takes none, one more for a thing of the start. A knot has five entries at most: where it is full, an entry added by the talent goes without its ●, and says so.
- **Mastery:** its own one, always, and some of the four of its Kin and Element ([§7](#7-talent)); without an own one, one more of these. A card that costs the own Copy (Split) needs 2 Power.
- **Body:** two entries that favour different stats, weighted by species ([below](#body-entries)).
- **Nothing empty:** one that changes nothing on its card, or what needs a Surge without one, is not offered.
- **Natural growth,** the same for all: Foundation 1 HP, Core 1 HP and 1 AP, Immortal 1 HP. Stat bonuses of an own passive start at Foundation.
- **At most** 10 HP, 3 Movement, 5 AP, 4 Power; 7 cards: two basic skills, four learned ones, its own thing.
- **The home** opens the ⌂ entries, one a stage, when it is positive. Who holds one and loses its positive home or the Heart loses all its choices ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)).

<a id="body-entries"></a>**What a body knot offers** (drafts):

| How | Entries |
|---|---|
| One stat | +3 HP · +1 AP |
| Two stats | +1 Movement and +1 HP · +1 Power and +1 HP |
| Trade, the usual kind | +2 AP for 1 Movement and 1 HP · +5 HP for 1 Movement · +2 Movement for 1 HP · +2 Power for 1 HP · +1 AP and +1 Movement for 2 HP |
| Limit, in a quarter of the trees, at the last body knot | +2 AP, and from then on at most 5 HP, whatever else would raise them |

- **In full or not at all:** an entry that would pass the most of a stat, leave less than 1 HP, 0 Movement, 2 AP or 1 Power, or whose limit would take nothing, is shut and says why. A choice before can shut one of the two, never both; at the first body knot both are open.

**Voidgazer** has the one pool of the Void, no own thing and no ⌂ entries.

**Two builds:** a monster whose home is positive, or that is bound to the Heart, keeps two sets of choices in its one tree and changes between them.

## 7. Talent

Drawn when a monster spawns, seen when it is caught. It says how many entries a knot offers; those beyond two (★) come from the same pools. Short pools give a skill knot fewer.

| Talent | A skill knot | Masteries: own, and of Kin and Element | Of 100 monsters |
|---|---|---|---|
| Common | 2 | 1 + 1 | 60 |
| Gifted | 3 | 1 + 2 | 30 |
| Blessed | 4 | 1 + 3 | 10 |

## 8. The Monsters

The overview shows each. **An own mastery** is a passive, a change to its own thing, something for its Statue or for who fells its Copy. Only species with an own thing have one.

## 9. Categories

**Every skill and node has one or two categories, each shown by a sign:** what it is for, the same on every screen: first its basic skill (an own attack at once has that of the Strike, an announced one that of the Surge), then what it does besides. An upgrade has the sign of the skill it is for, then what it adds: “a push costs 1 AP less” is Push and Tempo. The sign of an announced attack is red.

| Sign | Stands for |
|---|---|
| Strike · Surge | an attack at once · an announced attack |
| Push · Pull | moving others away · closer, taking along too |
| Move | steps, runs, leaps |
| Stronger | more damage, a larger shape |
| Tempo | AP, Speed, cheaper, more uses |
| Protection | HP, less or no damage, not moved |
| Places | a change of places |
| Hindering | hold, slow, steal AP, waiting attacks |
| Terrain | Block, Flow |
| Statue | more Copies, Copies sooner, a safer Statue |
