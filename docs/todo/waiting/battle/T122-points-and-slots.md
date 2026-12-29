# T122 · Points and Slots, a Trial

**Decided:** as a trial in the branch `statue-power`: the Power of a Statue, one Copy for each, Movement new in every turn, Speed by species, damage at once of 1, points and slots, four small pools, a fifth slot by very good feng shui, and a switch for two fallen Statues ([decisions.md](../../../decisions.md), the rows “a trial” that are not replaced).
**Built/Measured:** rules, data, growth, inner world, AI, screens, help, measuring tool ([battle.md](../../../battle/battle.md), [monsters.md](../../../battle/monsters.md), [inner_world.md §5](../../../inner_world/inner_world.md#growing-at-home)); 15 species with two presets, 12 in Random Battle. S080 predates the first playtest changes. The board was easier to read.
**Waiting for:** another Random Battle playtest with two fallen Statues, clearable Flows, revised presets, hover highlights and AI levels.
**Prerequisites:** none.
**Replaces:** T109, T118.

## For the user to decide

After playing:

- **The branch:** whether it goes into `main`, whole or in parts.
- **Readability:** can the player identify the source of each attack and distinguish pushes from pulls?
- **Two ways:** whether hunting Statues and hunting Copies both win, and whether the same monster feels different in its two ways.
- **Choice:** whether four slots out of about 14 entries are a decision, or still too many or too few.
- **Length:** does the two-Statue finish reach 2 to 4 rounds without favouring one approach? Can the side behind still recover?
- **Acting first:** one against one with the same monster the side that acts second won 126 of 168 (S080); whether that is felt, and whether anything balances it.
- **Play:** is Normal fair? Is there room to move? Is 1 immediate damage once per skill per turn enough? Do Flow Step and Last Stand earn their slots?
- **Speed:** whether a fixed Speed makes a species interesting or a slow one hopeless.
- **The sixth slot:** what gives it (a pill, a quest, a place); nothing does yet.
- **The Training Ground:** what it does, now that a home opens the stats.
- **The battle pills** (HP, Movement, AP for good): whether they stay beside points and slots.

## To confirm (chosen without the user)

- **Numbers:** HP 3 to 5 by species, 3 Flows; each stat two points at most; AP 3 from Core on; two upgrades a skill; the Speed of all species.
- **The entries of the pools:** which two upgrades each Kin and which three each Element has, and their names; the first two upgrades and the first mastery of every own skill.
- **Presets:** Boulder and Nest trade HP for Movement and carry Maul or Gust. Duskviper, Reedtoad and Razorgrass replace Emberspit, Drownlily and Bellwarden in the draw. Both ways spend slot one on 1 AP attacks (2 AP before that).
- **Choices:** Raincrane takes Flow Step instead of Strong Rain Hook. Rootcrag and Seedspinner have Last Stand instead of Broad Trunk and Fresh Shoots. Normal is the default. Easy and Normal plan 2 and 4 actions with search budgets of 120 and 600.
- **The first skill of the Kin** is known from the start and takes no slot.
- **Feng shui:** two buildings with good feng shui for the fifth slot; it rests when they are gone.
- **Talent:** 1, 2 or 3 foreign skills to choose from, one taken at most; a Lotus Pool gives the two skills of the Element of its zone.
- **The tamer:** two rises a step.
- **The paths of a Statue** (Call, Plinth) and the masteries of Kins, Elements and stat branches are gone.
- **Statues** are drawn as grey stone, smaller than Copies and without breathing.
- **Saves:** the inner world is kept in a new file; the old one is read once, its steps halved, and stays untouched.

## To do

If the branch is accepted:

- Take out what no monster uses any more: third upgrades and second masteries of own skills, the words of skills and passives (`BattleTerms.ALSO`, `TRAITS`, their rules in `NxBattle`), and the Statue that its own side moves (`statue_moves`).
- Write ways for the other monsters worth keeping, or leave them to chance.
- Look through T91, T96, T107, T113, T114, T116 and T120, whose numbers are those of the skill points.

**Done when:** the user has played it and decided about the branch.
