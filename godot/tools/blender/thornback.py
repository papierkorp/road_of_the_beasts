"""thornback: a tortoise with a spiked shell. Its Hit turned 9° at most and its Idle 1° (T78): Hit is made anew (the
head draws into the shell, the body jolts back), Idle gets a slow breath of neck and head; Attack is the style of
attacks.py. The input is the file as received (32ffea7).
blender -b --python tools/blender/thornback.py -- <original.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import attacks
import motion

src, dst = motion.args()
arm = motion.load(src)
fwd = motion.looks(arm)
rest = attacks.rest

motion.sway(arm, bpy.data.actions["Idle"], {
    #           lean  wave  lag  side
    "neck_01": (0.0, 3.0, 0.0, 2.0),
    "neck_02": (0.0, 3.0, 0.5, 2.0),
    "head": (0.0, 4.0, 1.0, 3.0),
}, fwd=fwd)

bpy.data.actions.remove(bpy.data.actions["Hit"])
motion.posed(arm, "Idle", "Hit", 12, {           # 0.5 s; the game plays it within 0.4 s
    "neck_01": {"lean": rest((0.3, -35), (0.6, -30))},
    "neck_02": {"lean": rest((0.3, 50), (0.6, 45))},
    "head": {"lean": rest((0.3, -15))},
    "hips": {"lean": rest((0.25, -8), (0.5, 0))},
}, root={"ahead": rest((0.25, -0.06), (0.6, -0.02))}, fwd=fwd, root_fwd=fwd)

attacks.make(arm, "thornback")
motion.save(dst)
