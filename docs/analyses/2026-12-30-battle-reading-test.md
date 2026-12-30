# Battle reading test

A reading test of the battle rules from a new player's view. Only two files were read: the strings of `godot/battle/screen/battle_help.gd` (cited as **help:line**) and `docs/battle/battle.md` (cited as **bm §section**). No link was followed. Numbers that the help takes from constants are written as "a number". [C] = stands in a file; [V] = my guess or reading. Every fix is a **draft**.

## Summary

- [V] The core is clear: protect your Statues, break the enemy's. There are two ways to do it (announced attacks, or a Kin Strike on an exposed Statue). The turn is easy to follow: step, use a skill, end.
- [V] The worst gap: **"Strike" is never defined.** It is the key word of the second way to win, but neither file says which skill is a Strike (help:33, bm §1, §2, §5).
- [V] **"exposed" has two meanings** (a Statue marked !, and "exposed Flows", bm §4). Also **"own"** means two things: own side, and a monster's own skill ◉.
- [V] **Ways a Statue moves:** the help says "never moved" and then names Passage (help:24). battle.md adds Swap with the own Statue and masteries (bm §2, §5).
- [V] **Terrain contradicts itself.** "One terrain per square", yet "what lies under [a Block] stays", and a Flow carries a Block (bm §4, help:92).
- [V] **The return of a Copy:** "after 2 rounds" / "when its rounds are over" gives no exact round (help:27, help:39, bm §2).
- [V] **battle.md §1 says "two moments, no others",** yet a round start also has the edge falling and Copies coming (bm §3).
- [V] Many words come with no explanation in these two files: Kin, Element, Spirit, Split, swallowed, Flow Step, Last Call, Bodyguard, Stillness, ladder, slot, main squares.

## How I would explain it

1. [C] Each of your monsters stands on the board as a **Statue** with **Power**. You lose when your last Statue falls (help:17, bm §4).
2. [C] A Statue never takes a turn. It calls a **Copy** of its monster beside it, and the Copy does the fighting (help:19, bm §2).
3. [C] Nothing is random or hidden. The board shows what will happen (help:20).
4. [C] A Statue loses Power when an announced attack hits it, when one of its own Copies falls, or when a Kin Strike hits it while it has no Copy (then it is marked "!") (bm §2 table).
5. [C] So there are two ways to win: hit enemy Statues with announced attacks, or knock down their Copies and then Strike the bare Statue (bm §1).
6. [C] A round gives every Copy one turn, the fastest (highest Speed) first (bm §3).
7. [C] At the start of its turn, a Copy may first be carried by a Flow. Then its attack from last turn fires, then a tamer's Bolt, and then it gets its AP and Movement (bm §3).
8. [C] In your turn you step to neighbouring squares (free while Movement lasts, then 1 AP each) and use skills that cost AP, each skill once (bm §3).
9. [C] Most skills act at once. An **announced attack** marks its squares now and fires at the start of your next turn, and announcing it ends your turn (bm §5).
10. [C] Until then the enemy can step out of the marked squares, push you (the attack moves with you), turn it or break it off (bm §1, §5).
11. [C] A push shoves the whole row behind the target. The edge, a Block, a Statue or a held Copy stops it, and pushes never hurt (bm §5).
12. [C] Skills hit your own side too (bm §5).
13. [C] A fallen Copy comes back after 2 rounds, but each fall costs its Statue Power (bm §2).
14. [C] From round 6 the outer ring of the board falls every few rounds, with everything on it, Statues included. So the battle cannot drag on (bm §4).
15. [C] Your tamer can add a few free skills from round 2 on (help:100).

## The questions

