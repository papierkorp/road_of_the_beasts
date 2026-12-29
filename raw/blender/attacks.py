"""The attacks of the models on the ground (T76), one style per model, each a clip `Attack` of 24 frames (1 s) made
from the first pose of Idle: the wind-up ends near 25 %, the blow lands at 36 % (the game shows it there), the model
is back at rest at the end, and the lunge forward and back is in the clip. Angles in degrees: a positive lean tips a
bone that points up forward, one that points ahead down, one that hangs down back (motion.lean_axis).
A model with a script of its own calls `make` from it; the others run this file:
blender -b --python raw/blender/attacks.py -- <in.glb> <out.glb> <model>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import motion


def rest(*keys):
    """Keys that start and end at 0: rest(( 0.25, 20), (0.36, -10)) → [(0, 0), (0.25, 20), (0.36, -10), (1, 0)]."""
    return [(0, 0)] + list(keys) + [(1, 0)]


def lunge(ahead=0.2, back=0.05, up=None):
    root = {"ahead": rest((0.25, -back), (0.36, ahead), (0.6, 0.8 * ahead))}
    if up:
        root["up"] = up
    return root


def emberfang(arm):
    """Pounce and bite: crouch, leap forward, the forelegs reach, the jaw snaps."""
    reach = rest((0.2, 10), (0.32, -55), (0.45, -20))
    push = rest((0.2, -15), (0.36, 35), (0.5, 10))
    return {
        "spine": {"lean": rest((0.2, 8), (0.3, -12), (0.4, 10))},
        "neck": {"lean": rest((0.25, -10), (0.36, 10))},
        "head": {"lean": rest((0.25, -15), (0.36, 15), (0.5, 5))},
        "jaw": {"lean": rest((0.25, 30), (0.34, 30), (0.38, 0))},
        "front_L_upper": {"lean": reach}, "front_R_upper": {"lean": reach},
        "rear_L_upper": {"lean": push}, "rear_R_upper": {"lean": push},
        "tail_01": {"lean": rest((0.3, 20))},
    }, lunge(0.3, 0.06, rest((0.18, -0.04), (0.3, 0.06), (0.4, 0.0)))


def riverclaw(arm):
    """Claw swipe: it rears, one forepaw after the other sweeps down across."""
    return {
        "spine": {"lean": rest((0.25, -20), (0.36, 5), (0.5, -10), (0.6, 5))},
        "chest": {"lean": rest((0.25, -10), (0.36, 5))},
        "head": {"lean": rest((0.25, 10), (0.36, -5))},
        "front_upper.R": {"lean": rest((0.25, -85), (0.36, -10), (0.5, -10)), "side": rest((0.25, -20), (0.36, 30), (0.5, 20))},
        "front_upper.L": {"lean": rest((0.36, -30), (0.48, -85), (0.58, -10)), "side": rest((0.48, 20), (0.58, -30))},
        "hind_upper.L": {"lean": rest((0.25, 15), (0.6, 10))}, "hind_upper.R": {"lean": rest((0.25, 15), (0.6, 10))},
    }, lunge(0.15)


def mossback(arm):
    """Rear up and slam: the body rises on the hind legs, both forepaws come down."""
    return {
        "hips": {"lean": rest((0.25, -30), (0.36, 5), (0.5, 0))},
        "hind_L_upper": {"lean": rest((0.25, 30), (0.36, -5))}, "hind_R_upper": {"lean": rest((0.25, 30), (0.36, -5))},
        "chest": {"lean": rest((0.25, -10), (0.36, 10))},
        "head": {"lean": rest((0.25, 10), (0.36, 10))},
        "front_L_upper": {"lean": rest((0.25, -60), (0.36, -15))}, "front_R_upper": {"lean": rest((0.25, -60), (0.36, -15))},
    }, lunge(0.15, 0.04, rest((0.25, 0.08), (0.36, 0.0)))


def cragboar(arm):
    """Ram: head down, the forelegs dig, a short charge."""
    dig = rest((0.2, 25), (0.36, -20), (0.5, 0))
    return {
        "neck": {"lean": rest((0.2, 25), (0.36, 30), (0.55, 20))},
        "head": {"lean": rest((0.2, 15), (0.36, -10), (0.55, 0))},
        "front_L_upper": {"lean": dig}, "front_R_upper": {"lean": dig},
        "hind_L_upper": {"lean": rest((0.36, 25))}, "hind_R_upper": {"lean": rest((0.36, 25))},
    }, lunge(0.35, 0.08)


def thornback(arm):
    """Shell bash: the head draws in, the shell tips forward and bumps."""
    return {
        "neck_01": {"lean": rest((0.25, -35), (0.36, -30), (0.6, 0))},
        "neck_02": {"lean": rest((0.25, 50), (0.36, 45), (0.6, 0))},
        "head": {"lean": rest((0.25, -15), (0.6, 0))},
        "hips": {"lean": rest((0.25, -8), (0.36, 15), (0.5, 5))},
        "front_L_upper": {"lean": rest((0.36, -15))}, "front_R_upper": {"lean": rest((0.36, -15))},
    }, lunge(0.2, 0.05, rest((0.25, 0.03), (0.36, 0.0)))


def tidestele(arm):
    """Stomp: the forelegs rise, stamp down together, the stele shakes."""
    shake = [(0, 0), (0.36, 0), (0.42, 5), (0.48, -4), (0.54, 3), (0.6, -2), (0.7, 0), (1, 0)]
    return {
        "shell_spine": {"lean": rest((0.25, -15), (0.36, 4), (0.5, 0)), "roll": shake},
        "front_L_upper": {"lean": rest((0.25, -45), (0.36, 0))}, "front_R_upper": {"lean": rest((0.25, -45), (0.36, 0))},
        "front_L_lower": {"lean": rest((0.25, 30), (0.36, 0))}, "front_R_lower": {"lean": rest((0.25, 30), (0.36, 0))},
        "neck": {"lean": rest((0.25, 10), (0.36, -10))},
    }, lunge(0.12, 0.03)


def magmascale(arm):
    """Tail whip: the body makes half a turn, the tail lashes across."""
    tail = ["tail_1", "tail_2", "tail_3", "tail_4", "tail_club"]
    bones = {
        "hips": {"side": rest((0.25, 30), (0.36, -35), (0.55, -20))},
        "spine": {"side": rest((0.25, 10), (0.36, -10))},
        "head": {"side": rest((0.25, -15), (0.36, 15))},
    }
    for i, n in enumerate(tail):
        lag = 0.03 * i
        bones[n] = {"side": rest((0.25 + lag, 20), (0.36 + lag, -40), (0.6, -10)), "lean": rest((0.36, 10))}
    return bones, lunge(0.12)


def reedtoad(arm):
    """Tongue lash: crouch, the head thrusts; the tongue is a mesh of its own, keyed by reedtoad.py."""
    return {
        "spine": {"lean": rest((0.25, 10), (0.36, -5))},
        "neck": {"lean": rest((0.25, -10), (0.36, 10))},
        "head": {"lean": rest((0.25, -20), (0.36, 10), (0.6, 0))},
        "upper_fl": {"lean": rest((0.25, 15), (0.36, -10))}, "upper_fr": {"lean": rest((0.25, 15), (0.36, -10))},
    }, lunge(0.12, 0.03, rest((0.25, -0.03), (0.36, 0.02), (0.5, 0)))


def nightcoil(arm):
    """Strike from the coil: the neck draws back into an S, the head snaps forward and recoils."""
    neck = ["Neck_06", "Neck_05", "Neck_04", "Neck_03", "Neck_02", "Neck_01", "Neck_00", "Head"]
    s_curve = [-12, -10, 8, 14, 10, -8, -10, -10]
    strike = [10, 12, 10, 6, 4, 2, 0, 10]
    bones = {n: {"lean": rest((0.25, a), (0.36, b), (0.55, 0.5 * b))} for n, a, b in zip(neck, s_curve, strike)}
    return bones, lunge(0.12, 0.04)


def mirefang(arm):
    """Lunge of the viper: the thick neck draws back and up, the head shoots forward low, the tail braces."""
    neck = ["neck_%d" % i for i in range(6)] + ["head"]
    back = [-9, -10, -10, -4, 6, 8, 8]
    strike = [16, 18, 16, 6, -10, -16, -20]
    bones = {n: {"lean": rest((0.25, a), (0.36, b), (0.55, 0.5 * b))} for n, a, b in zip(neck, back, strike)}
    for i in range(3, 11):
        bones["tail_%d" % i] = {"side": rest((0.25, 3), (0.36, -4), (0.6, 2))}
    return bones, lunge(0.14, 0.04)


def raincrane(arm):
    """Beak stab: the neck coils into an S and spears forward."""
    return {
        "spine": {"lean": rest((0.25, -8), (0.36, 15))},
        "neck_1": {"lean": rest((0.25, -25), (0.36, 35), (0.55, 20))},
        "neck_2": {"lean": rest((0.25, 35), (0.36, 10))},
        "neck_3": {"lean": rest((0.25, -35), (0.36, 0))},
        "head": {"lean": rest((0.25, 10), (0.36, 15))},
        "wing_upper.L": {"lean": rest((0.25, -8))}, "wing_upper.R": {"lean": rest((0.25, -8))},
    }, lunge(0.12, 0.04)


def kilnguard(arm):
    """Double hammer: a slow wind-up with both fists overhead, a slam, the body leans in."""
    up = rest((0.3, -165), (0.36, -40), (0.55, -40))
    return {
        "spine": {"lean": rest((0.3, -12), (0.36, 20), (0.55, 15))},
        "chest": {"lean": rest((0.3, -6), (0.36, 10))},
        "upperarm_L": {"lean": up}, "upperarm_R": {"lean": up},
        "forearm_L": {"lean": rest((0.3, -30), (0.36, 0))}, "forearm_R": {"lean": rest((0.3, -30), (0.36, 0))},
    }, lunge(0.12, 0.04, rest((0.3, 0.02), (0.36, -0.03), (0.55, -0.02)))


def hookvine(arm):
    """Double hook slam: the arms rise over the head, the body leans back, then both hooks come down and forward."""
    up = rest((0.28, -150), (0.36, -35), (0.55, -30))
    fore = rest((0.28, -30), (0.36, 0))
    return {
        "spine": {"lean": rest((0.28, -12), (0.36, 18), (0.55, 12))},
        "chest": {"lean": rest((0.28, -8), (0.36, 10))},
        "head": {"lean": rest((0.28, -10), (0.36, 12), (0.55, 6))},
        "upperarm.L": {"lean": up}, "upperarm.R": {"lean": up},
        "forearm.L": {"lean": fore}, "forearm.R": {"lean": fore},
        "hand.L": {"lean": rest((0.28, -20), (0.36, 25))}, "hand.R": {"lean": rest((0.28, -20), (0.36, 25))},
        "thigh.L": {"lean": rest((0.28, 6), (0.36, -8))}, "thigh.R": {"lean": rest((0.28, 6), (0.36, -8))},
    }, lunge(0.1, 0.04)


def bladebamboo(arm):
    """Spear thrust: the bundle draws back, then it lunges and the stalks stab forward with their points."""
    b = {"spine": {"lean": rest((0.28, -10), (0.36, 22), (0.55, 14))}, "head": {"lean": rest((0.28, -4), (0.36, 6))},
         "bell": {"lean": rest((0.28, 20), (0.36, -25), (0.6, 10))}}
    for i in range(1, 8):
        b["stalk_%d_a" % i] = {"lean": rest((0.28, -6), (0.36, 12), (0.55, 8))}
        b["stalk_%d_b" % i] = {"lean": rest((0.28, -8), (0.36, 22 + 2 * (i % 3)), (0.55, 12))}
    return b, lunge(0.12, 0.04, rest((0.3, -0.02), (0.36, 0.03)))


def drownlily(arm):
    """Water lash: the torso twists, the arms whip sideways one after the other."""
    return {
        "Spine": {"side": rest((0.25, 25), (0.36, -25), (0.48, 15), (0.6, 0))},
        "Spine2": {"side": rest((0.25, 10), (0.36, -10))},
        "RightArm": {"side": rest((0.25, -30), (0.36, 70), (0.5, 40)), "lean": rest((0.36, -20))},
        "LeftArm": {"side": rest((0.36, 20), (0.48, -70), (0.6, -40)), "lean": rest((0.48, -20))},
        "RightForeArm": {"side": rest((0.25, -30), (0.36, 20))},
        "LeftForeArm": {"side": rest((0.36, 30), (0.48, -20))},
    }, lunge(0.12, 0.04)


def ashbloom(arm):
    """Vine lash: the vines lash forward one after another; the roots stay on the ground."""
    bones = {"spine_01": {"lean": rest((0.25, -8), (0.36, 10))}, "head": {"lean": rest((0.25, -10), (0.36, 15))}}
    for side, at in ((".R", 0.36), (".L", 0.46)):
        for i in range(1, 5):
            bones["vine_0%d%s" % (i, side)] = {"lean": rest((at - 0.11, 20), (at, -45 - 5 * i), (at + 0.15, -20))}
    return bones, None


def gravecrawler(arm):
    """Rear and crash: the front of the body rises, crashes down, the riders lash."""
    bones = {n: {"lean": rest((0.25, -18), (0.36, 3), (0.5, 0))} for n in ("body_06", "body_07", "body_08")}
    bones["head"] = {"lean": rest((0.25, -10), (0.36, 4))}             # more and the head goes into the ground
    for i, n in enumerate(("rider_1", "rider_2", "rider_3")):
        bones[n] = {"lean": rest((0.25 + 0.03 * i, -25), (0.36 + 0.03 * i, 30), (0.6, 0))}
    return bones, lunge(0.1, 0.03)


def silkbrood(arm):
    """Venom bite: the mother rears, the front legs spread, the head strikes down; the small ones leap at it too."""
    bones = {"mother_body": {"lean": rest((0.25, -25), (0.36, 20), (0.55, 10))},
             "egg_sac": {"lean": rest((0.25, 10), (0.36, -10))}}
    for i, n in enumerate(("spider_1", "spider_2", "spider_3", "spider_4")):
        bones[n] = {"lean": rest((0.25 + 0.02 * i, -15), (0.36 + 0.02 * i, 20))}
    return bones, lunge(0.1, 0.03)


def leechtide(arm):
    """Fan of bites: the eight necks strike forward one after another."""
    bones = {}
    for k in range(1, 9):
        at = 0.29 + 0.02 * k                            # the fourth and fifth strike at 36 %
        for b in arm.data.bones:
            if b.name.startswith("neck_%02d_" % k):
                bones[b.name] = {"lean": rest((at - 0.1, -10), (at, 14), (at + 0.2, 4))}
    return bones, lunge(0.1, 0.03)


def abysskraken(arm):
    """Tentacle slam: the arms rear up and slam down in turn."""
    up = motion.up_in_armature(arm)
    bones = {"mantle": {"lean": rest((0.25, -10), (0.36, 15), (0.55, 5))}}
    arms = sorted({b.name[:6] for b in arm.data.bones if b.name.startswith("arm_")})
    for k, a in enumerate(arms):
        out = motion.bone_dir(arm, a + "_01")
        flat = (out - up * out.dot(up)).normalized()
        axis = tuple(flat.cross(up))                    # a positive turn about it lifts the arm
        at = 0.32 + 0.01 * k
        for i in range(1, 5):
            bones["%s_%02d" % (a, i)] = {axis: rest((at - 0.1, 18 + 6 * i), (at, -8), (at + 0.2, 0))}
    return bones, lunge(0.1, 0.03)


def rootcrag(arm):
    """Double fist slam: the fists rise over the head, the body leans back, then both fists come down and forward."""
    up = rest((0.28, -115), (0.36, -30), (0.55, -25))
    fore = rest((0.28, -25), (0.36, 0))
    return {
        "spine": {"lean": rest((0.28, -10), (0.36, 14), (0.55, 10))},
        "chest": {"lean": rest((0.28, -6), (0.36, 8))},
        "head": {"lean": rest((0.28, -8), (0.36, 10), (0.55, 5))},
        "crown": {"lean": rest((0.28, -6), (0.4, 12), (0.6, 4))},
        "upperarm.L": {"lean": up}, "upperarm.R": {"lean": up},
        "forearm.L": {"lean": fore}, "forearm.R": {"lean": fore},
        "hand.L": {"lean": rest((0.28, -15), (0.36, 20))}, "hand.R": {"lean": rest((0.28, -15), (0.36, 20))},
        "thigh.L": {"lean": rest((0.28, 5), (0.36, -6))}, "thigh.R": {"lean": rest((0.28, 5), (0.36, -6))},
    }, lunge(0.08, 0.03)


def mossidol(arm):
    """Double fist slam as rootcrag's: the roof on its head sways with it."""
    return rootcrag(arm)


