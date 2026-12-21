"""The Dustvulture. Received from Tripo as FBX without a rig: this script builds the skeleton, weights the skin,
makes Idle, Walk, Attack, Hit and Death (casts.py adds Cast and Charge), lightens the dark texture and paints over two
golden arcs Tripo guessed at the left hip.
blender -b --python tools/blender/dustvulture.py -- <in.fbx> <out.glb>
The front is -y, up is +z; the legs are solved by two-bone inverse kinematics."""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import motion

V = Vector
SIDES = {"L": 1.0, "R": -1.0}  # L is the bird's left, at +x
JOINTS = {"hips": (None, V((0, 0.0, 0.30))), "spine": ("hips", V((0, -0.07, 0.45))),
          "neck": ("spine", V((0, -0.17, 0.585))), "head": ("neck", V((0, -0.23, 0.70))),
          "tail": ("hips", V((0, 0.07, 0.27)))}
END = {"hips": V((0, -0.07, 0.45)), "spine": V((0, -0.17, 0.585)), "neck": V((0, -0.23, 0.70)),
       "head": V((0, -0.34, 0.69)), "tail": V((0, 0.31, 0.05))}
TOE = {}
for s, k in SIDES.items():
    JOINTS["wing_upper." + s] = ("spine", V((0.10 * k, -0.08, 0.585)))
    JOINTS["wing_forearm." + s] = ("wing_upper." + s, V((0.23 * k, -0.11, 0.70)))
    JOINTS["wing_hand." + s] = ("wing_forearm." + s, V((0.35 * k, -0.13, 0.72)))
    END["wing_upper." + s] = JOINTS["wing_forearm." + s][1]
    END["wing_forearm." + s] = JOINTS["wing_hand." + s][1]
    END["wing_hand." + s] = V((0.44 * k, -0.14, 0.42))
    JOINTS["leg_upper." + s] = ("hips", V((0.085 * k, 0.0, 0.27)))
    JOINTS["leg_lower." + s] = ("leg_upper." + s, V((0.105 * k, 0.04, 0.165)))
    JOINTS["leg_foot." + s] = ("leg_lower." + s, V((0.115 * k, 0.0, 0.055)))
    TOE[s] = V((0.13 * k, -0.11, 0.02))
    END["leg_upper." + s] = JOINTS["leg_lower." + s][1]
    END["leg_lower." + s] = JOINTS["leg_foot." + s][1]
    END["leg_foot." + s] = TOE[s]
HEAD = {n: p for n, (_, p) in JOINTS.items()}
SCALE = 1.0  # of the ways the body and the feet travel; razorcrow.py uses these clips on a smaller bird


def load(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if path.endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=path)
    else:
        bpy.ops.import_scene.gltf(filepath=path)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    bpy.context.view_layer.objects.active = mesh
    mesh.select_set(True)
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    for o in list(bpy.data.objects):
        if o != mesh:
            bpy.data.objects.remove(o)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    mesh.name = "dustvulture"
    return mesh


def build():
    data = bpy.data.armatures.new("Armature")
    arm = bpy.data.objects.new("Armature", data)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for n, (par, _) in JOINTS.items():
        b = data.edit_bones.new(n)
        b.head, b.tail = HEAD[n], END[n]
        if par:
            b.parent = data.edit_bones[par]
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm


# ---------------------------------------------------------------- skin: smooth functions of the position

def ramp(a, b, x):
    k = max(0.0, min(1.0, (x - a) / (b - a)))
    return k * k * (3 - 2 * k)


def split(total, x, cuts, names, soft, out):
    """Shares `total` among `names` along x; cuts[i] lies between names[i] and names[i + 1]."""
    left = total
    for i, c in enumerate(cuts):
        k = ramp(c - soft, c + soft, x)
        out[names[i]] = out.get(names[i], 0.0) + left * (1 - k)
        left *= k
    out[names[-1]] = out.get(names[-1], 0.0) + left


