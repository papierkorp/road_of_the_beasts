# Does the kit carry 128 species, and do Kins and Elements play differently?

Independent review, 1 January 2027, of the working tree of `main` (the unfinished rebuild on marks, T133). A snapshot, no rules. Every proposal and every number in a proposal is a **draft**.

**Evidence marks:** [C] seen in code or data (file, count) · [D] stands only in a document · [P] my presumption or arithmetic · [T] taste.

**How:** read CLAUDE.md, vision, battle, monsters, tamer, inner world, crafts, the three reviews of today, T130, T131, T133; the data of all 18 pools and 129 species; `nx_kit.gd`, `drawn_tree.gd`, `nx_basics.gd` (start), parts of `nx_marks.gd`, `nx_stats.gd`. Counted with grep and awk over the `.tres` files. No battle, no tree drawn, no series, no window. **Nothing in this review has been played, and nothing of the marks build has been measured:** every series in `simulation_log.md` predates it (T133 says 13 test files did not compile at the handover). Where I cite a series it is an indication from the old build.

**Not repeated:** the earlier points on talent width, body knots, 1 Power at the start, the Heart bypass and Bodiless ([design review](2027-01-01-independent-design-review.md), [progression review](2027-01-01-progression-review.md)); several are decided since.

---

## 1. Verdict

**Yes, if the own pools are built under stricter rules than the Kin and Element pools are today.** The arithmetic of the kit is not the bottleneck: the four columns are so wide that nearly anything fits, and the 115 kit lines in use leave room [C, P]. The bottleneck is the **vocabulary that is left for the single species** once every Kin and Element has claimed its verb: hold, slow, the seven effects "as it announces", a second Copy, Power, a price, the felled table. The 27 own pools built so far already lean on that small stock (hold in 10, slow in 8, push in 10) and borrow the verbs of other pools (Cover in three non-Shadow species). Carried on to 128 that gives species that differ by which of six words they bear, and pools whose edges wash out. Twenty of the 64 pairs are twins today, two of them down to the same Speed. The core, "announce and push", holds as long as the strongest of those words, the effects on announcing, do not become the common currency of the species.

## 2. Capacity

### 2.1 The kit as it is built

`NxKit` sorts every word into **what** (30 blocks) · **on whom** (11) · **when** (11) · **how long** (7) [C, `nx_kit.gd`]. Across MARKS, TRAITS, KINDS, ANNOUNCES, FELLED and EFFECTS the data use **115 different lines, 67 different what·whom pairs** [C].

| Column | Used much | Used little or once |
|---|---|---|
| What | steps 12 lines, damage 11, squares 9, push 7, place 6 | steal, line, less, cost, turn (another turn) 1 each; power, spare, price, leap, flow, block 2 |
| On whom | self 54, ally 13, target 12, enemy 12 | all 1, first 2, feller 2, square 3 |
| When | use 65, announce 11, call 8, always 8 | struck 1, step 2, stand 3, fell 3 |
| How long | once 48, battle 26, next 18 | few 1, wait 3 |

Two findings about the kit itself:

- **The lines are coarse.** "squares self use once" covers Wide, Long, bigger, further, crossed and first; "steps ally use once" covers Leading, Sending, Sweeping and Lifting of three pools [C]. So the guard (`test_kit.gd`) accepts anything whose *word* is listed. Throwing ("over others, up to 2"), Coiling ("lands behind it"), Stalking ("from behind the first enemy"), Slithering ("through others") and Nailing ("stays on its squares") are behaviours that `battle.md` does not state [C: grep for throw, lands, over others, nail in battle.md: 0]. **The kit does not answer "is this a new battle rule?"**; a new branch in `nx_marks.gd` plus a row in a table passes.
- **"An effect belongs to one pool" is enforced by word, not by line.** Four words with one line sit in Beast, Swarm and Wind; Cover (`ward`) sits in Shadow and in Bladesoul (Metal), Dunecrawler (Earth) and Razorgrass (Metal); `anchor` of Flora in Kilnguard (Stone); `brace` of Stone in Rootcrag (Flora) [C].

### 2.2 Demand and supply

Today's own pools: 27 species, 58 marks, 27 masteries, 2 passives, so **3.2 entries a species**, about 2.1 marks of which the first starts on a card [C].

