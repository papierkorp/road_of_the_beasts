# T78 · Weak and Missing Clips of Models

**Decided:** every fault is mended in the model file ([T79](T79-motion-baked-into-the-models.md)), with Blender; the clip names stay the standard ones.
**Prerequisites:** —
**Sources:** audit of the 24 models (rotation of every bone against the first key, in degrees)

## To do

| Model | Fault | Way out |
|---|---|---|
| driftwisp | no `Walk` clip; the code bobs it | new `Walk` (it hangs now, T75): a glide |
| windwraith | `Walk` moves only the tail, 11° | a glide: body leans, robe and tail stream |
| bladesoul | `Walk` moves arms (19°), no legs | glide or a new `Walk` |
| abysskraken, gravecrawler, ashbloom | `Walk` 8 to 11° | stronger wave; gravecrawler: riders of their own |
| nightcoil | no `Death` clip (the code topples it) | new `Death` |
| thornback | not audited | audit |

- Done in T79: nightcoil `Walk` and `Idle`, duskbat and bloomwing (`Walk` as flight), the lift of the fliers.
- Attack and announcing are T76 and T77.

**Done when:** every model has a `Walk` that reads as its way of moving, judged by the user.
