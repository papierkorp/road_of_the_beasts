"""seedspinner: a thistle spirit. A thick thorny stem on a clump of roots carries a round seed head with two eyes and
four winged seeds around it; two broad thorny leaves stand out from the stem like arms. It has no legs. Its file from
Tripo is a mesh and a texture only, so the rig is made here: the bones are set by hand along the measured stem,
leaves and seeds, the weights come from the distance of every point to the bones along the surface (rig.py), and the
clips Idle, Walk, Hit and Death are made; Attack, Cast and Charge come from attacks.py and casts.py.
The `hips` bone starts at the ground, so that a turn of it rocks the whole plant on its roots.
The model looks along -y of the world (+z of the game); its head lies straight above its hips, so the game does not
turn it.
blender -b --python tools/blender/seedspinner.py -- <mesh.glb> <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import rig

# bone: (head, tail, parent); x to the right of the model's front view is +x, its front is -y
BONES = {
    "hips": ((0.00, -0.07, 0.04), (0.00, -0.07, 0.16), None),
    "spine": ((0.00, -0.07, 0.16), (0.00, -0.05, 0.30), "hips"),
    "chest": ((0.00, -0.05, 0.30), (0.00, -0.03, 0.45), "spine"),
    "neck": ((0.00, -0.03, 0.45), (0.00, -0.01, 0.57), "chest"),
    "head": ((0.00, -0.01, 0.57), (0.00, 0.00, 0.93), "neck"),
    "leaf.L_a": ((-0.03, -0.03, 0.41), (-0.25, -0.03, 0.40), "chest"),
    "leaf.L_b": ((-0.25, -0.03, 0.40), (-0.44, -0.03, 0.18), "leaf.L_a"),
    "leaf.R_a": ((0.03, -0.03, 0.41), (0.25, -0.03, 0.40), "chest"),
    "leaf.R_b": ((0.25, -0.03, 0.40), (0.44, -0.03, 0.18), "leaf.R_a"),
    "seed.UL": ((-0.09, 0.04, 0.84), (-0.27, 0.04, 0.92), "head"),
    "seed.UR": ((0.09, 0.04, 0.84), (0.27, 0.04, 0.92), "head"),
    "seed.ML": ((-0.15, 0.07, 0.72), (-0.20, 0.07, 0.52), "head"),
    "seed.MR": ((0.15, 0.07, 0.72), (0.20, 0.07, 0.52), "head"),
}
LEAVES = ("leaf.L_a", "leaf.L_b", "leaf.R_a", "leaf.R_b")
SEEDS = ("seed.UL", "seed.UR", "seed.ML", "seed.MR")


def build_clips(arm):
    up = motion.up_in_armature(arm)
    idle = rig.make_idle(arm)
    motion.sway(arm, idle, {
        "spine": (0.0, 1.5, 0.0, 1.0), "chest": (0.0, 1.8, 0.5, 1.5), "neck": (0.0, 1.5, 0.9, 1.5),
        "head": (0.0, 2.0, 1.3, 2.0),
        "leaf.L_a": (0.0, 0.0, 0.0, 2.0), "leaf.R_a": (0.0, 0.0, 0.0, -2.0),
        "leaf.L_b": (0.0, 0.0, 0.8, 4.0), "leaf.R_b": (0.0, 0.0, 0.8, -4.0),
        "seed.UL": (0.0, 3.0, 1.8, 3.0), "seed.UR": (0.0, 3.0, 2.2, 3.0),
        "seed.ML": (0.0, 3.0, 2.6, 3.0), "seed.MR": (0.0, 3.0, 3.0, 3.0)})
    walk = motion.still(arm, "Idle", "Walk", 24)
    # the plant rocks from one root to the other: the stem leans from side to side, the leaves and seeds follow late
    motion.sway(arm, walk, {
        "hips": (0.0, 0.0, 0.0, 8.0), "spine": (3.0, 2.0, 0.5, 6.0), "chest": (2.0, 2.0, 0.9, 5.0),
        "neck": (0.0, 2.0, 1.2, 4.0), "head": (-2.0, 3.0, 1.5, 4.0),
        "leaf.L_a": (0.0, 0.0, 0.0, 6.0), "leaf.R_a": (0.0, 0.0, 0.0, -6.0),
        "leaf.L_b": (0.0, 0.0, 1.0, 10.0), "leaf.R_b": (0.0, 0.0, 1.0, -10.0),
        "seed.UL": (0.0, 5.0, 2.0, 5.0), "seed.UR": (0.0, 5.0, 2.4, 5.0),
        "seed.ML": (0.0, 5.0, 2.8, 5.0), "seed.MR": (0.0, 5.0, 3.2, 5.0)}, cycles=2)
    motion.move(arm, walk, "hips", lambda t: up * 0.012 * math.sin(4 * math.pi * t + 1.0))
    motion.posed(arm, "Idle", "Hit", 18, {
        "hips": {"lean": attacks.rest((0.2, -6), (0.45, -2))},
        "spine": {"lean": attacks.rest((0.2, -10), (0.45, -4))},
        "chest": {"lean": attacks.rest((0.2, -8))},
        "head": {"lean": attacks.rest((0.2, -14), (0.5, -5))},
        "leaf.L_a": {"roll": attacks.rest((0.2, 14 * _lift(arm, "leaf.L_a")))},
        "leaf.R_a": {"roll": attacks.rest((0.2, 14 * _lift(arm, "leaf.R_a")))},
        "seed.UL": {"lean": attacks.rest((0.2, 25), (0.5, -10))}, "seed.UR": {"lean": attacks.rest((0.2, 25), (0.5, -10))},
        "seed.ML": {"lean": attacks.rest((0.2, 25), (0.5, -10))}, "seed.MR": {"lean": attacks.rest((0.2, 25), (0.5, -10))},
    }, root={"ahead": attacks.rest((0.2, 0.03))})
    # Death: the stem bends over from the roots, the leaves droop, and it lies still
    keep = lambda *keys: [(0, 0)] + list(keys)
    droop = lambda n: {"roll": keep((0.5, -45 * _lift(arm, n)), (1, -60 * _lift(arm, n)))}
    bones = {
        "hips": {"lean": keep((0.5, 45), (1, 78))}, "spine": {"lean": keep((0.6, 15), (1, 22))},
        "chest": {"lean": keep((0.6, 12), (1, 18))}, "neck": {"lean": keep((0.7, 10), (1, 14))},
        "head": {"lean": keep((0.8, 10), (1, 14))},
    }
    for n in LEAVES:
        bones[n] = droop(n)
    for n in SEEDS:
        bones[n] = {"lean": keep((0.6, 30), (1, 20))}
    motion.posed(arm, "Idle", "Death", 36, bones, root={"ahead": keep((0.5, 0.02), (1, 0.05))})


def _lift(arm, name):
    """+1 or -1: the sign of a roll about the front that lifts the bone `name` out to its side."""
    return motion.flap_sign(arm, name, motion.forward(arm))


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "seedspinner")
    casts.make(arm, "seedspinner")
    motion.save(dst)
