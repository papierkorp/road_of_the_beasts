"""Checks the clips of a .glb by numbers: the lowest point of the mesh in every clip and the edges that stretch most (a
point bound to the wrong bone shows as a long streak).
blender -b --python raw/blender/strain.py -- <in.glb>"""
import sys

import bpy
import numpy as np

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[sys.argv.index("--") + 1])
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
mesh = max((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
arm.animation_data_create()
edges = np.array([e.vertices[:] for e in mesh.data.edges])
turn = np.array(mesh.matrix_world)
rest = np.array([v.co[:] for v in mesh.data.vertices]) @ turn[:3, :3].T
length = np.linalg.norm(rest[edges[:, 0]] - rest[edges[:, 1]], axis=1)
sc = bpy.context.scene
for act in bpy.data.actions:
    arm.animation_data.action = act
    if act.slots:
        arm.animation_data.action_slot = act.slots[0]
    low, high, worst, where = 9.0, -9.0, 0.0, None
    for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
        sc.frame_set(f)
        ob = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
        co = np.empty(len(ob.data.vertices) * 3)
        ob.data.vertices.foreach_get("co", co)
        m = np.array(ob.matrix_world)
        co = co.reshape(-1, 3) @ m[:3, :3].T + m[:3, 3]
        low, high = min(low, co[:, 2].min()), max(high, co[:, 2].max())
        more = np.linalg.norm(co[edges[:, 0]] - co[edges[:, 1]], axis=1) - length
        k = int(more.argmax())
        if more[k] > worst:
            worst, where = more[k], (f, [round(float(x), 2) for x in rest[edges[k, 0]]], int((more > 0.03).sum()))
    print("CLIP %-7s low %.3f high %.3f  longest stretch %.3f (frame, place, edges over 0.03) %s" % (act.name, low, high, worst, where))
