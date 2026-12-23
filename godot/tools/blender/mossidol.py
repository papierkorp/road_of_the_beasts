"""mossidol: a fallen forest idol risen again, a round-bellied figure of stone and wood wrapped in roots and vines,
a wide grin, a small shrine roof on its head (the bone `crown`) and heavy fists. Its file from Tripo is a mesh and a
texture only, so the rig is made here: the bones are set by hand along the measured spine, arms and legs, the weights
come from the distance of every point to the bones along the surface (rig.py), and the clips Idle, Walk, Hit and
Death are made (golem.py); Attack, Cast and Charge come from attacks.py and casts.py.
The model looks along -y of the world (+z of the game); its head lies above its hips, so the game does not turn it.
blender -b --python tools/blender/mossidol.py -- <mesh.glb> <out.glb>"""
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
    "hips": ((0.0, 0.0, 0.34), (0.0, 0.0, 0.42), None),
    "spine": ((0.0, 0.01, 0.42), (0.0, 0.02, 0.56), "hips"),
    "chest": ((0.0, 0.02, 0.56), (0.0, 0.0, 0.72), "spine"),
    "neck": ((0.0, 0.0, 0.72), (0.0, -0.06, 0.79), "chest"),
    "head": ((0.0, -0.06, 0.79), (0.0, -0.09, 0.90), "neck"),
    "crown": ((0.0, -0.09, 0.90), (0.0, -0.09, 0.98), "head"),
    "upperarm.L": ((-0.28, 0.0, 0.62), (-0.38, 0.0, 0.46), "chest"),
    "forearm.L": ((-0.38, 0.0, 0.46), (-0.37, -0.02, 0.31), "upperarm.L"),
    "hand.L": ((-0.37, -0.02, 0.31), (-0.36, -0.04, 0.16), "forearm.L"),
    "upperarm.R": ((0.28, 0.0, 0.62), (0.38, 0.0, 0.46), "chest"),
    "forearm.R": ((0.38, 0.0, 0.46), (0.37, -0.02, 0.31), "upperarm.R"),
    "hand.R": ((0.37, -0.02, 0.31), (0.36, -0.04, 0.16), "forearm.R"),
    "thigh.L": ((-0.12, 0.0, 0.38), (-0.17, -0.01, 0.20), "hips"),
    "shin.L": ((-0.17, -0.01, 0.20), (-0.17, -0.03, 0.07), "thigh.L"),
    "foot.L": ((-0.17, -0.03, 0.07), (-0.17, -0.13, 0.02), "shin.L"),
    "thigh.R": ((0.12, 0.0, 0.38), (0.17, -0.01, 0.20), "hips"),
    "shin.R": ((0.17, -0.01, 0.20), (0.17, -0.03, 0.07), "thigh.R"),
    "foot.R": ((0.17, -0.03, 0.07), (0.17, -0.13, 0.02), "shin.R"),
}


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    golem.plain_names("mossidol")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    golem.build_clips(arm)
    attacks.make(arm, "mossidol")
    casts.make(arm, "mossidol")
    motion.save(dst)
