# T103 · Balance the Progression Trees from the Gift Measurement

**Decided:** —
**Measured:** [S071](../../../simulation_log.md): one against one at rank 8 and 12, gift rows (mirror) for 16 stat gifts and all 129 skills. Indications only.
**Prerequisites:** —
**Sources:** S071, T70

## To confirm (chosen without the user)

- Every number below is a draft; none is a release.

## To do

- **HP, Copy HP and damage read as nothing, but the test cannot show their use:** in these battles only 0.5 to 0.7 Copies fall per battle (2.5 to 3 rounds), and the AI looks one turn ahead and never clears the Copies of the other side to make announced attacks sure. HP and damage act through dead Copies (no one left to push or leave, the announced attack hits). Measure it where Copies fall: three against three, a higher rank, a longer battle, an AI that goes for Copies; do not change HP nodes before.
- **The worth of HP is the ratio of Copy HP to damage, and the number of hits a Statue stands.** At rank 8 a Copy has 6 to 10 HP, strikes do 0 to 2 and announced attacks 1 to 3, and a Statue stands 1 hit: a battle ends in round 2 or 3 with few Copies felled, so HP cannot show. Measure series with a lower HP (`both=hp:-3`) or a Statue that stands more hits, and decide the scale of HP against damage before pricing HP nodes.
- **Damage on announced skills** is not their purpose (they fell Statues, one hit whatever the damage); the zero in S071 fits that. Check the damage upgrades of announced skills only for their use against Copies.
- **S071 is from before Speed and Movement, the five prices and the first Kin skill:** the 63 of Tempo is mostly acting first, now Speed.
- **Vanguard and Third Copy:** in most battles the third Copy comes too late (round 3); changing the two places is a draft.
- **Tempo +1 (63), Statue hit +1 (70) and Copy at the start +1 (67) are the strongest numbers:** check their price in the trees (Firm Stone, Third Copy, Vanguard, Tempo nodes) against the weak ones (AP +1 53, Copies +1 51).
- **Moving beats damage:** Shift, Feint, Gale, Gust, Shove, Scurry lead; Rampart, Second Wind, Thunder Roll, Wall, Thousand Cuts, Shell Spin trail; leaps and terrain trail as groups. Check the cost and upgrades of the weak announced and terrain skills; the AI lays no terrain and does not use Quick Hand, so measure them by hand or with a better AI before cutting.
- **Earth, Stone, Aquatic, Scaled and Thunder trail; Shadow, Wind, Winged and Swarm lead.** Check their Kin and Element skills and Statue traits first.
- **Statue nodes outweigh the stat branch** (four nodes 61, none 42; the branches within 3): decide whether that is wanted.
- After a draft: new gift rows with more than one seed (240 battles per skill give ±3 of 100) and a series of three against three.

**Done when:** the user has judged a draft of the changes to the trees and a second measurement shows the spread of Kin, Element and skills narrower, with the mean rounds and the battles under 3 and over 5 rounds reported.
