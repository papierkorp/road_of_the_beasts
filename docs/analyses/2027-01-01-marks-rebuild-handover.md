# Handover: the rebuild "everything that changes a skill is a mark" (2027-01-01)

Repo `/home/markus/develop/privat/road_of_the_beasts`, branch `main`, base HEAD `3de260f3`. Everything below lies UNCOMMITTED in the working tree (godot/ only). Nobody else works in these files as far as I know. Stopped in the middle because the user had to end the session; no part is released or validated.

**State in one line:** rules, data, growth, AI, screens and tools are written and load without parse errors; 13 test files do not compile; the suite, AI battles and screens have never been run since the rebuild; docs are not begun.

## 0. The order (condensed; the decisions are the rows of 2027-01-01 in docs/decisions.md)

- One word for all: **mark** (no "upgrade", "II", "extras", "own thing" in data, code, docs, texts). A mark = name, the basic skills it fits, what it does (kit line), its Speed. Tamer upgrades keep their word.
- **Eight basic skills:** all: Strike, Surge, Push, Pull, Move; some: Swap (Spirit, Shadow), Place (Earth: Block, Water: Flow), Strengthen (Wood HP, Metal thorns, Wind Movement, Flora unmoved); these replace the cards Wall, Rivulet, Heartwood, Quills, Tailwind, Take Root.
- **Three pots:** general; Kin/Element pools with marks nobody else has (at least 4 each, no padding; an effect word belongs to one pool); own pools of monsters (27 have one, the other 102 not yet).
- **Start:** first attack with one mark, a second basic skill by chance with one mark. Own pool: its first mark on the card it fits (first attack where possible), the other card's from Kin or Element; without own pool one Kin, one Element. The first attack always deals damage and is usable at the start.
- **Skill knot:** 2/3/4 entries by talent, ⌂ likewise; different basic skills in a knot where possible, one Kin and one Element among the first two, at most one general; never the same pair of skill and mark twice in a tree.
- **Upgrade knot:** all marks; own pool always among the entries while it has one left; passives here (one a knot, three taken in all). At most 3 marks on a card including the first (constant; the user calls it a trial, NOT decided). No mark twice on a card, only what changes something.
- **Masteries** 2/3/4, a mark on many cards, never two where one contains the other.
- **Body knots:** two entries always open whatever was chosen before; one of the first two body knots always offers Power. Start stats by species (default 2 HP, 1 Power; Ashbloom and Wicklight 1 HP, 2 Power).
- Once-a-battle passives First Spark, Run-up, Updraft, Burrs: once a round (draft). Bodiless out of `OVER`.
- Card name: at most two mark words before the basic skill; the card lists all its marks, each a short line with sign and source colour.
- Screens: Skill Kit, Overview, learning card, setup, battle card; Overview and Setup go back on the action `pause`.
- Two new rules the user approved ("ja passt für mich" to both), see §6. Price in Movement: NO. Any other new battle rule: do not build, report it.
- Also: kit guard without exceptions, leftovers of docs/analyses/2027-01-01-progression-review.md §6, AI, quick builds (Hunter, Besieger), tree_trial, sim; inner world `SAVE_VERSION` raised; delete what is unused; battle.md and monsters.md rewritten (current state, no dates, about 12 000 characters each).
- Not: measuring series. CLAUDE.md applies as always.
- Checks asked for: suite green, `git diff --check`, every species drawn with every talent without errors, short AI battles at ranks 0, 6, 12 without script errors, pictures looked at (tree of one of the 27 and one of the 102, Overview with a pool and a monster, Skill Kit, a battle card with 3 marks), counts by `tree_trial.gd`.
- Report under 700 words: all pools with marks, the 27 own pools, choices, what does not fit, numbers, what is unsure.

## 1. Written, by file (loads; behaviour untested unless noted)

