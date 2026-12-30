# Does the progression sustain a collection?

Independent design review, 30 December 2026. Historical snapshot of the five-step trial on `statue-power`, before the rebuild. The checkpoint is commit `56607b7`. The review preceded S085 and the last handover edits. This archive records the findings at that time. Current rules live in [Monsters](../battle/monsters.md), [Battle](../battle/battle.md) and [The Inner World](../inner_world/inner_world.md).

## Verdict

Keep the trial with changes. Position, attack timing and late stat trades support genuinely different roles. Copy replacement limits how fast a dedicated hunter can win. Random offers can prevent a planned role, and twenty decisions per individual make a large collection expensive to manage. The hardest long-term question is why someone with three finished favourites would raise the thirtieth monster.

**Evidence.** Read the working tree and compared it with main. Used Godot 4.7.2 headless to read Growth.offers, build units and count training combinations. No battle series or human playtest. Examples use selected aptitudes and the Heart's full help. They illustrate possibilities, not average results.

## Four development histories

The two Emberfang paths use the same Common Hunter, foreign Mite Bite, draw seed 3561993920. Stoneward was a Common Guardian with Lance Run, seed 1136529033. Tombwarrior was a Blessed Strategist with Dowry, Lure Light and Moth Flight, seed 3692830569. Each column lists the actual picks in rank order.

| Rank | Emberfang, Copies | Emberfang, Statues | Stoneward | Tombwarrior |
|---|---|---|---|---|
| 0 | Vast Fire | Vast Fire | Walling Earth | Quick Tomb Cleave |
| 1 | Endurance | Conditioning | Toughness | Focus |
| 2 | Maul | Maul | Lance Run | Feint |
| 3 | Endurance | Conditioning | Conditioning | Endurance |
| 4 | Eager | Fierce Fire | Fierce Earth | Rooted Weight |
| 5 | Long Spring | Blaze | Deep Bedrock | Long Tomb Cleave |
| 6 | Conditioning | Conditioning | Conditioning | Conditioning |
| 7 | Leaping Flames | Leaping Flames | Wall | Flow Step |
| 8 | Conditioning | Conditioning | Conditioning | Conditioning |
| 9 | Savage Claws | Long Stride | Splinter | Eager |
| 10 | Heavy Paws | Strong Fire | Shove | Stone Fist |
| 11 | Discipline | Bond | Hardening | Bond |
| 12 | Strong Fire | Long Reach | Vast Earth | Draining Shadow |
| 13 | Bulwark | Discipline | Bond | Armour |
| 14 | Terrible Roar | Pursuit | Mountain Heart | Grave Weight |
| 15 | Long Reach | Stoke | Stand | Walling Stone |
| 16 | Footwork | Hardening | Discipline | Footwork |
| 17 | Burn Out | Honed Claws | Hard Fist | Vast Shadow |
| 18 | Bond | Footwork | Footwork | Hardening |
| 19 | Reserve | Eager | Rooted Weight | Crushing Fist |

Values are HP / AP / Movement / Power before temporary bonuses.

| Rank | Emberfang, Copies | Emberfang, Statues | Stoneward | Tombwarrior |
|---|---|---|---|---|
| 4 | 2/2/3/2 | 4/2/1/2 | 6/2/1/2 | 2/3/2/2 |
| 9 | 4/3/3/2 | 6/3/1/2 | 9/3/1/2 | 4/4/2/2 |
| 14 | 5/4/2/2 | 2/4/1/3 | 13/3/1/2 | 5/4/1/3 |
| 19 | 2/4/3/3 | 3/4/2/2 | 8/4/2/2 | 6/4/2/2 |

- Emberfang could trade two HP for a fourth AP at rank 11, competing with Footwork and Hardening. This changed what fit into a turn. Four of sixteen trainings across the two paths had only one option. Both finished with Tear Down at two damage despite different intentions. The hunter filled its third upgrade place with Heavy Paws.
- At rank 11 Stoneward could take Hardening, Discipline or Bond. Hardening led to 12 HP protecting one Power. A defender needs a reason for opponents to engage it. Footwork alone at rank 18 pushed the build away from its goal.
- Tombwarrior drew Flow Step, Quick Tomb Cleave, Stand, Draining Shadow and Dowry. Quick Tomb Cleave made its three-AP skill usable immediately. Grave Weight later brought its Power loss to three per hit. Range and reaction opportunities need testing before calling it too strong.

## Arithmetic and risk

Across the four aptitudes, with regular training alone, the separate extrema were as follows. No guarantee that the same build can reach every maximum or draw the required offers.