def gloomcap(arm):
    """Double claw slam as rootcrag's: the cap rises and drops with it."""
    return rootcrag(arm)


def tombwarrior(arm):
    """Halberd chop: the halberd rises over the head with the right arm, the shadow arm swings back, then the halberd
    comes down and forward."""
    chop = rest((0.28, -95), (0.36, -10), (0.55, -15))
    return {
        "spine": {"lean": rest((0.28, -10), (0.36, 14), (0.55, 10))},
        "chest": {"lean": rest((0.28, -6), (0.36, 8))},
        "head": {"lean": rest((0.28, -8), (0.36, 10), (0.55, 5))},
        "upperarm.R": {"lean": chop},
        "forearm.R": {"lean": rest((0.28, -40), (0.36, 0))},
        "halberd": {"lean": rest((0.28, -25), (0.36, 35), (0.55, 25))},
        "upperarm.L": {"lean": rest((0.28, -45), (0.36, 15), (0.55, 5))},
        "thigh.L": {"lean": rest((0.28, 5), (0.36, -6))}, "thigh.R": {"lean": rest((0.28, 5), (0.36, -6))},
    }, lunge(0.08, 0.03)


def stoneward(arm):
    """Double fist slam as rootcrag's, without a crown."""
    bones, root = rootcrag(arm)
    bones.pop("crown")
    return bones, root


