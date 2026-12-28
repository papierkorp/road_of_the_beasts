"""The surface of a mesh as a net of points, to cut a body into its limbs and give each its own bones (boilcrab.py,
cinderwasps.py). Where many thin limbs lie close together, the weights by distance of rig.py mix them; here every point
is named first (this leg, that wing) and the names are softened along the surface after. Points in one place (a seam of
the texture) count as one. All places are of the world."""
import heapq
import math

import bmesh
import bpy
from mathutils import Vector

import rig


class Net:
    def __init__(self, mesh, weld=0.0006):
        bm = bmesh.new()
        bm.from_mesh(mesh.data)
        bm.transform(mesh.matrix_world)
        verts = list(bm.verts)
        twin = {v.index: t.index for v, t in bmesh.ops.find_doubles(bm, verts=verts, dist=weld)["targetmap"].items()}

        def last(i):
            while twin.get(i, i) != i:
                i = twin[i]
            return i

        self.one = [last(i) for i in range(len(verts))]          # every point of the mesh → its point of the net
        self.co = {i: verts[i].co.copy() for i in set(self.one)}
        self.ends = {i: {} for i in self.co}
        for e in bm.edges:
            a, b = self.one[e.verts[0].index], self.one[e.verts[1].index]
            if a != b:
                d = (self.co[a] - self.co[b]).length
                self.ends[a][b] = self.ends[b][a] = min(d, self.ends[a].get(b, math.inf))
        bm.free()

    def near(self, place, among=None):
        p = Vector(place)
        return min(among or self.co, key=lambda i: (self.co[i] - p).length)

    def reach(self, starts, among=None):
        """{point: (distance along the surface, start)} from the nearest of `starts`."""
        best = {i: (0.0, i) for i in starts}
        queue = [(0.0, i, i) for i in starts]
        heapq.heapify(queue)
        while queue:
            d, i, s = heapq.heappop(queue)
            if d > best[i][0]:
                continue
            for j, step in self.ends[i].items():
                if (among is None or j in among) and d + step < best.get(j, (math.inf,))[0]:
                    best[j] = (d + step, s)
                    heapq.heappush(queue, (d + step, j, s))
        return best

    def pieces(self, points):
        """The connected pieces of `points`, the largest first."""
        left, out = set(points), []
        while left:
            piece = set(self.reach([next(iter(left))], left))
            left -= piece
            out.append(piece)
        return sorted(out, key=len, reverse=True)

    def chain(self, names, joints, point, power=5.0, soft=0.012):
        """The weights of a point between the segments of a limb; joints has one place more than names."""
        w = [1.0 / (rig.segment_distance(self.co[point], Vector(a), Vector(b)) + soft) ** power
             for a, b in zip(joints, joints[1:])]
        out = {}
        for n, x in zip(names, w):
            out[n] = out.get(n, 0.0) + x / sum(w)
        return out

    def soften(self, weights, rounds=3):
        """Mixes the weights {point: {bone: weight}} of every point with those of its neighbours."""
        for _ in range(rounds):
            new = {}
            for i, w in weights.items():
                near = [weights[j] for j in self.ends[i]]
                mix = {n: 0.5 * x for n, x in w.items()} if near else dict(w)
                for o in near:
                    for n, x in o.items():
                        mix[n] = mix.get(n, 0.0) + 0.5 * x / len(near)
                new[i] = mix
            weights = new
        return weights

    def spread(self, weights):
        """The weights of the net for every point of the mesh, as rig.make_rig takes them."""
        return [weights[i] for i in self.one]


def close_cracks(mesh, dist=0.0012, most=10):
    """Takes away slivers in the air (pieces of fewer than 12 points that touch nothing), brings points on open edges
    that lie closer than `dist` to one place, and fills the holes of at most `most` edges. Seams and normals stay."""
    from mathutils.kdtree import KDTree
    net = Net(mesh, 0.0003)
    alone = set().union(set(), *(p for p in net.pieces(net.co) if len(p) < 12))
    normals_out(mesh)
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    gone = [v for v in bm.verts if net.one[v.index] in alone]
    bmesh.ops.delete(bm, geom=gone, context="VERTS")
    edge = [v for v in bm.verts if any(len(e.link_faces) < 2 for e in v.link_edges)]
    tree = KDTree(len(edge))
    for k, v in enumerate(edge):
        tree.insert(v.co, k)
    tree.balance()
    done, moved = set(), 0
    for k, v in enumerate(edge):
        if k in done:
            continue
        group = [j for _, j, _ in tree.find_range(v.co, dist) if j not in done]
        done.update(group)
        mid = sum((edge[j].co for j in group), Vector()) / len(group)
        for j in group:
            moved += (edge[j].co - mid).length > 1e-6
            edge[j].co = mid
    bm.to_mesh(mesh.data)
    bm.free()
    normals_in(mesh)
    print("cracks: %d points moved, %d points of slivers gone, %d holes filled" % (moved, len(alone), _fill(mesh, most)))


