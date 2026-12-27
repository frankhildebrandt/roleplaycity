"""Cut only the studio copy of the imported model. Keep the game GLB intact."""

import bmesh
import bpy


def components(bm):
    """Keep the end faces with their respective walls when selecting a cut height."""
    seen = set()
    for face in bm.faces:
        if face in seen:
            continue
        pending, part = [face], []
        while pending:
            current = pending.pop()
            if current in seen:
                continue
            seen.add(current)
            part.append(current)
            for edge in current.edges:
                pending.extend(edge.link_faces)
        yield part


def cut_shell(mesh, wing=False):
    """Lower the near walls and the seam so the route through both shells stays visible."""
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=.00001)
    levels = (2.987 if wing else 3.15, .601)
    for height in levels:
        bmesh.ops.bisect_plane(bm, geom=[*bm.verts, *bm.edges, *bm.faces],
                               plane_co=(0, 0, height), plane_no=(0, 0, 1), dist=.00001)
    remove = []
    for part in components(bm):
        vertices = {v for face in part for v in face.verts}
        near = max(v.co.y for v in vertices) < .45 or min(v.co.x for v in vertices) > (5.1 if wing else 5.4)
        if not wing and min(v.co.y for v in vertices) > 9.6:
            near = True
        height = levels[1] if near else levels[0]
        remove.extend(f for f in part if f.calc_center_median().z > height)
    bmesh.ops.delete(bm, geom=remove, context="FACES")
    cap = bpy.data.materials.new("Wall sections")
    cap.diffuse_color = (.035, .123, .16, 1)
    mesh.materials.append(cap)
    for height in levels:
        boundary = [edge for edge in bm.edges if edge.is_boundary and
                    all(abs(v.co.z - height) < .00002 for v in edge.verts)]
        caps = bmesh.ops.holes_fill(bm, edges=boundary)["faces"]
        for index, face in enumerate(caps):
            face.material_index = len(mesh.materials) - 1
            for vertex in face.verts:
                vertex.co.z += index * .00005
    assert max(v.co.z for v in bm.verts) < 3.151, "The roof was not removed"
    bm.to_mesh(mesh)
    bm.free()
