shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; varying vec3 wp; varying vec3 wn; varying vec2 uv; uniform float drop = 0.0;
void vertex() { float s = INSTANCE_CUSTOM.a; vec3 v = VERTEX; float d = -v.y; v.x += sin(show_t * 0.9 + d * 0.7 + s * 30.0) * 0.045 * d; v.z += cos(show_t * 0.7 + d * 0.6 + s * 20.0) * 0.040 * d;
	wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; wp.y += (1.0 - drop) * 9.0; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); uv = UV; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() { vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (dot(n, v) < 0.0) n = -n; vec3 c = mix(vec3(0.06, 0.20, 0.07), vec3(0.32, 0.46, 0.10), uv.x) * (0.75 + 0.35 * sin(uv.y * 40.0)); vec3 l = arena_light(wp, n, TIME); ALBEDO = haze(c * (l * 1.3 + vec3(0.2, 0.7, 0.5) * 0.6), length(CAMERA_POSITION_WORLD - wp), wp); }
