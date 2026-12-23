"""gloomcap: a hulking, squat mushroom creature, a wide dome cap (the bone `crown`) whose rim hangs low over its face,
a thick trunk of knotted fungus and roots, heavy arms with claws and short root legs. Its file from Tripo is a mesh
and a texture only, so the rig is made here: the bones are set by hand along the measured trunk, arms and legs, the
cap sits on a bone of its own over the head, the weights come from the distance of every point to the bones along the
surface (rig.py), and the clips Idle, Walk, Hit and Death are made (golem.py); Attack, Cast and Charge come from
attacks.py and casts.py.
The model looks along -y of the world (+z of the game); its head lies above its hips, so the game does not turn it.
The cap is wider than the body (0.7 deep, 0.75 wide), the face lies under its front rim.
blender -b --python tools/blender/gloomcap.py -- <mesh.glb> <out.glb>"""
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
    "hips": ((0.0, 0.02, 0.30), (0.0, 0.02, 0.36), None),
    "spine": ((0.0, 0.02, 0.36), (0.0, 0.0, 0.46), "hips"),
    "chest": ((0.0, 0.0, 0.46), (0.0, -0.04, 0.52), "spine"),
    "neck": ((0.0, -0.04, 0.52), (0.0, -0.10, 0.54), "chest"),
    "head": ((0.0, -0.10, 0.54), (0.0, -0.14, 0.64), "neck"),
    "crown": ((0.0, -0.02, 0.66), (0.0, 0.0, 0.96), "head"),
    "upperarm.L": ((-0.30, 0.0, 0.50), (-0.42, 0.02, 0.36), "chest"),
    "forearm.L": ((-0.42, 0.02, 0.36), (-0.44, 0.0, 0.25), "upperarm.L"),
    "hand.L": ((-0.44, 0.0, 0.25), (-0.43, -0.04, 0.15), "forearm.L"),
    "upperarm.R": ((0.30, 0.0, 0.50), (0.42, 0.02, 0.36), "chest"),
    "forearm.R": ((0.42, 0.02, 0.36), (0.44, 0.0, 0.25), "upperarm.R"),
    "hand.R": ((0.44, 0.0, 0.25), (0.43, -0.04, 0.15), "forearm.R"),
    "thigh.L": ((-0.14, 0.02, 0.32), (-0.15, 0.0, 0.17), "hips"),
    "shin.L": ((-0.15, 0.0, 0.17), (-0.15, -0.01, 0.06), "thigh.L"),
    "foot.L": ((-0.15, -0.01, 0.06), (-0.15, -0.13, 0.02), "shin.L"),
    "thigh.R": ((0.14, 0.02, 0.32), (0.15, 0.0, 0.17), "hips"),
    "shin.R": ((0.15, 0.0, 0.17), (0.15, -0.01, 0.06), "thigh.R"),
    "foot.R": ((0.15, -0.01, 0.06), (0.15, -0.13, 0.02), "shin.R"),
}


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    golem.plain_names("gloomcap")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    golem.build_clips(arm)
    attacks.make(arm, "gloomcap")
    casts.make(arm, "gloomcap")
    motion.save(dst)
