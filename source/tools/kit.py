"""Shared builder for the later productions: costumed figures (from people.py) plus sculpted and simple solids.
Each show script does:  import kit; from kit import *  ...  save('name')      run: python tools/yXXXX.py - game/models"""
import ast, os, sys
_src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'people.py')).read()
T0 = ast.parse(_src); T0.body = [n for n in T0.body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef, ast.Assign))]; import bpy; bpy.ops.wm.read_factory_settings(use_empty=True)
# only the definitions run, never the crowd build
exec(compile(T0, 'people.py', 'exec'))
def printed(f=None): globals().update(PAINT=f)      # recolours a figure after sculpting (prints, visors)
def detail(tr, fine=1.0): globals().update(TR=tr, FINE=fine)
def extra(f=None): globals().update(EXTRA=f or (lambda p, d: d))           # adds to the torso (backpacks, collars)
def solid(f, lo, hi, h, tris, paint, uv=lambda v: np.zeros((len(v), 2))):  # sculpt from a distance function
    G = np.stack(np.meshgrid(*[np.arange(a, b, h) for a, b in zip(lo, hi)], indexing='ij'), -1); D = np.pad(f(G).astype(np.float32), 1, constant_values=.05); v, fc, *_ = marching_cubes(D, 0, spacing=(h,)*3); v = v+np.array(lo)-h
    if np.einsum('ij,ij->i', v[fc[:, 0]], np.cross(v[fc[:, 1]], v[fc[:, 2]])).sum() < 0: fc = fc[:, ::-1]
    me = bpy.data.meshes.new('t'); me.from_pydata(v.tolist(), [], fc.tolist()); ob = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(ob); m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = min(tris/len(fc), 1); e = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(ob)
    v = np.array([q.co for q in e.vertices]); e.calc_loop_triangles(); F = np.array([t.vertices for t in e.loop_triangles]); return v, F, (paint(v) if callable(paint) else tuple(paint)), uv(v)
def join(name, L, flat=False):
    V, F, C, U, n = [], [], [], [], 0
    for v, f, c, u in L: V.append(v); F.append(np.array(f)+n); C.append(np.broadcast_to(np.array(c, float), (len(v), 3)) if np.ndim(c) == 1 else c); U.append(u); n += len(v)
    V = np.vstack(V); o = mesh(name, V, np.vstack(F), lin(np.vstack(C)), np.vstack(U), np.zeros((len(V), 2)))
    if flat: o.data.polygons.foreach_set('use_smooth', np.zeros(len(o.data.polygons), bool))
    return o
def box(c, s, col, u=(0, 0), rot=None):
    c, s = np.array(c, float), np.array(s, float)/2; v, f = [], []
    for ax in range(3):
        for sg in (-1, 1):
            o = np.zeros(3); o[ax] = sg*s[ax]; a = np.zeros(3); a[(ax+1) % 3] = s[(ax+1) % 3]; b = np.zeros(3); b[(ax+2) % 3] = s[(ax+2) % 3]; n = len(v); v += [o-a-b, o+a-b, o+a+b, o-a+b]; f += [(n, n+1, n+2), (n, n+2, n+3)] if sg > 0 else [(n, n+2, n+1), (n, n+3, n+2)]
    v = np.array(v); v = v@np.array(rot).T if rot is not None else v; return v+c, f, col, np.tile(np.array(u, float), (len(v), 1))
def R(ax, a):
    c, s = math.cos(a), math.sin(a); return np.array({'x': [[1, 0, 0], [0, c, -s], [0, s, c]], 'y': [[c, 0, s], [0, 1, 0], [-s, 0, c]], 'z': [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[ax])
def lathe(c, prof, col, n=20, rot=None, u=(0, 0)):                        # turned shape: profile of (radius, height)
    v = np.array([(r*np.cos(2*np.pi*k/n), r*np.sin(2*np.pi*k/n), z) for r, z in prof for k in range(n)]); f = []
    for i in range(len(prof)-1):
        for k in range(n): a, b = i*n+k, i*n+(k+1) % n; f += [(a, b, b+n), (a, b+n, a+n)]
    v = v@np.array(rot).T if rot is not None else v; return v+np.array(c, float), f, col, np.tile(np.array(u, float), (len(v), 1))
def rod(a, b, r, col, n=8):
    a, b = np.array(a, float), np.array(b, float); d = b-a; l = np.linalg.norm(d); z = d/l; x = np.cross(z, (0, 0, 1) if abs(z[2]) < .9 else (1, 0, 0)); x /= np.linalg.norm(x); return lathe(a, [(0, 0), (r, 0), (r, l), (0, l)], col, n, np.stack([x, np.cross(z, x), z], 1))
def grid(P, col, uv=None):                                                # surface from an (n, m, 3) array of points
    n, m = P.shape[:2]; f = [q for i in range(n-1) for j in range(m-1) for a in [i*m+j] for q in ((a, a+m, a+m+1), (a, a+m+1, a+1))]; return P.reshape(-1, 3), f, col if np.ndim(col) == 1 else np.asarray(col).reshape(-1, 3), np.zeros((n*m, 2)) if uv is None else np.asarray(uv).reshape(-1, 2)
def move(part, d=(0, 0, 0), rot=None, s=1.): v, f, c, u = part; v = np.asarray(v)*s; v = v@np.array(rot).T if rot is not None else v; return v+np.array(d, float), f, c, u
def paint(c): return lambda v: np.tile(np.array(c, float), (len(v), 1))
def save(name): bpy.ops.export_scene.gltf(filepath=OUT+'/'+name+'.glb', export_materials='NONE', export_vertex_color='ACTIVE'); print('saved', name, sum(len(o.data.polygons) for o in bpy.data.objects))