def seedspinner(arm):
    """Leaf sweep: the leaves swing back, the stem winds up, then both leaves sweep forward and the seeds fly."""
    fwd = motion.forward(arm)
    up = motion.up_in_armature(arm)

    def front(name, keys):      # a turn about the up that brings the leaf, which points to the side, round to the front
        s = 1.0 if up.cross(motion.bone_dir(arm, name)).dot(fwd) > 0 else -1.0
        return [(t, v * s) for t, v in keys]

    swing = rest((0.28, -50), (0.36, 55), (0.55, 30))
    bones = {
        "hips": {"lean": rest((0.28, -6), (0.36, 10), (0.55, 6))},
        "spine": {"lean": rest((0.28, -8), (0.36, 14), (0.55, 8))},
        "chest": {"lean": rest((0.28, -6), (0.36, 10))},
        "head": {"lean": rest((0.28, -8), (0.36, 16), (0.55, 6))},
    }
    for n in ("leaf.L_a", "leaf.R_a"):
        bones[n] = {"side": front(n, swing)}
    for n in ("leaf.L_b", "leaf.R_b"):
        bones[n] = {"side": front(n, rest((0.28, -25), (0.36, 35), (0.55, 20)))}
    for i, n in enumerate(("seed.UL", "seed.UR", "seed.ML", "seed.MR")):
        bones[n] = {"lean": rest((0.28, -15), (0.36 + 0.02 * i, 30), (0.6, 10))}
    return bones, lunge(0.08, 0.03)