| Point | HP | AP | Movement | Power |
|---|---|---|---|---|
| Hatch, before body | 2 | 2 | 1 | 1 |
| Qi Gathering Peak | 2–5 | 2–3 | 1–3 | 1–2 |
| Foundation Peak | 4–7 | 2–3 | 1–3 | 2–3 |
| Core Peak | 2–12 | 2–4 | 1–4 | 1–5 |
| Completion | 2–13 | 2–4 | 1–3 | 1–5 |

The ordinary Strike grew from 1 to 3 damage and an ordinary announcement from 2 to 4, both potentially by Foundation. An announced attack's damage upgrades did not increase its separate Power loss. Four AP allowed a Strike followed by an announcement. Foundation doubled ordinary Statue endurance. Core added an AP and a passive place. These boundaries were more consequential than most single ranks.

A normal Copy killed immediately in round 1 and on every return could lose one Power every two rounds. With one to five Power the earliest pure Copy finishes were rounds 1, 3, 5, 7 and 9. Two targets would have to fall in parallel. Denying turns and cancelling announcements still had real value. A hunter winning through direct attacks does not establish a viable independent route.

[Series S080–S085](../simulation_log.md#s080--2026-12-29--points-and-slots-length-two-ways-seat) measured changing rules. S080 suggested sensitivity to Power, S081 and S083 to the reward for kills. S082 lacked matched teams, as corrected in S083. S084 compared search levels. S083's Strike plus two Power variant attributed only 23% of Power loss to Copy deaths at both ranks. **Later evidence at the checkpoint:** S085 on Normal without tamers found the hunter behind early and uncertain later. At rank 0 the mean was 3.46 rounds, 48 of 258 under three and 17 over five. At rank 18 it was 4.00, 5 of 44 under three and 5 over five. The hunter still used both routes. None measures the subsequent rebuild.

## Collection and learning

Estimated introductory burden if everything appears together: 35 terms and 36 rules across units, turns, terrain, species, growth, loadouts and homes, before most tamer and crafting rules. This is a teaching estimate. Ten finished monsters required 200 regular picks, fifty required 1,000. With two extra trainings and two full builds that rose to 440 and 2,200. At fifteen seconds each, 1,000 picks take over four hours.

Aptitude, talent, foreign skills and a stable draw seed distinguished individuals. With ten equally eligible options Common could see a specific one 20% of the time and Blessed 40%, rising to 30% and 50% with harmony. Retraining in another order could change eligibility. Early Hunter training offered only two distinct effects, wasting the extra offer. Focus, Communion, Toughness and Eager deserved particular scrutiny.

At five hours the likely draw was discovering species and shaping homes. At twenty, teams and breeding. At fifty, a finished trio could crowd out new catches if only fighters gained Qi. These are hypotheses. Two builds and free retraining already substitute for some repeat catches. With same-species parents and a harmonious focused Pagoda, a desired aptitude plus Blessed had probability 7.5%, about thirteen attempts on average.

## Comparison and design implications

Main's 50–290 SP, three prices, escalating stat costs and 25% discounts rewarded planning but increased bookkeeping. Recover deliberate access to a defining skill and consider alternative masteries and Statue roles. Keep the trial's single standard Copy, species Speed, small pools, equipment and talent as choice.

Homes opened own growth, ground opened Kin, zones opened Element. Landmarks and grade unlocked a second build. Two harmonious neighbours added choice and a flexible slot. Lotus, Pavilion and Pagoda linked foreigners, tamer rises and breeding to layout. The Heart bypassed much of that work. Losing a home could erase a path that random draws made hard to restore.

Recommended experiments, in priority order:

1. Let a Strike take one Power from an exposed Statue instead of doubling all kill rewards.
2. Guarantee a defining attack or upgrade early within the existing budget.
3. Skip forced positive picks and allow trades to wait.
4. Make training deliberate and let unsupported learning rest across moves.
5. Give suitable homes a catch-up role below the tamer's current stage.

The broader alternative was to make the world itself the development tree. Buildings, ground and zones would steer offers. The follow-up design combined that idea with four steps per stage, natural aptitude growth and a shared training menu. No new invisible combat triggers were needed.

## Checks for play and implementation

Watch voluntary Copy targets, counterplay to an announced hit, whether trades provoke thought, failed specialisation, pressure to breed perfect individuals, voluntary home visits, motivation to raise a fourth monster and whether players can explain AP and Power loss.

At review time 117 species matched the stated starting stats, six had extra HP, one extra AP and five extra Movement. Pool sizes in the rules lagged the data. Wail, Mite Bite and Leech Tide had one damage. Presets skipped the offer process. The wild demo used a separate example party. Static review also flagged Split at the last Power, inactive build bonds and Pavilion loss. These findings describe the old tree and are not a list of current bugs.