def _fill(mesh, most):
    """A face over every closed ring of open edges; it takes the place in the texture of the faces around it."""
    net = Net(mesh, 0.0003)
    normals_out(mesh)
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    uv, kept = bm.loops.layers.uv.active, bm.loops.layers.float_vector["kept"]
    count = {}
    for f in bm.faces:
        ring = [net.one[l.vert.index] for l in f.loops]
        for k, l in enumerate(f.loops):
            a, b = ring[k], ring[(k + 1) % len(ring)]
            if a != b:
                count.setdefault(frozenset((a, b)), []).append((a, b, l))
    side = {}                                               # point → [(its neighbour on an open edge, a corner there)]
    for sides in count.values():
        if len(sides) == 1:
            a, b, l = sides[0]
            side.setdefault(a, []).append((b, l, -1))
            side.setdefault(b, []).append((a, l.link_loop_next, 1))    # the new face runs against its neighbour
    seen, filled = set(), 0
    for start in list(side):
        ring, at, before, way = [], start, None, 0
        while at not in seen and len(side[at]) == 2 and len(ring) <= most:
            seen.add(at)
            step = side[at][0] if side[at][0][0] != before else side[at][1]
            ring.append(step[1])
            way += step[2]
            at, before = step[0], at
        if at != start or not 3 <= len(ring) <= most:
            continue
        if way < 0:
            ring.reverse()
        corners = [(c.vert.co.copy(), c[uv].uv.copy(), Vector(c[kept])) for c in ring]
        far = max((x[1] - y[1]).length for x in corners for y in corners)
        try:
            f = bm.faces.new([bm.verts.new(c[0]) for c in corners])
        except ValueError:
            continue
        f.smooth, f.material_index = True, 0
        for l, c in zip(f.loops, corners):
            l[uv].uv = c[1] if far < 0.05 else corners[0][1]   # corners on several islands: one colour for all
            l[kept] = c[2]
        filled += 1
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bm.to_mesh(mesh.data)
    bm.free()
    normals_in(mesh)
    return filled


def normals_out(mesh):
    """Keeps the normals of the file as the layer `kept` while the mesh is cut."""
    me = mesh.data
    layer = me.attributes.new("kept", "FLOAT_VECTOR", "CORNER")
    for k, n in enumerate(me.corner_normals):
        layer.data[k].vector = n.vector


def normals_in(mesh):
    me = mesh.data
    normals = [tuple(d.vector) for d in me.attributes["kept"].data]
    me.attributes.remove(me.attributes["kept"])
    me.normals_split_custom_set(normals)


def mirror(mesh, points):
    """Copies the faces whose points are all in `points` (of the mesh) to the other side (x → -x of the mesh)."""
    normals_out(mesh)
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    kept = bm.loops.layers.float_vector["kept"]
    points = set(points)
    faces = [f for f in bm.faces if all(v.index in points for v in f.verts)]
    new = bmesh.ops.duplicate(bm, geom=faces)["geom"]
    faces = [g for g in new if isinstance(g, bmesh.types.BMFace)]
    for v in (g for g in new if isinstance(g, bmesh.types.BMVert)):
        v.co.x = -v.co.x
    for f in faces:
        for l in f.loops:
            n = l[kept]
            l[kept] = (-n.x, n.y, n.z)
    bmesh.ops.reverse_faces(bm, faces=faces)
    bm.to_mesh(mesh.data)
    bm.free()
    normals_in(mesh)
    return len(faces)


def paint(mesh):
    """For a look at the parts: every point in the colour of its strongest bone (a colour attribute `parts`)."""
    import colorsys
    names = [g.name for g in mesh.vertex_groups]
    layer = mesh.data.color_attributes.new("parts", "FLOAT_COLOR", "POINT")
    for v in mesh.data.vertices:
        total = [0.0, 0.0, 0.0]
        for g in v.groups:
            c = colorsys.hsv_to_rgb((g.group * 0.381966) % 1.0, 0.85, 1.0)
            total = [t + g.weight * x for t, x in zip(total, c)]
        layer.data[v.index].color = (*total, 1.0)
    mesh.data.color_attributes.active_color = layer
    print("parts:", names)


def plain(mesh):
    """The material as the game uses it: colour and normals, no map of metal and roughness; the pictures are named
    `basecolor` and `normal` (Godot lays them beside the model as <species>_basecolor …)."""
    for slot in mesh.material_slots:
        tree = slot.material.node_tree
        node = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
        for name, value in (("Metallic", 0.0), ("Roughness", 0.9)):
            for link in list(node.inputs[name].links):
                tree.links.remove(link)
            node.inputs[name].default_value = value
        for name, word in (("Base Color", "basecolor"), ("Normal", "normal")):
            if not node.inputs[name].links:        # a file with a colour picture only
                continue
            at = node.inputs[name].links[0].from_node
            while at.type != "TEX_IMAGE":
                at = next(i for i in at.inputs if i.links and i.type == "RGBA").links[0].from_node
            at.image.name = word
