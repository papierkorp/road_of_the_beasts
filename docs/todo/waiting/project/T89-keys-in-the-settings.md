# T89 · Keys in the Settings

**Decided:** every key and mouse button can be changed in the settings ([decisions.md](../../../decisions.md), Way of Working).
**Built/Measured:** the settings have “Keys”: every action of the Input Map with its first two keys or mouse buttons, a press waits for the next key, “Reset” per action and for all; kept in `user://settings.cfg` ([godot/README.md](../../../../godot/README.md)). Checked headless and by a picture, not played.
**Waiting for:** the user changes a key in the game.
**Prerequisites:** none.

## To confirm (chosen without the user)

- Two keys an action are shown and changed; a third (none has one) would stay as it is.
- The key of `pause` cancels the wait and cannot be bound to another action while it is the pause key.
- No warning when a key is already bound to another action; the actions of the battle and the overworld share keys on purpose.
- The names of the actions come from their ids (“World North”).

**Done when:** the user has changed a key in the game and the points above are confirmed or replaced.