- `progression/data/trees/*` (+ new `general.tres`), `data/skills/*` (35 old cards deleted; new swap, place_block, place_flow, strengthen_hp/_thorns/_movement/_root; split, cragtrunk, spawn kept), `data/monsters/*` (fields first, start, passive, basics, marks, mastery).
- `battle/rules/`: `nx_marks.gd` rewritten; `nx_battle.gd`, `nx_unit.gd` (field `seeds`), `battle_terms.gd` (`MARKS`, `KIND_MARKS`, `fx_text`), `card_lines.gd` (`mark_line`, `turns`) adapted.
- `progression/definitions/`: nx_tree, nx_monster, nx_skill, nx_basics (new), nx_category, nx_content, nx_kit (no `EXCEPTIONS`).
- `progression/growth/`: drawn_tree (now an instance class; `NxDrawnTree.draw(sp, rng, talent, start)`), growth, nx_build, nx_stats (`natural(stage, sp = null)`).
- `battle/ai/nx_ai.gd`.
- `battle/screen/`: nx_battle_screen (Swap and Move chosen by end square, price reasons, "acts in N turns"), skill_signs (`SOURCES`, `source_color`, BBCode `card_text`), battle_help; `battle/board/nx_board_2d.gd` (⚡2 at the figure).
- `progression/screens/`: card/growth_card, kit/skill_kit + skill_kit_screen (rewritten), overview/nx_overview (new page "Everybody", own pools with the monsters, page "Own things" gone), setup/nx_setup_screen. Overview and Setup have `_unhandled_input` on `pause`.
- `overworld/inner_world/inner_world.gd`: `SAVE_VERSION` 5 (only that line).
- `tools/tree_trial.gd` rewritten (counts), `tools/playstyle.gd`, `tools/sim.gd` (comments, ids).

## 2. Half done, known faults

1. **`drawn_tree.gd:144` `_skill`: "Out of bounds get index '0'"** at talent 3: no pair of skill and mark is left and `_pick` gets an empty list; the errors at lines 132, 141, 186 follow from the empty entry. Talents 1 and 2 ran clean over all 129 species, 10 trees each. Which species was not printed; probably the Void (one Kin, no Element, for the first two entries only `kin` is open). Likely repair: open `all` when nothing is found, and leave the entry out if there is still nothing (its callers must bear that).
2. **Upgrade knots with one open entry:** 143 of 5160 at talent 1, 98 of 5160 at talent 2. The order asks for two; not looked into.
3. `tools/playstyle.gd`: the closing list now adds mark names with 0, while the counts go by card id (`strike/Charging`): the two do not meet. Line ~273 still names the kind `usurp`, which is gone.
4. `git diff --check`: trailing whitespace in `nx_category.gd:26` and `nx_kit.gd:119`.
5. `CardLines.MOST` (72 characters a line) not checked against all mark lines.
6. Never seen on screen: every changed screen. In `growth_card.gd` the last body knot can have 3 entries.
7. **13 test files do not compile** (battle: shapes, test_battle, test_board, test_card_lines, test_marks, test_own_body, test_own_things; progression: test_attacks, test_drawn_tree, test_growth, test_kit, test_learning_card, test_skill_kit). They call what is gone: `NxBasics.bare/offered/upgrades_of/fits/sides/nodes/node`, two-argument `NxBasics.card`, `NxContent.own_card/own_nodes/own_skill/SHAPE_NEXT/STATUE_EFFECTS/hits_at_once/mastery_text/nodes`, `NxKit.EXCEPTIONS`, `ALSO`, `PICK_KINDS`, `SkillKit.OWN/parts/effects`, static `NxDrawnTree._entry/_skills/_masteries/_stats/_alike/_has_surge`. Full list: `/var/tmp/rotb_marks/load.log`.

## 3. Not begun

- Tests: the 13 files above, one test for each of the two new rules, tests of start, knots and pools by the new order; then the suite (before the rebuild 261 of 261 green; the menu and state-sign tests came after).
- `docs/battle/battle.md`, `docs/battle/monsters.md` (still describe the old model). Seen there: the "conditions" sentence in monsters.md §4 is too strict; "7 cards at most" can be 8 with Split.
- `godot/README.md` (progression rows, Overview, Skill Kit), `godot/tools/README.md` (tree_trial row: now `[<trees a species and talent> [<seed>]]`, counts all species; the `take=` ids, `strike=`).
- AI battles at ranks 0, 6, 12; pictures; `git diff --check` clean; a search for left-over old words; the report.

## Counts so far (`tree_trial.gd -- 10`, all 129 species, seed 1; talent 3 broken by fault 1, so no numbers for it)

