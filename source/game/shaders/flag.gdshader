shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; varying vec3 wp; varying vec3 wn;
vec3 cloth(vec2 q) { float t = show_t * 3.6, k = q.x; return vec3(q.x * 3.3 - 0.12 * k * k, -q.y * 2.3 - 0.30 * k * k + 0.10 * sin(q.x * 6.0 - t) * k, (0.30 * sin(q.x * 5.2 - t + q.y * 1.4) + 0.12 * sin(q.x * 11.0 - t * 1.7 - q.y * 3.0)) * k); }
void vertex() { vec3 p = cloth(UV); vec3 n = normalize(cross(cloth(UV + vec2(0.01, 0.0)) - p, cloth(UV + vec2(0.0, 0.01)) - p)); wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * n); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
uniform sampler2D art : filter_linear_mipmap_anisotropic, repeat_disable;
void fragment() {                                                    // the flag flown on December 31, 2017: the Phish fish logo over crossed bones, white on black
	vec2 p = (UV - vec2(0.5)) * vec2(3.3, 2.3); float m = smoothstep(0.25, 0.75, texture(art, UV).r);
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (dot(n, v) < 0.0) n = -n; vec3 c = mix(vec3(0.055, 0.035, 0.030), vec3(0.90, 0.80, 0.62), m); float spot = exp(-dot(p, p) * 0.75);
	vec3 l = vec3(1.0, 0.56, 0.24) * (0.35 + 2.0 * spot) * (0.45 + 0.75 * max(dot(n, normalize(vec3(-0.3, 0.2, 1.0))), 0.0)); vec3 o = c * l * min(ship * 5.0, 1.0); ALBEDO = haze(o / (1.0 + 0.3 * o.r), length(CAMERA_POSITION_WORLD - wp), wp);
}
