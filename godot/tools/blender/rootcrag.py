"""rootcrag: a stunted pine grown around a boulder, a golem of bark and stone that stands upright on two root legs, with a boulder belly, two log arms
that end in fists, and a crown of bonsai branches. Its file from Tripo is a mesh and a texture only, so the rig is made
here: the bones are set by hand along the measured arms, legs and spine, the weights come from the distance of every
point to the bones along the surface (rig.py), and the clips Idle, Walk, Hit and Death are made; Attack, Cast and
Charge come from attacks.py and casts.py.
The model looks along -y of the world (+z of the game); its head lies nearly above its hips, so the game does not turn it.
blender -b --python tools/blender/rootcrag.py -- <mesh.glb> <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import rig

# bone: (head, tail, parent); x to the right of the model's front view is +x, its front is -y
BONES = {
    "hips": ((0.02, 0.03, 0.28), (0.02, 0.03, 0.36), None),
    "spine": ((0.02, 0.03, 0.36), (0.02, 0.04, 0.46), "hips"),
    "chest": ((0.02, 0.04, 0.46), (0.02, 0.04, 0.60), "spine"),
    "neck": ((0.02, 0.04, 0.60), (0.04, 0.02, 0.66), "chest"),
    "head": ((0.04, 0.02, 0.66), (0.07, 0.00, 0.76), "neck"),
    "crown": ((0.07, 0.00, 0.76), (0.04, -0.02, 0.95), "head"),
    "branch.L": ((0.05, 0.00, 0.74), (-0.24, -0.02, 0.88), "head"),
    "branch.R": ((0.09, 0.00, 0.78), (0.32, -0.02, 0.84), "head"),
    "upperarm.L": ((-0.21, 0.02, 0.60), (-0.30, 0.00, 0.44), "chest"),
    "forearm.L": ((-0.30, 0.00, 0.44), (-0.31, -0.03, 0.28), "upperarm.L"),
    "hand.L": ((-0.31, -0.03, 0.28), (-0.31, -0.07, 0.17), "forearm.L"),
    "upperarm.R": ((0.22, 0.02, 0.60), (0.32, 0.00, 0.44), "chest"),
    "forearm.R": ((0.32, 0.00, 0.44), (0.33, -0.03, 0.28), "upperarm.R"),
    "hand.R": ((0.33, -0.03, 0.28), (0.33, -0.07, 0.17), "forearm.R"),
    "thigh.L": ((-0.07, 0.01, 0.30), (-0.12, -0.01, 0.16), "hips"),
    "shin.L": ((-0.12, -0.01, 0.16), (-0.13, -0.03, 0.05), "thigh.L"),
    "foot.L": ((-0.13, -0.03, 0.05), (-0.13, -0.11, 0.02), "shin.L"),
    "thigh.R": ((0.11, 0.01, 0.30), (0.16, -0.01, 0.16), "hips"),
    "shin.R": ((0.16, -0.01, 0.16), (0.18, -0.03, 0.05), "thigh.R"),
    "foot.R": ((0.18, -0.03, 0.05), (0.18, -0.11, 0.02), "shin.R"),
}


def build_clips(arm):
    up = motion.up_in_armature(arm)
    idle = rig.make_idle(arm)
    motion.sway(arm, idle, {
        "spine": (0.0, 0.6, 0.3, 0.0), "chest": (0.0, 1.2, 0.0, 0.0), "head": (0.0, 1.0, 0.9, 0.8),
        "crown": (0.0, 1.5, 1.6, 1.0), "branch.L": (0.0, 2.5, 1.8, 1.5), "branch.R": (0.0, 2.5, 2.2, 1.5),
        "upperarm.L": (0.0, 1.5, 0.6, 0.0), "upperarm.R": (0.0, 1.5, 0.9, 0.0),
        "forearm.L": (0.0, 1.0, 1.0, 0.0), "forearm.R": (0.0, 1.0, 1.3, 0.0)})
    motion.move(arm, idle, "hips", lambda t: up * 0.005 * math.sin(2 * math.pi * t))
    walk = motion.still(arm, "Idle", "Walk", 24)
    motion.sway(arm, walk, {
        "hips": (0.0, 0.0, 0.0, 5.0), "spine": (3.0, 2.0, 0.6, -4.0), "chest": (2.0, 2.0, 0.9, -3.0),
        "head": (-3.0, 2.0, 1.2, 0.0), "crown": (0.0, 3.0, 1.8, 0.0),
        "branch.L": (0.0, 4.0, 2.2, 0.0), "branch.R": (0.0, 4.0, 2.6, 0.0),
        "thigh.L": (0.0, 24.0, 0.0, 0.0), "thigh.R": (0.0, 24.0, math.pi, 0.0),
        "shin.L": (12.0, 14.0, math.pi / 2, 0.0), "shin.R": (12.0, 14.0, 3 * math.pi / 2, 0.0),
        "upperarm.L": (0.0, 12.0, math.pi, 0.0), "upperarm.R": (0.0, 12.0, 0.0, 0.0),
        "forearm.L": (5.0, 5.0, math.pi, 0.0), "forearm.R": (5.0, 5.0, 0.0, 0.0)}, cycles=1)
    motion.move(arm, walk, "hips", lambda t: up * 0.018 * math.sin(4 * math.pi * t + 1.0))
    motion.posed(arm, "Idle", "Hit", 18, {
        "spine": {"lean": attacks.rest((0.2, -12), (0.45, -5))},
        "chest": {"lean": attacks.rest((0.2, -8))},
        "head": {"lean": attacks.rest((0.2, -14), (0.5, -5))},
        "crown": {"lean": attacks.rest((0.25, 10), (0.5, -6))},
        "upperarm.L": {"lean": attacks.rest((0.2, 18))}, "upperarm.R": {"lean": attacks.rest((0.2, 18))},
        "thigh.L": {"lean": attacks.rest((0.2, 6))}, "thigh.R": {"lean": attacks.rest((0.2, 6))},
    }, root={"ahead": attacks.rest((0.2, 0.04))})
    # Death: the knees give way, the body slumps forward and down and stays
    keep = lambda *keys: [(0, 0)] + list(keys)
    motion.posed(arm, "Idle", "Death", 36, {
        "thigh.L": {"lean": keep((0.5, -60), (1, -65))}, "thigh.R": {"lean": keep((0.5, -60), (1, -65))},
        "shin.L": {"lean": keep((0.5, 75), (1, 80))}, "shin.R": {"lean": keep((0.5, 75), (1, 80))},
        "foot.L": {"lean": keep((0.5, -10), (1, -10))}, "foot.R": {"lean": keep((0.5, -10), (1, -10))},
        "hips": {"lean": keep((0.5, 15), (1, 20))},
        "spine": {"lean": keep((0.6, 20), (1, 32))}, "chest": {"lean": keep((0.6, 15), (1, 20))},
        "head": {"lean": keep((0.7, 20), (1, 25))}, "crown": {"lean": keep((0.8, 15), (1, 20))},
        "upperarm.L": {"lean": keep((0.6, 12), (1, 5))}, "upperarm.R": {"lean": keep((0.6, 12), (1, 5))},
    }, root={"ahead": keep((0.5, 0.04), (1, 0.10)), "up": keep((0.5, -0.10), (1, -0.15))})


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "rootcrag")
    casts.make(arm, "rootcrag")
    motion.save(dst)
