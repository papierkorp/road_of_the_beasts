"""stormwillow: a lightning-struck willow that walks on its roots, a trunk split by a scar, a face in the bark with a
glowing hollow, nine heavy branches that hang from the crown and end in clumps of dark leaves. Its file from Tripo is
a mesh and a texture only, so the rig is made here (rig.py): bones along the trunk (hips, spine, chest, neck, head),
two root legs (thigh, shin, foot), and for every clump a chain of three bones from the crown out along the branch and
down through its stem and its clump; the places of the clumps are measured (CLUMPS). The weights come from the
distance of every point to the bones along the surface; the few pieces that touch nothing (leaf clumps that hang free)
take them by the straight line. Idle: the trunk breathes, the branches sway each in its own phase. Walk: the root legs
step, the trunk leans, the branches swing. Hit: it recoils. Death: it topples forward. Attack (a whirl of the branches),
Cast and Charge come from attacks.py and casts.py. The model looks along -y of the world (the face); its head lies above
its hips, so the game does not turn it.
blender -b --python raw/blender/stormwillow.py -- raw/models/stormwillow_original.glb <out.glb> [--parts]"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import rig
import surface

CROWN = (0.0, 0.0, 0.80)
# the middle (x, y) of every clump of leaves, seen from above
CLUMPS = [(-0.39, 0.08), (-0.36, -0.31), (0.32, -0.13), (0.27, 0.28), (-0.28, 0.26), (-0.26, -0.25), (0.13, 0.32),
          (-0.44, -0.10), (0.43, -0.01)]
BONES = {
    "hips": ((0.0, 0.0, 0.22), (0.0, 0.0, 0.32), None),
    "spine": ((0.0, 0.0, 0.32), (0.0, 0.0, 0.50), "hips"),
    "chest": ((0.0, 0.0, 0.50), (0.0, 0.0, 0.68), "spine"),
    "neck": ((0.0, 0.0, 0.68), (0.0, 0.0, 0.76), "chest"),
    "head": ((0.0, 0.0, 0.76), (0.0, 0.0, 1.0), "neck"),
}
for _s, _x in (("L", -1.0), ("R", 1.0)):
    BONES["thigh." + _s] = ((0.08 * _x, 0.0, 0.22), (0.17 * _x, -0.05, 0.12), "hips")
    BONES["shin." + _s] = ((0.17 * _x, -0.05, 0.12), (0.24 * _x, -0.08, 0.05), "thigh." + _s)
    BONES["foot." + _s] = ((0.24 * _x, -0.08, 0.05), (0.28 * _x, -0.12, 0.01), "shin." + _s)
for _k, (_cx, _cy) in enumerate(CLUMPS, 1):
    _p = (_cx * 0.55, _cy * 0.55, 0.88)
    BONES["branch_%d_a" % _k] = (CROWN, _p, "head")
    BONES["branch_%d_b" % _k] = (_p, (_cx, _cy, 0.60), "branch_%d_a" % _k)
    BONES["branch_%d_c" % _k] = ((_cx, _cy, 0.60), (_cx, _cy, 0.22), "branch_%d_b" % _k)
N = len(CLUMPS)


def each(part, keys):
    """The same keys for the bone `part` ('a', 'b' or 'c') of every branch; `keys` may be a function of k (1 … N)."""
    return {"branch_%d_%s" % (k, part): (keys(k) if callable(keys) else keys) for k in range(1, N + 1)}


def clips(arm):
    rest = attacks.rest
    up = motion.up_in_armature(arm)
    phase = lambda k: 0.7 * k
    idle = rig.make_idle(arm)
    sway = {"hips": (0.0, 1.0, 0.0, 1.5), "spine": (0.0, 1.2, 0.3, 0.0), "chest": (0.0, 1.5, 0.6, 1.0),
            "head": (0.0, 2.0, 0.9, 2.0)}
    for k in range(1, N + 1):
        sway["branch_%d_a" % k] = (0.0, 2.5, phase(k), 4.0)
        sway["branch_%d_b" % k] = (0.0, 5.0, phase(k) + 0.6, 4.0)
        sway["branch_%d_c" % k] = (0.0, 7.0, phase(k) + 1.2, 3.0)
    motion.sway(arm, idle, sway)
    motion.move(arm, idle, "hips", lambda t: up * 0.004 * math.sin(2 * math.pi * t))
    walk = motion.still(arm, "Idle", "Walk", 24)
    step = {"hips": (0.0, 0.0, 0.0, 4.0), "spine": (3.0, 2.0, 0.6, -3.0), "chest": (2.0, 2.0, 0.9, -2.5),
            "head": (-3.0, 2.5, 1.2, 0.0),
            "thigh.L": (0.0, 26.0, 0.0, 0.0), "thigh.R": (0.0, 26.0, math.pi, 0.0),
            "shin.L": (12.0, 14.0, math.pi / 2, 0.0), "shin.R": (12.0, 14.0, 3 * math.pi / 2, 0.0),
            "foot.L": (0.0, 10.0, math.pi / 2, 0.0), "foot.R": (0.0, 10.0, 3 * math.pi / 2, 0.0)}
    for k in range(1, N + 1):
        step["branch_%d_a" % k] = (0.0, 4.0, phase(k), 6.0)
        step["branch_%d_b" % k] = (0.0, 8.0, phase(k) + 0.6, 6.0)
        step["branch_%d_c" % k] = (0.0, 10.0, phase(k) + 1.2, 5.0)
    motion.sway(arm, walk, step, cycles=1)
    motion.move(arm, walk, "hips", lambda t: up * 0.016 * math.sin(4 * math.pi * t + 1.0))
    hit = {"hips": {"lean": rest((0.2, -8), (0.5, -2))}, "spine": {"lean": rest((0.2, -10), (0.5, -3))},
           "head": {"lean": rest((0.2, -14), (0.5, -4))}}
    for k in range(1, N + 1):
        s = 1 if k % 2 else -1
        hit["branch_%d_a" % k] = {"side": rest((0.2, 14 * s), (0.5, -5 * s))}
        hit["branch_%d_b" % k] = {"side": rest((0.2, 22 * s), (0.5, -8 * s))}
        hit["branch_%d_c" % k] = {"side": rest((0.25, 30 * s), (0.55, -10 * s))}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": rest((0.2, -0.05))})
    keep = lambda *keys: [(0, 0)] + list(keys)
    dead = {"hips": {"lean": keep((0.6, 40), (1, 78))}, "spine": {"lean": keep((0.6, 12), (1, 20))},
            "head": {"lean": keep((0.6, 15), (1, 25))},
            "thigh.L": {"lean": keep((0.5, -30), (1, -40))}, "thigh.R": {"lean": keep((0.5, -30), (1, -40))},
            "shin.L": {"lean": keep((0.5, 40), (1, 50))}, "shin.R": {"lean": keep((0.5, 40), (1, 50))}}
    for k in range(1, N + 1):
        dead["branch_%d_b" % k] = {"lean": keep((0.7, 25), (1, 30))}
        dead["branch_%d_c" % k] = {"lean": keep((0.7, 35), (1, 45))}
    motion.posed(arm, "Idle", "Death", 36, dead, root={"up": keep((0.5, -0.06), (1, -0.12)), "ahead": keep((1, 0.08))})
    attacks.make(arm, "stormwillow")
    casts.make(arm, "stormwillow")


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
    clips(arm)
    surface.plain(mesh)
    motion.save(dst)
