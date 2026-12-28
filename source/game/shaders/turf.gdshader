shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
varying vec3 wp; varying vec3 wn; varying vec3 c;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; c = COLOR.rgb; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void fragment() {                                                    // artificial grass with paper petals trodden into it
	vec3 n = normalize(wn), o = c; float d = length(CAMERA_POSITION_WORLD - wp), nr = smoothstep(16.0, 5.0, d);
	if (c.g > c.r * 1.8 && n.y > 0.5) { float b = h2(floor(wp.xz * vec2(90.0, 45.0))); o *= mix(1.0, 0.55 + 0.9 * b, nr) * (0.90 + 0.10 * sin(wp.x * 1.7) * sin(wp.z * 2.3)); vec2 q = wp.xz * 11.0, i = floor(q), f = fract(q) - 0.5; float r = h2(i); vec2 j = vec2(h2(i + 7.0), h2(i + 13.0)) - 0.5; if (r > 0.80 && length((f - j * 0.6) * vec2(1.0, 1.7)) < 0.20) o = r > 0.93 ? vec3(0.75, 0.10, 0.28) : r > 0.90 ? vec3(0.80, 0.45, 0.08) : vec3(0.70, 0.68, 0.70); }
	vec3 l = arena_light(wp, n, TIME) + vec3(0.88, 1.0, 0.82) * 1.0 * stage_power * max(n.y, 0.35); if (c.r > 0.9) l = vec3(1.1) * (0.2 + stage_power); ALBEDO = haze(o * l * 1.25, d, wp);
}