def ironmane(arm):
    """Pounce and bite: it crouches back, springs forward, the forelegs reach, the head snaps down between the spikes."""
    reach = rest((0.2, 10), (0.32, -50), (0.45, -15))
    push = rest((0.2, -15), (0.36, 30), (0.5, 8))
    return {
        "spine": {"lean": rest((0.2, 8), (0.3, -10), (0.4, 8))},
        "chest": {"lean": rest((0.2, 6), (0.34, -6))},
        "neck": {"lean": rest((0.25, -12), (0.36, 16), (0.5, 4))},
        "head": {"lean": rest((0.25, -16), (0.36, 22), (0.5, 6))},
        "front_upper.L": {"lean": reach}, "front_upper.R": {"lean": reach},
        "hind_upper.L": {"lean": push}, "hind_upper.R": {"lean": push},
        "tail_01": {"lean": rest((0.3, 18))},
    }, lunge(0.28, 0.06, rest((0.18, -0.04), (0.3, 0.05), (0.4, 0.0)))


def galehound(arm):
    """Lunge and snap: it drops low on its forelegs, the long neck shoots forward, the jaws snap, it springs back."""
    reach = rest((0.2, 14), (0.3, -40), (0.45, -10))
    push = rest((0.2, -18), (0.34, 32), (0.5, 10))
    return {
        "spine": {"lean": rest((0.2, 10), (0.3, -8), (0.4, 6))},
        "chest": {"lean": rest((0.2, 8), (0.34, -8))},
        "neck": {"lean": rest((0.2, -14), (0.34, 22), (0.5, 6))},
        "head": {"lean": rest((0.2, -22), (0.34, 26), (0.5, 8))},
        "front_upper.L": {"lean": reach}, "front_upper.R": {"lean": reach},
        "hind_upper.L": {"lean": push}, "hind_upper.R": {"lean": push},
        "tail_01": {"lean": rest((0.3, 16))}, "tail_02": {"lean": rest((0.3, 12))},
    }, lunge(0.3, 0.07, rest((0.18, -0.04), (0.3, 0.05), (0.4, 0.0)))


