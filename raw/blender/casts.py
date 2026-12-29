"""The clips `Cast` and `Charge` of every model (T80). `Cast`, for a skill without damage: 24 frames (1 s) made from
the first pose of Idle, its pose reached near 35 % and held to about 60 %, back at rest at the end; one style per
model. `Charge`, held from announcing an attack until it acts: the pose of the model's own `Attack` at the end of its
wind-up (`WIND`), held as a loop of 24 frames with a small tremble of the root; a tongue stays in. Angles as in
attacks.py (motion.lean_axis); `roll` keys given to `lift` raise a bone that points to the side.
Runs on the finished file of a model (after its own script or attacks.py) and replaces only these two clips:
blender -b --python raw/blender/casts.py -- <in.glb> <out.glb> <model>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Vector

import motion

# where each model looks while its clips are made, as its attack was made: (fwd, root_fwd) as in motion.posed;
# "looks" = motion.looks(arm) for both, None = the default of posed (-y of the world)
FACING = {"bloomwing": (None, None), "emberspit": (None, None), "bladesoul": (None, None),
          "windwraith": (None, None), "driftwisp": (None, None), "mistray": ((-1, 0, 0), None),
          "duskbat": ((-1, 0, 0), (0, -1, 0))}
# the end of the wind-up of each attack, a share of the clip
WIND = {"emberfang": 0.2, "cragboar": 0.2, "kilnguard": 0.3, "driftwisp": 0.22, "windwraith": 0.12, "duskbat": 0.2,
        "mistray": 0.28, "dunecrawler": 0.36, "dustvulture": 0.36, "razorcrow": 0.36, "hookvine": 0.28,
        "bladebamboo": 0.28, "rootcrag": 0.28, "ironmane": 0.2, "galehound": 0.2, "grovefox": 0.2, "wellshade": 0.22, "wicklight": 0.22, "thunderdrum": 0.22, "bellwarden": 0.28, "bronzeguard": 0.2, "stormwillow": 0.25, "bladetail": 0.3, "mossidol": 0.28, "stoneward": 0.28, "tombwarrior": 0.28, "gloomcap": 0.28, "seedspinner": 0.28,
        "gloomstalker": 0.2, "stormhorn": 0.2, "galewing": 0.25, "cloudserpent": 0.25, "thunderroc": 0.25, "stormjiao": 0.2, "brinemaw": 0.25, "thundereel": 0.25}
TREMBLE = 0.006                       # units of the model, up and down
TREMBLE_BEATS = 4                     # a second
SWELL = {"reedtoad": 1.08, "wicklight": 1.06}            # the root grows by so much at the height of its Cast


def rest(*keys):
    return [(0, 0)] + list(keys) + [(1, 0)]


def peak(v, a=0.35, b=0.62):
    """Up to `v` by `a`, held to `b`, back to rest by the end."""
    return rest((a, v), (b, v))


class Ctx:
    def __init__(self, arm, model):
        self.arm = arm
        f = FACING.get(model, ("looks", "looks"))
        self.fwd = motion.looks(arm) if f[0] == "looks" else f[0]
        self.root_fwd = motion.looks(arm) if f[1] == "looks" else f[1]
        self.ahead = motion.forward(arm) if self.fwd is None else motion.world_dir(arm, self.fwd)

    def lift(self, name, keys):
        """A roll that raises the bone `name` out to its side (a wing, an arm, a hood)."""
        s = motion.flap_sign(self.arm, name, self.ahead)
        return {"roll": [(t, v * s) for t, v in keys]}

    def front(self, name, keys):
        """A turn about the up that brings the bone `name`, which points to the side, round to the front."""
        up = motion.up_in_armature(self.arm)
        s = 1.0 if up.cross(motion.bone_dir(self.arm, name)).dot(self.ahead) > 0 else -1.0
        return {"side": [(t, v * s) for t, v in keys]}


def emberfang(c):
    """Roar: head up, jaw open, forepaws planted."""
    return {"spine": {"lean": peak(-5)}, "neck": {"lean": peak(-15)}, "head": {"lean": peak(-25)},
            "jaw": {"lean": peak(35)}}, {"up": peak(0.02)}


def riverclaw(c):
    """Rise and spread: it rises on the hind legs, the claws spread."""
    b = {"spine": {"lean": peak(-30)}, "chest": {"lean": peak(-10)}, "head": {"lean": peak(15)},
         "hind_upper.L": {"lean": peak(15)}, "hind_upper.R": {"lean": peak(15)}}
    for n in ("front_upper.L", "front_upper.R"):
        b[n] = dict(c.lift(n, peak(30)), lean=peak(-60))
    return b, {"up": peak(0.03)}


def mossback(c):
    """Chest roar: it rears a little, chest out, paws apart."""
    b = {"hips": {"lean": peak(-15)}, "chest": {"lean": peak(-10)}, "head": {"lean": peak(-20)},
         "hind_L_upper": {"lean": peak(15)}, "hind_R_upper": {"lean": peak(15)}}
    for n in ("front_L_upper", "front_R_upper"):
        b[n] = dict(c.lift(n, peak(20)), lean=peak(-30))
    return b, {"up": peak(0.04)}


def cragboar(c):
    """Paw the ground: one foreleg scrapes back twice, the head tosses up."""
    scrape = [(0, 0), (0.12, -30), (0.25, 20), (0.38, -30), (0.5, 20), (0.65, 0), (1, 0)]
    return {"front_R_upper": {"lean": scrape}, "front_R_lower": {"lean": [(t, -0.6 * v) for t, v in scrape]},
            "neck": {"lean": rest((0.3, 10), (0.5, -15), (0.7, 0))},
            "head": {"lean": rest((0.3, 10), (0.5, -25), (0.7, 0))}}, None


def thornback(c):
    """Bristle: it rises on its legs, head out and up."""
    return {"neck_01": {"lean": peak(-20)}, "neck_02": {"lean": peak(-10)}, "head": {"lean": peak(-15)},
            "front_L_upper": {"lean": peak(-10)}, "front_R_upper": {"lean": peak(-10)}}, {"up": peak(0.03)}


def tidestele(c):
    """Hum: the head lifts, the body rises and settles twice."""
    return {"neck": {"lean": peak(-12)}, "head": {"lean": peak(-15)},
            "shell_spine": {"roll": rest((0.3, 3), (0.5, -3), (0.7, 0))}}, \
        {"up": rest((0.2, 0.035), (0.35, 0.0), (0.5, 0.035), (0.65, 0.0))}


def magmascale(c):
    """Puff up: the body raised on the legs, the tail lifted, the head up."""
    b = {"spine": {"lean": peak(-8)}, "chest": {"lean": peak(-10)}, "neck": {"lean": peak(-15)},
         "head": {"lean": peak(-10)}}
    for i, n in enumerate(("tail_1", "tail_2", "tail_3", "tail_4")):
        b[n] = {"lean": peak(10 - 2 * i)}
    return b, {"up": peak(0.03)}


def reedtoad(c):
    """Swell: the body rises and swells (SWELL), the head tips back; the tongue stays in."""
    return {"spine": {"lean": peak(-10)}, "neck": {"lean": peak(-10)}, "head": {"lean": peak(-15)},
            "upper_fl": {"lean": peak(-10)}, "upper_fr": {"lean": peak(-10)}}, {"up": peak(0.02)}


def nightcoil(c):
    """Hood up: the head rises high and sways, the hood spreads."""
    neck = ["Neck_06", "Neck_05", "Neck_04", "Neck_03", "Neck_02", "Neck_01", "Neck_00", "Head"]
    rise = [-8, -8, -6, -5, -4, -3, 4, 10]
    b = {n: {"lean": peak(v)} for n, v in zip(neck, rise)}
    b["Head"]["side"] = rest((0.35, 8), (0.5, -8), (0.65, 6), (0.8, 0))
    for n in ("Hood_L_0", "Hood_R_0", "Hood_L_1", "Hood_R_1"):
        b[n] = c.lift(n, peak(25))
    return b, None


def mirefang(c):
    """Rises out of its ring: the neck straightens, the head looks down and sways, the tail tip beats."""
    neck = ["neck_%d" % i for i in range(6)]
    b = {n: {"lean": peak(v)} for n, v in zip(neck, [2, -3, -8, -10, -10, -6])}
    b["head"] = {"lean": peak(26), "side": rest((0.35, 8), (0.5, -8), (0.65, 5), (0.8, 0))}
    for i in range(5, 11):
        b["tail_%d" % i] = {"side": rest((0.25, 6), (0.4, -6), (0.55, 6), (0.7, -3))}
    return b, None


def duskbat(c):
    """Spread: the wings open wide and hold (+ lifts a wing, the other way opens it flat; duskbat.py)."""
    side = {"L": 1.0, "R": -1.0}
    b = {"head": {"lean": peak(-10)}}
    for s, k in side.items():
        b["upper_arm." + s] = {(1.0, 0.0, 0.0): peak(-25 * k)}
        b["forearm." + s] = {(1.0, 0.0, 0.0): peak(-20 * k)}
    return b, {"up": peak(0.05)}


def bloomwing(c):
    """Bloom: the wings spread, the strike arms rise."""
    b = {"chest": {"lean": peak(-10)}, "head": {"lean": peak(-8)},
         "strike_upper.L": {"lean": peak(-60)}, "strike_upper.R": {"lean": peak(-60)}}
    for n in ("wing_upper.L", "wing_upper.R", "wing_lower.L", "wing_lower.R"):
        b[n] = c.lift(n, peak(30))
    return b, None


def emberspit(c):
    """Flare: the wings flare high, the head goes back."""
    b = {"hips": {"lean": peak(-15)}, "spine": {"lean": peak(-8)}, "head": {"lean": peak(-20)}}
    for n in ("wing_fore.L", "wing_fore.R", "wing_hind.L", "wing_hind.R"):
        b[n] = c.lift(n, peak(45))
    return b, None


def raincrane(c):
    """Display: the neck up tall, the wings half open."""
    b = {"spine": {"lean": peak(-8)}, "neck_1": {"lean": peak(-15)}, "neck_2": {"lean": peak(-10)},
         "head": {"lean": peak(5)}}
    for n in ("wing_upper.L", "wing_upper.R"):
        b[n] = c.lift(n, peak(35))
    for n in ("wing_forearm.L", "wing_forearm.R"):
        b[n] = c.lift(n, peak(15))
    return b, None


def mistray(c):
    """Ripple: the wings ripple up and over, from the body out."""
    b = {"spine": {"lean": peak(-6)}}
    for s in ("L", "R"):
        for i in range(1, 5):
            at = 0.2 + 0.07 * i
            b["wing_%s_%02d" % (s, i)] = c.lift("wing_%s_%02d" % (s, i),
                                               rest((at, 25 - 3 * i), (at + 0.15, -10), (at + 0.3, 0)))
    return b, None


def bladesoul(c):
    """Raise the blade: the right arm lifts overhead and holds."""
    return {"upperarm.R": {"lean": peak(-150)}, "forearm.R": {"lean": peak(-20)},
            "spine": {"lean": peak(-8)}, "head": {"lean": peak(-8)}}, None


def windwraith(c):
    """Open: the arms open wide, it rises."""
    b = {"hips": {"lean": peak(-8)}, "chest": {"lean": peak(-10)}, "head": {"lean": peak(-10)}}
    for n in ("shoulder.L", "shoulder.R"):
        b[n] = c.lift(n, peak(45))
    return b, {"up": peak(0.06)}


def driftwisp(c):
    """Gather: the palms come to the chest, then open upward."""
    return {"LeftArm": {"side": rest((0.25, -60), (0.45, -10), (0.65, -10)),
                        "lean": rest((0.25, -20), (0.45, -110), (0.65, -110))},
            "RightArm": {"side": rest((0.25, 60), (0.45, 10), (0.65, 10)),
                         "lean": rest((0.25, -20), (0.45, -110), (0.65, -110))},
            "LeftForeArm": {"side": rest((0.25, -60), (0.45, 0))},
            "RightForeArm": {"side": rest((0.25, 60), (0.45, 0))},
            "hips": {"lean": rest((0.25, 5), (0.45, -8), (0.65, -8))},
            "head": {"lean": rest((0.25, 10), (0.45, -15), (0.65, -15))}}, {"up": rest((0.45, 0.04), (0.65, 0.04))}


def kilnguard(c):
    """Brace: the fists meet at the chest, then the arms open."""
    b = {"spine": {"lean": rest((0.25, 5), (0.5, -8), (0.65, -8))},
         "chest": {"lean": rest((0.25, 5), (0.5, -8), (0.65, -8))}}
    for n, fore in (("upperarm_L", "forearm_L"), ("upperarm_R", "forearm_R")):
        b[n] = dict(c.front(n, rest((0.25, 55), (0.5, -10), (0.65, -10))), **c.lift(n, rest((0.25, 0), (0.5, 40), (0.65, 40))))
        b[fore] = c.front(fore, rest((0.25, 30), (0.5, 0)))
    return b, None


def drownlily(c):
    """Rise: the arms rise, the head goes back."""
    b = {"Spine": {"lean": peak(-8)}, "Spine2": {"lean": peak(-6)}, "head": {"lean": peak(-15)}}
    for n in ("LeftArm", "RightArm"):
        b[n] = c.lift(n, peak(55))
    return b, None


def hookvine(c):
    """Rise: the arms spread out and rise, the head goes back."""
    b = {"spine": {"lean": peak(-8)}, "chest": {"lean": peak(-6)}, "head": {"lean": peak(-15)}}
    for n in ("upperarm.L", "upperarm.R"):
        b[n] = c.lift(n, peak(38))
    return b, None


def bladebamboo(c):
    """Fan: the stalks spread out like a hand, the bell swings, the bundle rises on its roots."""
    import bladebamboo as bb
    b = {"spine": {"lean": peak(-6)}, "bell": {"lean": rest((0.2, 30), (0.45, -30), (0.62, 12))}}
    for i in range(1, 8):
        out = bb.stalk_tangent(c.arm, i)
        b["stalk_%d_a" % i] = {out: peak(10)} if out else {"lean": peak(-3)}
        b["stalk_%d_b" % i] = {out: peak(18)} if out else {"lean": peak(-5)}
    return b, {"up": peak(0.03)}


def ashbloom(c):
    """Unfurl: the vines rise and spread."""
    b = {"spine_01": {"lean": peak(-8)}, "head": {"lean": peak(-10)}}
    for s in (".L", ".R"):
        for i in range(1, 5):
            n = "vine_0%d%s" % (i, s)
            b[n] = dict(c.lift(n, peak(12)), lean=peak(15 + 3 * i))
    return b, None


def gravecrawler(c):
    """Rear and sway: the front segments lift and sway, the riders raise their arms."""
    sway = rest((0.3, 10), (0.45, -10), (0.6, 8), (0.8, 0))
    b = {n: {"lean": peak(-12), "side": sway} for n in ("body_06", "body_07", "body_08")}
    b["head"] = {"lean": peak(-5)}
    for i, n in enumerate(("rider_1", "rider_2", "rider_3")):
        b[n] = {"lean": peak(-30, 0.3 + 0.04 * i)}
    return b, None


def silkbrood(c):
    """Wave: the mother rears and sways her front from side to side; the small ones bob."""
    b = {"mother_body": {"lean": peak(-20), "side": rest((0.3, 8), (0.42, -8), (0.54, 8), (0.66, -6), (0.8, 0))},
         "egg_sac": {"lean": peak(8)}}
    for i, n in enumerate(("spider_1", "spider_2", "spider_3", "spider_4")):
        b[n] = {"lean": rest((0.3 + 0.05 * i, -15), (0.45 + 0.05 * i, 0))}
    return b, None


def leechtide(c):
    """Fan up: the necks rise together and fan out."""
    b = {}
    for k in range(1, 9):
        for bone in c.arm.data.bones:
            if bone.name.startswith("neck_%02d_" % k):
                b[bone.name] = {"lean": peak(-6)}
                if bone.name.endswith("_01"):
                    b[bone.name]["side"] = peak((k - 4.5) * 5)
    return b, None


def abysskraken(c):
    """Curl: the tentacles rise together and curl."""
    up = motion.up_in_armature(c.arm)
    b = {"mantle": {"lean": peak(-10)}}
    for a in sorted({bone.name[:6] for bone in c.arm.data.bones if bone.name.startswith("arm_")}):
        out = motion.bone_dir(c.arm, a + "_01")
        axis = tuple((out - up * out.dot(up)).normalized().cross(up))      # a positive turn lifts the arm
        for i in range(1, 5):
            b["%s_%02d" % (a, i)] = {axis: peak(20 if i == 1 else 18)}
    return b, None


def dunecrawler(c):
    """Bristle: the head comes up, the club rises behind; the paws stay planted."""
    b = {"neck": {"lean": peak(-10)}, "head": {"lean": peak(-18)}}
    for n, v in (("tail_01", 8), ("tail_02", 6), ("tail_03", 5), ("tail_04", 4)):
        b[n] = {"lean": peak(v)}
    return b, None


def dustvulture(c):
    """Mantle: the wings rise high over the back, the head drops forward between them."""
    b = {"neck": {"lean": peak(10)}, "head": {"lean": peak(-14)}}
    for s in (".L", ".R"):
        for n, v in (("wing_upper", 18), ("wing_forearm", 12), ("wing_hand", 14)):
            b[n + s] = c.lift(n + s, peak(v))
    return b, None


def rootcrag(c):
    """Rise: the arms spread out and rise, the head goes back, the crown lifts."""
    b = {"spine": {"lean": peak(-6)}, "chest": {"lean": peak(-5)}, "head": {"lean": peak(-12)},
         "crown": {"lean": peak(-10)}, "branch.L": {"lean": peak(-15)}, "branch.R": {"lean": peak(-15)}}
    for n in ("upperarm.L", "upperarm.R"):
        b[n] = c.lift(n, peak(35))
    return b, None


def mossidol(c):
    """Rise as rootcrag's, without its branches: the arms spread out and rise, the head goes back, the roof lifts."""
    b, root = rootcrag(c)
    b.pop("branch.L"), b.pop("branch.R")
    return b, root


