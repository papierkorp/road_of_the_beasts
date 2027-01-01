# T133 · Everything That Changes a Skill Is a Mark

**Decided:** marks as the only thing that changes a skill, three pots, eight basic skills, start stats by species, body knots with a choice, two new prices, a Surge that waits longer ([decisions.md](../../../decisions.md)).
**Built/Measured:** unfinished and uncommitted in the working tree (`godot/` only): rules, data, growth, AI, screens and tools are written and load; 13 test files do not compile; suite, battles and screens never run since. Last playable commit: `3de260f3`.
**Prerequisites:** none.
**Sources:** [handover of the rebuild](../../../analyses/2027-01-01-marks-rebuild-handover.md) (read it whole first: order, files, faults, all pools, how to run checks), [review of the progression](../../../analyses/2027-01-01-progression-review.md).

Never reset, stash, check out or discard the changes in `godot/`. A backup lies in `/var/tmp/rotb_marks_backup/` (whole `godot/` folder and `changes.patch`); the working tree is what counts.

## To do

1. Repair the known faults (handover §2): the draw at talent 3 (`drawn_tree.gd`, `_skill`, empty list), upgrade knots with one open entry, `playstyle.gd`, trailing whitespace, lines over 72 characters.
2. Rewrite the 13 test files; add a test for each of the two new rules and tests of start, knots and pools; then the whole suite (265 of 265 before the rebuild).
3. Draw every species with every talent without errors; short AI battles at ranks 0, 6 and 12 without script errors (a check, not a series).
4. Render and look at: the tree of one of the 27 and of one of the 102, the Overview with a pool and a monster, the Skill Kit, a battle card with three marks. Overview and Setup go back with Escape.
5. Check that no battle rule besides the two approved ones came in.
6. Rewrite `docs/battle/battle.md` and `docs/battle/monsters.md` to the new model; `godot/README.md` and `godot/tools/README.md`; the leftovers of the review §6; search for old words (upgrade, own thing).
7. Commit in one piece; put the open points of T130 and T131 in order; report to the user all pools with their marks, the 27 own pools and everything under “To confirm”.

## To confirm (chosen without the user)

- All names, numbers and the Speed of the marks, and which mark sits in which pool (handover §8).
- The other choices of the builder (handover §4) and what did not fit the kit (handover §5).
- The last HP cannot be paid; at most 1 AP of a turn is missing; the longer wait gives 1 damage and 1 Power.
- First Spark, Run-up, Updraft and Burrs work once a round.

**Done when:** the suite is green, the pictures are looked at, the docs describe the new model, and all of it is committed and reported.
