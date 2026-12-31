# T127 · How a Monster Learns

**Decided:** the drawn tree for every monster, the only growth system; no other one before it is played; growth never adds a rule to the battle; a test set of 16; one theme for each Kin and Element; 12 knots with stats against stats, a trial; shut entries for the home; no slots and no storage, a trial; the Statue trait as an entry of a passive knot ([decisions.md](../../../decisions.md)).
**Built/Measured:** [the tree](../../../battle/monsters.md#6-growth) with pools of three Kin and two Element skills, for all 129 species; Minors, Majors, trainings, slots and storage are gone from the code; Random Battle draws the 16, each with two ways written down; `sim.gd` forces and bans entries of the tree (`take=`, `ban=`). Neither played nor measured, no screen seen in a window; S089 covers earlier builds.
**Prerequisites:** none.
**Sources:** [monsters.md §4, §6, §7, §9](../../../battle/monsters.md#4-pools-and-shapes), [inner_world.md §5](../../../inner_world/inner_world.md#growing-at-home), S086, S089, T109, T120, T123.

**Pools and themes (decided for the trial)**

- Four skills per Kin and four per Element.
- Kin shapes positioning. Beast runs and pursues, Winged leaps, Stone pushes, Scaled holds, Aquatic pulls, Spirit swaps places, Flora acts from its Statue, Swarm cooperates with allied Copies to surround enemies.
- Each Element is visible in the starting announced attack. Fire covers area, Metal punishes entry, Water directs Flow, Wood protects allies by position, Wind reaches distant squares, Thunder changes turn order through Speed, Earth blocks paths with Blocks, Shadow alters waiting attacks. Element skills and upgrades develop that threat.
- The signature distinguishes the two species of a pair. Check whether each suggests a different opening.

## For the user to decide

1. **What the home gives a tree besides the ⌂ entries.** With slots and trainings gone, the Training Ground, the Lotus Pool and very good feng shui give a monster nothing. Draft: decide it after the tree is played; then very good feng shui takes both ordinary upgrades once, at Core or Immortal.
2. **The order of the next work.** Draft: play the 16 with the pools as they are, then complete the pools, so that content does not come before the proof.

Open: whether an entry can be drawn anew in the overworld; whether a start with both attacks is too much for a first battle.

## To confirm (chosen without the user)

**The eight new monsters of the test set,** each Kin and Element once more in a new pair:

| Monster | Kin, Element | Own skill |
|---|---|---|
| Galehound | Beast, Wind | Gale Wake, a trick |
| Dustvulture | Winged, Earth | Dust Dive, announced |
| Kilnguard | Stone, Fire | Banked Heat, a body |
| Razorgrass | Flora, Metal | Grass Blades, at once |
| Thornback | Scaled, Wood | Thorn Strike, at once |
| Leechtide | Swarm, Water | Nourish, a trick |
| Hollowmask | Spirit, Shadow | Stolen Mask, announced |
| Thundereel | Aquatic, Thunder | Discharge, at once |

**The ways of the test set** (the first hunts Copies, the second hits Statues): Thornback Coiling Thorns, Hedge; Leechtide Brood Tide, Spring Tide; Hollowmask Haunting, Masquerade; Thundereel Live Wire, Slow Thunder. Most hunters want AP first and stay at 1 Power, so one fallen Copy fells their Statue. Open: whether hunters should want Power more.

Trial defaults: the last choice can be undone for testing. A home key is independent of the source of the alternative. Losing the home leaves learned choices in place. Presets prefer fitting entries from the individual draw. Nine species have no ⌂ entry in Qi Gathering, for want of entries. Monster ranks 3, 6, 9, 12 match tamer ranks 3, 7, 11, 15. Decorations no longer steer hatching. The setup sets neither talent nor foreign entries.

Pool review (draft, before implementation). The foreign pool consists of signatures. Borrow ideas from Slip Past, Moth Flight, Whirlpool, Lily Moat, Gate Slam and Hush while keeping the originals distinct.

- Move Pounce to Winged, Ram to Beast, Gust to Stone, Snare to Scaled, Mist Way to Water, Shed to Earth and Bloom to Fire. Make Swoop leap and Thrash act from the Statue. Keep Jostle and Regroup, replace Split in the pool and review Brood.
- Give Lash spatial protection and Thunderstrike a next-round Speed effect. Adapt Stand and Stone Skin for allies (Wood, see Shared Plate). Tie Temper to entry, Ebb to Flow and Tailwind to distance. Replace Burn Out, Gather and Pilfer.
- Rework upgrades by theme. Review Wet Trail for Water, Heavy Paws and Pressing Swarm for Stone, Clinging Roots for Scaled, Turning Gaze for Shadow, Walling Stone for Earth, Tailwind Feathers and Numbing Scales for Thunder. Check the target attack before moving any upgrade.

## Waiting for the user's battles

About ten, half at rank 3 and half at rank 12: is the whole tree read at a glance; is each choice a decision; do two trees, and the two ways, of one species play differently?

## To do

- **Gliding Wind does nothing:** `nx_battle.gd` counts only the free steps of Ebb for an attack of the Element and passes over `afterstep`. It touches every Wind monster (Galehound and Bellwarden in the test set).
- **Entries without effect:** Wind-Sown of Seedspinner; Long Whip and Wide Roots of Flora both make the line 3 long, so the second is lost.
- A step of a body knot can be lost to the most a stat can be, when the body or an upgrade gives it too: look at it once played.
- Upgrades no monster is offered (76) and the shared skill Leech Tide, which no pool holds, stay in the data: use them when the pools are completed, else delete them.
- Gaps to look at with the themes: Statue and Copies only in Swarm and Void; Protection in none of Aquatic, Beast, Flora, Winged, Water, Wind; Tempo in none of Shadow, Water, Wind; Terrain only in Aquatic, Spirit, Earth, Water.

**Done when:** the tree is played with the test set, and system, numbers and themes stand in monsters.md.
