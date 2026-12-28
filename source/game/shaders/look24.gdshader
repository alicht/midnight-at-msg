shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_always;
#include "arena_light.gdshaderinc"
// 2024 set pieces. kind 0: paper swirls, 1: hung cloth with projections, 2: video screens, 3: the 2025 milk flood, 4: milk pouring.
uniform int kind = 0; uniform float look = 0.0; uniform vec4 a_col : source_color = vec4(0.4, 0.4, 1.0, 1.0); uniform vec4 b_col : source_color = vec4(0.1, 0.8, 0.9, 1.0); uniform float level = 1.0; global uniform float show_t;
varying vec3 wp; varying vec3 wn; varying vec2 q; varying float s;
varying vec3 lp;
float silk(vec2 p) {                                                   // height of the big white cloth the dancers carry and shake
	float t = show_t, w = p.x + 0.35 * sin(p.y * 2.1 + t * 0.9), a = sin(w * 0.9 + t * 1.9), b = sin(w * 2.3 - t * 2.6 + p.y * 1.3), c = sin(w * 5.2 + t * 3.1 + p.y * 2.7 + a);
	return (1.0 - pow(abs(p.y) / 1.45, 4.0)) * (0.85 + 0.40 * a + 0.17 * b + 0.055 * c);
}
float crease(vec2 p) { float t = show_t, w = p.x + 0.16 * sin(p.y * 1.5 + p.x * 0.7 + t * 0.7) + 0.05 * sin(p.y * 4.0 + p.x * 3.1); return 0.020 * sin(w * 8.3 + t * 1.3) + 0.011 * sin(w * 15.7 + 1.9 * sin(w * 2.1) - t * 1.7) + 0.0045 * sin(w * 34.0 + 2.5 * sin(w * 3.7) + t * 2.0); }      // soft folds running front to back between the waves
void vertex() {
	vec3 v = VERTEX; q = UV; s = INSTANCE_CUSTOM.a;
	if (kind == 0) { float a = show_t * (0.35 + 0.4 * s) + s * 6.28, c = cos(a), d = sin(a); v = vec3(v.x * c + v.z * d, v.y, -v.x * d + v.z * c); v.x += 0.10 * sin(show_t * 0.8 + s * 20.0 + v.y * 0.6) * (1.0 - UV.x); }
	if (kind == 1) v.z += 0.16 * sin(show_t * 0.7 + v.x * 0.8 + v.y * 0.5) * UV.y;
	if (kind == 3) { v.y += level * silk(v.xz) * smoothstep(look, look - 1.6, abs(v.x)); NORMAL = vec3(0.0, 1.0, 0.0); } lp = v;
	if (kind == 4) { v.z += 0.10 * sin(v.x * 14.0 + show_t * 4.0) + 0.12 * sin(v.y * 9.0 + show_t * 6.0); v.x *= 1.0 + 0.35 * (0.5 - v.y); }
	wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
float n2(vec2 p) { return sin(p.x + sin(p.y * 1.3 + show_t * 0.21) * 1.7) * sin(p.y * 1.1 - show_t * 0.17 + sin(p.x * 0.8) * 1.9); }
vec3 flower(vec2 p, vec3 base, float dens) {                          // garden: round petalled blooms on leaves
	vec3 c = base; for (int k = 0; k < 2; k++) { vec2 g = p * (1.0 + float(k) * 0.7) + float(k) * 3.7, i = floor(g), f = fract(g) - 0.5; float h = hash1(dot(i, vec2(1.0, 37.0)) + float(k) * 9.0); f += (vec2(h, hash1(h * 7.0)) - 0.5) * 0.3; float r = length(f), an = atan(f.y, f.x) + h * 6.0 + show_t * 0.1; float pet = 0.24 + 0.14 * abs(cos(an * (h > 0.5 ? 4.0 : 2.5))); if (h < dens && r < pet) { c = mix(h < dens * 0.5 ? vec3(0.95, 0.15, 0.45) : vec3(1.0, 0.92, 0.95), vec3(0.75, 0.1, 0.35), smoothstep(0.24, 0.05, r) * 0.6); if (r < 0.075) c = vec3(1.0, 0.75, 0.1); } }
	return c;
}
vec3 suns(vec2 p) { vec2 i = floor(p), f = fract(p) - 0.5; float r = length(f), an = atan(f.y, f.x); float h = hash1(dot(i, vec2(3.0, 17.0))); return h > 0.45 ? vec3(0) : vec3(1.0, 0.72, 0.22) * step(r, 0.17 + 0.13 * pow(abs(cos(an * 6.0 + show_t * 0.4)), 3.0)) * (0.75 + 0.5 * step(r, 0.08)); }
vec3 video(vec2 p) {                                                   // x -9..9 m across the stage, y height
	float n = n2(p * 0.55), m = n2(p * 1.4 + 3.0); vec3 cloud = mix(vec3(0.16, 0.10, 0.62), vec3(0.80, 0.78, 1.0), smoothstep(-0.2, 0.9, n + 0.4 * m));
	vec2 d = p - vec2(0.0, 7.6); float an = atan(d.x, d.y); float st = smoothstep(0.42, 0.52, abs(fract(an * 5.4) - 0.5) * 2.0 * 0.75 + 0.05); vec3 rays = mix(vec3(0.10, 0.09, 0.20), vec3(0.95, 0.88, 1.0), st) ; vec3 sn = suns(p * 0.85 + vec2(0.0, show_t * 0.05)); rays = mix(rays, sn, step(0.05, sn.r));
	vec3 gard = flower(p * 0.75, mix(vec3(0.02, 0.12, 0.04), vec3(0.20, 0.75, 0.30), smoothstep(0.0, 0.8, n2(p * 2.3))), 0.62); vec3 hot = mix(vec3(0.9, 0.12, 0.4), vec3(1.0, 0.65, 0.2), smoothstep(-0.4, 0.6, n2(p * 1.1))); hot = mix(hot, vec3(1.0, 0.9, 0.9), 0.5 * smoothstep(0.5, 0.9, m));
	vec3 c = mix(cloud, rays, clamp(look, 0.0, 1.0)); c = mix(c, gard, clamp(look - 1.0, 0.0, 1.0)); return mix(c, hot, clamp(look - 2.0, 0.0, 1.0));
}
void fragment() {
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (dot(n, v) < 0.0 && kind != 3) n = -n; vec3 o;
	if (kind == 0) { float f = 0.35 + 0.65 * abs(n.y) + 0.25 * n.z; vec3 c = mix(a_col.rgb, b_col.rgb, step(0.55, s) * 0.8 + 0.2 * sin(show_t * 0.5 + s * 9.0)); o = (vec3(0.55, 0.52, 0.75) * 0.35 * (0.2 + stage_power) + c * 0.95 * f) * level; }
	else if (kind == 1) { float fold = 0.72 + 0.28 * sin(q.x * 26.0 + sin(q.y * 5.0) * 2.5) * (0.4 + 0.6 * q.y); vec3 pr = video(vec2((q.x - 0.5) * 6.0, q.y * 5.0 + 6.0)); o = (vec3(0.62, 0.60, 0.70) * 0.45 * (0.3 + 0.7 * stage_power) + mix(pr, vec3(dot(pr, vec3(0.33))), 0.25) * 0.42 + b_col.rgb * 0.25 * smoothstep(0.3, 1.0, q.y)) * fold * level; }
	else if (kind == 3) {
		if (abs(wp.x) > look + 0.1) discard; vec2 p = lp.xz, e = vec2(0.012, 0.0); float h0 = silk(p) + crease(p) * 1.0; vec3 m = normalize(vec3(-(silk(p + e.xy) + crease(p + e.xy) * 1.0 - h0) / 0.012 * level, 1.0, -(silk(p + e.yx) + crease(p + e.yx) * 1.0 - h0) / 0.012 * level)); if (dot(m, v) < 0.0) m = normalize(m - 1.05 * dot(m, v) * v);
		float f = max(dot(m, normalize(vec3(0.35, 0.62, 0.70))), 0.0), bk = max(dot(m, normalize(vec3(-0.5, 0.45, -0.75))), 0.0), deep = smoothstep(0.25, 1.25, silk(p)), sp = pow(max(dot(reflect(-v, m), normalize(vec3(0.2, 0.7, 0.7))), 0.0), 18.0);
		o = vec3(0.93, 0.91, 0.86) * (vec3(0.16, 0.17, 0.21) + vec3(1.0, 0.96, 0.90) * f * 0.78 + stage_col.rgb * (0.16 + 0.75 * bk)) * (0.45 + 0.55 * deep) + vec3(1.0, 0.97, 0.92) * sp * 0.22; o *= 0.25 + 0.75 * min(stage_power, 1.2); }
	else if (kind == 4) {                                                  // the same cloth hanging from the carton's spout
		float x = q.x * 6.2832, y = q.y * 7.0 - show_t * 3.4, a = x * 3.0 + 0.7 * sin(y * 0.6) + 0.4 * sin(y * 1.7 + x), d = cos(a) * 0.42 + 0.30 * cos(a * 2.3 + 1.0 + y * 0.3) + 0.16 * cos(a * 5.1 + y); vec3 m = normalize(vec3(d, 0.18 * sin(y * 1.3 + x), 1.1)); float f = max(dot(m, normalize(vec3(0.45, 0.35, 0.8))), 0.0), dp = 0.5 + 0.5 * sin(a) * 0.7 + 0.15 * sin(a * 2.3 + 1.0);
		o = vec3(0.95, 0.93, 0.88) * (vec3(0.24, 0.25, 0.29) + vec3(1.0, 0.96, 0.9) * f * 0.80 + stage_col.rgb * 0.18) * (0.78 + 0.22 * clamp(dp, 0.0, 1.0)); o *= 0.4 + 0.6 * stage_power; }
	else { vec2 px = fract(wp.xy * 9.0); o = video(vec2(wp.x, wp.y)) * level * (0.80 + 0.20 * step(0.12, px.x) * step(0.12, px.y)); }
	ALBEDO = haze(o, length(CAMERA_POSITION_WORLD - wp), wp); if (kind == 1) ALPHA = 0.93;
}
