"""mirefang: a snake whose neck rises from one ring of its body. Its file from Tripo is a mesh and a texture only, and
its tail was a piece of its own: pointed at both ends, laid along the ring and grown together with it from below. Here
the tail is cut off the body, its false tip goes, and its thick end is led into the body, so that it comes out from
under the arc behind the neck. Then the rig and the clips are made by hand (rig.py).
blender -b --python raw/blender/mirefang.py -- raw/models/mirefang_original.glb <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bmesh
import bpy
import numpy as np
from mathutils import Vector

import attacks
import casts
import motion
import rig

# lines on the ground (x, y), read off the picture from above; the front of the model is -y
TAIL = [(-0.075, 0.436), (0.002, 0.409), (0.10, 0.364), (0.207, 0.314), (0.305, 0.248), (0.382, 0.164), (0.421, 0.061),
        (0.424, -0.037), (0.385, -0.130), (0.305, -0.205), (0.207, -0.250), (0.100, -0.288), (0.023, -0.341)]
BODY = [(0.118, -0.154), (0.207, -0.082), (0.243, 0.025), (0.207, 0.132), (0.118, 0.204), (0.038, 0.248),
        (-0.061, 0.338), (-0.159, 0.355), (-0.275, 0.329), (-0.364, 0.239), (-0.400, 0.114), (-0.364, -0.011),
        (-0.275, -0.091), (-0.168, -0.082), (-0.061, 0.007), (0.029, 0.114), (0.055, 0.186)]
# where the thick end of the tail goes, from the point KEEP (a length along TAIL) back into the body
KEEP, WIDTH = 0.66, 0.073
RING = (0.092, 0.08)                                       # half width and half height of the ring
ENTRY = [(0.418, 0.080), (0.385, 0.158), (0.325, 0.212), (0.245, 0.225), (0.160, 0.205), (0.080, 0.165)]


class Line:
    def __init__(self, points, n=400):
        p = np.array(points, float)
        for _ in range(4):                                  # rounds the corners off
            q = [p[0]]
            for a, b in zip(p, p[1:]):
                q += [a * 0.75 + b * 0.25, a * 0.25 + b * 0.75]
            p = np.array(q + [p[-1]])
        s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
        self.length = s[-1]
        self.s = np.linspace(0, s[-1], n)
        self.p = np.c_[np.interp(self.s, s, p[:, 0]), np.interp(self.s, s, p[:, 1])]
        t = np.gradient(self.p, axis=0)
        self.t = t / np.linalg.norm(t, axis=1)[:, None]

    def near(self, xy):
        d = np.linalg.norm(self.p - np.array(xy), axis=1)
        i = int(d.argmin())
        return i, float(d[i])

    def at(self, s):
        p = np.array([np.interp(s, self.s, self.p[:, k]) for k in (0, 1)])
        t = np.array([np.interp(s, self.s, self.t[:, k]) for k in (0, 1)])
        return p, t / np.linalg.norm(t)


def close(bm, uv, among=lambda v: True, reach=0.12):
    """Fills the open borders between points that hold `among`, the shortest round first, each new face turned as its
    neighbours are. Its corners take the places in the texture that lie closest together; where the round runs over a
    seam of the texture, the place of the topmost face beside it for all. A round wider than `reach` stays open. Returns the new faces."""
    made = []
    wide = lambda vs: max((a.co - vs[0].co).length for a in vs)
    while True:
        ways = {}                                           # point → the points a new face would go on to
        for e in bm.edges:
            if e.is_boundary and all(among(v) for v in e.verts):
                l = e.link_loops[0]
                ways.setdefault(l.link_loop_next.vert, []).append(l.vert)
        best = None
        for start in ways:
            back, queue = {start: None}, [start]
            for v in queue:
                for w in ways.get(v, []):
                    if w is start:
                        path = [v]
                        while back[path[-1]] is not None:
                            path.append(back[path[-1]])
                        if len(path) > 2 and wide(path) < reach and not bm.faces.get(path) \
                                and (best is None or len(path) < len(best)):
                            best = path[::-1]
                    elif w not in back:
                        back[w] = v
                        queue.append(w)
            if best and len(best) == 3:
                break
        if not best:
            return [f for f in made if f.is_valid]
        places = [[l[uv].uv.copy() for l in v.link_loops] for v in best]
        picks = [[min(ps, key=lambda q: (q - first).length) for ps in places] for first in places[0]]
        spread = lambda pick: max((q - pick[0]).length for q in pick)
        pick = min(picks, key=spread)
        if spread(pick) > 0.03:                             # the middle of the topmost face beside it: the dark back
            f = max((f for v in best for f in v.link_faces), key=lambda f: f.calc_center_median().z)
            pick = [sum((l[uv].uv for l in f.loops), Vector((0, 0))) / len(f.loops)] * len(best)
        f = bm.faces.new(best)
        f.material_index = 0
        for l, q in zip(f.loops, pick):
            l[uv].uv = q
        f.normal_update()
        made += bmesh.ops.triangulate(bm, faces=[f], ngon_method="EAR_CLIP")["faces"] if len(best) > 3 else [f]


def repair(mesh):
    me = mesh.data
    me.transform(mesh.matrix_world)
    mesh.parent = None
    mesh.matrix_world.identity()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
    # points of open borders that miss each other by a hair
    bmesh.ops.remove_doubles(bm, verts=[v for v in bm.verts if any(e.is_boundary for e in v.link_edges)], dist=0.0025)
    side_of = bm.verts.layers.int.new("side")
    patch = bm.faces.layers.int.new("patch")
    uv = bm.loops.layers.uv.active
    line, body = Line(TAIL), Line(BODY)
    tail = {}                                               # point of the tail → length along its line
    for v in bm.verts:
        if v.co.z > 0.2:
            continue
        i, d = line.near(v.co.xy)
        s = line.s[i]
        r = np.interp(s / line.length, [0, 0.1, 0.3, 0.55, 0.75, 1], [0.01, 0.045, 0.075, 0.08, 0.055, 0.01])
        if d - r < body.near(v.co.xy)[1] - 0.1 or (s > 0.72 and d < r + 0.045):
            tail[v] = s
    cut = [f for f in bm.faces if 0 < sum(v in tail for v in f.verts) < len(f.verts)]
    print("tail", len(tail), "cut", len(cut))
    bmesh.ops.delete(bm, geom=cut, context="FACES")
    tail = {v: s for v, s in tail.items() if v.is_valid}
    # what is left of the false tip on the side of the ring
    rest = [v for v in bm.verts if v not in tail and v.co.z < 0.12 and v.co.y > 0.1 and v.co.x > -0.12
            and line.s[line.near(v.co.xy)[0]] < 0.6 and line.near(v.co.xy)[1] < 0.09 and body.near(v.co.xy)[1] > 0.088]
    bmesh.ops.delete(bm, geom=rest, context="VERTS")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    print("rest", len(rest), "slits", len(close(bm, uv, lambda v: v not in tail)),
          "neck", len(close(bm, uv, lambda v: v.co.z > 0.17, 0.4)))
    tail = {v: s for v, s in tail.items() if v.is_valid}
    entry = Line(ENTRY)
    first = KEEP - entry.length                             # what lies before it is the false tip
    # the half width along the tail as it is, to bring the thick end to WIDTH
    side = {v: float((np.array(v.co.xy) - line.at(s)[0]) @ np.array([-line.at(s)[1][1], line.at(s)[1][0]]))
            for v, s in tail.items()}
    steps = np.linspace(0, line.length, 40)
    band = [[side[v] for v, s in tail.items() if abs(s - k) < 0.04] for k in steps]
    lo, hi = [np.array([f(b) for b in band]) for f in (min, max)]
    for v, s in tail.items():
        if s >= KEEP or s < first:
            continue
        k = min(1.0, (KEEP - s) / 0.12)
        k = k * k * (3 - 2 * k)
        a, b = np.interp(s, steps, lo), np.interp(s, steps, hi)
        mid, wide = (a + b) / 2, (b - a) / 2
        (p, t), (p0, t0) = entry.at(KEEP - s), line.at(s)
        t = -t                                              # ENTRY runs from KEEP into the body, TAIL the other way
        off = side[v] - mid
        off *= 1 + k * (WIDTH / wide - 1)
        off += mid * (1 - k)
        along = float((np.array(v.co.xy) - p0) @ t0)
        q = p + t * along + np.array([-t[1], t[0]]) * off
        v.co.x, v.co.y = q
    for v, s in tail.items():
        v[side_of] = 2 if s > first + 0.05 else 0
    bmesh.ops.delete(bm, geom=[v for v, s in tail.items() if s < first], context="VERTS")
    close(bm, uv, lambda v: v[side_of] == 2)                # the slits of the tail and the cut on its inner side; its
    close(bm, uv, lambda v: v[side_of] == 2, 0.4)           # end in the body stays open
    # the wound along the ring: closed, divided and rounded as the ring is. Marks in the mesh, since a division makes
    # every reference to a point or a face stale
    for v in bm.verts:
        i, d = line.near(v.co.xy)
        v[side_of] = int(v not in tail and v.co.y > 0.1 and v.co.x > -0.15 and line.s[i] < 0.68 and d < 0.13)
    skin = close(bm, uv, lambda v: v[side_of] == 1, 9.0)
    print("wound", len(skin))
    for f in skin:
        f[patch] = 1
    was = {tuple(v.co) for v in bm.verts}
    for _ in range(3):
        long = [e for e in bm.edges if e.calc_length() > 0.04 and e.link_faces and all(f[patch] for f in e.link_faces)]
        if not long:
            break
        bmesh.ops.subdivide_edges(bm, edges=long, cuts=1)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
    new = [v for v in bm.verts if tuple(v.co) not in was or v[side_of] == 1 and v.co.z < 0.13
           and body.near(v.co.xy)[1] > RING[0] * math.sqrt(max(0.0, 1 - ((v.co.z - 0.08) / RING[1]) ** 2))]
    print("wound points", len(new))
    for v in new:
        i, d = body.near(v.co.xy)
        out = (np.array(v.co.xy) - body.p[i]) / max(d, 1e-6)
        a = math.atan2(v.co.z - 0.08, d)
        v.co.xy = body.p[i] + out * RING[0] * math.cos(a)
        v.co.z = max(0.002, 0.08 + RING[1] * math.sin(a))
    for f in bm.faces:
        f.smooth = True
    bm.verts.layers.int.remove(bm.verts.layers.int["side"])
    bm.faces.layers.int.remove(bm.faces.layers.int["patch"])
    bm.to_mesh(me)
    bm.free()
    if me.has_custom_normals:
        me.attributes.remove(me.attributes["custom_normal"])
    me.update()
    # the normal of a point by the area of its faces: a filled slit has corners but no area, and would dent the light
    n = np.zeros((len(me.vertices), 3))
    for f in me.polygons:
        for i in f.vertices:
            n[i] += np.array(f.normal) * f.area
    n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]
    me.normals_split_custom_set_from_vertices([tuple(k) for k in n])


# the middle of the neck, from its foot to the head and the snout
NECK = [(0.100, -0.120, 0.09), (0.065, -0.085, 0.20), (0.062, -0.025, 0.30), (0.055, 0.000, 0.39),
        (0.030, -0.055, 0.46), (-0.015, -0.140, 0.465), (-0.055, -0.225, 0.465), (-0.045, -0.440, 0.45)]
BODY_BONES, TAIL_BONES = 10, 11


def tail_way():
    """The line of the tail as it lies now, from inside the body to the tip: [(x, y, z)]."""
    entry, line = Line(ENTRY), Line(TAIL)
    way = [entry.at(s)[0] for s in np.linspace(entry.length, 0, 60, endpoint=False)]
    way += [line.at(s)[0] for s in np.linspace(KEEP, line.length, 100)]
    return [(p[0], p[1], z) for p, z in zip(way, np.interp(np.arange(160), [0, 90, 159], [0.065, 0.055, 0.03]))]


def bones_of():
    # `hips` lies straight behind `head`, so that the game does not turn the model (MonsterBody)
    bones = {"hips": ((-0.055, 0.05, 0.04), (-0.055, 0.05, 0.12), None)}
    body = Line(BODY)
    at = [(*body.at(s)[0], 0.08) for s in np.linspace(0, body.length, BODY_BONES + 1)]
    for i in range(BODY_BONES):                             # a closed ring: every bone hangs on the hips, none on another
        bones["body_%d" % i] = (at[i], at[i + 1], "hips")
    for i in range(len(NECK) - 1):
        name = "head" if i == len(NECK) - 2 else "neck_%d" % i
        bones[name] = (NECK[i], NECK[i + 1], "neck_%d" % (i - 1) if i else "body_0")
    way = tail_way()
    at = [way[int(round(k))] for k in np.linspace(0, len(way) - 1, TAIL_BONES + 1)]
    for i in range(TAIL_BONES):
        bones["tail_%d" % i] = (at[i], at[i + 1], "tail_%d" % (i - 1) if i else "body_2")
    return bones


def weights_of(mesh, bones):
    """Neck and body by the distance along the surface, the tail (a piece of its own) by the length along its line."""
    me = mesh.data
    links = [[] for _ in me.vertices]
    for e in me.edges:
        a, b = e.vertices
        links[a].append(b)
        links[b].append(a)
    first = min(me.vertices, key=lambda v: (v.co - Vector((0.49, -0.04, 0.06))).length).index
    tail, queue = {first}, [first]
    for i in queue:
        for j in links[i]:
            if j not in tail:
                tail.add(j)
                queue.append(j)
    weights = rig._by_distance(mesh, {n: b for n, b in bones.items() if n != "hips" and not n.startswith("tail_")})
    ring = Line(BODY)                                       # the neck lets go of the ring soon after its foot
    for v in me.vertices:
        foot = Vector(NECK[1])                              # the scutes of the ring reach as high as the foot of the neck
        if v.co.z < 0.18 or v.co.z < 0.25 and (v.co.xy - foot.xy).length > 0.13:
            k = 1.0 - min(1.0, max(0.0, (ring.s[ring.near(v.co.xy)[0]] - 0.06) / 0.16))
            w = {n: x * (k if n.startswith("neck_") or n == "head" else 1.0) for n, x in weights[v.index].items()}
            total = sum(w.values())
            weights[v.index] = {n: x / total for n, x in w.items()}
    names = [n for n in bones if n != "hips" and not n.startswith("tail_")]
    grid = np.array([[weights[i].get(n, 0.0) for n in names] for i in range(len(me.vertices))])
    a, b = np.array([e.vertices for e in me.edges]).T
    count = np.maximum(np.bincount(np.r_[a, b], minlength=len(grid)), 1)[:, None]
    for _ in range(15):                                     # softens the border between neck and ring
        mean = np.zeros_like(grid)
        np.add.at(mean, a, grid[b])
        np.add.at(mean, b, grid[a])
        grid = 0.4 * grid + 0.6 * mean / count
    weights = [dict(zip(names, (float(x) for x in row))) for row in grid]
    way = np.array(tail_way())[:, :2]
    for i in tail:
        k = int(np.linalg.norm(way - np.array(me.vertices[i].co.xy), axis=1).argmin())
        x = k / (len(way) - 1) * TAIL_BONES - 0.5
        lo = max(0, min(TAIL_BONES - 1, math.floor(x)))
        hi = min(TAIL_BONES - 1, lo + 1)
        part = min(1.0, max(0.0, x - lo)) if hi > lo else 0.0
        weights[i] = {"tail_%d" % lo: 1.0 - part}
        if part:
            weights[i]["tail_%d" % hi] = part
    return weights


NECKS = ["neck_%d" % i for i in range(6)]
TAILS = ["tail_%d" % i for i in range(TAIL_BONES)]


def ripple(arm, act, size, cycles):
    """A wave that runs through the ring, from the neck to its end: each bone of the body shifts across its length."""
    for i in range(1, BODY_BONES):
        name = "body_%d" % i
        across = motion.up_in_armature(arm).cross(motion.bone_dir(arm, name)).normalized()
        motion.move(arm, act, name, lambda t, i=i, a=across: a * size * math.sin(2 * math.pi * cycles * t - 0.9 * i))


def build_clips(arm):
    up = motion.up_in_armature(arm)
    idle = rig.make_idle(arm)
    parts = {n: (0.0, 0.9, 0.35 * i, 0.7) for i, n in enumerate(NECKS)}
    parts["head"] = (0.0, 1.6, 2.6, 2.0)
    for i, n in enumerate(TAILS):
        parts[n] = (0.0, 0.0, 0.45 * i, 5.0 * (i / (TAIL_BONES - 1)) ** 1.5)
    motion.sway(arm, idle, parts)
    ripple(arm, idle, 0.003, 1)

    walk = motion.still(arm, "Idle", "Walk", 24)
    parts = {n: (1.0, 0.6, 0.5 * i, 2.4) for i, n in enumerate(NECKS)}
    parts["head"] = (-5.0, 1.0, 3.0, -5.0)                  # the head stays on the way while the neck swings
    for i, n in enumerate(TAILS):
        parts[n] = (0.0, 0.0, 0.75 * i, 3.0 + 6.0 * i / (TAIL_BONES - 1))
    motion.sway(arm, walk, parts)
    ripple(arm, walk, 0.016, 1)

    hit = {n: {"lean": attacks.rest((0.2, a), (0.5, 0.35 * a))} for n, a in zip(NECKS, [-6, -7, -7, -6, -4, -3])}
    hit["head"] = {"lean": attacks.rest((0.2, -10), (0.35, 8)), "side": attacks.rest((0.2, 10), (0.5, -4))}
    for i, n in enumerate(TAILS[3:]):
        hit[n] = {"side": attacks.rest((0.25, 5), (0.55, -3))}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": attacks.rest((0.2, -0.04))})

    # Death: the neck rears once, falls forward to the ground and rolls on its side, the tail twitches and lies still
    keep = lambda *keys: [(0, 0)] + list(keys)
    fall = [32, 50, 32, -24, -46, -20]
    death = {n: {"lean": keep((0.18, -5), (0.6, a), (0.72, 0.93 * a), (0.85, a))} for n, a in zip(NECKS, fall)}
    death["head"] = {"lean": keep((0.18, -10), (0.6, -14), (0.85, -14)), "roll": keep((0.45, 0), (0.85, 28))}
    for i, n in enumerate(TAILS[3:]):
        death[n] = {"side": keep((0.2, 5), (0.4, -5), (0.6, 3), (0.8, -1), (1, 0))}
    motion.posed(arm, "Idle", "Death", 36, death)


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    repair(mesh)
    for img in list(bpy.data.images):                             # the normals came at 4096, more than a figure shows
        if max(img.size) > 2048:
            img.scale(2048, 2048)
            img.filepath_raw = os.path.join(bpy.app.tempdir, "mirefang_normal.jpg")
            img.file_format = "JPEG"
            img.save()
            name, space = img.name, img.colorspace_settings.name
            small = bpy.data.images.load(img.filepath_raw)
            small.colorspace_settings.name = space
            img.user_remap(small)
            bpy.data.images.remove(img)
            small.name = name
    bones = bones_of()
    arm = rig.make_rig(mesh, bones, weights_of(mesh, bones))
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "mirefang")
    casts.make(arm, "mirefang")
    motion.save(dst)
