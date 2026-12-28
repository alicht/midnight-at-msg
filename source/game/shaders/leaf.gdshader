shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; varying vec3 wp; varying vec3 wn; varying vec3 c;
void vertex() { vec3 v = VERTEX; float s = INSTANCE_CUSTOM.a * 30.0; v.x += sin(show_t * 1.3 + s + v.y) * 0.012 * v.y * v.y * 0.5; c = COLOR.rgb * (0.8 + 0.4 * INSTANCE_CUSTOM.r); wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() { vec3 n = normalize(wn); if (dot(n, CAMERA_POSITION_WORLD - wp) < 0.0) n = -n; vec3 l = arena_light(wp, n, TIME) + vec3(0.86, 1.0, 0.66) * (0.42 + 0.95 * max(dot(n, normalize(vec3(0.2, 0.5, 1.0))), 0.0)) * stage_power; ALBEDO = haze(c * l, length(CAMERA_POSITION_WORLD - wp), wp); }
