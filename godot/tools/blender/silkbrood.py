"""silkbrood: a mother spider with an egg sac and four small spiders, each of them one bone. Its Walk moved them by
18° at most: on top of it each small spider scurries on its own (hops, turns to the sides, leans), with a phase and a
pace of its own, and the mother rocks with her steps.
blender -b --python tools/blender/silkbrood.py -- <original.glb> <out.glb>
Attack: the style of attacks.py."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import attacks
import motion

# phase (radians), hops a clip, degrees of the turn to the sides, height of a hop (units of the model)
SPIDERS = {"spider_1": (0.0, 3, 16.0, 0.035), "spider_2": (1.7, 4, 20.0, 0.03),
           "spider_3": (3.1, 3, 14.0, 0.04), "spider_4": (4.6, 4, 18.0, 0.03)}
MOTHER = 4.0                     # degrees the mother rocks, twice a clip

src, dst = motion.args()
arm = motion.load(src)
up, tip = motion.up_in_armature(arm), motion.lean_axis(arm)
walk = bpy.data.actions["Walk"]
names = list(SPIDERS) + ["mother_body"]
base, f0, f1 = motion.sample(arm, walk, names)


def scurry(name, t, f):
    if name == "mother_body":
        return motion.turn(motion.bone_axis(arm, name, tip), MOTHER * math.sin(4 * math.pi * t))
    phase, hops, side, _ = SPIDERS[name]
    a = 2 * math.pi * hops * t + phase
    return motion.turn(motion.bone_axis(arm, name, up), side * math.sin(2 * math.pi * t + phase)) \
        @ motion.turn(motion.bone_axis(arm, name, tip), 8.0 * math.cos(a))


motion.rekey(arm, walk, base, names, scurry)
for name, (phase, hops, _, height) in SPIDERS.items():
    motion.move(arm, walk, name, lambda t, p=phase, h=hops, y=height: up * (y * abs(math.sin(math.pi * h * t + p))))
attacks.make(arm, "silkbrood")  # Attack (T76): its style in attacks.py
motion.save(dst)
