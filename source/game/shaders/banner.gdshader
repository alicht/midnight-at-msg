shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
// Cloth banners in the rafters: picked out by the house rig so they stay readable during the show.
uniform sampler2D art : source_color, filter_linear_mipmap_anisotropic; uniform float glow = 0.0;
varying vec3 wp; varying vec3 wn; varying float sway; varying vec3 face;
void vertex() { float k = 1.0 - COLOR.r, s = COLOR.g * 40.0; sway = sin(TIME * 0.6 + s + VERTEX.y * 1.4) * k; vec3 v = VERTEX + NORMAL * (sway * 0.05 + 0.05 * k * sin(COLOR.b * 9.0 + s)); wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; face = NORMAL; wn = normalize(NORMAL + vec3(0.0, 0.0, 0.10 * cos(COLOR.b * 9.0 + s) * k)); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() {
	vec3 c = texture(art, UV).rgb, v = normalize(CAMERA_POSITION_WORLD - wp), n = normalize(wn); if (dot(face, v) < 0.0) discard;
	vec3 l = min(arena_light(wp, n, TIME) * 1.1, vec3(0.6)) + vec3(0.30, 0.29, 0.27) * (0.55 + 0.45 * min(house, 1.3)) * (1.0 - 0.75 * ship) * (1.0 - 0.6 * glass.a) * (0.92 + 0.10 * sway); ALBEDO = haze(c * mix(l, vec3(1.6), glow), length(CAMERA_POSITION_WORLD - wp) * 0.7, wp);
}