def gloomcap(c):
    """Rise as rootcrag's, without branches: the arms spread out and rise, the head goes back, the cap lifts."""
    return mossidol(c)


def tombwarrior(c):
    """Rise: the shadow arm lifts away from the body, the halberd leans back, the head goes back."""
    return {"spine": {"lean": peak(-6)}, "chest": {"lean": peak(-5)}, "head": {"lean": peak(-12)},
            "upperarm.L": c.lift("upperarm.L", peak(40)), "halberd": {"lean": peak(-10)}}, None


def stoneward(c):
    """Rise as rootcrag's, without crown and branches: the arms spread out and rise, the head goes back."""
    b, root = mossidol(c)
    b.pop("crown")
    return b, root


def seedspinner(c):
    """Unfurl: the leaves rise and spread, the seeds lift away from the head, the head goes back."""
    b = {"spine": {"lean": peak(-6)}, "chest": {"lean": peak(-5)}, "head": {"lean": peak(-12)}}
    for n in ("leaf.L_a", "leaf.R_a"):
        b[n] = c.lift(n, peak(30))
    for n in ("leaf.L_b", "leaf.R_b"):
        b[n] = c.lift(n, peak(35))
    for n in ("seed.UL", "seed.UR", "seed.ML", "seed.MR"):
        b[n] = dict(c.lift(n, peak(25)), lean=peak(10))
    return b, {"up": peak(0.02)}