- Pairs of skill and mark a monster can be offered: 41.4 on average without its own pool (25 to 53): Kin 12.0, Element 17.0, everybody 12.5; own pool 2.2.
- Skill knots: talent 1 always 2 (3 with ⌂), talent 2 always 3 (4 with ⌂); 40 of 5160 knots have no ⌂ (the Void). Same basic skill twice in a knot: 0 of 5160, 3 of 5160.
- Upgrade knots by open entries: talent 1: 3 in 3718, 2 in 1299, 1 in 143; talent 2: 3 in 545, 2 in 4517, 1 in 98. ● left out for want of room: 0 and 262.
- Mastery: talent 1 always 2; talent 2: 3 in 1280, 2 in 10. 46 different body knots; no tree without Power at the first two.
- Alike, talent 1, of 100 entries: two trees of one species 34, two species of one Kin and Element 31, any two 6.

## 4. Chosen without the user (all drafts)

All names, numbers and the Speed of every mark; which mark sits in which pool; and:
- Every mark counts its Speed, the first one of a card too.
- Heavy and the longer wait never together on one card. First marks at the start never have a price of HP or AP, the wait, heavy or seed (`NxBasics.NOT_AT_START`).
- Marks that make another kind of skill (rush, line, flood, toll, flight) go only on a card without other marks.
- The limit entry ("HP at most 5") cannot be open on all paths, so it stands as a third entry of the last body knot in up to 25 of 100 trees, where it can bite.
- The second own mastery of each monster is dropped. Steadfast deleted, Unblinking kept. One Mind and Tempest do nothing on Strengthen, which faces nowhere.
- An upgrade knot shows a third open entry where there is room. Two general entries in one skill knot do not occur.
- Source colours: Kin green, Element violet, everybody text colour, own pool gold.
- Skill Kit: filters for Kins, Elements, monsters (own pools hidden at first); it also lists the monsters that can have the card. Random draws a card some monster can have.
- AI: `idle` was formerly always false for marked cards; repaired.

## 5. What did not fit the kit

- Cragtrunk (Rootcrag) and Spawn (Reedtoad) stay own passives, not marks on a basic skill.
- Split (Swarm mastery) stays a card of its own.
- Anchored Crag (Rootcrag) and Leaping Spawn (Reedtoad) change the monster, not a card: entries of the own pool without a basic skill.
- Apart from the two approved rules I added no battle rule I know of; no independent check of that has been made.

## 6. The two new rules

Both are coded, in the card texts, the AI and the screens; neither has a test, a doc line or a single run.
1. **Price of 1 HP or 1 AP of the next turn** (`payhp`, `payap`; `NxMarks.price_why`, `_pay`): paid as the skill is used; the last HP cannot be paid; no damage, nobody felled; at most 1 AP of a next turn goes missing together with stolen AP, else the card is greyed. In: Burning (Fire), Overloaded (Thunder), own marks of Razorgrass and Galelocusts (HP) and Nightcoil (AP).
2. **A Surge that waits a turn longer** (`wait`; `NxBattle.turns_left`, `CardLines.turns`): acts at the start of the turn after the next one of its Copy, no second attack announced in between. In: Looming (Stone), 1 damage and 1 Power more, −2 Speed.

## 7. Running the checks, pitfalls

- `. /var/tmp/rotb_marks/env.sh` sets `$G` (Godot), `$P` (copy `/var/tmp/rotb_marks/proj`), own XDG dirs, and gives: `syn` (repo → copy), `imp` (import; once after new classes or files), `run res://tools/x.gd -- args` (`T=` seconds), `chk` (sync, load every script, list parse errors). If `/var/tmp` was cleared: rsync godot/ without .godot and reports to a copy, own XDG_DATA_HOME/CONFIG/CACHE, `--import`.
- Suite, over 4 minutes, in the background: `timeout 1200 $G --headless --path $P -s -d res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -c -a res://tests </dev/null > $B/suite.log 2>&1; grep -a "Overall Summary\|FAILED\|SCRIPT ERROR" $B/suite.log`
- Pictures: `env -u WAYLAND_DISPLAY timeout 120 gamescope --backend headless -W 1920 -H 1080 -w 1920 -h 1080 -- $G --display-driver x11 --rendering-driver opengl3 --audio-driver Dummy --path $P -s res://tools/<probe>.gd`; probes only in the copy, named `zz_*` (`syn` leaves those alone).
- Always `timeout` and `</dev/null`; stop only programs you started, never `pkill -f`. A wrong typed-array assignment hangs a script instead of ending it.
- `@export` packed arrays never with `= []`. No keys in code, only actions. The user's saves in `~/.local/share/godot` stay untouched.
- The scripts in `/var/tmp/rotb_marks/gen/` have been applied: `battle.py`, `terms.py`, `kit.py`, `content.py`, `screens1.py`, `screens2.py` must not run again. `data.py` writes the pool data anew and would overwrite later edits by hand.

