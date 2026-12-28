"""Paints cloud-scroll marks onto the back of a model in its texture (no new geometry): Tripo copies the marks of the
flank only where its picture shows them, so the haunches and the spine of a model made from a three-quarter picture
stay plain. The pattern is drawn in the world, on the points whose surface looks to the side (the haunch) or up (the
spine), and written into the base colour at their uv by a rasteriser over the triangles (numpy).
`paint(mesh, motifs, spine)`: see gloomstalker.py. Colours are muted on purpose, as those of the flank."""
import math

import bpy
import numpy as np

JADE = np.array([0.06, 0.36, 0.29])
CINNABAR = np.array([0.50, 0.10, 0.08])
GOLD = np.array([0.72, 0.56, 0.22])


def smooth(d, w):
    """1 inside a line of half-width w, falling to 0 over its edge."""
    return np.clip((w * 1.35 - d) / (w * 0.7), 0.0, 1.0)


def scroll(a, b, cx, cy, radius, turn, flip):
    """A cloud scroll round (cx, cy): one spiral arm of 1.15 turns that tapers to its end, a gold dot in the eye of it
    and a thinner red arm beside it. Returns the masks (jade, red, gold)."""
    da, db = (a - cx) * flip, b - cy
    r = np.hypot(da, db)
    th = np.arctan2(db, da)
    jade = np.zeros(r.shape)
    red = np.zeros(r.shape)
    full = 2.3 * math.pi
    for k in range(-1, 3):
        t = th + 2 * math.pi * k
        ok = (t >= 0) & (t <= full)
        rc = radius * (1.0 - 0.8 * t / full)
        width = radius * 0.12 * (1.0 - 0.75 * t / full)
        d = np.abs(r - rc)
        jade = np.where(ok, np.maximum(jade, smooth(d, np.maximum(width, 1e-4))), jade)
        red = np.where(ok, np.maximum(red, smooth(np.abs(d - width * 1.7), np.maximum(width * 0.55, 1e-4))), red)
    red = red * (1.0 - jade)
    gold = smooth(np.hypot(da - radius * 0.1, db), radius * 0.1)
    return jade, red, gold


def ribbon(a, b, points, width):
    """A thick line through `points` [(a, b)]: the mask of a stroke."""
    best = np.full(a.shape, 9.0)
    for (a0, b0), (a1, b1) in zip(points, points[1:]):
        ab = np.array([a1 - a0, b1 - b0])
        t = np.clip(((a - a0) * ab[0] + (b - b0) * ab[1]) / (ab @ ab), 0.0, 1.0)
        best = np.minimum(best, np.hypot(a - (a0 + ab[0] * t), b - (b0 + ab[1] * t)))
    return smooth(best, width)


def side_pattern(a, b, motifs):
    """`motifs`: [(cy, cz, radius, flip)] drawn as scrolls, joined by a ribbon along the flank."""
    jade = np.zeros(a.shape)
    red = np.zeros(a.shape)
    gold = np.zeros(a.shape)
    for cy, cz, radius, flip in motifs:
        j, r, g = scroll(a, b, cy, cz, radius, 1, flip)
        jade, red, gold = np.maximum(jade, j), np.maximum(red, r), np.maximum(gold, g)
    pts = [(m[0], m[1]) for m in motifs]
    line = ribbon(a, b, pts, 0.0035) * 0.7
    jade = np.maximum(jade, line)
    return jade, red, gold


def spine_pattern(y, d, y0, y1, period):
    """A row of diamonds along the spine; `d` the distance across it."""
    ph = ((y - y0) % period) / period - 0.5
    diamond = np.abs(ph) * period / 0.022 + np.abs(d) / 0.011
    ok = (y >= y0) & (y <= y1)
    jade = np.where(ok, np.clip((1.0 - diamond) * 5.0, 0, 1), 0.0)
    gold = np.where(ok, np.clip((0.35 - diamond) * 6.0, 0, 1), 0.0)
    line = np.where(ok, smooth(np.abs(d), 0.0035), 0.0)
    return np.maximum(jade, line * 0.8), np.zeros(y.shape), gold


