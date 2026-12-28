shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; varying vec3 wp; varying vec3 wn;
void vertex() { vec3 v = VERTEX; float k = UV.y * UV.y; v.x += sin(show_t * 9.0 + v.z * 9.0) * 0.022 * k; v.z += (0.05 + sin(show_t * 8.0 + v.x * 8.0) * 0.022) * k; wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() { float s = abs(fract(UV.x * 24.0) - 0.5); if (UV.y > 0.32 && s > 0.36) discard; ALBEDO = haze(vec3(0.42, 0.95, 0.07) * (0.55 + 0.45 * smoothstep(0.42, 0.1, s)) * (arena_light(wp, normalize(wn), TIME) * 0.7 + 0.75 * stage_power), length(CAMERA_POSITION_WORLD - wp), wp); }