def weights_at(p):
    x, y, z = p
    s = "L" if x > 0 else "R"
    ax = abs(x)
    w = {}
    # the wings stand out beside the body; low down only the feet reach as far
    # lower down the thighs stand wider than the shoulders, so the wing starts further out there
    out = 0.06 * (1 - ramp(0.38, 0.52, z))
    wing = ramp(0.105 + out, 0.165 + out, ax) * max(ramp(0.10, 0.14, z), ramp(0.25, 0.29, ax))
    # the feet and shanks, in front of the tail
    leg = (1 - wing) * (1 - ramp(0.20, 0.29, z)) * (1 - ramp(0.055, 0.085, y) * ramp(0.02, 0.06, z)) \
        * (1 - ramp(0.08, 0.12, y)) * ramp(0.015, 0.045, ax)
    tail = (1 - wing) * (1 - leg) * ramp(0.04, 0.12, y) * (1 - ramp(0.34, 0.42, z))
    body = max(0.0, 1 - wing - leg - tail)
    if wing > 0:
        split(wing, ax, (0.235, 0.35), ["wing_upper." + s, "wing_forearm." + s, "wing_hand." + s], 0.035, w)
    if leg > 0:
        split(leg, z, (0.068, 0.18), ["leg_foot." + s, "leg_lower." + s, "leg_upper." + s], 0.018, w)
    if tail > 0:
        w["tail"] = tail
    if body > 0:
        # the neck stands in front; the ruff behind it stays with the chest
        front = 1 - ramp(-0.13, -0.07, y)
        high = z - 0.45 * max(0.0, ax - 0.06)
        head = ramp(0.665, 0.70, high) * front
        neck = (1 - head) * ramp(0.565, 0.625, high) * front
        rest = 1 - head - neck
        w["head"] = body * head
        w["neck"] = body * neck
        split(body * rest, z, (0.38,), ["hips", "spine"], 0.07, w)
    return w


def weigh(mesh, arm):
    groups = {n: mesh.vertex_groups.new(name=n) for n in JOINTS}
    for v in mesh.data.vertices:
        w = sorted(weights_at(v.co).items(), key=lambda i: -i[1])[:4]
        total = sum(k for _, k in w)
        for n, k in w:
            if k > 1e-4:
                groups[n].add([v.index], k / total, "REPLACE")
    mesh.parent = arm
    mesh.modifiers.new("Armature", "ARMATURE").object = arm


# ---------------------------------------------------------------- texture

def paint(mesh):
    mat = mesh.data.materials[0]
    tree = mat.node_tree
    shader = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    image = shader.inputs["Base Color"].links[0].from_node.image
    w, h = image.size
    px = np.array(image.pixels[:], dtype=np.float32).reshape(h, w, 4)
    rgb = px[:, :, :3]
    # the two golden arcs at the left hip: the yellow texels of the faces there
    mask = np.zeros((h, w), bool)
    uv = mesh.data.uv_layers.active.data
    for poly in mesh.data.polygons:
        c = poly.center
        if not (c.x > 0.05 and -0.06 < c.y < 0.11 and 0.21 < c.z < 0.37):
            continue
        pts = [(uv[i].uv.x * w, uv[i].uv.y * h) for i in poly.loop_indices]
        for k in range(1, len(pts) - 1):
            a, b, d = pts[0], pts[k], pts[k + 1]
            x0, x1 = max(0, int(min(a[0], b[0], d[0])) - 1), min(w - 1, int(max(a[0], b[0], d[0])) + 2)
            y0, y1 = max(0, int(min(a[1], b[1], d[1])) - 1), min(h - 1, int(max(a[1], b[1], d[1])) + 2)
            if x1 <= x0 or y1 <= y0:
                continue
            gx, gy = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
            den = (b[1] - d[1]) * (a[0] - d[0]) + (d[0] - b[0]) * (a[1] - d[1])
            if abs(den) < 1e-6:
                continue
            u = ((b[1] - d[1]) * (gx - d[0]) + (d[0] - b[0]) * (gy - d[1])) / den
            v = ((d[1] - a[1]) * (gx - d[0]) + (a[0] - d[0]) * (gy - d[1])) / den
            mask[y0:y1, x0:x1] |= (u >= -0.05) & (v >= -0.05) & (u + v <= 1.05)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    gold = mask & (r > 0.24) & (g > 0.18) & (g > r * 0.62) & (b < g * 0.9)
    lum = rgb[gold].mean(axis=1, keepdims=True)
    rgb[gold] = lum * np.array([0.42, 0.33, 0.20], dtype=np.float32)
    print("PAINT", int(gold.sum()), "texels")
    # lighter, most in the shadows
    px[:, :, :3] = np.clip(np.power(rgb, 0.72) * 1.04, 0, 1)
    image.pixels.foreach_set(px.ravel())
    image.pack()
    for name, value in (("Metallic", 0.0), ("Roughness", 0.85)):
        sock = shader.inputs[name]
        for link in list(sock.links):
            tree.links.remove(link)
        sock.default_value = value


# ---------------------------------------------------------------- motion

def rot(axis, deg):
    return Quaternion(V(axis), math.radians(deg))


def lean(deg):  # positive: what points up tips forward, the beak goes down
    return rot((1, 0, 0), deg)


def yaw(deg):
    return rot((0, 0, 1), deg)


def roll(deg):
    return rot((0, 1, 0), deg)


def raised(s, deg):
    return roll(-SIDES[s] * deg)


def swept(s, deg):  # positive: the wing comes round to the front
    return yaw(-SIDES[s] * deg)


def smooth(k):
    k = max(0.0, min(1.0, k))
    return k * k * (3 - 2 * k)


