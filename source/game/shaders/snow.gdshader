shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; uniform float amt = 1.0; varying float a; varying vec3 wp;
void vertex() {                                                      // rafter snow: endless fall, drifting, never thinner than about a pixel so far flakes stay visible
	vec4 s = INSTANCE_CUSTOM; float sp = 1.05 + 0.7 * s.a, h = 19.0, t = fract(show_t * sp / h + s.a * 7.0 + s.b), k = show_t; vec3 p = vec3((s.r - 0.5) * 40.0, 20.5 - h * t, -28.0 + s.g * 62.0) + vec3(sin(k * 0.8 + s.b * 60.0) * 0.45, 0.0, cos(k * 0.6 + s.r * 70.0) * 0.45);
	wp = p; float d = distance(p, CAMERA_POSITION_WORLD), z = max(0.030 + 0.026 * s.b, d * 0.0017); a = amt * smoothstep(0.7, 2.2, d) * smoothstep(0.0, 0.04, t) * smoothstep(1.0, 0.95, t) * mix(1.0, 0.65, smoothstep(15.0, 40.0, d)); vec4 q = VIEW_MATRIX * vec4(p, 1.0); q.xy += VERTEX.xy * z * step(0.01, a); POSITION = PROJECTION_MATRIX * q;
}
void fragment() { float r = length(UV - 0.5) * 2.0; ALBEDO = mix(vec3(0.85, 0.93, 1.0), stage_col.rgb, 0.30) * (0.55 + 0.5 * stage_power); ALPHA = a * smoothstep(1.0, 0.35, r); }
