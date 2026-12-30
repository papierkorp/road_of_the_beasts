"""ashowl: a great owl of ill omen with a pale facial disc, four eyes and short bronze horns, its wings half spread.
Received from Tripo as GLB without a rig; birds.py gives it the skeleton and clips of the Dustvulture with its own
joints. Tripo let the long tail lie on the ground and made the texture darker than the picture: the tail is turned up
clear of the ground and the colours are lightened.
blender -b --python raw/blender/ashowl.py -- raw/models/ashowl_original.glb <out.glb>"""
import os
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

import birds

SPOTS = birds.mirrored({
    "hips": (0.0, 0.0, 0.22), "spine": (0.0, -0.06, 0.35), "neck": (0.0, -0.13, 0.47), "head": (0.0, -0.17, 0.54),
    "tail": (0.0, 0.08, 0.25),
    "wing_upper.L": (0.10, -0.14, 0.47), "wing_forearm.L": (0.24, -0.16, 0.47), "wing_hand.L": (0.36, -0.17, 0.40),
    "leg_upper.L": (0.075, -0.06, 0.20), "leg_lower.L": (0.085, -0.05, 0.12), "leg_foot.L": (0.09, -0.10, 0.05),
})
ENDS = birds.mirrored({
    "head": (0.0, -0.32, 0.58), "tail": (0.0, 0.30, 0.10),
    "wing_hand.L": (0.47, -0.18, 0.22), "leg_foot.L": (0.11, -0.21, 0.01),
})


def prepare(mesh):
    birds.lift_tail(mesh, (0.0, 0.08, 0.28), 0.10, 20.0, 0.32)
    birds.brighten(mesh, 0.8)


birds.setup(SPOTS, ENDS, 0.9)
birds.run("ashowl", prepare, drop=0.7)