def curve(t, keys):
    for (t0, v0), (t1, v1) in zip(keys, keys[1:]):
        if t <= t1:
            return v0 + (v1 - v0) * smooth((t - t0) / (t1 - t0))
    return keys[-1][1]


def wave(t, cycles=1, phase=0.0):
    return math.sin(2 * math.pi * (cycles * t - phase))


def wings(up=(0, 0, 0), fwd=(0, 0, 0)):
    """The turns of both wings: (upper, forearm, hand) raised and swept."""
    out = {}
    for s in SIDES:
        for bone, a, f in zip(("wing_upper.", "wing_forearm.", "wing_hand."), up, fwd):
            out[bone + s] = raised(s, a) @ swept(s, f)
    return out


def frame_of(direction, pole):
    x = direction.normalized()
    y = (pole - x * pole.dot(x)).normalized()
    return Matrix((x, y, x.cross(y))).transposed()


def pose(p):
    """p: {"move": hips offset, "turn": {bone: Quaternion in world axes, on top of its parent},
    "feet": {side: (ankle offset, Quaternion of the foot)}} -> {bone: world rotation}"""
    turn, move = p.get("turn", {}), p.get("move", V()) * SCALE
    R, H = {}, {}
    for n, (par, _) in JOINTS.items():
        if n.startswith("leg_"):
            continue
        H[n] = HEAD[n] + move if par is None else H[par] + R[par] @ (HEAD[n] - HEAD[par])
        R[n] = turn.get(n, Quaternion()) @ (R[par] if par else Quaternion())
    for s in SIDES:
        up, low, foot = "leg_upper." + s, "leg_lower." + s, "leg_foot." + s
        off, paw = p.get("feet", {}).get(s, (V(), Quaternion()))
        hip = H["hips"] + R["hips"] @ (HEAD[up] - HEAD["hips"])
        target = HEAD[foot] + off * SCALE
        a, b = (HEAD[low] - HEAD[up]).length, (HEAD[foot] - HEAD[low]).length
        line = target - hip
        d = max(abs(a - b) + 1e-3, min(line.length, (a + b) * 0.997))
        line.normalize()
        rest_line = (HEAD[foot] - HEAD[up]).normalized()
        pole0 = HEAD[low] - HEAD[up]
        pole0 = (pole0 - rest_line * pole0.dot(rest_line)).normalized()
        pole = pole0 - line * pole0.dot(line)
        pole.normalize()
        cos = (a * a + d * d - b * b) / (2 * a * d)
        knee = hip + line * (a * cos) + pole * (a * math.sqrt(max(0.0, 1 - cos * cos)))
        ankle = hip + line * d
        for bone, start, end in ((up, hip, knee), (low, knee, ankle)):
            old = frame_of(END[bone] - HEAD[bone], pole0)
            R[bone] = (frame_of(end - start, pole) @ old.transposed()).to_quaternion()
        R[foot] = paw
    return R


def bake(arm, name, frames, fn):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = act
    rest = {n: arm.data.bones[n].matrix_local.to_quaternion() for n in JOINTS}
    last = {}
    for f in range(1, frames + 1):
        p = fn((f - 1) / (frames - 1))
        R = pose(p)
        for n, (par, _) in JOINTS.items():
            local = R[par].inverted() @ R[n] if par else R[n]
            q = rest[n].inverted() @ local @ rest[n]
            if n in last:
                q.make_compatible(last[n])
            last[n] = q
            pb = arm.pose.bones[n]
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = q
            pb.keyframe_insert("rotation_quaternion", frame=f, group=n)
        pb = arm.pose.bones["hips"]
        pb.location = rest["hips"].inverted() @ (p.get("move", V()) * SCALE)
        pb.keyframe_insert("location", frame=f, group="hips")


def idle(t):
    turn = wings(up=(2.2 * wave(t, 1, 0.05), 1.5 * wave(t, 1, 0.12), 2.0 * wave(t, 1, 0.2)))
    turn.update({"spine": lean(1.5 * wave(t)), "neck": lean(2.0 * wave(t, 1, 0.1)) @ yaw(5 * wave(t, 1, 0.3)),
                 "head": lean(-2.0 * wave(t, 1, 0.15)) @ yaw(7 * wave(t, 1, 0.38)), "tail": lean(-1.5 * wave(t))})
    return {"move": V((0, 0, 0.006 * wave(t))), "turn": turn}


