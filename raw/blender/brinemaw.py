"""brinemaw: a broad, low salamander with a wide flat head, gills and a thick tail. Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py): the bones
are set by hand along the measured legs, spine and tail, the weights come from the distance of every point to the bones
along the surface; the clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast and Charge from attacks.py
and casts.py. The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/brinemaw.py -- <mesh.glb> <out.glb>"""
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
    "hips": ((0.05, 0.17, 0.27), (0.04, 0.05, 0.28), None),
    "spine": ((0.04, 0.05, 0.28), (0.0, -0.08, 0.28), "hips"),
    "chest": ((0.0, -0.08, 0.28), (-0.03, -0.17, 0.27), "spine"),
    "neck": ((-0.03, -0.17, 0.27), (-0.03, -0.25, 0.27), "chest"),
    "head": ((-0.03, -0.25, 0.27), (-0.02, -0.49, 0.28), "neck"),
    "tail_01": ((0.06, 0.22, 0.22), (0.14, 0.31, 0.21), "hips"),
    "tail_02": ((0.14, 0.31, 0.21), (0.14, 0.4, 0.26), "tail_01"),
    "tail_03": ((0.14, 0.4, 0.26), (0.05, 0.49, 0.3), "tail_02"),
    "front_upper.L": ((0.09, -0.2, 0.22), (0.17, -0.21, 0.1), "chest"),
    "front_lower.L": ((0.17, -0.21, 0.1), (0.17, -0.24, 0.05), "front_upper.L"),
    "front_foot.L": ((0.17, -0.24, 0.05), (0.15, -0.29, 0.01), "front_lower.L"),
    "front_upper.R": ((-0.14, -0.2, 0.22), (-0.23, -0.21, 0.1), "chest"),
    "front_lower.R": ((-0.23, -0.21, 0.1), (-0.23, -0.23, 0.05), "front_upper.R"),
    "front_foot.R": ((-0.23, -0.23, 0.05), (-0.2, -0.28, 0.01), "front_lower.R"),
    "hind_upper.L": ((0.12, 0.12, 0.22), (0.22, 0.15, 0.1), "hips"),
    "hind_lower.L": ((0.22, 0.15, 0.1), (0.22, 0.12, 0.05), "hind_upper.L"),
    "hind_foot.L": ((0.22, 0.12, 0.05), (0.21, 0.08, 0.01), "hind_lower.L"),
    "hind_upper.R": ((0.0, 0.16, 0.22), (-0.09, 0.2, 0.1), "hips"),
    "hind_lower.R": ((-0.09, 0.2, 0.1), (-0.1, 0.19, 0.05), "hind_upper.R"),
    "hind_foot.R": ((-0.1, 0.19, 0.05), (-0.1, 0.14, 0.01), "hind_lower.R"),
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
    quadruped.build(arm, TAIL, stride=0.6)
    attacks.make(arm, "brinemaw")
    casts.make(arm, "brinemaw")
    motion.save(dst)
