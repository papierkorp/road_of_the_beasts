"""stoneward: a squat guardian golem of grey stone blocks bound with bronze bands, a ward seal on its chest, a helmet
for a head and arms like gate pillars. Its file from Tripo is a mesh and a texture only, so the rig is made here: the
bones are set by hand along the measured spine, arms and legs, the weights come from the distance of every point to
the bones along the surface (rig.py), and the clips Idle, Walk, Hit and Death are made (golem.py); Attack, Cast and
Charge come from attacks.py and casts.py.
The model looks along -y of the world (+z of the game); its head lies above its hips, so the game does not turn it.
blender -b --python tools/blender/stoneward.py -- <mesh.glb> <out.glb>"""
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
    "hips": ((0.0, -0.01, 0.30), (0.0, -0.01, 0.38), None),
    "spine": ((0.0, -0.01, 0.38), (0.0, -0.01, 0.50), "hips"),
    "chest": ((0.0, -0.01, 0.50), (0.0, -0.02, 0.76), "spine"),
    "neck": ((0.0, -0.02, 0.76), (0.0, -0.03, 0.84), "chest"),
    "head": ((0.0, -0.03, 0.84), (0.0, -0.04, 0.97), "neck"),
    "upperarm.L": ((-0.33, 0.0, 0.68), (-0.37, 0.0, 0.46), "chest"),
    "forearm.L": ((-0.37, 0.0, 0.46), (-0.38, -0.03, 0.27), "upperarm.L"),
    "hand.L": ((-0.38, -0.03, 0.27), (-0.38, -0.06, 0.11), "forearm.L"),
    "upperarm.R": ((0.33, 0.0, 0.68), (0.37, 0.0, 0.46), "chest"),
    "forearm.R": ((0.37, 0.0, 0.46), (0.38, -0.03, 0.27), "upperarm.R"),
    "hand.R": ((0.38, -0.03, 0.27), (0.38, -0.06, 0.11), "forearm.R"),
    "thigh.L": ((-0.12, -0.01, 0.34), (-0.14, -0.02, 0.18), "hips"),
    "shin.L": ((-0.14, -0.02, 0.18), (-0.14, -0.04, 0.06), "thigh.L"),
    "foot.L": ((-0.14, -0.04, 0.06), (-0.14, -0.14, 0.02), "shin.L"),
    "thigh.R": ((0.12, -0.01, 0.34), (0.14, -0.02, 0.18), "hips"),
    "shin.R": ((0.14, -0.02, 0.18), (0.14, -0.04, 0.06), "thigh.R"),
    "foot.R": ((0.14, -0.04, 0.06), (0.14, -0.14, 0.02), "shin.R"),
}


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    golem.plain_names("stoneward")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    golem.build_clips(arm)
    attacks.make(arm, "stoneward")
    casts.make(arm, "stoneward")
    motion.save(dst)
