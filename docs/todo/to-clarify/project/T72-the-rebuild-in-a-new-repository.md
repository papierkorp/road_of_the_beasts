# T72 · The Rebuild in a New Repository

**Decided:** the game is rebuilt in a new repository; the battle stands apart from the overworld, takes what it needs as parameters and knows no overworld; a monster is defined once for both ([decisions.md](../../../decisions.md), Way of Working).
**Prerequisites:** T71 (the rule files as specification).
**Sources:** [godot/README.md](../../../../godot/README.md), the comparison in T71.

## For the user to decide

Every recommendation is a draft.

1. **Where the documents live:** recommendation: `docs/` moves to the new repository with the rebuild, this repository stays as it is, as a reference; until then they are kept here.
2. **Name and place of the new repository** (outside the write area of [CLAUDE.md](../../../../CLAUDE.md), which then has to name it).

## To confirm (chosen without the user)

The layering the architecture is to describe:

- **core:** the definitions (species, skills, branches; once, in one data folder); the single monster (species, what it drew, its rank, nodes and carried skills: the save); the builder that makes a fighter of it.
- **battle:** takes a setup (sides with a tamer and built fighters, board size, seed), gives back a result (winner, rounds, what fell); changes no progression; knows neither the overworld nor the save.
- **overworld:** spawns, catches and keeps the collection; builds the setup, starts the battle, books the result.
- **look:** reads the look fields of a species; no rule reads them.
- Dependencies run one way only: overworld → core ← battle.

## To do

- Agent: write `docs/architecture.md` (modules, data types, interfaces, folders, tests, what moves over from `godot/`); a row for it in the table of documents in [CLAUDE.md](../../../../CLAUDE.md).

**Done when:** `docs/architecture.md` stands, the user has accepted it, and the new repository holds the battle built by it, passing the rule tests.
