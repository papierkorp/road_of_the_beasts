"""bronzeguard: a guardian lion of green-crusted bronze, a curled mane, a bronze bell on a chain at its collar, plated
shoulders and a tail that curls at its tip. Its file from Tripo is a mesh and a texture only, so the rig is made here
(rig.py): the bones are set by hand along the measured legs, spine and tail, the weights come from the distance of every
point to the bones along the surface; the clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast and Charge
from attacks.py and casts.py (the styles of galehound and ironmane). Heavy: a short stride.
The model looks along -y of the world, its head turned a little toward +x; the game turns it by its bones `hips` and `head`.
Its left is +x (the head), the hind legs stand apart in a stride.
blender -b --python raw/blender/bronzeguard.py -- raw/models/bronzeguard_original.glb <out.glb> [--parts]"""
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

# bone: (head, tail, parent); the front is -y, the left of the lion is +x
BONES = {
    "hips": ((-0.02, 0.20, 0.40), (-0.01, 0.10, 0.41), None),
    "spine": ((-0.01, 0.10, 0.41), (0.01, -0.05, 0.42), "hips"),
    "chest": ((0.01, -0.05, 0.42), (0.04, -0.17, 0.43), "spine"),
    "neck": ((0.04, -0.17, 0.43), (0.09, -0.30, 0.55), "chest"),
    "head": ((0.09, -0.30, 0.55), (0.13, -0.47, 0.52), "neck"),
    "tail_01": ((-0.08, 0.33, 0.42), (-0.15, 0.38, 0.32), "hips"),
    "tail_02": ((-0.15, 0.38, 0.32), (-0.22, 0.44, 0.22), "tail_01"),
    "tail_03": ((-0.22, 0.44, 0.22), (-0.27, 0.49, 0.28), "tail_02"),
    "front_upper.L": ((0.13, -0.22, 0.40), (0.14, -0.24, 0.24), "chest"),
    "front_lower.L": ((0.14, -0.24, 0.24), (0.15, -0.25, 0.09), "front_upper.L"),
    "front_foot.L": ((0.15, -0.25, 0.09), (0.15, -0.31, 0.02), "front_lower.L"),
    "front_upper.R": ((-0.07, -0.20, 0.40), (-0.07, -0.22, 0.24), "chest"),
    "front_lower.R": ((-0.07, -0.22, 0.24), (-0.06, -0.26, 0.09), "front_upper.R"),
    "front_foot.R": ((-0.06, -0.26, 0.09), (-0.06, -0.34, 0.02), "front_lower.R"),
    "hind_upper.L": ((0.10, 0.20, 0.40), (0.12, 0.26, 0.24), "hips"),
    "hind_lower.L": ((0.12, 0.26, 0.24), (0.125, 0.26, 0.09), "hind_upper.L"),
    "hind_foot.L": ((0.125, 0.26, 0.09), (0.125, 0.20, 0.02), "hind_lower.L"),
    "hind_upper.R": ((-0.12, 0.18, 0.40), (-0.17, 0.22, 0.24), "hips"),
    "hind_lower.R": ((-0.17, 0.22, 0.24), (-0.17, 0.21, 0.09), "hind_upper.R"),
    "hind_foot.R": ((-0.17, 0.21, 0.09), (-0.17, 0.16, 0.02), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    if "--parts" in sys.argv:
        surface.paint(mesh)
        bpy.ops.wm.save_as_mainfile(filepath=dst + ".blend")
        sys.exit()
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.6, bob=0.01)
    attacks.make(arm, "bronzeguard")
    casts.make(arm, "bronzeguard")
    surface.plain(mesh)
    motion.save(dst)