def grovefox(arm):
    """Pounce and snap: it drops on its forelegs, the neck shoots forward, the jaws snap, the three tails whip up."""
    reach = rest((0.2, 14), (0.3, -40), (0.45, -10))
    push = rest((0.2, -18), (0.34, 32), (0.5, 10))
    bones = {
        "spine": {"lean": rest((0.2, 10), (0.3, -8), (0.4, 6))},
        "chest": {"lean": rest((0.2, 8), (0.34, -8))},
        "neck": {"lean": rest((0.2, -14), (0.34, 22), (0.5, 6))},
        "head": {"lean": rest((0.2, -22), (0.34, 26), (0.5, 8))},
        "front_upper.L": {"lean": reach}, "front_upper.R": {"lean": reach},
        "hind_upper.L": {"lean": push}, "hind_upper.R": {"lean": push},
    }
    for n in ("tail", "tailb", "tailc"):
        bones[n + "_01"] = {"lean": rest((0.3, 16)), "side": rest((0.3, {"tail": 0, "tailb": -14, "tailc": 14}[n]))}
        bones[n + "_02"] = {"lean": rest((0.3, 12))}
    return bones, lunge(0.3, 0.07, rest((0.18, -0.04), (0.3, 0.05), (0.4, 0.0)))


def wellshade(arm):
    """Wail: she draws back, then lunges with both clawed hands reaching forward and the hair and the skirt streaming."""
    reach = rest((0.22, 15), (0.36, -85), (0.58, -70))
    return {
        "hips": {"lean": rest((0.22, -12), (0.36, 18), (0.6, 10))},
        "spine": {"lean": rest((0.22, -8), (0.36, 8))},
        "head": {"lean": rest((0.22, 10), (0.36, -14), (0.6, -6))},
        "upperarm.L": {"lean": reach}, "upperarm.R": {"lean": reach},
        "forearm.L": {"lean": rest((0.22, 0), (0.36, -30), (0.58, -20))},
        "forearm.R": {"lean": rest((0.22, 0), (0.36, -30), (0.58, -20))},
        "hand.L": {"lean": rest((0.36, -25))}, "hand.R": {"lean": rest((0.36, -25))},
        "hair_01": {"lean": rest((0.22, -20), (0.36, 40), (0.6, 15))},
        "hair_02": {"lean": rest((0.22, -25), (0.4, 55), (0.65, 15))},
        "hair_03": {"lean": rest((0.22, -30), (0.44, 65), (0.7, 15))},
        "skirt_01": {"lean": rest((0.22, -4), (0.36, 6))}, "skirt_02": {"lean": rest((0.22, -5), (0.4, 8))},
        "skirt_03": {"lean": rest((0.22, -6), (0.44, 10))},
    }, lunge(0.22, 0.05)