def ironmane(c):
    """Howl: the head comes up and back, the chest swells, the forelegs plant."""
    return {"spine": {"lean": peak(-4)}, "chest": {"lean": peak(-10)}, "neck": {"lean": peak(-22)},
            "head": {"lean": peak(-30)}, "tail_01": {"lean": peak(8)}}, {"up": peak(0.02)}


def galehound(c):
    """Howl: the head rises, the neck stretches, the scarf and the tail lift."""
    return {"spine": {"lean": peak(-5)}, "chest": {"lean": peak(-12)}, "neck": {"lean": peak(-26)},
            "head": {"lean": peak(-34)}, "tail_01": {"lean": peak(-10)}, "tail_02": {"lean": peak(-8)}}, {"up": peak(0.02)}


def grovefox(c):
    """Bloom: the head rises, the neck stretches, the three tails lift and spread."""
    b = {"spine": {"lean": peak(-5)}, "chest": {"lean": peak(-12)}, "neck": {"lean": peak(-24)},
         "head": {"lean": peak(-30)}}
    for n, side in (("tail", 0), ("tailb", -16), ("tailc", 16)):
        b[n + "_01"] = {"lean": peak(-12), "side": peak(side)}
        b[n + "_02"] = {"lean": peak(-8), "side": peak(side / 2)}
    return b, {"up": peak(0.02)}