## 8. All pools as built (from the game's own texts; in brackets the basic skills)


**General** (`general`)
- Fierce (strike, surge): +1 dmg · −2 Speed
- Wide (strike, surge, push): also left and right · −1 Speed
- Long (strike, surge, push, pull, swap, place): 1 square longer · −1 Speed
- Far (push): pushes 1 further · +1 Speed
- Far (pull): pulls 1 further · +1 Speed
- Far (move): 1 further · +1 Speed
- Heavy (surge): +1 AP cost, +1 dmg, +1 Power · −3 Speed
- PASSIVE Flow Step: a normal step ignores Flows, but they still carry it at the start of its turn or when pushed

**Aquatic** (`kin_aquatic`)
- Dragging (strike): 1 square longer · the first one only · pulls 1 · +1 Speed
- Dragging (surge): 1 square longer · pulls 1 · +1 Speed
- Towing (move): who stands behind it comes along · +1 Speed
- Whirling (pull): on all 4 sides · −1 Speed
- Whirling (surge): on all 4 sides · 1 size larger · pulls 1 · −1 dmg · −1 Speed
- Eddying (strike, push, pull, move): then enemies 2 away in all 4 directions are pulled 1 · +1 Speed
- PASSIVE Suction: an enemy Copy on the 4 squares around it pays 1 more for a step
- MASTERY Maelstrom: every pull moves 1 further, and every Pull reaches 1 further
- MASTERY Drifting Anchor: its pulls move own Statues too, 1 square per action

**Beast** (`kin_beast`)
- Charging (strike): pushes 1 · goes after who it pushed · +1 Speed
- Charging (surge): pushes 1 · goes after who it pushed, or 1 ahead if nobody is there · +1 Speed
- Charging (push): goes after who it pushed · +1 Speed
- Hauling (strike, surge): goes 1 back and takes who it hit ahead along · +1 Speed
- Hauling (pull): goes 1 back and takes it along · +1 Speed
- Barging (move): pushes who stands in its way 1 and goes on · +1 Speed
- Leading (strike, push): own Copies beside it go 1 the way it faces · +1 Speed
- Leading (move): own Copies beside it come along · +1 Speed
- PASSIVE Pursuit: the first time in a turn that a skill at once of it moves an enemy Copy it hits it has 1 free step
- MASTERY Stampede: every push moves 1 further, and it goes along
- MASTERY Bloodlust: every Strike deals 1 damage more

**Flora** (`kin_flora`)
- Rooted (strike, push, pull): with no enemy in reach: from its Statue
- Rooted (move): may jump to its Statue first and go on from there
- Steady (strike, push, pull, move): nothing moves it until its next turn
- Steady (surge): nothing moves its Copy while it waits
- Homing (strike, surge, push, pull): then it is back on its Statue, if that is free · +3 Speed
- Entwining (strike, surge, push, pull, move, swap, place, strengthen): nothing moves own Copies beside it until their next turn
- PASSIVE Deep Soil: nothing moves it while it stands on its Statue
- MASTERY One Root: every skill but the Surge may go out from its Statue
- MASTERY Evergreen: a fallen Copy is back 1 round sooner

**Scaled** (`kin_scaled`)
- Running (strike, surge, push, pull): first runs up to 2 straight, until it reaches an enemy · +1 Speed
- Coiling (strike, surge, pull): who it pulls lands behind it · +1 Speed
- Rushing (surge): as it acts it first runs up to 2 straight, until it reaches someone · +1 Speed
- Slithering (move): goes through others · +1 Speed
- PASSIVE Run-up: its first run in a round goes up to 2 squares further
- PASSIVE Smooth: its steps go over an own Copy in the way
- MASTERY Endless Coil: every Strike, Surge, Push and Pull first runs 1, and every run goes over others
- MASTERY Strike from the Grass: every Strike and every Surge runs 2 squares first, or 2 further

