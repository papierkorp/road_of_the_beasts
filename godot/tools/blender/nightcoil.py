"""nightcoil: a snake. Slither becomes Walk: a wave runs through the body and tail. Idle: the tail tip curls.
Bite becomes Attack."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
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
motion.save(dst)
