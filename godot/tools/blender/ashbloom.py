"""ashbloom: a flower on a stem of roots. Its Walk moved the vines by 8° at most: on top of it the stem rocks from side
to side twice a clip (a step each), the bloom nods and leans against it, and the vines swing by turns, as arms.
blender -b --python tools/blender/ashbloom.py -- <original.glb> <out.glb>
Attack: the style of attacks.py."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import attacks
import motion

ROCK, NOD, VINE = 11.0, 8.0, 24.0           # degrees
VINES = ["vine_01", "vine_02", "vine_03", "vine_04"]

src, dst = motion.args()
arm = motion.load(src)
ahead, tip = motion.forward(arm), motion.lean_axis(arm)
walk = bpy.data.actions["Walk"]
names = ["spine_01", "spine_02", "head"] + [v + s for v in VINES for s in (".L", ".R")]
base, f0, f1 = motion.sample(arm, walk, names)


def waddle(name, t, f):
    s = math.sin(2 * math.pi * t)                       # once a clip: left, right
    step = abs(math.sin(2 * math.pi * t))               # twice a clip: each step
    if name == "spine_01":
        return motion.turn(motion.bone_axis(arm, name, ahead), ROCK * s) @ motion.turn(motion.bone_axis(arm, name, tip), 3.0)
    if name == "spine_02":
        return motion.turn(motion.bone_axis(arm, name, ahead), -0.35 * ROCK * s)
    if name == "head":
        return motion.turn(motion.bone_axis(arm, name, tip), NOD * (step - 0.5))
    k = VINES.index(name[:7])
    side = 1.0 if name.endswith(".L") else -1.0
    return motion.turn(motion.bone_axis(arm, name, tip), VINE * (0.4 + 0.2 * k) * side * math.sin(2 * math.pi * t - 0.6 * k))


motion.rekey(arm, walk, base, names, waddle)
attacks.make(arm, "ashbloom")  # Attack (T76): its style in attacks.py
motion.save(dst)
