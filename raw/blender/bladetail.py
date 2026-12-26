"""bladetail: a wingless drake in scale armour, with a long neck, horns and a long tail that curls up and ends in a sword
blade; a bronze chain winds round one hind leg. Its file from Tripo is a mesh and a texture only, so the rig is made here
(rig.py): the bones are set by hand along the measured legs, spine and tail, the weights come from the distance of every
point to the bones along the surface; the clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast and
Charge from attacks.py and casts.py.
The model looks along -x of the world; the game turns it by its bones `hips` and `head`. Its left is -y.
blender -b --python raw/blender/bladetail.py -- <mesh.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import quadruped
import rig

# bone: (head, tail, parent); the front is -x, the left of the drake is -y
BONES = {
    "hips": ((0.10, 0.0, 0.40), (0.0, 0.0, 0.42), None),
    "spine": ((0.0, 0.0, 0.42), (-0.12, 0.0, 0.43), "hips"),
    "chest": ((-0.12, 0.0, 0.43), (-0.24, 0.0, 0.44), "spine"),
    "neck_01": ((-0.24, 0.0, 0.44), (-0.31, 0.0, 0.54), "chest"),
    "neck_02": ((-0.31, 0.0, 0.54), (-0.37, 0.0, 0.62), "neck_01"),
    "head": ((-0.37, 0.0, 0.62), (-0.49, 0.0, 0.60), "neck_02"),
    "tail_01": ((0.10, -0.01, 0.36), (0.26, -0.10, 0.29), "hips"),
    "tail_02": ((0.26, -0.10, 0.29), (0.37, -0.17, 0.30), "tail_01"),
    "tail_03": ((0.37, -0.17, 0.30), (0.43, -0.13, 0.40), "tail_02"),
    "tail_04": ((0.43, -0.13, 0.40), (0.40, -0.07, 0.48), "tail_03"),
    "tail_05": ((0.40, -0.07, 0.48), (0.31, -0.01, 0.52), "tail_04"),
    "tail_06": ((0.31, -0.01, 0.52), (0.26, 0.03, 0.62), "tail_05"),
    "blade": ((0.26, 0.03, 0.62), (0.46, -0.12, 0.85), "tail_06"),
    "front_upper.L": ((-0.25, -0.05, 0.45), (-0.21, -0.075, 0.30), "chest"),
    "front_lower.L": ((-0.21, -0.075, 0.30), (-0.23, -0.10, 0.13), "front_upper.L"),
    "front_foot.L": ((-0.23, -0.10, 0.13), (-0.32, -0.13, 0.015), "front_lower.L"),
    "front_upper.R": ((-0.27, 0.07, 0.45), (-0.28, 0.15, 0.30), "chest"),
    "front_lower.R": ((-0.28, 0.15, 0.30), (-0.285, 0.15, 0.13), "front_upper.R"),
    "front_foot.R": ((-0.285, 0.15, 0.13), (-0.39, 0.14, 0.015), "front_lower.R"),
    "hind_upper.L": ((0.07, -0.07, 0.45), (0.06, -0.105, 0.30), "hips"),
    "hind_lower.L": ((0.06, -0.105, 0.30), (0.12, -0.10, 0.14), "hind_upper.L"),
    "hind_foot.L": ((0.12, -0.10, 0.14), (0.03, -0.13, 0.015), "hind_lower.L"),
    "hind_upper.R": ((0.06, 0.06, 0.45), (0.06, 0.11, 0.28), "hips"),
    "hind_lower.R": ((0.06, 0.11, 0.28), (0.10, 0.115, 0.14), "hind_upper.R"),
    "hind_foot.R": ((0.10, 0.115, 0.14), (0.0, 0.125, 0.015), "hind_lower.R"),
    "chain": ((0.14, -0.12, 0.10), (0.23, -0.157, 0.04), "hind_lower.L"),
}
TAIL = ("tail_01", "tail_02", "tail_03", "tail_04", "tail_05", "tail_06")


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    # the chain: only the golden points hang from the chain bone, the foot keeps its own
    rig.limit_to_color(mesh, "chain", lambda r, g, b: r > 0.35 and g > 0.2 and b < 0.6 * r and r > 1.2 * b, "hind_lower.L")
    arm.animation_data_create()
    quadruped.build(arm, TAIL, extras={"chain": (0.0, 6.0, 0.8, 3.0)}, tail_wave=0.6, stride=0.8,
                    neck=("neck_01", "neck_02"))
    attacks.make(arm, "bladetail")
    casts.make(arm, "bladetail")
    motion.save(dst)
