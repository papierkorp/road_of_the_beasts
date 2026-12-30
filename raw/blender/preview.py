"""Renders frames of a clip of a .glb from above or from the side, to look at a motion without the game.
blender -b --python raw/blender/preview.py -- <in.glb> <clip> <out_prefix> [top|side] [frames]"""
import math
import sys

import bpy
from mathutils import Vector

a = sys.argv[sys.argv.index("--") + 1:]
path, clip, prefix = a[0], a[1], a[2]
view = a[3] if len(a) > 3 else "top"
count = int(a[4]) if len(a) > 4 else 4
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=path)
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
arm.animation_data_create()
act = bpy.data.actions[clip]
arm.animation_data.action = act
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "TEXTURE"
sc.render.resolution_x = 500
sc.render.resolution_y = 500
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
cam.data.type = "ORTHO"
cam.data.ortho_scale = float(__import__("os").environ.get("ORTHO", "1.8"))
sc.camera = cam
if view == "-x":
    cam.location = (-5, 0, float(__import__("os").environ.get("CZ", "0.5")))
    cam.rotation_euler = (math.radians(90), 0, math.radians(-90))
elif view == "x":
    cam.location = (5, 0, float(__import__("os").environ.get("CZ", "0.5")))
    cam.rotation_euler = (math.radians(90), 0, math.radians(90))
elif view == "top":
    cam.location = (0, 0, 5)
    cam.rotation_euler = (0, 0, 0)
else:
    cam.location = (0, -5, float(__import__("os").environ.get("CZ", "0.5")))
    cam.rotation_euler = (math.radians(90), 0, 0)
f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
for i in range(count):
    sc.frame_set(f0 + (f1 - f0) * i // count)
    sc.render.filepath = "%s_%d.png" % (prefix, i)
    bpy.ops.render.render(write_still=True)
