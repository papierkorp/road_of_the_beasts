"""thicketmammoth: an old forest that walks, with a shrine on its back between the brambles. Its file from Tripo is a
mesh and a texture only, so the rig is made here (rig.py) along the measured legs, spine, trunk and tail; the clips
Idle, Walk, Hit and Death come from quadruped.py (the trunk sways with them), Attack, Cast and Charge from attacks.py
and casts.py (the charge of the Stormhorn, the head and tusks first).
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/thicketmammoth.py -- raw/models/thicketmammoth_original.glb <out.glb>"""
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
    "hips": ((0.02, 0.25, 0.55), (0.0, 0.10, 0.58), None),
    "spine": ((0.0, 0.10, 0.58), (0.0, -0.05, 0.58), "hips"),
    "chest": ((0.0, -0.05, 0.58), (0.0, -0.17, 0.55), "spine"),
    "neck": ((0.0, -0.17, 0.55), (0.01, -0.26, 0.52), "chest"),
    "head": ((0.01, -0.26, 0.52), (0.02, -0.37, 0.42), "neck"),
    "trunk_01": ((0.02, -0.37, 0.40), (0.02, -0.34, 0.24), "head"),
    "trunk_02": ((0.02, -0.34, 0.24), (0.013, -0.30, 0.08), "trunk_01"),
    "tail_01": ((0.06, 0.35, 0.42), (0.065, 0.40, 0.28), "hips"),
    "tail_02": ((0.065, 0.40, 0.28), (0.065, 0.46, 0.15), "tail_01"),
    "front_upper.L": ((0.10, -0.10, 0.45), (0.10, -0.09, 0.22), "chest"),
    "front_lower.L": ((0.10, -0.09, 0.22), (0.102, -0.10, 0.07), "front_upper.L"),
    "front_foot.L": ((0.102, -0.10, 0.07), (0.11, -0.15, 0.01), "front_lower.L"),
    "front_upper.R": ((-0.11, -0.08, 0.45), (-0.123, -0.07, 0.22), "chest"),
    "front_lower.R": ((-0.123, -0.07, 0.22), (-0.12, -0.10, 0.07), "front_upper.R"),
    "front_foot.R": ((-0.12, -0.10, 0.07), (-0.13, -0.14, 0.01), "front_lower.R"),
    "hind_upper.L": ((0.12, 0.24, 0.45), (0.14, 0.25, 0.22), "hips"),
    "hind_lower.L": ((0.14, 0.25, 0.22), (0.14, 0.253, 0.07), "hind_upper.L"),
    "hind_foot.L": ((0.14, 0.253, 0.07), (0.15, 0.22, 0.01), "hind_lower.L"),
    "hind_upper.R": ((-0.07, 0.24, 0.45), (-0.066, 0.25, 0.22), "hips"),
    "hind_lower.R": ((-0.066, 0.25, 0.22), (-0.066, 0.258, 0.07), "hind_upper.R"),
    "hind_foot.R": ((-0.066, 0.258, 0.07), (-0.08, 0.22, 0.01), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02")
TRUNK = {"trunk_01": (0.0, 4.0, 0.6, 3.0), "trunk_02": (0.0, 7.0, 1.2, 5.0)}

attacks.STYLES["thicketmammoth"] = attacks.stormhorn
casts.STYLES["thicketmammoth"] = casts.stormhorn
casts.WIND["thicketmammoth"] = 0.2

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, extras=TRUNK, stride=0.4, bob=0.008)
    attacks.make(arm, "thicketmammoth")
    casts.make(arm, "thicketmammoth")
    motion.save(dst)
