"""nightcoil: a snake. Slither becomes Walk: a wave runs through the body and tail. Idle: the tail tip curls.
Bite becomes Attack. Death is new: the raised neck rears once, falls forward to the ground, the head rolls on its side
and the tail twitches."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import attacks
import motion

src, dst = motion.args()
arm = motion.load(src)
up = motion.up_in_armature(arm)
body = [b.name for b in arm.data.bones if b.name.startswith("Body_")]
tail = [b.name for b in arm.data.bones if b.name.startswith("Tail_")]

bpy.data.actions["Slither"].name = "Walk"
bpy.data.actions["Bite"].name = "Attack"

# The turns of the bones add up along the chain: a wave of a few degrees per bone and a short wavelength keeps the
# sum small, so the tail sways to the sides and does not swing round in a circle.
WALK_BODY, WALK_TAIL, WALK_STEP = 2.0, 3.5, 0.55      # degrees a bone, radians of phase from bone to bone
IDLE_SIDE, IDLE_LIFT = 3.5, 7.0                       # degrees a bone at the tip of the tail

walk = bpy.data.actions["Walk"]
names = body + tail
base, f0, f1 = motion.sample(arm, walk, names)


def wave(name, t, f):
    i = names.index(name)
    amp = WALK_BODY if name in body else WALK_TAIL
    a = amp * math.sin(2 * math.pi * 2.0 * t - WALK_STEP * i)
    return motion.turn(motion.bone_axis(arm, name, up), a)


motion.rekey(arm, walk, base, names, wave)

# idle: the tail tip curls and uncurls, once per clip, in the plane of the snake and sideways a little
idle = bpy.data.actions["Idle"]
base, f0, f1 = motion.sample(arm, idle, tail)


def curl(name, t, f):
    i = tail.index(name)
    k = i / max(1, len(tail) - 1)
    side = motion.turn(motion.bone_axis(arm, name, up), IDLE_SIDE * k * math.sin(2 * math.pi * t - 0.4 * i))
    across = up.cross(motion.bone_dir(arm, name))
    if across.length < 1e-4:
        return side
    lift = motion.turn(motion.bone_axis(arm, name, across.normalized()), IDLE_LIFT * k * k * math.sin(2 * math.pi * t - 0.5 * i))
    return side @ lift


motion.rekey(arm, idle, base, tail, curl)

# death: 36 frames (1.5 s; the game plays it within 0.8 s and holds the last frame)
NECK = ["Neck_06", "Neck_05", "Neck_04", "Neck_03", "Neck_02", "Neck_01", "Neck_00", "Head"]
SHARE = [0.25, 0.2, 0.15, 0.12, 0.1, 0.08, 0.05, 0.05]      # of the fall, from the root of the neck to the head
FALL, BASE, REAR, ROLL, TWITCH = 45.0, 80.0, 10.0, 70.0, 6.0  # degrees
# The upright column of the neck follows the bone Root, the parent of everything: Root tips by BASE and Body_00 turns
# back by as much about the same point, so the coils stay where they lie.
death = motion.still(arm, "Idle", "Death", 36)
names = ["Root", "Body_00"] + NECK + tail
base, f0, f1 = motion.sample(arm, death, names)
tip, ahead = motion.lean_axis(arm), motion.forward(arm)


def ease(a, b, t):
    k = min(1.0, max(0.0, (t - a) / (b - a)))
    return k * k * (3 - 2 * k)


def fall(t):
    """0 standing, 1 lying: a short rear, a fall that speeds up, a small bounce."""
    if t < 0.15:
        return -REAR / FALL * ease(0.0, 0.15, t)
    if t < 0.65:
        k = (t - 0.15) / 0.5
        return -REAR / FALL + (1 + REAR / FALL) * k * k
    if t < 0.78:
        return 1.0 - 0.08 * ease(0.65, 0.78, t)
    return 0.92 + 0.08 * ease(0.78, 1.0, t)


def die(name, t, f):
    if name in ("Root", "Body_00"):
        return motion.turn(motion.bone_axis(arm, name, tip), (BASE if name == "Root" else -BASE) * fall(t))
    if name in tail:
        i = tail.index(name)
        k = i / max(1, len(tail) - 1)
        return motion.turn(motion.bone_axis(arm, name, up), TWITCH * k * (1 - t) * math.sin(4 * math.pi * t - 0.5 * i))
    q = motion.turn(motion.bone_axis(arm, name, tip), FALL * SHARE[NECK.index(name)] * fall(t))
    if name == "Head":
        q = q @ motion.turn(motion.bone_axis(arm, name, ahead), ROLL * ease(0.4, 0.9, t))
    return q


motion.rekey(arm, death, base, names, die)
attacks.make(arm, "nightcoil")  # Attack (T76): its style in attacks.py
motion.save(dst)
