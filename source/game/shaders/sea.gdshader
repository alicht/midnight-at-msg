shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; uniform bool dolphin = false; uniform float phase = 0.0; uniform float turn = 0.0; uniform float len = 10.0; uniform float emerge = 1.0;
varying vec3 wp; varying vec3 wn; varying vec3 lp; varying vec3 ln;
// The body wave: tail beats up and down, the spine bends into turns, flippers scull. Nose is -Z.
vec3 bend(vec3 v, vec4 u) {
	float s = clamp(v.z / len + 0.5, 0.0, 1.1), w = show_t * (dolphin ? 5.2 : 0.95) + phase, tail = s * s; float a = sin(w - s * 2.6) * tail * len * (dolphin ? 0.085 : 0.075) - sin(w - 0.4) * 0.010 * len * (1.0 - s);
	v.y += a; v.x += turn * tail * len * 0.16;
	float f = abs(u.x), sd = sign(u.x); if (f > 0.0) { float k = sin(w * (dolphin ? 0.5 : 0.8) + 0.9 + sd * 0.35) * 0.30 - 0.05; float r = f * (dolphin ? 0.35 : 3.1); v.y += k * r * (0.55 + 0.45 * f); v.x -= sd * k * k * r * 0.4; v.z += sin(w * 0.8) * 0.10 * r * f; }
	return v;
}
void vertex() {
	vec4 u = vec4(UV, 0.0, 0.0); vec3 t = normalize(cross(NORMAL, abs(NORMAL.y) < 0.9 ? vec3(0, 1, 0) : vec3(1, 0, 0))), b = cross(NORMAL, t); float e = len * 0.002; vec3 p = bend(VERTEX, u), n = cross(bend(VERTEX + t * e, u) - p, bend(VERTEX + b * e, u) - p);
	n = normalize(n); if (dot(n, NORMAL) < 0.0) n = -n; lp = VERTEX / len; ln = NORMAL; wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * n); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
