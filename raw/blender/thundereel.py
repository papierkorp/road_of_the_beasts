"""thundereel: a long sea serpent with a raised head, a fin crest along its neck and back, one loose coil on the ground
and a tail that runs out from the coil to a thin tip. Its file from Tripo (retopology) is a mesh and a texture only and
is rigged as the cloud serpent is (cloudserpent.py: a chain of bones cut at equal steps of the distance along the
surface from the snout, the clips of its style). What is made here beside it:
- the model looks along +x, so the mesh is turned by -90° about the up to look along -y of the world (+z of the game);
- the snout is the point of the head farthest ahead (the tail tip reaches farther than the head, so the farthest point
  of the model is no snout);
- the cracks and small holes of the mesh are closed (surface.close_cracks);
- the texture came out of the bake of the retopology darker and paler than the full-detail model: `lift_texture`
  raises its middle tones and its colour (`LIFT`: a power of the value, a factor of the saturation), black stays black.
It lies on the ground. The bones carry capital names (`Head`), so the game does not turn it.
blender -b --python raw/blender/thundereel.py -- <mesh.glb> <out.glb>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import attacks
import casts
import cloudserpent
import motion
import rig
import surface

LIFT = (0.7, 1.3)          # the value of every colour to this power (under 1 brightens the middle tones), its distance from grey times this


def turn(mesh):
    """Looks along -y of the world instead of +x."""
    for o in bpy.data.objects:
        o.select_set(False)
    mesh.select_set(True)
    bpy.context.view_layer.objects.active = mesh
    mesh.rotation_mode = "XYZ"        # the importer leaves a quaternion, on which rotation_euler does nothing
    mesh.rotation_euler = (0.0, 0.0, math.radians(-90))
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)


def snout(where):
    """The point of the head farthest ahead: of the points above half the height (the head and the neck; the coil and
    the tail lie low), the one farthest toward -y."""
    return min((i for i, p in enumerate(where) if p.z > 0.5), key=lambda i: where[i].y)


def lift_texture(mesh, power=LIFT[0], colour=LIFT[1]):
    import numpy as np
    image = next(i for i in bpy.data.images if i.name == "basecolor")
    w, h = image.size
    px = np.empty(w * h * 4, dtype=np.float32)
    image.pixels.foreach_get(px)
    px = px.reshape(-1, 4)
    before = px[:, :3].mean()
    rgb = np.clip(px[:, :3], 0.0, 1.0) ** power
    grey = rgb.mean(axis=1, keepdims=True)
    px[:, :3] = np.clip(grey + (rgb - grey) * colour, 0.0, 1.0)
    image.pixels.foreach_set(px.reshape(-1))
    image.update()
    image.pack()
    print("texture: mean %.3f -> %.3f" % (before, px[:, :3].mean()))


if __name__ == "__main__":
    src, dst = motion.args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    turn(mesh)
    surface.close_cracks(mesh, 0.001, 10)
    surface.plain(mesh)      # metal 0, roughness 0.9, no map of them: the game shows a model matt
    lift_texture(mesh)
    bones, weights = cloudserpent.build(mesh, snout)
    arm = rig.make_rig(mesh, bones, weights)
    arm.animation_data_create()
    cloudserpent.build_clips(arm)
    attacks.make(arm, "thundereel")
    casts.make(arm, "thundereel")
    motion.save(dst)
