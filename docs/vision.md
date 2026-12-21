# Vision: the Frame of the Game

- **This file owns** the frame of the game: what kind of game it is, its goal and the world around the battle. Read it first.
- **Elsewhere:** the rules ([battle.md](battle/battle.md), [monsters.md](battle/monsters.md), [tamer.md](battle/tamer.md), [overworld.md](overworld/overworld.md)). Where a rule file contradicts this frame, the frame holds.
- **Status:** what stands here was stated or decided by the user. What is “not defined” waits in task [T67](todo/waiting/overworld/T67-the-frame-of-a-collection-that-lasts.md).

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
- **No clock:** no years, no days, no points per turn, and nothing happens by itself over night.
- **Every species is caught in the wild.** Wild monsters are seen on the map; the player walks into the one they want.
- **A strong opponent stands at the end of each region** and opens the way onward: a monster or another tamer. The Sovereign beast is the last.
- **Two progressions:** the monsters grow ([§3](#3-monsters)), and the tamer grows. The tamer acts in the battle with tamer skills, catching among them ([tamer.md](battle/tamer.md)).
- **The battle and the two progressions are settled first;** the overworld follows them. How it looks and is built and what a battle gives are not defined.

## 3. Monsters

- **A monster is a member of a Kin and of an Element,** has a skill of its own, and the single monster differs by what it drew and what the player made of it ([monsters.md](battle/monsters.md)). About 100 monsters are the aim.
- **The collection has no limit:** the player keeps every monster caught.
- **The start:** the player finds a nest with three eggs and chooses one; the first monster hatches from it.

## 4. The Goal

- **The Sovereign beast:** a great monster that terrorises everyone. **Defeating it is the goal of the game,** and the save goes on after it.
- **The way to it: the legacy of the first beast master,** who once tamed the Sovereign beast. His legacy was torn apart and scattered; **each region holds one piece of it,** and the player gathers them to face the beast. The sects of the world are rivals who want it for themselves. What the pieces are and give is not defined (T84).
- **The master's artifact** is an extra, not needed for the goal: found in a hard place and usable at once, it is woken further by optional challenges, a few stages in all, and each stage weakens the Sovereign beast in the last battle. How exactly is not defined (T84).

## 5. The Inner World

- **The tamer's own world,** which it enters from the overworld. **Nobody else comes in:** only the tamer and its own monsters.
- **Every monster the tamer has caught lives and roams there.**
- **A monster grows only with a fitting section** of the inner world: its Kin and its Element both count. What a section of each is, is not defined (T86).
- **The tamer builds it out alone:** grounds, things and buildings. They come from the overworld as blueprints built with materials found there, or are bought; upgrades of the inner world come with the tamer's stage rises, as choices in its tree ([tamer.md §2](battle/tamer.md#2-stages)).
- **Upgrades and improvements are made there,** and the crafts of alchemy (T87) and smithing (T88) have their place there.
- **Neighbours matter, as in feng shui, by the five phases:** every building and ground carries one of Wood, Fire, Earth, Metal and Water; a neighbour that feeds it (Wood → Fire → Earth → Metal → Water → Wood) gives a bonus, one that overcomes it (Wood over Earth, Earth over Water, Water over Fire, Fire over Metal, Metal over Wood) a penalty. What the bonus and the penalty are is not defined (T86).
