"""ironmane: a war wolf with a ring of steel spikes and a chain collar round its neck and shoulders. Its file from Tripo
is a mesh and a texture only, so the rig is made here (rig.py): the bones are set by hand along the measured legs, spine
and tail, the weights come from the distance of every point to the bones along the surface; the clips Idle, Walk, Hit
and Death come from quadruped.py, Attack, Cast and Charge from attacks.py and casts.py.
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/ironmane.py -- <mesh.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import quadruped
import rig

# bone: (head, tail, parent); the front is -y, the left of the wolf is +x
BONES = {
    "hips": ((0.0, 0.36, 0.52), (0.0, 0.22, 0.54), None),
    "spine": ((0.0, 0.22, 0.54), (0.0, 0.04, 0.54), "hips"),
    "chest": ((0.0, 0.04, 0.54), (0.0, -0.16, 0.56), "spine"),
    "neck": ((0.0, -0.16, 0.56), (0.0, -0.33, 0.52), "chest"),
    "head": ((0.0, -0.33, 0.52), (0.0, -0.49, 0.40), "neck"),
    "chain": ((0.0, -0.30, 0.40), (0.0, -0.33, 0.27), "chest"),
    "tail_01": ((0.0, 0.37, 0.50), (0.0, 0.43, 0.38), "hips"),
    "tail_02": ((0.0, 0.43, 0.38), (0.0, 0.47, 0.26), "tail_01"),
    "tail_03": ((0.0, 0.47, 0.26), (0.0, 0.49, 0.12), "tail_02"),
    "front_upper.L": ((0.12, -0.23, 0.55), (0.085, -0.17, 0.33), "chest"),
    "front_lower.L": ((0.085, -0.17, 0.33), (0.07, -0.17, 0.12), "front_upper.L"),
    "front_foot.L": ((0.07, -0.17, 0.12), (0.10, -0.27, 0.015), "front_lower.L"),
    "front_upper.R": ((-0.12, -0.25, 0.55), (-0.075, -0.15, 0.30), "chest"),
    "front_lower.R": ((-0.075, -0.15, 0.30), (-0.065, -0.18, 0.12), "front_upper.R"),
    "front_foot.R": ((-0.065, -0.18, 0.12), (-0.095, -0.28, 0.015), "front_lower.R"),
    "hind_upper.L": ((0.10, 0.35, 0.52), (0.11, 0.28, 0.30), "hips"),
    "hind_lower.L": ((0.11, 0.28, 0.30), (0.09, 0.385, 0.17), "hind_upper.L"),
    "hind_foot.L": ((0.09, 0.385, 0.17), (0.145, 0.26, 0.015), "hind_lower.L"),
    "hind_upper.R": ((-0.10, 0.35, 0.52), (-0.08, 0.33, 0.30), "hips"),
    "hind_lower.R": ((-0.08, 0.33, 0.30), (-0.10, 0.43, 0.18), "hind_upper.R"),
    "hind_foot.R": ((-0.10, 0.43, 0.18), (-0.15, 0.37, 0.015), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    # the chain: only the rust-coloured points hang from the chain bone, the fur of the chest stays with the chest
    rig.limit_to_color(mesh, "chain", lambda r, g, b: r > 1.25 * b and r > 0.12, "chest")
    arm.animation_data_create()
    quadruped.build(arm, TAIL, extras={"chain": (0.0, 5.0, 0.8, 2.0)})
    attacks.make(arm, "ironmane")
    casts.make(arm, "ironmane")
    motion.save(dst)
