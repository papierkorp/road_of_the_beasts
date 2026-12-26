"""The rig of a model whose file holds a mesh and a texture only (the file of Tripo before its rigger), made by hand:
the bones are given as {name: (head, tail, parent)}, the weights come from the distance of every point to the bones
along the surface, and `make_idle` starts the clip Idle on which the others are shaped. Used by hookvine.py and
bladebamboo.py."""
import math

import heapq

import bmesh
import bpy
from mathutils import Vector

import motion

POWER, SOFT, MOST, LEAST, SEED = 3.0, 0.03, 4, 0.08, 0.05   # a weight under LEAST is dropped; SEED: reach of a bone


def segment_distance(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - (a + ab * t)).length


def _by_distance(mesh, bones):
    # the weights: every point by its distance along the surface to every bone, the nearest ones most. Along the
    # surface, since the tip of a hook lies against the claws of a foot, and by the straight line they would share
    # their weights. The points of a seam (a place twice in the mesh) are one point here.
    me = mesh.data
    bm = bmesh.new()
    bm.from_mesh(me)
    orig = list(bm.verts)
    twin = bmesh.ops.find_doubles(bm, verts=orig[:], dist=0.0005)["targetmap"]
    ends = [[] for _ in orig]
    for e in bm.edges:
        a, b = e.verts[0].index, e.verts[1].index
        d = (e.verts[0].co - e.verts[1].co).length
        ends[a].append((b, d))
        ends[b].append((a, d))
    for v, t in twin.items():                  # a point twice in the mesh is one point: a link of no length
        ends[v.index].append((t.index, 0.0))
        ends[t.index].append((v.index, 0.0))
    where = [mesh.matrix_world @ v.co for v in orig]
    reach = {}
    for n, (h, t, _) in bones.items():
        a_, b_ = Vector(h), Vector(t)
        best = [math.inf] * len(orig)
        queue = []
        near = [segment_distance(p, a_, b_) for p in where]
        # a bone in the middle of a thick body lies further than SEED from every point of the surface (a spine, a
        # belly): it starts from the points nearest to it instead, as if its nearest surface were its own
        floor = min(near) if min(near) > SEED else 0.0
        for i, d in enumerate(near):
            if d - floor < SEED:
                best[i] = d - floor
                queue.append((best[i], i))
        heapq.heapify(queue)
        while queue:
            d, i = heapq.heappop(queue)
            if d > best[i]:
                continue
            for j, step in ends[i]:
                if d + step < best[j]:
                    best[j] = d + step
                    heapq.heappush(queue, (best[j], j))
        reach[n] = best
    weights = []
    for k in range(len(orig)):
        if all(reach[n][k] == math.inf for n in bones):    # a piece of its own that no bone reaches along the surface
            for n, (h, t, _) in bones.items():            # (foliage that floats): by the straight line instead
                reach[n][k] = segment_distance(where[k], Vector(h), Vector(t))
        w = {n: 1.0 / (reach[n][k] + SOFT) ** POWER for n in bones}
        total = sum(w.values())
        weights.append({n: x / total for n, x in w.items()})
    bm.free()
    return weights


def make_rig(mesh, bones, weights=None):
    """`weights`: [{bone: weight}] for every point of the mesh (surface.py), else by the distance along the surface."""
    data = bpy.data.armatures.new("Armature")
    arm = bpy.data.objects.new("Armature", data)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (head, tail, parent) in bones.items():
        b = data.edit_bones.new(name)
        b.head, b.tail = Vector(head), Vector(tail)
        if parent:
            b.parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    if weights is None:
        weights = _by_distance(mesh, bones)
    groups = {n: mesh.vertex_groups.new(name=n) for n in bones}
    for i, w in enumerate(weights):
        top = [kv for kv in sorted(w.items(), key=lambda kv: -kv[1])[:MOST] if kv[1] >= LEAST]
        total = sum(x for _, x in top)
        for n, x in top:
            if x / total > 0.01:
                groups[n].add([i], x / total, "REPLACE")
    mesh.parent = arm
    mod = mesh.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
    return arm


def make_idle(arm, frames=48):
    """The clip Idle as a rest pose held for `frames`; the sway is put on it after."""
    motion._reset(arm)
    act = bpy.data.actions.new("Idle")
    act.use_fake_user = True
    arm.animation_data.action = act
    for f in (0, frames):
        for pb in arm.pose.bones:
            for path in ("location", "rotation_quaternion", "scale"):
                pb.keyframe_insert(path, frame=f, group=pb.name)
    return act




def limit_to_color(mesh, bone, keep, fallback, where=None):
    """A small part that hangs from a thick one (a scarf, a chain) takes the weights of every point near it, since the
    bone lies in the middle of the body. Only the points whose colour in the texture passes `keep(r, g, b)` keep their
    weight on `bone`; the weight of the others goes to the group `fallback`. The colour of a point is the mean of the
    colours at its uv of every corner. `where(point)`, if given, must hold for the point in the world as well (the red of a
    mouth is no scarf)."""
    import numpy as np
    me = mesh.data
    img = next(i for i in bpy.data.images if "basecolor" in i.name)
    w, h = img.size
    px = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)
    uv = me.uv_layers.active.data
    total = np.zeros((len(me.vertices), 3))
    count = np.zeros(len(me.vertices))
    for loop in me.loops:
        u, v = uv[loop.index].uv
        total[loop.vertex_index] += px[min(h - 1, max(0, int(v * h))), min(w - 1, max(0, int(u * w))), :3]
        count[loop.vertex_index] += 1
    colour = total / np.maximum(count, 1)[:, None]
    group, back = mesh.vertex_groups[bone], mesh.vertex_groups[fallback]
    kept = 0
    for i, v in enumerate(me.vertices):
        weight = next((g.weight for g in v.groups if g.group == group.index), None)
        if weight is None:
            continue
        r, g, b = colour[i]
        if keep(r, g, b) and (where is None or where(mesh.matrix_world @ v.co)):
            kept += 1
        else:
            group.remove([i])
            back.add([i], weight, "ADD")
    return kept
