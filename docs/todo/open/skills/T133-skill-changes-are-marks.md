# T133 · Everything That Changes a Skill Is a Mark

**Decided:** marks as the only thing that changes a skill, three pots, eight basic skills, start stats by species, body knots with a choice, two new prices, a Surge that waits longer; no least number of open entries in an upgrade knot; an empty upgrade knot is closed in the data; Lunging, Stoke and Usurping Push as rebuilt; a pool may be fast or slow ([decisions.md](../../../decisions.md)).
**Built/Measured:** built and committed; gdUnit 256 of 256; every species drawn with talents 1 to 3 without errors, no empty upgrade knot in 16 254 draws; 12 AI battles at ranks 0, 6 and 12 without script errors. Not played, screens not seen (headless renders nothing on Windows).
**Prerequisites:** none; step 1 waits for the user.
**Sources:** [handover of the rebuild](../../../analyses/2027-01-01-marks-rebuild-handover.md) (§8: all pools), [review of the progression](../../../analyses/2027-01-01-progression-review.md).

## To do

1. User: look at the tree of one of the 27 and of one of the 102, the Overview with a pool and a monster, the Skill Kit, a battle card with three marks; the last body knot with 3 entries.
2. Agent: compare the 23 mark words without old code of the same name (becalm, blast, eddy, fan, feed, fleet, fly, heap, homeward, howl, mirror, moat, nurse, pack, pen, rootshare, shift, spur, stalk, steer, thornshare, veil, wake) with the old behaviour; report what is new.
3. Agent, begun and stopped, committed unfinished in `de1c1ff2`: Farsighted and Stooping never on one card (decisions.md, 2027-01-02). Its part: `godot/battle/rules/nx_marks.gd` (`why`: a reach mark does not go with stoop, nor stoop with a card that has reach), `godot/tests/battle/test_marks.gd`, `godot/tests/progression/test_drawn_tree.gd`. To do: check whether another mark that raises reach meets stoop the same way; whether the Skill Kit and the teams of Random Battle use the same check; the tests; the whole suite and `tree_trial -- 10 1`; commit.
4. Agent, begun and stopped, committed unfinished in `de1c1ff2`: a section “Signs on the board” in the battle help, every sign the board and figures can show with one line of what it means, drawn by the board's own code (`NxBoard2D.draw_sample`, `ANNOUNCE_SIGNS`, `BattleHelp.board_signs()`, `SIGNS_TITLE`). Its part: `godot/battle/board/nx_board_2d.gd` (about 540 lines changed, a refactor of the drawing was under way: `aim_color`, cracks, top, Flow and Block pieces), `godot/battle/screen/battle_help.gd`, `godot/battle/screen/nx_battle_screen.gd`, `godot/tests/battle/test_strikes.gd`, `godot/README.md`. First read the diff and check that it compiles; then finish, whole suite, commit. The user asked for it after not understanding the red seal with a sword (who fells this Copy takes 1, Searing).

## To confirm (chosen without the user)

- All names, numbers and the Speed of the marks, and which mark sits in which pool (handover §8).
- The other choices of the builder (handover §4) and what did not fit the kit (handover §5).
- The last HP cannot be paid; at most 1 AP of a turn is missing; the longer wait gives 1 damage and 1 Power.
- First Spark, Run-up, Updraft and Burrs work once a round.
- Existing marks now also on Strengthen, Place or Swap: Fierce, Wide, Braced, Heaping, Walling, Moated, Drifting, Thorned, Spiked, Fleet, Covered, Charged, Fanning.
- The draw: a passive does not count as safely open; where nothing is safely open, each first card gets an open mark, earlier offered marks come back, and the last ● entries give way; a mark may come back at a later knot; at talent 3 a skill knot may be short for want of pairs.
- Card texts: “+N AP cost”, parts with the same opening joined, the shortened lines, “announced for N turns”; own-pool lines over 72 characters allowed (Banked, Immovable, Snuffing).
- The Skill Kit goes back with Escape.
- From the kit review: the names Gusting, Strafing, Trampling, Edged and Anchored Crag; High Tide only on Strike, Surge and Move; Sandcoated dropped; Flood with the word flow; the seed 20270101 of the fixed starts and the second cards set by hand (bladelynx push, cragboar move, moongibbon pull); the sorting of the leap rows (stalk, join, homeward); signs as an attack is announced only in the aiming preview.
- Rationing: at most 1 of 8 species with hold as a working value; the list `BEFORE_THE_RULE` (abysskraken, emberfang, hollowmask, nightcoil, thunderdrum) in the test.
- The owner table: 11 of the 16 shared rows have one owner; the marks rebuilt for it and for the rationing (Reaching, Shrouded, Rousing, Venom, Cutting Soul, Flocking, Nourishing, Warding, Clinging, Draining, Tide, Feeding Frenzy, Drawing Gate, Flickering, Undertow and others), words moved so none is left without a user; the last shared rows rebuilt: Sealed (Tombgate), Endless Coil, Slithering, Pursuit (follows the pushed, decided), Trading only on Move, Passing (new, Spirit); the words atstatue and over deleted.
- Hardy (general passive, +1 HP) in place of Flow Step.
- The test set: Tombgate and Duskviper out, 7 in (Brinemaw, Ironmane, Mossback, Stormwillow, Gravecrawler, Razorcrow, Bloomwing) with own pools, their names, effects and Speed.

**Done when:** the screens are seen and their faults fixed, the 23 words are compared, and steps 3 and 4 are committed.
