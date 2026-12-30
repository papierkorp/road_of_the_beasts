"""A standing bird received from Tripo as a mesh and a texture only (ashowl.py, marshfisher.py): the skeleton, the
clips and the legs solved by inverse kinematics of dustvulture.py, with the joints of the bird measured by hand; the
weights come from the distance of every point to the bones along the surface (rig.py) instead of the hand-made
functions of dustvulture.py and razorcrow.py. Cast and Charge come from casts.py (the mantle of the Dustvulture)
before the file is written."""
import math
import os
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from mathutils import Matrix, Vector

import casts
import dustvulture as bird
import rig
import surface

CHILD = {"hips": "spine", "spine": "neck", "neck": "head"}


def setup(spots, ends, scale):
    """`spots`: the head of every bone, `ends`: the end of the bones without a child (head, tail, wing_hand,
    leg_foot); the sides of the wings and legs as `.L`, at +x."""
    for n, p in spots.items():
        bird.JOINTS[n] = (bird.JOINTS[n][0], Vector(p))
        bird.HEAD[n] = Vector(p)
    for n in bird.END:
        child = CHILD.get(n)
        for a, b in (("wing_upper", "wing_forearm"), ("wing_forearm", "wing_hand"),
                     ("leg_upper", "leg_lower"), ("leg_lower", "leg_foot")):
            if n.startswith(a + "."):
                child = n.replace(a, b)
        bird.END[n] = Vector(ends[n]) if n in ends else bird.HEAD[child]
    bird.SCALE = scale


def mirrored(left):
    """{name.L: place} → the same with name.R at -x."""
    out = dict(left)
    for n, (x, y, z) in left.items():
        if n.endswith(".L"):
            out[n[:-2] + ".R"] = (-x, y, z)
    return out


def weigh(mesh, arm):
    bones = {n: (bird.HEAD[n], bird.END[n], par) for n, (par, _) in bird.JOINTS.items()}
    weights = rig._by_distance(mesh, bones)
    groups = {n: mesh.vertex_groups.new(name=n) for n in bones}
    for i, w in enumerate(weights):
        top = [kv for kv in sorted(w.items(), key=lambda kv: -kv[1])[:rig.MOST] if kv[1] >= rig.LEAST]
        total = sum(x for _, x in top)
        for n, x in top:
            if x / total > 0.01:
                groups[n].add([i], x / total, "REPLACE")
    mesh.parent = arm
    mesh.modifiers.new("Armature", "ARMATURE").object = arm


def lift_tail(mesh, pivot, start, degrees, below):
    """Turns the tail up about the axis x through `pivot`: the points behind y = `start` and under z = `below`, the
    more the further behind (full after 0.08)."""
    pivot = Vector(pivot)
    moved = 0
    for v in mesh.data.vertices:
        p = mesh.matrix_world @ v.co
        if p.y <= start or p.z >= below:
            continue
        k = min(1.0, (p.y - start) / 0.08)
        k = k * k * (3 - 2 * k)
        turn = Matrix.Rotation(math.radians(degrees * k), 3, "X")
        v.co = mesh.matrix_world.inverted() @ (pivot + turn @ (p - pivot))
        moved += 1
    print("tail points turned:", moved)


def brighten(mesh, power):
    """Lighter shadows: the colour picture to the power `power` (under 1)."""
    import numpy as np
    image = next(i for i in mesh.data.materials[0].node_tree.nodes if i.type == "TEX_IMAGE"
                 and "basecolor" in i.image.name).image
    px = np.array(image.pixels[:], dtype=np.float32)
    px.shape = (-1, 4)
    px[:, :3] = np.clip(np.power(px[:, :3], power), 0, 1)
    image.pixels.foreach_set(px.ravel())
    image.pack()


def run(model, prepare, drop=1.0):
    """Builds the bird from the file given on the command line; `prepare(mesh)` repairs it first. `drop`: how much
    further than the Dustvulture the body sinks in Death (a bird on long legs)."""
    casts.STYLES[model] = casts.dustvulture
    casts.WIND[model] = 0.36
    save = bird.motion.save

    def finish(path):
        import bpy
        arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
        casts.make(arm, model)
        arm.animation_data.action = None
        save(path)

    def ready(mesh):
        surface.plain(mesh)
        prepare(mesh)
        mesh.name = model

    fall = bird.death

    def death(t):
        p = fall(t)
        p["move"] = Vector((p["move"].x, p["move"].y, p["move"].z * drop))
        return p

    bird.death = death
    bird.weights_at = None
    bird.weigh = weigh
    bird.motion.save = finish
    bird.main(ready)
