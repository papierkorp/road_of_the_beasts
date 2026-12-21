"""The Razorcrow. Received from Tripo as GLB without a rig. A bird of the shape of the Dustvulture, so it takes that
script's skeleton, clips and export with its own joints and weights, the ways scaled to its smaller body.
blender -b --python tools/blender/razorcrow.py -- <in.glb> <out.glb>"""
import os
import sys

import bpy
import numpy as np

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import dustvulture as bird

V, ramp, split = bird.V, bird.ramp, bird.split
SPOTS = {"hips": (0, -0.01, 0.19), "spine": (0, -0.06, 0.27), "neck": (0, -0.10, 0.355),
         "head": (0, -0.13, 0.41), "tail": (0, 0.05, 0.17)}
ENDS = {"head": (0, -0.25, 0.41), "tail": (0, 0.24, 0.03)}
for s, k in bird.SIDES.items():
    SPOTS.update({"wing_upper." + s: (0.08 * k, -0.08, 0.375), "wing_forearm." + s: (0.175 * k, -0.11, 0.47),
                  "wing_hand." + s: (0.27 * k, -0.12, 0.465), "leg_upper." + s: (0.065 * k, -0.01, 0.16),
                  "leg_lower." + s: (0.08 * k, 0.0, 0.10), "leg_foot." + s: (0.085 * k, -0.04, 0.045)})
    ENDS["wing_hand." + s] = (0.45 * k, -0.13, 0.18)
    ENDS["leg_foot." + s] = (0.095 * k, -0.11, 0.015)

for n, p in SPOTS.items():
    bird.JOINTS[n] = (bird.JOINTS[n][0], V(p))
    bird.HEAD[n] = V(p)
for n in bird.END:
    child = {"hips": "spine", "spine": "neck", "neck": "head"}.get(n)
    for a, b in (("wing_upper", "wing_forearm"), ("wing_forearm", "wing_hand"),
                 ("leg_upper", "leg_lower"), ("leg_lower", "leg_foot")):
        if n.startswith(a + "."):
            child = n.replace(a, b)
    bird.END[n] = V(ENDS[n]) if n in ENDS else bird.HEAD[child]
bird.SCALE = 0.65


def weights_at(p):
    x, y, z = p
    s = "L" if x > 0 else "R"
    ax = abs(x)
    w = {}
    out = 0.045 * (1 - ramp(0.23, 0.33, z))
    wing = ramp(0.072 + out, 0.112 + out, ax) * max(ramp(0.07, 0.10, z), ramp(0.165, 0.19, ax))
    leg = (1 - wing) * (1 - ramp(0.11, 0.165, z)) * (1 - ramp(0.015, 0.05, y)) * ramp(0.012, 0.032, ax)
    tail = (1 - wing) * (1 - leg) * ramp(0.03, 0.08, y) * (1 - ramp(0.22, 0.28, z))
    body = max(0.0, 1 - wing - leg - tail)
    if wing > 0:
        split(wing, ax, (0.18, 0.27), ["wing_upper." + s, "wing_forearm." + s, "wing_hand." + s], 0.028, w)
    if leg > 0:
        split(leg, z, (0.052, 0.10), ["leg_foot." + s, "leg_lower." + s, "leg_upper." + s], 0.012, w)
    if tail > 0:
        w["tail"] = tail
    if body > 0:
        front = 1 - ramp(-0.06, -0.015, y)  # the helm reaches far back
        high = z - 0.45 * max(0.0, ax - 0.06)
        head = ramp(0.365, 0.395, high) * front
        neck = (1 - head) * ramp(0.325, 0.365, high) * front
        w["head"] = body * head
        w["neck"] = body * neck
        split(body * (1 - head - neck), z, (0.235,), ["hips", "spine"], 0.045, w)
    return w


def prepare(mesh):
    """A little lighter in the shadows, and matt."""
    tree = mesh.data.materials[0].node_tree
    shader = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    image = shader.inputs["Base Color"].links[0].from_node.image
    px = np.array(image.pixels[:], dtype=np.float32)
    px.shape = (-1, 4)
    px[:, :3] = np.clip(np.power(px[:, :3], 0.85) * 1.03, 0, 1)
    image.pixels.foreach_set(px.ravel())
    image.pack()
    for name, value in (("Metallic", 0.0), ("Roughness", 0.85)):
        sock = shader.inputs[name]
        for link in list(sock.links):
            tree.links.remove(link)
        sock.default_value = value


def save(path):
    """As motion.save, but the pictures as JPEG: the received ones are PNG and make the file four times as big."""
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_animations=True,
                              export_animation_mode="ACTIONS", export_skins=True, export_force_sampling=True,
                              export_image_format="JPEG", export_jpeg_quality=92)


bird.weights_at = weights_at
bird.motion.save = save
bird.main(prepare)
