"""windwraith: a robed spirit that floats. Its Walk moved only the tail: a glide is made from the first pose of Idle
(the body leans into the way, arms and tail trail and stream in a wave). Attack is new (T76): a whirl, the body spins
once on its axis with the arms flung out and the tail sweeping behind, and drives in. Then every clip is lifted
(motion.hang). The
armature of the original is turned by -90° about the up of the world (in the matrix of its parent); the turn is taken off, so it looks along -y of the
world (+z of the game).
blender -b --python tools/blender/windwraith.py -- <original.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import motion

LIFT, BOB = 0.26, 0.05     # the parent of the armature scales it by 1.03
FRAMES = 30                      # 1.25 s at 24 frames a second, one wave

src, dst = motion.args()
arm = motion.load(src)
motion.unturn(arm)
bpy.data.actions.remove(bpy.data.actions["Walk"])
walk = motion.still(arm, "Idle", "Walk", FRAMES)
#        lean  wave  lag   side
motion.sway(arm, walk, {
    "hips": (16.0, 2.5, 0.0, 2.0),
    "chest": (0.0, 2.0, 0.4, -1.5),
    "head": (-10.0, 1.5, 0.8, 0.0),
    "shoulder.L": (16.0, 7.0, 0.6, 0.0),
    "shoulder.R": (16.0, 7.0, 0.9, 0.0),
    "elbow.L": (8.0, 6.0, 1.3, 0.0),
    "elbow.R": (8.0, 6.0, 1.6, 0.0),
    "tail_1": (12.0, 4.0, 0.6, 5.0),
    "tail_2": (8.0, 5.0, 1.4, 6.0),
    "tail_3": (6.0, 6.0, 2.2, 7.0),
    "tail_4": (4.0, 7.0, 3.0, 8.0),
    "tail_5": (4.0, 8.0, 3.8, 9.0),
})
# attack: 24 frames (1 s); the spin is half round at 36 % of the clip, where the game shows the blow
bpy.data.actions.remove(bpy.data.actions["Attack"])
SPIN = [(0, 0), (0.15, -30), (0.36, 180), (0.6, 360), (1, 360)]      # a whole turn looks as the rest pose
FLING = [(0, 0), (0.15, 10), (0.3, 70), (0.6, 70), (0.85, 0), (1, 0)]
TRAIL = [(0, 0), (0.15, 10), (0.36, -25), (0.6, -15), (0.85, 0), (1, 0)]
motion.posed(arm, "Idle", "Attack", 24, {
    "hips": {"side": SPIN, "lean": [(0, 0), (0.15, -8), (0.36, 12), (0.7, 6), (1, 0)]},
    "shoulder.R": {"roll": [(t, -v) for t, v in FLING]},
    "shoulder.L": {"roll": [(t, v) for t, v in FLING]},
    "elbow.R": {"roll": [(t, -0.4 * v) for t, v in FLING]},
    "elbow.L": {"roll": [(t, 0.4 * v) for t, v in FLING]},
    "tail_2": {"side": TRAIL}, "tail_3": {"side": TRAIL}, "tail_4": {"side": TRAIL}, "tail_5": {"side": TRAIL},
}, root={"ahead": [(0, 0), (0.15, -0.05), (0.36, 0.2), (0.6, 0.2), (1, 0)]})
motion.hang(arm, LIFT, BOB)
motion.save(dst)
