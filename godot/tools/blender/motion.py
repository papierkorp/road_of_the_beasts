"""Helpers to make the motion of a monster in its .glb (T79). Run with Blender, not with Python:
blender -b --python tools/blender/<model>.py -- <in.glb> <out.glb>
A script per model sits beside this file and imports it. Angles are degrees, times are fractions of a clip (0 to 1),
so a wave of whole cycles loops."""
import math
import os
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector



def args():
    a = sys.argv[sys.argv.index("--") + 1:]
    return a[0], a[1]


def load(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    return arm


def unturn(arm):
    """Takes the turn off the armature that comes from its parents (Tripo turns some by -90° about the up), and so
    turns the posed model by it. Only for a model that looks to the side because of that turn (windwraith); a model
    that already looks along -y keeps it (abysskraken, ashbloom: their box at rest has x and z swapped after the
    export, the posed model is the same)."""
    loc, _, size = arm.matrix_world.decompose()
    arm.matrix_world = Matrix.LocRotScale(loc, None, size)


def save(path):
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_animations=True,
                              export_animation_mode="ACTIONS", export_skins=True, export_force_sampling=True,
                              export_image_format="AUTO")


def up_in_armature(arm):
    """The world's up as a direction in the space of the armature."""
    return (arm.matrix_world.to_3x3().inverted() @ Vector((0, 0, 1))).normalized()


def bone_axis(arm, name, axis):
    """`axis` (a direction in armature space) as an axis in the rest frame of the bone `name`, which is the frame a
    pose rotation turns in."""
    rest = arm.data.bones[name].matrix_local.to_3x3()
    return (rest.inverted() @ axis).normalized()


def bone_dir(arm, name):
    b = arm.data.bones[name]
    return (b.tail_local - b.head_local).normalized()


def _reset(arm):
    arm.animation_data_create()
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.location = (0, 0, 0)
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.scale = (1, 1, 1)


def sample(arm, act, names):
    """{frame: {bone: Quaternion}} of the rotation of `names` over the whole of `act`."""
    _reset(arm)
    arm.animation_data.action = act
    f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    out = {}
    for f in range(f0, f1 + 1):
        bpy.context.scene.frame_set(f)
        out[f] = {n: arm.pose.bones[n].rotation_quaternion.copy() for n in names}
    return out, f0, f1


def rekey(arm, act, base, names, delta, left=False):
    """Replaces the rotation keys of `names` in `act` by base * delta(name, t, frame) on every frame; t runs 0 … 1.
    `left`: delta @ base, a turn about an axis of the bone's own rest frame that comes after the clip."""
    arm.animation_data.action = act
    f0, f1 = min(base), max(base)
    for fc in list(act.fcurves):
        if fc.data_path.startswith("pose.bones[") and fc.data_path.endswith("rotation_quaternion") \
                and fc.data_path.split('"')[1] in names:
            act.fcurves.remove(fc)
    for f in range(f0, f1 + 1):
        t = (f - f0) / max(1, f1 - f0)
        for n in names:
            q = delta(n, t, f) @ base[f][n] if left else base[f][n] @ delta(n, t, f)
            pb = arm.pose.bones[n]
            pb.rotation_quaternion = q
            pb.keyframe_insert("rotation_quaternion", frame=f, group=n)


def turn(axis, degrees):
    return Quaternion(axis, math.radians(degrees))


def sample_loc(arm, act, name):
    """{frame: Vector} of the location of the bone `name` over the whole of `act`."""
    _reset(arm)
    arm.animation_data.action = act
    f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    out = {}
    for f in range(f0, f1 + 1):
        bpy.context.scene.frame_set(f)
        out[f] = arm.pose.bones[name].location.copy()
    return out


def move(arm, act, name, offset):
    """Adds `offset(t)` to the location of the bone `name` on every frame of `act`. `offset` returns a direction of
    the armature (its up is `up_in_armature`), in the units of the model; t runs 0 … 1."""
    base = sample_loc(arm, act, name)
    arm.animation_data.action = act
    for fc in list(act.fcurves):
        if fc.data_path == 'pose.bones["%s"].location' % name:
            act.fcurves.remove(fc)
    rest = arm.data.bones[name].matrix_local.to_3x3().inverted()
    f0, f1 = min(base), max(base)
    for f in range(f0, f1 + 1):
        t = (f - f0) / max(1, f1 - f0)
        pb = arm.pose.bones[name]
        pb.location = base[f] + rest @ offset(t)
        pb.keyframe_insert("location", frame=f, group=name)


def face(arm, degrees, root="root"):
    """Turns the whole model about the up of the world in every clip, by its bone `root`, so that its front looks
    toward +z of the game. (The turn of the armature object is lost in the export of a skinned mesh.)"""
    up = up_in_armature(arm)
    for act in list(bpy.data.actions):
        base, _, _ = sample(arm, act, [root])
        rekey(arm, act, base, [root], lambda n, t, f: turn(bone_axis(arm, n, up), degrees), left=True)


def root_bone(arm):
    return next(b.name for b in arm.data.bones if b.parent is None)


def hang(arm, lift, bob=0.0, walk_beats=1):
    """Lifts the model `lift` above its ground in every clip, by its bone at the root. `Idle` rises and sinks by `bob`
    once, `Walk` by a third of it `walk_beats` times; `Death` comes down by its first half. Units of the model."""
    up = up_in_armature(arm)
    root = root_bone(arm)
    for act in list(bpy.data.actions):
        def h(t, name=act.name):
            y = lift
            if name == "Idle":
                y -= bob * math.sin(2 * math.pi * t)
            elif name == "Walk":
                y -= bob / 3.0 * math.sin(2 * math.pi * walk_beats * t)
            elif name == "Death":
                k = min(1.0, t / 0.55)
                y *= 1.0 - k * k * (3 - 2 * k)
            return up * y
        move(arm, act, root, h)


