"""bladebamboo: a stand of seven bamboo stalks tipped with spear points that walks on its roots. The rig of its file
from Tripo is not used (it holds six stalk bones of 0.2 length, its legs in one line and no bell); the mesh is taken
from it and rigged here: a hub (`hips`) and a `spine` through the bundle, two bones for each of the seven stalks, one
for the bell, one for the eyes (`head`) and two bones for each of the seven roots. The clips Idle, Walk, Hit and Death
are made here; Attack, Cast and Charge come from attacks.py and casts.py.
The model looks along -y of the world (+z of the game); its `head` lies nearly above its `hips`.
blender -b --python tools/blender/bladebamboo.py -- <file.glb> <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Vector

import attacks
import casts
import motion
import rig

# the middles of the stalks (x, y), measured on the mesh at 0.7 to 0.8 high; the roots by angle (degrees of the
# world, -90 is the front) and the distance of their tips
STALKS = [(0.22, -0.01), (-0.22, -0.01), (-0.06, 0.09), (-0.11, -0.11), (0.14, 0.13), (0.10, -0.11), (0.02, 0.04)]
ROOTS = [(-173, 0.34), (-121, 0.24), (-56, 0.28), (-2, 0.33), (43, 0.33), (83, 0.27), (124, 0.29)]


def bones():
    b = {
        "hips": ((0.0, 0.0, 0.20), (0.0, 0.0, 0.30), None),
        "spine": ((0.0, 0.0, 0.30), (0.0, 0.0, 0.60), "hips"),
        "head": ((0.0, -0.03, 0.50), (0.0, -0.03, 0.64), "spine"),
    }
    for i, (x, y) in enumerate(STALKS, 1):
        b["stalk_%d_a" % i] = ((x, y, 0.32), (x, y, 0.62), "spine")
        b["stalk_%d_b" % i] = ((x, y, 0.62), (x, y, 0.98), "stalk_%d_a" % i)
    b["bell"] = ((0.12, -0.14, 0.55), (0.12, -0.14, 0.31), "stalk_6_a")
    for i, (deg, far) in enumerate(ROOTS, 1):
        c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
        b["root_%d_a" % i] = ((0.05 * c, 0.05 * s, 0.19), (0.55 * far * c, 0.55 * far * s, 0.10), "hips")
        b["root_%d_b" % i] = ((0.55 * far * c, 0.55 * far * s, 0.10), (far * c, far * s, 0.01), "root_%d_a" % i)
    return b


def mesh_only():
    """The mesh of the file without its rig, its clips and the shapes the import makes for its bones."""
    arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]
    mesh = max((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
    mesh.parent = None
    mesh.vertex_groups.clear()
    for m in list(mesh.modifiers):
        mesh.modifiers.remove(m)
    for o in list(bpy.data.objects):
        if o != mesh:
            bpy.data.objects.remove(o)
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    for im in bpy.data.images:                     # names without odd characters: Godot makes files of them
        if im.type == "IMAGE":
            im.name = "bladebamboo_normal" if "normal" in im.name.lower() else "bladebamboo_basecolor"
    return mesh


def shake(arm, act, parts, cycles=1):
    """Turns bones in `act` on top of its keys by waves: parts[name] = [(axis, degrees, lag), …], the axis one of
    "pitch", "roll", "yaw" or a direction of the armature; a wave of `cycles` whole cycles a clip, so it loops."""
    names = list(parts)
    base, f0, f1 = motion.sample(arm, act, names)
    axes = {"pitch": motion.lean_axis(arm), "roll": motion.forward(arm), "yaw": motion.up_in_armature(arm)}

    def delta(name, t, f):
        q = motion.Quaternion()
        for axis, deg, lag in parts[name]:
            v = axes[axis] if isinstance(axis, str) else Vector(axis)
            q = q @ motion.turn(motion.bone_axis(arm, name, v), deg * math.sin(2 * math.pi * cycles * t - lag))
        return q

    motion.rekey(arm, act, base, names, delta)


def tangent(arm, root):
    """The axis a positive turn about which lowers the tip of the root `root` (and widens a stalk outward)."""
    b = arm.data.bones["root_%d_a" % root]
    r = Vector((b.tail_local.x, b.tail_local.y, 0.0)).normalized()
    return tuple(motion.up_in_armature(arm).cross(r))


def stalk_tangent(arm, i):
    x, y = STALKS[i - 1]
    r = Vector((x, y, 0.0))
    return tuple(motion.up_in_armature(arm).cross(r.normalized())) if r.length > 0.03 else None


def build_clips(arm):
    up = motion.up_in_armature(arm)
    idle = rig.make_idle(arm)
    parts = {"hips": [("pitch", 0.8, 0.0)], "spine": [("pitch", 1.0, 0.3), ("roll", 1.0, 0.0)],
             "bell": [("pitch", 9.0, 1.4), ("roll", 6.0, 2.2)]}
    for i in range(1, 8):
        parts["stalk_%d_a" % i] = [("pitch", 1.2, 0.9 * i), ("roll", 1.5, 0.9 * i + 0.5)]
        parts["stalk_%d_b" % i] = [("pitch", 2.4, 0.9 * i + 0.7), ("roll", 3.0, 0.9 * i + 1.2)]
    shake(arm, idle, parts)
    motion.move(arm, idle, "hips", lambda t: up * 0.005 * math.sin(2 * math.pi * t))
    # Walk: a shuffle on the roots, one set lifts and steps while the other holds, the stalks lean into the way
    walk = motion.still(arm, "Idle", "Walk", 24)
    parts = {"spine": [("pitch", 3.0, 0.0)], "bell": [("pitch", 10.0, 1.0)]}
    for i in range(1, 8):
        parts["stalk_%d_a" % i] = [("pitch", 2.0, 0.6 * i), ("roll", 2.5, 0.6 * i)]
        parts["stalk_%d_b" % i] = [("pitch", 4.0, 0.6 * i + 0.5), ("roll", 5.0, 0.6 * i + 0.5)]
    shake(arm, walk, parts)
    for i in range(1, 8):
        phase = 0.0 if i % 2 else math.pi
        t_axis = tangent(arm, i)
        for part, amp in (("a", -16.0), ("b", 22.0)):
            name = "root_%d_%s" % (i, part)
            cur, _, _ = motion.sample(arm, walk, [name])
            motion.rekey(arm, walk, cur, [name], lambda n, t, f, p=phase, ax=t_axis, am=amp: motion.turn(
                motion.bone_axis(arm, n, Vector(ax)), am * max(0.0, math.sin(2 * math.pi * t + p))))
    motion.move(arm, walk, "hips", lambda t: up * 0.014 * abs(math.sin(2 * math.pi * t)))
    keep = lambda *keys: [(0, 0)] + list(keys)
    hit = {"spine": {"lean": attacks.rest((0.2, -12), (0.5, -4))}, "bell": {"lean": attacks.rest((0.2, 25), (0.5, -10))}}
    for i in range(1, 8):
        hit["stalk_%d_a" % i] = {"lean": attacks.rest((0.2, -8 - i), (0.5, 3))}
        hit["stalk_%d_b" % i] = {"lean": attacks.rest((0.25, -14 - 2 * i), (0.55, 6))}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": attacks.rest((0.2, 0.04))})
    # Death: the roots give way, the stalks sink and fall forward and the bundle comes apart
    death = {"spine": {"lean": keep((0.6, 50), (1, 82))}, "head": {"lean": keep((0.6, 10), (1, 20))},
             "bell": {"lean": keep((0.6, 20), (1, 40))}}
    for i in range(1, 8):
        out = stalk_tangent(arm, i)
        death["stalk_%d_a" % i] = {"lean": keep((0.6, 8 + 2 * i), (1, 14 + 2 * i))}
        death["stalk_%d_b" % i] = {"lean": keep((0.6, 18 + 4 * i), (1, 30 + 4 * i))}
        if out:
            death["stalk_%d_a" % i][out] = keep((0.6, 10), (1, 18))
            death["stalk_%d_b" % i][out] = keep((0.6, 14), (1, 26))
        t_axis = tangent(arm, i)
        death["root_%d_a" % i] = {t_axis: keep((0.5, 16), (1, 22))}
        death["root_%d_b" % i] = {t_axis: keep((0.5, -30), (1, -40))}
    motion.posed(arm, "Idle", "Death", 36, death, root={"ahead": keep((0.6, 0.06), (1, 0.14)), "up": keep((0.5, -0.04), (1, -0.08))})


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = mesh_only()
    arm = rig.make_rig(mesh, bones())
    arm.animation_data_create()
    build_clips(arm)
    attacks.make(arm, "bladebamboo")
    casts.make(arm, "bladebamboo")
    motion.save(dst)