def wicklight(arm):
    """Slam: the lantern leans back with the arms raised, then pitches forward and brings both ragged arms down."""
    swing = rest((0.22, 40), (0.36, -80), (0.58, -55))
    return {
        "hips": {"lean": rest((0.22, -16), (0.36, 22), (0.6, 8))},
        "upperarm.L": {"lean": swing}, "upperarm.R": {"lean": swing},
        "forearm.L": {"lean": rest((0.22, 20), (0.36, -30), (0.58, -15))},
        "forearm.R": {"lean": rest((0.22, 20), (0.36, -30), (0.58, -15))},
        "claw.L": {"lean": rest((0.36, -30))}, "claw.R": {"lean": rest((0.36, -30))},
        "tassel_01": {"lean": rest((0.22, -20), (0.4, 40), (0.65, 12))},
        "tassel_02": {"lean": rest((0.22, -25), (0.44, 50), (0.7, 12))},
        "tassel_03": {"lean": rest((0.22, -30), (0.48, 60), (0.75, 12))},
    }, lunge(0.2, 0.05)


def thunderdrum(arm):
    """Drum blows: the right arm lifts its mallet and brings it down on the drum, then the left, the body leans into each."""
    def blow(first, land):
        return rest((first, -100), (land, -25), (land + 0.14, -35))
    return {
        "spine": {"lean": rest((0.22, -8), (0.36, 12), (0.52, -4), (0.6, 12))},
        "chest": {"lean": rest((0.22, -6), (0.36, 8), (0.6, 8))},
        "head": {"lean": rest((0.22, -8), (0.36, 10), (0.6, 8))},
        "upperarm.R": {"lean": blow(0.2, 0.36)}, "upperarm.L": {"lean": blow(0.38, 0.54)},
        "forearm.R": {"lean": rest((0.2, -30), (0.36, 0))}, "forearm.L": {"lean": rest((0.38, -30), (0.54, 0))},
        "thigh.L": {"lean": rest((0.28, 5), (0.36, -6))}, "thigh.R": {"lean": rest((0.28, 5), (0.36, -6))},
    }, lunge(0.06, 0.03)


def stormwillow(arm):
    """Whirl: the trunk draws back, then every branch is flung round the crown, the clumps swinging out wide."""
    bones = {"hips": {"lean": rest((0.25, -8), (0.36, 10), (0.6, 4))}, "spine": {"lean": rest((0.25, -10), (0.36, 12))},
             "head": {"lean": rest((0.25, -10), (0.36, 10))}}
    for k in range(1, 10):
        s = 1 if k % 2 else -1
        bones["branch_%d_a" % k] = {"side": rest((0.25, -30 * s), (0.36, 60 * s), (0.6, 20 * s))}
        bones["branch_%d_b" % k] = {"side": rest((0.25, -30 * s), (0.4, 80 * s), (0.65, 15 * s))}
        bones["branch_%d_c" % k] = {"side": rest((0.25, -30 * s), (0.44, 95 * s), (0.7, 10 * s))}
    return bones, lunge(0.1, 0.04)


def bladetail(arm):
    """Blade lash: the body turns away and the tail winds back, then the body turns in and the tail whips its blade across."""
    chain = ("tail_01", "tail_02", "tail_03", "tail_04", "tail_05", "tail_06")
    bones = {
        "spine": {"side": rest((0.25, -18), (0.36, 22), (0.55, 4))},
        "chest": {"side": rest((0.25, -10), (0.36, 12))},
        "neck_01": {"side": rest((0.25, 5), (0.36, -7))}, "neck_02": {"side": rest((0.25, 5), (0.36, -7))},
        "head": {"lean": rest((0.25, -8), (0.36, 6))},
        "front_upper.L": {"lean": rest((0.25, 8), (0.36, -12))}, "front_upper.R": {"lean": rest((0.25, 8), (0.36, -12))},
    }
    for i, n in enumerate(chain):
        bones[n] = {"side": rest((0.25, -14 - 2 * i), (0.36, 34 + 4 * i), (0.55, 6)), "lean": rest((0.25, -6), (0.36, 10))}
    bones["blade"] = {"side": rest((0.25, -10), (0.36, 24), (0.55, 4))}
    return bones, lunge(0.1, 0.03)


STYLES = {f.__name__: f for f in (emberfang, riverclaw, mossback, cragboar, thornback, tidestele, magmascale, reedtoad,
                                  rootcrag, mossidol, stoneward, tombwarrior, gloomcap, seedspinner,
                                  nightcoil, mirefang, raincrane, kilnguard, drownlily, ashbloom, gravecrawler, silkbrood,
                                  leechtide, abysskraken, hookvine, bladebamboo, ironmane, galehound, grovefox, wellshade, wicklight, thunderdrum, stormwillow, bladetail)}
