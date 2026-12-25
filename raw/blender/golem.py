"""The clips of an upright golem on two legs with two arms (stoneward.py, mossidol.py): Idle, Walk, Hit and Death.
The bones are those of rootcrag.py (hips, spine, chest, neck, head, upperarm/forearm/hand, thigh/shin/foot, .L and
.R); a model with a hat or roof has a `crown` bone on its head, which sways after it. Attack, Cast and Charge come
from attacks.py and casts.py. Heavy: slow, small sway. A model with a `halberd` bone (a child of a hand) lets it
follow the hand and leans it in Hit and Death."""
import math

import bpy

import attacks
import motion
import rig


def plain_names(model):
    """The textures of Tripo get names without odd characters: Godot makes files of them."""
    for im in bpy.data.images:
        if im.type == "IMAGE":
            im.name = model + ("_normal" if "normal" in im.name.lower() else "_basecolor")


def build_clips(arm):
    up = motion.up_in_armature(arm)
    crown = "crown" in arm.data.bones
    halberd = "halberd" in arm.data.bones
    idle = rig.make_idle(arm)
    sway = {"spine": (0.0, 0.5, 0.3, 0.0), "chest": (0.0, 0.9, 0.0, 0.0), "head": (0.0, 0.8, 0.9, 0.6),
            "upperarm.L": (0.0, 1.2, 0.6, 0.0), "upperarm.R": (0.0, 1.2, 0.9, 0.0),
            "forearm.L": (0.0, 0.8, 1.0, 0.0), "forearm.R": (0.0, 0.8, 1.3, 0.0)}
    if crown:
        sway["crown"] = (0.0, 1.2, 1.6, 0.8)
    motion.sway(arm, idle, sway)
    motion.move(arm, idle, "hips", lambda t: up * 0.004 * math.sin(2 * math.pi * t))
    walk = motion.still(arm, "Idle", "Walk", 24)
    step = {"hips": (0.0, 0.0, 0.0, 4.0), "spine": (2.5, 1.6, 0.6, -3.0), "chest": (1.5, 1.6, 0.9, -2.5),
            "head": (-2.5, 1.6, 1.2, 0.0),
            "thigh.L": (0.0, 22.0, 0.0, 0.0), "thigh.R": (0.0, 22.0, math.pi, 0.0),
            "shin.L": (10.0, 12.0, math.pi / 2, 0.0), "shin.R": (10.0, 12.0, 3 * math.pi / 2, 0.0),
            "upperarm.L": (0.0, 10.0, math.pi, 0.0), "upperarm.R": (0.0, 10.0, 0.0, 0.0),
            "forearm.L": (4.0, 4.0, math.pi, 0.0), "forearm.R": (4.0, 4.0, 0.0, 0.0)}
    if crown:
        step["crown"] = (0.0, 2.5, 1.8, 0.0)
    motion.sway(arm, walk, step, cycles=1)
    motion.move(arm, walk, "hips", lambda t: up * 0.016 * math.sin(4 * math.pi * t + 1.0))
    hit = {
        "spine": {"lean": attacks.rest((0.2, -12), (0.45, -5))},
        "chest": {"lean": attacks.rest((0.2, -8))},
        "head": {"lean": attacks.rest((0.2, -14), (0.5, -5))},
        "upperarm.L": {"lean": attacks.rest((0.2, 18))}, "upperarm.R": {"lean": attacks.rest((0.2, 18))},
        "thigh.L": {"lean": attacks.rest((0.2, 6))}, "thigh.R": {"lean": attacks.rest((0.2, 6))},
    }
    if crown:
        hit["crown"] = {"lean": attacks.rest((0.25, 10), (0.5, -6))}
    if halberd:
        hit["halberd"] = {"lean": attacks.rest((0.2, -10), (0.5, 4))}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": attacks.rest((0.2, 0.04))})
    # Death: the knees give way, the body slumps forward and down and stays
    keep = lambda *keys: [(0, 0)] + list(keys)
    death = {
        "thigh.L": {"lean": keep((0.5, -60), (1, -65))}, "thigh.R": {"lean": keep((0.5, -60), (1, -65))},
        "shin.L": {"lean": keep((0.5, 75), (1, 80))}, "shin.R": {"lean": keep((0.5, 75), (1, 80))},
        "foot.L": {"lean": keep((0.5, -10), (1, -10))}, "foot.R": {"lean": keep((0.5, -10), (1, -10))},
        "hips": {"lean": keep((0.5, 15), (1, 20))},
        "spine": {"lean": keep((0.6, 20), (1, 32))}, "chest": {"lean": keep((0.6, 15), (1, 20))},
        "head": {"lean": keep((0.7, 20), (1, 25))},
        "upperarm.L": {"lean": keep((0.6, 12), (1, 5))}, "upperarm.R": {"lean": keep((0.6, 12), (1, 5))},
    }
    if crown:
        death["crown"] = {"lean": keep((0.8, 15), (1, 20))}
    if halberd:
        death["halberd"] = {"lean": keep((0.6, 20), (1, 45))}
    motion.posed(arm, "Idle", "Death", 36, death,
                 root={"ahead": keep((0.5, 0.04), (1, 0.10)), "up": keep((0.5, -0.10), (1, -0.15))})
