"""galewing: a falcon that stands on two thin legs, with a crest and two very long tail feathers. Its file from Tripo
is a mesh and a texture only, so the rig is made here: the bones are set by hand along the measured body, wings, legs
and tail, the weights come from the distance of every point to the bones along the surface (rig.py), and the clips
Idle, Walk, Hit and Death are made; Attack, Cast and Charge come from attacks.py and casts.py.
It stands on the ground (a bird with legs, as the raincrane does). The model looks along -y of the world (+z of the
game); its head lies close to above its hips, so the game does not turn it.
blender -b --python raw/blender/galewing.py -- <mesh.glb> <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Vector

import attacks
import casts
import motion
import rig
import surface

# bone: (head, tail, parent); x to the right of the model's front view is +x, its front is -y; ".L" lies at -x
BONES = {
    "hips": ((0.00, -0.19, 0.19), (0.00, -0.29, 0.34), None),
    "chest": ((0.00, -0.29, 0.34), (0.00, -0.36, 0.47), "hips"),
    "neck": ((0.00, -0.36, 0.47), (0.00, -0.38, 0.54), "chest"),
    "head": ((0.00, -0.38, 0.54), (0.00, -0.41, 0.64), "neck"),
    "tail_0": ((0.00, -0.13, 0.15), (0.00, 0.02, 0.07), "hips"),
    "tail_1": ((0.00, 0.02, 0.07), (0.00, 0.24, 0.07), "tail_0"),
    "tail_2": ((0.00, 0.24, 0.07), (0.00, 0.49, 0.19), "tail_1"),
    "wing_upper.L": ((-0.09, -0.30, 0.46), (-0.28, -0.30, 0.44), "chest"),
    "wing_fore.L": ((-0.28, -0.30, 0.44), (-0.35, -0.21, 0.27), "wing_upper.L"),
    "wing_hand.L": ((-0.35, -0.21, 0.27), (-0.40, -0.10, 0.05), "wing_fore.L"),
    "wing_upper.R": ((0.09, -0.30, 0.46), (0.28, -0.30, 0.44), "chest"),
    "wing_fore.R": ((0.28, -0.30, 0.44), (0.35, -0.21, 0.27), "wing_upper.R"),
    "wing_hand.R": ((0.35, -0.21, 0.27), (0.40, -0.10, 0.05), "wing_fore.R"),
    "thigh.L": ((-0.065, -0.25, 0.19), (-0.075, -0.26, 0.13), "hips"),
    "shin.L": ((-0.075, -0.26, 0.13), (-0.085, -0.28, 0.05), "thigh.L"),
    "foot.L": ((-0.085, -0.28, 0.05), (-0.093, -0.34, 0.01), "shin.L"),
    "thigh.R": ((0.065, -0.25, 0.19), (0.075, -0.26, 0.13), "hips"),
    "shin.R": ((0.075, -0.26, 0.13), (0.085, -0.28, 0.05), "thigh.R"),
    "foot.R": ((0.085, -0.28, 0.05), (0.093, -0.34, 0.01), "shin.R"),
}
WINGS = ("wing_upper", "wing_fore", "wing_hand")


def smooth(x, lo, hi):
    k = min(1.0, max(0.0, (x - lo) / (hi - lo)))
    return k * k * (3 - 2 * k)


def torso(z):
    """The share of hips, chest, neck and head at the height z of a point of the body: hats between their middles."""
    keys = (("hips", 0.24), ("chest", 0.40), ("neck", 0.50), ("head", 0.58))
    if z <= keys[0][1]:
        return {"hips": 1.0}
    for (a, za), (b, zb) in zip(keys, keys[1:]):
        if z <= zb:
            t = (z - za) / (zb - za)
            return {a: 1.0 - t, b: t}
    return {"head": 1.0}


def weights(mesh):
    """The weights by distance along the surface (rig.py), but the wings do not hold the middle of the back and the
    legs do not hold the belly: what they would hold goes to hips, chest, neck and head by height, else the back and the
    belly turn with a wing or a leg."""
    out = rig._by_distance(mesh, BONES)
    for v, w in zip(mesh.data.vertices, out):
        p = mesh.matrix_world @ v.co
        free = 0.0
        for n in list(w):
            keep = 1.0
            if n.startswith("wing_"):
                keep = smooth(abs(p.x), 0.07, 0.13)
            elif n.startswith("thigh."):
                keep = 1.0 - smooth(p.z, 0.17, 0.25)
            free += w[n] * (1.0 - keep)
            w[n] *= keep
        for n, share in torso(p.z).items():
            w[n] = w.get(n, 0.0) + free * share
    return out


def build_clips(arm):
    up = motion.up_in_armature(arm)
    ahead = motion.forward(arm)
    idle = rig.make_idle(arm)
    motion.sway(arm, idle, {
        "chest": (0.0, 1.5, 0.3, 0.0), "neck": (0.0, 2.0, 0.7, 2.0),
        "head": (0.0, 2.5, 1.2, 5.0),
        "tail_0": (0.0, 2.0, 1.0, 2.0), "tail_1": (0.0, 3.0, 1.5, 4.0), "tail_2": (0.0, 4.0, 2.0, 6.0),
        "wing_upper.L": (0.0, 0.0, 0.3, 1.5), "wing_upper.R": (0.0, 0.0, 0.3, -1.5),
        "wing_fore.L": (0.0, 0.0, 0.8, 2.0), "wing_fore.R": (0.0, 0.0, 0.8, -2.0)})
    motion.move(arm, idle, "hips", lambda t: up * 0.004 * math.sin(2 * math.pi * t))
    walk = motion.still(arm, "Idle", "Walk", 24)
    motion.sway(arm, walk, {
        "hips": (0.0, 0.0, 0.0, 4.0), "chest": (2.0, 2.0, 0.9, -4.0),
        "neck": (-4.0, 6.0, 1.0, 0.0), "head": (-4.0, 6.0, 1.6, 0.0),
        "thigh.L": (0.0, 26.0, 0.0, 0.0), "thigh.R": (0.0, 26.0, math.pi, 0.0),
        "shin.L": (12.0, 18.0, math.pi / 2, 0.0), "shin.R": (12.0, 18.0, 3 * math.pi / 2, 0.0),
        "foot.L": (0.0, 12.0, math.pi / 2, 0.0), "foot.R": (0.0, 12.0, 3 * math.pi / 2, 0.0),
        "tail_0": (0.0, 3.0, 1.2, 3.0), "tail_1": (0.0, 4.0, 1.8, 5.0), "tail_2": (0.0, 5.0, 2.4, 7.0),
        "wing_upper.L": (0.0, 0.0, 0.0, 2.0), "wing_upper.R": (0.0, 0.0, 0.0, -2.0)}, cycles=1)
    motion.move(arm, walk, "hips", lambda t: up * 0.014 * math.sin(4 * math.pi * t + 1.0))
    # Hit: the chest and head fly back, the wings jerk out, the model is pushed back a little
    lift = {n + s: motion.flap_sign(arm, n + s, ahead) for n in WINGS for s in (".L", ".R")}
    hit = {"chest": {"lean": attacks.rest((0.2, -14), (0.45, -6))},
           "neck": {"lean": attacks.rest((0.2, -8))}, "head": {"lean": attacks.rest((0.2, -16), (0.5, -5))},
           "tail_0": {"lean": attacks.rest((0.2, 10))}, "tail_1": {"lean": attacks.rest((0.2, 10))}}
    for n, deg in (("wing_upper", 22), ("wing_fore", 14), ("wing_hand", 10)):
        for s in (".L", ".R"):
            hit[n + s] = {"roll": [(t, v * lift[n + s]) for t, v in attacks.rest((0.2, deg), (0.5, deg * 0.4))]}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": attacks.rest((0.2, -0.05))})
    # Death: the legs give way, the bird sinks and pitches forward onto its chest, the wings drop open to the sides,
    # the head sinks, the tail rises and twitches
    keep = lambda *keys: [(0, 0)] + list(keys)
    death = {
        "hips": {"lean": keep((0.5, 14), (1, 22))},
        "thigh.L": {"lean": keep((0.5, -55), (1, -60))}, "thigh.R": {"lean": keep((0.5, -55), (1, -60))},
        "shin.L": {"lean": keep((0.5, 75), (1, 80))}, "shin.R": {"lean": keep((0.5, 75), (1, 80))},
        "foot.L": {"lean": keep((0.5, -15), (1, -20))}, "foot.R": {"lean": keep((0.5, -15), (1, -20))},
        "chest": {"lean": keep((0.6, 20), (1, 30))},
        "neck": {"lean": keep((0.6, 18), (1, 28)), "side": keep((0.7, 10), (1, 14))},
        "head": {"lean": keep((0.6, 20), (1, 30))},
        "tail_0": {"lean": keep((0.6, -12), (1, -18))},
        "tail_1": {"side": keep((0.5, 6), (0.75, -5), (1, 3))}, "tail_2": {"side": keep((0.5, 10), (0.75, -8), (1, 4))},
    }
    for n, deg in (("wing_upper", 32), ("wing_fore", 22), ("wing_hand", 14)):
        for s in (".L", ".R"):
            death[n + s] = {"roll": [(0, 0), (0.45, deg * 0.9 * lift[n + s]), (1, deg * lift[n + s])]}
    motion.posed(arm, "Idle", "Death", 36, death, root={"ahead": keep((0.5, 0.05), (1, 0.1)), "up": keep((0.5, -0.04), (1, -0.06))})


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)      # metal 0, roughness 0.9, no map of them: the game shows a model matt
    rig.POWER = 2.0          # softer borders than the default: the feathers of the body, the wings and the legs overlap
    arm = rig.make_rig(mesh, BONES, weights(mesh))
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "galewing")
    casts.make(arm, "galewing")
    motion.save(dst)
