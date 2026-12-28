"""grovefox: a slim spirit fox with three bushy tails of leaves and flowers and a necklace of beads. Its file from Tripo
is a mesh and a texture only, so the rig is made here (rig.py): the bones are set by hand along the measured legs and
spine, the three tails are found as three clusters of points behind the rump (k-means, started from the farthest
points) and each gets a chain of three bones through the middle of its thirds; the weights come from the distance of
every point to the bones along the surface. The clips Idle, Walk, Hit and Death come from quadruped.py, Attack, Cast
and Charge from attacks.py and casts.py. The model looks along -y of the world (+z of the game); its left is +x.
blender -b --python raw/blender/grovefox.py -- raw/models/grovefox_original.glb <out.glb> [--parts]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Vector

import attacks
import casts
import motion
import quadruped
import rig
import surface

ROOT = Vector((0.0, 0.11, 0.40))                  # where the three tails grow from
BODY = {
    "hips": ((0.0, 0.09, 0.39), (0.0, -0.02, 0.40), None),
    "spine": ((0.0, -0.02, 0.40), (0.0, -0.14, 0.41), "hips"),
    "chest": ((0.0, -0.14, 0.41), (0.0, -0.25, 0.42), "spine"),
    "neck": ((0.0, -0.25, 0.42), (0.0, -0.33, 0.50), "chest"),
    "head": ((0.0, -0.33, 0.50), (0.0, -0.47, 0.47), "neck"),
}
# the feet (x of the left and the right one), the model stands in a stride
FRONT = {"L": 0.05, "R": -0.065}
HIND = {"L": 0.085, "R": -0.115}


def legs():
    out = {}
    for s in "LR":
        x = FRONT[s]
        out["front_upper." + s] = ((x, -0.22, 0.37), (x, -0.255, 0.22), "chest")
        out["front_lower." + s] = ((x, -0.255, 0.22), (x, -0.29, 0.08), "front_upper." + s)
        out["front_foot." + s] = ((x, -0.29, 0.08), (x, -0.31, 0.015), "front_lower." + s)
        x = HIND[s]
        out["hind_upper." + s] = ((x * 0.8, 0.05, 0.38), (x, 0.09, 0.22), "hips")
        out["hind_lower." + s] = ((x, 0.09, 0.22), (x, 0.10, 0.09), "hind_upper." + s)
        out["hind_foot." + s] = ((x, 0.10, 0.09), (x, 0.075, 0.015), "hind_lower." + s)
    return out


def clusters(points, k=3):
    """k-means of `points` in k groups, started from the farthest points; the groups from left (+x) to right."""
    seeds = [max(points, key=lambda p: (p - ROOT).length)]
    while len(seeds) < k:
        seeds.append(max(points, key=lambda p: min((p - s).length for s in seeds)))
    for _ in range(12):
        groups = [[] for _ in seeds]
        for p in points:
            groups[min(range(k), key=lambda j: (p - seeds[j]).length)].append(p)
        seeds = [sum(g, Vector()) / len(g) for g in groups]
    return sorted(groups, key=lambda g: -sum(p.x for p in g) / len(g))


def tails(mesh):
    pts = [mesh.matrix_world @ v.co for v in mesh.data.vertices]
    groups = clusters([p for p in pts if p.y > 0.25])
    centers = [sum(g, Vector()) / len(g) for g in groups]
    groups = [[] for _ in centers]                    # the points nearer the rump go to the nearest tail
    for p in pts:
        if p.y > 0.17:
            groups[min(range(len(centers)), key=lambda j: (p - centers[j]).length)].append(p)
    out = {}
    for n, g in zip(("tail", "tailb", "tailc"), groups):
        dist = [(p - ROOT).length for p in g]
        lo, hi = min(dist), max(dist)
        joints = [ROOT]
        for a, b in ((0.0, 0.34), (0.34, 0.67), (0.67, 1.01)):
            part = [p for p, d in zip(g, dist) if lo + a * (hi - lo) <= d < lo + b * (hi - lo)] or g
            joints.append(sum(part, Vector()) / len(part))
        joints[-1] = max(g, key=lambda p: (p - ROOT).length) * 0.5 + joints[-1] * 0.5
        print(n, len(g), [[round(v, 2) for v in j] for j in joints])
        for i in range(3):
            out["%s_%02d" % (n, i + 1)] = (joints[i], joints[i + 1], "hips" if i == 0 else "%s_%02d" % (n, i))
    return out


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    bones = dict(BODY)
    bones.update(legs())
    bones.update(tails(mesh))
    arm = rig.make_rig(mesh, bones)
    if "--parts" in sys.argv:
        surface.paint(mesh)
        bpy.ops.wm.save_as_mainfile(filepath=dst + ".blend")
        sys.exit()
    arm.animation_data_create()
    others = {}
    for n in ("tailb", "tailc"):
        for i in range(3):
            others["%s_%02d" % (n, i + 1)] = (0.0, 3.0 + 2.0 * i, 1.4 + 0.8 * i + (0.7 if n == "tailc" else 0.0), 3.0 + 2.0 * i)
    quadruped.build(arm, ("tail_01", "tail_02", "tail_03"), extras=others, tail_wave=1.2, stride=0.8)
    attacks.make(arm, "grovefox")
    casts.make(arm, "grovefox")
    surface.plain(mesh)
    motion.save(dst)