def wellshade(c):
    """Rise: the arms come up before her, the head goes back, the hair and the skirt lift."""
    return {"hips": {"lean": peak(-6)}, "head": {"lean": peak(-14)},
            "upperarm.L": {"lean": peak(-70)}, "upperarm.R": {"lean": peak(-70)},
            "forearm.L": {"lean": peak(-25)}, "forearm.R": {"lean": peak(-25)},
            "hair_01": {"lean": peak(-18)}, "hair_02": {"lean": peak(-24)}, "hair_03": {"lean": peak(-30)},
            "skirt_02": {"lean": peak(-8)}, "skirt_03": {"lean": peak(-12)}}, {"up": peak(0.05)}


def wicklight(c):
    """Flare: the flame swells (the lantern grows), the arms open forward, the tassel lifts."""
    return {"hips": {"lean": peak(-8)},
            "upperarm.L": {"lean": peak(-45)}, "upperarm.R": {"lean": peak(-45)},
            "forearm.L": {"lean": peak(-15)}, "forearm.R": {"lean": peak(-15)},
            "tassel_01": {"lean": peak(-16)}, "tassel_02": {"lean": peak(-22)},
            "tassel_03": {"lean": peak(-28)}}, {"up": peak(0.04)}


def thunderdrum(c):
    """Roll: both arms come up before the chest with the mallets, the chest swells, the head goes back."""
    return {"spine": {"lean": peak(-6)}, "chest": {"lean": peak(-8)}, "head": {"lean": peak(-14)},
            "upperarm.L": {"lean": peak(-55)}, "upperarm.R": {"lean": peak(-55)},
            "forearm.L": {"lean": peak(-30)}, "forearm.R": {"lean": peak(-30)}}, {"up": peak(0.02)}


