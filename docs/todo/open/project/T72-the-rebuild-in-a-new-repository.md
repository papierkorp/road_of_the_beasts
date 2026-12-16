# T72 · The Rebuild in a New Repository

**Decided:** the game is rebuilt in a new repository; the battle stands apart from the overworld, takes what it needs as parameters and knows no overworld; a monster is defined once for both; `docs/` stays here until the rebuild stands, then moves with it; the user creates the repository and names it ([decisions.md](../../../decisions.md), Way of Working).
**Prerequisites:** for the build: the user creates the new repository and names its path (the write area of [CLAUDE.md](../../../../CLAUDE.md) then names it). Writing the architecture needs nothing.
**Sources:** [godot/README.md](../../../../godot/README.md), [battle.md](../../../battle/battle.md), [monsters.md](../../../battle/monsters.md), [tamer.md](../../../battle/tamer.md).

## To confirm (chosen without the user)

The layering the architecture is to describe:

- **core:** the definitions (species, skills, branches; once, in one data folder); the single monster (species, what it drew, its rank, nodes and carried skills: the save); the builder that makes a fighter of it.
- **battle:** takes a setup (sides with a tamer and built fighters, board size, seed), gives back a result (winner, rounds, what fell); changes no progression; knows neither the overworld nor the save.
- **overworld:** spawns, catches and keeps the collection; builds the setup, starts the battle, books the result.
- **look:** reads the look fields of a species; no rule reads them.
- Dependencies run one way only: overworld → core ← battle.

## To do

- Agent: write `docs/architecture.md` (modules, data types, interfaces, folders, tests, what moves over from `godot/`); a row for it in the table of documents in [CLAUDE.md](../../../../CLAUDE.md).
- Leave behind in the rebuild what the comparison of T71 found dead or stale: `NxUnit.stepped`, the tamer `stage`, the tamer shape `square`, the event `heal`, the comments on kinds and upgrades in `nx_skill.gd`, `nx_tree.gd`, `nx_species.gd`; the own Kin list of `monster_body.gd` (no Aquatic).

**Done when:** `docs/architecture.md` stands, the user has accepted it, and the new repository holds the battle built by it, passing the rule tests.