def walk(t):
    """A vulture's rolling strut: the weight over the standing leg, the head bobbing."""
    stance, stride, lift = 0.62, 0.11, 0.06
    feet = {}
    for s, phase in (("L", 0.0), ("R", 0.5)):
        u = (t + phase) % 1.0
        if u < stance:
            feet[s] = (V((0, stride * (u / stance - 0.5), 0)), Quaternion())
        else:
            k = (u - stance) / (1 - stance)
            up = math.sin(math.pi * k)
            feet[s] = (V((0, stride * (0.5 - smooth(k)), lift * up)), lean(28 * up))
    turn = wings(up=(-6 + 3 * wave(t, 2, 0.1), -5, 3 * wave(t, 2, 0.25)), fwd=(-6, 0, 0))
    turn.update({"hips": roll(4 * wave(t, 1, 0.55)) @ yaw(3 * wave(t)), "spine": lean(5 + 2 * wave(t, 2)),
                 "neck": lean(4 * wave(t, 2, 0.2)), "head": lean(-4 - 4 * wave(t, 2, 0.2)),
                 "tail": yaw(5 * wave(t))})
    return {"move": V((0.018 * wave(t, 1, 0.05), 0, -0.012 + 0.008 * wave(t, 2))), "turn": turn, "feet": feet}


def attack(t):
    """The wings go up and back, then it lunges and drives the beak down while the wings beat forward."""
    y = curve(t, [(0, 0), (0.35, 0.05), (0.52, -0.09), (0.68, -0.085), (1, 0)])
    z = curve(t, [(0, 0), (0.35, 0.0), (0.52, -0.035), (0.68, -0.03), (1, 0)])
    up = (curve(t, [(0, 0), (0.35, 20), (0.55, -14), (0.7, -8), (1, 0)]),
          curve(t, [(0, 0), (0.37, 12), (0.58, -10), (0.74, -4), (1, 0)]),
          curve(t, [(0, 0), (0.39, 14), (0.6, -12), (0.78, 0), (1, 0)]))
    fwd = (curve(t, [(0, 0), (0.35, -12), (0.55, 40), (0.7, 30), (1, 0)]),
           curve(t, [(0, 0), (0.37, -8), (0.58, 18), (0.74, 10), (1, 0)]), 0)
    turn = wings(up, fwd)
    turn.update({"spine": lean(curve(t, [(0, 0), (0.35, -12), (0.52, 22), (0.68, 18), (1, 0)])),
                 "neck": lean(curve(t, [(0, 0), (0.35, -20), (0.52, 24), (0.68, 16), (1, 0)])),
                 "head": lean(curve(t, [(0, 0), (0.35, 14), (0.48, -10), (0.58, 26), (0.72, 10), (1, 0)])),
                 "tail": lean(curve(t, [(0, 0), (0.35, -3), (0.55, 14), (0.68, 11), (1, 0)]))})
    return {"move": V((0, y, z)), "turn": turn}


def hit(t):
    k = curve(t, [(0, 0), (0.22, 1), (0.45, 0.55), (1, 0)])
    turn = wings(up=(14 * k, 6 * k, 8 * k), fwd=(14 * k, 0, 0))
    turn["wing_upper.L"] = raised("L", 22 * k) @ swept("L", 14 * k)
    turn.update({"spine": lean(-12 * k) @ roll(5 * k), "neck": lean(-14 * k), "head": lean(10 * k) @ yaw(20 * k),
                 "tail": lean(10 * k)})
    return {"move": V((0, 0.05 * k, -0.02 * k)), "turn": turn}


def death(t):
    """A last rear with the wings up, then the legs fold, the breast hits the ground and the wings sprawl."""
    jolt = curve(t, [(0, 0), (0.18, 1), (0.36, 0), (1, 0)])
    k = curve(t, [(0, 0), (0.18, 0), (0.62, 1), (0.71, 0.94), (0.82, 1), (1, 1)])
    turn = wings(up=(24 * jolt - 4 * k, 14 * jolt - 1 * k, 10 * jolt + 6 * k), fwd=(6 * k, 0, 0))
    for s in SIDES:  # laid flat: the hanging feathers point back
        turn["wing_upper." + s] = turn["wing_upper." + s] @ lean(14 * k)
    turn.update({"hips": lean(48 * k), "spine": lean(-10 * jolt + 16 * k),
                 "neck": lean(-18 * jolt + 22 * k) @ yaw(14 * k), "head": lean(10 * jolt - 8 * k) @ roll(30 * k),
                 "tail": lean(-28 * k)})
    feet = {s: (V((0.035 * k * q, 0.05 * k, 0)), Quaternion()) for s, q in SIDES.items()}
    return {"move": V((0, 0.02 * jolt - 0.02 * k, -0.15 * k)), "turn": turn, "feet": feet}


def main(prepare=paint):
    src, out = motion.args()
    mesh = load(src)
    prepare(mesh)
    arm = build()
    weigh(mesh, arm)
    for name, frames, fn in (("Idle", 49, idle), ("Walk", 33, walk), ("Attack", 33, attack), ("Hit", 21, hit),
                             ("Death", 41, death)):
        bake(arm, name, frames, fn)
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis.identity()
    motion.save(out)


if __name__ == "__main__":
    main()