def stormwillow(c):
    """Shiver: the trunk rises and the head goes back, the branches sway wide and the light in the hollow flares."""
    b = {"spine": {"lean": peak(-5)}, "chest": {"lean": peak(-6)}, "head": {"lean": peak(-12)}}
    for k in range(1, 10):
        s = 1 if k % 2 else -1
        b["branch_%d_a" % k] = {"side": peak(20 * s)}
        b["branch_%d_b" % k] = {"side": peak(-25 * s)}
        b["branch_%d_c" % k] = {"side": peak(30 * s)}
    return b, {"up": peak(0.04)}


def bladetail(c):
    """Raise the blade: the head lifts, the tail rises and stands the blade upright behind it."""
    b = {"neck_01": {"lean": peak(-5)}, "neck_02": {"lean": peak(-5)}, "head": {"lean": peak(-14)}}
    for n, v in (("tail_01", 6), ("tail_02", 8), ("tail_03", 10), ("tail_04", 10), ("tail_05", 8), ("tail_06", 6)):
        b[n] = {"lean": peak(v)}
    return b, {"up": peak(0.02)}


STYLES = {f.__name__: f for f in (emberfang, riverclaw, mossback, cragboar, thornback, tidestele, magmascale, reedtoad,
                                  rootcrag, mossidol, stoneward, tombwarrior, gloomcap, seedspinner,
                                  nightcoil, mirefang, duskbat, bloomwing, emberspit, raincrane, mistray, bladesoul, windwraith,
                                  driftwisp, kilnguard, drownlily, ashbloom, gravecrawler, silkbrood, leechtide,
                                  abysskraken, dunecrawler, dustvulture, hookvine, bladebamboo, ironmane, galehound, grovefox, wellshade, wicklight, thunderdrum, stormwillow, bladetail)}
