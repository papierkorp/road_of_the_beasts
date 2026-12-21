"""The Dunecrawler. Tripo laid a template skeleton beside the mesh (legs next to the legs, a straight tail through a
curled one), so this script moves the joints into the mesh, weights the skin anew and makes all five clips. The legs are
solved by two-bone inverse kinematics, so the feet stay on the ground. Input is the model as received.
blender -b --python tools/blender/dunecrawler.py -- <in.glb> <out.glb>
The front of the model is -x, up is +z; the armature has no turn."""
import math
import os
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import motion

V = Vector
JOINTS = {  # name: (parent, position)
    "hips": (None, (0.07, 0.0, 0.25)),
    "spine": ("hips", (-0.08, 0.0, 0.27)),
    "neck": ("spine", (-0.25, 0.0, 0.265)),
    "head": ("neck", (-0.33, -0.01, 0.25)),
    "tail_01": ("hips", (0.14, -0.02, 0.24)),
    "tail_02": ("tail_01", (0.235, -0.16, 0.21)),
    "tail_03": ("tail_02", (0.33, -0.28, 0.225)),
    "tail_04": ("tail_03", (0.43, -0.265, 0.29)),
    "tail_05": ("tail_04", (0.455, -0.17, 0.37)),
    "tail_06": ("tail_05", (0.42, -0.09, 0.43)),
}
LEGS = {  # key: (parent, upper, lower, foot, toe)
    "front.L": ("spine", (-0.20, -0.10, 0.25), (-0.19, -0.155, 0.15), (-0.285, -0.158, 0.098), (-0.37, -0.16, 0.025)),
    "front.R": ("spine", (-0.235, 0.12, 0.245), (-0.24, 0.205, 0.145), (-0.29, 0.252, 0.058), (-0.37, 0.255, 0.02)),
    "hind.L": ("hips", (0.075, -0.10, 0.235), (0.045, -0.17, 0.15), (0.14, -0.182, 0.068), (0.07, -0.185, 0.015)),
    "hind.R": ("hips", (0.095, 0.10, 0.23), (0.07, 0.175, 0.145), (0.11, 0.205, 0.058), (0.045, 0.21, 0.015)),
}
CLUB = V((0.36, -0.035, 0.505))
for key, (par, up, low, foot, toe) in LEGS.items():
    JOINTS[key + "_upper"] = (par, up)
    JOINTS[key + "_lower"] = (key + "_upper", low)
    JOINTS[key + "_foot"] = (key + "_lower", foot)
HEAD = {n: V(p) for n, (_, p) in JOINTS.items()}
END = {"hips": V((0.15, 0.0, 0.25)), "spine": HEAD["neck"], "neck": HEAD["head"], "head": V((-0.47, -0.015, 0.23)),
       "tail_06": CLUB}
for n, (par, _) in JOINTS.items():
    if par and n not in END and par not in ("hips", "spine", "neck"):
        END[par] = HEAD[n]
for i in range(1, 6):
    END["tail_0%d" % i] = HEAD["tail_0%d" % (i + 1)]
for key in LEGS:
    END[key + "_upper"] = HEAD[key + "_lower"]
    END[key + "_lower"] = HEAD[key + "_foot"]
    END[key + "_foot"] = V(LEGS[key][4])
RADIUS = {"hips": 0.15, "spine": 0.16, "neck": 0.10, "head": 0.09}


def fit(arm):
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    for b in eb:
        b.use_connect = False
    if "tail_06" not in eb:
        eb.new("tail_06")
    for n, (par, _) in JOINTS.items():
        b = eb[n]
        b.parent = eb[par] if par else None
        b.head, b.tail, b.roll = HEAD[n], END[n], 0.0
    bpy.ops.object.mode_set(mode="OBJECT")


# ---------------------------------------------------------------- skin

def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - a - ab * t).length


