"""The clips Idle, Walk, Hit and Death of a four-legged model whose rig is made by hand (rig.py): ironmane.py,
galehound.py, bladetail.py. The bones share their names: hips (the root), spine, chest, neck, head, a chain `tail_01`
… and four legs `front_upper.L`, `front_lower.L`, `front_foot.L` (and `.R`, `hind_`). A leg hangs down: a positive lean
swings its foot back, a negative one forward (motion.lean_axis). `Attack`, `Cast` and `Charge` come from attacks.py and
casts.py. The model looks where `motion.looks` says (from `hips` to `head`).
A trot: the front left and the hind right leg swing together, the other two against them. With six legs (`legs`
with `mid`) the walk is a tripod: front left, middle right and hind left together, the other three against them."""
import math

import attacks
import motion
import rig

LEGS = ("front", "hind")


def leg(side, kind, part):
    return "%s_%s.%s" % (kind, part, side)


def build(arm, tail, extras=None, tail_wave=1.0, stride=1.0, bob=0.012, neck=("neck",), legs=LEGS):
    """`tail`: the bones of the tail in order; `neck`: the bones of the neck; `legs`: the pairs of legs from the front.
    `extras`: {bone: (lean, wave, lag, side)} swayed in Idle and Walk."""
    fwd = motion.looks(arm)
    up = motion.up_in_armature(arm)
    extras = extras or {}
    idle = rig.make_idle(arm)
    breathing = {"chest": (0.0, 1.2, 0.0, 0.0), "spine": (0.0, 0.6, 0.4, 0.0), "head": (0.0, 2.0, 1.3, 1.2)}
    for n in neck:
        breathing[n] = (0.0, 1.5 / len(neck), 0.9, 0.0)
    for i, n in enumerate(tail):
        breathing[n] = (0.0, tail_wave * (3.0 + 2.0 * i), 1.0 + 0.8 * i, 2.0 + 2.0 * i)
    for n, v in extras.items():
        breathing[n] = (v[0], v[1] * 0.5, v[2], v[3] * 0.5)
    motion.sway(arm, idle, breathing, fwd=fwd)
    motion.move(arm, idle, "hips", lambda t: up * 0.004 * math.sin(2 * math.pi * t))
    walk = motion.still(arm, "Idle", "Walk", 24)
    swing = {"hips": (0.0, 0.0, 0.0, 4.0), "spine": (0.0, 2.0, 0.6, -5.0), "chest": (0.0, 2.0, 0.9, -4.0),
             "head": (0.0, 3.0, 1.8, 0.0)}
    for n in neck:
        swing[n] = (0.0, 3.0 / len(neck), 1.4, 3.0 / len(neck))
    for i, n in enumerate(tail):
        swing[n] = (0.0, tail_wave * (4.0 + 2.0 * i), 1.2 + 0.8 * i, 4.0 + 3.0 * i)
    for n, v in extras.items():
        swing[n] = v
    for kind in legs:
        left = 0.0 if legs.index(kind) % 2 == 0 else math.pi
        for side, lag in (("L", left), ("R", left + math.pi)):
            swing[leg(side, kind, "upper")] = (0.0, 24.0 * stride, lag, 0.0)
            swing[leg(side, kind, "lower")] = (14.0 * stride, 16.0 * stride, lag + math.pi / 2, 0.0)
            swing[leg(side, kind, "foot")] = (0.0, 10.0 * stride, lag + math.pi / 2, 0.0)
    motion.sway(arm, walk, swing, cycles=1, fwd=fwd)
    motion.move(arm, walk, "hips", lambda t: up * bob * math.sin(4 * math.pi * t + 1.0))
    rest = attacks.rest
    hit = {"spine": {"lean": rest((0.2, -8), (0.45, -3))}, "chest": {"lean": rest((0.2, -8))},
           "head": {"lean": rest((0.2, -16), (0.5, -5))}}
    for n in neck:
        hit[n] = {"lean": rest((0.2, -10 / len(neck)), (0.5, -3 / len(neck)))}
    for n in tail:
        hit[n] = {"lean": rest((0.2, 10), (0.5, -4))}
    for kind in legs:
        for side in "LR":
            hit[leg(side, kind, "upper")] = {"lean": rest((0.2, 8 if kind == "front" else -6))}
    motion.posed(arm, "Idle", "Hit", 18, hit, root={"ahead": rest((0.2, -0.05))}, fwd=fwd, root_fwd=fwd)
    # Death: the legs fold, the body sinks, rolls onto its side and stays
    keep = lambda *keys: [(0, 0)] + list(keys)
    dead = {"hips": {"lean": keep((0.5, 8), (1, 10)), "roll": keep((0.45, 12), (1, 78))},
            "spine": {"lean": keep((0.6, 6), (1, 8))},
            "head": {"lean": keep((0.7, 15), (1, 20))}}
    for n in neck:
        dead[n] = {"lean": keep((0.6, 20 / len(neck)), (1, 25 / len(neck)))}
    for n in tail:
        dead[n] = {"lean": keep((0.6, 8), (1, 10))}
    for kind in legs:
        for side in "LR":
            dead[leg(side, kind, "upper")] = {"lean": keep((0.5, -35), (1, -40))}
            dead[leg(side, kind, "lower")] = {"lean": keep((0.5, 55), (1, 65))}
            dead[leg(side, kind, "foot")] = {"lean": keep((0.5, -15), (1, -20))}
    motion.posed(arm, "Idle", "Death", 36, dead, root={"up": keep((0.5, -0.12), (1, -0.20)), "ahead": keep((1, 0.03))},
                 fwd=fwd, root_fwd=fwd)
