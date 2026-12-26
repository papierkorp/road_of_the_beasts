"""galehound: a gaunt pale war hound with a red scarf round its neck, a crest of hackles and a curled tail. Its file from
Tripo is a mesh and a texture only, so the rig is made here (rig.py): the bones are set by hand along the measured legs,
spine and tail, the weights come from the distance of every point to the bones along the surface; the clips Idle, Walk,
Hit and Death come from quadruped.py, Attack, Cast and Charge from attacks.py and casts.py.
The model looks along -x of the world; the game turns it by its bones `hips` and `head`. Its left is -y.
blender -b --python raw/blender/galehound.py -- <mesh.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import quadruped
import rig

# bone: (head, tail, parent); the front is -x, the left of the hound is -y
BONES = {
    "hips": ((0.17, 0.0, 0.56), (0.08, 0.0, 0.60), None),
    "spine": ((0.08, 0.0, 0.60), (-0.05, 0.0, 0.60), "hips"),
    "chest": ((-0.05, 0.0, 0.60), (-0.20, 0.0, 0.53), "spine"),
    "neck": ((-0.20, 0.0, 0.53), (-0.31, 0.0, 0.45), "chest"),
    "head": ((-0.31, 0.0, 0.45), (-0.49, 0.0, 0.27), "neck"),
    "cloth": ((-0.29, -0.09, 0.42), (-0.27, -0.09, 0.24), "neck"),
    "tail_01": ((0.22, 0.02, 0.54), (0.33, 0.02, 0.44), "hips"),
    "tail_02": ((0.33, 0.02, 0.44), (0.40, 0.0, 0.38), "tail_01"),
    "tail_03": ((0.40, 0.0, 0.38), (0.455, 0.0, 0.33), "tail_02"),
    "front_upper.L": ((-0.17, -0.10, 0.47), (-0.22, -0.13, 0.28), "chest"),
    "front_lower.L": ((-0.22, -0.13, 0.28), (-0.25, -0.17, 0.10), "front_upper.L"),
    "front_foot.L": ((-0.25, -0.17, 0.10), (-0.31, -0.195, 0.02), "front_lower.L"),
    "front_upper.R": ((-0.14, 0.05, 0.47), (-0.135, 0.0, 0.28), "chest"),
    "front_lower.R": ((-0.135, 0.0, 0.28), (-0.095, 0.007, 0.08), "front_upper.R"),
    "front_foot.R": ((-0.095, 0.007, 0.08), (-0.19, 0.006, 0.015), "front_lower.R"),
    "hind_upper.L": ((0.21, -0.09, 0.52), (0.25, -0.09, 0.30), "hips"),
    "hind_lower.L": ((0.25, -0.09, 0.30), (0.31, -0.075, 0.13), "hind_upper.L"),
    "hind_foot.L": ((0.31, -0.075, 0.13), (0.36, -0.07, 0.015), "hind_lower.L"),
    "hind_upper.R": ((0.10, 0.08, 0.56), (0.125, 0.12, 0.33), "hips"),
    "hind_lower.R": ((0.125, 0.12, 0.33), (0.205, 0.16, 0.14), "hind_upper.R"),
    "hind_foot.R": ((0.205, 0.16, 0.14), (0.07, 0.19, 0.015), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    # the scarf: only the red points hang from the cloth bone, the rest of the head and neck stays with its own
    rig.limit_to_color(mesh, "cloth", lambda r, g, b: r > 1.5 * g and r > 0.25 and r > 1.5 * b, "neck",
                       where=lambda p: p.x > -0.36)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, extras={"cloth": (0.0, 8.0, 0.8, 4.0)}, stride=0.7)
    attacks.make(arm, "galehound")
    casts.make(arm, "galehound")
    motion.save(dst)
