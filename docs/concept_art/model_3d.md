# A Monster as a 3D Model: Trial

Step by step from a prompt to a rigged, animated model, with the **Reedtoad** as the example. Tools: SeaArt for the picture, Tripo for model, rig and animation.

**Status: trial, draft.** The look in the game is ink on paper with the paper figure ([godot/README.md](../../godot/README.md#look-ink-on-paper)); this file serves one test of whether a 3D model can replace it for the battle and the overworld. The game shows a model with its clips ([godot/README.md](../../godot/README.md#look-ink-on-paper)); the Reedtoad is the first. The names of buttons and settings in SeaArt and Tripo are not checked against the tools and may differ.

## What Changes Against the Paper Figure

A picture for a 3D model is built for the generator of the model, not for the eye:

- **One view, one monster:** no second view in the same picture.
- **A calm pose:** standing at rest, all limbs visible and apart from the body, mouth closed. What hides behind the body is guessed by the generator.
- **Thick shapes:** thin things (single reed blades, whiskers, a tongue, loose hair) become lumps or holes. Few and chunky instead.
- **The style of the trial is not the ink look:** a dark, realistic creature painting with strong colour accents, which the user preferred among generated examples for this trial. The picture becomes the texture of the model, so clear forms and real surfaces carry over best. The look of the game ([README.md](README.md#the-look-of-the-monsters)) is unchanged.
- **Even light, a grey ground:** shadows in the picture are baked into the texture, and a dark creature on a dark ground cannot be cut out; the dark mood comes from the light in the game.
- **Nothing around the figure:** water, mist and ground become part of the model.

## Step 1 · The Picture (SeaArt)

A model that follows long prompts well; square, 1024x1024. Generate four to eight and pick. The prompt of every monster is in [monsters.md](monsters.md); that of the Reedtoad is the one tried here.

Negative prompt, if the model takes one:

```text
two monsters, several views, turnaround sheet, tongue out, open mouth, cropped, water, mist, cast shadow, background scenery, text, watermark, dark background, cute, chibi, cartoon, flat colours, sticker
```

**Pick the picture** in which:

- all four legs are whole and none merges with the body or with another leg;
- the reeds and leaves form one dense clump attached to the back, with as few single thin blades standing far out as possible;
- nothing is cut off and the ground is empty;
- the mouth is closed and the tongue hidden.

### Optional: More Views

Tripo can build from several views (front, left, back, right), which makes the back of the model less of a guess. Give SeaArt the chosen picture as reference and run this once per view, with the view replaced:

```text
The same monster as in the reference image, in the same pose, the same proportions, colours and markings. View: the whole body seen exactly from behind, at eye level, centred, nothing cropped. The same realistic painting style, the same soft even light. Background: one flat neutral mid-grey, no shadow. No text, no frame, no watermark.
```

Views: `exactly from the front`, `exactly from the left side`, `exactly from behind`. Use them only if all show the same monster; one good picture beats three that disagree.

## Step 2 · The Model (Tripo, Image to 3D)

1. Upload the chosen picture (or the views).
2. Newest model version; texture on, high quality.
3. If a low-poly or “smart mesh” mode is offered, take it; otherwise generate normally and reduce in step 3.
4. Generate, then turn the model on all sides.

**Keep the model** if:

- it has four separate legs, with a gap between each leg and the belly;
- the back is plausible: reeds and leaves are solid shapes, no holes, no second face;
- the texture is clean on the back and under the belly, without smeared patches;
- the body is not flat like a relief.

Otherwise generate again, or go back to step 1 with a clearer picture. Two or three tries are normal.

## Step 3 · The Mesh for the Game (Tripo, Retopology)

- **Output:** quads.
- **Target:** about 8 000 faces (working value: the figure is small on the board).
- **Texture:** 1024 or 2048, baked from the full model if the tool offers it.

Check afterwards that the outline has not collapsed: legs, warts and reeds still read.

## Step 4 · Rig and Animation (Tripo)

1. Start the rigging on the reduced model; type **quadruped** (the rigger for creatures, not the one for humanoids).
2. Look at the skeleton: a spine from hip to head, four legs each with their own bones, no bone inside the reeds needed.
3. Apply the preset animations the list offers for this type. Wanted for the game:

| Use in the game | Wanted |
|---|---|
| Standing on a square | idle, looping |
| A step | walk or hop, looping |
| A skill | one attack |
| Taking damage | hit |
| Falling | death or fall |

4. Play each and watch for the usual faults: the belly stretching with a leg, feet sinking through the ground, the reeds bending with the spine.

What the list lacks is moved by the game in code (a hop, a tilt, a stretch), as with the paper figure. **If the rig fails,** export the model without it: the game can move a rigid figure the same way.

## Step 5 · Export

- **Format:** GLB, with skeleton, all animations and the texture embedded.
- **File:** `godot/look/figures/monsters/reedtoad.glb` (the species id, as with `<species id>_paper.png`).

Godot imports GLB directly. The game plays the clips by name: `Idle`, `Walk` or `Hop`, `Attack`, `Hit`, `Death`; the model needs the bones `head` and `hips` to be turned the right way.

**A fault of the export:** the files of the Reedtoad, the Riverclaw, the Mossback, the Ashbloom, the Emberfang, the Abysskraken, the Magmascale, the Windwraith, the Bloomwing, the Nightcoil, the Leechtide and the Bladesoul held the rotations of every clip as 16-bit whole numbers but declared them as floating point, so every program read nonsense (the model tips over, or nothing is seen). They were repaired by hand: each rotation divided by 32767 and written as floating point (a key holds four such numbers, in the first half of its place or packed without gaps). In the files of the Bloomwing, the Nightcoil, the Leechtide and the Bladesoul the four numbers of a key lie in the first half of its 16 bytes; a key that does not come out normalized takes the value of the key before it. Every export is to be checked for it: the import of Godot reports quaternions that are not normalized. The file of the Mossback also named its clips in lower case and its hip bone `pelvis`; both were renamed to what the game reads. The `Walk` of the Windwraith moved its hips one unit forward over the clip; the game plays `Walk` in place, so the forward travel was taken out of that track.

**Facing.** The facing is wrong in many exports: check it for every new model, before anything else, by reading the rest positions of `hips`, `head` and a front foot in model space (the front has to lie toward +z). Seen in the game it shows as a model that turns its side or its face to the camera, or seems to look down, when it is sent to the right. Every export turns the whole model by 90° about the vertical axis in its first node (`node_0`). The game turns a model with the bones `head` and `hips` by their direction, which cancels it. An upright model without them (the Bloomwing, the Nightcoil) is not turned and shows its side: set the rotation of `node_0` to nothing, so that it faces +z. The same holds for an upright model whose `head` lies straight above `hips` (the Bladesoul). If the rigger names a bone `head` that does not lie toward the front of the picture (the Leechtide: the front middle neck, while the mouths point a quarter to the side of it), the game turns the model wrong; give the name `head` to a bone straight above `hips` instead, so that the model counts as upright and keeps the turn of `node_0`.

**The material.** Every model is shown matt (metallic 0). An export with a metallic-roughness texture and no metallic factor counts as full metal and shows nearly black without surroundings to reflect (the Bladesoul): set metallic to 0 and roughness to about 0.85, and drop that texture.

**The skin.** The weights of a rig can be wrong though the clips are right. Check before the clips are judged: count the vertices per bone. A chain of bones (the body and the tail of a snake) that holds no vertices, or a bone that holds most of them, makes the body hang on one bone and the head or the body distort when other bones move. The rigger may also leave bones of the chain out of the skin altogether; the bones then have to be added to the skin with their inverse bind matrices, and each vertex given to the two nearest bones along the chain. A further fault: where the texture has a seam, a point of the surface exists twice, and the two copies may hang on different bones; in a clip the seam opens and parts seem to float (the mouths of the Leechtide hung on `hips`). A copy far from the bone it hangs on takes the weights of its other copy, or of its neighbours on the surface; copies of two different necks that touch stay apart. A piece of its own (the forearm, hand and blade of the Bladesoul) may hold a few points on a bone of the body (its thumb hung on `hips`); every point of such a piece goes to the bone that holds most of it. The rigger may also hang `head` on `hips` beside the spine instead of on the spine; a clip that turns the spine then leaves the head and what hangs on it behind (the Bladesoul's helm and the tops of its shoulders in `Attack`): `head` goes under the spine, its translation taken relative to it. Hard borders tear as well: the Cragboar's head hung fully on `head` beside points fully on `neck`, and its hooves and lower legs held weight on `spine` and `neck`, so `Attack` and `Walk` tore open. Its legs below the belly were given to their own chain by height (upper, lower, foot, blended at the joints), the front of the head with the tusks fully to `head`, and the rest smoothed over the surface. Before the clips, the skeleton has to be checked as well: Tripo's chat put the legs, `hips` and the pivot of the head in the wrong places more than once.

## Step 6 · What to Judge

With the file in place the game shows the model: in a battle wherever the species fights (or set by hand in “Show Board”), and in the small overworld, where the models come first and the paper figures after them. Then judge:

- **Look:** does the dark, realistic figure please in the battle and in the overworld, and does it sit on the board laid as dark stone?
- **Readability:** is the facing clear at the size of a square?
- **Movement:** do the presets fit a toad, or does it move like a dog?
- **Effort:** minutes and tries for this one monster, times 64.

A second monster with a hard shape (a Swarm, a Spirit or a Flora) shows where the route breaks.