| # | Answer | Where [C] | help / battle.md |
|---|---|---|---|
| a | A side loses when its last Statue falls. If the last Statues of both sides fall together, it is a draw. Against a wild monster, the Seal can catch it (help only). | help:17; bm §4 "Victory", draw in the edge paragraph; help:104 | Agree on losing. **The help says nothing on the draw.** battle.md says nothing on the Seal. |
| b | "!" = exposed: the Statue has no living Copy of its own. A swallowed Copy counts as living. [V] It appears when the last Copy falls or is not yet placed, and it goes away when a Copy is called. **Neither file says when it appears or goes away.** | help:35; bm §2 table | Differ: only the help says "a Copy felled by the same Strike still protects it"; only battle.md says "a swallowed one counts". |
| c | (1) An announced attack: 1 or more, as its card says. (2) A Kin Strike while exposed: exactly 1. (3) An own Copy falls: 1, but Copies that came of a Split cost none. Nothing else takes Power. The falling edge fells the Statue at once, whatever its Power. | bm §2 table and the line under it; help:23, help:35, help:95 | Help gives "a number" for each. **The Split exception and "nothing else" are missing from the help.** |
| d | **Strike:** acts at once. It hits Copies (1 damage, more by upgrades). Of all at-once attacks, only a Kin Strike can hit a Statue, and only an exposed one. Nothing can answer it. **Announced attack:** marked now, acts at the start of its Copy's next turn. It deals its damage (usually 2) to every Copy in its squares and takes Power from every Statue there, own side too. It can be answered by leaving, pushing the attacker, pushing others in, Turn, Delay, Break off, Take over, and Guard. | bm §1, §5 table and "Damage"; help:33-37 | Agree in substance. Only battle.md has Delay, Take over and Break off. **Neither file defines which skill is a "Strike".** |
| e | Movement pays for steps before AP do. It is 1 at first. It is given at the start of the turn and is new every turn; what is left is lost. Movement given outside the Copy's own turn counts in its next turn. Once Movement is gone, a step costs 1 AP. | bm §2 stat table, §3; help:43, help:50 | **The help gives no amount and omits "given outside its own turn counts".** |
| f | AP are 2 at first and come as the last step of the turn start. They pay for steps (after Movement) and skills; tamer skills cost none. What is left at the end of the turn is lost. Stolen AP are missing in the next turn, 1 a turn at most. | bm §2, §3, §5 "Stealing"; help:43, help:53, help:70 | **The help says nothing on the amount or on leftover AP.** |
| g | It comes 2 rounds after it fell, at a round start. Round start order: the edge first, then the Copies. It stands beside its Statue on the first free square north, west, south, east. If all four are taken, it tries again each round start. Nothing comes if the Statue has fallen. | bm §2, §3 "Round start"; help:27, help:29, help:39 | Agree loosely. **Which round counts as "2 rounds after" is not defined.** "When its rounds are over" (help:39) is cryptic. |
| h | They vanish and their announced attacks lapse. A fallen Statue never calls again. | bm §2; help:23 | Agree. |
| i | Highest Speed first. On a tie, side one first, in every round. Inside a side: the earlier monster, then the earlier Copy. Extra turns come at the end of the round. Turn start: Flow → own announced attack → Bolt → AP and Movement. | bm §3; help:42-45 | Agree. |
| j | At the start of round 6 and every 3rd round after it (help: "a number"), the outermost ring falls with everything on it, Statues too, whatever guards it. It is marked the round before. The new edge blocks like the old one. 7×7 → 5×5 → 3×3 → 1; 5×5 → 3×3 → 1. | bm §4; help:95-97 | Agree. The help shows only the 7×7 path and adds "no battle outlasts round a number". |
| k | The help says never, except that a Spirit Copy can change places with its own Statue (Passage). battle.md: Passage, the mastery of a few species, **and Swap "or with its own Statue"**. Pushes, pulls and Flows never move it. | help:24; bm §2, §5 Swap row, §4 Flow row, §5 push | **Differ.** The help's "never moved" contradicts both its own Passage and battle.md's Swap. |
| l | A push moves the whole row. The edge, a Block, a Statue or a held Copy ends the row, and "nothing of it moves on". No one is hurt. A Block inside the skill's squares moves 1 square if the square behind it is free. A pull moves no row: what stands between blocks. On a diagonal of an "around" shape: struck, not moved. | bm §5 "Push and pull", §4 Block row; help:84-88 | Mostly agree. Only battle.md has "if the square behind is free" and the diagonal rule. |

## Unclear, contradictory, missing

Worst first.