float ns(vec2 p) { return 0.5 + 0.25 * sin(p.x * 3.1 + sin(p.y * 2.3) * 1.7) + 0.25 * sin(p.y * 4.3 + sin(p.x * 3.7) * 1.3); }
void fragment() {
	if (emerge < 1.0 && fract(52.9829 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711, 0.00584)))) > emerge) discard;
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp), o = normalize(ln); float s = lp.z + 0.5, x = abs(lp.x), y = lp.y, m = ns(lp.xz * 38.0 + y * 20.0), m2 = ns(lp.zy * 95.0 + lp.x * 60.0); vec3 c; float wet = 60.0;
	if (dolphin) {
		vec3 back = vec3(0.045, 0.060, 0.085), side = vec3(0.30, 0.36, 0.42), belly = vec3(0.80, 0.82, 0.82); float saddle = 0.030 - 0.050 * exp(-pow((s - 0.42) / 0.13, 2.0)), low = -0.022 - 0.018 * smoothstep(0.55, 0.9, s);
		c = mix(belly, side, smoothstep(low - 0.006, low + 0.006, y)); c = mix(c, back, smoothstep(saddle - 0.005, saddle + 0.005, y)); c = mix(c, back, smoothstep(0.005, 0.002, abs(y - (-0.008 - 0.10 * (s - 0.19)))) * step(0.17, s) * step(s, 0.36));   // eye to flipper line
		c = mix(c, back, step(0.5, COLOR.r + COLOR.g)); c = mix(c, vec3(0.01), smoothstep(0.0062, 0.0045, length(vec2(s - 0.185, y - 0.002))) * step(0.02, x)); if (s < 0.16 && abs(y + 0.021 + 0.02 * s) < 0.002) c = back * 0.5; wet = 90.0;
	} else {
		vec3 back = mix(vec3(0.070, 0.088, 0.115), vec3(0.135, 0.160, 0.195), m), belly = vec3(0.68, 0.71, 0.72) * (0.90 + 0.12 * m2);
		float line = -0.030 - 0.045 * smoothstep(0.06, 0.26, s) + 0.060 * smoothstep(0.30, 0.62, s) + 0.010 * sin(s * 31.0) + 0.006 * m; float k = smoothstep(line - 0.007, line + 0.007, y); k = mix(k, smoothstep(-0.2, 0.2, o.y), smoothstep(0.78, 0.90, s));
		c = mix(belly, back * (1.0 - 0.45 * exp(-max(y - line, 0.0) * 42.0)), k);
		float g = (1.0 - k) * smoothstep(0.03, 0.09, s) * (1.0 - smoothstep(0.50, 0.60, s)), a = lp.x / max(0.055 + 0.06 * sin(clamp(s * 2.6, 0.0, 1.57)), 0.02), q = fract(a * 9.0) - 0.5, l = smoothstep(0.16, 0.04, abs(q));                                              // throat pleats
		c = mix(c, vec3(0.13, 0.16, 0.20), l * g * 0.75); n = normalize(n + (INV_VIEW_MATRIX * vec4(0.0)).xyz + mat3(MODEL_MATRIX) * vec3(q * 0.55 * g, 0.0, 0.0));
		float mouth = -0.017 - 0.13 * pow(clamp(s - 0.03, 0.0, 0.3), 1.35); c = mix(c, vec3(0.02, 0.025, 0.035), smoothstep(0.0042, 0.0018, abs(y - mouth)) * step(s, 0.215) * (1.0 - COLOR.r));
		c = mix(c, vec3(0.30, 0.32, 0.34), smoothstep(0.0105, 0.0085, length(vec2(s - 0.222, y + 0.020))) * step(0.03, x) * 0.6); c = mix(c, vec3(0.004), smoothstep(0.0068, 0.0052, length(vec2(s - 0.222, y + 0.020))) * step(0.03, x)); c = mix(c, vec3(1.0), smoothstep(0.0016, 0.0010, length(vec2(s - 0.2205, y + 0.0180))) * step(0.03, x));
		c = mix(c, vec3(0.62, 0.62, 0.58), smoothstep(0.80, 0.92, ns(lp.xz * 130.0) * ns(lp.zy * 170.0 + 3.0) * 1.35) * (s < 0.26 ? 0.55 : 0.12));                                                                                                                                       // barnacle flecks
		if (COLOR.r > 0.5) { c = mix(vec3(0.66, 0.70, 0.72), vec3(0.34, 0.39, 0.44), smoothstep(0.45, 0.8, m) * 0.7); c = mix(vec3(0.035, 0.045, 0.06), c, smoothstep(0.18, 0.55, COLOR.b)); }                                                                                            // pale flippers, dark trim
		else if (COLOR.g > 0.5) { c = o.y > 0.0 ? back : mix(belly, back, 0.25 * m); c = mix(vec3(0.035, 0.045, 0.06), c, smoothstep(0.15, 0.6, COLOR.b)); }
	}
	vec3 lt = arena_light(wp, n, TIME) * 0.75 + vec3(0.10, 0.16, 0.20) * house; float up = max(n.y, 0.0); float ca = pow(0.5 + 0.5 * sin(wp.x * 2.3 + show_t * 0.9 + sin(wp.z * 1.9 + show_t * 0.7) * 1.8), 6.0) * pow(0.5 + 0.5 * sin(wp.z * 2.1 - show_t * 0.8 + sin(wp.x * 2.6) * 1.6), 2.0);
	lt += vec3(0.42, 0.80, 0.95) * (0.30 + 0.95 * up + ca * 1.3 * smoothstep(-0.1, 0.6, n.y)) * (0.35 + 0.65 * ocean) + vec3(0.30, 0.50, 0.62) * max(-n.y, 0.0) * (0.35 + 0.4 * ocean);
	vec3 h = normalize(v + normalize(vec3(4.0, 26.0, -8.0) - wp)); float sp = pow(max(dot(n, h), 0.0), wet) * 0.55, rim = pow(1.0 - max(dot(n, v), 0.0), 3.0);
	ALBEDO = haze(c * min(lt * 0.86, vec3(1.05)) + vec3(0.6, 0.9, 1.0) * sp * (0.4 + stage_power) + vec3(0.15, 0.50, 0.60) * rim * (0.25 + 0.5 * ocean), length(CAMERA_POSITION_WORLD - wp) * 0.8, wp);
}