def allowed(n, p):
    if n.startswith(("front", "hind")):
        side = -1 if ".L_" in n else 1
        if p.y * side < 0.04 or p.z > 0.29:
            return False
        if n.startswith("front"):
            return -0.47 < p.x < -0.10
        # the tail passes beside the left hind leg, higher than its shin
        return -0.03 < p.x < 0.21 and not (side < 0 and p.x > 0.11 and p.z > 0.15 and p.y < -0.12)
    if n.startswith("tail"):
        return p.x > 0.11 and not (p.z < 0.12 and p.x < 0.25)
    if n == "head":
        return p.x < -0.27
    return True


def radius(n):
    if n in RADIUS:
        return RADIUS[n]
    if n.startswith("tail"):
        return 0.065
    return {"upper": 0.075, "lower": 0.06, "foot": 0.065}[n.split("_")[1]]


def weigh(mesh):
    world = mesh.matrix_world
    co = [world @ v.co for v in mesh.data.vertices]
    # the texture seams double the points: weld them by position
    key, points, of = {}, [], []
    for p in co:
        k = (round(p.x, 4), round(p.y, 4), round(p.z, 4))
        if k not in key:
            key[k] = len(points)
            points.append(p)
        of.append(key[k])
    near = [set() for _ in points]
    for e in mesh.data.edges:
        a, b = of[e.vertices[0]], of[e.vertices[1]]
        if a != b:
            near[a].add(b)
            near[b].add(a)
    weights, rigid = [], []
    for p in points:
        if (p - CLUB).length < 0.12 and p.z > 0.41:
            weights.append({"tail_06": 1.0})
            rigid.append(True)
            continue
        d = {n: seg_dist(p, HEAD[n], END[n]) / radius(n) for n in JOINTS if allowed(n, p)}
        best = min(d.values())
        w = {n: math.exp(-(v - best) * 7.0) for n, v in d.items() if v - best < 0.6}
        s = sum(w.values())
        weights.append({n: v / s for n, v in w.items()})
        rigid.append(False)
    for _ in range(6):
        new = []
        for i, w in enumerate(weights):
            if rigid[i] or not near[i]:
                new.append(w)
                continue
            mix = {n: v * 0.4 for n, v in w.items()}
            for j in near[i]:
                for n, v in weights[j].items():
                    mix[n] = mix.get(n, 0.0) + v * 0.6 / len(near[i])
            new.append(mix)
        weights = new
    mesh.vertex_groups.clear()
    groups = {n: mesh.vertex_groups.new(name=n) for n in JOINTS}
    for i, k in enumerate(of):
        top = sorted(weights[k].items(), key=lambda x: -x[1])[:4]
        s = sum(v for _, v in top)
        for n, v in top:
            groups[n].add([i], v / s, "REPLACE")


# ---------------------------------------------------------------- motion

def rot(axis, deg):
    return Quaternion(V(axis), math.radians(deg))


def pitch(deg):  # positive: a part pointing to the front (-x) goes up, the tail (+x) goes down
    return rot((0, 1, 0), deg)


def yaw(deg):
    return rot((0, 0, 1), deg)


def roll(deg):
    return rot((1, 0, 0), deg)


def frame_of(direction, pole):
    x = direction.normalized()
    y = (pole - x * pole.dot(x)).normalized()
    return Matrix((x, y, x.cross(y))).transposed()


def smooth(k):
    k = max(0.0, min(1.0, k))
    return k * k * (3 - 2 * k)


def curve(t, keys):
    """Value at t of [(t, v), …], eased between the keys."""
    for (t0, v0), (t1, v1) in zip(keys, keys[1:]):
        if t <= t1:
            return v0 + (v1 - v0) * smooth((t - t0) / (t1 - t0))
    return keys[-1][1]


FRONT_FLAT = 24.0  # the left front paw is raised and curled in the model: set down and opened
REST_FOOT = {k: V(v[3]) for k, v in LEGS.items()}
REST_FOOT["front.L"] = V((-0.28, -0.158, 0.07))


