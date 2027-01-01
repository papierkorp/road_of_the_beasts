# Does the whole game hold together?

Independent design review, 1 January 2027, of `main` at `aa16b3b2`: the battle, the growth of monsters and tamer, and their link with the inner world. A snapshot, no rules. Every proposal and number is a **draft**.

**Evidence.** The rule files, the tasks T123, T127, T130, T131 and T132, the data and the code of battle, growth and Qi Garden were read. In a copy outside the repository, trees were drawn and counted (no battles), and one battle was played by hand for two rounds on the real rules. My own verdict was written down before `docs/analyses/` and `docs/decisions.md` were opened; [§9](#9-against-earlier-reviews-and-decisions) says what they changed. The simulation log was looked at before that.

**Not done:** no battle series, no window, no human play, no paper battle at rank 12. The unfinished build of T132 in `/var/tmp/rotb_garden/proj` was only searched, not reviewed.

**Marks:** [V] verified in rules, data or code · [I] inferred · [T] taste.

## 1. Verdict

**It holds, with changes.** Announcing an attack and answering it by pushing is a strong core and should stay. Three things around it do not do what they promise: the draw of a tree makes two monsters of a species less different than it seems, the reward of the feng shui puzzle can be had without the puzzle, and the first ranks have too few AP for the Techniques they teach. The largest risk is none of the rules but the amount: 129 species with their own skills, three crafts, an inner world and eight regions for one person. I would prove the game with 32 species and build the rest only if it holds.

## 2. What is good and should stay

- **Announce and push.** One rule yields threat, answer, position and friendly fire. In the two played rounds I saw at least two sensible actions in most turns. [I]
- **The Statue as goal and life.** It cannot walk away, so a threat on it must be answered. Losing with the last Statue is one sentence. [T]
- **Deterministic, nothing hidden,** with a preview. That makes a loss explainable. [T]
- **A tree that is seen whole when the monster is caught.** Planning instead of rerolling offers. [T]
- **Stat against stat.** It keeps AP from competing with skills. [I]
- **Growth never adds a battle rule.** Keep this barrier whatever else changes.
- **Kin as position, Element as the announced attack.** The best sentence for teaching the game. [T]
- **The groups of one fate.** The Drowned Village is a better reason to collect than a table of pairs. [T]
- **The qi vein as a toy.** The user likes it. The criticism below concerns its reward, not the puzzle.

## 3. Played through

### Two rounds at rank 0

Board of seed 5, no tamers. Side A: Emberfang, Thornback, Rootcrag. Side B: Galehound, Bladesoul, Reedtoad. Every monster has 2 HP, 2 AP, 1 Movement and 1 Power. Each action was carried out by the real rules [V]; the choices are mine.

| Turn | Action | Result |
|---|---|---|
| Placement | slowest first, so Galehound (Speed 55) places last | its Wind Blade covers two enemy Statues without a step |
| 1 Galehound | announces on Emberfang's and Rootcrag's Statues | both would fall at its next turn |
| 1 Emberfang | steps up and strikes Galehound | 1 HP left; its own announcement would come too late |
| 1 Bladesoul | strikes Emberfang | 1 HP left |
| 1 Thornback | walks over a Flow | I found no useful target in reach |
| 1 Reedtoad | bites Emberfang | the Copy falls, its Statue with it |
| 1 Rootcrag | whips through Thornback into Galehound | Galehound is out, Thornback has 1 HP left |
| 2 Bladesoul | strikes Thornback | Thornback is out |
| 2 Reedtoad | bites Rootcrag | 1 HP left |
| 2 Rootcrag | announces Upheaval | its squares also hold its **own** Statue |

- **Good:** protect or counter, which target, and friendly fire were real decisions.
- **Bad:** three of six monsters were gone after two rounds. No Copy came back, no Statue was ever exposed, and a tamer could not have acted before round 2. The full battle system is not present at this rank.

### Trees from first to last rank

Real trees at Common talent, seed 1, except the last row. “Weak” means: both entries serve the same plan, or one does next to nothing. These judgements are mine [I].

| Monster | Real choices | Weak or false choices |
|---|---|---|
| **Emberfang** (Beast, Fire) | 1 Pounce or Maul · 3 Pursuit or Long Stride · 9 Reserve or Ashes · 12 Battle Cry or Terrible Roar | 4 Stoke or Kindle: both enlarge a Surge that Rise enlarges anyway · 7 two Surge upgrades · 10 two Strike upgrades |
| **Thornback** (Scaled, Wood) | 1 Slither or Ram · 9 Flow Step or Bodyguard · 12 Spiked Shell or Thick Shell | **10 Long Rush or Long Body: the same effect and the same Speed under two names** · 7 two Surge upgrades |
| **Hollowmask** (Spirit, Shadow) | 1 Mirror Walk or Shift · 3 Bodiless or Long Stride · 12 a second Copy or a Hold | **10 Wide Touch or Wide Haunt: the same effect** · 4 Cover for itself or for another |
| **Rootcrag** (Flora, Earth) | 3 a longer Strike or a larger Surge · 9 Long Stride or Roots · 12 Crag Bark or Deep Roots | 1 Take Root or Shared Roots: both only root · 4 a Block one or two squares away |
| **Bladesoul** (Spirit, Metal), seed 2 | 4 Mirror Walk or Passage · 9 Retaliation or Long Stride · 12 Faded Blade or Soul Harvest | 1 Quills or Barbs: no way to answer an attack in the first stage · 7 two Strike upgrades |

Rank 6 is missing on purpose: it is the same question for everyone ([problem 3](#problem-3-the-draw-hardly-makes-individuals)).

## 4. The seven questions

1. **Does it hold? Where is the fun?** Yes, with changes. The fun is reading a threat and turning it round with few means [I]. What distracts: near-identical upgrades, many special words, and systems that open at once around the battle.
2. **Battle.** Real decisions: yes in most turns of the played rounds. Readable: the board rules are, the sum of special effects is not: 197 passives and 97 extra effect words stand in `BattleTerms` [V], not all of them in use. Dominant strategy: none proven. Suspects are AP first and high Speed. Dead end: a slow team without a push at rank 0. Superfluous for now: nothing in the core.
3. **Progression.** Not every choice is one. Two monsters of a species play differently through the **player's** choice, hardly through the draw. Whether that carries 128 monsters is unproven; bot series S089 saw differences in only about five directions, before the kit. The tamer fits by theme but grows much for one or two uses a battle.
4. **Inner world.** It connects well as a place for the collection, for a second build and for catching up. Into it drives a new monster or find, out of it the wish for pieces and springs. Today the strongest pull, the ⌂ entries, ends after one visit.
5. **Feng shui.** The puzzle makes sense, its effect on monsters is chosen wrongly. See [§6](#6-feng-shui-the-plan-against-four-alternatives).
6. **The loop.** See [§7](#7-the-loop-and-where-it-breaks).
7. **Too large for one person:** the number of species, smithing and arrays as further puzzle crafts, and eight full regions. See problem 1.

## 5. The problems, most severe first

### Problem 1: The content is larger than the proof

- **What:** 129 species each have a signature skill, two offered upgrades and two masteries. 113 still have to be moved to the kit (T131). That is about 565 single pieces [V, 113 × 5]. Nothing of the new state has been played.
- **Why it hurts:** the player has to learn hundreds of exceptions, the developer has to redo them after each change of the battle. The goal says “few, uniform rules”.
- **Proposal:** freeze at **32 species**: the 16 of the test set and 16 more, chosen from the groups of fate so that two regions are complete. The other 97 stay in the data, untouched and not drawn. Smithing and array plates wait.
- **Costs:** no code to speak of; a list and a decision. **Lost:** “two for each pair of Kin and Element” as a near goal, and breadth in a first version.

### Problem 2: The reward of the garden can be had without the garden

- **What:** the ⌂ entries stay when the home goes ([monsters.md §6](../battle/monsters.md#6-growth)). The Heart opens all of them for the monster bound to it, and binding and releasing cost nothing (`growth_card.gd:314` and `:320`).
- **Example [V]:** I let all 16 test monsters choose with the Heart's help, one after the other. Each kept all four ⌂ entries without Heart or home. T132 keeps the Heart's binding, and `HEART_FITS` stands in the unfinished copy too.
- **Without the Heart it remains easy:** one home has to be positive only at the moment of choosing. In 20 boards of the prototype a rough random search made 156 of 200 homes positive when each was treated alone and everything could be moved; a lower bound. The hard puzzle, many at once, is never asked for.
- **Not “choice, never strength”:** in 957 of 2560 trees a ⌂ entry is a damage upgrade [V]. A third entry is an advantage anyway.
- **Why it hurts:** whoever sees through it skips the puzzle; whoever does not takes it for a duty before each choice.
- **Proposal:** take the monsters' growth out of the puzzle. ⌂ entries become ordinary third entries, opened by milestones in the overworld. The garden is rewarded **as a whole**: 3, 5 and 7 homes positive **at the same time** each open something once (land, a resident's story, a rare Relic). Counting homes together cannot be bypassed one by one.
- **Costs:** small to medium. `GROWTH` in `qi_garden_rules.gd:24` already counts positive homes, but the inner world needs its own rewards. Best before T132 is finished. **Lost:** the feeling that a good home makes a monster stronger.

### Problem 3: The draw hardly makes individuals

- **Stats [V]:** `_stats` (`drawn_tree.gd:101`) offers 8 steps, but natural growth and the maxima leave room for only 9: 2 HP, 2 Movement, 2 AP, 3 Power. So every tree offers all of them but one. In 2580 trees only four combinations occurred. “Weighted by species” shifts order and pairing, hardly the content.
- **Damage knot [V]:** its pool holds exactly two entries for all 128 species: Strike +1 or Surge +1.
- **Entries [V]:** with the project's own `tree_trial.gd`, 60 trees a species, two trees of a species share 75 % of their entries.
- **Same effect twice [V]:** 183 of 6140 upgrade knots offer one effect under two names, in 7 % of trees.
- **One-sided late knots [V]:** in 1565 of 5120 both entries belong to the same pool. Who follows the other attack has no choice there.
- **Nothing for who hunts Statues [V]:** more Surge damage takes no more Power: 2 and 4 damage both left 3 of 4 (`nx_battle.gd:2760`). Two of the four Surge upgrades and the whole damage knot only help against Copies.
- **Why it hurts:** the promise “two players end with different ones” rests on the player alone, and a second catch of a species disappoints.
- **Proposal, in this order:**
  1. Never draw two entries with the same effect into one knot.
  2. Give the damage knot a third entry: the unused third upgrade of the signature skill where there is one (33 species, T130), else a larger Surge.
  3. Each late upgrade knot sets one Strike entry against one Surge or own entry.
  4. Three body knots instead of four. Then 6 of 9 steps are offered and individuals differ. The free knot goes to an upgrade of a learned Technique, which is decided already (T130).
- **Costs:** 1 to 3 small, in `drawn_tree.gd` with tests; 4 medium, since presets and old trees are affected. **Lost:** some surprise, and the clean rule of three knots of the same kind a stage.

### Problem 4: The first ranks teach Techniques that do not fit into a turn

- **What [V]:** a monster starts with 2 AP. Strike and Surge cost 2 each, most Techniques 1. Rank 1 is a Technique, so using it means not attacking. In 1531 of 2560 trees the first body knot offers no AP; then it comes at rank 5 at the earliest, or by nature at rank 6.
- **Few answers [V]:** 34 of 129 species can push or pull at once at rank 0 by Strike or signature. In 401 of 2560 trees the first knot holds two Techniques of the Element, which, but for the Flows of Water, move no enemy.
- **Why it hurts:** the first hours show a poorer game than the later ones, and the first choice feels useless.
- **Proposal:** start with **3 AP** and drop the natural AP at Core: two numbers in `nx_stats.gd:8` and `:12`. The values from Core on stay the same. With 3 AP still only one attack fits beside a Technique. Also pair one Kin with one Element Technique in both skill knots, so each asks “position or power?”.
- **Costs:** small; rules, tests and a few battles to compare. **Lost:** the leap at Core. **Risk:** who takes AP at rank 2 then has 4 and uses both attacks a turn; that must be watched.

### Problem 5: The most frequent battle is the weakest

- **What [V]:** a wild monster stands alone against three ([overworld.md §1](../overworld/overworld.md#1-what-is-set)). It acts once while the player acts three times, at 1 Power in the first ranks.
- **Why it hurts [I]:** it can hardly build a threat that matters. The player learns routine where the game wants to teach reading. Catching asks for a fall on one square within one turn, which may be luck or the only interesting part.
- **Proposal:** wild groups of two or three as the normal case, drawn from the groups of fate; a single one only as a strong beast with more Power. One of a group is caught, the others flee.
- **Costs:** medium: the rule, catching with several targets, and teams for the map. **Lost:** quick battles. Keep a way to skip far weaker ones.

### Problem 6: High Speed pays twice

- **What [V]:** the slowest places first and the fastest acts first (`nx_battle.gd:178`). The fastest monster sees every Statue and then has the first turn. Speed ranges from 5 to 87 and cannot be trained beyond a few points.
- **Example:** Galehound above.
- **Why it hurts [I]:** slow species may be a handicap without a trade. Against it: between two turns of a monster everybody else acts once, so a slow one is not easier to hit.
- **Proposal:** the fastest places first. Who acts first shows its hand first.
- **Costs:** one comparison, the AI's placement, tests. **Lost:** nothing I can name; the seat balance must be looked at again.

### Problem 7: The tamer grows on a ladder of its own for one or two uses

- **What [V]:** 16 steps for the tamer, 12 ranks for a monster. Up to Foundation it may use one skill a battle, later two, from round 2 on.
- **Why it hurts [I]:** many rises change a battle little, and two ladders with the same stage names but other steps are hard to keep apart.
- **Proposal:** 8 rises, two a stage, at the same points as the monsters' stages; fewer “second use” upgrades.
- **Costs:** medium: tree, Pavilion, presets. **Lost:** small steps of reward.

### Problem 8: Talent is a pure advantage

- **What [V]:** 60, 30 and 10 of 100 monsters have one, two or three foreign entries; only one may be taken, yet more choice is never worse.
- **Why it hurts [T]:** the first monster, to which the player is attached, is likely Common. The game then says: catch it again.
- **Proposal:** let a monster gain foreign entries by milestones, so talent is a head start and no ceiling.
- **Costs:** small. **Lost:** some of the hunt for the best one, which the user wants to keep.

## 6. Feng shui: the plan against four alternatives

| | What it gives | Can it be bypassed? | Duty? | Cost | What is lost |
|---|---|---|---|---|---|
| **Plan (T132)** | a positive home opens ⌂ entries, a second build and catching up | yes, by the Heart or one home at a time | likely before each choice | being built | — |
| **A: the garden as a whole** | 3, 5, 7 homes positive at once open land, stories, Relics; no growth of monsters | hardly, it counts at the same time | no, nothing in battle is missing | small change of the plan | the home as a source of strength |
| **B: without any influence** | the garden is a place to look at; monsters behave differently in positive homes | nothing to bypass | no | smallest | a goal for players who do not decorate |
| **C: the vein as a puzzle in the overworld** | set puzzles at springs, tombs and gates; solving one frees the spring | no, each is set | only where it blocks the way | medium: each made by hand; the five of the prototype are a start | free building as the main puzzle |
| **D: neighbours teach** | a monster learns the signature skill of one it lives beside | no, it needs the right neighbour | likely for strong skills | medium | drawn foreign entries; one more growth rule |

D builds on an idea of the earlier review ([teachers in place of dice](2026-12-30-progression-after-rebuild.md#8-proposals)).

**My recommendation: A, with a few puzzles of C for the rare springs.** Free building stays calm, the set puzzles are the hard ones. The second build and catching up should belong to every monster at the Heart, without a puzzle: they are comfort for a large collection. If the home must touch a monster, then only in ways that do not matter in battle.

## 7. The loop, and where it breaks

**Meant:** overworld → battle → growth → inner world → overworld.

| Link | State |
|---|---|
| Overworld → battle | breaks at the lone wild monster (problem 5) |
| Battle → growth | clear: Qi. Amounts and breakthroughs are not defined |
| Growth → inner world | a pull that ends after one visit (problem 2) |
| Inner world → overworld | good in idea: springs, pieces and strength lie outside. But strength only serves the garden, and the yield of homes feeds crafts that are not settled |
| Collection → team | **the largest gap [I]:** three fight, and nothing asks for the thirtieth monster |

**For the last gap:** the strong opponent of a region is seen beforehand, which is good. Add tasks that ask for **certain** monsters: a gate that opens to a whole group of fate, a trial with one Kin only. With free catching up that is enough; no new system is needed.

## 8. A counterproposal for the whole

Only the frame gets smaller, the core stays. I hold this to be the better first version [T].

- **Battle:** as today. 3 AP at the start, the fastest places first.
- **Monsters:** 32 species in two regions, built from groups of fate. Each Kin and Element four times.
- **Growth:** twelve ranks. Every knot asks a question with two different answers: position or power, Strike or Surge, one stat or another. Three body knots. Foreign and ⌂ entries come from milestones outside.
- **Tamer:** same four stages, 8 rises, no ladder of its own.
- **Wild battles:** groups of two or three. One is caught.
- **Inner world:** home of the collection. The Heart gives every monster two builds and catching up. The garden is the free puzzle and is rewarded as a whole.
- **Springs:** each region has one, behind a guard and a set vein puzzle.
- **Crafts:** alchemy alone. Smithing, array plates, breeding, Time zones and sect ranks wait.
- **Goal:** two pieces of the legacy and a first great beast as the end of this version.

**What it costs:** almost no new code, but the courage to leave finished things aside. **What is lost:** the size of the vision for now. **When to extend:** once strangers want to play on after the second region.

## 9. Against earlier reviews and decisions

**What changed my mind**

- **2 Power at the start:** I had noted it as my remedy for the thin first ranks. The log speaks against it: in S086, with more Power, the rows averaged 4.5 to 6.0 rounds, and “Lost with the last Statue, and a Power less” is a reasoned decision. S088 shows 1 Power with this win rule at rank 0: 4.58 rounds on average, 448 of 2178 battles under 3 and 828 over 5. Both series are bots on the growth before the drawn tree, so hints only. But more Power would likely lengthen battles that are often long already. I propose 3 AP instead.
- **The falling edge:** I had thought it hardly matters. The same numbers say it does.

**Where I differ**

| Decision or review | My view |
|---|---|
| “128 monsters and the Void”, “Species stay free” | aim yes, near goal no: 32 first |
| “The Heart stays as it is” | it undoes the puzzle since choices stay; originally a released monster forgot everything |
| “The home opens shut entries” | wrong reward for a good puzzle |
| “Positive homes do not strengthen the Heart” | agreed for strength; but count them for other rewards |
| “Collecting the same monster shall pay” | good aim, but the draw hardly delivers it today |
| The slowest places first (“One placement”) | the log names no reason; I would turn it round |
| [Progression after the rebuild](2026-12-30-progression-after-rebuild.md): start with 2 Power and a Kin skill | 3 AP and one Kin Technique in the first knot aim at the same weakness |

**Where I agree:** the core is stable, content came before the proof, and small stat steps suit this battle badly ([outside view](2026-12-31-battle-outside-view.md)).

**Supporting hint:** in S090 100 announced attacks struck only 16 to 28 enemy Copies. That makes more Surge damage look weaker still. These are bots; an indication only.

## 10. The three changes with the largest gain for the least effort

1. **Freeze at 32 species** and stop moving the other 97 (problem 1). Effort: a decision.
2. **Uncouple the growth of monsters from the positive home** and reward the garden as a whole (problem 2). Effort: small to medium, best before T132 is finished.
3. **3 AP at the start, no natural AP at Core** (problem 4). Effort: two numbers, rules, tests.

Close behind: no knot with the same effect twice.

## 11. What paper cannot decide

| Question | What to watch while playing |
|---|---|
| Can an attack be answered early? | At rank 3: how often do you see a threat and can do nothing? |
| Does AP always win? | Do you ever gladly take another stat at the first knot with AP? |
| Is Speed fair? | Note who placed last and who won |
| Is an early loss lost? | After one monster down, do you still believe in the battle? |
| Do builds feel different? | Play one species twice in the same team, once with Strike and once with Surge |
| Does the vein stay fun? | Do you still move things at the tenth home without a reward? |
| Is a wild battle boring? | Do you want to skip the fifth? |
| Is catching a plan or luck? | Did you win too fast to catch? |

**Order:** play the present state first, as planned, but with the **same** team several times. Then change one thing: 3 AP.

**Possible series, only on the user's order:** ranks 0, 3 and 6 with 2 and 3 AP at the start; placement slowest first against fastest first, wins by Speed. Both with mean rounds and the battles under 3 and over 5 rounds.

## 12. Contradictions found

| Place | What |
|---|---|
| [monsters.md §6](../battle/monsters.md#6-growth) | “weighted by species”: all trees offer nearly the same stats |
| T130, draft of point 1 | “choice and never strength”: ⌂ entries hold damage upgrades |
| [monsters.md §2](../battle/monsters.md#2-kins) | Fang Rush “runs up to 2 squares and strikes who is next”; the card says up to 3 squares. Same reach, two ways of counting |
| [inner_world.md §5](../inner_world/inner_world.md#growing-at-home) | the Heart makes homes needless for the ⌂ entries |