**Spirit** (`kin_spirit`)
- Trading (strike, surge): changes places with who it hits
- Trading (pull): then changes places with it
- Trading (move): who stands in its way goes to where it began
- Sparing (strike, surge, push, pull): does nothing to its own side
- Shifting (strike, surge, push, pull): then changes places with its nearest own Copy · +1 Speed
- Mirrored (swap, move): or changes places with any other own Copy · +3 Speed
- PASSIVE Bodiless: takes no damage from the skills of the Copies of its own side
- MASTERY Ghost Walk: its steps and every Move go through others
- MASTERY One Soul: no skill of it touches its own side, and the cards of its side do not hurt it

**Stone** (`kin_stone`)
- Shoving (strike, surge): pushes 1 · +1 Speed
- Ramming (move): pushes who stands ahead at the end 2 · +1 Speed
- Throwing (strike, surge): throws who it hits up to 2 far, over others · +1 Speed
- Throwing (push): throws it over others instead, 1 further · +1 Speed
- Braced (strike, surge, push, pull, move): until its next turn: −1 dmg taken
- Looming (surge): waits 1 turn longer · +1 dmg · +1 Power · −2 Speed
- PASSIVE Surefooted: a Flow does not carry it
- MASTERY Avalanche: every push moves 1 further
- MASTERY Moving Mountain: its pushes move own Statues too, 1 square per action

**Swarm** (`kin_swarm`)
- Swarming (strike, push, pull, move, swap): twice a turn, each time for its AP
- Sending (strike, surge, push, pull, move): the nearest other own Copy goes 1 the way it faces · +1 Speed
- Gathering (strike, push, pull): the first own Copy ahead comes up to it · +1 Speed
- Joining (move): or goes beside another own Copy · +3 Speed
- PASSIVE Brood: a new Copy comes on the square where one of them fell, if that is free
- MASTERY Split: teaches Split: two Copies in place of one
- MASTERY One Mind: every skill that faces somewhere sends the nearest other own Copy 1 square

**Void** (`kin_void`)
- Nailing (strike, surge, push, pull): a waiting attack of who it hits stays on its squares
- Halting (strike, push, pull): a waiting attack of who it hits acts a turn later, once
- Slowing (strike, surge, push, pull): who it hits: −20 Speed next round
- Usurping (push, pull): takes over a waiting attack of who it hits; ends the turn · costs 1 AP more
- PASSIVE Last Call: its Statue: when an enemy announces an attack on it, it calls a Copy it misses at once, and that Copy takes a turn at the end of the round, in which it announces nothing
- MASTERY Unblinking: skills that act at once deal it no damage
- MASTERY Event Horizon: every pull moves 1 further, and every Pull reaches 1 further

**Winged** (`kin_winged`)
- Flitting (strike, push, pull, move, swap, place, strengthen): then 1 free step · +1 Speed
- Flitting (surge): on announcing: 1 free step · +1 Speed
- Swooping (strike, surge, push, pull): first flies up to 2 straight over others, until it reaches an enemy · +1 Speed
- Soaring (move): goes over others and Blocks · +3 Speed
- Circling (surge): once it has acted: 1 free step · +1 Speed
- PASSIVE Updraft: once a round, after it has announced an attack, it has 1 free step
- MASTERY Sky Dance: every card gives 1 free step, or 1 more
- MASTERY Open Sky: its steps and every Move go over others and Blocks

**Earth** (`elem_earth`)
- Walling (strike, push, pull): leaves a Block beside the square it stood on
- Walling (surge): on announcing: a Block beside its Copy
- Shedding (move): leaves a Block where it began
- Heaping (strike, push, pull, move): then a Block beside its Statue
- Heaping (surge): on announcing: a Block beside its Statue
- Penning (strike, surge, push, pull): a Block right behind who it hits
- PASSIVE Cairn: with every new Copy a Block comes on a free square beside its Statue
- MASTERY Rubble: a Block that one of its attacks breaks deals 1 damage around it
- MASTERY Rampart: every Strike, Surge, Push and Pull leaves a Block beside it

**Fire** (`elem_fire`)
- Blazing (strike, surge, push): on all 4 sides · −1 Speed
- Heated (strike, surge, push, pull, move, swap, place, strengthen): its next Strike or Surge: 1 size larger · +2 Speed
- Fanning (strike, surge, push, pull, move): next Strike or Surge of own Copies beside it: 1 size larger · +2 Speed
- Bursting (strike, move, swap): then everything beside it is pushed 1 outward · +1 Speed
- Burning (strike, surge): costs 1 HP · +1 dmg · 1 size larger · −2 Speed
- PASSIVE First Spark: its first Strike or Surge in a round is 1 size larger
- MASTERY Wildfire: every Strike and every Surge is one size larger
- MASTERY Furnace: every Surge deals 1 damage more

