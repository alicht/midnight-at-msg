"""Turn the render into a photograph: lens bloom, vignette, film-like tone curve, sensor grain.   python film_grade.py IN.exr OUT.png [exposure]"""
import bpy, sys, numpy as np
from scipy import ndimage as ndi
i = bpy.data.images.load(sys.argv[1]); w, h = i.size; a = np.empty(w*h*4, np.float32); i.pixels.foreach_get(a); a = np.nan_to_num(a.reshape(h, w, 4)[..., :3]); ex = float(sys.argv[3]) if len(sys.argv) > 3 else 1.; a = np.maximum(a*ex, 0); k = w/1920; rng = np.random.default_rng(1)
b = np.minimum(a, 60.); g = sum(c*ndi.gaussian_filter(b, (s*k, s*k, 0)) for s, c in ((3, .05), (12, .035), (45, .025), (140, .016))); a = a*.90+g
y, x = np.mgrid[0:h, 0:w]; r = np.hypot((x-w/2)/(w/2), (y-h/2)/(w/2)); a *= (1-.26*np.clip(r, 0, 1.2)**2.4)[..., None]
for c, z in ((0, 1.0007), (2, .9993)): a[..., c] = ndi.affine_transform(a[..., c], [1/z, 1/z], [h/2*(1-1/z), w/2*(1-1/z)], order=1, mode='nearest')
A, B, C, D, E = 2.51, .03, 2.43, .59, .14; M = np.array([[.597, .354, .048], [.076, .908, .013], [.028, .134, .838]]); N = np.array([[1.605, -.531, -.074], [-.102, 1.108, -.006], [-.003, -.073, 1.076]])
v = np.maximum(a@M.T, 0); v = (v*(v+.0245786)-.000090537)/(v*(.983729*v+.4329510)+.238081); v = np.clip(v@N.T, 0, 1); v = np.where(v <= .0031308, v*12.92, 1.055*v**(1/2.4)-.055)
L = v.mean(-1, keepdims=True); n = ndi.gaussian_filter(rng.normal(0, 1, (h, w, 1)), (.6*max(k, .5), .6*max(k, .5), 0)); n /= n.std(); cn = ndi.gaussian_filter(rng.normal(0, 1, (h, w, 3)), (1.1*max(k, .5), 1.1*max(k, .5), 0)); cn /= cn.std(); v = v+(n*.017+cn*.008)*(1.25-L)
from PIL import Image; Image.fromarray((np.clip(v[::-1], 0, 1)*255+.5).astype(np.uint8)).save(sys.argv[2]); print('graded', w, h, 'mean', v.mean().round(3))