| Item | Built | Target | Entries needed | Distinct ideas needed | Supply that fits without a new rule |
|---|---|---|---|---|---|
| General | 5 marks, 1 passive | same | 6 | 6 | done |
| 8 Kin pools | 4–5 marks, 1–2 passives, 2 masteries | same | ≈57 | 8 verbs | done; 3 overlaps (§3.2) |
| 8 Element pools | 4–5 marks, 1 passive, 2 masteries | same | ≈58 | 8 verbs | done; 3 overlaps |
| Void | 4 marks, 1 passive, 2 masteries | same | 7 | 1 verb | done, one mastery copied (§3.2) |
| Marks on the 8 basic skills | ≈150 mark×skill lines | every basic skill ≥2 marks in each pool that holds it | — | — | thin: Swarm has one mark for Surge (Sending); Swap and Place few [C] |
| Own pools | 27 × 3.2 = 87 | 129 × 3.2 ≈ **415** | **≈330 more** | 60–80 (decision "variants") | **≈45–55 primary verbs** from words no Kin or Element owns [P, below] |
| Own masteries | 27 | 129 | 102 more | as above | same stock; felled 3, second Copy 1, Power 1 |

**Where the 45–55 comes from [P]:** words no Kin or Element pool claims: hold (≈8 sensible carriers: on hit, beside, on announce, after a Swap, a Push…), turn (≈3), break off (≈3), a second Copy (≈4), Power (≈3), a price (≈5), line (≈2), felled (≈4), the seven announce effects (≈10 with their targets), the kinds dash, line, flood, toll, flight (5), going out from the Statue or from all Copies (≈3). Combined two or three to a pool, they give far more than 80 *pools*, but only about 50 *first verbs*, and the first verb is what a player remembers.

**So:** 60–80 really different species ask for more first verbs than the free stock holds, unless (a) about half are declared variants, which the decision allows, or (b) own pools borrow from Kin and Element pools, which is what happens now and costs §3.

### 2.3 Nearly used up, hardly used

| Nearly used up | Evidence |
|---|---|
| **Hold** | in 10 of 27 own pools, six of them as a mastery "X holds" (Crushing Arms, Stunning Toll, Quicksand, Shut Out, Quagmire, Heavy Mask) [C]. At the same rate 47 of 129 species |
| **Slow (−10/−20 Speed)** | 8 own pools and the Void [C] |
| **Effects as it announces** | 6 of 27 own pools are built on them (Abysskraken, Emberfang, Hollowmask, Kilnguard, Nightcoil, Thunderdrum) [C]; the table has 7 words |
| **A second Copy** | Ember Seeds, Flock, Great Spawn: the same line with a different small extra [C] |
| **4 sides + something** | Ashbloom and Wicklight (the own Copy as price), Razorgrass and Thundereel (T131 says so already) [C] |
| **Steps for self** | 12 lines over Winged, Wind, Beast, Water and general [C] |

| Hardly used, room without a new rule | |
|---|---|
| when **struck** (1 line), **step** (2), **stand** (3), **fell** (3) | own pools could own "as it is struck", "by where it stands" |
| whom **first**, **square**, **all** | "the first enemy in the way" and board-wide effects |
| how long **few**, **wait** | "while the attack waits" is a whole family: Barbed and Steady are the only ones |
| what **steal**, **line**, **less**, **cost** | Thieving, Strung, Braced, Swift are each alone |

## 3. Diversity

### 3.1 The sixteen axes (from the built marks, not the names)

| Pool | Verb in one sentence | Sharp? |
|---|---|---|
| Aquatic | draws enemies in: pulls further, on 4 sides, tows | sharp |
| Beast | pushes and follows, drags allies along | blurs with Stone (push) and Swarm/Wind (allies) |
| Flora | acts from and returns to its Statue, cannot be moved | sharp; `still` leaks to Stone species |
| Scaled | runs 2 first, lands the pulled behind it | blurs with Winged (Swooping) and Shadow (Stalking) |
| Spirit | changes places and spares its own side | sharp |
| Stone | shoves, throws, takes less damage, waits to hit harder | broad: 5 marks, 3 verbs |
| Swarm | the same card twice a turn, moves its own others | sharp on "twice", blurs on "others" |
| Winged | acts and steps off, flies over | blurs with Wind on Movement |
| Void | manipulates waiting attacks, slows | sharp, but Event Horizon is off-axis |
| Earth | lays Blocks | sharp |
| Fire | makes the next attack or the neighbours' larger, all 4 sides | sharp |
| Metal | hurts who comes near (Thorns, Barbs) | sharp |
| Shadow | Cover, comes from behind, steals AP | sharp, but Cover leaks to 3 species |
| Thunder | AP next turn and Speed | sharp |
| Water | lays and turns Flows | sharp; Flood mastery is off-axis |
| Wind | Movement for itself and its own, moves allies | blurs with Winged and Swarm |
| Wood | HP for itself, beside, the next Copy | sharp, narrow |

