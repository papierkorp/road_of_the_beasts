# Vision: the Frame of the Game

- **This file owns** the frame of the game: what kind of game it is, its goal and the world around the battle. Read it first.
- **Elsewhere:** the rules ([battle.md](battle/battle.md), [monsters.md](battle/monsters.md), [tamer.md](battle/tamer.md), [overworld.md](overworld/overworld.md)). Where a rule file contradicts this frame, the frame holds.
- **Status:** what stands here was stated or decided by the user. What is “not defined” waits in task [T67](todo/to-clarify/overworld/T67-the-frame-of-a-collection-that-lasts.md).

---

## 1. The Game in One Picture

```mermaid
flowchart LR
    World["The overworld<br/>walk, meet, catch"] --> Battle["A battle"]
    Battle --> Grow["The monsters grow<br/>the collection grows"]
    Grow --> World
    Battle --> End["The Sovereign beast"]
```

- **A monster collector.** The player catches the monsters they want, and which ones they catch matters.
- **Every monster plays differently,** and two players who start with the same monster end with different ones ([§3](#3-monsters)).
- **Turn-based battles of monster against monster,** with the play of a board where squares, pushes and announced attacks decide.
- **The save lasts:** nothing ends a game for good, and nothing caught is taken away.
- **Not a roguelike:** no runs, no restart, no choice at the start that shuts parts of the game out.
- **Offline and single player.** A multiplayer part for battles alone may follow much later, or never.
- **Made for the PC;** a phone in landscape is a possible addition.
- **Genre:** xuanhuan first, with wuxia and xianxia: more fantasy than history.

## 2. The Overworld

- **The player walks through an overworld,** much as in Pokémon.
- **Something happens only when the player acts on it:** walks into it, speaks to it, starts it.
- **A running game clock:** day and night pass while the game is played, counted as a calendar from the start of the save; no points per turn. No one dies of age.
- **A fixed world:** no simulated markets and nothing that develops on its own; events start when the player acts.
- **Every species is caught in the wild.** Wild monsters are seen on the map; the player walks into the one they want.
- **A strong opponent stands at the end of each region** and opens the way onward: a monster or another tamer. The Sovereign beast is the last.
- **Two progressions:** the monsters grow ([§3](#3-monsters)), and the tamer grows. The tamer acts in the battle with tamer skills, catching among them ([tamer.md](battle/tamer.md)).
- **The battle and the two progressions are settled first;** the overworld follows them. How it looks and is built and what a battle gives are not defined.

## 3. Monsters

- **A monster is a member of a Kin and of an Element,** whose pools of marks it shares, and has, as the aim, a small pool of its own; the single monster differs by what it drew and what the player made of it ([monsters.md](battle/monsters.md)). 128 monsters and Voidgazer are the aim, two for each pair of Kin and Element.
- **Each region has** an ape, a group of monsters that share one fate, an ensemble or pair that belongs together, and loners. A group has 3 to 5 members of any Kin and Element, each of a shape of its own; about half of all monsters belong to one. Which: [overworld.md §3](overworld/overworld.md#3-regions-and-their-monsters).
- **The collection has no limit:** the player keeps every monster caught.
- **The start:** the player finds a nest with three eggs and chooses one; the first monster hatches from it.

## 4. The Goal

- **The Sovereign beast:** a great monster that terrorises everyone. **Defeating it is the goal of the game,** and the save goes on after it.
- **The way to it: the legacy of the first beast master,** who once tamed the Sovereign beast. His legacy was torn apart and scattered; **each region holds one piece of it,** and the player gathers them to face the beast. An ape, once a companion of the master, guards each piece. The sects of the world are rivals who want it for themselves. What the pieces are and give is not defined (T84).
- **The master's artifact** is an extra, not needed for the goal: found in a hard place and usable at once, it is woken further by optional challenges, a few stages in all, and each stage weakens the Sovereign beast in the last battle. How exactly is not defined (T84).

## 5. The Inner World

- **The tamer's own world,** which it enters from the overworld; only the tamer and its own monsters come in, and every monster caught roams there.
- **The tamer builds it out alone** with what it finds and buys in the overworld, and its monsters grow there; so the overworld feeds the inner world, and the inner world gives the overworld its purpose.
- **Its rules are working values** to be tried in the game: [inner_world.md](inner_world/inner_world.md).

## 6. Balance

The numbers are working values; they hold for the two ways to win (hunting Statues, hunting Copies) and for other choices that stand beside each other.

- **A frame, no even split:** on average each wins 40 to 60 of 100 battles; a single pairing or stage may go as far as 35 : 65.
- **Not every way is equally good at all times:** one may be stronger early, another late or against certain opponents. What makes them different is not smoothed out within the frame.
- **A problem is** what is nearly always the best choice, or never worth it.
- **Measured numbers are indications:** the fewer the battles, the wider the chance. With 64 battles about 12 points up or down are still chance.