STYLES["bellwarden"] = stoneward
STYLES["bronzeguard"] = galehound


def gloomstalker(arm):
    """Shadow pounce: it flattens low, springs forward, the forepaws strike down and the head bites, the tail curl whips up."""
    reach = rest((0.2, 8), (0.32, -32), (0.45, -10))
    push = rest((0.2, -10), (0.36, 20), (0.5, 6))
    return {
        "spine": {"lean": rest((0.2, 10), (0.3, -10), (0.4, 8))},
        "chest": {"lean": rest((0.2, 8), (0.34, -6))},
        "neck": {"lean": rest((0.25, -10), (0.36, 18), (0.5, 4))},
        "head": {"lean": rest((0.25, -14), (0.36, 24), (0.5, 6))},
        "front_upper.L": {"lean": reach}, "front_upper.R": {"lean": reach},
        "hind_upper.L": {"lean": push}, "hind_upper.R": {"lean": push},
        "tail_01": {"lean": rest((0.3, 20))}, "tail_02": {"lean": rest((0.3, 14))}, "tail_03": {"lean": rest((0.3, 10))},
    }, lunge(0.3, 0.07, rest((0.18, -0.05), (0.3, 0.05), (0.4, 0.0)))


def stormhorn(arm):
    """Charge: it paws back, the head drops under the horns, the whole body lunges forward and the head tosses up."""
    reach = rest((0.2, 8), (0.34, -20), (0.5, -6))
    push = rest((0.2, -8), (0.36, 16), (0.5, 5))
    return {
        "spine": {"lean": rest((0.2, 8), (0.3, -8), (0.45, 6))},
        "chest": {"lean": rest((0.2, 8), (0.34, -6))},
        "neck": {"lean": rest((0.2, -16), (0.34, 20), (0.5, -6))},
        "head": {"lean": rest((0.2, -22), (0.34, 32), (0.46, -14), (0.6, 4))},
        "front_upper.L": {"lean": reach}, "front_upper.R": {"lean": reach},
        "hind_upper.L": {"lean": push}, "hind_upper.R": {"lean": push},
        "tail_01": {"lean": rest((0.3, 16))}, "tail_02": {"lean": rest((0.3, 12))},
    }, lunge(0.28, 0.08, rest((0.18, -0.05), (0.3, 0.04), (0.4, 0.0)))


STYLES["gloomstalker"] = gloomstalker
STYLES["stormhorn"] = stormhorn


def galewing(arm):
    """Buffet and strike: it draws back with the wings raised, beats them down and forward, the head and the talons strike."""
    ahead = motion.forward(arm)
    bones = {
        "chest": {"lean": rest((0.25, -18), (0.36, 18), (0.55, 6))},
        "neck": {"lean": rest((0.25, -12), (0.36, 14), (0.5, 4))},
        "head": {"lean": rest((0.25, -16), (0.36, 24), (0.5, 6))},
        "thigh.L": {"lean": rest((0.25, 10), (0.36, -22), (0.5, -8))}, "thigh.R": {"lean": rest((0.25, 10), (0.36, -22), (0.5, -8))},
        "shin.L": {"lean": rest((0.25, -8), (0.36, 20), (0.5, 8))}, "shin.R": {"lean": rest((0.25, -8), (0.36, 20), (0.5, 8))},
        "tail_0": {"lean": rest((0.3, 14))}, "tail_1": {"lean": rest((0.3, 12))}, "tail_2": {"lean": rest((0.3, 10))},
    }
    for n, up_deg, down_deg in (("wing_upper", 55, -18), ("wing_fore", 35, -10), ("wing_hand", 25, -6)):
        for side in (".L", ".R"):
            k = motion.flap_sign(arm, n + side, ahead)
            bones[n + side] = {"roll": [(t, v * k) for t, v in rest((0.25, up_deg), (0.36, down_deg), (0.55, 0.3 * down_deg))]}
    return bones, lunge(0.18, 0.05, rest((0.25, 0.05), (0.36, -0.01), (0.5, 0.0)))


STYLES["galewing"] = galewing


