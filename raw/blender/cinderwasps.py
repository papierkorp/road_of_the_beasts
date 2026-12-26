"""cinderwasps: five wasps that hover as one swarm. The file from Tripo is a mesh and textures only; its five bodies are
separate, so each is cut at its thorax into wings, head, abdomen and legs (surface.py) and gets bones of its own, all
under one bone `root`. Every wasp hovers and beats its wings with a phase of its own, in every clip.
Idle: they hover. Walk: they lean ahead, the legs trail. Attack: one after another darts ahead and stabs, the one in
front at 36 %. Cast: the swarm rises and whirls once round. Hit: it bursts apart and closes again. Death: they drop one
after another. The model looks along -y of the world; there is no bone `head`, the game would turn it.
blender -b --python raw/blender/cinderwasps.py -- raw/models/cinderwasps_original.glb <out.glb>"""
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

THORAX = [(-0.31, 0.06, 0.365), (-0.015, -0.155, 0.43), (0.31, -0.06, 0.355), (-0.22, 0.12, 0.67), (0.165, 0.03, 0.685)]
BALL = 0.085                      # the thorax is what lies this near to its middle
STING = 0.14                      # length of the sting along the surface
LIFT = 0.12                       # the swarm hangs this high above the ground
BEAT = 6                          # frames a beat of the wings
STAB = [0.40, 0.36, 0.44, 0.31, 0.48]        # when each wasp stabs, a share of Attack
PHASE = [0.0, 1.3, 2.9, 4.1, 5.2]
UP = Vector((0, 0, 1))


def limbs(net):
    """For every wasp {part: points}, and its bones."""
    bodies = [p for p in net.pieces(net.co) if len(p) > 100]
    weights, bones = {}, {"root": ((0.0, 0.1, 0.45), (0.0, -0.05, 0.45), None)}
    for k, c in enumerate(THORAX):
        c = Vector(c)
        far = lambda i: (net.co[i] - c).length
        body = min(bodies, key=lambda p: min(map(far, p)))
        parts = [p for p in net.pieces([i for i in body if far(i) > BALL]) if len(p) > 12]
        rump = max(parts, key=lambda p: max(c.z - net.co[i].z for i in p))
        parts.remove(rump)
        tip = max(rump, key=lambda i: c.z - net.co[i].z)
        # the hind legs hang together with the abdomen near the thorax: the ball grows until they come off
        legs, core = [], rump
        for r in (0.095, 0.105, 0.115, 0.125, 0.14):
            found = [p for p in net.pieces([i for i in core if far(i) > r]) if len(p) > 12]
            legs += [p for p in found if tip not in p]
            core = next(p for p in found if tip in p)
        wings = [p for p in parts if max(net.co[i].z - c.z for i in p) > 0.12]
        rest = [p for p in parts if p not in wings]
        # the head: the piece whose middle lies farthest from the abdomen, level
        back = sum((net.co[i] for i in core), Vector()) / len(core) - c
        back.z = 0.0
        ahead = -back.normalized()
        mid = lambda p: sum((net.co[i] for i in p), Vector()) / len(p) - c
        face = max(rest, key=lambda p: mid(p).dot(ahead) + mid(p).z)
        legs += [p for p in rest if p is not face]
        left = UP.cross(ahead)
        named = [("head", [face]), ("abdomen", [core])]
        for s, sign in (("L", 1.0), ("R", -1.0)):
            named.append(("wing." + s, [p for p in wings if mid(p).dot(left) * sign > 0]))
            named.append(("legs." + s, [p for p in legs if mid(p).dot(left) * sign > 0]))
        print("wasp %d: %d legs, %d wing pieces, looks %s" % (k, len(legs), len(wings), [round(v, 2) for v in ahead]))
        name = lambda part: "%s_%d%s" % (part.split(".")[0], k + 1, "." + part.split(".")[1] if "." in part else "")
        starts = {i: "body" for i in body if far(i) <= BALL}
        for part, pieces in named:
            for p in pieces:
                starts.update({i: part for i in p})
        reach = net.reach(list(starts), body)
        for i, (_, s) in reach.items():
            weights[i] = {name(starts[s]): 1.0}
        end = net.reach([tip], body)
        for i in core:
            if end[i][0] < STING:
                weights[i] = {name("sting"): 1.0}
        bones[name("body")] = (c, c + ahead * 0.07, "root")
        for part, pieces in named:
            pts = [net.co[i] for p in pieces for i in p]
            if not pts:
                continue
            near, last = min(pts, key=lambda q: (q - c).length), max(pts, key=lambda q: (q - c).length)
            if part.startswith("legs"):
                near = c + left * (0.03 if part.endswith("L") else -0.03) - UP * 0.05
                last = sum(pts, Vector()) / len(pts)
            if part == "abdomen":
                neck = [net.co[i] for i in core if end[i][0] < STING + 0.03 and end[i][0] >= STING - 0.03]
                last = sum(neck, Vector()) / len(neck)
                near = c - ahead * 0.07 - UP * 0.02
                bones[name("sting")] = (last, net.co[tip], name("abdomen"))
            bones[name(part)] = (near, last, name("body"))
    order = {"root": bones.pop("root")}
    order.update({n: b for n, b in bones.items() if b[2] == "root"})
    order.update({n: b for n, b in bones.items() if n.startswith("abdomen")})
    order.update(bones)
    return order, weights


