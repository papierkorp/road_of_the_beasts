"""thunderram: a colossal battle ram with four horns and an iron face plate. Its file from Tripo is a mesh and a texture
only, so the rig is made here (rig.py) along the measured legs, spine and tail; the clips Idle, Walk, Hit and Death
come from quadruped.py, Attack, Cast and Charge from attacks.py and casts.py (the charge of the Stormhorn).
Tripo made the tail long and thin with a tuft; the prompt asks for a short stub, so the tail is pulled in towards its
root first (`shorten_tail`).
The model looks along -y of the world (+z of the game): the game does not turn it. Its left is +x; its hind stands
further to the left than its front.
blender -b --python raw/blender/thunderram.py -- raw/models/thunderram_original.glb <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Vector

import attacks
import casts
import motion
import quadruped
import rig
import surface

BONES = {
    "hips": ((0.12, 0.30, 0.50), (0.07, 0.12, 0.52), None),
    "spine": ((0.07, 0.12, 0.52), (0.03, -0.03, 0.53), "hips"),
    "chest": ((0.03, -0.03, 0.53), (0.0, -0.17, 0.52), "spine"),
    "neck": ((0.0, -0.17, 0.52), (-0.02, -0.28, 0.50), "chest"),
    "head": ((-0.02, -0.28, 0.50), (-0.04, -0.46, 0.42), "neck"),
    "tail_01": ((0.20, 0.38, 0.46), (0.215, 0.41, 0.41), "hips"),
    "tail_02": ((0.215, 0.41, 0.41), (0.225, 0.43, 0.36), "tail_01"),
    "front_upper.L": ((0.07, -0.13, 0.42), (0.08, -0.10, 0.22), "chest"),
    "front_lower.L": ((0.08, -0.10, 0.22), (0.077, -0.12, 0.08), "front_upper.L"),
    "front_foot.L": ((0.077, -0.12, 0.08), (0.08, -0.18, 0.01), "front_lower.L"),
    "front_upper.R": ((-0.11, -0.09, 0.42), (-0.127, -0.07, 0.22), "chest"),
    "front_lower.R": ((-0.127, -0.07, 0.22), (-0.127, -0.09, 0.08), "front_upper.R"),
    "front_foot.R": ((-0.127, -0.09, 0.08), (-0.13, -0.14, 0.01), "front_lower.R"),
    "hind_upper.L": ((0.20, 0.28, 0.45), (0.22, 0.30, 0.22), "hips"),
    "hind_lower.L": ((0.22, 0.30, 0.22), (0.226, 0.30, 0.08), "hind_upper.L"),
    "hind_foot.L": ((0.226, 0.30, 0.08), (0.225, 0.26, 0.01), "hind_lower.L"),
    "hind_upper.R": ((0.04, 0.30, 0.45), (0.044, 0.33, 0.22), "hips"),
    "hind_lower.R": ((0.044, 0.33, 0.22), (0.027, 0.32, 0.08), "hind_upper.R"),
    "hind_foot.R": ((0.027, 0.32, 0.08), (0.022, 0.28, 0.01), "hind_lower.R"),
}
TAIL = ("tail_01", "tail_02")
ROOT_OF_TAIL = Vector((0.20, 0.38, 0.46))

attacks.STYLES["thunderram"] = attacks.stormhorn
casts.STYLES["thunderram"] = casts.stormhorn
casts.WIND["thunderram"] = 0.2


def shorten_tail(mesh, keep=0.03, rest=0.3):
    """Every point of the tail (behind the rump, above the hooves) comes nearer to the root of the tail: the first
    `keep` of the way stays, the rest shrinks to `rest` of its length."""
    moved = 0
    for v in mesh.data.vertices:
        p = mesh.matrix_world @ v.co
        if p.y <= 0.385 or p.z <= 0.15:
            continue
        d = p - ROOT_OF_TAIL
        if d.length > keep:
            p = ROOT_OF_TAIL + d.normalized() * (keep + (d.length - keep) * rest)
            v.co = mesh.matrix_world.inverted() @ p
            moved += 1
    print("tail points moved:", moved)


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    shorten_tail(mesh)
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    quadruped.build(arm, TAIL, stride=0.5)
    attacks.make(arm, "thunderram")
    casts.make(arm, "thunderram")
    motion.save(dst)
