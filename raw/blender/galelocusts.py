"""galelocusts: five locusts that hover as one swarm, as the sparkflies and the cinderwasps do. The file from Tripo is a
mesh and a texture only; each locust is one big piece of the mesh with small pieces (wing membranes) beside it. Unlike
the fireflies they do not all look the same way: the two on the left look toward the front and the right, the two on the
right toward the front and the left, the middle one to the front and a little to the left (FACE). Every point is given to
its locust (a small piece to the nearest big one) and cut by its place round the thorax, in the frame of that locust,
into head, abdomen, tip (`sting`), legs and wings on either side. Every locust gets bones of its own, all under one bone
`root`; the clips are those of cinderwasps.py (`clips`), which holds the same bones. The swarm looks along -y of the
world; there is no bone `head` at the root, the game would turn it.
blender -b --python raw/blender/galelocusts.py -- raw/models/galelocusts_original.glb <out.glb> [--parts]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Vector
from mathutils.kdtree import KDTree

import cinderwasps as cw
import motion
import rig
import surface

UP = Vector((0, 0, 1))
HEAD_AT = 0.08                          # a point this far ahead of the thorax is the head
TAIL_AT = 0.07                          # …and this far behind it the abdomen
STING_AT = 0.24                         # the tip: this far behind the thorax
LEG_DOWN = 0.06                         # below the thorax by so much: a leg
WING_UP = 0.05                          # above it by so much, or wide of it: a wing
WING_WIDE = 0.10
NOSE_TO_THORAX = 0.17
LIFT = 0.10


def facing(c, middle):
    """Where the locust at `c` looks, from the picture of the swarm."""
    if middle:
        return Vector((-0.4, -0.9, 0.0)).normalized()
    return Vector((0.55 if c.x < 0 else -0.55, -0.83, 0.0)).normalized()


def build(net):
    pieces = net.pieces(net.co)
    big = pieces[:5]
    cen = [sum((net.co[i] for i in p), Vector()) / len(p) for p in big]
    byz = sorted(range(5), key=lambda j: -cen[j].z)           # two on top, the middle one, two below
    top = sorted(byz[:2], key=lambda j: -cen[j].x)
    low = sorted(byz[3:], key=lambda j: -cen[j].x)
    seq = [top[0], byz[2], low[0], low[1], top[1]]
    big = [big[j] for j in seq]
    owner, ids = {}, []
    tree = KDTree(sum(len(p) for p in big))
    for k, p in enumerate(big):
        for i in p:
            owner[i] = k
            tree.insert(net.co[i], len(ids))
            ids.append(i)
    tree.balance()
    for p in pieces[5:]:
        for i in p:
            owner[i] = owner[ids[tree.find(net.co[i])[1]]]
    frames = []
    for k, p in enumerate(big):
        pts = [net.co[i] for i in p]
        c = sum(pts, Vector()) / len(pts)
        ahead = facing(c, k == 1)
        left = UP.cross(ahead)
        mid_side = sum((q - c).dot(left) for q in pts) / len(pts)
        nose = max((q - c).dot(ahead) for q in pts)
        t_xy = c + left * mid_side + ahead * (nose - NOSE_TO_THORAX)
        near = [q for q in pts if (Vector((q.x, q.y, 0)) - Vector((t_xy.x, t_xy.y, 0))).length < 0.06]
        t = Vector((t_xy.x, t_xy.y, sum(q.z for q in near) / len(near) if near else c.z))
        frames.append((t, ahead, left))
    print("thorax", [[round(v, 3) for v in f[0]] for f in frames])
    return big, owner, frames


def part(r, ahead, left, is_big):
    d, side, z = r.dot(ahead), r.dot(left), r.z
    s = "L" if side > 0 else "R"
    if not is_big:
        return "wing." + s
    if (z > WING_UP or (abs(side) > WING_WIDE and z > -LEG_DOWN)) and d < HEAD_AT:
        return "wing." + s
    if d > HEAD_AT:
        return "head"
    if z < -LEG_DOWN and d > -TAIL_AT - 0.03:
        return "legs." + s
    if d < -STING_AT:
        return "sting"
    if d < -TAIL_AT:
        return "abdomen"
    return "body"


def limbs(net):
    big, owner, frames = build(net)
    members = [set(p) for p in big]
    where = {}
    for i, k in owner.items():
        t, ahead, left = frames[k]
        where[i] = (k, part(net.co[i] - t, ahead, left, i in members[k]))
    named = lambda k, p: "%s_%d%s" % (p.split(".")[0], k + 1, "." + p.split(".")[1] if "." in p else "")
    weights = {i: {named(k, p): 1.0} for i, (k, p) in where.items()}
    bones = {"root": ((0.0, 0.0, 0.40), (0.0, -0.15, 0.40), None)}
    for k, (t, ahead, left) in enumerate(frames):
        bones[named(k, "body")] = (t, t + ahead * 0.07, "root")
    for k, (t, ahead, left) in enumerate(frames):
        mine = [net.co[i] for i, (kk, _) in where.items() if kk == k]
        tip = min(mine, key=lambda q: (q - t).dot(ahead))
        mid = t - ahead * STING_AT
        bones[named(k, "abdomen")] = (t - ahead * 0.04, mid, named(k, "body"))
        bones[named(k, "sting")] = (mid, tip, named(k, "abdomen"))
    for k, (t, ahead, left) in enumerate(frames):
        bones[named(k, "head")] = (t + ahead * 0.04, t + ahead * 0.16, named(k, "body"))
        for s, sign in (("L", 1.0), ("R", -1.0)):
            for p in ("legs", "wing"):
                pts = [net.co[i] for i, (kk, pp) in where.items() if kk == k and pp == "%s.%s" % (p, s)]
                if not pts:
                    continue
                last = sum(pts, Vector()) / len(pts)
                near = t + left * 0.03 * sign + (UP * -0.05 if p == "legs" else UP * 0.03)
                bones[named(k, "%s.%s" % (p, s))] = (near, last, named(k, "body"))
    return bones, weights, [f[0] for f in frames]


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    net = surface.Net(mesh)
    bones, weights, thorax = limbs(net)
    cw.THORAX[:] = [tuple(t) for t in thorax]
    cw.LIFT = LIFT
    arm = rig.make_rig(mesh, bones, net.spread(net.soften(weights, 1)))
    if "--parts" in sys.argv:
        surface.paint(mesh)
        bpy.ops.wm.save_as_mainfile(filepath=dst + ".blend")
        sys.exit()
    arm.animation_data_create()
    cw.clips(arm, bones, mesh)
    surface.plain(mesh)
    motion.save(dst)
