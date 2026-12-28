"""wellshade: a drowned ghost in a robe that floats, its skirt of frozen water ending in the ground. Its file from Tripo
is a mesh and a texture only, so the rig is made here (rig.py): bones along the measured spine, the two arms (upper
arm, forearm, hand), the hair down the back and the skirt in a chain; the weights come from the distance of every
point to the bones along the surface. Idle: it breathes, the hair and the skirt sway. Walk: a glide, it leans into
the way, arms, hair and skirt trail. Hit: it is thrown back. Death: it sinks backward and lies down. Attack, Cast and
Charge come from attacks.py and casts.py; then every clip is lifted (motion.hang). The model looks along -y of the
world (+z of the game); its left is +x.
blender -b --python raw/blender/wellshade.py -- raw/models/wellshade_original.glb <out.glb> [--parts]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import rig
import surface

LIFT, BOB = 0.12, 0.03
BONES = {
    "hips": ((0.0, -0.03, 0.50), (0.0, -0.03, 0.62), None),
    "spine": ((0.0, -0.03, 0.62), (0.0, -0.04, 0.72), "hips"),
    "chest": ((0.0, -0.04, 0.72), (0.0, -0.05, 0.80), "spine"),
    "neck": ((0.0, -0.05, 0.80), (0.0, -0.06, 0.86), "chest"),
    "head": ((0.0, -0.06, 0.86), (0.0, -0.06, 1.0), "neck"),
    "hair_01": ((0.0, 0.03, 0.95), (0.0, 0.07, 0.80), "head"),
    "hair_02": ((0.0, 0.07, 0.80), (0.0, 0.08, 0.62), "hair_01"),
    "hair_03": ((0.0, 0.08, 0.62), (0.0, 0.07, 0.44), "hair_02"),
    "skirt_01": ((0.0, 0.0, 0.55), (0.0, 0.0, 0.38), "hips"),
    "skirt_02": ((0.0, 0.0, 0.38), (0.0, 0.0, 0.20), "skirt_01"),
    "skirt_03": ((0.0, 0.0, 0.20), (0.0, 0.0, 0.02), "skirt_02"),
}
for _s, _x in (("L", 1.0), ("R", -1.0)):
    BONES["upperarm." + _s] = ((0.11 * _x, -0.04, 0.79), (0.20 * _x, -0.03, 0.62), "chest")
    BONES["forearm." + _s] = ((0.20 * _x, -0.03, 0.62), (0.22 * _x, -0.02, 0.48), "upperarm." + _s)
    BONES["hand." + _s] = ((0.22 * _x, -0.02, 0.48), (0.22 * _x, -0.02, 0.42), "forearm." + _s)
HAIR = ("hair_01", "hair_02", "hair_03")
SKIRT = ("skirt_01", "skirt_02", "skirt_03")
ARMS = tuple("%s.%s" % (p, s) for p in ("upperarm", "forearm", "hand") for s in "LR")


def clips(arm):
    rest = attacks.rest
    idle = rig.make_idle(arm)
    breathing = {"hips": (0.0, 1.0, 0.0, 1.0), "spine": (0.0, 0.8, 0.3, 0.0), "chest": (0.0, 1.2, 0.6, 0.0),
                 "head": (0.0, 1.5, 1.0, 1.5)}
    for i, n in enumerate(HAIR):
        breathing[n] = (0.0, 3.0 + 2.0 * i, 0.9 + 0.6 * i, 2.0 + 2.0 * i)
    for i, n in enumerate(SKIRT):
        breathing[n] = (0.0, 1.5 + 1.0 * i, 0.4 + 0.5 * i, 2.0 + 1.5 * i)
    for i, n in enumerate(ARMS):
        breathing[n] = (0.0, 2.0 + (i // 2), 0.8 + 0.3 * i, 0.0)
    motion.sway(arm, idle, breathing)
    walk = motion.still(arm, "Idle", "Walk", 30)
    motion.sway(arm, walk, {
        "hips": (14.0, 2.5, 0.0, 2.0), "spine": (4.0, 2.0, 0.4, -1.5), "head": (-10.0, 1.5, 0.8, 0.0),
        "upperarm.L": (14.0, 6.0, 0.6, 0.0), "upperarm.R": (14.0, 6.0, 0.9, 0.0),
        "forearm.L": (8.0, 6.0, 1.3, 0.0), "forearm.R": (8.0, 6.0, 1.6, 0.0),
        "hair_01": (12.0, 5.0, 0.6, 3.0), "hair_02": (14.0, 7.0, 1.4, 4.0), "hair_03": (14.0, 9.0, 2.2, 5.0),
        "skirt_01": (6.0, 3.0, 0.8, 3.0), "skirt_02": (8.0, 5.0, 1.6, 4.0), "skirt_03": (10.0, 7.0, 2.4, 5.0)})
    motion.posed(arm, "Idle", "Hit", 18, {
        "hips": {"lean": rest((0.2, -10), (0.5, -3))}, "spine": {"lean": rest((0.2, -8), (0.5, -2))},
        "head": {"lean": rest((0.2, -22), (0.5, -6))},
        "upperarm.L": {"lean": rest((0.2, 30))}, "upperarm.R": {"lean": rest((0.2, 30))},
        "hair_01": {"lean": rest((0.2, -25), (0.5, 8))}, "hair_02": {"lean": rest((0.2, -30), (0.5, 10))},
        "hair_03": {"lean": rest((0.2, -35), (0.5, 12))},
        "skirt_01": {"lean": rest((0.2, -8))}, "skirt_02": {"lean": rest((0.2, -12))}},
        root={"ahead": rest((0.2, -0.06))})
    keep = lambda *keys: [(0, 0)] + list(keys)
    dead = {"hips": {"lean": keep((0.6, -50), (1, -78))}, "spine": {"lean": keep((0.6, -10), (1, -14))},
            "head": {"lean": keep((0.6, -18), (1, -24))},
            "upperarm.L": {"lean": keep((0.6, 30), (1, 40))}, "upperarm.R": {"lean": keep((0.6, 30), (1, 40))},
            "hair_01": {"lean": keep((0.6, 20), (1, 30))}, "hair_02": {"lean": keep((0.6, 25), (1, 35))},
            "skirt_01": {"lean": keep((0.6, 8), (1, 10))}, "skirt_02": {"lean": keep((0.6, 12), (1, 15))}}
    motion.posed(arm, "Idle", "Death", 36, dead, root={"up": keep((0.5, -0.08), (1, -0.16)), "ahead": keep((1, 0.1))})
    attacks.make(arm, "wellshade")
    casts.make(arm, "wellshade")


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
    motion.hang(arm, LIFT, BOB)
    surface.plain(mesh)
    motion.save(dst)