def gloomstalker(c):
    """Snarl: it sinks low, the head comes up and back, the tail curl rises."""
    return {"spine": {"lean": peak(6)}, "chest": {"lean": peak(-6)}, "neck": {"lean": peak(-20)},
            "head": {"lean": peak(-26)}, "tail_01": {"lean": peak(-12)}, "tail_02": {"lean": peak(-10)},
            "tail_03": {"lean": peak(-10)}}, {"up": peak(-0.02)}


def stormhorn(c):
    """Bellow: the head rises, the chest swells, the forelegs plant and the mane swings."""
    return {"spine": {"lean": peak(-4)}, "chest": {"lean": peak(-10)}, "neck": {"lean": peak(-22)},
            "head": {"lean": peak(-30)}, "tail_01": {"lean": peak(8)}}, {"up": peak(0.02)}


STYLES["bellwarden"] = stoneward
STYLES["bronzeguard"] = ironmane
STYLES["gloomstalker"] = gloomstalker
STYLES["stormhorn"] = stormhorn
STYLES["razorcrow"] = dustvulture  # the same bones (razorcrow.py)


def _drop(name):
    if name in bpy.data.actions:
        bpy.data.actions.remove(bpy.data.actions[name])


def cast(arm, model):
    c = Ctx(arm, model)
    bones, root = STYLES[model](c)
    _drop("Cast")
    act = motion.posed(arm, "Idle", "Cast", 24, bones, root=root, fwd=c.fwd, root_fwd=c.root_fwd)
    if model in SWELL:
        r = motion.root_bone(arm)
        motion._reset(arm)
        arm.animation_data.action = act
        for fc in list(act.fcurves):
            if fc.data_path == 'pose.bones["%s"].scale' % r:
                act.fcurves.remove(fc)
        pb = arm.pose.bones[r]
        for f in range(0, 25):
            s = 1.0 + (SWELL[model] - 1.0) * motion._curve(peak(1.0), f / 24)
            pb.scale = (s, s, s)
            pb.keyframe_insert("scale", frame=f, group=r)


