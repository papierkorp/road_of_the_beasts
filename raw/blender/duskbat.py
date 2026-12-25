"""duskbat: a bat that hangs in the air. It faces -x as made and is turned to +z. Every clip is lifted (the lift is
the motion of the bone `root`); Idle beats the wings gently, Walk beats them once a clip, between the rest and a
narrower pose; Death comes down to the ground first. Attack (T76) is a dive: it rises, folds its wings, drops forward
with the claws first and opens the wings again.
With `--wings-only` after the files only the wings are made again (for the file that was made from the original)."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import motion
from mathutils import Vector

LIFT = 0.30

src, dst = motion.args()
arm = motion.load(src)
up = motion.up_in_armature(arm)
fwd = Vector((1, 0, 0))                      # the line the wings turn about (the bat looks along -x)
side = {"L": 1.0, "R": -1.0}                 # +angle lifts a wing (found by looking: the other way opens it flat)


def wings(act, beats, arm_deg, fore_deg, finger_deg, up_deg):
    """The wings beat between the rest (a wide V) and `up_deg` above it: they never open wider than the rest. The
    forearm follows the upper arm late, the fingers later. The thumbs (the hooks at the top) stay still."""
    names = [n + "." + s for s in side for n in ("upper_arm", "forearm", "finger1", "finger2", "finger3")]
    base, f0, f1 = motion.sample(arm, act, names)
    for f in base:                                   # the beat is made from the rest pose
        for n in names:
            base[f][n] = type(base[f][n])((1, 0, 0, 0))

    def beat(name, t, f):
        part, s = name.split(".")
        deg, lag, share = {"upper_arm": (arm_deg, 0.0, 1.0), "forearm": (fore_deg, 0.8, 0.7)}.get(part, (finger_deg, 1.5, 0.0))
        a = up_deg * share + deg * math.sin(2 * math.pi * beats * t - lag) - deg * share * 0.0
        return motion.turn(motion.bone_axis(arm, name, fwd), a * side[s])

    motion.rekey(arm, act, base, names, beat)


def lift(act, bob=0.0, beats=1, land=False):
    def h(t):
        y = LIFT - bob * math.sin(2 * math.pi * beats * t)
        if land:                                     # Death: down by the end of the first part
            k = min(1.0, t / 0.55)
            y *= 1.0 - k * k * (3 - 2 * k)
        return up * y

    motion.move(arm, act, "root", h)


def dive():
    """Attack, 24 frames (1 s), made from the first pose of Idle; the claws strike at 36 %. The bones turn in the old
    frame (the bat looks along -x), the root moves along -y, where the bat looks once turned."""
    bpy.data.actions.remove(bpy.data.actions["Attack"])
    fold = [(0, 0), (0.2, -10), (0.32, -45), (0.4, -40), (0.55, 15), (0.8, 0), (1, 0)]
    bones = {
        "hips": {"lean": [(0, 0), (0.2, -10), (0.36, 35), (0.55, 20), (1, 0)]},
        "head": {"lean": [(0, 0), (0.36, -20), (1, 0)]},
        "thigh.L": {"lean": [(0, 0), (0.2, 10), (0.36, -70), (0.55, -40), (1, 0)]},
        "thigh.R": {"lean": [(0, 0), (0.2, 10), (0.36, -70), (0.55, -40), (1, 0)]},
        "claws.L": {"lean": [(0, 0), (0.3, 20), (0.36, -30), (0.6, 0)]},
        "claws.R": {"lean": [(0, 0), (0.3, 20), (0.36, -30), (0.6, 0)]},
    }
    for s_ in side:
        bones["upper_arm." + s_] = {"roll": [(t, v * side[s_]) for t, v in fold]}
        bones["forearm." + s_] = {"roll": [(t, 0.6 * v * side[s_]) for t, v in fold]}
    motion.posed(arm, "Idle", "Attack", 24, bones, fwd=(-1, 0, 0), root_fwd=(0, -1, 0),
                 root={"ahead": [(0, 0), (0.2, -0.05), (0.36, 0.25), (0.6, 0.2), (1, 0)],
                       "up": [(0, 0), (0.2, 0.12), (0.36, -0.06), (0.6, 0), (1, 0)]})


dive()
idle = bpy.data.actions["Idle"]
walk = bpy.data.actions["Walk"]
wings(idle, 1, 3.0, 2.0, 2.0, -8.0)
wings(walk, 1, 7.0, 5.0, 4.0, -8.0)
if "--wings-only" not in sys.argv:           # the original has to be turned and lifted; the file made from it is
    lift(idle, 0.03, 1)                      # already
    lift(walk, 0.05, 1)
    lift(bpy.data.actions["Attack"])
    lift(bpy.data.actions["Hit"])
    lift(bpy.data.actions["Death"], land=True)
    motion.face(arm, 90)                     # after the clips: the beat and the lift are made in the old frame
motion.save(dst)
