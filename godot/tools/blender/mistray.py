"""mistray: a ray that hangs in the air. It looks along -x as made (the code turns it by its bones head and hips).
Attack is new (T76): a tail sting, the wings fold, the tail arcs over the body and stings forward. Then every clip
is lifted (motion.hang). blender -b --python tools/blender/mistray.py -- <original.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import motion

LIFT, BOB, WALK_BEATS = 0.32, 0.03, 2
LOOKS = (-1, 0, 0)

src, dst = motion.args()
arm = motion.load(src)
ahead = motion.world_dir(arm, LOOKS)
bpy.data.actions.remove(bpy.data.actions["Attack"])
ARC = [(0, 0), (0.28, 20), (0.36, 26), (0.55, 20), (0.85, 0), (1, 0)]      # degrees a bone of the tail
FOLD = [(0, 0), (0.28, -30), (0.36, -35), (0.6, -10), (1, 0)]
bones = {"tail_%02d" % i: {"lean": ARC} for i in range(1, 9)}
bones["spine"] = {"lean": [(0, 0), (0.28, 8), (0.36, -8), (1, 0)]}
for s in ("L", "R"):
    for i in range(1, 5):
        name = "wing_%s_%02d" % (s, i)
        sign = motion.flap_sign(arm, name, ahead)
        bones[name] = {"roll": [(t, v * sign * (0.6 if i > 1 else 1.0)) for t, v in FOLD]}
motion.posed(arm, "Idle", "Attack", 24, bones, fwd=LOOKS,
             root={"ahead": [(0, 0), (0.28, -0.05), (0.36, 0.15), (0.6, 0.1), (1, 0)]})
motion.hang(arm, LIFT, BOB, WALK_BEATS)
motion.save(dst)