def charge(arm, model, frames=24):
    src = bpy.data.actions["Attack"]
    motion._reset(arm)
    arm.animation_data.action = src
    f0, f1 = src.frame_range
    bpy.context.scene.frame_set(int(round(f0 + (f1 - f0) * WIND.get(model, 0.25))))
    pose = {pb.name: (pb.location.copy(), pb.rotation_quaternion.copy(), pb.scale.copy()) for pb in arm.pose.bones}
    for n in pose:
        if n.startswith("tongue"):
            pose[n] = (Vector(), pose[n][1].__class__((1, 0, 0, 0)), Vector((1, 1, 1)))
    _drop("Charge")
    act = bpy.data.actions.new("Charge")
    act.use_fake_user = True
    motion._reset(arm)
    arm.animation_data.action = act
    r = motion.root_bone(arm)
    shake = arm.data.bones[r].matrix_local.to_3x3().inverted() @ motion.up_in_armature(arm)
    for f in range(frames + 1):
        for pb in arm.pose.bones:
            if pb.name != r and f not in (0, frames):
                continue
            loc, rot, size = pose[pb.name]
            pb.location = loc + (shake * TREMBLE * math.sin(2 * math.pi * TREMBLE_BEATS * f / frames)
                                 if pb.name == r else Vector())
            pb.rotation_quaternion, pb.scale = rot, size
            for path in ("location", "rotation_quaternion", "scale"):
                pb.keyframe_insert(path, frame=f, group=pb.name)
    return act


