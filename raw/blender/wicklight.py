"""wicklight: a paper lantern spirit that floats, with a snarling face and a candle inside, two ragged arms and a
braided tassel. Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py): one bone `hips`
in the middle of the lantern, two arms (upper arm, forearm, claw) and a chain of three bones in the tassel; the
weights come from the distance of every point to the bones along the surface. Idle: it bobs, the arms and the tassel
sway. Walk: a glide, the lantern leans into the way, the arms and the tassel trail. Hit: it is knocked back. Death:
it tips forward and drops. Attack, Cast and Charge come from attacks.py and casts.py; then every clip is lifted
(motion.hang). The model looks along -y of the world (+z of the game); its left is +x.
blender -b --python raw/blender/wicklight.py -- raw/models/wicklight_original.glb <out.glb> [--parts]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import motion
import rig
import surface

LIFT, BOB = 0.20, 0.04
BONES = {
    "hips": ((0.0, 0.0, 0.62), (0.0, 0.0, 0.86), None),
    "tassel_01": ((0.0, 0.0, 0.50), (0.0, 0.0, 0.34), "hips"),
    "tassel_02": ((0.0, 0.0, 0.34), (0.0, 0.0, 0.18), "tassel_01"),
    "tassel_03": ((0.0, 0.0, 0.18), (0.0, 0.0, 0.03), "tassel_02"),
}
for _s, _x in (("L", 1.0), ("R", -1.0)):
    BONES["upperarm." + _s] = ((0.22 * _x, 0.03, 0.82), (0.31 * _x, 0.03, 0.58), "hips")
    BONES["forearm." + _s] = ((0.31 * _x, 0.03, 0.58), (0.37 * _x, 0.03, 0.40), "upperarm." + _s)
    BONES["claw." + _s] = ((0.37 * _x, 0.03, 0.40), (0.35 * _x, 0.03, 0.28), "forearm." + _s)
TASSEL = ("tassel_01", "tassel_02", "tassel_03")


def clips(arm):
    rest = attacks.rest
    idle = rig.make_idle(arm)
    sway = {"hips": (0.0, 1.5, 0.0, 2.0)}
    for i, n in enumerate(TASSEL):
        sway[n] = (0.0, 3.0 + 2.0 * i, 0.8 + 0.7 * i, 3.0 + 2.0 * i)
    for p, w in (("upperarm", 3.0), ("forearm", 4.0), ("claw", 5.0)):
        for s, lag in (("L", 0.0), ("R", 0.5)):
            sway["%s.%s" % (p, s)] = (0.0, w, 0.7 + lag + 0.5 * w / 4, 0.0)
    motion.sway(arm, idle, sway)
    walk = motion.still(arm, "Idle", "Walk", 30)
    motion.sway(arm, walk, {
        "hips": (12.0, 2.5, 0.0, 2.0),
        "upperarm.L": (14.0, 6.0, 0.6, 0.0), "upperarm.R": (14.0, 6.0, 0.9, 0.0),
        "forearm.L": (8.0, 6.0, 1.3, 0.0), "forearm.R": (8.0, 6.0, 1.6, 0.0),
        "claw.L": (6.0, 5.0, 2.0, 0.0), "claw.R": (6.0, 5.0, 2.3, 0.0),
        "tassel_01": (10.0, 4.0, 0.8, 3.0), "tassel_02": (12.0, 6.0, 1.6, 4.0), "tassel_03": (14.0, 8.0, 2.4, 5.0)})
    motion.posed(arm, "Idle", "Hit", 18, {
        "hips": {"lean": rest((0.2, -22), (0.5, -6))},
        "upperarm.L": {"lean": rest((0.2, 35))}, "upperarm.R": {"lean": rest((0.2, 35))},
        "forearm.L": {"lean": rest((0.2, 20))}, "forearm.R": {"lean": rest((0.2, 20))},
        "tassel_01": {"lean": rest((0.2, -25), (0.5, 8))}, "tassel_02": {"lean": rest((0.2, -35), (0.5, 12))},
        "tassel_03": {"lean": rest((0.2, -45), (0.5, 14))}}, root={"ahead": rest((0.2, -0.07))})
    keep = lambda *keys: [(0, 0)] + list(keys)
    motion.posed(arm, "Idle", "Death", 36, {
        "hips": {"lean": keep((0.5, 30), (1, 70)), "roll": keep((0.5, 10), (1, 25))},
        "upperarm.L": {"lean": keep((0.5, -30), (1, -40))}, "upperarm.R": {"lean": keep((0.5, -30), (1, -40))},
        "tassel_01": {"lean": keep((0.6, 20), (1, 30))}, "tassel_02": {"lean": keep((0.6, 25), (1, 35))}},
        root={"up": keep((0.45, 0.02), (0.9, -0.12), (1, -0.12))})
    attacks.make(arm, "wicklight")
    casts.make(arm, "wicklight")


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
