"""gloomstalker: a black panther of living shadow with a bone mask and one thick curl of shadow at the end of its tail.
Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py): the bones are set by hand along
the measured legs, spine and tail, the weights come from the distance of every point to the bones along the surface;
the clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast and Charge from attacks.py and casts.py.
The picture of the model shows no back, so the marks of the flank are carried over the haunches and the spine in the
texture (back_marks.py).
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/gloomstalker.py -- <mesh.glb> <out.glb> [--no-marks]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import back_marks
import casts
import motion
import quadruped
import rig

# bone: (head, tail, parent); the front is -y, the left of the panther is +x
BONES = {
    "hips": ((0.03, 0.26, 0.52), (0.05, 0.14, 0.54), None),
    "spine": ((0.05, 0.14, 0.54), (0.09, 0.0, 0.53), "hips"),
    "chest": ((0.09, 0.0, 0.53), (0.11, -0.17, 0.54), "spine"),
    "neck": ((0.11, -0.17, 0.54), (0.09, -0.33, 0.55), "chest"),
    "head": ((0.09, -0.33, 0.55), (0.08, -0.47, 0.50), "neck"),
    "tail_01": ((0.0, 0.27, 0.50), (-0.06, 0.33, 0.55), "hips"),
    "tail_02": ((-0.06, 0.33, 0.55), (-0.13, 0.38, 0.52), "tail_01"),
    "tail_03": ((-0.13, 0.38, 0.52), (-0.21, 0.43, 0.40), "tail_02"),
    "front_upper.L": ((0.20, -0.20, 0.50), (0.19, -0.21, 0.27), "chest"),
    "front_lower.L": ((0.19, -0.21, 0.27), (0.185, -0.23, 0.10), "front_upper.L"),
    "front_foot.L": ((0.185, -0.23, 0.10), (0.20, -0.30, 0.015), "front_lower.L"),
    "front_upper.R": ((0.05, -0.20, 0.50), (0.06, -0.21, 0.27), "chest"),
    "front_lower.R": ((0.06, -0.21, 0.27), (0.05, -0.23, 0.10), "front_upper.R"),
    "front_foot.R": ((0.05, -0.23, 0.10), (0.01, -0.29, 0.015), "front_lower.R"),
    "hind_upper.L": ((0.14, 0.17, 0.50), (0.13, 0.17, 0.30), "hips"),
    "hind_lower.L": ((0.13, 0.17, 0.30), (0.14, 0.21, 0.15), "hind_upper.L"),
    "hind_foot.L": ((0.14, 0.21, 0.15), (0.19, 0.13, 0.015), "hind_lower.L"),
    "hind_upper.R": ((0.0, 0.22, 0.50), (-0.08, 0.27, 0.30), "hips"),
    "hind_lower.R": ((-0.08, 0.27, 0.30), (-0.08, 0.30, 0.14), "hind_upper.R"),
    "hind_foot.R": ((-0.08, 0.30, 0.14), (-0.10, 0.25, 0.015), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")

# the marks on the back: scrolls on both haunches (y, z, radius, flip) and a row of diamonds along the spine
HAUNCH = {"left": [(0.12, 0.45, 0.055, 1), (0.02, 0.49, 0.04, 1)], "right": [(0.15, 0.45, 0.055, -1), (0.06, 0.49, 0.04, -1)]}
SPINE = (-0.12, 0.22, 0.06)


def centre_x(y):
    """The x of the spine at y (measured: the body bends to the left at the front)."""
    import numpy as np
    return np.interp(y, [-0.35, -0.2, 0.0, 0.2, 0.3], [0.10, 0.12, 0.09, 0.03, 0.0])


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    if "--no-marks" not in sys.argv:
        print("marks painted:", back_marks.paint(mesh, centre_x, HAUNCH, SPINE, 0.27))
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.55)
    attacks.make(arm, "gloomstalker")
    casts.make(arm, "gloomstalker")
    motion.save(dst)
