# The Inner World

The tamer's own world, beside the overworld.

- **This file owns** the rules of the inner world: who lives there, how it is built out and grows, its homes and buildings, and feng shui with the qi vein.
- **The frame** stands in [vision.md §5](../vision.md#5-the-inner-world) and holds over this file.
- **Status:** every rule here is a working value that can change until it is tried in the game. What is open stands in the tasks of the epic `inner_world` ([temp_todo.md](../temp_todo.md)).

## 1. Who Lives There

- **Only the tamer and its own monsters** enter it; no other person.
- **Every monster the tamer has caught lives there.** A monster with a home roams the land near it, seen; the others live on a pasture (or in a hall) and are not on the land.
- **A home** is a thing of 2 × 2 squares for one monster, set anywhere on free land and moved freely. All homes look the same, plain; the monster near it and its sign in the build view tell who lives there.
- **Any monster may live in any home.** A home has wishes ([§3](#3-feng-shui)); what a positive one gives: [§5](#growing-at-home).
- **Breeding:** two monsters, by a certain building; not worked out (T92).

## 2. Building It Out

- **The tamer builds it out alone:** grounds, things and buildings, which come from the overworld as blueprints, built with materials, or bought.
- **Only the Heart of the World stands from the start:** the tamer and one monster at a time can grow with it alone; the others need a positive home (§5). The player builds which and where they like, so that no two inner worlds look alike.
- **A blueprint is a single thing** with wishes of its own (§3), drawn when it is found: two of one kind of building differ. It names its materials; with all in the inventory it can be built, and that uses it up. A further building needs a further blueprint. Taken down, a building gives its blueprint back with the same wishes. The Heart has none. Plain ones are bought in towns, rare ones found or won; learning a craft gives one of its workshop.
- **Upgrades of the inner world** come with the tamer's stage rises, as choices in its tree: one picked shuts out the other ([tamer.md §2](../battle/tamer.md#2-stages)); which they are: §6.
- **A building is upgraded twice with materials,** which makes it stronger. A rare blueprint is a variant with an ability of its own (as a cauldron that brews two pills at once): the building is changed where it stands and keeps its upgrades.
- **Systems open with the tamer's stages,** so that the start is easy to learn; alchemy and smithing are there from the start, as materials are (§6).
- **Decoration** is for the look alone; no wish names it. **Fences** are decoration and stand on the line between two squares, so they take none; they stop the tamer’s feet.
- **Grounds** are for the look alone; only water does more: nobody walks on it and nothing but a piece of the vein lies there. A kind of ground is found or bought once in its region; from then on it can be laid, for material ([overworld.md §2](../overworld/overworld.md#2-the-materials-of-the-first-stage)) that comes back in full when the ground is changed.

### The Land

- **The land grows by pieces** of different shapes, as in Tetris, each laid where the player wants, touching the land, so two worlds of one size differ in shape.
- **A piece** has 4 to 8 cells of 2 × 2 squares; the player picks one of three pieces offered.
- **6 pieces at the start** round the heart of the world; 2 at every stage rise; 2 by the upgrade Wide Heaven; 1 by a World-Widening Pill, larger by the pill's quality.

### Yield

Not defined (T90): whether a home or a ground gives materials, and which. Holds in any case:

- **A yield is a range** (as 3 to 5) without being a matter of luck that reloading changes.
- **Nothing piles up:** a source holds one harvest and grows again only once it is taken.

## 3. Feng Shui

A puzzle that is made better and better: the qi vein has to pass every home and building as it wishes. All numbers are drafts.

### The Qi Vein

- **The vein leaves the Heart** on the side it is turned to and runs straight on, over the single squares of the land. It starts with strength 12 and loses 1 a square. The vein of the Heart is plain, without an Element.
- **A spring** is a further source of 1 × 1 with an Element, a strength (10) and a direction. The Heart and the springs are moved and turned freely.
- **It is stopped** by the edge of the land and by whatever stands on squares of its own: homes, buildings, springs, Qi Relics, decoration. Grounds (water too), fences and arrays do not stop it. Feet walk over it.
- **Three pieces** lie flat on a square and act on the vein that crosses it:

| Piece | What it does |
|---|---|
| Bend | turns the vein the way of its arrow |
| Fork | halves the strength: one half runs on, the other the way of its arrow |
| Lantern | gives the vein its Element from there on |

- **Veins that meet join:** their strengths add up, the first one there keeps its course, the stronger one its Element. Opposites put each other out: Fire and Water, Wood and Metal, Earth and Wind, Thunder and Shadow. Two just as strong that arrive at once stop each other.

### Wishes and Harmony

- **Every home and every building but the Heart has three wishes:** two likes and one dislike. Beside means touching an edge, not only a corner.

| | Likes first | Likes second | Dislikes |
|---|---|---|---|
| Home | the vein of its monster's Element beside it; without an Element the plain vein | the Qi Relic of its monster's Kin beside it; for the Void, which has no Kin, one that is drawn | one thing drawn |
| Building | the vein of its Element (§5, or drawn with its blueprint) beside it | one thing drawn | one thing drawn |

- **What is drawn** is drawn when the home or the blueprint is new and stays with it: a strong vein (8 or more), a gentle one (4 or less), a vein of another Element, a home, a certain Qi Relic, or a Bend, Fork or Lantern (only disliked). Like and dislike never contradict each other: a home that would dislike the Qi Relic it likes dislikes the next one.
- **The likes of a home change with who lives in it.** An empty one has neither Element nor Kin, so neither like can be met.
- **Harmony** is the likes met less the dislikes met, and 1 less for each harm: a vein that runs straight into it, the opposite of its Element beside it.

| Harmony | It is |
|---|---|
| 2 | positive |
| 0 or 1 | neutral; an empty home always is |
| less | negative |

- **Harmony gives choice and help, never a stat or a skill directly** (§5).
- **A Qi Relic** is a thing of 2 × 2 that wishes name, one for each Kin: Ancient Spirit Tree (Flora), Cliff Aerie (Winged), Rock Arch (Stone), Spring Basin (Aquatic), Hive Mound (Swarm), Den under Roots (Beast), Stone Gate Shrine (Spirit), Sunning Stones (Scaled). One serves every home that touches it.
- **While something is carried,** all shows how it would stand if that were set down.

### Arrays

- **An array** is one movable thing: four anchors at the corners of an area of 6 × 6 squares. Areas never overlap. Everything else may stand inside, but for the squares of the anchors; neither its border nor its anchors stop the vein or the feet.
- **It takes the Element of the vein that runs in it:** of several the strongest. If only the plain vein runs there, or two Elements are just as strong, it has none, and is dark and still.
- **Every home and building wholly inside** counts as having a vein of that Element beside it: the like of its own Element is met, and its opposite harms it. A strong or a gentle vein has to touch it all the same.
- **It does nothing else:** no breeding, no garden, no qi.

### What Is at Hand

- **Pieces, Qi Relics and springs are limited,** so that homes have to share them. What is taken up is at hand again.
- **At the start** 1 Bend and 1 array. Every further home brings a Fork or a Bend by turns, the first monster of an Element its Lantern, the first of a Kin its Qi Relic (one of the Void the one it likes, if the player has none).
- **Everything else comes from the overworld:** new springs, which are rare, guarded and of the Element of their region, strength (+2) for the Heart or a spring, pieces, Qi Relics and arrays. Where, how often and for what price: not defined (T132).

## 4. Crafts

Their rules, the pills and the materials: [crafts.md](crafts.md).

## 5. Buildings

How they are built and whether they have levels: not defined (T91).

| Building | Element | What it does |
|---|---|---|
| Heart of the World | — | stands from the start; the land grows from it; the pasture of the monsters without a home; opens every ⌂ entry of the one monster bound to it |
| Meditation Pavilion | Shadow | gives the tamer 1 rise, a positive one 2 |
| Training Ground | by blueprint | nothing for a monster for now: not defined with the [drawn tree](../battle/monsters.md#6-growth) (T127) |
| Lotus Pool | by blueprint | nothing for a monster for now: not defined (T127) |
| Alchemy Cauldron | Fire | pills made at home (T87) |
| Forging Furnace | Metal | worn pieces made at home (T88) |
| Array Workshop | Metal | parts of arrays and talismans made at home; whether the arrays of the land (§3) are made here: not defined (T93) |
| Spirit Field | Wood | herbs grown from seeds (T92) |
| Wind Gate | Wind | travel back to a place visited in the overworld |
| Incubation Pagoda | Fire | trial hatching with two homes touching it, somebody living in both (T92) |
| Hall of the Legacy | Earth | the pieces of the master's legacy and the artifact (T84); later |

### Growing at Home

- **Speaking to a monster** opens its card with its stats and its [tree](../battle/monsters.md#6-growth), where its choices are made. **The Heart** lists the tamer and every monster, those on the pasture too, and leads to the card, to where a monster lives, or to its side. There one to three residents and the tamer can fight a practice battle against opponents of their ranks.
- **A positive home** (a trial) opens every ⌂ entry of its monster's tree and a second build, changed at its card ([monsters.md §6](../battle/monsters.md#6-growth)). A neutral or negative one opens neither.
- **Without a positive home or the Heart** a monster that holds a ⌂ entry in one of its builds loses all choices of both; its rank stays and it chooses anew. Going from one to the other loses nothing.
- **It counts when the build view is left,** outside of it at once. Until then everything can be rearranged, and a mark shows who is in danger. The game names who would lose what and asks: go on, keep building, or take all changes back.
- **Catch up:** a positive home brings its monster up to High of the stage before the tamer's, when the player says so; its choices stay to be made.
- **The Heart binds one monster:** without any home it has every ⌂ entry and two builds, until it is released.
- **Trial hatching:** the species of one of the two monsters at a Pagoda at random. The hatchling goes to pasture.
- **What a positive building gives** apart from the Pavilion: not defined (T91).
- **The bond of the tamer:** without its Pavilion it forgets what it learned last, at the same moment and after the same question.
- **A building may stand several times,** at a price that does not rise.

## 6. What Opens When

| Tamer stage | Opens |
|---|---|
| Qi Gathering | pieces of land, homes, the qi vein with its pieces, Qi Relics and arrays, the pavilion, the cauldron and the forging furnace with plain materials |
| Foundation | Spirit Fields and planting; the second grade of materials |
| Core | the Incubation Pagoda; the third grade |
| Immortal | the fourth grade; the strongest upgrade pairs |

**The upgrades of the inner world** at a stage rise, one of two each: Wide Heaven (2 pieces of land) or Deep Roots (every home yields one more). The further pairs: not defined (T91, T93).
