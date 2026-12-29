# T89 · Keys in the Settings

**Decided:** every key and mouse button can be changed in the settings ([decisions.md](../../../decisions.md), Way of Working).
**Built/Measured:** the settings have “Keys”: every action of the Input Map with its first two keys or mouse buttons, a press waits for the next key, “Reset” per action and for all; kept in `user://settings.cfg` ([godot/README.md](../../../../godot/README.md)). The user has changed a key, cancelled and reset: works. A key bound twice in the same place is warned of (both in the colour of a warning, a line below the list); rule tests, not seen in the game.
**Waiting for:** the user binds a key twice and sees the warning.
**Prerequisites:** none.

## To confirm (chosen without the user)

- Two keys an action are shown and changed; a third (none has one) would stay as it is.
- The key of `pause` cancels the wait and cannot be bound to another action while it is the pause key.
- A key bound twice stays bound to both, with a warning; it is not refused and not taken from the other action.
- No warning between the battle and the overworld, nor for a key the game itself gives to two actions (Escape: cancel and pause).
- The names of the actions come from their ids (“World North”).

**Done when:** the user has seen the warning and the points above are confirmed or replaced.
