"""bloomwing: a moth that hangs in the air. Idle beats its wings gently, Walk beats them hard with the legs still,
Death is new (it rolls over and comes down), Attack is new (T76: a scythe, both strike arms rise and cross in front of
the body), and every clip is lifted (motion.hang)."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import motion
from mathutils import Vector

LIFT, BOB = 0.39, 0.045

src, dst = motion.args()
arm = motion.load(src)
up = motion.up_in_armature(arm)
fwd = (arm.matrix_world.to_3x3().inverted() @ Vector((0, -1, 0))).normalized()     # it looks along -y of the world (+z of the game)
sides = ["L", "R"]
parts = {"wing_upper": (1.0, 0.0), "wing_lower": (0.8, 0.9)}          # share of the beat, lag in radians
legs = [n + "." + s for s in sides for n in ("back_leg", "back_shin", "back_foot", "front_leg", "front_shin", "front_foot")]


def beat(act, beats, deg, bias=0.0, still_legs=False):
    names = [p + "." + s for s in sides for p in parts] + (legs if still_legs else [])
    base, f0, f1 = motion.sample(arm, act, names)
    if still_legs:
        for f in base:
            for n in legs:
                base[f][n] = type(base[f][n])((1, 0, 0, 0))

    def delta(name, t, f):
        if name in legs:
            return motion.turn(Vector((1, 0, 0)), 0.0)
        part, s = name.split(".")
        share, lag = parts[part]
        sign = motion.flap_sign(arm, name, fwd)
        return motion.turn(motion.bone_axis(arm, name, fwd), sign * (deg * share * math.sin(2 * math.pi * beats * t - lag) - bias * share))

    motion.rekey(arm, act, base, names, delta)


beat(bpy.data.actions["Idle"], 1, 7.0)
beat(bpy.data.actions["Walk"], 2, 30.0, bias=12.0, still_legs=True)

# Death: roll over about the line it looks along, in one second (24 frames)
death = bpy.data.actions.new("Death")
death.use_fake_user = True
motion._reset(arm)
arm.animation_data.action = death
root = motion.root_bone(arm)
pb = arm.pose.bones[root]
axis = motion.bone_axis(arm, root, fwd)
for f, deg in ((1, 0.0), (12, 40.0), (24, 85.0)):
    pb.rotation_quaternion = motion.turn(axis, deg)
    pb.keyframe_insert("rotation_quaternion", frame=f, group=root)
    pb.location = (0, 0, 0)
    pb.keyframe_insert("location", frame=f, group=root)

# attack: 24 frames (1 s); the strike arms cross at 36 %, where the game shows the blow
bpy.data.actions.remove(bpy.data.actions["Attack"])
RISE = [(0, 0), (0.25, -60), (0.36, 25), (0.55, 20), (1, 0)]
motion.posed(arm, "Idle", "Attack", 24, {
    "chest": {"lean": [(0, 0), (0.25, -12), (0.36, 15), (0.6, 8), (1, 0)]},
    "head": {"lean": [(0, 0), (0.25, 8), (0.36, -10), (1, 0)]},
    "strike_upper.L": {"lean": RISE, "side": [(0, 0), (0.25, 15), (0.36, -35), (0.55, -30), (1, 0)]},
    "strike_upper.R": {"lean": RISE, "side": [(0, 0), (0.25, -15), (0.36, 35), (0.55, 30), (1, 0)]},
    "strike_forearm.L": {"lean": [(0, 0), (0.25, -40), (0.36, 30), (0.55, 20), (1, 0)]},
    "strike_forearm.R": {"lean": [(0, 0), (0.25, -40), (0.36, 30), (0.55, 20), (1, 0)]},
}, root={"ahead": [(0, 0), (0.25, -0.05), (0.36, 0.2), (0.6, 0.15), (1, 0)]})
motion.hang(arm, LIFT, BOB, 2)
motion.save(dst)
