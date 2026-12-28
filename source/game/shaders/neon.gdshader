shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
uniform vec3 neon = vec3(0.3, 0.6, 1.0); uniform float power = 0.0;
varying vec3 wp; varying vec3 wn; varying float ln;
// Rhombus beams: dark cladding with a light line down both edges of every face. UV.x across, UV.y along.
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ln = length(MODEL_MATRIX[0].xyz); wn = normalize(MODEL_MATRIX[0].xyz * NORMAL.x / ln + normalize(MODEL_MATRIX[1].xyz) * NORMAL.y + normalize(MODEL_MATRIX[2].xyz) * NORMAL.z); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() {
	vec3 n = normalize(wn), d = CAMERA_POSITION_WORLD - wp; float dist = length(d); if (dot(n, d) < 0.0) n = -n; float e = min(UV.x, 1.0 - UV.x) * 0.42, pw = max(fwidth(UV.x) * 0.42 * 0.8, 0.0001);
	float w = max(0.011, pw), line = 1.0 - smoothstep(w, w + pw, abs(e - 0.035)), halo = exp(-abs(e - 0.035) * 22.0); vec3 o = vec3(0.055) * arena_light(wp, n, TIME) * (1.0 - 0.35 * step(0.985, fract(UV.y * ln / 1.22)));
	o += (mix(neon, vec3(1.0), 0.10) * line * 0.95 + neon * halo * 0.22) * power; ALBEDO = haze(o, dist * 0.4, wp);
}
