# The Old Own Things, Before They Are Deleted

**What this is:** the own things of the 113 species outside the test set, as they stand in the data at commit `21212948`: what each does, whether the kit can say it, which ideas are worth keeping, and what can be deleted. A snapshot; nothing here is a rule and nothing is decided. Every number and name stays in git.

**How it was made:** a script read every skill, upgrade and mastery from the game's own data; the one-line descriptions were written by hand and the script checked that none of the 113 is missing. No battle was run: nothing here says how strong or how good a skill is in play.

## 1. Counts

| What | Number |
|---|---|
| Skill files | 146 |
| of them: own things of old species, one each | **113** |
| own things of the 16 species of the test set | 16 |
| basic skills | 5 |
| cards of the pools (High Tide, Mirror Walk, Split and eight more) | 11 |
| learned by an upgrade of Reedtoad (Tongue Snap) | 1 |
| **belonging to nobody** | **0** |

**The 113 by verdict,** judged by what the own thing does without upgrades:

| Verdict | Meaning | Number |
|---|---|---|
| **fits** | made only of words that the test set, the pools or the basic skills use too | 21 |
| **extends** | the kit has a line for it, but its word is used by old species alone: bringing it back adds a word, no rule | 70 |
| **new rule** | no building block says it | 22 |

- **21 of the 22** are on the list of exceptions of the kit. Leaf Omen is not, but contradicts a sentence of the rules: “It belongs to its Copy, not to the squares” ([battle.md §5](../battle/battle.md#5-skills)).
- **With upgrades and masteries,** 31 of the 113 lean on an exception somewhere, 82 on none.
- **Code of their own:** 91 need a word nobody else uses for the own thing itself; 105 with upgrades and masteries.
- **233 of the 389 words** of the kit, exceptions included, are used by old species alone, 205 of them by a single species. So the many skills did not come from combining few parts: most brought a part of their own.

## 2. All 113

- **Each line:** what · on whom · when · how long or how often.
- **extends:** the word in the code, and its line in the kit. **new rule:** the rule it would need (§3).
- **Last column:** the upgrades and masteries that are more than a number, a shape or a second Copy, by their first part only (some masteries give two things); \* leans on an exception.

| Own thing | Species | What it does | Verdict | Upgrades and masteries |
|---|---|---|---|---|
| Abyssal Grasp | Abysskraken (Aquatic · Shadow) | pull 1 · every enemy Copy on the Star around it · as it announces an attack · each time | extends: `grasp` (pull enemy announce once) | Long Arms, Dark Feast, Crushing Arms, Ink Cloud |
| Ant Column | Dune Ants (Swarm · Earth) | damage and Power, the line starts behind the first body in the way · who stands in it · as the attack acts · each use | **new rule:** squares that begin behind a body in the way | Marching Order |
| Anvil Blow | Thunderanvil (Stone · Thunder) | 1 damage · the square ahead, if another side of it is closed (edge, Block, Copy) · at once · each use | extends: `closed` (damage target if once) | Heavy Hammer, Forge Weight |
| Ash Burst | Ashbloom (Flora · Fire) | 1 damage · every Copy on the Ring, own ones too · at once, its own Copy falls for it · each use | **new rule:** the own Copy falls as the price | — |
| Ash Talons | Ashowl (Winged · Fire) | 1 damage · the 4 diagonals · at once · each use | fits | Ember Sight, Twin Talons |
| Ball Lightning | Stormwisp (Spirit · Thunder) | 1 damage, then its Copy stands there · a second square it chooses, 2 from its Surge at most · as the Surge acts · always | **new rule:** a second place for an attack | Far Fork, Thunderclap, Bright Core |
| Bamboo Spears | Bladebamboo (Flora · Metal) | damage and Power · the 3 squares of the second row ahead · announced · each use | fits | Barbed, Bamboo Cage, Supple Stalks |
| Bark Dive | Barkowl (Winged · Wood) | runs 3 and deals 1 damage, then back beside its Statue · the first in the way, itself · at once · each use | extends: `home` (leap self use once) | Hollow Oak, Silent Wing |
| Bear Strength | Mossback (Beast · Wood) | +1 HP; +1 AP · itself · always; in a turn it begins with 3 HP or more · always | extends: `strongback` (ap self health turn) | Broad Back, Great Bear, Long Sleep |
| Bedrock | Stoneward (Stone · Earth) | +1 HP · itself · always · always | fits | Settled, Bastion |
| Beetle Gnaw | Barkbeetles (Swarm · Wood) | 1 damage; its Statue calls a missing Copy · the square ahead; its Statue · at once; if it fells an enemy Copy · each use | extends: `breed` (copy statue fell once) | Hatching Brood |
| Bewitch | Grovefox (Spirit · Wood) | cannot step · an enemy Copy it changes places with · as they change · that Copy's next turn | extends: `bewitch` (hold target use next) | Fox Steps, Sly Paws, Fox Mask |
| Blade Legs | Bladewidow (Spirit · Metal) | damage and Power · the 4 knight's squares ahead · announced · each use | fits | Web, Slip Away |
| Blinding Flash | Flashswift (Winged · Thunder) | 1 damage and no steps · who stands on a second square it chooses · damage as the Surge acts, hold as it announces · next turn | **new rule:** a second place for an attack | Far Fork, Dazed, White Sky, First Flash |
| Boil Over | Boilcrab (Aquatic · Fire) | 1 damage, leaves a Flow toward the nearest edge · the square ahead · at once · each use | extends: `undertow` (flow square use battle) | Boiled Shell, Boiling Blood |
| Boulder Shell | Boulderback (Scaled · Earth) | nothing moves it · itself · while it stands beside a Block · always | extends: `bouldered` (still self stand battle) | Boulder Skin, Rolling Boulder, Mountain Shell |
| Bronze Plate | Forgeape (Stone · Metal) | deals nothing · the first skill that strikes it · from the start of each round · once a round | extends: `plate` (cover self begin round) | Shared Plate, Ringing Bronze, Drill |
| Cairn Fall | Windcairn (Stone · Wind) | 1 damage, 1 more from 3 squares away · the first in a line of 3 · at once · each use | extends: `distant` (damage target if once) | Loose Stones |
| Carrion | Gravecrawler (Swarm · Shadow) | +1 AP · itself · in every turn once an own Copy has fallen · for the battle | extends: `carrion` (ap self fall battle) | Rich, Carrion Feast |
| Chorus | Boltcrickets (Swarm · Thunder) | +5 Speed for each other own Copy · itself · as a round begins · that round | extends: `chorus` (speed self stand round) | Close Choir |
| Cinder Breath | Cinderdrake (Scaled · Fire) | damage and Power · every square straight ahead · announced · once a battle | fits | Bursting |
| Cinder Cloud | Cinderwasps (Swarm · Fire) | 1 damage · the 3 squares ahead · at once, only once an own Copy has fallen · each use | extends: `embers` (damage target fall battle) | Hot Stingers* |
| Cone Burst | Stonepine (Flora · Earth) | damage and Power; a Block in the line strikes the 4 squares around it too · a line of 3 · announced · each use | **new rule:** terrain in the squares changes them | Seeding, Needle Coat, Mountain Root |
| Constrict | Nightcoil (Scaled · Shadow) | cannot step · enemy Copies in a line of 2 · as the attack is announced · their next turn | fits | Draining, Cold Blood |
| Corner Blades | Swordstele (Stone · Metal) | damage and Power · the 4 diagonals · announced · each use | fits | Planted Swords |
| Deep Well | Wellstone (Stone · Water) | keeps AP it has left, 2 at most · itself · at the end of its turn · for its next turn | extends: `deepwell` (ap self end next) | Wellspring, Swelling Water, Shared Well |
| Dowry | Drownedbride (Spirit · Water) | +1 HP for each Flow on the board, 3 at most · a new Copy of it · as it is called · for good | extends: `dowry` (hp self call battle) | Long Veil, Fast Water |
| Dragon Bolt | Stormjiao (Scaled · Thunder) | damage and Power · a zigzag of 4 ahead · announced · each use | fits | Forked Tongue* |
| Echo | Duskbat (Winged · Shadow) | the attack waits again and acts a second time · who stands in it then · a turn after it has acted · always | **new rule:** an attack acts again or out of its turn | Rising, Twiceed* |
| Ember Pyre | Emberscorpions (Swarm · Fire) | its waiting attack acts at once · who stands in it · as an enemy's skill fells its Copy · each time | **new rule:** an attack acts again or out of its turn | Bright Pyre, Burning Stings* |
| Eruption | Cinderape (Stone · Fire) | damage and Power · every square within 2 · announced, 3 AP · once a battle | fits | Hardened, Basalt Field |
| Fairy Ring | Gloomcap (Flora · Shadow) | 1 damage · enemy Copies on the 4 squares around its Statue · as its attack acts · always | **new rule:** a second place for an attack | Wide, Sleeping Spores |
| Fire Spit | Emberspit (Winged · Fire) | damage and Power · one square 3 steps away, in any direction · announced · each use | extends: `lob` (squares self use once) | Splashing, Close Spit, Ember Wings |
| First Breeze | Breezemidges (Swarm · Wind) | its first step is free · itself · in its turn · once a turn | extends: `firststep` (steps self step turn) | Second Breeze, Drifting*, Whirling Cloud |
| Flutter | Bloomwing (Winged · Wood) | 1 free step, the squares go along · itself · after it has announced · each time | extends: `flutter` (steps self announce once) | Long, Petal Veil, Wide Wings* |
| Gale Glide | Galegibbon (Winged · Wind) | +1 Movement; AP left over become Movement · itself · at the end of its turn · for its next turn | extends: `glide` (steps self end next) | Gathered Wind, Spread Skin*, Long Swing |
| Gale Snap | Galeskink (Scaled · Wind) | runs 2; 1 damage if it ran before · the first in the way · at once · each use | extends: `runs` (damage target if once) | Wind Runner, Slipskin |
| Gallop | Stormhorn (Beast · Thunder) | +30 Speed · itself · always · always | fits | First Thunder, Long |
| Gate Slam | Gatelion (Stone · Earth) | pushes 1 and lays a Block on the freed square · the square ahead · at once · each use | extends: `gate` (push target use once + block square use battle) | Shut Out, Second Gate |
| Geyser | Geyserturtle (Aquatic · Fire) | damage and Power · the Plus around a Flow it chooses, 2 steps away at most · announced · each use | extends: `geyser` (squares self use once) | Welling, Steam Shell |
| Gnat Cloud | Marshgnats (Swarm · Water) | 1 damage · enemies on the Ring around every own Copy · at once · each use | extends: `cloud` (origin ally use once + spare ally use once) | Rising Swamp |
| Gnaw | Dustcentipedes (Swarm · Earth) | eats a Block for +1 HP · the Block ahead, itself · at once · each use, HP for good | **new rule:** a Block is used up for something | Hungry Jaws, Burrow Brood, Curled Up |
| Grave Hop | Gravebound (Spirit · Earth) | leaps 2 and deals 1 damage · every Copy around where it lands, own ones too · at once · each use | extends: `jump` (leap self use once + damage beside use once) | Restless Dead, Stiff Limbs |
| Heat Haze | Emberlotus (Flora · Fire) | −1 AP · every enemy Copy in the squares of its attack · as it announces · their next turn | extends: `haze` (steal enemy announce next) | Wide Haze, Drinking Flame |
| Heron Stab | Marshfisher (Winged · Water) | 1 damage; 1 AP less if it has not stepped · the second square ahead · at once · each use | extends: `patient` (cost self rest once) | Still Water, Long Legs |
| Hook | Hookvine (Flora · Wood) | damage and Power · 3 squares ahead and one to the right · announced · each use | fits | Barbed |
| Hush | Driftwisp (Spirit · Shadow) | breaks off the waiting attack · the first enemy in a line of 2 · at once · once a battle | extends: `breakoff` (attack target use once) | Restless Spirit |
| Impale | Steelshrike (Winged · Metal) | +1 Movement; 1 damage · an enemy Copy that steps out of its waiting attack, if that attack has the barbs of Metal · as it leaves · once a turn | extends: `impale` (damage enemy enter wait) | Barbed Thorns, Butcher Bird, Blood Thorn |
| Ink Arms | Inkshade (Aquatic · Shadow) | pull 1 · enemy Copies in a line of 2 · as the attack is announced · each use | extends: `reel` (pull enemy announce once) | Thieving, Black Water |
| Iron Mane | Ironmane (Beast · Metal) | 1 less damage · itself · while an enemy Copy stands beside it · always | extends: `ironmane` (less self stand battle) | Bristling Mane, Blood Up, Pride |
| Iron Scales | Ironscale (Scaled · Metal) | +1 HP; no blow takes more than 1 HP · itself · always · always | extends: `ironskin` (less self always battle) | Stubborn Scales, Onrush, Iron Hide |
| Kelp Swallow | Kelpcrab (Aquatic · Wood) | takes off the board · an enemy Copy with 2 HP or less ahead · at once · 3 rounds or until its own Copy falls; once a battle | **new rule:** a Copy is off the board for a time | Digest |
| Kite String | Kitespirit (Spirit · Wind) | 1 damage · every enemy Copy on the straight line between it and its Statue or another own Copy · at once · each use | **new rule:** squares between two own bodies | Crossed, Cut String* |
| Lance Run | Lancefin (Aquatic · Metal) | damage and Power · a line of 2 ahead and one behind · announced · each use | extends: `both` (squares self use once) | Keen Snout |
| Last Ember | Pyrewraith (Spirit · Fire) | +2 Movement · itself · in a turn it begins with 1 HP · that turn | extends: `lastember` (steps self health turn) | Flaring Ember, Undying Coals, Funeral Fire |
| Leaf Omen | Leafspecter (Spirit · Wood) | damage and Power · a line of 2 that stays where it was announced · announced · each use | **new rule:** an attack belongs to its squares | Drifting, Evergreen |
| Lily Moat | Drownlily (Flora · Water) | lays a Flow · the 4 squares around its Statue, under Copies too · at once · for good | extends: `moat` (origin self use once) | Drowning Pond, Floating Leaves |
| Locust Cloud | Galelocusts (Swarm · Wind) | damage and Power · the square ahead of every own Copy · announced · each use | extends: `host` (origin ally use once) | — |
| Lure Light | Deepangler (Aquatic · Water) | cannot step · an enemy Copy that comes beside it · as it comes there · its next turn | extends: `snap` (hold enemy enter next) | Bright Lure, Cold Light, Waiting Jaws, Strong Line |
| Mite Bite | Hivemite (Swarm · Metal) | 1 damage and 1 Power for 1 AP · the square ahead · announced · each use | fits | Gnawing, Pincer |
| Molten Core | Magmascale (Scaled · Fire) | +1 AP · itself · always · always | fits | Banked Core, Banked Embers, Molten Scales |
| Moon Ring | Nightheron (Winged · Shadow) | damage and Power · the second square in all 4 directions · announced · each use | fits | Waning Moon |
| Moth Flight | Duskmoths (Swarm · Shadow) | flies 1 the way it faces · every own Copy · at once · each use | fits | Beating Wings, Swift Dusk |
| Mourning | Dustmourner (Spirit · Earth) | +1 HP, 3 at most · itself · as any other Copy falls · for good | extends: `mourning` (hp self fall battle) | Wake, Long Memory, Grave Dust |
| Needle Storm | Needlewasps (Swarm · Metal) | 1 damage · the square ahead, if it has more HP than its Copy · at once · each use | extends: `bigger` (damage target if once) | Giant Slayers, Quick Stingers |
| Night Bloom | Duskorchid (Flora · Shadow) | +1 AP · itself · in every turn from round 3 on · for the battle | extends: `nightbloom` (ap self begin battle) | Night Air, Early Dusk, Closed Bud |
| Night Claws | Maskape (Beast · Shadow) | 1 damage · the square ahead, if its waiting attack does not hold this Copy · at once · each use | extends: `unseen` (damage target if once) | Misleading, Lurker*, Endless Hunt |
| Overgrowth | Mossidol (Stone · Wood) | +1 HP; +1 HP a round, 3 at most · itself · always; as each later round begins · for good | extends: `overgrown` (hp self begin battle) | Patient Moss, Old Idol, Old Moss |
| Pearl Bed | Boulderclam (Aquatic · Earth) | +1 AP · itself · in a turn that begins on or beside its Statue · that turn | extends: `pearl` (ap self stand turn) | Wide, Shut Tight |
| Pincer | Ironclaw (Aquatic · Metal) | half the HP left as damage · the square ahead · at once · each use | **new rule:** damage counted from the HP of the target | Vise*, Barbed Claws |
| Quick Seeds | Seedspinner (Flora · Wind) | a missing Copy comes 1 round sooner · its Statue · as a Copy has fallen · always | fits | Seed Flight |
| Razor Feathers | Razorcrow (Winged · Metal) | 1 damage · the first in a line of 2 · at once · each use | fits | Carrion Hunt |
| Reed Maze | Floodreed (Flora · Water) | damage and Power · the Star around its Copy and around its Statue · announced · each use | extends: `twin` (origin self use once) | Choking Reeds |
| Riptide | Brinemaw (Aquatic · Water) | 2 Movement · itself · with the first skill of a turn that moves an enemy Copy · this turn | extends: `riptide` (steps self use turn) | Endless, Feast |
| River Run | Tidewyrm (Scaled · Water) | damage and Power; a Flow in the way bends the line · a line of 3 · announced · each use | **new rule:** terrain in the squares changes them | Freezing, Undertide |
| Rock Burst | Quarryape (Beast · Earth) | breaks a Block: 1 damage around it · every other Copy on the 8 squares around the first Block within 3 ahead · at once · each use | **new rule:** terrain in the squares changes them | Stone Hide, Quarry Wall |
| Rock Drop | Cliffcondor (Winged · Earth) | lays a Block, 1 damage to an enemy there · the second square ahead · at once · each use | fits | Rockfall, Cliff Nest |
| Sail Spray | Wavesailor (Aquatic · Wind) | sails up to 3 ahead, then damage and Power on both sides of its way · who stands there · as the attack acts · each use | extends: `sail` (run self act once) | Swift, Spread Sail* |
| Sand Dive | Dunecrawler (Scaled · Earth) | changes places · with any Block on the board · at once · each use | extends: `burrow` (place self use once) | Sand Coat, Quicksand, Dune Sea |
| Shock Wave | Thunderdrum (Stone · Thunder) | push 1 · everything on the 4 squares around it · as it announces an attack · each time | extends: `shock` (push beside announce once) | Heavy Beat, Deafening Beat, Answering Drum, Drumbeat |
| Silk Thread | Silkbrood (Swarm · Wood) | +1 Movement; the Copy is back beside its Statue with 1 HP · itself · as an enemy's skill would fell it · once a battle | **new rule:** a Copy that falls comes back | Taut Thread, Second Thread, Web Anchor |
| Silt Snap | Siltjaw (Aquatic · Earth) | 1 damage and a Block behind · the square ahead · at once · each use | extends: `wallin` (block square use battle) | Buried Alive, Buried |
| Skate Shock | Stormskate (Aquatic · Thunder) | damage and Power, runs on through everyone side by side · a line of 3 and who is joined to it, Statues too · announced · each use | **new rule:** goes on from who it struck | Stunning, Skimming |
| Slip Past | Bladelynx (Beast · Metal) | changes to the far side, pushes the other way 1 · the Copy ahead · at once · each use | **new rule:** moved off the straight line | Light Paws, Hamstring, Twin Claws |
| Slipstream | Cloudserpent (Scaled · Wind) | +1 AP · itself · once it has moved 2 squares by itself · this turn | extends: `slipstream` (ap self step turn) | Long, Sky Swimmer, Mist Body |
| Snuff Out | Wicklight (Spirit · Fire) | breaks off waiting attacks, its own Copy falls for it · every enemy on the Star around · at once · once a battle | **new rule:** the own Copy falls as the price | Relight, Smoke |
| Spark Thorns | Sparkthorn (Flora · Thunder) | 1 damage, jumps on to another · the first in a line of 2 and the nearest enemy Copy within 2 of it · at once · each use | **new rule:** goes on from who it struck | Forked*, Charged Thorns |
| Stag Rush | Windstag (Beast · Wind) | announced rush of 3, Movement pays before AP · the first in the way · announced · each use | extends: `leap` (run self act once + damage first act once), `strider` (cost self use once) | Free Run, Crowning Blow |
| Static Scales | Sparkadder (Scaled · Thunder) | takes the AP left · an enemy Copy whose skill at once strikes it · as it is struck · this turn | extends: `static` (steal enemy struck turn) | Numbing Scales, Deep Shock, Live Field, Live Wire |
| Still Mind | Thundermonk (Spirit · Thunder) | +10 Speed · itself · in the round after a turn without a step · that round | extends: `stillmind` (speed self rest round) | Empty Mind, Sudden Insight, Iron Body |
| Storm Front | Thunderroc (Winged · Thunder) | +1 AP · itself · in a turn before those of all enemy Copies · that turn | extends: `stormfront` (ap self begin turn) | Tail Storm, Storm Wings, Eye of the Storm |
| Strangle | Strangleroot (Flora · Wood) | 1 damage, cannot step · the square ahead · at once · its next turn | extends: `hold` (hold target use next) | Crushing Vines, Creeping |
| Struck Tree | Stormwillow (Flora · Thunder) | +1 HP; +1 AP a turn, 2 at most · itself · for each blow that took HP from it · for the battle | extends: `strucktree` (ap self struck battle) | Live Wood, Forked Crown, Grounded |
| Tail Whirl | Bladetail (Scaled · Metal) | a quarter turn round it, clockwise · every other Copy on the Ring · at once · each use | **new rule:** moved off the straight line | Full Swing, Dizzying Tail |
| Thunder Head | Thunderape (Beast · Thunder) | damage, Power, push 1; 1 AP less if it acts first in the round · a line of 2 · announced · each use | extends: `early` (cost self if once) | Rolling, Drumming Fury, Thick Skull |
| Tide Call | Tidestele (Stone · Water) | damage and Power; 1 size larger if it has not stepped · the 3 squares ahead · announced · each use | extends: `steady` (squares self rest once) | Wellspring, Sea Worn |
| Tiger Pounce | Ashtiger (Beast · Fire) | leaps 1 ahead · itself · just before its attack acts · always | extends: `tigerpounce` (leap self act once) | Far Spring, Over Their Heads, Fresh Prey |
| Tomb Cleave | Tombwarrior (Stone · Shadow) | damage and 2 Power for 3 AP · the square ahead · announced · each use | fits | Tomb Guard |
| Tomb Echo | Tombgate (Stone · Shadow) | 1 damage · the Ring around its Statue · at once · each use | extends: `gate` (origin self use once) | Open Tomb, Second Tomb |
| Torrent Claw | Riverclaw (Beast · Water) | 1 damage · the square ahead, if it was moved since its last turn · at once · each use | extends: `swept` (damage target if once) | Flooding, Fishing Paw, Riverborn |
| Trample | Grovegibbon (Beast · Wood) | announced rush of 3 through everyone · all in the way · announced · each use | extends: `leap` (run self act once + damage first act once) | Crushing, Deep Thicket, Bristles* |
| Tusk Charge | Cragboar (Beast · Earth) | announced rush of 4 · the first in the way · announced · each use | extends: `leap` (run self act once + damage first act once) | Overrunning Tusks |
| Uncoiling | Mosswyrm (Scaled · Wood) | +2 Movement · itself · after its attack has acted · this turn | extends: `uncoil` (steps self act battle) | Sudden, Root Coils, Spring Coil |
| Undertow | Mirefang (Scaled · Water) | 1 damage · every enemy Copy that stands on a Flow, anywhere · at once · each use | extends: `flood` (damage enemy use once) | Strong, Quagmire, Ambush |
| Unseen | Dreamtapir (Beast · Shadow) | its steps are free · itself · while no enemy Copy is within 3 · always | extends: `prowl` (steps self stand battle) | Deep Shadow, Ambush, Black Coat |
| Veil | Windwraith (Spirit · Wind) | no damage taken · its Copies · in round 1 · that round | extends: `veil` (cover self begin round) | Late, Gust Form, Howl |
| Void Gaze | Voidgazer (Void · —) | damage and Power, its side chooses the way only as it acts · a line of 2 · announced, all four ways are marked · each use | **new rule:** the way is chosen only as it acts | Unblinking, Event Horizon |
| Walking Roots | Rootpillar (Stone · Wood) | moves to a free square beside it · its own Statue · at once · once a battle | extends: `walk` (statue statue use once) | — |
| Water Slide | Moongibbon (Beast · Water) | +1 Movement; +1 Movement more · itself · always; each time a Flow carries it · this turn | extends: `slide` (steps self moved turn) | Long Slide, River Born, Slick Fur |
| Weightless | Mistray (Aquatic · Wind) | +1 Movement · itself · always · always | fits | Open Sky*, Glider*, Long Glide |
| Whirlpool | Wellshade (Spirit · Water) | lays Flows that run clockwise · the 8 squares around it, under Copies too · at once · for good | extends: `pool` (flow square use battle) | Calm Middle, Rapids, Second Well |
| Wind Sown | Galethistle (Flora · Wind) | its Statue calls a missing Copy onto a free square the attack took · its Statue · once its attack has acted · each time | extends: `sown` (copy statue act once) | Strong Seed, Many Seeds, Thistledown* |
| Wingbeat | Galewing (Winged · Wind) | damage and Power · 5 squares side by side in the row ahead · announced · each use | fits | Gliding, Downdraft, Homeward |

## 3. The Ideas Behind Them

| Idea | Skills | fits / extends / new rule | Which |
|---|---|---|---|
| Gains by situation (AP, steps, Speed, HP) | 19 | 0 / 19 / 0 | Carrion, Chorus, Deep Well, Dowry, First Breeze, Gale Glide, Last Ember, Mourning, Night Bloom, Water Slide, Overgrowth, Pearl Bed, Riptide, Slipstream, Still Mind, Storm Front, Struck Tree, Uncoiling, Unseen |
| An attack with a shape of its own | 13 | 13 / 0 / 0 | Ash Talons, Bamboo Spears, Blade Legs, Cinder Breath, Corner Blades, Dragon Bolt, Eruption, Hook, Mite Bite, Moon Ring, Razor Feathers, Tomb Cleave, Wingbeat |
| A blow or an attack on a condition | 12 | 0 / 11 / 1 | Anvil Blow, Cairn Fall, Cinder Cloud, Gale Snap, Heron Stab, Needle Storm, Night Claws, Pincer, Strangle, Thunder Head, Tide Call, Torrent Claw |
| Blocks and Flows | 10 | 1 / 7 / 2 | Boil Over, Gate Slam, Geyser, Gnaw, Lily Moat, Rock Burst, Rock Drop, Silt Snap, Undertow, Whirlpool |
| Moves its own Copy, or strikes far off | 9 | 0 / 9 / 0 | Bark Dive, Fire Spit, Grave Hop, Sail Spray, Sand Dive, Stag Rush, Tiger Pounce, Trample, Tusk Charge |
| Something as it announces | 6 | 1 / 5 / 0 | Abyssal Grasp, Constrict, Flutter, Heat Haze, Ink Arms, Shock Wave |
| Plain stats | 6 | 5 / 1 / 0 | Bear Strength, Bedrock, Gallop, Molten Core, Quick Seeds, Weightless |
| Goes out from elsewhere | 6 | 0 / 5 / 1 | Gnat Cloud, Kite String, Lance Run, Locust Cloud, Reed Maze, Tomb Echo |
| The attack travels on or bends | 5 | 0 / 0 / 5 | Ant Column, Cone Burst, River Run, Skate Shock, Spark Thorns |
| Moves others or its Statue | 5 | 1 / 2 / 2 | Bewitch, Moth Flight, Slip Past, Tail Whirl, Walking Roots |
| Protection | 5 | 0 / 5 / 0 | Boulder Shell, Bronze Plate, Iron Mane, Iron Scales, Veil |
| Waiting attacks | 5 | 0 / 1 / 4 | Echo, Hush, Leaf Omen, Ember Pyre, Void Gaze |
| Copies come, go or are swallowed | 4 | 0 / 2 / 2 | Beetle Gnaw, Kelp Swallow, Silk Thread, Wind Sown |
| A second place for the attack | 3 | 0 / 0 / 3 | Ball Lightning, Blinding Flash, Fairy Ring |
| Answers what an enemy does | 3 | 0 / 3 / 0 | Lure Light, Impale, Static Scales |
| The own Copy falls as the price | 2 | 0 / 0 / 2 | Ash Burst, Snuff Out |

**What can grow without a new rule:** the large groups do. Gains by situation, conditions, protection, things that happen as an attack is announced, and attacks from the Statue or from other Copies are all “extends” or “fits”, but for Pincer and Kite String. They follow one pattern each, so a few general words could replace many single ones:

| Instead of | One pattern | Opens |
|---|---|---|
| 19 passives with a word each | gain X (AP, steps, Speed, HP) · itself · **if** (place, HP, round, moved, rested) | the whole group of gains |
| 7 words for “1 damage if …” | damage · target · **if** (wall behind it, far away, was moved, attack waiting, hurt) | the Strikes on a condition |
| 6 words for “as it announces” | push, pull, hold or steal · enemies in its squares or beside it · **as announced** | the group of announcing |
| 6 words for origins | the squares go out from **the Statue, every own Copy, or both** | the group “from elsewhere” |

This is a proposal for building, not a rule: the building blocks exist, only the code names every combination singly.

### What would need a new battle rule

Each is a proposal for a single decision of the user. Ranked by what it opens against what it costs in clearness; the ranking is a judgement, not a measurement.

| # | The rule in one sentence | Skills it opens | What it costs |
|---|---|---|---|
| 1 | **An attack may go on from who it struck to another body near it.** | Skate Shock, Spark Thorns; upgrades of both and of Dragon Bolt. **Sparkflies of the test set has it already** (Leaping Spark Dance) | The end of the attack depends on where others stand; the board must draw the way. Clearest as “everyone side by side” |
| 2 | **The own Copy may fall as the price of a skill.** | Ash Burst, Snuff Out; Split is a near relative | Little: one line on the card. It costs 1 Power of the Statue, which at 2 Power is half of it |
| 3 | **The squares may be the line between two own bodies.** | Kite String | Little: a straight line everybody sees. Only one skill today, but a plan for teams and Statues |
| 4 | **Terrain in its squares changes an attack.** | Cone Burst, River Run, Rock Burst. **The Water mark has one case already** (a run that a Flow bends) | One rule for Blocks and one for Flows; attacks must be read together with the ground |
| 5 | **An announced attack may have a light mark on a second place.** | Ball Lightning, Blinding Flash, Fairy Ring | Two places to watch for each attack; with three monsters a side the board fills quickly |
| 6 | **A Copy may be moved round its user or past it.** | Tail Whirl, Slip Past | The only moves off the straight line; hard to picture before use |
| 7 | **A Copy may be off the board for a time,** or comes back once instead of falling. | Kelp Swallow, Silk Thread. **Reedtoad of the test set swallows by an upgrade** | Many follow-up questions: does it protect its Statue, where does it return, what of its attack |
| 8 | **A Block may be used up for something.** | Gnaw | Little, but one skill only |

**Better left out,** one or two skills for a rule that makes the announcement less reliable:

- **An attack acts again or out of its turn** (Echo, Ember Pyre), **stays on its squares** (Leaf Omen), or **chooses its way only as it acts** (Void Gaze). The battle lives on announced attacks that can be read and answered.
- **Damage counted from the HP of the target** (Pincer, Vise), **Movement in place of HP** (the upgrade Spread Skin), **squares that begin behind the first body** (Ant Column).
- **Spiked Shell** (who fells it falls too) is used by Thornback of the test set and by three old species; it needs the same single decision.
- **Aloft** is no new rule but four known things in one word. Seven old species have it; a later species should get one of the four.

**What the battle rules say today:** [battle.md §5](../battle/battle.md#5-skills) already names giving up, the quarter turn, going past a Copy and taking over an attack, and §2 a swallowed Copy. They are rules of the battle but no building blocks of the kit. If numbers 2, 6 and 7 are declined, those sentences have to go too.

**Decided before** ([decisions.md](../decisions.md)):

- **Enemy Statues are not moved,** for now (2027-01-01). No old skill does it, and none is proposed.
- **Felling an own Copy for an effect, effects as a Copy falls, and the Statue as the place a skill goes out from** were wanted by the user (2026-12-26). That speaks for number 2 and for the group “from elsewhere”.
- **No traps and no lasting effects on squares** (2026-12-26): “too much on the board”. That speaks against number 5.
- **Breaking off an attack is rare** (2026-12-26): only few own things and the tamer.
- **Light mark, Turn, Hold, AP and Call** belong to single monsters, not to pools (2026-12-31).

## 4. Worth Having Again

For own things of later species. A draft, chosen for a clear line and a decision on the board, not for strength. “Belongs to” is the reason it fits that pair, not an assignment.

**Without a new rule:**

| Idea from | Why |
|---|---|
| **Undertow** | 1 damage to every enemy on a Flow, anywhere: gives the Flows of a whole team a purpose |
| **Abyssal Grasp, Ink Arms** | pulls enemies as it announces: brings them into its own squares, and they see it |
| **Shock Wave** | the opposite: pushes neighbours away as it announces, so that it is harder to answer |
| **Gate Slam** | push and Block in one: closes a way, a strong picture, two known parts |
| **Anvil Blow** | damage only if the target stands against something: makes edge and Blocks matter for everyone |
| **Torrent Claw** | damage only to who was moved: asks for a partner that pushes or pulls |
| **Night Claws** | hurts who is busy with another attack: rewards coming from the side |
| **Tomb Echo** | strikes around its Statue: the Statue as a place to fight from, wanted by the user |
| **Locust Cloud** | goes out from every own Copy: one attack that grows with the team |
| **Sand Dive** | changes places with any Block: the Blocks become doors |
| **Tiger Pounce** | leaps just before its attack acts: a known attack with a small, visible twist |
| **Impale** | its waiting attack (with the barbs of Metal) hurts who steps out: staying and leaving both cost something |
| **Bewitch** | who it changes places with cannot step: one line, belongs to the swap of Spirit |
| **Wind Sown** | calls a missing Copy onto a square its attack took: attack and position in one |
| **Deep Well** | keeps AP for the next turn: a turn of waiting becomes a plan |
| **Static Scales** | who strikes it at once loses the AP left: the order of skills in a turn matters |

**Only with a decision from §3:** Skate Shock (number 1), Ash Burst (number 2), Kite String (number 3).

**Not worth keeping as own things:** Bedrock, Gallop, Molten Core, Weightless and Quick Seeds are a plain number, which body knots give as well. The 13 attacks that are only a shape are easy to bring back at any time, as shapes are no part of the kit.

**The exceptions of the kit:** 25 of the 31 go with the old species. **Six stay,** because something that remains uses them:

| Exception | Who keeps it |
|---|---|
| `split` | Swarm (card) |
| `usurp` | Void (card); Voidgazer is the only species of the Void and not in the test set |
| `ride` | the Water mark |
| `chain` | Sparkflies, an upgrade |
| `swallow` (the word, not the kind) | Reedtoad, an upgrade through Tongue Snap |
| `sting` | Thornback, a mastery |

## 5. What to Delete

State of `21212948`. Tests and saves were being changed by another agent while this was written: search for each name again before deleting.

### Files

113 files in `godot/progression/data/skills/`: `abyssalgrasp`, `antcolumn`, `anvilblow`, `ashburst`, `ashtalons`, `balllightning`, `bamboospears`, `barkdive`, `bearstrength`, `bedrock`, `beetlegnaw`, `bewitch`, `bladelegs`, `blindingflash`, `boilover`, `bouldershell`, `bronzeplate`, `cairnfall`, `carrion`, `chorus`, `cinderbreath`, `cindercloud`, `coneburst`, `constrict`, `cornerblades`, `deepwell`, `dowry`, `dragonbolt`, `echo`, `eruption`, `fairyring`, `firespit`, `firstbreeze`, `flutter`, `galesnap`, `gallop`, `gateslam`, `geyser`, `gnatcloud`, `gnaw`, `gravehop`, `heathaze`, `heronstab`, `hook`, `hush`, `inkarms`, `ironmane`, `ironscales`, `kelpswallow`, `kiteglide`, `kitestring`, `lancerun`, `lastember`, `leafomen`, `lilymoat`, `locustcloud`, `lurelight`, `mitebite`, `moltencore`, `moonring`, `mothflight`, `mothpyre`, `mourning`, `needlestorm`, `nightbloom`, `nightclaws`, `otterslide`, `overgrowth`, `pearlbed`, `pincer`, `quickseeds`, `razorfeathers`, `reedmaze`, `riptide`, `riverrun`, `rockburst`, `rockdrop`, `sailspray`, `sanddive`, `shockwave`, `shrikeimpale`, `silkthread`, `siltsnap`, `skateshock`, `slippast`, `slipstream`, `snuffout`, `sparkthorns`, `stagrush`, `staticscales`, `stillmind`, `stormfront`, `strangle`, `strucktree`, `tailwhirl`, `thunderhead`, `tidecall`, `tigerpounce`, `tombcleave`, `tombecho`, `torrentclaw`, `trample`, `tuskcharge`, `uncoiling`, `undertow`, `unseen`, `veil`, `voidgaze`, `walkingroots`, `weightless`, `whirlpool`, `windsown`, `wingbeat`.

**The species stay** (`data/monsters/`), but lose `signature` and their own `masteries`.

### What must learn to live without an own thing

Today every species must have an own skill and two masteries. Without this step every old species crashes, in the inner world as well:

| Where | What assumes it |
|---|---|
| `nx_content.gd` | `own_card`, `own_nodes`, `body_bonus`, `_ensure` (list of blows), `problems` (own skill, two masteries, no own skill twice) |
| `nx_build.gd`, `drawn_tree.gd` | the own skill and its stats; **the mastery knot always begins with the own mastery**; upgrade knots count the own card; the Void takes its second mastery from its own |
| `nx_kit.gd`, `nx_category.gd` | `used` and the list of owners go through `signature` |
| Screens | `growth_card.gd`, `nx_setup_screen.gd`, `nx_overview.gd`, `skill_kit.gd`, `skill_kit_screen.gd` |
| Tools | `playstyle.gd`, `tree_trial.gd` |

**Still to be chosen (not defined):** what fills the place of the own mastery in the mastery knot of a species without one.

### Words of the kit that only old species use

Delete each in `nx_kit.gd`, `battle_terms.gd` (texts), `nx_category.gd` and `card_lines.gd` (where they have a line), and in `nx_battle.gd` and `nx_ai.gd`.

- **Exceptions (25):** `chainall` (ALSO), `column` (ALSO), `conduct` (ALSO), `halve` (ALSO), `late` (ALSO), `river` (ALSO), `shrapnel` (ALSO), `vise` (ALSO), `blast` (KINDS), `cord` (KINDS), `gnaw` (KINDS), `rockburst` (KINDS), `slip` (KINDS), `snuff` (KINDS), `swallow` (KINDS), `whirl` (KINDS), `aloft` (TRAITS), `ball` (TRAITS), `blind` (TRAITS), `echo` (TRAITS), `echo2` (TRAITS), `fairyring` (TRAITS), `paperkite` (TRAITS), `pyre` (TRAITS), `thread` (TRAITS). `EXCEPTIONS` in `test_kit.gd` goes from 31 to 6.
- **Kinds (without the exceptions):** `breakoff`, `burrow`, `flood`, `gate`, `jump`, `leap`, `pool`, `walk`.
- **Besides (ALSO):** `afterstep`, `bigger`, `both`, `breed`, `breednow`, `carries`, `closed`, `cloud`, `cloud2`, `crossed`, `distant`, `early`, `embers`, `flowon`, `fury`, `gate`, `gate2`, `gather`, `geyser`, `giant`, `hasten`, `hold`, `home`, `homeward`, `host`, `lob`, `lobany`, `mire`, `moat`, `omen`, `onward`, `patient`, `pincer`, `reel`, `reverse`, `rubble`, `runs`, `sail`, `sap`, `slow`, `steady`, `strider`, `swept`, `switch`, `twin`, `undertow`, `unseen`, `wallall`, `wallin`.
- **Passives (TRAITS):** `ambush`, `ashes`, `ballpush`, `ballward`, `bearstand`, `bewitch`, `blindall`, `blindslow`, `bloodup`, `bouldered`, `boulderskin`, `braced`, `burstout`, `carrion`, `carrion2`, `carrionfeast`, `choir`, `chorus`, `clamshut`, `deepwell`, `digest`, `dizzy`, `dowry`, `drown`, `earlydusk`, `echowide`, `emberlarge`, `emberspeed`, `fairyring2`, `farfork`, `feast`, `firststep`, `firststep2`, `flowfed`, `flowspeed`, `flutter`, `flutter2`, `gatepin`, `glide`, `gnawap`, `grasp`, `grasp3`, `graspap`, `grasphold`, `greatbear`, `halfturn`, `hamstring`, `haze`, `hazegain`, `hazewide`, `heavy`, `idlemoss`, `impale`, `impalehold`, `insight`, `ironmane`, `ironskin`, `jaws`, `juggernaut`, `larder`, `lastember`, `longsleep`, `longslide`, `longveil`, `manehold`, `mistbody`, `mound`, `mournall`, `mourning`, `nightbloom`, `nightdrift`, `oldidol`, `oldmoss`, `onrush`, `overgrown`, `pearl`, `pearl2`, `petalveil`, `planted`, `plate`, `plateshare`, `pride`, `prowl`, `prowlnear`, `pyrewide`, `quicksand`, `rapids`, `raptor`, `relentless`, `relight`, `reserve`, `ringhold`, `ringing`, `riptide`, `riptide2`, `riverborn`, `sandward`, `sharedwell`, `shock`, `shock2`, `shockslow`, `shockstatue`, `slickfur`, `slide`, `slipstep`, `slipstream`, `slipstream2`, `snap`, `snapslow`, `snapwide`, `sown`, `sownall`, `sownap`, `static`, `staticdeep`, `staticslow`, `staticwide`, `stillguard`, `stillmind`, `stormeye`, `stormfront`, `stormwing`, `stride`, `strongback`, `strucklarge`, `struckspeed`, `strucktree`, `stubborn`, `supple`, `tailfeathers`, `thread2`, `threadap`, `threadhold`, `tigerpounce`, `tigerpounce2`, `tigerpouncefree`, `tigerpounceover`, `twopools`, `uncoil`, `uncoilap`, `uncoilpush`, `undying`, `veil`, `veilcall`, `wake`, `wellhp`, `witchsteal`, `witchstep`, `witchturn`.
- **Effects:** `statue_moves`, `hits` as an upgrade.

**Building blocks that lose their last user:** what: none; on whom: none; when: `end`, `health`, `moved`; how long: none. The kit test fails for an unused building block, so they have to go or be kept on purpose.

**Same name, but needed:**

| Name | Delete | Keep |
|---|---|---|
| `bigger`, `gather` | the word of own things (ALSO) | the word of the marks |
| `hold` | ALSO | the kind (Thornback) |
| `swallow` | the kind | ALSO (Tongue Snap), with everything that brings a swallowed Copy back |
| `glide` | the passive | ALSO (Hollowmask) |
| `heavy` | the passive | the mark word (heavy Surge) |
| `trample`, `overgrowth` | the skill files | the passives (Rootcrag, Razorgrass) |
| `hits` | the upgrade effect | the field of the card: the Power an attack takes |

### Code in `nx_battle.gd`

- **Whole functions used by old words alone** (a search for the words, not a run; look at the callers): `_forks`, `_pincer`, `_echo`, `_last_flame`, `_caught_by_thread`, `_digest`, `_ring_light`, `_ring_struck`, `_snap`, `_cut_leaving`, `_after_cut`, `_after_flow`, `_swept`, `_leap_square`, `_whirl`, `_trick_struck`, `_body_warded`, `_body_hurt`, `_body_fell`, `_body_flowed`, `_body_ran`, `_body_moved_foe`, `_body_stepped`, `_body_attacked`.
- **Shared functions, only some branches go:** `_apply_skill`, `_trick`, `_also`, `_also_struck`, `_hunts_after`, `_hunted`, `_own_area`, `_board_area`, `_own_picks`, `_own_begins`, `_trick_announced`, `_trick_acted`, `_body_announces` (keep Heavy Hearth and the passives of pools), `_body_begins`, `_body_ended`, `_body_round`, `_body_called`, `_body_loss`, `_body_holds`, `place_ap`, `_step_free`, `cost_of`, `widened`, `origin`.
- **`nx_ai.gd`:** the lists of kinds (`BITES` and others) and the values of old kinds.

### Tests

| File | What happens to it |
|---|---|
| `test_own_copies.gd` | goes; move first what it checks for Tongue Snap (`test_what_it_leaves_and_where_it_goes`), Razorgrass (`test_what_the_user_has_done_or_pays`) and Sparkflies and Thornback (`test_four_strikes_at_once_…`) |
| `test_own_statues.gd` | goes whole |
| `test_own_trick.gd` | goes; keep Toll in `test_the_cards_that_move_others` |
| `test_own_body.gd` | nearly all goes; keep what holds for the test set: Trample (`test_a_step_pushes_on_…`), Heavy Hearth (`test_what_grows_…`), `test_who_takes_no_damage_can_always_be_moved`, and the masteries of the test set in the two `test_masteries_…` |
| `test_battle.gd` | goes: `…_own_skills_of_the_first_eight_pairs`, `…_that_leave_something_behind…`, `…_that_slow_hasten…`, `…_early_own_skill…`, `…_void_gaze…`, `…_ember_wings…`, `…_light_mark_on_a_second_square…`, `…_first_own_skills_that_strike_at_once`, `…_that_are_tricks`. Change: the swallowed Copy (use Tongue Snap), `…_own_skill_does_one_thing_besides…`, `…_two_monsters_for_every_pair_and_no_own_skill_twice`, `…_every_skill_can_be_used…`, the passives of Kins, Ashes, `…_lengthen_what_a_kin_does`, `…_upgrades_of_the_strikes` |
| `test_marks.gd` | `test_impale_and_bewitch_…` and `test_wandering_pearl_…` go |
| `test_strikes.gd` | `…_only_the_card_of_a_strike_raises…` and `…_takes_the_power_on_its_card` need other examples |
| `test_own_things.gd` | stays; its helper `_field` uses Mite Bite and needs another card |
| `shapes.gd` (helper) | builds attacks with old words; remove those |
| `test_kit.gd`, `test_drawn_tree.gd`, `test_growth.gd`, `test_attacks.gd`, `test_card_lines.gd`, `test_learning_card.gd`, `test_skill_kit.gd`, `test_ai.gd` | stay; several go through the own thing of every species and need the case “none” |
| `test_inner_world.gd` | stays; old species only as residents |

### What must stay

- **Skills:** the 16 own things, the 5 basic skills, Tongue Snap, and the pool cards: High Tide, Mirror Walk, Split, Heartwood, Quills, Rivulet, Stasis, Tailwind, Take Root, Usurp, Wall.
- **Tamer skills** have a folder and kinds of their own and need no old own thing.
- **Kinds still used:** `strike`, `surge`, `dash`, `shot`, `turn`, `toll`, `flight`, `nourish`, `hold`, and those of basic skills and pool cards.

### Uncertain

- **Shapes:** only old own things name Legs, Hook, Circle, Claws, Feelers, Long Broadside, Zigzag, Long Zigzag, Moon, Plus, Ray, Span and Spot. Circle and Plus are also read directly by the code. **Fence, Deep Fence and Halo look unused but are not:** a widened Pull takes them. Hammer, Wings and Broadside: nobody has them today.
- **The kind `leap`** (announced rush) has no user left, but stands beside `surge` in about 20 places. The leap of Dustvulture is another word (`stoop`).
- **`statue_moves`:** with Wandering Pearl nobody moves a Statue this way; the masteries of Stone and Aquatic use words of their own. `test_ghosts.gd` and `test_battle.gd` still set the field.
- **Voidgazer:** keeps the Void pool alive. Without Void Gaze it has nothing of its own left, and the Void has no masteries in its pool.
- **Documents:** [battle.md §5](../battle/battle.md#5-skills) names kinds that nobody will have any more; [monsters.md](../battle/monsters.md), `godot/README.md`, T113, T130 and T131 speak of 129 own things.
