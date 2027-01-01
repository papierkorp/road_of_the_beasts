# Monsters

What a monster is, the mould of [Statue and Copies](battle.md#2-statue-and-copies), and how it grows.

- **Status:** built; all of it working values that can change until played (T130). The single Kins, Elements, species, marks, passives and masteries stand in the data (`godot/progression/data/`); the Overview and the Skill Kit of the game show them.

## 1. A Monster

| Part | What it is | Where it comes from |
|---|---|---|
| **Kin** | the body: **who stands where** | fixed; its pool is shared with every monster of that Kin |
| **Element** | the power: **what the effect is** | fixed; its pool is shared with every monster of that Element |
| **Its own pool** | marks, perhaps a passive, and a mastery that no other monster has; 27 of 129 have one | its species |
| **Its two first cards, its tree and its talent** | what differs between two of one kind | drawn at spawn, seen when it is caught ([§6](#6-growth)) |
| **The choices in its tree** | how it is played | made by the player |

- **129 monsters:** two for each pair of Kin and Element, and Voidgazer of the Void, which has no Element.
- **Kins, Elements and species hold no finished skills,** only what goes onto the basic skills ([§2](#2-basic-skills)): marks ([§3](#3-marks)); besides passives and masteries.
- **Its start:** 2 HP, 2 AP, 1 Movement, 1 Power, unless its species starts with other HP and Power (its data says so). Its Speed, 1 to 100, is its own.
- **One Statue, one Copy.** Only a few masteries bring a second.

## 2. Basic Skills

Eight basic skills; no monster has one without a mark.

| Skill | Who has it | AP | Squares | What it does |
|---|---|---|---|---|
| ▲ **Strike** | all | 2 | the square ahead | at once: 1 damage; 1 Power from an exposed Statue |
| ◆ **Surge** | all | 2 | the square ahead | announced: 2 damage; 1 Power from a Statue |
| ● **Push** | all | 1 | the square ahead | pushes 1 |
| ● **Pull** | all | 1 | the second square ahead | pulls 1 |
| ● **Move** | all | 1 | up to 2 straight | its own Copy goes there, over Statues; a Flow takes it in and ends the Move |
| ● **Swap** | Spirit, Shadow | 1 | a line of 2 | changes places with the first other Copy there |
| ● **Place** | Earth: Block · Water: Flow | 1 | a line of 2 | lays a Block on free Plain, or a Flow the way it faces, under a Copy too |
| ● **Strengthen** | Wood · Metal · Wind · Flora | 1 | itself | Wood: 2 HP, once a battle · Metal: Thorns 2 until its next turn · Wind: 2 Movement · Flora: nothing moves it until its next turn, and its next skill this turn goes out from its Statue |

- A Kin or an Element adds one basic skill at most; a species may have one more by its own pool.

## 3. Marks

**Everything that changes a skill is a mark** (a working value): an effect, a price, a cost, more uses. A mark has a name, the basic skills it fits, what it does on each (one line of the kit, [§4](#4-pools-and-shapes)) and its Speed.

- **A card is a basic skill with its marks,** in the order they came: the first when it is learned, more in upgrade knots ([§6](#6-growth)).
- **At most three marks on a card,** the first included (a trial, not decided). No mark twice on a card, and only one that changes something on it.
- **Some marks do not go together** (two ways to end up, two places to go out from, heavy and waiting longer); the tree offers none that does not fit. A mark that makes another kind of skill of a basic one (a rush, a line, flood, toll, flight) goes only on a card without other marks.
- **The name:** at most two mark words before the basic skill, as “Charging Wide Strike”; the card lists all its marks.
- **Every mark changes the Speed of its monster** by −3 to +3, the first one of a card too. Body entries, passives and masteries change none; a pool may be fast or slow as a whole.

| What a mark gives | Speed |
|---|---|
| heavy | −3 |
| 1 damage more | −2 |
| a larger shape | −1 |
| a push, a pull, a step or a run, or more of it | +1 |
| 1 AP less, or something for the next turn or round: AP, Speed, a larger attack | +2 |
| a leap: over Blocks, to its Statue, beside an own Copy | +3 |
| everything else | 0 |

## 4. Pools and Shapes

**Growth never adds a rule to the battle.** Every mark, passive and mastery is put together from what the battle knows, and can be said as one line: **what** ([battle.md §5](battle.md#5-skills)) · **on whom** · **when** · **how long or how often**. What needs more is dropped, or decided first as a change of the battle. `progression/definitions/nx_kit.gd` sorts every word of the data so, without exceptions.

**What a card does can be read on the board:** no damage or gain that hangs on a condition (“1 more if …”), and no attack that goes on from who it struck to another. A trigger seen on the board may set an effect off: a Copy that comes near, one that falls, a Flow.

**Three pots** (a working value); a monster draws from its own three and from the general one, **never from those it does not have:**

| Pot | What it holds |
|---|---|
| **General** | marks for all, each once: damage, a larger shape, distance, heavy (a Surge: 1 AP, 1 damage and 1 Power more; from Core on); one passive |
| **Kin, Element** | at least four marks each, passives, two masteries; only rows of its own and of all |
| **Own pool** | marks of a single species, the first of which it begins with; a few change the monster, not a card. One mastery. Rows of its Kin, its Element, of all and the kept ones |

- **Voidgazer** has the pool of the Void and the general one. **The Void is a meant exception** to what follows.
- **Whose a row is** (working values): a row of the kit, what · on whom · how long (with its when where that tells it apart), belongs to one Kin or Element, to all, or is kept for own pools; what the five basic skills of all do is free.
- **Own pools are rationed** (working values): a hold in 1 of 8 species at most; one effect as an attack is announced a pool, never its first mark.
- **Own pools draw first** on rows little used (a working value): as it is struck (“the first hit each round deals nothing”), while its attack waits (“who steps into its squares is held”).

**Shapes of a basic skill:** it grows in one direction only, that of its first mark that widens it: **wider** (3 squares side by side, then 3 × 2, then 3 × 3), **longer** (a line of 2, then 3) or **around** (the 4 squares, then 2 in each of the 4 directions, then every square within 2). A Pull does the same from the second square: further (the second and third, then the fourth too), wider (3 side by side, then 3 × 2) or around (the 4 squares at 2). The Overview draws all.

## 5. The Statue

A few masteries give the Statue more Power, a second Copy, or Copies sooner.

- **A second Copy has a price:** the Copies of a monster with such a mastery have at most 3 HP and 1 AP less (draft).
- **Moving own Statues,** 1 square per action: with Moving Mountain (Stone) the pushes of its monster do it, with Drifting Anchor (Aquatic) its pulls.

## 6. Growth

**Every monster has a tree of its own,** drawn once, when it spawns, and seen whole from the start.

- **It starts with two cards:** the first attack of its species, a Strike or a Surge, and a second basic skill, one mark each. With an own pool its first mark goes on the card it fits, the first attack where it can, the second skill is drawn and its mark is of its Kin or its Element; without one, its data names the pool of the first attack's mark, the second skill and its pool, the other one; only the marks are drawn.
- **The first attack always deals damage and can be used at once:** no first mark has a price in HP or AP, waits longer, is heavy or needs a fallen Copy.
- **Twelve ranks, one choice each.** All that is chosen counts in battle.

| Stage | First | Second | Third |
|---|---|---|---|
| Qi Gathering | skill | body | upgrade |
| Foundation | skill | body | upgrade |
| Core | skill | body | upgrade |
| Immortal | skill | upgrade | mastery |

- **Skill:** a basic skill with one mark of its pools on it. Of the first two entries one is of its Kin and one of its Element; of the others one at most is general. Another basic skill than the other entries of the knot where there is one; never the same basic skill with the same mark twice in a tree.
- **Upgrade:** one more mark for a card it has. Open: the next mark of its own pool while it has one left, marks for the two cards it starts with, a passive (one a knot; at most three are taken). Besides (●) a mark for each entry of one earlier skill knot, open if that was chosen. A knot has five entries at most: where it is full, an entry added by the talent goes without its ●.
- **Mastery:** a mark on many cards at once, or something for the Statue or the whole monster. Its own one always, if it has one, and some of its Kin and Element ([§7](#7-talent)); never two where one holds the other. A card that costs the own Copy (Split) needs 2 Power.
- **Body:** two entries that favour different stats, weighted by species ([below](#body-entries)).
- **Nothing empty:** one that changes nothing on its card, or what needs a Surge without one, is not offered.
- **Natural growth,** the same for all: Foundation 1 HP, Core 1 HP and 1 AP, Immortal 1 HP. Stat bonuses of an own passive start at Foundation.
- **At most** 10 HP, 3 Movement, 5 AP, 4 Power; 7 cards: the two it starts with, four learned ones, one taught by a mastery.
- **The home** opens the ⌂ entries of the skill knots, one a stage, when it is positive. Who holds one and loses its positive home or the Heart loses all its choices ([inner_world.md §5](../inner_world/inner_world.md#growing-at-home)). Voidgazer has no ⌂ entries.
- **Two builds:** a monster whose home is positive, or that is bound to the Heart, keeps two sets of choices in its one tree and changes between them.

<a id="body-entries"></a>**What a body knot offers** (drafts):

| How | Entries |
|---|---|
| One stat | +3 HP · +1 AP |
| Two stats | +1 Movement and +1 HP · +1 Power and +1 HP |
| Trade, the usual kind | +2 AP for 1 Movement and 1 HP · +5 HP for 1 Movement · +2 Movement for 1 HP · +2 Power for 1 HP · +1 AP and +1 Movement for 2 HP |
| Limit, in a quarter of the trees, as a third entry of the last body knot | +2 AP, and from then on at most 5 HP, whatever else would raise them |

- **In full or not at all:** an entry that would pass the most of a stat, leave less than 1 HP, 0 Movement, 2 AP or 1 Power, or whose limit would take nothing, is shut and says why.
- **Always a choice:** both entries of a body knot are open whatever was chosen before; the limit may be shut. One of the first two body knots always offers Power.

## 7. Talent

Drawn when a monster spawns, seen when it is caught. It says how many entries a knot offers; those beyond two (★) come from the same pools. Short pools give a knot fewer.

| Talent | A skill knot | Masteries, its own one among them if it has one | Of 100 monsters |
|---|---|---|---|
| Common | 2 | 2 | 60 |
| Gifted | 3 | 3 | 30 |
| Blessed | 4 | 4 | 10 |

## 8. The Monsters

The Overview shows each, its own pool with it. **An own mastery** changes its cards, its Statue, or what happens to who fells its Copy.

## 9. Categories

**Every skill and node has one or two categories, each shown by a sign,** the same on every screen: first its basic skill (an attack at once that of the Strike, an announced one that of the Surge), then what it does besides (“a push costs 1 AP less” is Push and Tempo). The sign of an announced attack is red.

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