**Metal** (`elem_metal`)
- Thorned (strike, surge, push, pull, move, swap, place): until its next turn: 1 dmg to enemies that come beside it
- Barbed (surge): 1 dmg to enemies that come into its squares while it waits
- Spiked (push, pull): +1 dmg · costs 1 AP more · −2 Speed
- Hedging (strike, surge, push, pull, move, swap, place, strengthen): own Copies beside it have Thorns 1 until their next turn
- PASSIVE Burrs: once a round, as it announces an attack: until its next turn an enemy that comes onto a square beside it takes 1 damage
- MASTERY Iron Garden: its Thorns never end
- MASTERY Honed: every Strike gives it Thorns, and all its Thorns deal 1 damage more

**Shadow** (`elem_shadow`)
- Covered (strike, surge): 2× a battle: the next skill that hits it deals nothing
- Covered (push, pull, move, swap): once a battle: the next skill that hits it deals nothing
- Veiled (strike, surge, push, pull, move, swap, place, strengthen): once a battle: Cover for own Copies beside it
- Stalking (strike, surge, push): from behind the first enemy within 2 ahead · +3 Speed
- Thieving (strike, surge, push, pull): steals 1 AP of the next turn of who it hits, 1 a turn at most · +2 Speed
- PASSIVE Dusk: every Copy of it after the first comes with Cover: the next skill that strikes it deals nothing
- MASTERY Long Night: its Surges give Cover every time
- MASTERY Shared Dark: own Copies beside it get its Cover too

**Thunder** (`elem_thunder`)
- Charged (strike, push, pull, move): 2× a battle: +1 AP next turn · +2 Speed
- Charged (surge): +1 AP in the turn it acts · +2 Speed
- Quick (strike, surge, push, pull, move, swap, place, strengthen): +20 Speed next round · +2 Speed
- Sparking (strike, surge, push, pull, move): own Copies beside it: +20 Speed next round · +2 Speed
- Swift (surge): costs 1 AP less · +2 Speed
- Overloaded (strike, surge): costs 1 AP of its next turn · +1 dmg · +20 Speed next round
- PASSIVE Static: has 10 Speed more
- MASTERY Charged Storm: every Surge gives 2 AP in the turn it acts
- MASTERY Storm Front: 20 Speed more in every round

**Water** (`elem_water`)
- Flowing (strike, push): leaves a Flow under who it hit, the way it faces
- Flowing (surge): once it has acted: Flows on its squares
- Flowing (pull): leaves a Flow under who it pulled, toward itself
- Flowing (move): leaves a Flow from where it began
- Drifting (strike, push, pull): leaves a Flow under itself, the way it faces · +1 Speed
- Moated (strike, push, move): then Flows lead away from it on all 4 sides
- Moated (surge): on announcing: Flows lead away from it on all 4 sides
- Steering (strike, push, pull, move): every Flow in the line ahead turns its way
- PASSIVE Wet Feet: has 1 Movement more in a turn it begins on a Flow
- MASTERY High Tide: every basic skill leaves a Flow
- MASTERY Flood: every Surge is one size larger

**Wind** (`elem_wind`)
- Fleet (strike, surge, push, pull, move, swap, place): +1 Movement next turn · +1 Speed
- Lifting (strike, surge, push, pull, move, swap, place, strengthen): nearest other own Copy: +1 Movement next turn · +1 Speed
- Sweeping (strike, surge, push, move): every other own Copy goes 1 the way it faces · +1 Speed
- Becalming (strike, surge, push, pull): who it hits: −1 Movement next turn · +1 Speed
- PASSIVE Breeze: each of its Copies has 1 Movement more in its first turn
- MASTERY Tempest: every card sends each other own Copy 1 square the way it faces
- MASTERY Horizon: every Strike and every Surge reaches 1 square further