### 3.2 Overlaps that play alike

| Pair | Marks [C] | Why it plays alike |
|---|---|---|
| **Wind · Swarm · Beast** | Sweeping (every own Copy 1), Sending (nearest own 1), Leading (own beside 1), Lifting; masteries **Tempest** "every card sends each other own Copy 1" and **One Mind** "every skill that faces somewhere sends the nearest other own Copy 1" | one kit line, three pools, two masteries a sentence apart |
| **Wind · Winged** | Fleet (+1 Movement next turn), Flitting (1 free step now), Breeze, Updraft, Sky Dance | the difference is now or next turn |
| **Scaled · Winged · Shadow** | Running, Swooping (= Running over others), Stalking; Strike from the Grass | "come 2 squares, then hit" three times |
| **Beast · Stone** | Charging and Shoving (push 1 on Strike); **Stampede ⊃ Avalanche** | Stone's push is Beast's minus the follow |
| **Aquatic · Void** | **Maelstrom and Event Horizon have the same text** | a copy |
| **Fire · Water** | **Flood ⊂ Wildfire** (every Surge larger vs every Strike and Surge larger) | Water's mastery is Fire's, smaller |
| **Flora · Stone** | Steady, Deep Soil vs Braced, Surefooted; Rootcrag's Immovable = Steady + Braced; Kilnguard's Banked = Flora's anchor + Stone's brace | "stands and endures" is one axis split in two |
| **Shadow · own** | Shrouded (Bladesoul, Metal), Sandcoated (Dunecrawler, Earth), Bladed (Razorgrass, Metal) give Cover | a Metal Spirit is partly a Shadow one |

### 3.3 The two species of a pair

- **38 of 64 pairs have no own pool on either side, 25 one, 1 both** (Duskviper and Nightcoil) [C].
- Without an own pool the start is drawn wholly at random from Kin and Element (`NxBasics.start`) [C], so **the two species of such a pair draw from the same distribution** and differ by Speed and look; two have `stat_weights` of their own [C].
- **20 pairs are twins:** no own pool and the same first attack [C].

| Pair | Species | Verdict |
|---|---|---|
| Spirit · Earth | Dustmourner 47, Gravebound 47, both Surge | **identical** in play, Speed too |
| Spirit · Thunder | Stormwisp 49, Thundermonk 49, both Surge | **identical** |
| Winged · Wind | Galegibbon 58, Galewing 57, Strike | interchangeable |
| Swarm · Shadow | Duskmoths 74, Gravecrawler 76, Strike | interchangeable; four Swarm pairs are twins |
| Scaled · Fire | Cinderdrake 9, Magmascale 50, Strike | differ by one number that matters (placement, initiative, body weights) |
| Beast · Fire | Ashtiger (none, Strike) vs Emberfang (own, Surge) | different, by Emberfang alone |
| Scaled · Shadow | Duskviper (dash) vs Nightcoil (hold on announcing) | clearly different: the one pair done as meant |

The handover counted the same thing from the trees: two trees of one species share 34 of 100 entries, two species of one pair 31 [C, handover §3]. **The species adds three points of identity to its pair.**

### 3.4 Kin × Element: dominance and cancelling

