"""quarryape: a massive ape with the rock of a quarry grown onto its back, a knuckle-walker with arms like tree trunks.
Its file from Tripo is a mesh and a texture only, so the rig is made here (rig.py) along the measured spine, arms and
legs, with the bones of the golems; the clips Idle, Walk, Hit and Death come from golem.py, Attack, Cast and Charge
from attacks.py and casts.py (the double fist slam of the Stoneward).
The model looks along -y of the world (+z of the game): the game does not turn it. As in stoneward.py the bones `.L`
lie at -x.
blender -b --python raw/blender/quarryape.py -- raw/models/quarryape_original.glb <out.glb>"""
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
    "hips": ((0.0, 0.10, 0.33), (0.0, 0.06, 0.45), None),
    "spine": ((0.0, 0.06, 0.45), (0.0, 0.0, 0.58), "hips"),
    "chest": ((0.0, 0.0, 0.58), (0.0, -0.08, 0.72), "spine"),
    "neck": ((0.0, -0.08, 0.72), (0.0, -0.17, 0.72), "chest"),
    "head": ((0.0, -0.17, 0.72), (-0.02, -0.29, 0.64), "neck"),
    "upperarm.L": ((-0.27, -0.06, 0.72), (-0.385, -0.063, 0.45), "chest"),
    "forearm.L": ((-0.385, -0.063, 0.45), (-0.34, -0.12, 0.20), "upperarm.L"),
    "hand.L": ((-0.34, -0.12, 0.20), (-0.356, -0.154, 0.02), "forearm.L"),
    "upperarm.R": ((0.27, -0.04, 0.72), (0.40, 0.0, 0.45), "chest"),
    "forearm.R": ((0.40, 0.0, 0.45), (0.379, -0.10, 0.20), "upperarm.R"),
    "hand.R": ((0.379, -0.10, 0.20), (0.378, -0.102, 0.02), "forearm.R"),
    "thigh.L": ((-0.12, 0.10, 0.33), (-0.122, 0.10, 0.20), "hips"),
    "shin.L": ((-0.122, 0.10, 0.20), (-0.159, 0.096, 0.08), "thigh.L"),
    "foot.L": ((-0.159, 0.096, 0.08), (-0.193, -0.01, 0.01), "shin.L"),
    "thigh.R": ((0.12, 0.10, 0.33), (0.157, 0.086, 0.20), "hips"),
    "shin.R": ((0.157, 0.086, 0.20), (0.172, 0.119, 0.08), "thigh.R"),
    "foot.R": ((0.172, 0.119, 0.08), (0.197, -0.04, 0.01), "shin.R"),
}


def slam(arm):
    """The double fist slam of the Stoneward, the fists raised only to the head: the arms are long."""
    bones, root = attacks.stoneward(arm)
    up = attacks.rest((0.28, -70), (0.36, -10), (0.55, -8))
    bones["upperarm.L"] = {"lean": up}
    bones["upperarm.R"] = {"lean": up}
    return bones, root


attacks.STYLES["quarryape"] = slam
casts.STYLES["quarryape"] = casts.stoneward
casts.WIND["quarryape"] = 0.28

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)
    arm = rig.make_rig(mesh, BONES)
    arm.animation_data_create()
    golem.build_clips(arm)
    attacks.make(arm, "quarryape")
    casts.make(arm, "quarryape")
    motion.save(dst)
