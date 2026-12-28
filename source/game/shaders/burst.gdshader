shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; uniform float fire = 1e6; varying vec3 wp; varying vec3 wn; varying vec3 col;
void vertex() {                                                      // paper shot from the cannon mouths: fast, then it hangs and flutters down
	vec4 s = INSTANCE_CUSTOM; float t = show_t - fire - s.a * 0.12; vec3 o = MODEL_MATRIX[3].xyz, d = normalize(MODEL_MATRIX[1].xyz + (s.rgb - 0.5) * vec3(0.95, 0.65, 0.95)); float reach = 7.0 + 15.0 * s.g * s.g + 4.0 * s.b; vec3 p = o + d * reach * (1.0 - exp(-max(t, 0.0) * 2.1)); float fall = max(t - 0.9, 0.0); p.y -= fall * (0.75 + 0.6 * s.r); p.x += sin(t * 1.3 + s.r * 40.0) * 0.6 * min(fall, 1.0); p.z += cos(t * 1.1 + s.b * 40.0) * 0.6 * min(fall, 1.0) + fall * 0.35;
	float on = step(0.0, t) * step(t, 16.0) * step(1.2, p.y) * smoothstep(0.7, 2.0, distance(p, CAMERA_POSITION_WORLD)); vec3 e = vec3(t * (4.0 + 4.0 * s.g) + s.r * 9.0, t * 2.3 + s.b * 9.0, s.a * 6.0); float a = cos(e.x), b = sin(e.x), c = cos(e.y), f = sin(e.y); mat3 r = mat3(vec3(c, 0, -f), vec3(0, 1, 0), vec3(f, 0, c)) * mat3(vec3(1, 0, 0), vec3(0, a, b), vec3(0, -b, a));
	wp = p + r * VERTEX * on; wn = r * NORMAL; col = COLOR.rgb; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() { vec3 n = normalize(wn); if (dot(n, CAMERA_POSITION_WORLD - wp) < 0.0) n = -n; ALBEDO = haze(col * (arena_light(wp, n, TIME) * 1.4 + vec3(0.32, 0.36, 0.42)), length(CAMERA_POSITION_WORLD - wp), wp); }
