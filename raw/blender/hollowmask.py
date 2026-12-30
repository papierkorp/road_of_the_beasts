"""hollowmask: a masked ghost of the opera, a hollow robe of black cloth with long pale hands and three masks hanging at
its belt. Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py): bones along the measured
spine, the two arms, the skirt of the robe in a chain and the masks on a bone of their own; the weights come from the
distance of every point to the bones along the surface. The clips follow wellshade.py without hair: Idle breathes and
sways the skirt and the masks, Walk is a glide, Hit throws it back, Death sinks it backward; Attack is the reaching
lunge of the Wellshade, Cast its rise. Then every clip is lifted (motion.hang).
The model looks along -y of the world (+z of the game); its left is +x.
blender -b --python raw/blender/hollowmask.py -- raw/models/hollowmask_original.glb <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import rig
import surface

LIFT, BOB = 0.06, 0.02
BONES = {
    "hips": ((0.0, -0.02, 0.45), (0.0, -0.02, 0.58), None),
    "spine": ((0.0, -0.02, 0.58), (0.0, -0.02, 0.68), "hips"),
    "chest": ((0.0, -0.02, 0.68), (0.0, -0.02, 0.76), "spine"),
    "neck": ((0.0, -0.02, 0.76), (0.0, -0.03, 0.82), "chest"),
    "head": ((0.0, -0.03, 0.82), (0.0, -0.04, 0.97), "neck"),
    "masks": ((0.0, -0.14, 0.55), (0.0, -0.16, 0.42), "hips"),
    "skirt_01": ((0.0, 0.0, 0.45), (0.0, 0.0, 0.30), "hips"),
    "skirt_02": ((0.0, 0.0, 0.30), (0.0, 0.0, 0.17), "skirt_01"),
    "skirt_03": ((0.0, 0.0, 0.17), (0.0, 0.0, 0.03), "skirt_02"),
}
for _s, _x in (("L", 1.0), ("R", -1.0)):
    BONES["upperarm." + _s] = ((0.13 * _x, -0.03, 0.76), (0.22 * _x, -0.06, 0.58), "chest")
    BONES["forearm." + _s] = ((0.22 * _x, -0.06, 0.58), (0.26 * _x, -0.11, 0.40), "upperarm." + _s)
    BONES["hand." + _s] = ((0.26 * _x, -0.11, 0.40), (0.27 * _x, -0.134, 0.26), "forearm." + _s)
SKIRT = ("skirt_01", "skirt_02", "skirt_03")
ARMS = tuple("%s.%s" % (p, s) for p in ("upperarm", "forearm", "hand") for s in "LR")


def reach(arm):
    """The lunge of the Wellshade without hair; the masks swing after."""
    bones, root = attacks.wellshade(arm)
    for n in ("hair_01", "hair_02", "hair_03"):
        bones.pop(n)
    bones["masks"] = {"lean": attacks.rest((0.22, -10), (0.4, 25), (0.65, 8))}
    return bones, root


def rise(c):
    bones, root = casts.wellshade(c)
    for n in ("hair_01", "hair_02", "hair_03"):
        bones.pop(n)
    bones["masks"] = {"lean": casts.peak(-12)}
    return bones, root


attacks.STYLES["hollowmask"] = reach
casts.STYLES["hollowmask"] = rise
casts.WIND["hollowmask"] = 0.22


def clips(arm):
    rest = attacks.rest
    idle = rig.make_idle(arm)
    breathing = {"hips": (0.0, 1.0, 0.0, 1.0), "spine": (0.0, 0.8, 0.3, 0.0), "chest": (0.0, 1.2, 0.6, 0.0),
                 "head": (0.0, 1.5, 1.0, 1.5), "masks": (0.0, 4.0, 1.2, 3.0)}
    for i, n in enumerate(SKIRT):
        breathing[n] = (0.0, 1.5 + 1.0 * i, 0.4 + 0.5 * i, 2.0 + 1.5 * i)
    for i, n in enumerate(ARMS):
        breathing[n] = (0.0, 2.0 + (i // 2), 0.8 + 0.3 * i, 0.0)
    motion.sway(arm, idle, breathing)
    walk = motion.still(arm, "Idle", "Walk", 30)
    motion.sway(arm, walk, {
        "hips": (10.0, 2.5, 0.0, 2.0), "spine": (4.0, 2.0, 0.4, -1.5), "head": (-8.0, 1.5, 0.8, 0.0),
        "upperarm.L": (12.0, 6.0, 0.6, 0.0), "upperarm.R": (12.0, 6.0, 0.9, 0.0),
        "forearm.L": (8.0, 6.0, 1.3, 0.0), "forearm.R": (8.0, 6.0, 1.6, 0.0), "masks": (10.0, 8.0, 1.4, 4.0),
        "skirt_01": (6.0, 3.0, 0.8, 3.0), "skirt_02": (8.0, 5.0, 1.6, 4.0), "skirt_03": (10.0, 7.0, 2.4, 5.0)})
    motion.posed(arm, "Idle", "Hit", 18, {
        "hips": {"lean": rest((0.2, -10), (0.5, -3))}, "spine": {"lean": rest((0.2, -8), (0.5, -2))},
        "head": {"lean": rest((0.2, -22), (0.5, -6))},
        "upperarm.L": {"lean": rest((0.2, 30))}, "upperarm.R": {"lean": rest((0.2, 30))},
        "masks": {"lean": rest((0.2, 20), (0.5, -8))},
        "skirt_01": {"lean": rest((0.2, -8))}, "skirt_02": {"lean": rest((0.2, -12))}},
        root={"ahead": rest((0.2, -0.06))})
    keep = lambda *keys: [(0, 0)] + list(keys)
    dead = {"hips": {"lean": keep((0.6, -50), (1, -78))}, "spine": {"lean": keep((0.6, -10), (1, -14))},
            "head": {"lean": keep((0.6, -18), (1, -24))},
            "upperarm.L": {"lean": keep((0.6, 30), (1, 40))}, "upperarm.R": {"lean": keep((0.6, 30), (1, 40))},
            "masks": {"lean": keep((0.6, 30), (1, 60))},
            "skirt_01": {"lean": keep((0.6, 8), (1, 10))}, "skirt_02": {"lean": keep((0.6, 12), (1, 15))}}
    motion.posed(arm, "Idle", "Death", 36, dead, root={"up": keep((0.5, -0.04), (1, -0.08)), "ahead": keep((1, 0.1))})
    attacks.make(arm, "hollowmask")
    casts.make(arm, "hollowmask")


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    clips(arm)
    motion.hang(arm, LIFT, BOB)
    motion.save(dst)