- **Speed is a Kin property.** Average Speed: Swarm 76 (67–87), Winged 59, Spirit 48, Aquatic and Beast 44, Scaled 38, Flora 37, Stone 29 (5–42) [C]. A mark moves Speed by −3 to +3, so ten marks move it at most about 20 [P]. **Every Swarm acts before every Stone, at every rank.** In S092 the side that lost the first Copy lost 67–83 of 100 decided battles (old build, indication). Swarm × Thunder (Swarming twice a turn, Charged AP, Storm Front +20) and Swarm × Metal (many bodies with Thorns, Split, Iron Garden) are my suspects for a dominant pair [P]; S-log before the rebuild had Swarm 54 and Metal 55 as the top Kin and Element, within noise.
- **Aquatic × Metal:** every pull that brings an enemy beside a Copy with Thorns deals damage. A Whirling Pull (1 AP, pulls on 4 sides) on a Copy with Thorns may be an area attack for half a Strike's price [P: whether Thorns are set before the pull moves in the same skill I did not trace; `nx_marks.gd:742` sets them in the use step].
- **Flora × Earth:** from the Statue, back to it, Blocks beside it (Heaping, Cairn), Deep Soil: a fortress. Strong against Statue hunters, not dominant by itself [P].
- **Spirit × Fire:** Sparing and Bodiless remove the one price of Blazing (friendly fire). Synergy, the intended kind [T].
- **Cancelling:** Spirit × Shadow both bring Swap, so the pair has one basic skill fewer than Spirit × Water [C]. Stone's Surefooted makes Water's "a Flow under itself" pointless for itself [C]. Flora's Steady stops the Flows a Water monster lays from carrying it [C]. None of these makes a pair worthless; Fire and Thunder bring no basic skill, so 14 pairs play with the five common basics only [C].
- **Void:** one Kin pool and the general one; the talent-3 draw broke on it (handover §2). Voidgazer is the poorest tree in the game, not a special one [C].

## 4. The tree

- **Where growth goes [C, `drawn_tree.gd`]:** four skill knots, three body knots, four upgrade knots, one mastery. Upgrade knots offer marks **for the two starting cards**, the own pool first; for learned cards only as ● entries of one drawn earlier skill knot, shut unless that entry was chosen. With at most three marks a card, the two starting cards hold four free slots: exactly the four upgrade knots.
- **Consequence [P]:** depth collects on the two starting cards, and the second one is a random basic skill. A tree whose second card is a Move gives its upgrades to a Move; the four learned cards mostly stay at one mark. The three-mark cap is not a trial of readability, it is the shape of the tree.
- **Real choices:** the skill knots (Kin or Element, which basic skill) and the body knots now are. The upgrade knots are largely "which mark on which of my two cards", and once one card is full the knot shrinks.
- **Two trees of one species:** about a third of their entries in common; as far apart as two species of the pair (§3.3). So the draw does make individuals, **but the species does not make a kind**.
- **Traps and dead entries:** a passive in an upgrade knot takes the slot a card would have had; Updraft and Burrs are shut without a Surge (`NEED_SURGE`) [C]. Masteries that contain another stand in different pools and do not meet in one tree, but the copies (Maelstrom/Event Horizon) show that the pools were filled by analogy.
- **Reading at rank 12 [P]:** a monster has about 5 cards, 10 to 12 marks, up to 3 passives and a mastery that changes "every" card. Six monsters on the board make about 30 cards and 60 mark lines. What has to be held in mind is not that number but the **reactive lines**, those not "as the skill is used": **50 of the 115** lines [C]: Thorns, Barbs, Burrs, Last Call, Brood, Cairn, the felled table, the effects on announcing. Those fire during the player's own turn. The signs for Cover, Thorns, rooted and held are decided; the effects on announcing and the felled effects need the same treatment, or every move needs six clicks.

## 5. The battle

- **Does the core carry the depth?** Mostly yes: most marks change where a body is, or how large a square is, which is the language of the board [T]. The danger is specific: **effects on announcing take away the answer.** A Surge that holds the enemies in its squares as it is announced (Constricting, Heavy Mask) leaves them only the push of an ally; "others can leave" stops being true. In S090 Hold, Turn and Speed on announcing won 60–79 against 46–54 for the same on who is struck (old build). These effects sit exactly in the own pools, so every new species that takes one is a step toward a battle where the answer is rarer [P].
- **The two ways to win are served unequally [C].** Power on an announced attack comes from Heavy (general, from Core), Looming (Stone), Crushing and Death Roll (Nightcoil), Deep Roots for the own Statue. Damage against Copies comes from Fierce, Bloodlust, Furnace, Burning, Spiked, Overloaded, Ravenous, Reaping, the whole of Metal and Rubble. Area (Wide, Blazing, Wildfire, Flood, Whirling) helps both. The Statue hunter's help is mostly "keep my attacker in place" (Steady, Banked, Immovable, Braced): Flora and Stone. At 1 Power the two ways are one anyway until a body knot gives Power.
- **Hidden exceptions besides Usurp (T131) [C unless noted]:**