| # | Where [C] | What | Why one stumbles [V] | Fix (draft) |
|---|---|---|---|---|
| 1 | bm §1, §2, §5 "Damage"; help:18, help:33-35 | **"Strike" is never defined.** It is not a kind in the skill table (bm §5). The help ties it to "a Kin ▲", but Kin is not explained here. Is a Rush that "strikes" a Strike? | It is the second way to win, and the player cannot tell which button does it. | Add a row to the bm §5 table: "**Strike** · at once · the Kin skill marked ▲: damage to the first/each Copy in its shape; the only at-once skill that can take Power (from an exposed Statue)." |
| 2 | bm §4 Flow row "clear exposed Flows"; bm §2 "exposed (marked !)" | **"exposed" has two meanings.** | A player reads "exposed Flows" as Flows next to a bare Statue. | Write "uncovered Flows" (or say what is meant), and keep "exposed" for the Statue. |
| 3 | help:24 vs bm §5 Swap row ("or with its own Statue"), bm §2 ("and the mastery of a few species") | The help says "A Statue is never moved" and names one exception in the same sentence. battle.md names more. | The player believes Statues are fixed, and Swap surprises them. | help:24: "A Statue is never pushed, pulled or carried · only Passage, Swap and a few masteries change its place." |
| 4 | help:92 "A square: one terrain"; bm §4 Block row "What lies under it stays, and a Flow carries it 1 square on" | A Block can lie on something, even though a square has one terrain. When and how far a Flow carries a Block is not said. | The player cannot tell what a pushed Block does on a Flow, or what reappears when the Block leaves. | "A Block can stand on a Flow or Plain; when it leaves, that terrain is back. A Block moved onto a Flow is carried 1 square, as a Copy is." |
| 5 | bm §1 "Two moments, no others"; bm §3 "Round start: the edge may fall, then due Copies come"; extra turns | There is a third moment, the round start. | The player trusts "no others" and is surprised by the edge and by returning Copies. | "Three moments: when you do it · the start of a round · the start of a Copy's turn." |
| 6 | help:27 "after 2 rounds"; help:39 "when its rounds are over"; bm §2 "2 rounds after it has fallen" | Does a Copy that fell in round 3 come at the start of round 5 or round 6? | The return time decides whether the Statue is exposed for 1 or 2 rounds. | "A Copy that fell in round N comes at the start of round N+2." (Or N+3; the user picks.) |
| 7 | bm §2 "It begins with 1 Power"; bm §2 table (a fallen Copy costs 1) | Whether a Statue starts **each battle** with 1 Power, or whether "begins" means the monster's first battle, is not said. With 1 Power, the first fall of its Copy fells the Statue, so being exposed would never matter. | A new player concludes that any fallen Copy loses the monster. | "Power at the start of a battle: as the monster has grown, 1 for a new monster." |
| 8 | help:35 "! Exposed"; bm §2 table | Neither file says when "!" appears and when it goes. "A swallowed one counts" (bm only): swallowing is never explained. | The player cannot plan the Strike window. | "**!** appears when a Statue's last Copy falls and goes when a Copy is called. A swallowed Copy still counts as living." Plus one line on what swallowing is, or a link. |
| 9 | help:32-33, help:75 "own skills ◉", help:34 "an own attack at once"; elsewhere "own side", "own Copy" | **"own" means two things:** the own side, and a monster's species skill. | "An own attack at once" reads as "an attack of my side". | Call ◉ a "**signature skill**" (or similar), and keep "own" for the side. |
| 10 | help:37 "one turn to answer it" | Between announcing and acting, the enemy may have zero, one or several turns (Speed, haste, extra turns). | The player expects exactly one enemy turn. | "it acts at the start of its Copy's next turn · everyone who acts before then can answer it." |
| 11 | help:69 "20 at most"; bm §3 "20 up or down at most"; bm §2 Speed 1 to 100 | The help reads as if Speed can be at most 20. | Wrong reading of the cap. | help:69: "changes Speed by 20 at most, up or down, for the next round alone." |
| 12 | help:70 "1 a turn at most · stolen Movement too" vs bm §5 "AP 1 a turn at most" | Does the cap also hold for Movement? | The help suggests it does, and battle.md suggests it does not. | "Stolen AP and Movement are missing in the next turn · AP: 1 a turn at most." |
| 13 | bm §5 "A Copy so held" (before "What holds a Copy" is explained); help:85 "a Copy held by Guard"; bm §5 "Who takes no damage can always be moved … the upgraded Guard is the exception" | A word is used before it is explained, and it comes with an exception to an exception. The help names only Guard; battle.md names Stand, Guard and passives. | The player cannot tell which Copies end a row. | Move "What holds a Copy" above the row rule, and in the help write "a Copy that cannot be moved (Stand, upgraded Guard)". |
| 14 | bm §5 "then nothing of it moves on" | Does the pushed Copy itself move if a Block stands right behind it, or does only the rest of the row stop? | The result of a push is the core of "announce and push". | "If anything in the row cannot move, no one in the row moves." (Or the other reading; the user picks.) |
| 15 | help:42; bm §2 placement, §3 | "side one / side two", "earlier monster", "later slot" are used, but these files never say which side is which or what a slot is. | Ties are common at the start, so order is a guess. | "Side one is the player; the earlier monster is the earlier in the team line-up (slot)." |
| 16 | help:101 "Bolt … at the start of a turn"; bm §3 "a Bolt of its tamer strikes" | At the start of **whose** turn? "Its tamer" is the tamer of the Copy whose turn starts. Does a Bolt fire on every own turn, or once? How much damage? | The player cannot place or time a Bolt. | "Bolt: announced by the tamer; acts at the start of the next turn of the own Copy that used it, X damage to Copies on its squares." |
| 17 | bm §2 table (own Copy falls: 1) vs bm §4 edge | A Copy that falls with the edge while its Statue stands inside: does the Statue lose 1? A Copy that is "given up": does it cost Power? | Both follow from "falls as any other" only by a guess. | "Every fall of an own Copy costs 1, by any cause, by the edge and by Giving up too." |
| 18 | bm §4 "When the last Statues of both sides fall together, it is a draw" (only in the edge paragraph) | Can a draw also come from one announced attack that takes both sides' last Statues? The help never mentions a draw. | Two things at the same moment are not covered. | Move the draw to "Victory": "If both sides lose their last Statue at the same moment, by any cause, it is a draw." |
| 19 | bm §5 Rush row "the first in the way is struck and pushed" | If the first in the way is a Statue: is it struck (Power?) or pushed? A Statue is never pushed. | It is a likely case near Statues. | "A Statue in the way stops the rush; it is not struck." (Or struck as a Strike; the user picks.) |
| 20 | bm §4 Flow row "Flow Step", "main squares"; help:9 "announced attacks clear Flows" | The words are undefined. The help drops "exposed" and "main", so the two files differ. | The player cannot tell which Flows vanish. | Define "main squares" in §5, or drop it. Name Flow Step as "a passive (monsters.md)". |
| 21 | help:32 "Skills and what they leave behind hurt" vs bm §5 "Nothing else hurts, no push and no ground" | What do skills leave behind? Light marks? Flows? | A player will fear standing on Flows. | Drop "and what they leave behind", or name it. |
| 22 | bm §5 "Two own skills halve HP instead" | Which two? Rounded how? | Damage cannot be computed. | Name them or link them, and add "rounded up/down". |
| 23 | bm §2 stat table | The starting HP is not given (AP 2 and Movement 1 are). | The player cannot count hits. | "HP: set by the species, shown on the card." |
| 24 | help:45 "Last Call"; help:100 "Stillness"; help:102 "Bodyguard"; bm §2 "Split"; bm §2 "Spirit"; bm §5 "ladder", "Kin Stone", "Void" | Names are used without a meaning in these two files. | The player meets them without help. | One line per name, or the pattern "a trait (monsters.md)". |
| 25 | help:99-104 vs bm §7 | "From round 2 on", "a few per battle" and Quick Hand appear only in the help. battle.md §7 is a pointer. | Two places, two levels of detail. | Leave the rule in tamer.md; in the help, name only the source. |
| 26 | Help skill list vs bm §5 table | Join, Delay, Take over and Break off are missing from the help. Leap over says "over Copies and Blocks" in the help and "over everything" in battle.md. Self in the help lacks "a stand nothing moves". | Help and rules differ. | Align the help with the table. |
| 27 | help:23 "an announced attack takes a number from the Statue" + help:37 "a number Power … more where its card says so" | The same rule appears twice in the help, with slightly different wording. | It is minor, but it adds noise. | Keep only help:37. |
| 28 | bm §5 "From elsewhere … lapses when it or its own Copy falls" | Does an attack that goes out from the Statue lapse when the Copy falls, even though the Statue stands? | Unclear "it". | "…lapses when that body or the Copy that announced it falls." |
| 29 | bm §3 "Hastened … AP pay for it" | What do AP pay for: the haste, or the attack? | The sentence cannot be read. | "Haste costs AP like any skill." (If that is what is meant.) |
| 30 | help:95-97 | The help shows only the 7×7 path and gives one final round. On 5×5 the board reaches one square earlier. | It is minor. | "5 × 5 → 3 × 3 → one square." |