class Swarm:
    def __init__(self, arm, bones):
        self.arm = arm
        self.up = motion.up_in_armature(arm)
        self.ahead = [motion.world_dir(arm, Vector(bones["body_%d" % k][1]) - Vector(bones["body_%d" % k][0])) for k in range(1, 6)]
        self.middle = sum((Vector(c) for c in THORAX), Vector()) / 5

    def flutter(self, act, deg, bias=0.0, fade=None):
        """The beat of all wings over the whole clip; `fade`(k, t) scales it. The keys of the wings are replaced."""
        arm = self.arm
        names = [b.name for b in arm.data.bones if b.name.startswith("wing")]
        base, f0, f1 = motion.sample(arm, act, names)
        beats = max(1, round((f1 - f0) / BEAT))
        for f in base:
            base[f] = {n: Quaternion() for n in names}

        def delta(n, t, f):
            k = int(n.split("_")[1][0]) - 1
            much = fade(k, t) if fade else 1.0
            a = self.ahead[k]
            return motion.turn(motion.bone_axis(arm, n, a), motion.flap_sign(arm, n, a) * much
                               * (bias + deg * math.sin(2 * math.pi * beats * t + PHASE[k])))

        motion.rekey(arm, act, base, names, delta)

    def hover(self, act, size, cycles=1):
        """Every wasp drifts on a small closed path of its own."""
        for k in range(5):
            p = PHASE[k]
            motion.move(self.arm, act, "body_%d" % (k + 1), lambda t, p=p: Vector(motion.world_dir(self.arm, (1, 0, 0))) * size * 0.5
                        * (math.sin(2 * math.pi * cycles * t + p) - math.sin(p))
                        + self.up * size * (math.sin(2 * math.pi * cycles * t + 1.7 * p) - math.sin(1.7 * p)))

    def lift(self, act):
        motion.move(self.arm, act, "root", lambda t: self.up * LIFT)


def each(part, keys):
    """The same turn for the bone `part` of every wasp; keys may be a function of the number of the wasp (0 … 4)."""
    out = {}
    for k in range(5):
        for n in (["%s_%d" % (part, k + 1)] if part != "legs" else ["legs_%d.L" % (k + 1), "legs_%d.R" % (k + 1)]):
            out[n] = keys(k) if callable(keys) else keys
    return out