**Wood** (`elem_wood`)
- Growing (strike, surge, push, pull, move): 2× a battle: +1 HP
- Nursing (strike, surge, push, pull, move, swap, place, strengthen): once a battle: +1 HP for own Copies beside it
- Seeding (strike, surge, push, pull, move, swap, place, strengthen): once a battle: its next Copy comes with +1 HP
- Perennial (strengthen_hp): once more a battle
- PASSIVE Sapling: every Copy of it after the first comes with 1 HP more
- MASTERY Old Growth: 2 HP more, and all HP its cards give themselves is 1 more
- MASTERY Grove: every card gives 1 HP to each own Copy beside it, once a battle

**Abysskraken** (`abysskraken`) · first surge
- Grasping (surge): on announcing: enemies within 2 in all 4 directions pulled 1 · +1 Speed
- Longarmed (surge): on announcing: enemies beside it pulled 1 · +1 Speed
- MASTERY Crushing Arms: who it pulls or hits as a Surge is announced is held

**Ashbloom** (`ashbloom`) · first surge
- Ashen (strike): its own Copy falls for it · costs 1 AP less · on all 4 sides · +2 Speed
- Scattering (strike): pushes 1 · 1 size larger
- MASTERY Ember Seeds: its Statue has a second Copy; its Copies have at most 3 HP and 1 AP less; later ones come with 2 Movement more

**Bellwarden** (`bellwarden`) · first surge
- Tolling (push): pushes every other Copy on the board · costs 1 AP more · once a battle
- Familiar (push): does nothing to its own side
- Echoing (push): once more a battle
- MASTERY Stunning Toll: enemies its Push hits are held

**Bladesoul** (`bladesoul`) · first surge
- Cleaving (surge): also left and right · then it goes to its furthest free square, straight ahead first · −1 Speed
- Shrouded (strike, surge): the next skill that hits it deals nothing
- MASTERY Soul Harvest: fells an enemy Copy at once: all AP and all skills again

**Dunecrawler** (`dunecrawler`) · first surge
- Burrowing (swap): or changes places with any Block on the board · +3 Speed
- Breaking (swap): then everything beside it is pushed 1 outward · +1 Speed
- Sandcoated (swap): the next skill that hits it deals nothing
- MASTERY Quicksand: enemies beside it after a Swap are held

**Duskviper** (`duskviper`) · first strike
- Lunging (strike): rushes up to 2 straight through everyone, to the last free square · +1 Speed
- Stretched (strike): 1 further · +1 Speed
- MASTERY Twin Fangs: every Strike once more a turn

**Dustvulture** (`dustvulture`) · first surge
- Stooping (surge): as it acts it first leaps up to 2 ahead, over everything · on all 4 sides · −1 Speed
- Farsighted (surge): 1 further · +3 Speed
- MASTERY Dust Cloud: every Surge leaves Blocks on its free squares

**Emberfang** (`emberfang`) · first surge
- Searing (surge): also left and right · who falls by it: 1 dmg to enemies on the 4 squares around · −1 Speed
- Terrifying (surge): on announcing: enemies in it −10 Speed
- MASTERY Terrible Roar: as it announces any attack, enemies beside it are pushed 2

**Galehound** (`galehound`) · first strike
- Racing (move): every own Copy flies 2 the way it faces · costs 1 AP more · +1 Speed
- Howling (strike, move): all own Copies: +20 Speed next round · +2 Speed
- MASTERY Second Wind: every Move costs 1 AP less, and goes once more a turn

**Galelocusts** (`galelocusts`) · first surge
- Clouding (surge): from every own Copy at once · −1 Speed
- Ravenous (strike, surge): costs 1 HP · +1 dmg · pushes 1 · −2 Speed
- MASTERY Gale Front: every Surge pushes 2

**Gatelion** (`gatelion`) · first surge
- Gated (push): leaves Blocks on its free squares
- Slamming (push): pushes 1 further · who it hits: −10 Speed next round · +1 Speed
- MASTERY Shut Out: every Push holds who it hits, and goes once more a turn

**Hollowmask** (`hollowmask`) · first surge
- Masked (surge): on announcing: enemies in it attacks turned round · on all 4 sides · −1 Speed
- Mocking (surge): on announcing: enemies in it −20 Speed
- MASTERY Heavy Mask: as a Surge is announced, enemies in it are held

**Kilnguard** (`kilnguard`) · first surge
- Banked (surge): nothing moves its Copy while it waits · until its next turn: −1 dmg taken
- Smoking (surge): on announcing: enemies beside it −10 Speed
- MASTERY Furnace Heart: the first ◆ Surge of each Copy is 2 sizes larger

