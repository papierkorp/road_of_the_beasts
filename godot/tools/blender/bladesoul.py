"""bladesoul: an armoured spirit that floats on a blade. Its Walk moved only the arms: a glide is made from the first
pose of Idle (the body leans into the way, the arms trail and swing), then every clip is lifted (motion.hang).
blender -b --python tools/blender/bladesoul.py -- <original.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import motion

LIFT, BOB = 0.23, 0.035
FRAMES = 30                      # 1.25 s at 24 frames a second, one wave

src, dst = motion.args()
arm = motion.load(src)
bpy.data.actions.remove(bpy.data.actions["Walk"])
walk = motion.still(arm, "Idle", "Walk", FRAMES)
#        lean  wave  lag   side
motion.sway(arm, walk, {
    "hips": (16.0, 2.5, 0.0, 2.5),
    "spine": (0.0, 2.0, 0.4, -2.0),
    "head": (-10.0, 1.5, 0.8, 0.0),
    "upperarm.L": (18.0, 8.0, 0.6, 0.0),
    "upperarm.R": (18.0, 8.0, 0.9, 0.0),
    "forearm.L": (10.0, 7.0, 1.3, 0.0),
    "forearm.R": (10.0, 7.0, 1.6, 0.0),
})
motion.hang(arm, LIFT, BOB)
motion.save(dst)
