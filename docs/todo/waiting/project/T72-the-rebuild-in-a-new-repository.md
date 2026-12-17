# T72 · The Rebuild in a New Repository

**Decided:** the game is rebuilt in a new repository by [architecture.md](../../../architecture.md), the plan; the rebuild begins once the overworld is designed and built in `godot/`, and takes over battle and overworld together; `docs/` stays here until the rebuild stands, then moves with it; the user creates the repository and names it ([decisions.md](../../../decisions.md), Way of Working).
**Built/Measured:** [architecture.md](../../../architecture.md); a row for it in [CLAUDE.md](../../../../CLAUDE.md).
**Waiting for:** the overworld designed and built in `godot/` (T67); then the user creates the new repository and names its path (the write area of [CLAUDE.md](../../../../CLAUDE.md) then names it).
**Prerequisites:** T67.
**Sources:** [godot/README.md](../../../../godot/README.md), [battle.md](../../../battle/battle.md), [monsters.md](../../../battle/monsters.md), [tamer.md](../../../battle/tamer.md).

## To do

- Agent, once the repository is there: build it by [architecture.md §11](../../../architecture.md#11-order-of-the-build).
- Until then: keep the overworld of `godot/` apart from the battle as [architecture.md §6](../../../architecture.md#6-overworld) says, so that it carries over.
- Leave behind what the comparison of T71 found dead or stale: `NxUnit.stepped`, the tamer `stage`, the tamer shape `square`, the event `heal`, the stale comments in `nx_skill.gd`, `nx_tree.gd`, `nx_species.gd`; the own Kin list of `monster_body.gd` (no Aquatic).

**Done when:** the new repository holds battle and overworld built by the architecture, passing the rule tests.
