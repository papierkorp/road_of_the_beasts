"""marshfisher: a kingfisher grown into a spear-fisher on stilt legs, with a dagger beak and two long tail plumes, its
wings half spread. Received from Tripo as GLB without a rig; birds.py gives it the skeleton and clips of the
Dustvulture with its own joints. Tripo let the plumes reach down to the ground: they are turned up clear of it.
blender -b --python raw/blender/marshfisher.py -- raw/models/marshfisher_original.glb <out.glb>"""
import os
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

import birds

SPOTS = birds.mirrored({
    "hips": (0.0, 0.02, 0.45), "spine": (0.0, -0.04, 0.55), "neck": (0.0, -0.08, 0.66), "head": (0.0, -0.09, 0.73),
    "tail": (0.0, 0.06, 0.45),
    "wing_upper.L": (0.08, -0.08, 0.62), "wing_forearm.L": (0.22, -0.10, 0.62), "wing_hand.L": (0.34, -0.11, 0.52),
    "leg_upper.L": (0.05, 0.0, 0.47), "leg_lower.L": (0.055, 0.01, 0.36), "leg_foot.L": (0.08, -0.05, 0.06),
})
ENDS = birds.mirrored({
    "head": (-0.03, -0.33, 0.62), "tail": (0.10, 0.32, 0.12),
    "wing_hand.L": (0.46, -0.12, 0.38), "leg_foot.L": (0.11, -0.16, 0.01),
})


def prepare(mesh):
    birds.lift_tail(mesh, (0.0, 0.05, 0.42), 0.06, 15.0, 0.40)


birds.setup(SPOTS, ENDS, 1.0)
birds.run("marshfisher", prepare, drop=1.2)
