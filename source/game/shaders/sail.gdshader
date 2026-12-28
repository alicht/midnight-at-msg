shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; uniform float top_w = 6.7; uniform float foot_w = 8.1; uniform float height = 8.6; uniform float arch = 2.7; uniform float belly = 2.6; uniform float drop = 1.0; uniform float seed = 0.0; uniform float moon = 0.0; uniform float party = 0.0;
varying vec3 wp; varying vec3 wn; varying vec2 st;
// Cloth hangs from the yard, held only by its two lower corners; fans in front keep it bellied away from the audience.
vec3 cloth(vec2 q) {
	float u = q.x * 2.0 - 1.0, v = q.y, t = show_t + seed, g = 0.80 + 0.14 * sin(t * 0.55) + 0.10 * sin(t * 1.27 + 1.0); float fr = 1.0 - u * u;
	float w = mix(top_w, foot_w, pow(v, 1.6)) - 0.55 * sin(v * 3.1416); float y = -(v * height - arch * fr * v * v); float z = -belly * g * pow(sin(3.1416 * pow(v, 0.75) * 0.80), 1.0) * (0.35 + 0.65 * fr);
	z += (0.42 * sin(u * 4.2 + v * 2.2 + sin(t * 0.35) * 1.5) + 0.20 * sin(u * 8.5 - v * 3.5 + t * 0.5)) * sin(v * 3.1416 * 0.85) * g;      // deep wind folds
	float rip = sin(u * 5.0 + v * 3.0 - t * 2.3) * 0.16 + sin(u * 9.0 - v * 6.0 + t * 3.1) * 0.07 + sin(v * 11.0 - t * 4.3 + u * 2.0) * 0.05; z += rip * v * (0.4 + g) * (1.0 - 0.55 * abs(u) * v); y += 0.10 * sin(u * 7.0 - t * 2.0) * v * fr;
	y *= drop; z = z * drop + (1.0 - drop) * 0.35 * sin(v * 60.0) * step(0.05, v); return vec3(u * w, y, z);
}
void vertex() { vec3 p = cloth(UV); float e = 0.012; vec3 n = normalize(cross(cloth(UV + vec2(e, 0.0)) - p, cloth(UV + vec2(0.0, e)) - p)); st = UV; wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * n); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() {
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (n.z < 0.0) n = -n; float back = wp.z > CAMERA_POSITION_WORLD.z ? 1.0 : 0.0; float x = st.x * 2.0 - 1.0;
	float weave = 0.95 + 0.05 * sin(st.x * 900.0) * sin(st.y * 900.0), seam = fract(st.x * 11.0), sm = smoothstep(0.030, 0.012, min(seam, 1.0 - seam)); float stain = 0.5 + 0.25 * sin(st.x * 13.0 + sin(st.y * 9.0) * 2.0 + seed) + 0.25 * sin(st.y * 17.0 - sin(st.x * 7.0) * 2.4);
	vec3 c = mix(vec3(0.74, 0.66, 0.50), vec3(0.90, 0.85, 0.72), stain) * weave * (1.0 - 0.28 * sm); float hem = min(min(st.y, 1.0 - st.y) * 3.0, min(st.x, 1.0 - st.x) * 6.0); c *= mix(0.62, 1.0, smoothstep(0.02, 0.07, hem));
	vec2 r = fract(vec2(st.x * 22.0, st.y * 1.0)) - 0.5; if (abs(st.y - 0.33) < 0.006 || abs(st.y - 0.66) < 0.006) c *= 0.72;   // reef bands
	vec3 A = normalize(vec3(-7.0, 1.5, -10.0) - wp), B = normalize(vec3(7.0, 2.0, -11.0) - wp), D = normalize(vec3(0.0, 17.0, -8.0) - wp); float a = max(dot(n, A), 0.0), b = max(dot(n, B), 0.0), d = max(dot(n, D), 0.0);
	vec3 gold = vec3(1.0, 0.70, 0.34) * (a * 0.75 + b * 0.55) + vec3(1.0, 0.88, 0.66) * d * 0.62 + vec3(0.10, 0.07, 0.04), cold = vec3(0.42, 0.72, 0.70) * d * 0.85 + vec3(0.95, 0.52, 0.42) * (a * 0.35 + b * 0.65) * smoothstep(0.35, 1.0, st.y) + vec3(0.05, 0.08, 0.10);
	vec3 l = mix(gold, cold, moon); l = mix(l, stage_col.rgb * (0.35 + 0.8 * (a + b) * 0.5 + 0.5 * d) * 1.2 + 0.08, party); l *= mix(1.0, 0.62, back);
	l *= 0.45 + 0.75 * pow(clamp(dot(n, normalize(vec3(-0.55, 0.25, 0.80))), 0.0, 1.0), 1.6); c *= 0.80 + 0.30 * sin(x * 7.0 + sin(st.y * 5.0) * 1.8 + seed) * sin(st.y * 4.0 + 0.6); l *= 0.72 + 0.28 * smoothstep(1.15, 0.2, length(vec2(x * 0.9, st.y * 1.5 - 0.75)));
	vec3 o = c * l * 1.22 * min(ship * 5.0, 1.0); o /= 1.0 + 0.35 * max(o.r, max(o.g, o.b)); ALBEDO = haze(o, length(CAMERA_POSITION_WORLD - wp), wp);
}
