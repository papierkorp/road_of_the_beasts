"""bladesoul: an armoured spirit that floats on a blade. Its Walk moved only the arms: a glide is made from the first
pose of Idle (the body leans into the way, the arms trail and swing). Attack is new (T76): a cross slash, the right arm
cuts down across the body, then the left, while the body lunges in. Then every clip is lifted (motion.hang).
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
# attack: 24 frames (1 s); the first slash lands at 36 % of the clip (the game shows the blow there)
bpy.data.actions.remove(bpy.data.actions["Attack"])
UP, OUT, ACROSS = -165.0, 30.0, 25.0   # degrees: an arm raised over the head and out, then cut down across the body
motion.posed(arm, "Idle", "Attack", 24, {
    "upperarm.R": {"lean": [(0, 0), (0.25, UP), (0.36, -25), (0.5, 0), (1, 0)],
                   "roll": [(0, 0), (0.25, -OUT), (0.36, ACROSS), (0.5, ACROSS), (1, 0)]},
    "forearm.R": {"lean": [(0, 0), (0.25, -30), (0.36, 0), (1, 0)]},
    "upperarm.L": {"lean": [(0, 0), (0.3, -40), (0.45, UP), (0.56, -25), (0.7, 0), (1, 0)],
                   "roll": [(0, 0), (0.45, OUT), (0.56, -ACROSS), (0.7, -ACROSS), (1, 0)]},
    "forearm.L": {"lean": [(0, 0), (0.45, -30), (0.56, 0), (1, 0)]},
    "spine": {"side": [(0, 0), (0.25, -20), (0.36, 15), (0.45, 20), (0.56, -15), (0.8, 0), (1, 0)],
              "lean": [(0, 0), (0.25, -8), (0.36, 10), (0.56, 10), (1, 0)]},
}, root={"ahead": [(0, 0), (0.25, -0.05), (0.36, 0.2), (0.6, 0.2), (1, 0)]})
motion.hang(arm, LIFT, BOB)
motion.save(dst)
