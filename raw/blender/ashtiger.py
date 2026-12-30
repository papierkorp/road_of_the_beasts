"""ashtiger: a hairless ash demon cat with horns and sabre fangs. Its file from Tripo is a mesh and a texture only,
so the rig is made here (rig.py) along the measured legs, spine and tail; the clips Idle, Walk, Hit and Death come
from quadruped.py, Attack, Cast and Charge from attacks.py and casts.py (the pounce of the Gloomstalker).
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/ashtiger.py -- raw/models/ashtiger_original.glb <out.glb>"""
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

# bone: (head, tail, parent); the front is -y, the left of the cat is +x
BONES = {
    "hips": ((0.02, 0.20, 0.38), (0.0, 0.08, 0.40), None),
    "spine": ((0.0, 0.08, 0.40), (0.0, -0.08, 0.40), "hips"),
    "chest": ((0.0, -0.08, 0.40), (0.0, -0.22, 0.40), "spine"),
    "neck": ((0.0, -0.22, 0.40), (0.0, -0.33, 0.40), "chest"),
    "head": ((0.0, -0.33, 0.40), (0.01, -0.48, 0.30), "neck"),
    "tail_01": ((0.03, 0.24, 0.37), (0.07, 0.30, 0.28), "hips"),
    "tail_02": ((0.07, 0.30, 0.28), (0.10, 0.37, 0.12), "tail_01"),
    "tail_03": ((0.10, 0.37, 0.12), (0.15, 0.48, 0.12), "tail_02"),
    "front_upper.L": ((0.08, -0.17, 0.32), (0.09, -0.17, 0.16), "chest"),
    "front_lower.L": ((0.09, -0.17, 0.16), (0.095, -0.19, 0.07), "front_upper.L"),
    "front_foot.L": ((0.095, -0.19, 0.07), (0.10, -0.25, 0.01), "front_lower.L"),
    "front_upper.R": ((-0.08, -0.17, 0.32), (-0.115, -0.18, 0.16), "chest"),
    "front_lower.R": ((-0.115, -0.18, 0.16), (-0.12, -0.235, 0.07), "front_upper.R"),
    "front_foot.R": ((-0.12, -0.235, 0.07), (-0.13, -0.31, 0.01), "front_lower.R"),
    "hind_upper.L": ((0.08, 0.17, 0.34), (0.115, 0.19, 0.17), "hips"),
    "hind_lower.L": ((0.115, 0.19, 0.17), (0.125, 0.24, 0.08), "hind_upper.L"),
    "hind_foot.L": ((0.125, 0.24, 0.08), (0.14, 0.20, 0.01), "hind_lower.L"),
    "hind_upper.R": ((-0.05, 0.17, 0.34), (-0.045, 0.16, 0.17), "hips"),
    "hind_lower.R": ((-0.045, 0.16, 0.17), (-0.05, 0.19, 0.08), "hind_upper.R"),
    "hind_foot.R": ((-0.05, 0.19, 0.08), (-0.085, 0.14, 0.01), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")

attacks.STYLES["ashtiger"] = attacks.gloomstalker
casts.STYLES["ashtiger"] = casts.gloomstalker
casts.WIND["ashtiger"] = 0.2

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.55)
    attacks.make(arm, "ashtiger")
    casts.make(arm, "ashtiger")
    motion.save(dst)