def paint(mesh, centre_x, haunch, spine, y_limit):
    """`centre_x(y)`: the x of the spine at y. `haunch`: {"left": motifs, "right": motifs} with (y, z, radius, flip) in
    the world; `spine`: (y0, y1, period). `y_limit`: the marks on the sides stop at this y (the tail begins)."""
    me = mesh.data
    node = next(n for m in me.materials for n in m.node_tree.nodes if n.type == "TEX_IMAGE")
    img = node.image
    w, h = img.size
    px = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)
    uv = me.uv_layers.active.data
    mw = mesh.matrix_world
    me.calc_loop_triangles()
    world = [mw @ v.co for v in me.vertices]
    nrm = [(mw.to_3x3() @ v.normal).normalized() for v in me.vertices]
    painted = 0
    for tri in me.loop_triangles:
        idx = tri.vertices
        P = np.array([[world[i].x, world[i].y, world[i].z] for i in idx])
        N = np.array([[nrm[i].x, nrm[i].y, nrm[i].z] for i in idx])
        cy, cz = P[:, 1].mean(), P[:, 2].mean()
        if not (-0.2 < cy < y_limit + 0.02) or cz < 0.25:
            continue
        T = np.array([[uv[l].uv[0] * w, uv[l].uv[1] * h] for l in tri.loops])
        x0, x1 = int(max(0, math.floor(T[:, 0].min()))), int(min(w - 1, math.ceil(T[:, 0].max())))
        y0, y1 = int(max(0, math.floor(T[:, 1].min()))), int(min(h - 1, math.ceil(T[:, 1].max())))
        if x1 < x0 or y1 < y0:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        d = (T[1, 1] - T[2, 1]) * (T[0, 0] - T[2, 0]) + (T[2, 0] - T[1, 0]) * (T[0, 1] - T[2, 1])
        if abs(d) < 1e-9:
            continue
        l0 = ((T[1, 1] - T[2, 1]) * (gx - T[2, 0]) + (T[2, 0] - T[1, 0]) * (gy - T[2, 1])) / d
        l1 = ((T[2, 1] - T[0, 1]) * (gx - T[2, 0]) + (T[0, 0] - T[2, 0]) * (gy - T[2, 1])) / d
        l2 = 1.0 - l0 - l1
        inside = (l0 >= -0.02) & (l1 >= -0.02) & (l2 >= -0.02)
        if not inside.any():
            continue
        X = l0 * P[0, 0] + l1 * P[1, 0] + l2 * P[2, 0]
        Y = l0 * P[0, 1] + l1 * P[1, 1] + l2 * P[2, 1]
        Z = l0 * P[0, 2] + l1 * P[1, 2] + l2 * P[2, 2]
        NX = l0 * N[0, 0] + l1 * N[1, 0] + l2 * N[2, 0]
        NZ = l0 * N[0, 2] + l1 * N[1, 2] + l2 * N[2, 2]
        jade = np.zeros(X.shape)
        red = np.zeros(X.shape)
        gold = np.zeros(X.shape)
        cx = centre_x(Y)
        for name, sign in (("left", 1.0), ("right", -1.0)):
            on_side = (NX * sign > 0.1) & (Y < y_limit) & ((X - cx) * sign > 0.0)
            if on_side.any():
                j, r, g = side_pattern(Y, Z, haunch[name])
                jade, red, gold = (np.where(on_side, np.maximum(jade, j), jade), np.where(on_side, np.maximum(red, r), red),
                                   np.where(on_side, np.maximum(gold, g), gold))
        on_top = (NZ > 0.3) & (Z > 0.45)
        if on_top.any():
            j, r, g = spine_pattern(Y, X - cx, spine[0], spine[1], spine[2])
            jade, red, gold = (np.where(on_top, np.maximum(jade, j), jade), np.where(on_top, np.maximum(red, r), red),
                               np.where(on_top, np.maximum(gold, g), gold))
        a = np.clip(np.maximum(np.maximum(jade, red), gold) * 0.9, 0, 1) * inside
        if not (a > 0).any():
            continue
        colour = (red[..., None] * CINNABAR + jade[..., None] * JADE * (1 - 0 * red[..., None]))
        colour = np.where((gold > 0.5)[..., None], GOLD, np.where((jade > 0.3)[..., None], JADE, CINNABAR))
        region = px[y0:y1 + 1, x0:x1 + 1, :3]
        px[y0:y1 + 1, x0:x1 + 1, :3] = region * (1 - a[..., None]) + colour * a[..., None]
        painted += int((a > 0.05).sum())
    img.pixels.foreach_set(px.reshape(-1))
    img.update()
    img.pack()
    return painted
