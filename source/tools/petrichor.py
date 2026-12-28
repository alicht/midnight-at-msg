"""2016 "Petrichor" cast and midnight inflatables (docs/GAGS.md #10).  python petrichor.py unused MODELS_DIR
Reuses the figure builder in people.py: loads its functions and constants without rebuilding the crowd."""
import ast, os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'people.py')).read(); T0 = ast.parse(src)
T0.body = [n for n in T0.body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef, ast.Assign))]; import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); exec(compile(T0, 'people.py', 'exec'))
YL = (.93, .80, .05)
performer('coat', K, K, 9, K, (K, .10), K, 'alpine', K, (.46, .235, 0), K)                                  # overcoat; shirt, tie and face cloth are painted in dancer.gdshader
performer('sunny0', YL, YL, 9, YL, (YL, .06), (.10, .06, .04)); performer('sunny1', YL, (.70, .46, .34), 0, (.70, .46, .34), (YL, .06), (.30, .10, .05), None, None, (.62, .26, .015), YL, 1, skin=(.70, .46, .34))
def toy(name, f, dark, light, h, tris):
    G = np.stack(np.meshgrid(*[np.arange(a, b, h) for a, b in ((-.34, .34), (-.70, .70), (-.05, 1.10))], indexing='ij'), -1); v, fc, *_ = marching_cubes(f(G).astype(np.float32), 0, spacing=(h,)*3); v = v+[-.34, -.70, -.05]
    if np.einsum('ij,ij->i', v[fc[:, 0]], np.cross(v[fc[:, 1]], v[fc[:, 2]])).sum() < 0: fc = fc[:, ::-1]
    me = bpy.data.meshes.new('t'); me.from_pydata(v.tolist(), [], fc.tolist()); ob = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(ob); m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = tris/len(fc); e = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(ob)
    v = np.array([q.co for q in e.vertices])-[0, 0, .5]; e.calc_loop_triangles(); F = np.array([t.vertices for t in e.loop_triangles]); C = np.ones((len(v), 3)); w = v+[0, 0, .5]; C[dark(w)] = (.03, .025, .025); C[light(w)] = (.95, .93, .90); mesh(name, v, F, C, np.zeros((len(v), 2)), np.zeros((len(v), 2)))
legs = lambda p, r: np.minimum.reduce([smin(cap(p, (sx*.10, y, .46), (sx*.13, y+.02, .12), r*1.15, r), ell(p, (sx*.13, y+.05, .07), (r*.95, r*1.45, r)), .04) for sx in (-1, 1) for y in (-.32, .26)])
def dog(p):
    d = smin(smin(cap(p, (0, -.34, .55), (0, .28, .58), .165, .185), legs(p, .070), .05), cap(p, (0, .30, .62), (0, .44, .86), .115, .10), .06); d = smin(d, smin(ell(p, (0, .47, .92), (.125, .15, .12)), cap(p, (0, .52, .89), (0, .66, .86), .075, .058), .03), .03)
    d = smin(d, cap(p, (0, -.46, .60), (0, -.62, .88), .045, .032), .03); return np.minimum(d, np.minimum(*[ell(p-np.array([s*.125, .43, .90]), (0, 0, 0), (.032, .065, .125)) for s in (-1, 1)]))
def cat(p):
    d = smin(smin(cap(p, (0, -.32, .52), (0, .26, .54), .15, .15), legs(p, .058), .05), ell(p, (0, .42, .78), (.165, .145, .145)), .07); d = smin(d, ell(p, (0, .55, .74), (.06, .04, .045)), .02)
    e = np.minimum(*[cap(p, (s*.095, .41, .88), (s*.125, .40, 1.01), .055, .008) for s in (-1, 1)]); d = smin(d, e, .02); t = np.minimum(cap(p, (0, -.44, .55), (0, -.60, .72), .038, .036), smin(cap(p, (0, -.60, .72), (0, -.58, .92), .036, .034), cap(p, (0, -.58, .92), (0, -.50, 1.0), .034, .028), .02)); return smin(d, t, .02)
eye = lambda w, x, y, z, r: np.minimum(np.linalg.norm(w-[x, y, z], axis=1), np.linalg.norm(w-[-x, y, z], axis=1)) < r
toy('dog', dog, lambda w: eye(w, .065, .59, .955, .030) | (np.linalg.norm(w-[0, .715, .875], axis=1) < .038) | ((abs(w[:, 1]-.36+(w[:, 2]-.72)*.5) < .016) & (w[:, 2] > .62) & (w[:, 2] < .90) & (abs(w[:, 0]) < .13)), lambda w: w[:, 2] < .05, .0125, 900)
toy('cat', cat, lambda w: eye(w, .068, .545, .815, .028) | (np.linalg.norm(w-[0, .592, .765], axis=1) < .022), lambda w: (w[:, 2] < .10) | ((w[:, 1] > .52) & (w[:, 2] < .76)), .0125, 900)
bpy.ops.export_scene.gltf(filepath=OUT+'/petrichor.glb', export_materials='NONE', export_vertex_color='ACTIVE'); print('ok', [(o.name, len(o.data.polygons)) for o in bpy.data.objects])
