"""bellwarden: a guardian of grey stone with a five-tier pagoda for a torso, curved dark roofs with green bronze bells
hanging from them, long arms of stone blocks, clawed feet and a head of a pillar with a pale crystal. Its file from
Tripo is a mesh and a texture only, so the rig is made here: the bones are set by hand along the measured spine, arms
and legs, the weights come from the distance of every point to the bones along the surface (rig.py), and the clips
Idle, Walk, Hit and Death are made (golem.py); Attack, Cast and Charge come from attacks.py and casts.py (the style of
stoneward). The roofs and the bells hang on the spine and the hips, so the tiers sway as one.
The model looks along -y of the world (+z of the game); its head lies above its hips, so the game does not turn it.
blender -b --python raw/blender/bellwarden.py -- raw/models/bellwarden_original.glb <out.glb> [--parts]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import golem
import motion
import rig
import surface

# bone: (head, tail, parent); x to the right of the model's front view is +x, its front is -y
BONES = {
    "hips": ((0.0, 0.0, 0.27), (0.0, 0.0, 0.36), None),
    "spine": ((0.0, 0.0, 0.36), (0.0, 0.0, 0.55), "hips"),
    "chest": ((0.0, 0.0, 0.55), (0.0, 0.0, 0.74), "spine"),
    "neck": ((0.0, 0.0, 0.74), (0.0, 0.0, 0.80), "chest"),
    "head": ((0.0, 0.0, 0.80), (0.0, 0.0, 0.98), "neck"),
    "upperarm.L": ((-0.21, -0.03, 0.72), (-0.30, -0.03, 0.52), "chest"),
    "forearm.L": ((-0.30, -0.03, 0.52), (-0.34, -0.03, 0.36), "upperarm.L"),
    "hand.L": ((-0.34, -0.03, 0.36), (-0.35, -0.03, 0.25), "forearm.L"),
    "upperarm.R": ((0.21, -0.03, 0.72), (0.30, -0.03, 0.52), "chest"),
    "forearm.R": ((0.30, -0.03, 0.52), (0.34, -0.03, 0.36), "upperarm.R"),
    "hand.R": ((0.34, -0.03, 0.36), (0.35, -0.03, 0.25), "forearm.R"),
    "thigh.L": ((-0.10, -0.02, 0.27), (-0.10, -0.03, 0.15), "hips"),
    "shin.L": ((-0.10, -0.03, 0.15), (-0.10, -0.03, 0.06), "thigh.L"),
    "foot.L": ((-0.10, -0.03, 0.06), (-0.10, -0.12, 0.02), "shin.L"),
    "thigh.R": ((0.12, -0.02, 0.27), (0.12, -0.03, 0.15), "hips"),
    "shin.R": ((0.12, -0.03, 0.15), (0.12, -0.03, 0.06), "thigh.R"),
    "foot.R": ((0.12, -0.03, 0.06), (0.12, -0.12, 0.02), "shin.R"),
}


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
    golem.build_clips(arm)
    attacks.make(arm, "bellwarden")
    casts.make(arm, "bellwarden")
    surface.plain(mesh)
    motion.save(dst)
