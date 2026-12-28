shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; varying vec3 wp; varying float sd;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; sd = INSTANCE_CUSTOM.a; }
void fragment() { vec2 p = (UV - 0.5) * 2.0; float r = length(p), a = atan(p.y, p.x), t = show_t * 21.0 + sd * 30.0; float px = fwidth(r); float cage = smoothstep(px + 0.012, 0.0, abs(fract(r * 7.0) - 0.5) / 7.0 - 0.006), rim_ = step(0.93, r) * step(r, 1.0), rad = step(abs(sin(a * 9.0)) * r, 0.05), hub = step(r, 0.16), blade = smoothstep(0.1, 0.5, sin(a * 3.0 + t + r * 1.5)) * step(r, 0.88) * 0.8;
	float k = max(max(rim_, hub), max(rad, cage * step(r, 0.95))); if (r > 1.0 || max(k, blade) < 0.35) discard; vec3 c = mix(vec3(0.10, 0.11, 0.12), vec3(0.42, 0.42, 0.44), k); ALBEDO = haze(c * (stage_col.rgb * stage_power * 0.8 + vec3(0.30, 0.26, 0.20)), length(CAMERA_POSITION_WORLD - wp), wp); }
