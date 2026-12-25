"""Prints the rig and the clips of a .glb as Blender reads it.
blender -b --python raw/blender/inspect_glb.py -- godot/look/figures/monsters/nightcoil.glb"""
import sys
import bpy

path = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=path)
print("fps", bpy.context.scene.render.fps)
for ob in bpy.data.objects:
    print("OBJ", ob.type, ob.name, tuple(round(v, 3) for v in ob.location), tuple(round(v, 3) for v in ob.dimensions))
for act in bpy.data.actions:
    print("ACT", act.name, tuple(act.frame_range), len(act.fcurves))
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
for b in list(arm.data.bones)[:6]:
    print("BONE", b.name, b.parent.name if b.parent else None, [round(v, 2) for v in b.head_local], [round(v, 2) for v in b.tail_local])
