"""gravecrawler: a centipede with three riders. Its Walk moved the head by 10° at most: on top of it a wave runs from
the head back along the body, side to side, and each rider sways on its own, with a phase and a pace of its own.
The chain of bones begins at the tail (its root), so the turns of a bone carry everything toward the head; the wave is
a few degrees a bone. blender -b --python tools/blender/gravecrawler.py -- <original.glb> <out.glb>
Attack: the style of attacks.py."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import attacks
import motion

BODY = ["tail", "body_01", "body_02", "body_03", "body_04", "hips", "body_06", "body_07", "body_08", "head"]
WAVE, STEP = 7.0, 0.8            # degrees a bone, radians of phase from bone to bone (the wave runs from head to tail)
RIDERS = {"rider_1": (0.0, 2, 14.0), "rider_2": (2.1, 3, 16.0), "rider_3": (4.2, 2, 15.0)}   # phase, waves a clip, degrees

src, dst = motion.args()
arm = motion.load(src)
up = motion.up_in_armature(arm)
tip = motion.lean_axis(arm)
walk = bpy.data.actions["Walk"]
names = BODY + list(RIDERS)
base, f0, f1 = motion.sample(arm, walk, names)


def crawl(name, t, f):
    if name in RIDERS:
        phase, waves, deg = RIDERS[name]
        a = 2 * math.pi * waves * t + phase
        return motion.turn(motion.bone_axis(arm, name, tip), deg * math.sin(a)) \
            @ motion.turn(motion.bone_axis(arm, name, up), 0.7 * deg * math.cos(a))
    i = BODY.index(name)
    return motion.turn(motion.bone_axis(arm, name, up), WAVE * math.sin(2 * math.pi * 2 * t + STEP * i))


motion.rekey(arm, walk, base, names, crawl)
attacks.make(arm, "gravecrawler")  # Attack (T76): its style in attacks.py
motion.save(dst)
