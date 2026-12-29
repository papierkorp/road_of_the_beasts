"""stormjiao: a long, dark thunder dragon on four legs, with a mane, horns and a tail that curls up. Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py): the bones
are set by hand along the measured legs, spine and tail, the weights come from the distance of every point to the bones
along the surface; the clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast and Charge from attacks.py
and casts.py. The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/stormjiao.py -- <mesh.glb> <out.glb>"""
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

# bone: (head, tail, parent); the front is -y, the left of the animal is +x
BONES = {
    "hips": ((0.1, 0.17, 0.33), (0.06, 0.04, 0.35), None),
    "spine": ((0.06, 0.04, 0.35), (0.0, -0.08, 0.36), "hips"),
    "chest": ((0.0, -0.08, 0.36), (-0.04, -0.22, 0.4), "spine"),
    "neck": ((-0.04, -0.22, 0.4), (-0.07, -0.36, 0.52), "chest"),
    "head": ((-0.07, -0.36, 0.52), (-0.05, -0.49, 0.46), "neck"),
    "tail_01": ((0.1, 0.22, 0.32), (0.15, 0.31, 0.27), "hips"),
    "tail_02": ((0.15, 0.31, 0.27), (0.12, 0.4, 0.32), "tail_01"),
    "tail_03": ((0.12, 0.4, 0.32), (0.09, 0.49, 0.38), "tail_02"),
    "front_upper.L": ((0.06, -0.22, 0.4), (0.07, -0.24, 0.22), "chest"),
    "front_lower.L": ((0.07, -0.24, 0.22), (0.09, -0.28, 0.1), "front_upper.L"),
    "front_foot.L": ((0.09, -0.28, 0.1), (0.11, -0.35, 0.01), "front_lower.L"),
    "front_upper.R": ((-0.14, -0.22, 0.4), (-0.15, -0.24, 0.22), "chest"),
    "front_lower.R": ((-0.15, -0.24, 0.22), (-0.17, -0.28, 0.1), "front_upper.R"),
    "front_foot.R": ((-0.17, -0.28, 0.1), (-0.19, -0.36, 0.01), "front_lower.R"),
    "hind_upper.L": ((0.18, 0.14, 0.36), (0.19, 0.2, 0.2), "hips"),
    "hind_lower.L": ((0.19, 0.2, 0.2), (0.19, 0.18, 0.1), "hind_upper.L"),
    "hind_foot.L": ((0.19, 0.18, 0.1), (0.2, 0.11, 0.01), "hind_lower.L"),
    "hind_upper.R": ((0.0, 0.16, 0.36), (-0.05, 0.22, 0.2), "hips"),
    "hind_lower.R": ((-0.05, 0.22, 0.2), (-0.065, 0.19, 0.1), "hind_upper.R"),
    "hind_foot.R": ((-0.065, 0.19, 0.1), (-0.07, 0.12, 0.01), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)      # metal 0, roughness 0.9, no map of them: the game shows a model matt
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.7)
    attacks.make(arm, "stormjiao")
    casts.make(arm, "stormjiao")
    motion.save(dst)
