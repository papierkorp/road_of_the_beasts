# Does the progression carry?

Independent review, 1 January 2027, of commit `a74bd5cf` in a copy outside the repository, with one line changed: the start `LEAST = [2, 1, 2, 1]`, so 2 HP, 1 Movement, 2 AP, 1 Power (`nx_stats.gd:9`). A snapshot, no rules. Every proposal and number in a proposal is a **draft**.

**Marks:** [C] checked, by file and line or by a count · [P] presumed · [T] taste. Line numbers are those of `a74bd5cf`.

**How:** rules, data and code were read; trees were drawn and counted without battles; two battles were played by hand on the real rules against the Hard AI. My verdict was written down before `docs/analyses/`, `docs/decisions.md`, `docs/simulation_log.md` and `docs/todo/` were opened; [§8](#8-what-the-older-documents-changed) says what they changed. Left out as ordered: overworld, feng shui, and the seven conditions that are being replaced.

## 1. Verdict

**It carries with changes.** The battle, the marks and one visible tree for each monster are a good frame and should stay. It does not carry 128 species yet: without an own thing a species is hardly more than its pair of pools, three quarters of the upgrades are common stock, and two things promised as growth, talent and the body choice, often give nothing to choose.

## 2. What is good and should stay

- **A turn asks a real question.** In the battle at rank 0 nearly every turn had two sensible actions, with two cards a monster. [P, one battle]
- **The marks.** One word means the same on every card. Five basic skills and 16 marks are learned once; that is why five to six cards a monster stay manageable at rank 12. [T]
- **The whole tree is seen at once,** so one plans and does not reroll. [T]
- **Growth is felt.** At rank 12 one monster pushed an enemy into its own partner's Surge, and later moved, struck and was back inside before the edge fell. Nothing like it exists at rank 0. [P, one battle]
- **Individuals differ.** Two trees of one species share 0.55 to 0.60 of their entries, two random builds 0.17 to 0.18 (Jaccard, 40 trees for each species and setting). [C]
- **The data is clean.** `NxContent.problems()` is empty, `NxKit` has no unused word, and Usurp is the only exception it lists. I found no unused function. [C]
- **Friendly fire, no dice, the preview.** My worst losses were my own fault and could be explained. [T]

## 3. Problems, most severe first

### 1. A species without an own thing is not worth collecting yet

- **Evidence [C]:** 102 of 129 species have none. In 38 of the 64 pairs of one Kin and Element neither has one. In 12 of these the two also share first attack and mark, so only Speed and looks differ. Examples: Dustmourner and Gravebound (both Speed 47), Stormwisp and Thundermonk (equal), Galegibbon and Galewing (1 apart). The pairs of Cinderdrake and Magmascale (41 apart) and Mossidol and Rootpillar (14 apart) differ in Speed enough to matter.
- **Evidence [C]:** trees of two such species share 0.44 to 0.51 of their entries, two of the same species 0.55 to 0.60. The individual differs almost as much as the species.
- **Consequence:** the second of a pair is a second throw of the first. I liked playing Ashtiger, which has no own thing, but nothing about it was Ashtiger's. [T]
- **Proposal:** give own things by **pair**, not by species: first one each to the 12 pairs above, then to one side of the other 26. That is 24 + 26 = 50 things for a difference in every pair, in place of 102. Variants are allowed already. Until then, leave the twin out of the game.

### 2. Talent: Blessed is Gifted under another name

- **Evidence [C]:** a monster has about 11.4 possible entries for its four skill knots. Without a home, Gifted gets on average 3.0 / 2.9 / 2.7 / 2.4 entries at the four knots, Blessed 3.1 / 2.9 / 2.7 / 2.4. Four entries occur only at the first knot, in 15 % of Blessed trees; `monsters.md:152` promises 4. Only the mastery knot is wider (3.8 against 3.0).
- **Evidence [C]:** usable upgrades do not grow with talent. At rank 3 there are 2.72 open entries at Common, 2.50 at Gifted and 2.43 at Blessed, because the added entries for other skills (●) are mostly shut.
- **Consequence:** the rarest find, 10 of 100, disappoints as soon as one looks closely.
- **Proposal:** either promise less at once (Blessed: 3 skills, and the wider mastery), which costs one table, or give each pool a second mark. If the second: make it a **special** one, not another simple effect, or problem 3 grows.

### 3. The upgrades make the pools alike

- **Evidence [C, own sorting by effect; without the Void]:** 19 of 75 upgrades are found in one pool alone. Beast, Earth, Shadow, Water and Wood have none.

| Pool | Own / all | Pool | Own / all |
|---|---|---|---|
| Aquatic | 1 / 5 | Earth | **0** / 4 |
| Beast | **0** / 4 | Fire | 1 / 5 |
| Flora | 1 / 5 | Metal | 1 / 4 |
| Scaled | 3 / 5 | Shadow | **0** / 5 |
| Spirit | 3 / 6 | Thunder | 1 / 5 |
| Stone | 2 / 5 | Water | **0** / 4 |
| Swarm | 3 / 6 | Wind | 2 / 4 |
| Winged | 1 / 4 | Wood | **0** / 4 |

- **The stock [C]:** Strike deals 1 more in 9 pools; Pull reaches or pulls one further in 7; Surge deals 1 more in 5; Push one further in 5.
- **Too alike [P]:** Beast and Stone on a Strike (both push 1); Winged's mark and Wind's Slipstream and Veer; the upgrades of Wood and of Wind. **Pale:** Wood, Water, Thunder, and the upgrades of Shadow. **Clear:** Swarm, Spirit, Scaled, Stone.
- **Consequence:** the marks feel different, but what follows is often “the same, a bit more”.
- **Proposal:** each common upgrade in at most three pools, chosen by theme; one own upgrade for each of the five empty pools, taken from words the kit has. No new effect.

### 4. The body choice is often none

- **Evidence [C]:** the second body knot has only one open entry in 2,631 of 7,740 trees (34 %), the third in 3,899 (50 %). Most frequent reasons: HP past 10 (1,720), Movement past 3 (1,462), AP past 5 (1,308).
- **Consequence:** rank 8 is a click for half of all monsters.
- **Proposal:** when a knot has fewer than two open entries, it offers a third body entry that is still possible. One rule, no change of the limits. Less surprise in the tree is the price.

### 5. With 1 Power half the battle system is missing until Power is chosen

- **Evidence [C]:** at 1 Power the Statue falls with its first Copy. No Copy returns, no Statue is ever exposed. Without effect or shut: cards with the Copy as price (Split, Ash Burst, Snuff Out), everything that brings a Copy back sooner, Evergreen, Last Call. Natural growth never gives Power (`GAINS`, `nx_stats.gd`).
- **Evidence [C]:** Power can first be taken at the first body knot in 50 % of trees, at the second in 34 %, at the third, rank 8, in 13 %; in 2 to 3 % never. With random choices 25 % still have 1 Power at rank 12; the game's own way “Hunter” ends there in 1,575 of 2,580 trees (61 %).
- **Consequence:** rank 0 is a clear, hard duel, and I like it as a beginning. But whether the second way to win appears at rank 2 or rank 8 is chance, and one may grow up without meeting it.
- **Proposal:** one of the first two body knots **always** holds an open Power entry. It stays a choice. This does not reopen “Start with 2 HP and 1 Power”, nor bring back natural Power.

### 6. A passive that walks through walls of bodies, unsaid

- **Evidence [C]:** Bodiless says only that the own side's skills do not hurt it (`battle_terms.gd:203`, `card_lines.gd:95`). In the code its steps also go over anyone in the way (`OVER`, `nx_battle.gd:708`). Tried in a position: the step onto an enemy's square is refused without Bodiless and allowed with it, and lands behind.
- **Consequence:** a hidden rule, and the mastery Ghost Walk loses most of its worth.
- **Proposal:** take `bodiless` out of `OVER`. One word.

### 7. States in force cannot be seen on the board

- **Evidence [C]:** the board draws HP, Power, a waiting attack and the felled seal (`nx_board_2d.gd`). Cover, Thorns, rooted, held, larger next attack and changed Speed stand only in the text of the chosen monster. Spent once-a-battle passives and the remaining uses of a mark (“2× a battle”) stand nowhere.
- **Consequence:** Cover and Thorns decide whether an attack is sensible, and one must click six figures to know. This breaks “seen on the board”.
- **Proposal:** four small signs at the figure: Cover, Thorns, rooted, held. The rest stays text, with uses left on the card.

### 8. Choices with a fixed answer

- **Dominated masteries [C, 3,870 trees]:** one contains the other and both are offered: Maelstrom and Storm 25 times, Avalanche and Storm 18, Blood Scent and Honed 17. “Never the same effect twice in a knot” should also mean “never one that contains the other”.
- **Weak passives [P]:** First Spark, Run-up, Updraft and Burrs work once a battle and stand in the same knot as a whole card. I would never take them. Make them work once a round, or drop them.
- **Last upgrade knot [C]:** at rank 11, 21 to 23 % of trees have at most one open entry (16 to 29 % by talent and home).
- **In sum [C]:** about 1.2 of the 12 choices are forced; 4 to 7 % of upgrade knots offer two entries with the same use for the build.

## 4. Two monsters from rank 1 to 12

Both Common, without a home; judgement [T], entries [C].

| | Tombgate, seed 3, own thing Tomb Echo | Ashtiger, seed 4, no own thing |
|---|---|---|
| Start | Covered Surge, Shoving Strike | Wide Strike, Charging Push |
| Exciting | R2: 2 Power or 2 AP · Pall · Landslide · a wider Tomb Echo · R12 Sent Back | Sear · Charging onto the Wide Strike · Blood Scent: 3 damage, push and follow |
| Dull | R4 Surefooted or Covered Move · R7 Flow Step or Covered Pull · R5 and R8 | First Spark · Flow Step · R11 a wider Push or Heat |
| End | a fortress around its Statue, a plan of its own | a strong wide hitter, built wholly from stock |

Ashtiger was fun to build. Any other species of Beast and Fire can be built the same way.

## 5. The two battles

My side: Tombgate, Ashtiger, Mistray. The Hard AI: Bladelynx, Floodreed, Cloudserpent.

**Rank 0: draw after 9 rounds.**

| Round | What happened |
|---|---|
| 1 to 2 | standoff, nobody falls |
| 3 | Ashtiger strikes Bladelynx out, and hits its own partner Mistray too |
| 4 | Cloudserpent pulls Ashtiger into my own waiting Surge; I pull it out again |
| 5 to 6 | Ashtiger and Mistray fall, each with its Statue |
| 7 to 8 | Tombgate holds on at its Statue, the AI keeps away; the AI fells its own Floodreed |
| 9 | as the round begins, the edge fells the last two Statues together |

- **Can a threat be answered?** Mostly yes, by a step, push or pull. Of 6,450 fresh monsters 69 % can move an enemy at once; of random teams of three 3.1 % have nobody who can. [C]
- **What 2 HP and 1 Power mean:** two Strikes remove a monster for good. No Copy came back, no Statue was struck. The Statue was only the place that must not stand at the edge.

**Rank 12: lost in round 6.**

| Round | What happened |
|---|---|
| 1 | I had set my Statues near the centre. Before my first turn Bladelynx fells Mistray's Copy and Cloudserpent Tombgate's |
| 2 | both exposed Statues, 4 Power each at the start, are struck down; my own Wide Strike had taken 1 from each |
| 2 to 5 | Bladelynx's Copy falls and comes back; Ashtiger alone pushes Cloudserpent into a Surge and fells its exposed Statue |
| 6 | outnumbered, lost |

- **Why:** placement. With the Statues set far away, nobody fell in round 1 and only 2 damage was dealt; I checked that in a second start. So it is a trap for beginners, no flaw of the system. A warning while placing, “can be reached in round 1”, would help.
- **Cards:** five to six a monster were manageable, since words repeat; about 15 lines of text a monster are the upper end. [T]
- **The AI [C]:** on Hard it struck its own Floodreed twice at rank 0. Whether that was a trade or a fault I did not find out.

## 6. Leftovers and contradictions

All [C].

| Place | What |
|---|---|
| `godot/README.md:63` | describes `NxContent.COMPANIES`, `NxContent.STATUE_TREE` and `trees/statue.tres`; none exists |
| `docs/architecture.md:55`, `:59`, `:65`, `:78`, `:152` | HP at the start by species, foreign pool and foreign skills, Statue traits, old kinds of skills |
| `CLAUDE.md:34` | describes `monsters.md` by branches, three upgrades a skill, Blueprint and special pool |
| `docs/vision.md:41` | every monster “has a skill of its own”; 102 have none for now |
| `battle.md:33`, `battle_help.gd:25` | Power “increases with growth”; only a chosen body entry or mastery gives it |
| `monsters.md:126` | “7 cards” at most; masteries that teach a card (High Tide, Mirror Walk, Split) make 8, in 5 to 22 of 5,160 builds a setting |
| `monsters.md:121` | two entries “always open”; not so in 16 to 29 % of knots at rank 11 |
| `monsters.md:70` | no conditional gain and no attack that goes on; but `flarefall` (Emberfang), `triumph` (Dustvulture) and `hunt` (Bladesoul, Sparkflies) are such. Felling somebody was kept on purpose, so the **sentence** is too strict |
| `nx_battle_screen.gd:1231` | “takes 1 damage” is fixed text; the rule deals `bristling`, which can be 2 (`nx_battle.gd:2198`) |
| `growth.gd:265`, `:343`; `growth_card.gd:585`, `:587`, `:644` | `either`: no node has it |
| `nx_tree.gd:24`, `drawn_tree.gd:137` | `needs = "surge"` of a mastery: none uses it |
| `nx_content.gd:49` | `REACH_KINDS`: used nowhere |
| `nx_battle.gd:40`, `:598`, `:674`, `:1171`, `:1740`, `:2184`; `nx_unit.gd:52` | comments with “Kin Strike”, “attack of Metal”, “Afterstep”, “the trait its Element gave it” |
| `battle_terms.gd:223`, `:458`, `:568`; `card_lines.gd:112` | comments with “signature skill” |

**One name for two things [C]:** Undertow (upgrade, Mirefang's card), Dive (Aquatic, Winged), Bolt (Thunder, tamer), Many Faces (Spirit mastery, Hollowmask), Flood (Water mastery, Leechtide), Storm (Wind mastery, tamer), Blood Scent (mastery, passive), Steadfast (passive, tamer upgrade).

**Newer state:** `main` moved on to `db249d29` while I worked. It sets the 1 Power in rules and help, replaces the seven conditions and shuts Split in the tree without 2 Power. The places looked up again there and still standing: `README`, `architecture.md`, `CLAUDE.md`, `OVER`, “takes 1 damage”, `either`, `REACH_KINDS`, the “7 cards” and “always open”, and “increases with growth”.

**Tests in the copy:** 211 of battle and progression, 1 failure: `test_every_species_begins_alike_and_gets_body_stats_at_foundation` expects 2 Power by number. That is my changed start, no finding.

## 7. Further numbers

All [C], 5,160 trees a setting, choices at random.

| | |
|---|---|
| A monster's pools | about 11.4 entries for skill knots (9 to 13), 13.4 upgrades (12 to 15), 4 masteries |
| Open upgrades at ranks 3, 6, 9, 11 (Common, no home) | 2.7 / 2.6 / 2.4 / 2.1 |
| Entries marked ● that are shut when reached | 50 to 67 % |
| Masteries on offer that do nothing for the build | about 3.3 % |
| At rank 12 | 4 to 6 cards mostly (3 to 8); 5 AP in 40 %; no attack at once in 13 % |
| Best Power a tree allows | 4 in 59 %, 3 in 31 %, 2 in 8 %, 1 in 2 % |
| A turn's cards could fell a fresh Copy, distance ignored | rank 0: 0 % · rank 2: 34 % · rank 3: 4 % · rank 6: 4 % · rank 12: 2 % |

Rank 2 stands out: trades that cost 1 HP leave 1 HP with 1 Power, one Strike from being out. It passes at rank 3.

**Enough for the talents?** Common yes, Gifted just, Blessed no.

## 8. What the older documents changed

- **Natural Power at Foundation: dropped.** I had it as my remedy. It was rejected on 30 December, and S092 supports that: at rank 3, 7.00 mean rounds with 2 Power (0 of 160 battles under 3, 123 over 5) against 5.31 with 1 (6 under 3, 69 over 5). Hence only a sure **offer** in problem 5.
- **The trade that costs 1 HP is no trap.** I had wanted it off the first body knot. In S092 “+2 AP −1 Movement −1 HP” given to one side won 70 ± 8 at rank 3 (6.12 rounds; 0 of 100 under 3, 58 over 5). That was with 2 Power at the start, so it needs another look with 1.
- **Foreign marks for talent: not proposed.** They were rejected because they blur the pools; I agree.
- **Early losses weigh heavily.** In S092 the side that loses the first Copy loses 67 to 83 of 100 decided battles, in every start tried. My two battles felt like it. The 1 Power is not the cause.
- **Confirmed:** T130 already knows that the pools are short for Blessed. S089, before the kit, saw two ways of one species nearly as far apart as two species. S091 and S092 saw no Copy return at rank 0 with 1 Power.
- **Where I differ:** T130 drafts “simple effects in the pools, special ones for own things”. With 56 of 75 upgrades already shared, that makes the pools paler. New reason: this count.
- **Not followed up:** S092 reports an endless recursion in `_shove_on` in 10 of 540 processes at rank 12. The function looks the same kind of chain at `nx_battle.gd:2115`; I did not reproduce it. It should be found before more masteries move Statues.

## 9. Counter-proposal

**Same battle, same trees, less stock.**

- **Species:** play with 32: each Kin and Element four times, never two without an own thing in one pair. Then grow by pairs; a pair enters the game when its two differ by more than Speed.
- **Own thing:** every species that is in the game has one. Half may be variants: the same card with another shape or another moment.
- **Pools:** one mark and its II, two common upgrades, two own ones, one passive that works every round, two masteries. About as large as today, but half own in place of a quarter.
- **Talent:** two steps, Common and Gifted. Gifted has three skills a knot and three masteries. No third step until a pool can fill it.
- **Tree:** twelve ranks as now. Body knots always have two open entries, one of the first two offers Power.
- **Could go without loss:** Blessed, once-a-battle passives, the third copy and more of each common upgrade, Ghost Walk or the hidden half of Bodiless.
- **Costs:** mostly data; two rules of the draw in `drawn_tree.gd`. **Lost:** the third talent as a rare find, and 128 as a near number.

**Does it carry 128?** The frame could: 64 pairs, two own things each. Today's content does not. [P]

## 10. Series I would order

None was run. Each with mean rounds and the battles under 3 and over 5 rounds.

| Series | What it would clear up |
|---|---|
| Rank 2 with 1 Power: trades costing 1 HP taken against banned | whether the weak moment in §7 decides battles |
| Ranks 3, 6 and 12: first Power at knot 1, 2, 3 or never | whether the chance of problem 5 costs wins |
| Rank 12: Common, Gifted and Blessed mirrored, choices by the ways | whether talent is felt at all |
| The 12 twin pairs: each against its twin in the same team, play style counted | how far apart they really are; the yardstick for own things |

The second and fourth are worth most. Problems 2, 3, 4, 6 and 7 need no series.

## 11. Not checked

- Overworld, inner world, feng shui, phone, a window: no picture of the game was seen; what the board shows was read in code.
- Tamer skills in battle; Voidgazer; most own things in play.
- Balance. Two battles by one player prove nothing about wins, and I am not a human player.
- Every upgrade in its effect; the sorting into “own” and “stock” is mine.
- The newer commit, but for the places named in §6.