## Rules to keep in mind

For a first battle. **[E]** = an exception to another rule.

1. Each monster = a Statue with Power; you lose with your last Statue.
2. A draw happens if both last Statues fall together. **[E]** to 1.
3. A Statue has no turn; it calls one Copy, which fights.
4. A Copy appears beside its Statue (N, W, S, E, first free) at round start.
5. A Statue loses Power: announced attack (its card), own Copy falls (1).
6. An exposed Statue (!, no living Copy) loses 1 to a Kin Strike. **[E]** to "at-once attacks don't take Power".
7. A Copy felled by that same Strike still protects. **[E]** to 6.
8. At 0 Power the Statue falls; its Copies vanish, and their attacks lapse.
9. A fallen Copy returns 2 rounds later.
10. Round: highest Speed first; ties: side one, then earlier monster, then earlier Copy.
11. Turn start: Flow → own announced attack → Bolt → AP and Movement.
12. Turn: step / skill / end, in any order.
13. A step goes to a free neighbouring square, four directions, no diagonals.
14. A step costs 1 Movement, then 1 AP when Movement is gone. **[E]** to "steps cost AP".
15. AP and Movement left at the end of the turn are lost.
16. A skill costs its card's AP, each once per turn, faces one of four directions.
17. An at-once skill acts now; a Strike deals 1 damage.
18. An announced attack acts at your next turn start; announcing ends your turn.
19. An announced attack belongs to the Copy: it moves with it and lapses if it falls.
20. An announced attack takes Power from every Statue in its squares and deals its damage to Copies.
21. An announced attack breaks Blocks and clears Flows in its squares.
22. A skill hits everyone in its squares, the own side too.
23. A push moves the whole row; the edge, a Block, a Statue or a held Copy stops it.
24. A pull moves no row.
25. Pushes and edges never hurt.
26. A Block blocks steps and pushes; skills pass over it.
27. A Block in a push's squares moves 1. **[E]** to 26.
28. A Flow carries an entering Copy 1 square, once per action, again at its turn start.
29. A Statue is never pushed, pulled or carried. **[E]**: Passage and Swap move it.
30. The edge falls at round 6, then every 3 rounds; marked a round before; fells Statues at once. **[E]** to "Power only by the three causes".
31. Tamer skills cost no AP and come from round 2 on.