def galewing(c):
    """Flare: the wings spread wide and high, the head goes back, the tail rises."""
    b = {"chest": {"lean": peak(-12)}, "head": {"lean": peak(-18)},
         "tail_0": {"lean": peak(10)}, "tail_1": {"lean": peak(10)}}
    for n, v in (("wing_upper", 40), ("wing_fore", 28), ("wing_hand", 18)):
        for s in (".L", ".R"):
            b[n + s] = c.lift(n + s, peak(v))
    return b, {"up": peak(0.02)}


STYLES["galewing"] = galewing


def thunderroc(c):
    """Flare: the wings open wider, the head goes back and the crest rises, the tail fans."""
    b = {"chest": {"lean": peak(-10)}, "head": {"lean": peak(-16)},
         "tail_0": {"lean": peak(8)}, "tail_1": {"lean": peak(8)}}
    for n, v in (("wing_upper", 14), ("wing_fore", 10), ("wing_hand", 7)):
        for s in (".L", ".R"):
            b[n + s] = c.lift(n + s, peak(v))
    return b, {"up": peak(0.015)}


STYLES["thunderroc"] = thunderroc


def cloudserpent(c):
    """Rise: the neck lifts the head high and sways, the tail tip curls."""
    b = {"Head": {"lean": peak(-14), "side": rest((0.35, 8), (0.5, -8), (0.65, 6), (0.8, 0))}}
    for i, v in enumerate((-8, -8, -6, -5, -3, -3)):
        b["Neck_%d" % i] = {"lean": peak(v)}
    for i in range(4):
        b["Tail_%d" % i] = {"side": rest((0.35, 6 + 2 * i), (0.6, -6 - 2 * i))}
    return b, {"up": peak(0.01)}


STYLES["cloudserpent"] = cloudserpent
STYLES["thundereel"] = cloudserpent    # the same bones (thundereel.py)


def stormjiao(c):
    """Roar: the head rises and goes back, the chest swells, the forelegs plant, the tail lifts."""
    return {"spine": {"lean": peak(-4)}, "chest": {"lean": peak(-10)}, "neck": {"lean": peak(-22)},
            "head": {"lean": peak(-30)}, "tail_01": {"lean": peak(-10)}, "tail_02": {"lean": peak(-8)},
            "tail_03": {"lean": peak(-8)}}, {"up": peak(0.02)}


def brinemaw(c):
    """Gape: the body rises on its legs, the head lifts and the tail sways."""
    b = {"spine": {"lean": peak(-3)}, "chest": {"lean": peak(-8)}, "neck": {"lean": peak(-14)},
         "head": {"lean": peak(-24)}}
    for n, a in (("tail_01", 5), ("tail_02", 8), ("tail_03", 11)):
        b[n] = {"side": rest((0.35, a), (0.6, -a))}
    return b, {"up": peak(0.015)}


STYLES["stormjiao"] = stormjiao
STYLES["brinemaw"] = brinemaw


def make(arm, model):
    cast(arm, model)
    charge(arm, model)


if __name__ == "__main__":
    src, dst = motion.args()
    model = sys.argv[sys.argv.index("--") + 3]
    arm = motion.load(src)
    make(arm, model)
    motion.save(dst)
