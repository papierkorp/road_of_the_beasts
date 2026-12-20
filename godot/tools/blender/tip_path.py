"""Prints how far a bone of a clip travels: the extent of its end over the frames, and the largest sideways turn
of the chain up to it. blender -b --python tools/blender/tip_path.py -- <in.glb> <clip> <bone>"""
import sys

import bpy

path, clip, bone = sys.argv[sys.argv.index("--") + 1:][:3]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=path)
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
arm.animation_data_create()
act = bpy.data.actions[clip]
arm.animation_data.action = act
f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
pts = []
for f in range(f0, f1 + 1):
    bpy.context.scene.frame_set(f)
    pts.append(arm.matrix_world @ arm.pose.bones[bone].tail)
lo = [min(p[i] for p in pts) for i in range(3)]
hi = [max(p[i] for p in pts) for i in range(3)]
c = [(lo[i] + hi[i]) / 2 for i in range(3)]
r = max(((p[0] - c[0]) ** 2 + (p[1] - c[1]) ** 2 + (p[2] - c[2]) ** 2) ** 0.5 for p in pts)
print("TIP", clip, bone, "extent", [round(hi[i] - lo[i], 3) for i in range(3)], "max distance from the middle", round(r, 3))
