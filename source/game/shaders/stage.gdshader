shader_type spatial;
render_mode cull_back, fog_disabled, specular_schlick_ggx;
#include "arena_light.gdshaderinc"
#include "surface.gdshaderinc"
// Deck, risers, cabinets and stands: real lamps and shadows, plus pools of color, worn boards, woven rugs, grille cloth and a reflection of the rig.
uniform float rough = 0.5; uniform bool instanced = true;
varying vec3 wp; varying vec3 wn; varying vec3 lp; varying vec3 ln; varying flat vec3 sz;
void vertex() { sz = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ln = NORMAL; lp = VERTEX * sz; wn = normalize(mat3(MODEL_MATRIX) * (NORMAL / sz)); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)), dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5); return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
void fragment() {
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); vec3 c = pow(COLOR.rgb, vec3(2.2)); float ro = rough, f0 = 0.045, px = length(fwidth(wp.xz)) + 0.0005; vec3 glow = vec3(0.0); float dist = length(CAMERA_POSITION_WORLD - wp);
	bool deck = n.y > 0.9 && sz.x > 3.0 && sz.z > 1.0;
	if (deck && COLOR.r > COLOR.g * 2.4) {                             // woven rugs
		vec2 h = sz.xz * 0.5, e = h - abs(lp.xz); float d = min(e.x, e.y); vec2 q = lp.xz * 7.0; float knot = 0.80 + 0.35 * vn(lp.xz * 190.0) * smoothstep(0.012, 0.002, px); vec3 red = vec3(0.150, 0.014, 0.012), navy = vec3(0.014, 0.020, 0.060), sand = vec3(0.34, 0.24, 0.13);
		vec2 g = abs(fract(q) - 0.5); float dia = g.x + g.y; c = dia < 0.17 ? sand : dia < 0.27 ? navy : red; float med = abs(lp.x / h.x) + abs(lp.z / h.y); c = med < 0.62 ? (med < 0.56 ? mix(navy, c, step(0.33, dia) * 0.7) : sand) : c;
		float bw = 0.34; if (d < bw) { float along = e.x < e.y ? lp.z : lp.x; vec2 r = vec2(abs(fract(along * 5.0) - 0.5), abs(d / bw - 0.5)); c = r.x + r.y < 0.26 ? sand : r.x + r.y < 0.40 ? red : navy; if (abs(d - bw + 0.02) < 0.012 || abs(d - 0.05) < 0.012) c = sand; } if (d < 0.03) c = sand * (0.5 + 0.5 * step(0.5, fract((lp.x + lp.z) * 60.0)));
		c *= knot * (0.75 + 0.4 * vn(lp.xz * 3.0)); ro = 0.95; f0 = 0.0;
	} else if (deck) {                                                 // black boards, taped joints, scuffs, polished by feet
		float bd = 0.61, xk = floor(wp.x / bd), h = fract(sin(xk * 12.98) * 4375.5), z = wp.z / 2.44 + h; vec2 j = vec2(abs(fract(wp.x / bd) - 0.5) - 0.5, abs(fract(z) - 0.5) - 0.5) * vec2(bd, 2.44); float gap = max(smoothstep(0.004 + px, 0.0, abs(j.x)), smoothstep(0.004 + px, 0.0, abs(j.y)));
		float wear = vn(wp.xz * vec2(1.3, 0.7)) * 0.6 + vn(wp.xz * 5.0) * 0.4, scr = smoothstep(0.80, 0.98, vn(vec2(wp.x * 34.0 + wp.z * 9.0, wp.z * 1.6 - wp.x * 0.6))) * smoothstep(0.03, 0.005, px); c = vec3(0.020, 0.021, 0.024) * (0.75 + 0.35 * h + 0.5 * wear) + vec3(0.030) * scr; c *= 1.0 - 0.75 * gap; ro = clamp(0.36 + 0.10 * wear + 0.2 * scr, 0.15, 0.8); f0 = 0.05;
		vec2 tp = vec2(wp.x + 2.4, wp.z + 19.85); if (abs(tp.x) < 0.10 && abs(tp.y) < 0.012 || abs(tp.y) < 0.10 && abs(tp.x) < 0.012) c = vec3(0.30, 0.30, 0.26); tp.x -= 4.0; if (abs(tp.x) < 0.10 && abs(tp.y) < 0.012 || abs(tp.y) < 0.10 && abs(tp.x) < 0.012) c = vec3(0.30, 0.20, 0.03);
		for (int i = 0; i < 6; i++) { float k = float(i), a = TIME * (0.11 + 0.02 * k) + k * 2.1; vec2 q = vec2(-8.0 + 3.2 * k + sin(a) * 1.7, -20.6 + cos(a * 1.3) * 1.9), d = (wp.xz - q) / vec2(1.25, 0.95); float r = length(d), rim = smoothstep(1.06, 0.90, r) * (0.62 + 0.38 * r) * (0.80 + 0.35 * step(0.0, sin(atan(d.y, d.x) * 6.0 + a * 3.0)) * step(0.45, r)); glow += (i % 2 == 0 ? stage_col.rgb : stage_b.rgb) * rim * stage_power * 0.50 * (0.9 + 0.2 * wear); }
	} else if (instanced && sz.y > 0.8 && sz.y < 1.6 && sz.x > 0.5 && sz.x < 1.4 && abs(ln.z) > 0.9 && COLOR.r < 0.2) {      // cabinet fronts: dark cloth with the drivers behind it
		vec2 h = sz.xy * 0.5 - abs(lp.xy); float d = min(h.x, h.y); if (d > 0.035) { float w = sin(lp.x * 1900.0) * sin(lp.y * 1900.0) * smoothstep(0.0018, 0.0005, length(fwidth(lp.xy))); vec2 q = vec2(abs(lp.x) - sz.x * 0.23, abs(lp.y) - sz.y * 0.23); float r = length(q), R = sz.x * 0.205; c = vec3(0.022) * (1.0 + 0.5 * w); c *= r < R ? 0.55 + 0.7 * smoothstep(R * 0.35, R, r) : 1.0; if (abs(r - R) < 0.006) c *= 2.2; ro = 0.85; } else { c = vec3(0.012); ro = 0.45; c = mix(c, vec3(0.16), smoothstep(0.004 + fwidth(d), 0.0, abs(d - 0.033)) * min(1.0, 0.004 / (fwidth(d) + 0.0001))); }
	} else if (max(COLOR.r, max(COLOR.g, COLOR.b)) < 0.12) { ro = 0.55 + 0.2 * vn(lp.xy * 40.0 + lp.z * 31.0); c *= 0.8 + 0.5 * vn(lp.xz * 9.0 + lp.y * 7.0); }
	if (sz.x > 15.0 && abs(ln.z) > 0.9 && sz.y > 0.8) { float pl = sin(wp.x * 21.0 + sin(wp.x * 3.0) * 1.5); c = vec3(0.030, 0.030, 0.036) * (0.55 + 0.75 * smoothstep(-0.6, 0.9, pl)); ro = 0.9; f0 = 0.0; float dn = sz.y * 0.5 - lp.y; glow = mix(stage_b.rgb, stage_col.rgb, 0.5 + 0.5 * sin(wp.x * 0.35)) * stage_power * exp(-dn * 1.5) * 1.2 * (0.5 + 0.5 * smoothstep(-0.5, 0.9, pl)); if (dn < 0.07) { c = vec3(0.10); glow *= 0.35; ro = 0.4; } }
	else if (instanced && sz.x > 0.9 && sz.x < 1.1 && sz.z < 0.1 && COLOR.r > 0.25) { vec2 h = sz.xy * 0.5 - abs(lp.xy); float bar = min(h.x, h.y) < 0.035 ? 1.0 : smoothstep(0.35, 0.65, abs(fract(lp.x * 9.0) - 0.5) * 2.0); c = mix(vec3(0.012), vec3(0.14, 0.145, 0.155), bar); ro = 0.4; f0 = 0.05; glow = mix(stage_b.rgb, stage_col.rgb, 0.5) * stage_power * 0.05 * bar; }
	else if (COLOR.r > 0.6 && abs(COLOR.r - COLOR.b) < 0.08) { ro = 0.22; f0 = 0.45; c *= 0.5; }
	vec3 r = reflect(-v, n); if (deck) { r += 0.02 * (vec3(vn(wp.xz * 9.0), 0.0, vn(wp.zx * 9.0 + 5.0)) - 0.5) ; r = normalize(r); }
	vec3 refl = room(r, clamp(ro * 1.3, 0.12, 0.9)); if (deck && ro < 0.9) { float back = exp(-pow((atan(r.x, -r.z)) * 1.1, 2.0)) * smoothstep(0.0, 0.10, r.y) * smoothstep(0.75, 0.2, r.y); refl += edge_col(vec3(sin(wp.x * 0.7), 0.0, 0.0)) * back * 0.8 * stage_power; }
	vec3 amb = c * (vec3(0.20, 0.21, 0.24) * house + mix(stage_col.rgb, stage_b.rgb, 0.5) * 0.20 * stage_power + focus_light(wp, n) * 0.8);
	ALBEDO = c; ROUGHNESS = ro; SPECULAR = 0.5; METALLIC = f0 > 0.2 ? 0.6 : 0.0; EMISSION = amb + refl * fres(n, v, f0) * (1.0 - 0.75 * ro) + glow * (0.05 + c * 9.0); vec3 hz = haze(vec3(0.0), dist, wp); EMISSION += hz * 0.7;
}