**Count: 31 rules, of which 7 are exceptions [E].**

## Words

| Word | Meaning I took | Named differently? |
|---|---|---|
| Statue | A monster's anchor on the board; holds Power; has no turn | — |
| Copy | The monster as it fights; HP, AP, Movement, Speed | — |
| Power | The life of a Statue; at 0 it falls | — |
| HP | The life of a Copy | — |
| AP | Points per turn for steps and skills; 2 at first | — |
| Movement | Free steps per turn; 1 at first | — |
| Speed | Turn order, 1–100 | help "20 at most" reads as a cap on Speed |
| exposed / ! | A Statue without a living Copy | **battle.md also uses "exposed" for Flows** |
| Strike | [V] A Kin's at-once damage skill ▲ | never defined; help ties it to ▲ |
| announced attack | A skill that acts at the start of its Copy's next turn | — |
| light mark | The part of an announced attack that deals 1 damage and no Power | — |
| at once | Acts when used | — |
| Kin ▲ / Element ◆ / own ◉ | [V] Kinds of skills by source | the symbols appear only in the help; **"own" is also "own side"** |
| Rush / Announced rush | Run straight, strike and push the first in the way | — |
| Throw, Drive, Drag, Swap, Leap over, Turn, Hold, Self | Skill kinds (see the bm §5 table) | Swap: the help omits "own Statue"; Leap over: "Copies and Blocks" vs "everything" |
| Join, Delay, Take over, Break off | Skill kinds | **only in battle.md** |
| Given up / Giving up | A skill that fells its own Copy for an effect | **help "Given up", battle.md "Giving up"** |
| Plain, Block, Flow | Terrain kinds | — |
| edge / falling edge | The outer ring that falls on a schedule | — |
| row | The line of things a push moves | — |
| held | A Copy that cannot be moved (Stand, upgraded Guard, passives) | **help "held by Guard", battle.md "so held"** |
| Passage | A Spirit Copy swaps with its own Statue | — |
| Split | A Copy dividing into two; the extra one costs no Power | only in battle.md |
| swallowed | [V] A Copy taken inside another | only in battle.md, undefined |
| Extra turn / Last Call | A turn at the end of the round, by a trait | **help "Last Call", battle.md "extra turn (by a trait)"** |
| tamer, Bolt, Guard, Quick Hand, Seal, Stillness, Bodyguard | Tamer skills | Quick Hand, Seal, Stillness and Bodyguard appear only in the help |
| side one / side two | [V] The two players | not defined |
| slot | [V] A position in the team | only in battle.md |
| main squares | ? | only in battle.md, undefined |
| ladder / one step wider | The next larger shape | only in battle.md |
