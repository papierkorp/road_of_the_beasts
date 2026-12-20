"""reedtoad: a toad that strikes with its tongue. The tongue is a mesh of its own on two bones, `tongue_1` on the head
and `tongue_2` at its tip; at rest it is drawn in to a speck inside the mouth (SHRUNK of its length), and the clip
Attack scales `tongue_1` up so that it shoots out, droops, curls and snaps back. Every other clip keeps it drawn in.
Its import has no LODs (`reedtoad.glb.import`): Godot picks them by the mesh at rest, and for the speck it took the
coarsest, which lost half the tongue.
Attack is the style of attacks.py with the tongue on top. The input is the file as received (7854b5c).
blender -b --python tools/blender/reedtoad.py -- <original.glb> <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bmesh
import bpy
from mathutils import Vector

import attacks
import motion

BASE = Vector((-0.33, 0.0, 0.455))   # where the tongue grows from, in the world of the file: inside the mouth
LENGTH = 0.72                        # out, from BASE; the mouth is about 0.1 ahead of BASE
SPLIT = 0.5                          # share of the length on tongue_1
SHRUNK = 0.02                        # its size drawn in
COLOR = (0.78, 0.3, 0.36, 1.0)
# radius along the tongue (0 at BASE, 1 at the tip); the tip is a flat sticky pad
PROFILE = [(0.0, 0.06), (0.25, 0.045), (0.78, 0.04), (0.84, 0.07), (0.89, 0.085), (0.94, 0.08), (0.97, 0.066), (0.99, 0.042), (1.0, 0.0)]
FLAT = 0.75                          # height of the tongue to its width
# Attack: how far it is out (0 … 1) and how its tip droops (+) and curls up (-), in degrees
OUT = [(0.0, 0.0), (0.22, 0.0), (0.34, 1.0), (0.44, 1.0), (0.6, 0.0), (1.0, 0.0)]
DROOP = [(0.0, 0.0), (0.3, -10.0), (0.38, 12.0), (0.48, 6.0), (0.58, -25.0), (0.66, 0.0), (1.0, 0.0)]

src, dst = motion.args()
arm = motion.load(src)
fwd = motion.looks(arm)
body = next(o for o in bpy.data.objects if o.type == "MESH" and o.parent == arm)
ahead = Vector(fwd)                  # the way it looks, in the world of the file


def radius(s):
    for (s0, r0), (s1, r1) in zip(PROFILE, PROFILE[1:]):
        if s <= s1:
            return r0 + (r1 - r0) * (s - s0) / (s1 - s0)
    return 0.0


def drawn_in(p):
    """A point of the tongue out at full length, as it lies drawn in."""
    return BASE + (p - BASE) * SHRUNK


# the bones, drawn in like the mesh
to_arm = arm.matrix_world.inverted()
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")
eb = arm.data.edit_bones
up = (to_arm.to_3x3() @ Vector((0, 0, 1))).normalized()
t1 = eb.new("tongue_1")
t1.head = to_arm @ BASE
t1.tail = to_arm @ drawn_in(BASE + ahead * LENGTH * SPLIT)
t1.align_roll(up)
t1.parent = eb["head"]
t2 = eb.new("tongue_2")
t2.head = t1.tail
t2.tail = to_arm @ drawn_in(BASE + ahead * LENGTH)
t2.align_roll(up)
t2.parent = t1
t2.use_connect = True
bpy.ops.object.mode_set(mode="OBJECT")

# the mesh: rings along the tongue, out at full length, then drawn in
side = ahead.cross(Vector((0, 0, 1))).normalized()
RINGS, AROUND = 40, 14
bm = bmesh.new()
rings = []
for i in range(RINGS + 1):
    s = i / RINGS
    r = radius(s)
    centre = BASE + ahead * LENGTH * s
    rings.append([bm.verts.new(drawn_in(centre + side * (r * math.cos(a)) + Vector((0, 0, r * FLAT * math.sin(a)))))
                  for a in (2 * math.pi * k / AROUND for k in range(AROUND))])
for a, b in zip(rings, rings[1:]):
    for k in range(AROUND):
        bm.faces.new((a[k], a[(k + 1) % AROUND], b[(k + 1) % AROUND], b[k]))
bm.faces.new(list(reversed(rings[0])))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.verts.index_update()
rings = [[v.index for v in ring] for ring in rings]
mesh = bpy.data.meshes.new("tongue")
bm.to_mesh(mesh)
bm.free()
for p in mesh.polygons:
    p.use_smooth = True
tongue = bpy.data.objects.new("tongue", mesh)
body.users_collection[0].objects.link(tongue)

# one colour, as a texture: the game lights a model by the brightness of its texture
img = bpy.data.images.new("tongue", 4, 4)
img.pixels = list(COLOR) * 16
img.pack()
mat = bpy.data.materials.new("tongue")
mat.use_nodes = True
nodes = mat.node_tree.nodes
tex = nodes.new("ShaderNodeTexImage")
tex.image = img
bsdf = nodes["Principled BSDF"]
mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
bsdf.inputs["Roughness"].default_value = 0.35
mesh.materials.append(mat)

# skinned to the two bones, blended about the split
tongue.parent = arm
tongue.matrix_parent_inverse = arm.matrix_world.inverted()
mod = tongue.modifiers.new("Armature", "ARMATURE")
mod.object = arm
g1, g2 = tongue.vertex_groups.new(name="tongue_1"), tongue.vertex_groups.new(name="tongue_2")
for i, ring in enumerate(rings):
    w = min(1.0, max(0.0, (i / RINGS - SPLIT + 0.15) / 0.3))
    if w < 1.0:
        g1.add(ring, 1.0 - w, "REPLACE")
    if w > 0.0:
        g2.add(ring, w, "REPLACE")

# every clip holds it drawn in
for act in list(bpy.data.actions):
    motion._reset(arm)
    arm.animation_data.action = act
    for f in (int(act.frame_range[0]), int(act.frame_range[1])):
        for n in ("tongue_1", "tongue_2"):
            pb = arm.pose.bones[n]
            pb.scale = (1, 1, 1)
            pb.rotation_quaternion = (1, 0, 0, 0)
            pb.location = (0, 0, 0)
            for path in ("location", "rotation_quaternion", "scale"):
                pb.keyframe_insert(path, frame=f, group=n)

attacks.make(arm, "reedtoad")
act = bpy.data.actions["Attack"]
arm.animation_data.action = act
for fc in list(act.fcurves):
    if fc.data_path == 'pose.bones["tongue_1"].scale':
        act.fcurves.remove(fc)
f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
pb = arm.pose.bones["tongue_1"]
for f in range(f0, f1 + 1):
    s = 1.0 + (1.0 / SHRUNK - 1.0) * motion._curve(OUT, (f - f0) / (f1 - f0))
    pb.scale = (s, s, s)
    pb.keyframe_insert("scale", frame=f, group="tongue_1")
base, f0, f1 = motion.sample(arm, act, ["tongue_2"])
tip = motion.lean_axis(arm, fwd)
motion.rekey(arm, act, base, ["tongue_2"],
             lambda n, t, f: motion.turn(motion.bone_axis(arm, n, tip), motion._curve(DROOP, t)))
motion.save(dst)
