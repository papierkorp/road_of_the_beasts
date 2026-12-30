"""rapidskimmer: a long, low river beast on six legs with a keel of jade plates and a fan fin at the end of its tail.
Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py) along the measured legs, spine and
tail; the clips Idle, Walk, Hit and Death come from quadruped.py with three pairs of legs (a tripod walk), Attack,
Cast and Charge from attacks.py and casts.py (the snap of the Galehound, the middle legs pushing with the hind ones).
The barbels stay on the head.
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/rapidskimmer.py -- raw/models/rapidskimmer_original.glb <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import quadruped
import rig
import surface

BONES = {
    "hips": ((0.02, 0.14, 0.17), (0.0, 0.02, 0.18), None),
    "spine": ((0.0, 0.02, 0.18), (-0.01, -0.12, 0.19), "hips"),
    "chest": ((-0.01, -0.12, 0.19), (-0.01, -0.25, 0.21), "spine"),
    "neck": ((-0.01, -0.25, 0.21), (-0.02, -0.33, 0.23), "chest"),
    "head": ((-0.02, -0.33, 0.23), (-0.03, -0.48, 0.23), "neck"),
    "tail_01": ((0.03, 0.19, 0.16), (0.06, 0.29, 0.14), "hips"),
    "tail_02": ((0.06, 0.29, 0.14), (0.10, 0.38, 0.13), "tail_01"),
    "tail_03": ((0.10, 0.38, 0.13), (0.15, 0.49, 0.12), "tail_02"),
    "front_upper.L": ((0.06, -0.25, 0.17), (0.085, -0.23, 0.09), "chest"),
    "front_lower.L": ((0.085, -0.23, 0.09), (0.079, -0.21, 0.04), "front_upper.L"),
    "front_foot.L": ((0.079, -0.21, 0.04), (0.09, -0.27, 0.005), "front_lower.L"),
    "front_upper.R": ((-0.08, -0.26, 0.17), (-0.12, -0.24, 0.09), "chest"),
    "front_lower.R": ((-0.12, -0.24, 0.09), (-0.122, -0.22, 0.04), "front_upper.R"),
    "front_foot.R": ((-0.122, -0.22, 0.04), (-0.13, -0.29, 0.005), "front_lower.R"),
    "mid_upper.L": ((0.07, -0.06, 0.15), (0.10, -0.04, 0.09), "spine"),
    "mid_lower.L": ((0.10, -0.04, 0.09), (0.10, -0.023, 0.04), "mid_upper.L"),
    "mid_foot.L": ((0.10, -0.023, 0.04), (0.11, -0.08, 0.005), "mid_lower.L"),
    "mid_upper.R": ((-0.08, -0.07, 0.15), (-0.12, -0.06, 0.09), "spine"),
    "mid_lower.R": ((-0.12, -0.06, 0.09), (-0.119, -0.054, 0.04), "mid_upper.R"),
    "mid_foot.R": ((-0.119, -0.054, 0.04), (-0.135, -0.11, 0.005), "mid_lower.R"),
    "hind_upper.L": ((0.07, 0.12, 0.15), (0.11, 0.14, 0.09), "hips"),
    "hind_lower.L": ((0.11, 0.14, 0.09), (0.11, 0.153, 0.04), "hind_upper.L"),
    "hind_foot.L": ((0.11, 0.153, 0.04), (0.12, 0.12, 0.005), "hind_lower.L"),
    "hind_upper.R": ((-0.06, 0.11, 0.15), (-0.08, 0.12, 0.09), "hips"),
    "hind_lower.R": ((-0.08, 0.12, 0.09), (-0.077, 0.12, 0.04), "hind_upper.R"),
    "hind_foot.R": ((-0.077, 0.12, 0.04), (-0.095, 0.08, 0.005), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")
LEGS = ("front", "mid", "hind")


def snap(arm):
    """The snap of the Galehound; the middle legs push a little with the hind ones."""
    bones, root = attacks.galehound(arm)
    push = attacks.rest((0.2, -10), (0.34, 18), (0.5, 6))
    bones["mid_upper.L"] = {"lean": push}
    bones["mid_upper.R"] = {"lean": push}
    bones["tail_03"] = {"lean": attacks.rest((0.3, 10))}
    return bones, root


attacks.STYLES["rapidskimmer"] = snap
casts.STYLES["rapidskimmer"] = casts.galehound
casts.WIND["rapidskimmer"] = 0.2

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.45, bob=0.006, legs=LEGS)
    attacks.make(arm, "rapidskimmer")
    casts.make(arm, "rapidskimmer")
    motion.save(dst)
