"""boilcrab: a steam crab with one huge raised claw and a small one held low. Its file from Tripo is a mesh and textures
only, with one leg missing and fine cracks. Made here: the cracks closed, the eighth leg (the right front one mirrored,
under the huge claw), the rig (every limb cut off the body along the surface, surface.py) and all clips.
Idle: the huge claw is held lower than in the file and opens and shuts slowly, the eyes sway. Walk: four legs swing
while four stand, one round of all legs. Attack: the huge claw rears open, comes down in front and snaps shut at 36 %.
Cast: it rises on its legs, lifts both claws and clacks twice. Death: the legs fold, the shell drops, the claws sink.
The model looks along -y of the world; its left (the huge claw) is +x. There is no bone `head`: the game would turn it.
blender -b --python raw/blender/boilcrab.py -- raw/models/boilcrab_original.glb <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Quaternion, Vector

import attacks
import casts
import motion
import rig
import surface

# leg: (hip, knee, ankle, tip), length along the surface from the tip to the hip; 1 is the front pair
LEGS = {
    "1.R": (((-0.15, -0.07, 0.265), (-0.285, -0.22, 0.24), (-0.281, -0.262, 0.13), (-0.254, -0.297, 0.0)), 0.45),
    "2.R": (((-0.18, -0.015, 0.27), (-0.335, -0.085, 0.30), (-0.41, -0.118, 0.145), (-0.415, -0.121, 0.0)), 0.46),
    "3.R": (((-0.19, 0.09, 0.27), (-0.37, 0.133, 0.325), (-0.455, 0.157, 0.17), (-0.475, 0.168, 0.036)), 0.46),
    "4.R": (((-0.18, 0.20, 0.30), (-0.305, 0.29, 0.31), (-0.365, 0.375, 0.165), (-0.369, 0.396, 0.035)), 0.46),
    "2.L": (((0.20, -0.015, 0.27), (0.37, -0.09, 0.30), (0.455, -0.145, 0.155), (0.472, -0.146, 0.02)), 0.47),
    "3.L": (((0.20, 0.09, 0.27), (0.385, 0.147, 0.32), (0.46, 0.177, 0.155), (0.470, 0.187, 0.014)), 0.47),
    "4.L": (((0.18, 0.19, 0.29), (0.305, 0.295, 0.30), (0.372, 0.363, 0.155), (0.362, 0.371, 0.016)), 0.47),
}
LEGS["1.L"] = (tuple((-x, y, z) for x, y, z in LEGS["1.R"][0]), LEGS["1.R"][1])
# claw: shoulder, elbow, wrist, the end of the hand (its fixed finger), the root and the tip of the finger that moves
CLAWS = {
    "big": ((0.13, -0.17, 0.32), (0.345, -0.235, 0.42), (0.35, -0.25, 0.50), (0.06, -0.255, 0.735),
            (0.245, -0.265, 0.735), (0.032, -0.255, 0.782), 0.76),
    "small": ((-0.09, -0.16, 0.30), (-0.235, -0.22, 0.34), (-0.24, -0.28, 0.29), (-0.021, -0.399, 0.171),
              (-0.115, -0.35, 0.275), (0.0, -0.39, 0.19), 0.47),
}
EYES = {"eye.R": ((-0.035, -0.15, 0.45), (-0.05, -0.19, 0.52)), "eye.L": ((0.075, -0.155, 0.45), (0.097, -0.179, 0.52))}

BONES = {"hips": ((0.0, 0.15, 0.33), (0.0, -0.1, 0.33), None)}
for k, (j, _) in LEGS.items():
    n, s = k.split(".")
    BONES["leg%s_upper.%s" % (n, s)] = (j[0], j[1], "hips")
    BONES["leg%s_lower.%s" % (n, s)] = (j[1], j[2], "leg%s_upper.%s" % (n, s))
    BONES["leg%s_foot.%s" % (n, s)] = (j[2], j[3], "leg%s_lower.%s" % (n, s))
for k, c in CLAWS.items():
    BONES[k + "_arm"] = (c[0], c[1], "hips")
    BONES[k + "_wrist"] = (c[1], c[2], k + "_arm")
    BONES[k + "_hand"] = (c[2], c[3], k + "_wrist")
    BONES[k + "_finger"] = (c[4], c[5], k + "_hand")
for k, (a, b) in EYES.items():
    BONES[k] = (a, b, "hips")


def leg_bones(k):
    n, s = k.split(".")
    return ["leg%s_%s.%s" % (n, part, s) for part in ("upper", "lower", "foot")]


def weights_of(mesh):
    net = surface.Net(mesh)
    w = {i: {"hips": 1.0} for i in net.co}

    def limb(starts, length, names, joints):
        for i, (d, _) in net.reach([net.near(p) for p in starts]).items():
            if d < length:
                w[i] = net.chain(names, joints, i)

    for k, (joints, length) in LEGS.items():
        limb([joints[3]], length, leg_bones(k), joints)
    for k, c in CLAWS.items():
        names = [k + "_arm", k + "_wrist", k + "_hand"]
        starts = [net.near(c[3]), net.near(c[5])]
        for i, (d, _) in net.reach(starts).items():
            if d < c[6]:
                w[i] = net.chain(names, c[:4], i)
        # the finger that moves: nearer to its own line than to the line of the hand, and past its root
        axis = Vector(c[5]) - Vector(c[4])
        for i, (d, _) in net.reach(starts).items():
            p = net.co[i]
            if d < 0.45 and (p - Vector(c[4])).dot(axis) > -0.01 * axis.length:
                near = rig.segment_distance(p, Vector(c[4]), Vector(c[5]))
                fixed = rig.segment_distance(p, Vector(c[2]).lerp(Vector(c[3]), 0.55), Vector(c[3]))
                if near < fixed:
                    w[i] = {k + "_finger": 1.0}
    for k, (a, b) in EYES.items():
        for i, (d, _) in net.reach([net.near(b)]).items():
            if d < 0.075:
                w[i] = {k: 1.0}
    return net, net.soften(w, 3)


def eighth_leg(mesh):
    """The front leg under the huge claw is missing: the one of the other side, mirrored."""
    net = surface.Net(mesh)
    joints, length = LEGS["1.R"]
    leg = {i for i, (d, _) in net.reach([net.near(joints[3])]).items() if d < length + 0.03}
    n = surface.mirror(mesh, [k for k, i in enumerate(net.one) if i in leg])
    print("eighth leg: %d faces" % n)


# ---- the clips. Every turn of a leg is made about the world: `side` sweeps it forward, `lift` raises the thigh ----

GROUP = {"1.L": 0.0, "2.R": 0.0, "3.L": 0.0, "4.R": 0.0, "1.R": 0.5, "2.L": 0.5, "3.R": 0.5, "4.L": 0.5}


def out_axis(arm, k):
    """The axis that lifts the leg `k`: level, across the line from its hip to its knee."""
    j = LEGS[k][0]
    d = Vector(j[1]) - Vector(j[0])
    d.z = 0.0
    return motion.world_dir(arm, d.cross(Vector((0, 0, 1))).normalized())


def fold(arm, k, thigh, shin, foot):
    """Keys that lift the thigh and bend the shin and the foot of a leg (degrees, + is up and out)."""
    a = tuple(out_axis(arm, k))
    return {n: {a: keys} for n, keys in zip(leg_bones(k), (thigh, shin, foot))}


def walk(arm):
    act = motion.still(arm, "Idle", "Walk", 24)
    up = motion.up_in_armature(arm)
    names = [n for k in LEGS for n in leg_bones(k)]
    base, _, _ = motion.sample(arm, act, names)
    part = {n: (k, p) for k in LEGS for p, n in enumerate(leg_bones(k))}

    def delta(n, t, f):
        k, p = part[n]
        s = (t + GROUP[k]) % 1.0
        # the first half it stands and is drawn back, the second it is lifted and brought ahead
        if s < 0.5:
            sweep, high = 1.0 - 4.0 * s, 0.0
        else:
            u = (s - 0.5) * 2.0
            sweep, high = -math.cos(math.pi * u), math.sin(math.pi * u)
        ahead = -1.0 if k.endswith(".L") else 1.0       # a turn about the up takes a leg at +x to the back
        a = out_axis(arm, k)
        if p == 0:
            return motion.turn(motion.bone_axis(arm, n, up), ahead * 15.0 * sweep) \
                @ motion.turn(motion.bone_axis(arm, n, a), 20.0 * high)
        return motion.turn(motion.bone_axis(arm, n, a), (12.0 if p == 1 else -14.0) * high)

    motion.rekey(arm, act, base, names, delta)
    motion.sway(arm, act, {"big_arm": (0.0, 3.0, 0.4, 2.0), "small_arm": (0.0, 4.0, 1.2, 2.0), "hips": (0.0, 0.0, 0.0, 2.5),
                           "eye.L": (0.0, 5.0, 1.0, 0.0), "eye.R": (0.0, 5.0, 1.4, 0.0)})
    motion.move(arm, act, "hips", lambda t: up * 0.008 * math.sin(4 * math.pi * t))


def grip(arm, name):
    """The axis about which the finger `name` opens away from its hand."""
    k = name.split("_")[0]
    c = [Vector(p) for p in CLAWS[k][:6]]
    finger, fixed = c[5] - c[4], c[3] - c[2].lerp(c[3], 0.55)
    axis = fixed.cross(finger)
    if axis.length < 1e-4:
        axis = Vector((0, 1, 0))
    return tuple(motion.world_dir(arm, axis.normalized()))


def open_by(arm, name, keys):
    return {grip(arm, name): keys}


def clips(arm):
    up = motion.up_in_armature(arm)
    tip = motion.lean_axis(arm)
    idle = rig.make_idle(arm)
    base, _, _ = motion.sample(arm, idle, ["big_arm", "big_wrist", "big_hand", "big_finger", "small_arm", "small_finger", "eye.L", "eye.R"])

    def stand(n, t, f):
        s = lambda lag, beats=1: math.sin(2 * math.pi * beats * t - lag)
        a = motion.bone_axis(arm, n, tip)
        if n == "big_arm":
            return motion.turn(motion.bone_axis(arm, n, motion.forward(arm)), -9.0) @ motion.turn(a, 2.0 * s(0.0))
        if n == "big_wrist":
            return motion.turn(a, 14.0 + 2.0 * s(0.5))
        if n == "big_hand":
            return motion.turn(a, 12.0 + 3.0 * s(0.9))
        if n.endswith("_finger"):
            k = -8.0 + 7.0 * s(0.0 if n.startswith("big") else 2.0)
            return motion.turn(motion.bone_axis(arm, n, Vector(grip(arm, n))), k)
        if n == "small_arm":
            return motion.turn(a, 3.0 * s(1.6))
        return motion.turn(a, 7.0 * s(0.7 if n == "eye.L" else 2.4))

    motion.rekey(arm, idle, base, list(next(iter(base.values()))), stand)
    motion.move(arm, idle, "hips", lambda t: up * 0.004 * math.sin(2 * math.pi * t))
    walk(arm)

    rest = attacks.rest
    hit = {"hips": {"lean": rest((0.2, -9), (0.45, 3))},
           "big_arm": {"lean": rest((0.2, -14), (0.5, 4))}, "small_arm": {"lean": rest((0.2, -18), (0.5, 4))},
           "eye.L": {"lean": rest((0.2, 30), (0.6, 10))}, "eye.R": {"lean": rest((0.2, 30), (0.6, 10))}}
    for k in LEGS:
        hit.update(fold(arm, k, rest((0.2, 6)), rest((0.2, 4)), rest((0.2, -4))))
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": rest((0.2, -0.05)), "up": rest((0.2, -0.015))})

    keep = lambda *keys: [(0, 0)] + list(keys)
    dead = {"hips": {"roll": keep((0.3, -6), (0.55, 9), (1, 9)), "lean": keep((0.55, 5), (1, 5))},
            "big_arm": {"lean": keep((0.3, -10), (0.65, 20), (1, 22))}, "big_wrist": {"lean": keep((0.65, 18), (1, 20))},
            "big_hand": {"lean": keep((0.65, 12), (1, 14))},
            "small_arm": {"lean": keep((0.55, -30), (1, -32))},
            "eye.L": {"lean": keep((0.6, 60), (1, 65))}, "eye.R": {"lean": keep((0.7, 60), (1, 65))}}
    for i, k in enumerate(LEGS):
        late = 0.03 * (i % 4)
        dead.update(fold(arm, k, keep((0.5 + late, 50), (0.8 + late, 56), (1, 56)), keep((0.6 + late, -30), (1, -40)),
                         keep((0.6 + late, -45), (1, -70))))
    motion.posed(arm, "Idle", "Death", 36, dead, root={"up": keep((0.2, 0.02), (0.55, -0.18), (1, -0.185))})


def attack(arm):
    """Hammer and snap: the huge claw rears open, comes down in front of the crab and shuts."""
    rest = attacks.rest
    b = {"hips": {"lean": rest((0.25, -8), (0.36, 9), (0.6, 5))},
         "big_arm": {"lean": rest((0.25, -20), (0.36, 24), (0.6, 18)), "side": rest((0.25, 8), (0.36, -14), (0.6, -10))},
         "big_wrist": {"lean": rest((0.25, -18), (0.36, 40), (0.6, 30))},
         "big_hand": {"lean": rest((0.25, -14), (0.36, 34), (0.6, 24))},
         "big_finger": open_by(arm, "big_finger", rest((0.2, 26), (0.32, 30), (0.38, -8), (0.6, -6))),
         "small_arm": {"lean": rest((0.25, 8), (0.36, -10))}}
    for k in LEGS:
        b.update(fold(arm, k, rest((0.25, -5), (0.36, 6)), rest((0.25, 3), (0.36, -3)), rest((0.36, 2))))
    return b, attacks.lunge(0.16, 0.05, rest((0.25, 0.03), (0.36, -0.01)))


def cast(c):
    """Clack: it rises on its legs, both claws lifted wide, and the claws clack twice."""
    arm, peak = c.arm, casts.peak
    clack = casts.rest((0.3, 24), (0.38, -6), (0.48, 24), (0.56, -6), (0.7, 8))
    b = {"hips": {"lean": peak(-7)}, "big_arm": dict(c.lift("big_arm", peak(12)), lean=peak(-16)),
         "big_wrist": {"lean": peak(-14)}, "big_hand": {"lean": peak(-10)},
         "small_arm": dict(c.lift("small_arm", peak(28)), lean=peak(-18)),
         "big_finger": open_by(arm, "big_finger", clack), "small_finger": open_by(arm, "small_finger", clack),
         "eye.L": {"lean": peak(-12)}, "eye.R": {"lean": peak(-12)}}
    for k in LEGS:
        b.update(fold(arm, k, peak(-9), peak(4), peak(4)))
    return b, {"up": peak(0.045)}


attacks.STYLES["boilcrab"] = attack
casts.STYLES["boilcrab"] = cast

if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.close_cracks(mesh)
    eighth_leg(mesh)
    net, weights = weights_of(mesh)
    arm = rig.make_rig(mesh, BONES, net.spread(weights))
    if "--parts" in sys.argv:
        surface.paint(mesh)
        bpy.ops.wm.save_as_mainfile(filepath=dst + ".blend")
        sys.exit()
    arm.animation_data_create()
    clips(arm)
    attacks.make(arm, "boilcrab")
    casts.make(arm, "boilcrab")
    surface.plain(mesh)
    motion.save(dst)
