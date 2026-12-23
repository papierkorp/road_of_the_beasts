"""tombwarrior: a terracotta soldier of an emperor's tomb, cracked clay armour, a topknot, one arm of solid dark shadow
(.L, to the left of its front view) and a bronze halberd held upright in the other hand (.R). Its file from Tripo is a
mesh and a texture only, so the rig is made here: the bones are set by hand along the measured spine, arms and legs,
the halberd gets a bone of its own along its shaft, a child of the hand, the weights come from the distance of every
point to the bones along the surface (rig.py), and the clips Idle, Walk, Hit and Death are made (golem.py); Attack,
Cast and Charge come from attacks.py and casts.py.
The model looks along -y of the world (+z of the game); its head lies above its hips, so the game does not turn it.
Its middle lies a little to the left of the origin (x about -0.04), the halberd to the right of it.
blender -b --python tools/blender/tombwarrior.py -- <mesh.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import golem
import motion
import rig

# bone: (head, tail, parent); x to the right of the model's front view is +x, its front is -y
BONES = {
    "hips": ((-0.04, 0.0, 0.40), (-0.04, 0.0, 0.47), None),
    "spine": ((-0.04, 0.0, 0.47), (-0.04, 0.0, 0.59), "hips"),
    "chest": ((-0.04, 0.0, 0.59), (-0.04, 0.0, 0.78), "spine"),
    "neck": ((-0.04, 0.0, 0.78), (-0.03, -0.01, 0.84), "chest"),
    "head": ((-0.03, -0.01, 0.84), (-0.03, 0.0, 0.98), "neck"),
    "upperarm.L": ((-0.24, 0.0, 0.72), (-0.32, 0.0, 0.50), "chest"),
    "forearm.L": ((-0.32, 0.0, 0.50), (-0.33, 0.0, 0.31), "upperarm.L"),
    "hand.L": ((-0.33, 0.0, 0.31), (-0.31, -0.02, 0.17), "forearm.L"),
    "upperarm.R": ((0.17, 0.0, 0.73), (0.22, 0.0, 0.61), "chest"),
    "forearm.R": ((0.22, 0.0, 0.61), (0.27, -0.04, 0.53), "upperarm.R"),
    "hand.R": ((0.27, -0.04, 0.53), (0.28, -0.05, 0.46), "forearm.R"),
    "halberd": ((0.29, -0.01, 0.03), (0.29, -0.01, 0.98), "hand.R"),
    "thigh.L": ((-0.19, 0.0, 0.41), (-0.19, -0.01, 0.22), "hips"),
    "shin.L": ((-0.19, -0.01, 0.22), (-0.19, -0.02, 0.06), "thigh.L"),
    "foot.L": ((-0.19, -0.02, 0.06), (-0.19, -0.12, 0.02), "shin.L"),
    "thigh.R": ((0.11, 0.0, 0.41), (0.11, -0.01, 0.22), "hips"),
    "shin.R": ((0.11, -0.01, 0.22), (0.11, -0.02, 0.06), "thigh.R"),
    "foot.R": ((0.11, -0.02, 0.06), (0.11, -0.12, 0.02), "shin.R"),
}


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    golem.plain_names("tombwarrior")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    golem.build_clips(arm)
    attacks.make(arm, "tombwarrior")
    casts.make(arm, "tombwarrior")
    motion.save(dst)
