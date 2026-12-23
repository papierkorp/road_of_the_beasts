"""hookvine: a thorny treant that stands upright on two root legs. Its file from Tripo is a mesh and a texture only, so
the rig is made here: the bones are set by hand along the measured arms, legs and spine, the weights come from the
distance of every point to the bones along the surface (rig.py), and the clips Idle, Walk, Hit and Death are made;
Attack, Cast and Charge come from attacks.py and casts.py.
The model looks along -y of the world (+z of the game); its head lies nearly above its hips, so the game does not turn it.
blender -b --python tools/blender/hookvine.py -- <mesh.glb> <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Vector

import attacks
import casts
import motion
import rig

# bone: (head, tail, parent); x to the right of the model's front view is +x, its front is -y
BONES = {
    "hips": ((0.00, 0.05, 0.28), (0.00, 0.04, 0.36), None),
    "spine": ((0.00, 0.04, 0.36), (0.00, 0.02, 0.44), "hips"),
    "chest": ((0.00, 0.02, 0.44), (0.00, 0.00, 0.53), "spine"),
    "neck": ((0.00, 0.00, 0.53), (0.00, -0.02, 0.57), "chest"),
    "head": ((0.00, -0.02, 0.57), (0.00, -0.02, 0.86), "neck"),
    "upperarm.L": ((-0.20, 0.05, 0.54), (-0.31, -0.02, 0.38), "chest"),
    "forearm.L": ((-0.31, -0.02, 0.38), (-0.41, -0.13, 0.24), "upperarm.L"),
    "hand.L": ((-0.41, -0.13, 0.24), (-0.42, -0.16, 0.10), "forearm.L"),
    "hook.L": ((-0.42, -0.16, 0.10), (-0.47, -0.19, 0.26), "hand.L"),
    "upperarm.R": ((0.20, 0.10, 0.54), (0.30, 0.09, 0.40), "chest"),
    "forearm.R": ((0.30, 0.09, 0.40), (0.38, 0.04, 0.24), "upperarm.R"),
    "hand.R": ((0.38, 0.04, 0.24), (0.40, -0.02, 0.10), "forearm.R"),
    "hook.R": ((0.40, -0.02, 0.10), (0.47, -0.02, 0.26), "hand.R"),
    "thigh.L": ((-0.10, 0.05, 0.30), (-0.16, 0.03, 0.17), "hips"),
    "shin.L": ((-0.16, 0.03, 0.17), (-0.18, 0.06, 0.07), "thigh.L"),
    "foot.L": ((-0.18, 0.06, 0.07), (-0.18, -0.03, 0.01), "shin.L"),
    "thigh.R": ((0.08, 0.05, 0.30), (0.14, 0.04, 0.17), "hips"),
    "shin.R": ((0.14, 0.04, 0.17), (0.17, 0.05, 0.07), "thigh.R"),
    "foot.R": ((0.17, 0.05, 0.07), (0.17, -0.03, 0.01), "shin.R"),
}
def build_clips(arm):
    up = motion.up_in_armature(arm)
    idle = rig.make_idle(arm)
    motion.sway(arm, idle, {
        "chest": (0.0, 1.5, 0.0, 0.0), "spine": (0.0, 1.0, 0.4, 0.0), "head": (0.0, 2.0, 0.9, 1.5),
        "upperarm.L": (0.0, 2.0, 0.6, 0.0), "upperarm.R": (0.0, 2.0, 0.9, 0.0),
        "forearm.L": (0.0, 1.5, 1.0, 0.0), "forearm.R": (0.0, 1.5, 1.3, 0.0)})
    motion.move(arm, idle, "hips", lambda t: up * 0.006 * math.sin(2 * math.pi * t))
    walk = motion.still(arm, "Idle", "Walk", 24)
    motion.sway(arm, walk, {
        "hips": (0.0, 0.0, 0.0, 5.0), "spine": (4.0, 2.0, 0.6, -4.0), "chest": (2.0, 2.0, 0.9, -3.0),
        "head": (-4.0, 2.0, 1.2, 0.0),
        "thigh.L": (0.0, 28.0, 0.0, 0.0), "thigh.R": (0.0, 28.0, math.pi, 0.0),
        "shin.L": (14.0, 16.0, math.pi / 2, 0.0), "shin.R": (14.0, 16.0, 3 * math.pi / 2, 0.0),
        "upperarm.L": (0.0, 14.0, math.pi, 0.0), "upperarm.R": (0.0, 14.0, 0.0, 0.0),
        "forearm.L": (6.0, 6.0, math.pi, 0.0), "forearm.R": (6.0, 6.0, 0.0, 0.0)}, cycles=1)
    motion.move(arm, walk, "hips", lambda t: up * 0.02 * math.sin(4 * math.pi * t + 1.0))
    motion.posed(arm, "Idle", "Hit", 18, {
        "spine": {"lean": attacks.rest((0.2, -14), (0.45, -6))},
        "chest": {"lean": attacks.rest((0.2, -10))},
        "head": {"lean": attacks.rest((0.2, -18), (0.5, -6))},
        "upperarm.L": {"lean": attacks.rest((0.2, 25))}, "upperarm.R": {"lean": attacks.rest((0.2, 25))},
        "thigh.L": {"lean": attacks.rest((0.2, 8))}, "thigh.R": {"lean": attacks.rest((0.2, 8))},
    }, root={"ahead": attacks.rest((0.2, 0.05))})
    # Death: the knees give way, the body slumps forward and down and stays
    keep = lambda *keys: [(0, 0)] + list(keys)
    motion.posed(arm, "Idle", "Death", 36, {
        "thigh.L": {"lean": keep((0.5, -75), (1, -80))}, "thigh.R": {"lean": keep((0.5, -75), (1, -80))},
        "shin.L": {"lean": keep((0.5, 85), (1, 90))}, "shin.R": {"lean": keep((0.5, 85), (1, 90))},
        "foot.L": {"lean": keep((0.5, -10), (1, -10))}, "foot.R": {"lean": keep((0.5, -10), (1, -10))},
        "hips": {"lean": keep((0.5, 20), (1, 25))},
        "spine": {"lean": keep((0.6, 25), (1, 40))}, "chest": {"lean": keep((0.6, 20), (1, 25))},
        "head": {"lean": keep((0.7, 25), (1, 30))},
        "upperarm.L": {"lean": keep((0.6, 15), (1, 5))}, "upperarm.R": {"lean": keep((0.6, 15), (1, 5))},
    }, root={"ahead": keep((0.5, 0.05), (1, 0.12)), "up": keep((0.5, -0.12), (1, -0.19))})


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "hookvine")
    casts.make(arm, "hookvine")
    motion.save(dst)
