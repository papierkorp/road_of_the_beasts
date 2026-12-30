"""dreamtapir: the dream-eater, a heavy night beast with the body of a bear, a short trunk and the legs of a tiger. Its
file from Tripo is a mesh and a texture only, so the rig is made here (rig.py) along the measured legs, spine and tail;
the clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast and Charge from attacks.py and casts.py (the
pounce of the Gloomstalker).
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x.
blender -b --python raw/blender/dreamtapir.py -- raw/models/dreamtapir_original.glb <out.glb>"""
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
    "hips": ((0.0, 0.24, 0.38), (0.0, 0.10, 0.40), None),
    "spine": ((0.0, 0.10, 0.40), (0.0, -0.04, 0.40), "hips"),
    "chest": ((0.0, -0.04, 0.40), (0.0, -0.17, 0.40), "spine"),
    "neck": ((0.0, -0.17, 0.40), (0.01, -0.27, 0.38), "chest"),
    "head": ((0.01, -0.27, 0.38), (0.04, -0.47, 0.28), "neck"),
    "tail_01": ((0.0, 0.30, 0.42), (0.02, 0.37, 0.34), "hips"),
    "tail_02": ((0.02, 0.37, 0.34), (0.02, 0.42, 0.22), "tail_01"),
    "tail_03": ((0.02, 0.42, 0.22), (0.02, 0.47, 0.10), "tail_02"),
    "front_upper.L": ((0.08, -0.12, 0.34), (0.085, -0.09, 0.17), "chest"),
    "front_lower.L": ((0.085, -0.09, 0.17), (0.078, -0.11, 0.07), "front_upper.L"),
    "front_foot.L": ((0.078, -0.11, 0.07), (0.082, -0.18, 0.01), "front_lower.L"),
    "front_upper.R": ((-0.08, -0.12, 0.34), (-0.093, -0.10, 0.17), "chest"),
    "front_lower.R": ((-0.093, -0.10, 0.17), (-0.08, -0.11, 0.07), "front_upper.R"),
    "front_foot.R": ((-0.08, -0.11, 0.07), (-0.076, -0.18, 0.01), "front_lower.R"),
    "hind_upper.L": ((0.08, 0.20, 0.36), (0.09, 0.22, 0.17), "hips"),
    "hind_lower.L": ((0.09, 0.22, 0.17), (0.083, 0.25, 0.07), "hind_upper.L"),
    "hind_foot.L": ((0.083, 0.25, 0.07), (0.095, 0.18, 0.01), "hind_lower.L"),
    "hind_upper.R": ((-0.07, 0.20, 0.36), (-0.076, 0.223, 0.17), "hips"),
    "hind_lower.R": ((-0.076, 0.223, 0.17), (-0.072, 0.255, 0.07), "hind_upper.R"),
    "hind_foot.R": ((-0.072, 0.255, 0.07), (-0.088, 0.18, 0.01), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02", "tail_03")

attacks.STYLES["dreamtapir"] = attacks.gloomstalker
casts.STYLES["dreamtapir"] = casts.gloomstalker
casts.WIND["dreamtapir"] = 0.2

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.5)
    attacks.make(arm, "dreamtapir")
    casts.make(arm, "dreamtapir")
    motion.save(dst)