def flap_sign(arm, name, fwd):
    """+1 or -1: the sign of a turn about `fwd` that lifts the bone `name` (a wing out to the side)."""
    return 1.0 if fwd.cross(bone_dir(arm, name)).dot(up_in_armature(arm)) > 0 else -1.0


def world_dir(arm, v):
    """A direction of the world as a direction in the space of the armature."""
    return (arm.matrix_world.to_3x3().inverted() @ Vector(v)).normalized()


def forward(arm):
    """Where the model looks: -y of the world, +z of the game."""
    return world_dir(arm, (0, -1, 0))


def looks(arm):
    """Where the model looks in the game, as a direction of the world: from the bone `hips` (or `hip`) to `head`, when
    that runs more to the side than up (the game turns such a model so, `MonsterBody._build_model`); else -y."""
    bones = arm.data.bones
    hips = bones.get("hips") or bones.get("hip")
    head = bones.get("head")
    if hips and head:
        d = arm.matrix_world.to_3x3() @ (head.head_local - hips.head_local)
        flat = Vector((d.x, d.y, 0.0))
        if flat.length > 0.5 * abs(d.z):
            return tuple(flat.normalized())
    return (0.0, -1.0, 0.0)


def lean_axis(arm, fwd=None):
    """The axis of a lean: a positive turn about it tips a bone that points up forward and one that hangs down back.
    `fwd`: where the model looks as a direction of the world, if not -y (a model that is turned by `face` later)."""
    ahead = forward(arm) if fwd is None else world_dir(arm, fwd)
    return up_in_armature(arm).cross(ahead).normalized()


def still(arm, src, name, frames):
    """A new clip `name`, `frames` long, in which every bone holds the pose of the first frame of the clip `src`; the
    clip to shape with `rekey` or `sway`. Every bone is keyed, so no bone keeps the pose of the clip before."""
    _reset(arm)
    act = bpy.data.actions[src]
    arm.animation_data.action = act
    bpy.context.scene.frame_set(int(act.frame_range[0]))
    pose = {pb.name: (pb.location.copy(), pb.rotation_quaternion.copy(), pb.scale.copy()) for pb in arm.pose.bones}
    new = bpy.data.actions.new(name)
    new.use_fake_user = True
    _reset(arm)
    arm.animation_data.action = new
    for f in (0, frames):
        for pb in arm.pose.bones:
            pb.location, pb.rotation_quaternion, pb.scale = pose[pb.name]
            for path in ("location", "rotation_quaternion", "scale"):
                pb.keyframe_insert(path, frame=f, group=pb.name)
    return new


def sway(arm, act, parts, cycles=1, fwd=None):
    """Turns bones in `act` on top of its keys: parts[name] = (lean, wave, lag, side) in degrees and radians. Each bone
    leans by `lean` about `lean_axis`, swings by `wave` about it with a phase lag of `lag`, and sways by `side` about
    the up of the world with the same phase; `cycles` waves a clip, so it loops. `fwd` as in `lean_axis`."""
    names = list(parts)
    base, f0, f1 = sample(arm, act, names)
    tip, up = lean_axis(arm, fwd), up_in_armature(arm)

    def delta(name, t, f):
        lean, wave, lag, side = parts[name]
        s = math.sin(2 * math.pi * cycles * t - lag)
        return turn(bone_axis(arm, name, tip), lean + wave * s) @ turn(bone_axis(arm, name, up), side * s)

    rekey(arm, act, base, names, delta)


def _curve(keys, t):
    """The value at `t` of keys [(t, value), …], eased between them (smoothstep) and held before the first and
    after the last."""
    if t <= keys[0][0]:
        return keys[0][1]
    for (t0, v0), (t1, v1) in zip(keys, keys[1:]):
        if t <= t1:
            k = (t - t0) / max(1e-6, t1 - t0)
            k = k * k * (3 - 2 * k)
            return v0 + (v1 - v0) * k
    return keys[-1][1]


def posed(arm, src, name, frames, bones, root=None, fwd=None, root_fwd=None):
    """A new clip `name` from the first pose of `src` (see `still`), shaped by key poses. bones[name] = {"lean": keys,
    "side": keys, "roll": keys}, each keys [(t, degrees), …]: a lean about `lean_axis`, a turn about the up of the
    world, a roll about the line the model looks along; a key that is a direction of the armature (a tuple) turns about
    it. root = {"ahead": keys, "up": keys} moves the bone at the root,
    in units of the model. A clip that should start and end at rest gives 0 at t 0 and 1. `fwd` as in `lean_axis`;
    `root_fwd` where the root moves ahead, if not along `fwd` (a model turned by `face`: its root moves along -y)."""
    act = still(arm, src, name, frames)
    tip, up = lean_axis(arm, fwd), up_in_armature(arm)
    ahead = forward(arm) if fwd is None else world_dir(arm, fwd)
    axes = {"lean": tip, "side": up, "roll": ahead}
    names = list(bones)
    base, f0, f1 = sample(arm, act, names)

    def delta(n, t, f):
        q = Quaternion()
        for key, keys in bones[n].items():
            axis = axes[key] if isinstance(key, str) else Vector(key)
            q = q @ turn(bone_axis(arm, n, axis), _curve(keys, t))
        return q

    rekey(arm, act, base, names, delta)
    if root:
        r = root_bone(arm)
        go = ahead if root_fwd is None else world_dir(arm, root_fwd)
        move(arm, act, r, lambda t: go * _curve(root.get("ahead", [(0, 0.0)]), t) + up * _curve(root.get("up", [(0, 0.0)]), t))
    return act