**Kitespirit** (`kitespirit`) · first surge
- Strung (strike): hits enemies between it and its Statue or an own Copy · costs 1 AP less · +2 Speed
- Crossed (strike): on the diagonals too
- MASTERY Drawn Along: who fells a Copy of it comes onto the square of the fallen

**Leechtide** (`leechtide`) · first strike
- Nourishing (strike, surge): 2× a battle: +1 HP for every other own Copy
- Rich (strike, surge): +1 HP for every other own Copy
- MASTERY Feeding Tide: feeds once more a battle, and 2 AP more in the first turn of each Copy

**Mirefang** (`mirefang`) · first surge
- Flooding (strike): hits every enemy Copy on a Flow
- Sucking (strike): then the Flows carry who it hits · +1 Speed
- MASTERY Quagmire: enemies every Strike hits are held

**Nightcoil** (`nightcoil`) · first surge
- Constricting (surge): on announcing: enemies in it held · 1 square longer · −1 Speed
- Crushing (surge): costs 1 AP of its next turn · +1 dmg · +1 Power · −2 Speed
- MASTERY Death Roll: every Surge takes 1 Power more and is one size larger

**Raincrane** (`raincrane`) · first surge
- Dancing (push): waiting attacks of who it hits face its way · also left and right · −1 Speed
- Encore (push): twice a turn, each time for its AP
- MASTERY Flock: its Statue has a second Copy; its Copies have at most 3 HP and 1 AP less; 10 Speed more

**Razorgrass** (`razorgrass`) · first strike
- Bladed (strike): on all 4 sides · the next skill that hits it deals nothing · −1 Speed
- Reaping (strike): costs 1 HP · +1 dmg · 1 size larger · −2 Speed
- MASTERY Wild Growth: every use makes its Strikes 1 size larger for the battle, for all its Copies

**Reedtoad** (`reedtoad`) · first strike, own passive spawn
- Sticky (strike, pull): who it hits is held
- PASSIVE Leaping Spawn: a Copy called after the start comes with 2 Movement more
- MASTERY Great Spawn: its Statue has a second Copy; its Copies have at most 3 HP and 1 AP less; 2 AP more in the first turn of each

**Rootcrag** (`rootcrag`) · first surge, own passive cragtrunk
- Immovable (strike, push, pull): nothing moves it until its next turn · until its next turn: −1 dmg taken
- Immovable (surge): nothing moves its Copy while it waits · until its next turn: −1 dmg taken
- PASSIVE Anchored Crag: a Flow does not carry it
- MASTERY Deep Roots: 1 Power more for its Statue

**Sparkflies** (`sparkflies`) · first surge
- Sparkling (surge): light mark on the squares around it: 1 dmg · −1 Speed
- Startling (strike, surge): pushes 1 · who it hits: −10 Speed next round · +1 Speed
- MASTERY Flash: 2 AP more in the first turn of each Copy, 10 Speed more

**Thornback** (`thornback`) · first strike
- Pinning (strike): who it hits is held
- Goring (strike, surge): pushes 2 · +1 Speed
- MASTERY Spiked Shell: who fells a Copy of it takes 2 damage

**Thunderdrum** (`thunderdrum`) · first surge
- Drumming (surge): on announcing: enemies beside it pushed 1 · +1 Speed
- Booming (surge): on announcing: enemies in it pushed 1 · +1 Speed
- Deafening (surge): on announcing: enemies in it −10 Speed
- MASTERY Answering Drum: its Surges do on announcing the same from its Statue

**Thundereel** (`thundereel`) · first strike
- Discharging (strike): on all 4 sides · 1 size larger · pushes 1 · −1 Speed
- Numbing (strike, surge): who it hits: −20 Speed next round
- MASTERY Overcharged: may use each of its skills twice in a turn

**Tombgate** (`tombgate`) · first surge
- Entombed (strike): from its Statue · on all 4 sides · −1 Speed
- Sealed (strike): leaves Blocks on its free squares
- MASTERY Sent Back: who fells a Copy of it goes back to its own Statue

**Wicklight** (`wicklight`) · first surge
- Snuffing (strike): its own Copy falls for it · costs 1 AP less · breaks off waiting attacks of who it hits · on all 4 sides · +2 Speed
- Guttering (strike): 1 size larger · −1 Speed
- MASTERY Relight: a Copy given up: its missing Copies come next round