| Mark | Against which rule |
|---|---|
| **Nailing** (Void): the waiting attack "stays on its squares" | battle.md: it belongs to its Copy, not to the squares |
| **Rooted** (Flora): "with no enemy in reach: from its Statue" | monsters.md §4: no gain that hangs on a condition |
| **Searing** (Emberfang): who falls by it deals 1 damage around | monsters.md §4: no attack that goes on from who it struck (already named in the progression review §6, still there) |
| Throwing, Coiling, Stalking, Slithering, Swooping: over, through, behind others | battle.md states steps onto free squares and over Statues only |
| Sparing, Bodiless, One Soul, Familiar | "a skill hits everyone in its squares, the own side too"; decided, but a rule that lives in four cards |
| Growing, Nursing (Wood) | "Nothing heals" stands beside "HP given raise what it has"; consistent word by word, read as healing by a player [T] |

## 6. The inner world

- **What it asks of the collection [D]:** a home likes its monster's Element vein and its Kin's Qi Relic; the first monster of a Kin brings its Relic, the first of an Element its Lantern; every further home brings a Bend or a Fork. A positive home opens the ⌂ entries and the second build; losing it loses the choices.
- **Reason to collect broadly:** yes for the **first of each Kin and each Element**, since each opens a piece of the puzzle: about 16 species. Beyond that, nothing in the inner world asks for the 30th monster; those live on the pasture. The battle asks for 3. **The breadth of 129 is not rewarded by any system yet** [P].
- **Push to few teams:** the duty to keep a positive home for every monster with a chosen ⌂ entry grows with each one housed. The sensible play is 3 to 6 housed monsters and a pasture [P]. Mixed teams cost more puzzle: Fire beside Water puts the vein out, four Elements need four Lanterns and arrays. That is a mild tax on the variety the battle likes; acceptable if the puzzle is the fun, a contradiction if it is felt as upkeep [T].
- **What closes the loop, all waiting on T96 and its neighbours:**

| Link | Depends on | Task |
|---|---|---|
| Battle → Qi | Qi per battle, per rank, breakthroughs | T96 |
| Qi → growth | the price of a rank; catch-up at a positive home | T96, T132 |
| Inner world → materials | whether homes yield, and Kin material by Kin | T90 |
| Materials → building | prices of pieces, springs, Relics, arrays | T132, T91 |
| Catching → collection | talismans and their price; reason to catch a second of a species (talent) | T97, T109 |
| Collection → battle | nothing yet asks for a certain monster | overworld |

**The single most useful hook [P]:** "Kin material from homes, 8 kinds" (crafts.md). If a home yields the material of its resident's Kin, the player wants all 8 Kins housed, which is a reason for breadth that does not touch the battle.

## 7. The five risks, most severe first

1. **The own pools converge on six words, and those are the strongest.** *What:* hold, slow and the effects on announcing fill 60 % of the built own pools. *Why:* they are the only free vocabulary, and by S090 they are the effects that win. *Felt as:* species that differ in name; Surges one cannot step out of; a player who always picks the "holds" entry.
2. **The species is not a kind.** *What:* 20 twin pairs, two identical to the Speed; without an own pool the start is pure chance over Kin and Element. *Why:* own pools are the only carrier of identity, and 102 are missing. *Felt as:* the second species of a pair feels like a second catch of the first; the Overview shows twins.
3. **Kin and Element edges wash out.** *What:* "an effect belongs to one pool" is checked by word; allies are moved by three pools, "come 2 then hit" by three, Cover by Shadow and three species of other Elements; two masteries are copies. *Why:* the pools were filled by analogy, and the test cannot see it. *Felt as:* the player cannot say what Wind does that Swarm does not; team building by Kin and Element stops mattering.
4. **Rules live on cards, and half of them react.** *What:* over, through, behind, thrown, nailed, conditions; 50 of 115 lines fire outside "as used". *Why:* the kit accepts words, battle.md does not state them. *Felt as:* at rank 12 a loss one cannot explain, a move undone by a Thorn or an effect on announcing one had not clicked.
5. **Breadth is not rewarded, and the loop is open.** *What:* beyond the first 16 species nothing asks for more; Qi, yields and prices wait on T96, T90, T132. *Why:* the inner world rewards a few well-housed monsters. *Felt as:* after region two the player stops catching. *Close behind:* Speed as a Kin property (Swarm first, Stone last, always).

