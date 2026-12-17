# T72 · The Rebuild in a New Repository

**Decided:** the game is rebuilt in a new repository; the battle stands apart from the overworld, takes what it needs as parameters and knows no overworld; a monster is defined once for both; `docs/` stays here until the rebuild stands, then moves with it; the user creates the repository and names it ([decisions.md](../../../decisions.md), Way of Working).
**Built/Measured:** [architecture.md](../../../architecture.md), a draft of the agent; a row for it in [CLAUDE.md](../../../../CLAUDE.md).
**Waiting for:** the user creates the new repository and names its path (the write area of [CLAUDE.md](../../../../CLAUDE.md) then names it).
**Prerequisites:** none.
**Sources:** [godot/README.md](../../../../godot/README.md), [battle.md](../../../battle/battle.md), [monsters.md](../../../battle/monsters.md), [tamer.md](../../../battle/tamer.md).

## For the user to decide

- Whether [architecture.md](../../../architecture.md) is the plan of the rebuild. Recommendation (draft): yes, with the choices below.

## To confirm (chosen without the user)

- **Layers:** core (content, progression), battle, overworld, look, app; dependencies `app → overworld → core ← battle` only.
- **The battle takes** a `BattleSetup` of built `Fighter`s and `TamerLoadout`s and gives back a `BattleResult`; it reads no branch and no node; the builder alone does.
- **Typed classes** for skills, upgrades, nodes, events and actions in place of dictionaries; ids as `StringName`, each set listed once and checked.
- **Names of the kinds as in the rule files:** `announced` for surge, `rush` for dash, `announced_rush` for leap, `leap` for jump, `self` for gather, wind and overdrive.
- **Statue and Copy** as two classes; the rules in one file per part of the rule files, a handler per skill kind.
- **Actions in, events out:** the view and the AI change the state only through actions; the AI knows no internals.
- **The look of a species** in a `LookDef` of its own, read by `look/` alone.
- **The data** converted once by a tool that is deleted afterwards; the rules written anew, not copied; the overworld demo stays behind.
- **The save:** `SaveGame`, one Resource in `user://` with the records and a version; a script it might carry is accepted for an offline game.
- **Three kinds of data:** definitions read-only in play, records named by id and changed through progression alone, fighters built per battle as `RefCounted`.

## To do

- Agent, once the repository is there: build it by [architecture.md §11](../../../architecture.md#11-order-of-the-build).
- Leave behind what the comparison of T71 found dead or stale: `NxUnit.stepped`, the tamer `stage`, the tamer shape `square`, the event `heal`, the stale comments in `nx_skill.gd`, `nx_tree.gd`, `nx_species.gd`; the own Kin list of `monster_body.gd` (no Aquatic).

**Done when:** the user has accepted the architecture, and the new repository holds the battle built by it, passing the rule tests.