def clips(arm, bones, mesh):
    s = Swarm(arm, bones)
    rest = attacks.rest
    idle = rig.make_idle(arm)
    motion.sway(arm, idle, {**{"body_%d" % (k + 1): (0.0, 3.0, PHASE[k], 3.0) for k in range(5)},
                            **{"abdomen_%d" % (k + 1): (0.0, 5.0, PHASE[k] + 1.0, 0.0) for k in range(5)},
                            **{"sting_%d" % (k + 1): (0.0, 6.0, PHASE[k] + 1.8, 0.0) for k in range(5)},
                            **{"head_%d" % (k + 1): (0.0, 3.0, PHASE[k] + 2.5, 4.0) for k in range(5)},
                            **{n: (0.0, 5.0, PHASE[k] + 1.4, 0.0) for k in range(5) for n in ("legs_%d.L" % (k + 1), "legs_%d.R" % (k + 1))}})
    walk = motion.still(arm, "Idle", "Walk", 24)
    motion.sway(arm, walk, {**{"body_%d" % (k + 1): (16.0, 4.0, PHASE[k], 3.0) for k in range(5)},
                            **{"abdomen_%d" % (k + 1): (14.0, 5.0, PHASE[k] + 1.0, 0.0) for k in range(5)},
                            **{"head_%d" % (k + 1): (-10.0, 2.0, PHASE[k] + 2.0, 0.0) for k in range(5)},
                            **{n: (18.0, 5.0, PHASE[k] + 1.4, 0.0) for k in range(5) for n in ("legs_%d.L" % (k + 1), "legs_%d.R" % (k + 1))}})

    # Attack: each wasp rears back, darts ahead with the abdomen curled under it, and returns
    def dart(k, back, there, hold):
        a = STAB[k]
        return rest((a - 0.12, back), (a, there), (a + 0.14, hold))

    attacks.STYLES["cinderwasps"] = lambda arm: ({
        **each("body", lambda k: {"lean": dart(k, 14, -34, -20)}),
        **each("abdomen", lambda k: {"lean": dart(k, 16, -34, -20)}),
        **each("sting", lambda k: {"lean": dart(k, 8, -14, -6)}),
        **each("head", lambda k: {"lean": dart(k, -6, 18, 8)}),
        **each("legs", lambda k: {"lean": dart(k, 8, -22, -10)}),
    }, attacks.lunge(0.06, 0.03))
    attacks.make(arm, "cinderwasps")
    attack = bpy.data.actions["Attack"]
    go = motion.forward(arm)
    for k in range(5):
        far = 0.20 if k != 1 else 0.24
        motion.move(arm, attack, "body_%d" % (k + 1), lambda t, k=k, far=far: go * motion._curve(dart(k, -0.05, far, 0.6 * far), t)
                    + s.up * motion._curve(dart(k, 0.05, -0.04, -0.01), t))

    # Cast: the swarm rises and whirls once round its middle, the abdomens spread
    turn = [(0, 0.0), (0.12, 0.0), (0.85, 360.0), (1, 360.0)]
    casts.STYLES["cinderwasps"] = lambda c: ({
        "root": {"side": turn}, **each("abdomen", {"lean": casts.peak(18)}), **each("body", {"lean": casts.peak(-10)}),
        **each("legs", {"lean": casts.peak(14)})}, {"up": casts.peak(0.10)})
    casts.WIND["cinderwasps"] = 0.24
    casts.make(arm, "cinderwasps")

    hit = motion.posed(arm, "Idle", "Hit", 18, {
        **each("body", lambda k: {"lean": rest((0.2, -22), (0.5, 6)), "roll": rest((0.2, 14 if k % 2 else -14))}),
        **each("abdomen", {"lean": rest((0.2, -18), (0.5, 6))}), **each("legs", {"lean": rest((0.2, -20))})},
        root={"ahead": rest((0.2, -0.05))})
    for k in range(5):
        d = Vector(THORAX[k]) - s.middle
        d = motion.up_in_armature(arm) * d.z + motion.world_dir(arm, (d.x, d.y, 0.0)) * math.hypot(d.x, d.y)
        motion.move(arm, hit, "body_%d" % (k + 1), lambda t, d=d: d * motion._curve(rest((0.2, 0.32), (0.45, 0.18)), t))

    # Death: one after another the wings fail, the wasp rolls over and drops to the ground
    late = [0.08, 0.0, 0.16, 0.22, 0.12]
    keep = lambda k, v: [(0, 0), (late[k], 0), (late[k] + 0.45, v), (1, v)]
    death = motion.posed(arm, "Idle", "Death", 36, {
        **each("body", lambda k: {"roll": keep(k, 62 if k % 2 else -62), "lean": keep(k, 28)}),
        **each("abdomen", lambda k: {"lean": keep(k, -30)}), **each("sting", lambda k: {"lean": keep(k, -20)}),
        **each("legs", lambda k: {"lean": keep(k, -25)}), **each("head", lambda k: {"lean": keep(k, 15)})})
    s.flutter(death, 30.0, fade=lambda k, t: max(0.0, 1.0 - max(0.0, t - late[k]) / 0.4))
    low = lows(arm, mesh, death)

    def drop(k, t):
        u = min(1.0, max(0.0, t - late[k]) / 0.5)
        return u * u
    for k in range(5):
        motion.move(arm, death, "body_%d" % (k + 1), lambda t, k=k: s.up * (LIFT * (1.0 - drop(k, t)) - low[k] * drop(k, t)))

    s.flutter(idle, 26.0)
    s.flutter(walk, 34.0, bias=-6.0)
    s.flutter(attack, 34.0)
    s.flutter(bpy.data.actions["Cast"], 36.0)
    s.flutter(bpy.data.actions["Charge"], 36.0)
    s.flutter(hit, 34.0)
    s.hover(idle, 0.018)
    s.hover(walk, 0.012)
    s.hover(bpy.data.actions["Charge"], 0.008, 2)
    for n in ("Idle", "Walk", "Attack", "Cast", "Charge", "Hit"):
        s.lift(bpy.data.actions[n])


def lows(arm, mesh, act):
    """The lowest point of every wasp in the last pose of `act`."""
    motion._reset(arm)
    arm.animation_data.action = act
    bpy.context.scene.frame_set(int(act.frame_range[1]))
    ob = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
    who = {g.index: int(g.name.split("_")[1][0]) - 1 for g in mesh.vertex_groups if g.name != "root"}
    out = [9.0] * 5
    for v, e in zip(mesh.data.vertices, ob.data.vertices):
        k = who[max(v.groups, key=lambda g: g.weight).group]
        out[k] = min(out[k], (ob.matrix_world @ e.co).z)
    return out


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    surface.close_cracks(mesh, 0.0008)
    net = surface.Net(mesh)
    bones, weights = limbs(net)
    arm = rig.make_rig(mesh, bones, net.spread(net.soften(weights, 1)))
    if "--parts" in sys.argv:
        surface.paint(mesh)
        bpy.ops.wm.save_as_mainfile(filepath=dst + ".blend")
        sys.exit()
    arm.animation_data_create()
    clips(arm, bones, mesh)
    surface.plain(mesh)
    motion.save(dst)