**The amount [P].** The remaining own pools are about 330 entries; with design, code for any new word, tests, card text under 72 characters and a look at the card, half a day to a day a species: 50 to 100 working days. Models: 68 `.glb` stand; 60 more at one to two days each with Tripo, Blender, facing and clips checked. Pictures and prompts besides. For one person with help from agents, **32 species is a season; 128 is years.** The decision "32 to test, 128 the goal" is right; I would add: **no species enters beyond the 32 as a twin.**

## 8. Proposals

Cut, merge and sharpen first. Each with its line: what · on whom · when · how long.

| # | Proposal | Kit line | Kind |
|---|---|---|---|
| 1 | **Replace the copies.** Event Horizon (Void): "every Slowing also halts the waiting attack". Flood (Water): "every Push and Pull leaves a Flow under who it moved, the way it moved". Tempest (Wind): "every card gives each other own Copy +1 Movement next turn" | attack target use once + speed target use round · flow target use battle · steps ally use next | data; words exist |
| 2 | **One verb, one pool, by line.** Extend the guard: a what·whom pair of a Kin or Element mark stands in one such pool only; an own pool uses its own Kin's and Element's words and the reserved ones, no other pool's. Then: Bladesoul's Shrouded → Thorned-kind, Dunecrawler's Sandcoated → a Block, Razorgrass's Bladed without Cover, Kilnguard's Banked without `anchor`; Avalanche → "every push throws over others" | existing lines | a test and data |
| 3 | **Ration the strong words** (drafts): at most 1 of 8 species with hold; at most one effect on announcing an own pool, never its first mark | — | a data rule, no battle rule |
| 4 | **Fix the start of each species** without own pool: which pool marks its first attack, which basic skill is its second card. T130 already drafts "the species sets Strike or Surge and whose mark it bears". The two of a pair get the opposite. Breaks every twin today | — | data field, no battle rule |
| 5 | **Own pools by pair, twins first** (as the progression review said), from the underused lines: as it is struck, by where it stands, while the attack waits, the first in the way | e.g. cover self struck battle; still self stand battle; damage enemy enter wait | data; words partly exist |
| 6 | **Rooted without its condition:** "from its Statue". **Searing** into the felled table or out. **Nailing** out (the Void keeps Halting and Usurping) or decided singly | origin self use once · damage feller fall once | sharpen; Nailing is otherwise **a new battle rule** |
| 7 | **State the movement words once in battle.md §5:** over, through, behind, thrown. Not a new rule if written; today it is four | — | document |
| 8 | **Upgrades for learned cards:** each upgrade knot offers one mark for a starting card and one for the card of the skill knot just before it, in place of the ● mechanism | — | a change of the draw, no battle rule |

No proposal here adds an effect. Series I would order, only on the user's word, each with mean rounds and battles under 3 and over 5:

| Series | Question | Size |
|---|---|---|
| Teams of one Kin, mirrored: Swarm against Stone, Winged against Flora, ranks 0, 6, 12 | is Speed by Kin a dominance | 200 battles a cell |
| Own pools with an effect on announcing against the same species with it struck off | does risk 1 hold on the marks build | 120 a row, the 6 species |
| The 20 twin pairs, each in the same team as its twin, play counted | the yardstick for proposal 4 | 60 a pair |

## 9. Questions for the user

| # | Question | Recommendation (draft) |
|---|---|---|
| 1 | May an own pool use a word of another Kin or Element pool (Cover for a Metal species)? | **No;** only its own Kin's, its Element's and the reserved words (proposal 2) |
| 2 | Should each species without own pool get a fixed start (which pool marks its first attack, which second card)? | **Yes,** opposite within a pair; it ends the twins at no cost in rules |
| 3 | Ration hold and the effects on announcing in own pools? | **Yes,** 1 in 8 for hold, one announce effect a pool, never as a first mark |
| 4 | Nailing: out, or a rule decided singly? | **Out;** the Void has Halting and Usurping |
| 5 | May the agent replace the three copied or contained masteries as in proposal 1? | **Yes,** as drafts under T131 |
| 6 | Should a home yield the material of its resident's Kin, so that housing all 8 Kins pays, when T90 and T96 are taken up? | **Yes,** as the reason for breadth outside the battle |
| 7 | Should the 32 test species contain no twin pair? | **Yes;** choose them so that each pair present differs by more than Speed |