def thunderroc(arm):
    """Thunderclap and strike: the wings that stand open rise wider, the chest draws back, then the wings beat down and in
    with a clap while the head and the talons strike."""
    ahead = motion.forward(arm)
    bones = {
        "chest": {"lean": rest((0.25, -16), (0.36, 16), (0.55, 5))},
        "neck": {"lean": rest((0.25, -12), (0.36, 14), (0.5, 4))},
        "head": {"lean": rest((0.25, -16), (0.36, 24), (0.5, 6))},
        "thigh.L": {"lean": rest((0.25, 8), (0.36, -20), (0.5, -7))}, "thigh.R": {"lean": rest((0.25, 8), (0.36, -20), (0.5, -7))},
        "shin.L": {"lean": rest((0.25, -8), (0.36, 18), (0.5, 7))}, "shin.R": {"lean": rest((0.25, -8), (0.36, 18), (0.5, 7))},
        "tail_0": {"lean": rest((0.3, 12))}, "tail_1": {"lean": rest((0.3, 10))}, "tail_2": {"lean": rest((0.3, 8))},
    }
    for n, up_deg, down_deg in (("wing_upper", 16, -15), ("wing_fore", 12, -11), ("wing_hand", 8, -7)):
        for side in (".L", ".R"):
            k = motion.flap_sign(arm, n + side, ahead)
            bones[n + side] = {"roll": [(t, v * k) for t, v in rest((0.25, up_deg), (0.36, down_deg), (0.55, 0.3 * down_deg))]}
    return bones, lunge(0.16, 0.05, rest((0.25, 0.04), (0.36, -0.01), (0.5, 0.0)))


STYLES["thunderroc"] = thunderroc


def cloudserpent(arm):
    """Strike from the coil: the neck rears back into an S, the head snaps forward and down and recoils."""
    neck = ["Head"] + ["Neck_%d" % i for i in range(6)]
    back = [-22, -12, -10, -6, 6, 8, 6]
    strike = [22, 12, 10, 6, -4, -6, -6]
    bones = {n: {"lean": rest((0.25, a), (0.36, b), (0.55, 0.4 * b))} for n, a, b in zip(neck, back, strike)}
    for i in range(4):
        bones["Tail_%d" % i] = {"side": rest((0.25, 3 + i), (0.36, -4 - i), (0.6, 2))}
    return bones, lunge(0.14, 0.04)


STYLES["cloudserpent"] = cloudserpent
STYLES["thundereel"] = cloudserpent    # the same bones (thundereel.py)


def stormjiao(arm):
    """Thunder lunge: it rears back with the mane up, the head strikes down and forward, the forelegs reach, the tail whips up."""
    reach = rest((0.2, 8), (0.34, -30), (0.5, -8))
    push = rest((0.2, -10), (0.36, 22), (0.5, 6))
    return {
        "spine": {"lean": rest((0.2, -10), (0.3, 8), (0.45, 4))},
        "chest": {"lean": rest((0.2, -12), (0.34, 10), (0.5, 3))},
        "neck": {"lean": rest((0.2, -18), (0.34, 22), (0.5, 6))},
        "head": {"lean": rest((0.2, -20), (0.34, 28), (0.5, 8))},
        "front_upper.L": {"lean": reach}, "front_upper.R": {"lean": reach},
        "hind_upper.L": {"lean": push}, "hind_upper.R": {"lean": push},
        "tail_01": {"lean": rest((0.3, -16))}, "tail_02": {"lean": rest((0.3, -14))}, "tail_03": {"lean": rest((0.3, -12))},
    }, lunge(0.28, 0.07, rest((0.18, -0.03), (0.3, 0.05), (0.4, 0.0)))


def brinemaw(arm):
    """Maw snap: it sinks low on its legs, lunges with the wide head, the jaws snap, the thick tail sweeps round."""
    reach = rest((0.2, 10), (0.34, -25), (0.5, -6))
    push = rest((0.2, -8), (0.36, 18), (0.5, 5))
    bones = {
        "spine": {"lean": rest((0.2, 6), (0.3, -6), (0.45, 4))},
        "chest": {"lean": rest((0.2, 8), (0.34, -6))},
        "neck": {"lean": rest((0.25, -10), (0.36, 14), (0.5, 4))},
        "head": {"lean": rest((0.25, -18), (0.36, 24), (0.5, 6))},
        "front_upper.L": {"lean": reach}, "front_upper.R": {"lean": reach},
        "hind_upper.L": {"lean": push}, "hind_upper.R": {"lean": push},
    }
    for n, a in (("tail_01", 6), ("tail_02", 9), ("tail_03", 12)):
        bones[n] = {"side": rest((0.25, a), (0.4, -2 * a), (0.6, a))}
    return bones, lunge(0.26, 0.06, rest((0.2, -0.03), (0.3, 0.03), (0.4, 0.0)))


STYLES["stormjiao"] = stormjiao
STYLES["brinemaw"] = brinemaw


def make(arm, model):
    """Replaces the clip `Attack` of `arm` by the style of `model`."""
    fwd = motion.looks(arm)
    bones, root = STYLES[model](arm)
    if "Attack" in bpy.data.actions:
        bpy.data.actions.remove(bpy.data.actions["Attack"])
    motion.posed(arm, "Idle", "Attack", 24, bones, root=root, fwd=fwd, root_fwd=fwd)


if __name__ == "__main__":
    src, dst = motion.args()
    model = sys.argv[sys.argv.index("--") + 3]
    arm = motion.load(src)
    make(arm, model)
    motion.save(dst)
