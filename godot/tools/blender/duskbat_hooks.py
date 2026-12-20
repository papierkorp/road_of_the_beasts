"""duskbat: cuts the black cuffs off the tops of the wings. Each is the end of the forearm (weighted to `forearm`, above
z = 0.83 in the rest pose) with a few loose pieces behind it; they stand above the membrane and read as parts that hang.
The rest of the mesh, the head and the ears are unchanged.
blender -b --python tools/blender/duskbat_hooks.py -- <in.glb> <out.glb>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bmesh
import bpy
import motion

CUT = 0.83

src, dst = motion.args()
arm = motion.load(src)
ob = next(o for o in bpy.data.objects if o.type == "MESH" and o.parent == arm)
bm = bmesh.new()
bm.from_mesh(ob.data)
deform = bm.verts.layers.deform.active
names = [g.name for g in ob.vertex_groups]
cuff = []
for v in bm.verts:
    if v[deform]:
        main = max(v[deform].items(), key=lambda kv: kv[1])[0]
        if names[main].startswith("forearm") and v.co.z > CUT:
            cuff.append(v)
bmesh.ops.delete(bm, geom=cuff, context="VERTS")
bm.verts.ensure_lookup_table()
seen, loose = set(), []
for v in bm.verts:                               # what the cut leaves as loose pieces at the top
    if v.index in seen:
        continue
    stack, comp = [v], []
    seen.add(v.index)
    while stack:
        a = stack.pop()
        comp.append(a)
        for e in a.link_edges:
            b = e.other_vert(a)
            if b.index not in seen:
                seen.add(b.index)
                stack.append(b)
    zs = [p.co.z for p in comp]
    ys = [abs(p.co.y) for p in comp]
    if len(comp) < 300 and min(zs) > 0.78 and 0.08 < min(ys) and max(ys) < 0.22:
        loose += comp
print("CUFFS removed", len(cuff), "points and", len(loose), "loose ones")
bmesh.ops.delete(bm, geom=loose, context="VERTS")
bm.to_mesh(ob.data)
bm.free()
motion.save(dst)