def pose(p):
    """p: {"move": hips offset, "turn": {bone: Quaternion in world axes, on top of its parent},
    "feet": {leg: (ankle offset, Quaternion of the paw)}} -> {bone: world rotation}, {bone: head}"""
    turn, move = p.get("turn", {}), p.get("move", V())
    R, H = {}, {}

    def place(n):
        par = JOINTS[n][0]
        if par is None:
            H[n] = HEAD[n] + move
            R[n] = turn.get(n, Quaternion())
        else:
            H[n] = H[par] + R[par] @ (HEAD[n] - HEAD[par])
            R[n] = turn.get(n, Quaternion()) @ R[par]

    for n in JOINTS:
        if not n.startswith(("front", "hind")):
            place(n)
    for leg, (par, *_) in LEGS.items():
        up, low, foot = leg + "_upper", leg + "_lower", leg + "_foot"
        off, paw = p.get("feet", {}).get(leg, (V(), Quaternion()))
        if leg == "front.L":
            paw = paw @ pitch(FRONT_FLAT)
        hip = H[par] + R[par] @ (HEAD[up] - HEAD[par])
        target = REST_FOOT[leg] + off
        a, b = (HEAD[low] - HEAD[up]).length, (HEAD[foot] - HEAD[low]).length
        line = target - hip
        d = max(abs(a - b) + 1e-3, min(line.length, (a + b) * 0.995))
        line.normalize()
        # the knee bends to the same side as in the model
        rest_line = (HEAD[foot] - HEAD[up]).normalized()
        pole0 = HEAD[low] - HEAD[up]
        pole0 = (pole0 - rest_line * pole0.dot(rest_line)).normalized()
        pole = R[par] @ pole0
        pole = (pole - line * pole.dot(line)).normalized()
        cos = (a * a + d * d - b * b) / (2 * a * d)
        knee = hip + line * (a * cos) + pole * (a * math.sqrt(max(0.0, 1 - cos * cos)))
        ankle = hip + line * d
        for bone, start, end in ((up, hip, knee), (low, knee, ankle)):
            old = frame_of(END[bone] - HEAD[bone], pole0)
            new = frame_of(end - start, pole)
            R[bone] = (new @ old.transposed()).to_quaternion()
            H[bone] = start
        H[foot] = ankle
        R[foot] = paw
    return R, H


def bake(arm, name, frames, fn):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = act
    rest = {n: arm.data.bones[n].matrix_local.to_quaternion() for n in JOINTS}
    last = {}
    for f in range(1, frames + 1):
        R, _ = pose(fn((f - 1) / (frames - 1)))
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
        pb.location = rest["hips"].inverted() @ fn((f - 1) / (frames - 1)).get("move", V())
        pb.keyframe_insert("location", frame=f, group="hips")


def wave(t, cycles=1, phase=0.0):
    return math.sin(2 * math.pi * (cycles * t - phase))


def tail(t, amount, cycles=1):
    """A sway to the sides that runs out to the club."""
    return {"tail_0%d" % i: yaw(amount * (0.5 + 0.12 * i) * wave(t, cycles, 0.09 * i)) for i in range(1, 6)}


def idle(t):
    turn = tail(t, 2.6)
    turn.update({"spine": pitch(1.2 * wave(t)), "neck": pitch(-1.0 * wave(t, 1, 0.08)),
                 "head": pitch(-1.2 * wave(t, 1, 0.15)) @ yaw(2.5 * wave(t, 1, 0.3))})
    return {"move": V((0, 0, 0.005 * wave(t))), "turn": turn}


def walk(t):
    stance, stride, lift = 0.64, 0.085, 0.045
    feet = {}
    for leg, phase in (("front.L", 0.0), ("hind.R", 0.05), ("front.R", 0.5), ("hind.L", 0.55)):
        u = (t + phase) % 1.0
        if u < stance:  # on the ground, running back under the body
            feet[leg] = (V((stride * (u / stance - 0.5), 0, 0)), Quaternion())
        else:
            k = (u - stance) / (1 - stance)
            up = math.sin(math.pi * k)
            feet[leg] = (V((stride * (0.5 - smooth(k)), 0, lift * up)), pitch(-18 * up))
    turn = tail(t, 4.0)
    turn.update({"hips": yaw(2.5 * wave(t)), "spine": yaw(-4.5 * wave(t)) @ roll(1.5 * wave(t)),
                 "neck": yaw(1.5 * wave(t)), "head": yaw(1.5 * wave(t)) @ pitch(1.5 * wave(t, 2))})
    return {"move": V((0, 0, -0.008 + 0.006 * wave(t, 2))), "turn": turn, "feet": feet}


