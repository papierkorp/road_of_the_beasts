"""abysskraken: a kraken on the ground. Its Walk moved the arms by 11° at most: on top of it a wave lifts each arm from
the root to the tip, the even and the odd arms by turns, as a crawl; the mantle rocks with them.
blender -b --python tools/blender/abysskraken.py -- <original.glb> <out.glb>
Attack: the style of attacks.py."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import attacks
import motion

LIFT = [9.0, 14.0, 17.0, 20.0]    # degrees a bone of an arm, from the root to the tip
STEP = 0.7                       # radians of phase from bone to bone along an arm
SIDE = 6.0                       # degrees an arm bone swings about the up of the world
MANTLE = 6.0                     # degrees the mantle rocks

src, dst = motion.args()
arm = motion.load(src)
up = motion.up_in_armature(arm)
walk = bpy.data.actions["Walk"]
arms = sorted({b.name[:6] for b in arm.data.bones if b.name.startswith("arm_")})
names = [b.name for b in arm.data.bones if b.name.startswith("arm_")] + ["mantle"]
base, f0, f1 = motion.sample(arm, walk, names)
tip = motion.lean_axis(arm)


def crawl(name, t, f):
    if name == "mantle":
        return motion.turn(motion.bone_axis(arm, name, tip), MANTLE * math.sin(4 * math.pi * t))
    k = arms.index(name[:6])
    i = int(name[7:]) - 1
    out = motion.bone_dir(arm, name[:6] + "_01")
    flat = (out - up * out.dot(up)).normalized()
    lift_axis = flat.cross(up)
    phase = 2 * math.pi * t + math.pi * (k % 2) - STEP * i
    lift = motion.turn(motion.bone_axis(arm, name, lift_axis), LIFT[i] * max(0.0, math.sin(phase)) - 0.3 * LIFT[i] * max(0.0, -math.sin(phase)))
    return lift @ motion.turn(motion.bone_axis(arm, name, up), SIDE * math.cos(phase))


motion.rekey(arm, walk, base, names, crawl)
attacks.make(arm, "abysskraken")  # Attack (T76): its style in attacks.py
motion.save(dst)
