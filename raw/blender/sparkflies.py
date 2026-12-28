"""sparkflies: five fireflies that hover as one swarm, as the cinderwasps do. The file from Tripo is a mesh and a texture
only; each firefly is one big piece of the mesh with a few small pieces (wing membranes) lying beside it. Every point
is given to its firefly (a small piece to the nearest big one) and cut by its place round the thorax into head,
abdomen, glowing tip (`sting`), legs on either side and wings on either side (the wing cases count as wings). Every
firefly gets bones of its own, all under one bone `root`; the clips are those of cinderwasps.py (`clips`), which holds
the same bones. The model looks along -y of the world; there is no bone `head` at the root, the game would turn it.
blender -b --python raw/blender/sparkflies.py -- raw/models/sparkflies_original.glb <out.glb> [--parts]"""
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
AHEAD = Vector((0, -1, 0))
LEFT = UP.cross(AHEAD)                  # +x
HEAD_AT = 0.06                          # a point this far ahead of the thorax is the head
TAIL_AT = 0.05                          # …and this far behind it the abdomen
STING_AT = 0.20                         # the glowing tip: this far behind the thorax
LEG_DOWN = 0.07                         # below the thorax by so much: a leg
WING_UP = 0.045                         # above it by so much, or wide of it: a wing
WING_WIDE = 0.10
LIFT = 0.10


def order(centers):
    """The fireflies as cinderwasps.py counts them: two at the back, the middle one second, two in front."""
    back = sorted([c for c in centers if c.y > 0.0], key=lambda c: -c.x)
    front = sorted([c for c in centers if c.y < -0.25], key=lambda c: -c.x)
    mid = [c for c in centers if c not in back and c not in front]
    return [back[0], mid[0], front[0], front[1], back[1]]


def build(net):
    pieces = net.pieces(net.co)
    big = pieces[:5]
    cen = [sum((net.co[i] for i in p), Vector()) / len(p) for p in big]
    ranked = order(cen)
    big = [big[cen.index(c)] for c in ranked]
    owner = {}
    tree = KDTree(sum(len(p) for p in big))
    ids = []
    for k, p in enumerate(big):
        for i in p:
            owner[i] = k
            tree.insert(net.co[i], len(ids))
            ids.append(i)
    tree.balance()
    for p in pieces[5:]:
        for i in p:
            owner[i] = owner[ids[tree.find(net.co[i])[1]]]
    thorax = []
    for k, p in enumerate(big):
        pts = [net.co[i] for i in p]
        mx = sum(q.x for q in pts) / len(pts)
        nose = min(q.y for q in pts)
        ty = nose + 0.12
        near = [q for q in pts if abs(q.y - ty) < 0.04 and abs(q.x - mx) < 0.05]
        thorax.append(Vector((mx, ty, sum(q.z for q in near) / len(near))))
    print("thorax", [[round(v, 3) for v in t] for t in thorax])
    return big, owner, thorax


def part(r, is_big):
    """The part of a point at `r` from the thorax of its firefly."""
    ahead = -r.y
    side = "L" if r.x > 0 else "R"
    if not is_big:
        return "wing." + side
    if (r.z > WING_UP or (abs(r.x) > WING_WIDE and r.z > -LEG_DOWN)) and ahead < HEAD_AT:
        return "wing." + side
    if ahead > HEAD_AT:
        return "head"
    if r.z < -LEG_DOWN and ahead > -TAIL_AT - 0.03:
        return "legs." + side
    if ahead < -STING_AT:
        return "sting"
    if ahead < -TAIL_AT:
        return "abdomen"
    return "body"


def limbs(net):
    big, owner, thorax = build(net)
    weights = {}
    where = {}
    members = [set(p) for p in big]
    for i, k in owner.items():
        t = thorax[k]
        where[i] = (k, part(net.co[i] - t, i in members[k]))
    named = lambda k, p: "%s_%d%s" % (p.split(".")[0], k + 1, "." + p.split(".")[1] if "." in p else "")
    for i, (k, p) in where.items():
        weights[i] = {named(k, p): 1.0}
    bones = {"root": ((0.0, 0.1, 0.45), (0.0, -0.05, 0.45), None)}
    mids = {}
    for k, t in enumerate(thorax):
        bones[named(k, "body")] = (t, t + AHEAD * 0.07, "root")
    for k, t in enumerate(thorax):
        mine = [net.co[i] for i, (kk, _) in where.items() if kk == k]
        tip = max(mine, key=lambda q: q.y)
        mid = t + Vector((0, STING_AT, 0))
        bones[named(k, "abdomen")] = (t + Vector((0, 0.04, 0)), mid, named(k, "body"))
        bones[named(k, "sting")] = (mid, tip, named(k, "abdomen"))
    for k, t in enumerate(thorax):
        bones[named(k, "head")] = (t + AHEAD * 0.04, t + AHEAD * 0.14, named(k, "body"))
        for s, sign in (("L", 1.0), ("R", -1.0)):
            for p in ("legs", "wing"):
                pts = [net.co[i] for i, (kk, pp) in where.items() if kk == k and pp == "%s.%s" % (p, s)]
                if not pts:
                    continue
                last = sum(pts, Vector()) / len(pts)
                if p == "legs":
                    near = t + LEFT * 0.03 * sign - UP * 0.05
                else:
                    near = t + LEFT * 0.03 * sign + UP * 0.03
                bones[named(k, "%s.%s" % (p, s))] = (near, last, named(k, "body"))
    return bones, weights, thorax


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
