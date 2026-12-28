"""stormhorn: a colossal storm ox with slate-blue hide, long bronze horns with veins of lightning and a mane of thick
locks. Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py): the bones are set by hand
along the measured legs, spine and tail, the weights come from the distance of every point to the bones along the
surface; the clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast and Charge from attacks.py and
casts.py. The horns and the mane of locks hang on the head and the neck.
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/stormhorn.py -- <mesh.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import quadruped
import rig

# bone: (head, tail, parent); the front is -y, the left of the ox is +x
BONES = {
    "hips": ((0.0, 0.40, 0.50), (0.0, 0.25, 0.53), None),
    "spine": ((0.0, 0.25, 0.53), (0.0, 0.05, 0.58), "hips"),
    "chest": ((0.0, 0.05, 0.58), (0.0, -0.17, 0.60), "spine"),
    "neck": ((0.0, -0.17, 0.60), (0.0, -0.32, 0.55), "chest"),
    "head": ((0.0, -0.32, 0.55), (0.0, -0.48, 0.46), "neck"),
    "tail_01": ((0.0, 0.42, 0.50), (0.0, 0.47, 0.42), "hips"),
    "tail_02": ((0.0, 0.47, 0.42), (0.0, 0.49, 0.33), "tail_01"),
    "front_upper.L": ((0.13, -0.15, 0.52), (0.12, -0.15, 0.28), "chest"),
    "front_lower.L": ((0.12, -0.15, 0.28), (0.12, -0.15, 0.12), "front_upper.L"),
    "front_foot.L": ((0.12, -0.15, 0.12), (0.12, -0.16, 0.015), "front_lower.L"),
    "front_upper.R": ((-0.13, -0.15, 0.52), (-0.12, -0.15, 0.28), "chest"),
    "front_lower.R": ((-0.12, -0.15, 0.28), (-0.12, -0.15, 0.12), "front_upper.R"),
    "front_foot.R": ((-0.12, -0.15, 0.12), (-0.12, -0.16, 0.015), "front_lower.R"),
    "hind_upper.L": ((0.13, 0.37, 0.50), (0.14, 0.32, 0.30), "hips"),
    "hind_lower.L": ((0.14, 0.32, 0.30), (0.14, 0.40, 0.16), "hind_upper.L"),
    "hind_foot.L": ((0.14, 0.40, 0.16), (0.14, 0.40, 0.015), "hind_lower.L"),
    "hind_upper.R": ((-0.13, 0.37, 0.50), (-0.14, 0.32, 0.30), "hips"),
    "hind_lower.R": ((-0.14, 0.32, 0.30), (-0.14, 0.40, 0.16), "hind_upper.R"),
    "hind_foot.R": ((-0.14, 0.40, 0.16), (-0.14, 0.40, 0.015), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02")


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.55)
    attacks.make(arm, "stormhorn")
    casts.make(arm, "stormhorn")
    motion.save(dst)
