"""thundermonk: the ghost of a monk struck by lightning, in a heavy robe, the palms pressed together before the chest
and a ring of light standing behind the head on two stalks from the shoulders. Its file from Tripo is a mesh and a
texture only, so the rig is made here (rig.py) with the bones of the golems and a bone `halo` on the chest; the clips
Idle, Walk, Hit and Death come from golem.py, but in Idle and Walk the arms stay still, so the palms stay together.
Attack: a palm strike, both hands pushed forward together. Cast and Charge come from casts.py.
The model looks along -y of the world (+z of the game): the game does not turn it. As in stoneward.py the bones `.L`
lie at -x.
blender -b --python raw/blender/thundermonk.py -- raw/models/thundermonk_original.glb <out.glb>"""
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

BONES = {
    "hips": ((0.0, 0.0, 0.45), (0.0, 0.0, 0.55), None),
    "spine": ((0.0, 0.0, 0.55), (0.0, 0.0, 0.65), "hips"),
    "chest": ((0.0, 0.0, 0.65), (0.0, 0.0, 0.78), "spine"),
    "neck": ((0.0, 0.0, 0.78), (0.0, -0.01, 0.84), "chest"),
    "head": ((0.0, -0.01, 0.84), (0.0, -0.02, 0.93), "neck"),
    "halo": ((0.0, 0.08, 0.80), (0.0, 0.08, 0.97), "chest"),
    "thigh.L": ((-0.10, 0.0, 0.45), (-0.13, 0.0, 0.25), "hips"),
    "shin.L": ((-0.13, 0.0, 0.25), (-0.142, 0.0, 0.07), "thigh.L"),
    "foot.L": ((-0.142, 0.0, 0.07), (-0.142, -0.10, 0.01), "shin.L"),
    "thigh.R": ((0.10, 0.0, 0.45), (0.13, 0.0, 0.25), "hips"),
    "shin.R": ((0.13, 0.0, 0.25), (0.142, 0.0, 0.07), "thigh.R"),
    "foot.R": ((0.142, 0.0, 0.07), (0.142, -0.10, 0.01), "shin.R"),
}
for _s, _x in (("L", -1.0), ("R", 1.0)):
    BONES["upperarm." + _s] = ((0.18 * _x, 0.0, 0.76), (0.19 * _x, -0.04, 0.56), "chest")
    BONES["forearm." + _s] = ((0.19 * _x, -0.04, 0.56), (0.03 * _x, -0.17, 0.62), "upperarm." + _s)
    BONES["hand." + _s] = ((0.03 * _x, -0.17, 0.62), (0.005 * _x, -0.19, 0.70), "forearm." + _s)
ARMS = tuple("%s.%s" % (p, s) for p in ("upperarm", "forearm", "hand") for s in "LR")
REST = {"location": 0.0, "scale": 1.0}


def hold_arms(names=("Idle", "Walk")):
    """The arms in these clips at rest: the palms stay pressed together."""
    for name in names:
        for fc in bpy.data.actions[name].fcurves:
            if not any('"%s"' % b in fc.data_path for b in ARMS):
                continue
            path = fc.data_path.rsplit(".", 1)[1]
            value = REST.get(path, 1.0 if fc.array_index == 0 else 0.0)
            for k in fc.keyframe_points:
                k.co[1] = k.handle_left[1] = k.handle_right[1] = value


def pin_halo(mesh):
    """The ring is stiff: its points follow the bone `halo` alone. Measured: the ring stands in y 0.01 to 0.05; the head
    ends below z 0.87 and within 0.07 of the middle; the stalks below the ring keep their weights."""
    halo = mesh.vertex_groups["halo"]
    pinned = 0
    for i, v in enumerate(mesh.data.vertices):
        p = mesh.matrix_world @ v.co
        if p.y > 0.005 and ((abs(p.x) > 0.10 and p.z > 0.76) or p.z > 0.87):
            for gr in list(v.groups):
                mesh.vertex_groups[gr.group].remove([i])
            halo.add([i], 1.0, "REPLACE")
            pinned += 1
    print("halo points pinned:", pinned)


def palm_strike(arm):
    """It draws the joined hands in to the chest, then drives them forward with the body behind them."""
    rest = attacks.rest
    upper = rest((0.25, 10), (0.38, -35), (0.6, -28))
    fore = rest((0.25, -10), (0.38, 25), (0.6, 20))
    return {
        "spine": {"lean": rest((0.25, -6), (0.38, 10), (0.6, 6))},
        "chest": {"lean": rest((0.25, -4), (0.38, 6))},
        "head": {"lean": rest((0.25, 4), (0.38, -6))},
        "upperarm.L": {"lean": upper}, "upperarm.R": {"lean": upper},
        "forearm.L": {"lean": fore}, "forearm.R": {"lean": fore},
        "thigh.L": {"lean": rest((0.25, 4), (0.38, -10))}, "thigh.R": {"lean": rest((0.25, -2), (0.38, 6))},
    }, attacks.lunge(0.15, 0.03)


attacks.STYLES["thundermonk"] = palm_strike
casts.STYLES["thundermonk"] = casts.stoneward
casts.WIND["thundermonk"] = 0.25

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    arm = rig.make_rig(mesh, BONES)
    pin_halo(mesh)
    arm.animation_data_create()
    golem.build_clips(arm)
    hold_arms()
    attacks.make(arm, "thundermonk")
    casts.make(arm, "thundermonk")
    motion.save(dst)
