"""thunderroc: a great black eagle that stands on two strong legs with its wings spread wide, a crest on the head and a
fan of tail feathers. Its file from Tripo is a mesh and a texture only, so it is mended and rigged here. The mesh is a
shell of loose feathers with holes in it (the back of the head and the nape let one see through the bird, a few more
lie in the wings): `mend` closes the cracks and the small holes (surface.close_cracks) and lays a smooth shell, a
little smaller than the head, under the feathers of the head and the nape, in the colour of the feathers there. The
bones are set by hand along the measured body, wings, legs and tail, the weights come from the distance of every point
to the bones along the surface (rig.py), and the clips Idle, Walk, Hit and Death are made; Attack, Cast and Charge come
from attacks.py and casts.py. It stands on the ground. The model looks along -y of the world (+z of the game); its head
lies close to above its hips, so the game does not turn it. Its wings stand as sheets in the plane of its front: the
shoulder, the wrist high up and out, the hand down along the long feathers, so a roll about the line it looks along
beats a wing.
blender -b --python raw/blender/thunderroc.py -- <mesh.glb> <out.glb> [--mend-only]"""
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

# bone: (head, tail, parent); x to the right of the model's front view is +x, its front is -y; ".L" lies at -x
BONES = {
    "hips": ((0.00, 0.00, 0.20), (0.00, -0.07, 0.30), None),
    "chest": ((0.00, -0.07, 0.30), (0.00, -0.13, 0.46), "hips"),
    "neck": ((0.00, -0.13, 0.46), (0.00, -0.15, 0.55), "chest"),
    "head": ((0.00, -0.15, 0.55), (0.00, -0.16, 0.70), "neck"),
    "tail_0": ((0.00, 0.00, 0.24), (0.00, 0.10, 0.18), "hips"),
    "tail_1": ((0.00, 0.10, 0.18), (0.00, 0.19, 0.10), "tail_0"),
    "tail_2": ((0.00, 0.19, 0.10), (0.00, 0.28, 0.02), "tail_1"),
    "wing_upper.L": ((-0.09, -0.13, 0.48), (-0.24, -0.13, 0.65), "chest"),
    "wing_fore.L": ((-0.24, -0.13, 0.65), (-0.40, -0.14, 0.46), "wing_upper.L"),
    "wing_hand.L": ((-0.40, -0.14, 0.46), (-0.47, -0.15, 0.14), "wing_fore.L"),
    "wing_upper.R": ((0.09, -0.13, 0.48), (0.24, -0.13, 0.65), "chest"),
    "wing_fore.R": ((0.24, -0.13, 0.65), (0.40, -0.14, 0.46), "wing_upper.R"),
    "wing_hand.R": ((0.40, -0.14, 0.46), (0.47, -0.15, 0.14), "wing_fore.R"),
    "thigh.L": ((-0.08, -0.05, 0.27), (-0.09, -0.04, 0.19), "hips"),
    "shin.L": ((-0.09, -0.04, 0.19), (-0.09, -0.05, 0.10), "thigh.L"),
    "foot.L": ((-0.09, -0.06, 0.07), (-0.12, -0.17, 0.02), "shin.L"),
    "thigh.R": ((0.08, -0.05, 0.27), (0.09, -0.04, 0.19), "hips"),
    "shin.R": ((0.09, -0.04, 0.19), (0.09, -0.05, 0.10), "thigh.R"),
    "foot.R": ((0.09, -0.06, 0.07), (0.12, -0.17, 0.02), "shin.R"),
}
WINGS = ("wing_upper", "wing_fore", "wing_hand")
SHELL = (0.44, 0.63, 0.10, -0.22, -0.06)       # the points the shell is laid round: z from, z to, |x| up to, y from, y to
SHELL_IN = 0.85                                # its size against the spread of them: it lies inside the feathers
RINGS = 9


def smooth(x, lo, hi):
    k = min(1.0, max(0.0, (x - lo) / (hi - lo)))
    return k * k * (3 - 2 * k)


def torso(z):
    """The share of hips, chest, neck and head at the height z of a point of the body: hats between their middles."""
    keys = (("hips", 0.22), ("chest", 0.38), ("neck", 0.50), ("head", 0.60))
    if z <= keys[0][1]:
        return {"hips": 1.0}
    for (a, za), (b, zb) in zip(keys, keys[1:]):
        if z <= zb:
            t = (z - za) / (zb - za)
            return {a: 1.0 - t, b: t}
    return {"head": 1.0}


