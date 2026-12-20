"""driftwisp: a hooded spirit that floats. It had no Walk: a glide is made from the first pose of Idle (the body leans
into the way, the legs and arms trail and wave), then every clip is lifted (motion.hang).
blender -b --python tools/blender/driftwisp.py -- <original.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import motion

LIFT, BOB = 0.28, 0.05
FRAMES = 30                      # 1.25 s at 24 frames a second, one wave

src, dst = motion.args()
arm = motion.load(src)
walk = motion.still(arm, "Idle", "Walk", FRAMES)
#        lean  wave  lag   side
motion.sway(arm, walk, {
    "hips": (16.0, 2.5, 0.0, 2.0),
    "Spine1": (0.0, 2.0, 0.4, -1.5),
    "Neck": (-6.0, 1.5, 0.8, 0.0),
    "head": (-6.0, 1.5, 1.0, 0.0),
    "LeftUpLeg": (18.0, 7.0, 0.6, 0.0),
    "RightUpLeg": (18.0, 7.0, 1.4, 0.0),
    "LeftLeg": (10.0, 7.0, 1.2, 0.0),
    "RightLeg": (10.0, 7.0, 2.0, 0.0),
    "LeftArm": (14.0, 6.0, 0.6, 0.0),
    "RightArm": (14.0, 6.0, 0.9, 0.0),
    "LeftForeArm": (8.0, 6.0, 1.3, 0.0),
    "RightForeArm": (8.0, 6.0, 1.6, 0.0),
})
motion.hang(arm, LIFT, BOB)
motion.save(dst)
