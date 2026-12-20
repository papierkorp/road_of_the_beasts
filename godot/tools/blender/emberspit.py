"""emberspit: a fire moth that hangs in the air. Attack is new (T76): it spits fire, rears back with the wings flared,
then thrusts the head forward. Its original lies outside the repository; the input of this script is the file as
committed in 32ffea7, already lifted (hang.py), so the new clip starts from the lifted first pose of Idle.
blender -b --python tools/blender/emberspit.py -- <emberspit.glb of 32ffea7> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import motion

src, dst = motion.args()
arm = motion.load(src)
ahead = motion.forward(arm)
bpy.data.actions.remove(bpy.data.actions["Attack"])
FLARE = [(0, 0), (0.25, 35), (0.36, 15), (0.55, 10), (1, 0)]
bones = {
    "hips": {"lean": [(0, 0), (0.25, -20), (0.36, 15), (0.6, 8), (1, 0)]},
    "spine": {"lean": [(0, 0), (0.25, -10), (0.36, 10), (1, 0)]},
    "head": {"lean": [(0, 0), (0.25, -10), (0.36, 25), (0.55, 15), (1, 0)]},
}
for name in ("wing_fore.L", "wing_fore.R", "wing_hind.L", "wing_hind.R"):
    sign = motion.flap_sign(arm, name, ahead)
    bones[name] = {"roll": [(t, v * sign) for t, v in FLARE]}
motion.posed(arm, "Idle", "Attack", 24, bones,
             root={"ahead": [(0, 0), (0.25, -0.06), (0.36, 0.18), (0.6, 0.15), (1, 0)]})
motion.save(dst)
