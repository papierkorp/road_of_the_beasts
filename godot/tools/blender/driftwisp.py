"""driftwisp: a hooded spirit that floats. It had no Walk: a glide is made from the first pose of Idle (the body leans
into the way, the legs and arms trail and wave). Attack is new (T76): a soul push, it draws back with the arms
raised, then thrusts both palms forward and leans in. Then every clip is lifted (motion.hang).
blender -b --python tools/blender/driftwisp.py -- <original.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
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
# attack: 24 frames (1 s); the palms reach their furthest at 36 % of the clip, where the game shows the blow
bpy.data.actions.remove(bpy.data.actions["Attack"])
REACH = [(0, 0), (0.22, 50), (0.36, 85), (0.55, 85), (0.85, 0), (1, 0)]     # the arms swing from the sides to the front
RAISE = [(0, 0), (0.22, -35), (0.36, -10), (0.55, -10), (0.85, 0), (1, 0)]
motion.posed(arm, "Idle", "Attack", 24, {
    "hips": {"lean": [(0, 0), (0.22, -15), (0.36, 15), (0.55, 12), (1, 0)]},
    "Spine2": {"lean": [(0, 0), (0.22, -8), (0.36, 8), (1, 0)]},
    "head": {"lean": [(0, 0), (0.22, 8), (0.36, -10), (1, 0)]},
    "LeftArm": {"side": [(t, -v) for t, v in REACH], "lean": RAISE},
    "RightArm": {"side": REACH, "lean": RAISE},
    "LeftForeArm": {"side": [(0, 0), (0.22, -40), (0.36, 0), (1, 0)]},
    "RightForeArm": {"side": [(0, 0), (0.22, 40), (0.36, 0), (1, 0)]},
    "LeftHand": {"lean": [(0, 0), (0.3, 0), (0.36, -60), (0.55, -60), (0.85, 0)]},
    "RightHand": {"lean": [(0, 0), (0.3, 0), (0.36, -60), (0.55, -60), (0.85, 0)]},
}, root={"ahead": [(0, 0), (0.22, -0.06), (0.36, 0.2), (0.6, 0.2), (1, 0)]})
motion.hang(arm, LIFT, BOB)
motion.save(dst)
