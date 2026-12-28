shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never;
#include "arena_light.gdshaderinc"
global uniform float show_t; uniform float drop = 0.0; uniform float smoke = 0.0; uniform bool inner = false; uniform float rw = 0.8; uniform float rb = 3.55; uniform float hh = 6.4; varying vec3 wp; varying vec3 wn;
// White sheets let down from the waist and drawn out into a tent. UV.x 0-8 round the panels, UV.y 0 at the waist to 1 at the hem.
void vertex() {
	float a = UV.x * 0.785398, v = UV.y, f = fract(UV.x), k = smoothstep(0.0, 1.0, drop), sp = mix(rw * 1.04, rb, pow(clamp(drop * 1.25 - 0.25, 0.0, 1.0), 1.4));
	float oct = cos(0.3927) / cos((f - 0.5) * 0.785398), r = mix(rw, sp, pow(v, 1.08)) * mix(oct, 1.0, 0.25); r -= 0.16 * sin(f * 3.1416) * sin(v * 3.1416) * k;     // panels pull in between the seams
	r += 0.030 * sin(a * 40.0 + v * 3.0) * v + 0.05 * sin(a * 3.0 + show_t * 1.1 + v * 4.0) * v; float dr = (sp - rw) / hh; vec3 p = vec3(cos(a) * r, -v * hh * max(k, 0.03), sin(a) * r); wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz; wn = normalize(vec3(cos(a) + 0.12 * cos(a * 40.0), dr, sin(a) + 0.12 * cos(a * 40.0))); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() {
	vec3 d = CAMERA_POSITION_WORLD - wp; float dist = length(d); d /= dist; vec3 n = normalize(wn); bool back = dot(n, d) < 0.0; if (back != inner) discard; float v = UV.y, f = abs(fract(UV.x) - 0.5) * 2.0;
	float face = abs(dot(n, d)), g = 0.50 + 0.38 * exp(-v * 5.0) + 0.62 * exp(-pow((v - 0.80) / 0.34, 2.0)); float fold = 0.90 + 0.10 * sin(UV.x * 31.4 + v * 3.0) * v;     // lamps inside: hot at the waist and round the band
	vec3 c = glass.rgb * g * fold * (0.55 + 0.55 * face); c = mix(c, vec3(dot(c, vec3(0.5))), 0.12); c *= 1.0 - 0.55 * smoothstep(0.965, 0.985, f); if (v > 0.985) c *= 0.4;
	float s = sin(wp.y * 1.3 - show_t * 0.9 + sin(UV.x * 2.0 + show_t * 0.5) * 2.0) * sin(UV.x * 3.0 + show_t * 0.4 + wp.y); c = mix(c, vec3(0.74, 0.82, 0.92) * (0.62 + 0.20 * s + 0.12 * sin(wp.y * 2.9 + UV.x * 5.0 - show_t * 1.4 + s * 2.0) + 0.20 * face), smoke);
	vec3 off = vec3(0.5) * arena_light(wp, back ? -n : n, TIME) * 0.35; ALBEDO = haze(off + c * max(glass.a, smoke), dist * 0.45, wp); ALPHA = inner ? 1.0 : mix(mix(0.80, 0.66, smoothstep(0.35, 0.9, v)), 0.97, smoke);
}