def attack(t):
    """Rears back, raises the right claw, slams it down and bites."""
    x = curve(t, [(0, 0), (0.35, 0.045), (0.52, -0.085), (0.66, -0.08), (1, 0)])
    z = curve(t, [(0, 0), (0.35, -0.015), (0.52, -0.03), (0.66, -0.028), (1, 0)])
    lean = curve(t, [(0, 0), (0.35, 9), (0.53, -7), (0.66, -6), (1, 0)])
    claw = V((curve(t, [(0, 0), (0.16, 0.0), (0.38, -0.03), (0.52, -0.09), (0.68, -0.09), (1, 0)]), 0,
              curve(t, [(0, 0), (0.38, 0.13), (0.52, 0.0), (0.68, 0.0), (0.85, 0.035), (1, 0)])))
    paw = pitch(curve(t, [(0, 0), (0.38, 35), (0.52, 0), (1, 0)]))
    swing = curve(t, [(0, 0), (0.35, -1), (0.55, 1), (0.72, 0.6), (1, 0)])
    turn = {"spine": pitch(lean), "neck": pitch(curve(t, [(0, 0), (0.35, 8), (0.55, -5), (1, 0)])),
            "head": pitch(curve(t, [(0, 0), (0.35, 6), (0.5, 12), (0.6, -14), (0.75, -6), (1, 0)]))}
    for i in range(1, 6):
        turn["tail_0%d" % i] = yaw(5.0 * swing) @ pitch(curve(t, [(0, 0), (0.35, 2), (0.55, -4), (1, 0)]))
    return {"move": V((x, 0, z)), "turn": turn, "feet": {"front.R": (claw, paw)}}


def hit(t):
    k = curve(t, [(0, 0), (0.22, 1), (0.45, 0.55), (1, 0)])
    turn = {"hips": pitch(3 * k) @ yaw(4 * k), "spine": pitch(4 * k) @ roll(5 * k), "neck": pitch(9 * k),
            "head": pitch(12 * k) @ yaw(14 * k)}
    for i in range(1, 6):
        turn["tail_0%d" % i] = yaw(-5 * k)
    return {"move": V((0.045 * k, 0, -0.018 * k)), "turn": turn}


def death(t):
    """A short rear, then the legs give way outward and the body, head and tail sink to the ground."""
    jolt = curve(t, [(0, 0), (0.16, 1), (0.34, 0), (1, 0)])
    k = curve(t, [(0, 0), (0.16, 0), (0.62, 1), (0.7, 0.95), (0.8, 1), (1, 1)])
    turn = {"hips": roll(9 * k), "spine": pitch(7 * jolt - 2 * k) @ roll(5 * k),
            "neck": pitch(8 * jolt - 9 * k), "head": pitch(12 * jolt - 4 * k) @ roll(14 * k) @ yaw(10 * k),
            "tail_01": pitch(5 * k), "tail_02": pitch(6 * k), "tail_03": pitch(13 * k),
            "tail_04": pitch(15 * k), "tail_05": pitch(12 * k)}
    feet = {}
    for leg in LEGS:
        side = -1 if leg.endswith("L") else 1
        fore = -1 if leg.startswith("front") else 1
        feet[leg] = (V((0.035 * fore * k, 0.045 * side * k, -0.004 * k)), Quaternion())
    return {"move": V((0.02 * jolt, 0, -0.115 * k)), "turn": turn, "feet": feet}


def main():
    src, out = motion.args()
    arm = motion.load(src)
    for o in list(bpy.data.objects):
        if o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm.animation_data_clear()
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    for pb in arm.pose.bones:
        pb.matrix_basis.identity()
        pb.custom_shape = None
    fit(arm)
    weigh(mesh)
    for name, frames, fn in (("Idle", 49, idle), ("Walk", 33, walk), ("Attack", 33, attack), ("Hit", 21, hit),
                             ("Death", 41, death)):
        bake(arm, name, frames, fn)
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis.identity()
    motion.save(out)


main()