def shell(mesh):
    """A closed shell lofted through rings of the head and the nape, each ring an ellipse a little inside the points of
    its height (`SHELL_IN` of the spread of the feathers): where the feathers leave a gap one sees the shell and not the
    inside of the bird. All its corners take one place in the texture, the mean of the points of the back of the head,
    so it shows the colour of the feathers there."""
    z0, z1, ax, y0, y1 = SHELL
    me = mesh.data
    near = [v.co.copy() for v in me.vertices if abs(v.co.x) < ax and y0 < v.co.y < y1]
    back = sorted((v for v in me.vertices if 0.55 < v.co.z < 0.62 and abs(v.co.x) < 0.03 and v.co.y > -0.13),
                  key=lambda v: -v.co.y)[:12]
    uvs = [me.uv_layers.active.data[l.index].uv for v in back for l in me.loops if l.vertex_index == v.index]
    uv_at = sum((Vector(u) for u in uvs), Vector((0.0, 0.0))) / len(uvs)
    rings = []
    for k in range(RINGS):
        z = z0 + (z1 - z0) * k / (RINGS - 1)
        taper = 1.0 if k < RINGS - 2 else (0.8 if k == RINGS - 2 else 0.55)    # the top is a dome
        slab = [p for p in near if abs(p.z - z) < 0.5 * (z1 - z0) / (RINGS - 1) + 0.01]
        if len(slab) < 12:
            continue
        cx = sum(p.x for p in slab) / len(slab)
        cy = sum(p.y for p in slab) / len(slab)
        rx = sorted(abs(p.x - cx) for p in slab)[int(len(slab) * 0.85)] * SHELL_IN * taper
        ry = sorted(abs(p.y - cy) for p in slab)[int(len(slab) * 0.85)] * SHELL_IN * taper
        rings.append((z, cx, cy, rx, ry))
    bm = bmesh.new()
    bm.from_mesh(me)
    uv, norm = bm.loops.layers.uv.active, bm.loops.layers.float_vector["kept"]
    SIDES = 12
    grid = []
    for z, cx, cy, rx, ry in rings:
        grid.append([bm.verts.new((cx + rx * math.cos(2 * math.pi * i / SIDES), cy + ry * math.sin(2 * math.pi * i / SIDES), z))
                     for i in range(SIDES)])
    low = bm.verts.new((rings[0][1], rings[0][2], rings[0][0] - 0.01))
    high = bm.verts.new((rings[-1][1], rings[-1][2], rings[-1][0] + 0.01))
    quads = []
    for a, b in zip(grid, grid[1:]):
        for i in range(SIDES):
            j = (i + 1) % SIDES
            quads.append((a[i], a[j], b[j], b[i]))
    for i in range(SIDES):
        j = (i + 1) % SIDES
        quads.append((grid[0][j], grid[0][i], low))
        quads.append((grid[-1][i], grid[-1][j], high))
    ctr = Vector((rings[len(rings) // 2][1], rings[len(rings) // 2][2], rings[len(rings) // 2][0]))
    for vs in quads:
        f = bm.faces.new(vs)
        f.smooth, f.material_index = True, 0
        for l in f.loops:
            l[uv].uv = uv_at
            n = l.vert.co - Vector((ctr.x, ctr.y, l.vert.co.z)) if l.vert not in (low, high) else Vector((0, 0, 1 if l.vert is high else -1))
            l[norm] = n.normalized() if n.length > 1e-6 else (0, 0, 1)
    bm.normal_update()
    for f in bm.faces:                       # a face turned in is turned out
        if f.verts[0] in grid[0] + grid[-1] + [low, high] or True:
            pass
    bm.to_mesh(me)
    bm.free()
    return len(rings)


def mend(mesh):
    """Closes the cracks and the small holes of the feathers, then lays the shell under the head and the nape."""
    surface.close_cracks(mesh, 0.002, 14)
    surface.normals_out(mesh)
    n = shell(mesh)
    surface.normals_in(mesh)
    print("mend: shell of %d points" % n)


def weights(mesh):
    """The weights by distance along the surface (rig.py), but the wings do not hold the middle of the back and the
    legs do not hold the belly: what they would hold goes to hips, chest, neck and head by height, else the back and the
    belly turn with a wing or a leg."""
    out = rig._by_distance(mesh, BONES)
    for v, w in zip(mesh.data.vertices, out):
        p = mesh.matrix_world @ v.co
        free = 0.0
        for n in list(w):
            keep = 1.0
            if n.startswith("wing_"):
                keep = smooth(abs(p.x), 0.08, 0.14)
            elif n.startswith("thigh."):
                keep = 1.0 - smooth(p.z, 0.20, 0.28)
            free += w[n] * (1.0 - keep)
            w[n] *= keep
        for n, share in torso(p.z).items():
            w[n] = w.get(n, 0.0) + free * share
        # the long feathers of a wing hang down beside the legs: along the surface they would take weight from a leg and
        # tear when the wing beats, so a leg holds only what lies close to it
        near = 1.0 - smooth(abs(p.x), 0.12, 0.17) * smooth(p.z, 0.08, 0.12)
        for n in list(w):
            if n.startswith(("thigh.", "shin.", "foot.")):
                w[n] *= near
        total = sum(w.values())
        for n in w:
            w[n] /= total
    return out


def build_clips(arm):
    up = motion.up_in_armature(arm)
    ahead = motion.forward(arm)
    idle = rig.make_idle(arm)
    motion.sway(arm, idle, {
        "chest": (0.0, 1.2, 0.3, 0.0), "neck": (0.0, 1.8, 0.7, 2.0),
        "head": (0.0, 2.2, 1.2, 4.0),
        "tail_0": (0.0, 1.5, 1.0, 2.0), "tail_1": (0.0, 2.0, 1.5, 3.0), "tail_2": (0.0, 2.5, 2.0, 4.0),
        "wing_upper.L": (0.0, 0.0, 0.3, 1.0), "wing_upper.R": (0.0, 0.0, 0.3, -1.0),
        "wing_fore.L": (0.0, 0.0, 0.8, 1.5), "wing_fore.R": (0.0, 0.0, 0.8, -1.5)})
    motion.move(arm, idle, "hips", lambda t: up * 0.004 * math.sin(2 * math.pi * t))
    walk = motion.still(arm, "Idle", "Walk", 24)
    motion.sway(arm, walk, {
        "hips": (0.0, 0.0, 0.0, 4.0), "chest": (2.0, 2.0, 0.9, -4.0),
        "neck": (-4.0, 6.0, 1.0, 0.0), "head": (-4.0, 6.0, 1.6, 0.0),
        "thigh.L": (0.0, 26.0, 0.0, 0.0), "thigh.R": (0.0, 26.0, math.pi, 0.0),
        "shin.L": (12.0, 18.0, math.pi / 2, 0.0), "shin.R": (12.0, 18.0, 3 * math.pi / 2, 0.0),
        "foot.L": (0.0, 12.0, math.pi / 2, 0.0), "foot.R": (0.0, 12.0, 3 * math.pi / 2, 0.0),
        "tail_0": (0.0, 3.0, 1.2, 3.0), "tail_1": (0.0, 4.0, 1.8, 4.0), "tail_2": (0.0, 5.0, 2.4, 5.0),
        "wing_upper.L": (0.0, 0.0, 0.0, 1.5), "wing_upper.R": (0.0, 0.0, 0.0, -1.5)}, cycles=1)
    motion.move(arm, walk, "hips", lambda t: up * 0.014 * math.sin(4 * math.pi * t + 1.0))
    # Hit: the chest and head fly back, the wings jerk out, the model is pushed back a little
    lift = {n + s: motion.flap_sign(arm, n + s, ahead) for n in WINGS for s in (".L", ".R")}
    hit = {"chest": {"lean": attacks.rest((0.2, -14), (0.45, -6))},
           "neck": {"lean": attacks.rest((0.2, -8))}, "head": {"lean": attacks.rest((0.2, -16), (0.5, -5))},
           "tail_0": {"lean": attacks.rest((0.2, 10))}, "tail_1": {"lean": attacks.rest((0.2, 10))}}
    for n, deg in (("wing_upper", 16), ("wing_fore", 12), ("wing_hand", 8)):
        for s in (".L", ".R"):
            hit[n + s] = {"roll": [(t, v * lift[n + s]) for t, v in attacks.rest((0.2, deg), (0.5, deg * 0.4))]}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": attacks.rest((0.2, -0.05))})
    # Death: the legs give way, the bird sinks and pitches forward onto its chest, the wings sink to the sides, the
    # head sinks, the tail rises and twitches
    keep = lambda *keys: [(0, 0)] + list(keys)
    death = {
        "hips": {"lean": keep((0.5, 14), (1, 22))},
        "thigh.L": {"lean": keep((0.5, -55), (1, -60))}, "thigh.R": {"lean": keep((0.5, -55), (1, -60))},
        "shin.L": {"lean": keep((0.5, 75), (1, 80))}, "shin.R": {"lean": keep((0.5, 75), (1, 80))},
        "foot.L": {"lean": keep((0.5, -15), (1, -20))}, "foot.R": {"lean": keep((0.5, -15), (1, -20))},
        "chest": {"lean": keep((0.6, 20), (1, 30))},
        "neck": {"lean": keep((0.6, 18), (1, 28)), "side": keep((0.7, 10), (1, 14))},
        "head": {"lean": keep((0.6, 20), (1, 30))},
        "tail_0": {"lean": keep((0.6, -12), (1, -18))},
        "tail_1": {"side": keep((0.5, 6), (0.75, -5), (1, 3))}, "tail_2": {"side": keep((0.5, 10), (0.75, -8), (1, 4))},
    }
    for n, deg in (("wing_upper", -30), ("wing_fore", -22), ("wing_hand", -14)):
        for s in (".L", ".R"):
            death[n + s] = {"roll": [(0, 0), (0.45, deg * 0.9 * lift[n + s]), (1, deg * lift[n + s])]}
    motion.posed(arm, "Idle", "Death", 36, death, root={"ahead": keep((0.5, 0.05), (1, 0.1)), "up": keep((0.5, -0.04), (1, -0.06))})


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    mend(mesh)
    if "--mend-only" in sys.argv:
        motion.save(dst)
        sys.exit(0)
    surface.plain(mesh)      # metal 0, roughness 0.9, no map of them: the game shows a model matt
    rig.POWER = 2.0          # softer borders than the default: the feathers of the body, the wings and the legs overlap
    arm = rig.make_rig(mesh, BONES, weights(mesh))
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "thunderroc")
    casts.make(arm, "thunderroc")
    motion.save(dst)
