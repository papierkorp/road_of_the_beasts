"""cloudserpent: a long serpent dragon, coiled in loops, its head raised in front. Its file from Tripo is a mesh and a
texture only, so the rig is made here from the body itself: the distance of every point along the surface from the
snout (the surface, so that two loops that touch stay apart) is the place of the point along the body, the bones are a
chain cut at equal steps of it (`HEAD`, then `STEP`), each bone from the middle of one ring of the body to the next, and
every point is shared between the two bones whose middles lie round its place. The chain hangs from the bone `Body_3`
in the middle of the body (head chain and tail chain go out from it), which hangs from `Root`. The clips Idle, Walk,
Hit and Death are made; Attack, Cast and Charge come from attacks.py and casts.py.
It lies on the ground. The model looks along -y of the world (+z of the game); the bones carry capital names (`Head`),
so the game does not turn it.
blender -b --python raw/blender/cloudserpent.py -- <mesh.glb> <out.glb>"""
import heapq
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bmesh
import bpy
from mathutils import Vector

import attacks
import casts
import motion
import rig
import surface

HEAD = 0.27        # the length of the head bone along the body
BONES_AFTER = 18   # the bones after the head
RING = 0.04        # the ring of the body at a joint: the points within this of its place along the body
PIVOT = 10         # the bone in the middle of the body, from which the chains go out
NECK = ["Neck_%d" % i for i in range(6)]
BODY = ["Body_%d" % i for i in range(8)]
TAIL = ["Tail_%d" % i for i in range(4)]
CHAIN = ["Head"] + NECK + BODY + TAIL


def surface_distance(mesh, pick=None):
    """The distance of every point of the mesh from its snout along the surface, and the snout (the point farthest
    toward the front, -y, or the point `pick(where)` names, where the tail reaches farther than the head). The points
    of a seam (a place twice in the mesh) are one point."""
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    orig = list(bm.verts)
    twin = bmesh.ops.find_doubles(bm, verts=orig[:], dist=0.0005)["targetmap"]
    ends = [[] for _ in orig]
    for e in bm.edges:
        a, b = e.verts[0].index, e.verts[1].index
        d = (e.verts[0].co - e.verts[1].co).length
        ends[a].append((b, d))
        ends[b].append((a, d))
    for v, t in twin.items():
        ends[v.index].append((t.index, 0.0))
        ends[t.index].append((v.index, 0.0))
    where = [mesh.matrix_world @ v.co for v in orig]
    snout = pick(where) if pick else min(range(len(orig)), key=lambda i: where[i].y)
    best = [math.inf] * len(orig)
    best[snout] = 0.0
    queue = [(0.0, snout)]
    while queue:
        d, i = heapq.heappop(queue)
        if d > best[i]:
            continue
        for j, step in ends[i]:
            if d + step < best[j]:
                best[j] = d + step
                heapq.heappush(queue, (best[j], j))
    bm.free()
    return best, where


def build(mesh, pick=None):
    """The bones {name: (head, tail, parent)} and the weights of the mesh."""
    d, where = surface_distance(mesh, pick)
    length = max(d)
    edges = [0.0, HEAD] + [HEAD + (length - HEAD) * k / BONES_AFTER for k in range(1, BONES_AFTER + 1)]

    def joint(at):
        ring = [where[i] for i in range(len(d)) if abs(d[i] - at) <= RING]
        return sum(ring, Vector()) / len(ring)

    joints = [joint(e) for e in edges]
    bones = {}
    mid = joints[PIVOT]
    bones["Root"] = ((mid.x, mid.y, 0.0), (mid.x, mid.y, 0.06), None)

    def add(i):
        # a bone of the head chain points to the head (from the middle of the body outward), one of the tail chain to the tail
        a, b = joints[i], joints[i + 1]
        head, tail = (b, a) if i < PIVOT else (a, b)
        parent = "Root" if i == PIVOT else CHAIN[i + 1] if i < PIVOT else CHAIN[i - 1]
        bones[CHAIN[i]] = (tuple(head), tuple(tail), parent)

    add(PIVOT)
    for i in range(PIVOT + 1, len(CHAIN)):
        add(i)
    for i in range(PIVOT - 1, -1, -1):
        add(i)
    middles = [0.20] + [(edges[i] + edges[i + 1]) / 2 for i in range(1, len(CHAIN))]
    weights = []
    for s in d:
        if s <= middles[0]:
            weights.append({"Head": 1.0})
        elif s >= middles[-1]:
            weights.append({CHAIN[-1]: 1.0})
        else:
            i = max(k for k in range(len(CHAIN) - 1) if middles[k] <= s)
            t = (s - middles[i]) / (middles[i + 1] - middles[i])
            weights.append({CHAIN[i]: 1.0 - t, CHAIN[i + 1]: t})
    return bones, weights


def build_clips(arm):
    up = motion.up_in_armature(arm)
    idle = rig.make_idle(arm)
    # the neck breathes and sways, the head turns a little, the tail tip curls
    parts = {"Head": (0.0, 2.5, 1.6, 4.0)}
    for i, n in enumerate(NECK):
        parts[n] = (0.0, 1.2, 0.5 + 0.35 * i, 1.5)
    for i, n in enumerate(BODY):
        parts[n] = (0.0, 0.4, 1.5 + 0.3 * i, 0.8)
    for i, n in enumerate(TAIL):
        parts[n] = (0.0, 2.0 + 1.5 * i, 3.0 + 0.5 * i, 3.0 + 2.0 * i)
    motion.sway(arm, idle, parts)
    motion.move(arm, idle, "Root", lambda t: up * 0.004 * math.sin(2 * math.pi * t))
    # Walk: a wave runs through the body and the tail (two waves a clip); the turns of the bones add up along the
    # chain, so a few degrees a bone are enough
    walk = motion.still(arm, "Idle", "Walk", 24)
    wave = {}
    for i, n in enumerate(CHAIN):
        wave[n] = (0.0, 0.0, 0.55 * i, 3.5 if n in TAIL else 2.0)
    motion.sway(arm, walk, wave, cycles=2)
    keep = lambda *keys: [(0, 0)] + list(keys)
    # Hit: the head and neck snap back, the front of the body shies away
    hit = {"Head": {"lean": attacks.rest((0.2, -20), (0.5, -6)), "side": attacks.rest((0.2, 14), (0.4, -8))}}
    for n in NECK:
        hit[n] = {"lean": attacks.rest((0.2, -7), (0.5, -2))}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": attacks.rest((0.2, -0.05))})
    # Death: the head sinks and rolls onto its side, the neck falls forward, the body settles, the tail twitches
    death = {"Head": {"lean": keep((0.6, 22), (1, 34)), "roll": keep((0.7, 40), (1, 75))}}
    for k, n in enumerate(NECK):
        death[n] = {"lean": keep((0.6, 9), (1, 14))}
    for n in BODY:
        death[n] = {"side": keep((0.6, 2), (1, 3))}
    for i, n in enumerate(TAIL):
        death[n] = {"side": keep((0.4, 5 + 2 * i), (0.7, -5 - 2 * i), (1, 3))}
    motion.posed(arm, "Idle", "Death", 36, death, root={"up": keep((0.5, -0.01), (1, -0.02))})


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.plain(mesh)      # metal 0, roughness 0.9, no map of them: the game shows a model matt
    bones, weights = build(mesh)
    arm = rig.make_rig(mesh, bones, weights)
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "cloudserpent")
    casts.make(arm, "cloudserpent")
    motion.save(dst)
