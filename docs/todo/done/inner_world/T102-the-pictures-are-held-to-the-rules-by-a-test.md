# T102 · The pictures are held to the rules by a test

**Decided:** a picture that is off the rules of the look is caught before it is placed.
**Built/Measured:** the rules sit in `godot/tools/picture_rules.gd` (`PictureRules`); `tools/picture_check.gd` prints them, `tests/content/test_picture_rules.gd` fails on a prompt without a required sentence and on a picture off the rules, apart from the listed exceptions (`KNOWN`, which only shrink).

**Closed:** built and tested.
