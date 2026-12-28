shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
#define PERFORMER
#include "face.gdshaderinc"
#include "surface.gdshaderinc"
#include "play.gdshaderinc"
// Two-bone arms and legs posed on the GPU. UV = (signed arm weight, forearm weight), UV2 = (leg weight, face flag).
// The moves are an approximation of the Meatstick dance: no written choreography was found.
global uniform float show_t; uniform float amount = 1.0; uniform bool crew = false; uniform bool golf = false; uniform bool suit = false; uniform int role = 0; uniform int play = 0; uniform bool sings = false; varying flat float gpose;
varying vec3 wp; varying vec3 wn; varying vec3 lp; varying flat float seed; varying float fc; varying vec2 huv; varying flat int fid;
// Each pose: upper-arm then forearm direction as (outward, up, forward)
const vec3 PO[16] = vec3[](vec3(.35,.95,.08), vec3(.05,1,.1),  vec3(1,.05,.1), vec3(1,.22,.1),  vec3(.25,-.3,.92), vec3(-.05,.15,1),  vec3(.75,-.62,-.2), vec3(-.72,-.45,.5),
	vec3(.86,.45,.1), vec3(-.72,.68,.05),  vec3(.32,-.9,.3), vec3(.02,-.8,.6),  vec3(.5,-.6,.4), vec3(-.78,.38,.5),  vec3(.72,.68,.12), vec3(.66,.74,.1));
const int LA[16] = int[](2,3,2,0,5,5,0,6,7,3,7,1,4,4,1,0); const int RA[16] = int[](3,2,2,0,5,5,0,6,3,7,3,1,4,4,1,0);
mat3 to(vec3 a, vec3 b) { vec3 v = cross(a, b); float c = dot(a, b), k = 1.0 / max(1.0 + c, 0.02); return mat3(vec3(v.x*v.x*k+c, v.y*v.x*k+v.z, v.z*v.x*k-v.y), vec3(v.x*v.y*k-v.z, v.y*v.y*k+c, v.z*v.y*k+v.x), vec3(v.x*v.z*k+v.y, v.y*v.z*k-v.x, v.z*v.z*k+c)); }
void rx(inout vec3 v, inout vec3 n, vec3 o, float a) { float c = cos(a), s = sin(a); vec3 d = v - o; v = o + vec3(d.x, d.y * c - d.z * s, d.y * s + d.z * c); n = vec3(n.x, n.y * c - n.z * s, n.y * s + n.z * c); }
void ry(inout vec3 v, inout vec3 n, float a) { float c = cos(a), s = sin(a); v = vec3(v.x * c + v.z * s, v.y, -v.x * s + v.z * c); n = vec3(n.x * c + n.z * s, n.y, -n.x * s + n.z * c); }
void vertex() {
	vec2 AU = UV2.y > 1.5 ? vec2(0.0) : UV; huv = UV;                       // locks of hair keep picture coordinates where the others keep arm weights
	float s = INSTANCE_CUSTOM.a; float beat = show_t * 1.72 + s * 0.10; int i = int(mod(floor(beat), 16.0)), p = (i + 15) % 16; float fr = fract(beat), f = smoothstep(0.0, 0.42, fr); f += sin(f * 3.1416) * 0.10 * step(fr, 0.42);
	vec3 v = VERTEX, n = NORMAL; int hid = clamp(int(-UV2.x - 0.5), 0, 19); jaw = play > 0 ? syllable(show_t * 1.72, play == 4 ? 0 : play == 3 ? 3 : play, s) : sings ? syllable(show_t * 1.72, 4, s) : 0.0; if (jaw > 0.0 && UV2.y > 0.9 && UV2.y < 1.5) { float dn = jaw_down(vec3(v.x, v.y - 1.60, -v.z - 0.02), hid) * jaw * DROP; v.y -= dn; v.z += dn * 0.25; } if (play > 0 && abs(AU.x) > 0.001) play_arm(v, n, AU, play, show_t * 1.72); float w = play > 0 ? 0.0 : abs(AU.x), hop = abs(sin(fr * 3.1416));
	int gp = golf ? int(INSTANCE_CUSTOM.r * 4.0 + 0.5) : 0; float amt = gp > 0 ? 0.0 : amount; gpose = float(gp); bool pup = role >= 11, rig = suit || role > 1; if (pup && INSTANCE_CUSTOM.g > 1.5) rig = false; else if (rig || role == 1) amt = 0.0;
	if (w > 0.001 && amt > 0.5) {
		float sd = sign(AU.x); vec3 X = vec3(sd, 0, 0), SH = vec3(sd * 0.185, 1.40, 0.0), EL = vec3(sd * 0.44, 1.40, 0.0); int a = sd > 0.0 ? LA[p] : RA[p], b = sd > 0.0 ? LA[i] : RA[i]; vec3 M = vec3(sd, 1.0, -1.0);
		vec3 u = normalize(mix(normalize(PO[a * 2]), normalize(PO[b * 2]), f) * M + vec3(0.0, 0.05 * hop, 0.0)), g = normalize(mix(normalize(PO[a * 2 + 1]), normalize(PO[b * 2 + 1]), f) * M + vec3(0.0, 0.16 * hop, 0.0));
		u = normalize(mix(X, u, w)); mat3 U = to(X, u), F = to(X, normalize(mix(u, g, AU.y))); vec3 e2 = SH + U * (EL - SH), v1 = SH + U * (v - SH), v2 = e2 + F * (v - EL); v = mix(v1, v2, smoothstep(0.0, 1.0, AU.y)); n = normalize(mix(U * n, F * n, AU.y));
	}
	if (crew && w > 0.001) {                                          // sailors hauling on a line, hand over hand
		float sd = sign(AU.x), a = show_t * 1.9 + s * 20.0 + (sd > 0.0 ? 0.0 : 3.1416), h = sin(a); vec3 X = vec3(sd, 0, 0), SH = vec3(sd * 0.185, 1.40, 0.0), EL = vec3(sd * 0.44, 1.40, 0.0); vec3 u = normalize(vec3(sd * 0.30, 0.10 + 0.50 * h, -0.85)), g = normalize(vec3(-sd * 0.28, 0.55 + 0.45 * h, -0.70));
		u = normalize(mix(X, u, w)); mat3 U = to(X, u), F = to(X, normalize(mix(u, g, AU.y))); vec3 e2 = SH + U * (EL - SH), v1 = SH + U * (v - SH), v2 = e2 + F * (v - EL); v = mix(v1, v2, smoothstep(0.0, 1.0, AU.y)); n = normalize(mix(U * n, F * n, AU.y));
	}
	if (gp > 0 && w > 0.001) {                                        // golf cart riders: hands on the wheel, waving, or holding on
		float sd = sign(AU.x), wv = sin(show_t * 7.0 + s * 20.0); vec3 X = vec3(sd, 0, 0), SH = vec3(sd * 0.185, 1.40, 0.0), EL = vec3(sd * 0.44, 1.40, 0.0), u = vec3(sd * 0.25, -0.62, -0.72), g = vec3(-sd * 0.20, 0.10, -0.95);
		if (gp > 1 && sd > 0.0) { u = vec3(0.55, 0.75, -0.15); g = vec3(0.20 + 0.45 * wv, 0.95, -0.1); } else if (gp == 3) { u = vec3(sd * 0.35, 0.25, -0.85); g = vec3(sd * 0.1, 0.55, -0.80); } u = normalize(u); g = normalize(g);
		u = normalize(mix(X, u, w)); mat3 U = to(X, u), F = to(X, normalize(mix(u, g, AU.y))); vec3 e2 = SH + U * (EL - SH), v1 = SH + U * (v - SH), v2 = e2 + F * (v - EL); v = mix(v1, v2, smoothstep(0.0, 1.0, AU.y)); n = normalize(mix(U * n, F * n, AU.y));
	}
	if (role == 1 && w > 0.001) {                                     // lizard: forearms up like claws, sometimes both arms overhead
		float sd = sign(AU.x), a = show_t * 5.4 + s * 9.0 + (sd > 0.0 ? 0.0 : 3.1416), h = sin(a), hi = smoothstep(0.55, 0.95, INSTANCE_CUSTOM.b); vec3 X = vec3(sd, 0, 0), SH = vec3(sd * 0.185, 1.40, 0.0), EL = vec3(sd * 0.44, 1.40, 0.0); vec3 u = normalize(mix(vec3(sd * 0.62, -0.42 + 0.22 * h, -0.55), vec3(sd * 0.55, 0.85, -0.25), hi)), g = normalize(mix(vec3(sd * 0.10, 0.30 + 0.35 * h, -0.85), vec3(-sd * 0.15 + 0.25 * h, 0.95, -0.35), hi));
		u = normalize(mix(X, u, w)); mat3 U = to(X, u), F = to(X, normalize(mix(u, g, AU.y))); vec3 e2 = SH + U * (EL - SH), v1 = SH + U * (v - SH), v2 = e2 + F * (v - EL); v = mix(v1, v2, smoothstep(0.0, 1.0, AU.y)); n = normalize(mix(U * n, F * n, AU.y));
	}
	if (rig && role != 7 && !pup && w > 0.001) {                                          // 2016: arms at the sides, or one straight up holding an umbrella
		float sd = sign(AU.x), up = sd > 0.0 ? INSTANCE_CUSTOM.r : 0.0, sg = sin(show_t * 5.4 + (sd > 0.0 ? 0.0 : 3.1416)) * 0.35 * INSTANCE_CUSTOM.g; vec3 X = vec3(sd, 0, 0), SH = vec3(sd * 0.185, 1.40, 0.0), EL = vec3(sd * 0.44, 1.40, 0.0);
		vec3 u = normalize(mix(vec3(sd * 0.24, -0.97, sg), vec3(sd * 0.75, 0.0, -0.6), sin(up * 3.1416) * 0.9) * (1.0 - step(0.999, up)) + vec3(sd * 0.10, 1.0, -0.05) * smoothstep(0.4, 1.0, up) * 1.6), g = normalize(mix(vec3(sd * 0.06, -0.97, sg - 0.18), vec3(-sd * 0.05, 1.0, -0.02), up) + vec3(0.0, 0.0, -0.6) * sin(up * 3.1416));
		u = normalize(mix(X, u, w)); mat3 U = to(X, u), F = to(X, normalize(mix(u, g, AU.y))); vec3 e2 = SH + U * (EL - SH), v1 = SH + U * (v - SH), v2 = e2 + F * (v - EL); v = mix(v1, v2, smoothstep(0.0, 1.0, AU.y)); n = normalize(mix(U * n, F * n, AU.y));
	}
	if (pup && rig && w > 0.001) {                                    // later productions: both arms from hanging (0) through straight out (.5) to overhead (1); hems of capes follow at half weight
		float sd = sign(AU.x), up = INSTANCE_CUSTOM.r, sg = sin(show_t * 5.4 + (sd > 0.0 ? 0.0 : 3.1416)) * 0.35 * INSTANCE_CUSTOM.g, a = (up - 0.5) * 3.0, q = 0.06 * sin(show_t * 1.3 + sd + s * 20.0); vec3 X = vec3(sd, 0, 0), SH = vec3(sd * 0.185, 1.40, 0.0), EL = vec3(sd * 0.44, 1.40, 0.0);
		vec3 u = normalize(vec3(sd * (cos(a) + 0.10), sin(a) + q - 0.42 * max(cos(a), 0.0) * (0.7 + 0.6 * hash1(s + sd)), sg - 0.22)), g = normalize(vec3(sd * (cos(a) * 0.92 + 0.02 - 0.38 * max(cos(a), 0.0)), sin(a) * 1.05 + q * 2.0 + 0.85 * max(cos(a), 0.0) * (0.5 + 0.7 * hash1(s + 3.0 + sd)), sg - 0.22 - 0.35 * max(cos(a), 0.0))); u = normalize(mix(X, u, w)); mat3 U = to(X, u), F = to(X, normalize(mix(u, g, AU.y))); vec3 e2 = SH + U * (EL - SH), v1 = SH + U * (v - SH), v2 = e2 + F * (v - EL); v = mix(v1, v2, smoothstep(0.0, 1.0, AU.y)); n = normalize(mix(U * n, F * n, AU.y));
	}
	if (role == 7 && w > 0.001) {                                     // Tela: arms out like a dancer, or hanging by her left hand from the wire
		float sd = sign(AU.x), hg = sd > 0.0 ? INSTANCE_CUSTOM.r : 0.0, g1 = sin(show_t * 1.5 + sd * 0.8) * 0.18; vec3 X = vec3(sd, 0, 0), SH = vec3(sd * 0.185, 1.40, 0.0), EL = vec3(sd * 0.44, 1.40, 0.0); vec3 u = normalize(mix(vec3(sd * 0.90, 0.42 + g1, -0.22), vec3(0.10, 1.0, 0.0), hg)), g = normalize(mix(vec3(sd * 0.72, 0.68 + g1, -0.12), vec3(0.04, 1.0, 0.0), hg));
		u = normalize(mix(X, u, w)); mat3 U = to(X, u), F = to(X, normalize(mix(u, g, AU.y))); vec3 e2 = SH + U * (EL - SH), v1 = SH + U * (v - SH), v2 = e2 + F * (v - EL); v = mix(v1, v2, smoothstep(0.0, 1.0, AU.y)); n = normalize(mix(U * n, F * n, AU.y));
	}
	if (rig || role == 1) amt = INSTANCE_CUSTOM.g * 0.8;
	if ((gp == 1 || gp == 2) && UV2.x > 0.001) { vec3 hip = vec3(v.x > 0.0 ? 0.09 : -0.09, 0.92, 0.0), knee = vec3(hip.x * 1.2, 0.50, -0.02); float kw = smoothstep(0.57, 0.43, VERTEX.y); rx(v, n, knee, -1.25 * kw); rx(v, n, hip, 1.42 * UV2.x); }
	if (crew) rx(v, n, vec3(0.0, 0.05, 0.0), 0.10 + 0.07 * sin(show_t * 1.9 + s * 20.0));
	float side = v.x > 0.0 ? 0.0 : 1.0, on = mod(floor(beat), 2.0) == side ? 1.0 : 0.0, L = on * sin(fr * 3.1416) * 0.62 * amt, c = 0.20 * hop * amt + 0.10 + (role == 1 ? INSTANCE_CUSTOM.r * 0.85 : 0.0);     // march step with bent knees
	if (UV2.x > 0.001) { vec3 hip = vec3(v.x > 0.0 ? 0.09 : -0.09, 0.92, 0.0), knee = vec3(hip.x * 1.2, 0.50, -0.02); float kw = smoothstep(0.57, 0.43, VERTEX.y); rx(v, n, knee, -(L * 1.75 + c * 2.0) * kw); rx(v, n, hip, (L + c) * UV2.x); }
	if (UV2.y > 0.2 && UV2.y < 0.3 && amt > 0.01) {                     // a skirt rides over the lifted knee instead of letting it through
		for (int e = 0; e < 2; e++) { float hx = e == 0 ? 0.10 : -0.10, A = ((mod(floor(beat), 2.0) == float(e) ? 1.0 : 0.0) * sin(fr * 3.1416) * 0.62 * amt + c), d = clamp(0.92 - VERTEX.y, 0.0, 0.42 * cos(A)), reach = d * tan(A) + 0.085, side_k = exp(-pow((VERTEX.x - hx) / 0.15, 2.0)); if (VERTEX.z < 0.06) v.z = min(v.z, mix(v.z, -reach, side_k * smoothstep(0.06, -0.05, VERTEX.z))); }
	}
	if (pup && UV2.x > 0.001 && abs(INSTANCE_CUSTOM.b) > 0.01 && VERTEX.x * INSTANCE_CUSTOM.b > 0.0) rx(v, n, vec3(sign(v.x) * 0.09, 0.92, 0.0), abs(INSTANCE_CUSTOM.b) * 1.35 * UV2.x);
	else if (VERTEX.y < 1.0 && w < 0.001) { float t = (1.0 - VERTEX.y) * amt; v.x += sin(beat * 3.1416 - 1.1) * 0.16 * t * t; v.z += cos(beat * 3.1416 - 0.8) * 0.10 * t * t; }     // skirts lag behind the hips
	v.y -= 0.85 * (1.0 - cos(c)); float hipk = smoothstep(0.35, 0.95, VERTEX.y) * (1.0 - 0.6 * smoothstep(1.05, 1.5, VERTEX.y)), sway = sin(beat * 3.1416); v.x += sway * 0.075 * hipk * amt;
	ry(v, n, sway * 0.22 * smoothstep(0.7, 1.4, VERTEX.y) * amt); if (VERTEX.y > 1.46 && w < 0.001) rx(v, n, vec3(0.0, 1.45, 0.0), 0.05 + 0.12 * hop + (i == 12 || i == 13 ? 0.10 * sin(show_t * 24.0) : 0.0));
	if (role == 1 && (VERTEX.y > 0.96 || w > 0.001)) { float lean = INSTANCE_CUSTOM.r * 0.75; rx(v, n, vec3(0.0, 0.95 - 0.85 * (1.0 - cos(c)), 0.0), -lean); if (VERTEX.y > 1.46 && w < 0.001) rx(v, n, vec3(0.0, 0.95 - 0.85 * (1.0 - cos(c)) + 0.5 * cos(lean), -0.5 * sin(lean)), lean * 0.8); }
	if (role == 7) {                                                  // riding side-saddle, or legs trailing in a long split
		float sit = INSTANCE_CUSTOM.b, sd = VERTEX.x > 0.0 ? 1.0 : -1.0; if (UV2.x > 0.001) { vec3 hip = vec3(sd * 0.09, 0.92, 0.0), knee = vec3(sd * 0.108, 0.50, -0.02); float kw = smoothstep(0.57, 0.43, VERTEX.y); rx(v, n, knee, (-1.35 * sit - (sd > 0.0 ? 0.9 : 0.15) * (1.0 - sit) * INSTANCE_CUSTOM.r) * kw); rx(v, n, hip, (1.45 * sit + (sd > 0.0 ? 0.75 : -0.45 + 0.12 * sin(show_t * 1.6)) * (1.0 - sit) * INSTANCE_CUSTOM.r) * UV2.x); }
		else if (VERTEX.y < 0.98 && w < 0.001) rx(v, n, vec3(0.0, 0.94, 0.0), 0.95 * sit * smoothstep(0.98, 0.78, VERTEX.y));
	}
	float spin = rig || role == 1 ? 0.0 : i == 6 ? f * 3.1416 : i == 7 ? 3.1416 * (1.0 + f) : 0.0; ry(v, n, spin * amt); v.x += 0.30 * sin(beat * 0.7854) * (rig || role == 1 ? 0.0 : amt);
	wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * n); lp = VERTEX; seed = s; fc = UV2.y; fid = clamp(int(-UV2.x - 0.5), 0, 19); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
// What vertex colours are too coarse for: prints, lettering, trim
vec3 costume(vec3 c, int r, float s) {
	float an = atan(lp.x, -lp.z);
	if (r == 12 && fc < 0.5) {                                         // 2025 ice cream man: white coverall, red bow tie, red lettering on the back
		if (lp.y > 1.435 && lp.y < 1.475 && lp.z < 0.0 && abs(lp.x) < 0.062) c = vec3(0.62, 0.02, 0.03); if (lp.z < -0.05 && abs(lp.x) < 0.006 && lp.y > 0.75 && lp.y < 1.43) c *= 0.45; if (abs(lp.y - 0.965) < 0.012 && abs(lp.x) < 0.24) c *= 0.7;
		if (lp.z > 0.05 && abs(lp.x) < 0.105 && lp.y > 1.17 && lp.y < 1.36) { vec2 q = vec2(lp.x * 60.0, (lp.y - 1.17) * 21.0); if (fract(q.y) > 0.25 && hash1(floor(q.x) + floor(q.y) * 13.0) > 0.35) c = vec3(0.70, 0.03, 0.03); }
	}
	if (r == 13 && fc < 0.5) {                                         // Fishman's dress: rings; red cloth with dark rings in 2019, dark cloth with red rings otherwise
		if (lp.y > 0.42 && lp.y < 1.42 && abs(lp.x) < 0.40) { vec2 q = vec2(an * 0.22 / 0.155, lp.y / 0.165); q.x += 0.5 * mod(floor(q.y), 2.0); float d = length((fract(q) - 0.5) * vec2(0.155, 0.165)); vec3 ring = c.r > c.b * 2.5 ? vec3(0.10, 0.06, 0.05) : vec3(0.62, 0.03, 0.05); if (d < 0.052 && d > 0.022) c = ring; }
	}
	if (r == 20 && fc < 0.5 && c.b > c.r * 1.8) {                      // 2025: red rings on navy cloth and helmet
		bool hd = lp.y > 1.47; float R0 = hd ? 0.155 : 0.20, da = hd ? 1.257 : 1.047, dz = hd ? 0.165 : 0.235, rr = hd ? 0.047 : 0.062, row = floor(lp.y / dz + 0.5), aa = an + mod(row, 2.0) * da * 0.5, d = length(vec2((aa - floor(aa / da + 0.5) * da) * R0, lp.y - row * dz)); if (d < rr && d > rr * 0.46) c = vec3(0.787, 0.010, 0.033);
	}
	if (r == 22 && fc < 0.5 && c.b > c.r * 1.12 && c.b < c.r * 2.2) {   // 2010: red rings on a grey-blue dress
		float row = floor(lp.y / 0.150 + 0.5), aa = an + mod(row, 2.0) * 0.45, d = length(vec2(lp.x + 0.075 * mod(row, 2.0) - floor((lp.x + 0.075 * mod(row, 2.0)) / 0.15 + 0.5) * 0.15, lp.y - row * 0.150)); if (abs(lp.x) > 0.21 || lp.y > 1.41) d = 1.0; if (d < 0.052 && d > 0.024) c = vec3(0.55, 0.035, 0.03);
	}
	if (r == 21 && fc < 0.5) { float f = sin(lp.y * 240.0 + sin(an * 23.0 + lp.y * 31.0) * 3.0) * sin(an * 41.0 + lp.x * 90.0 + sin(lp.y * 52.0) * 2.5), g = sin(lp.y * 47.0 + sin(an * 9.0) * 2.0) * sin(an * 13.0 + lp.x * 35.0 + lp.y * 19.0); c *= clamp(0.86 + 0.08 * f + 0.08 * g, 0.25, 1.1); }     // shaggy white fur
	if (r == 14 && fc < 0.5 && abs(lp.x) < 0.64 && lp.y > 0.92 && lp.y < 1.47) c = fract(an * 5.1) < 0.5 || abs(lp.x) > 0.30 && fract(lp.x * 34.0) < 0.5 ? vec3(0.42, 0.02, 0.04) : vec3(0.78, 0.76, 0.70);      // barbershop stripes
	if (r == 15 && fc < 0.5 && lp.z < 0.0) { if (abs(lp.x) < 0.007 && lp.y > 0.5 && lp.y < 1.42) c *= 0.4; if (abs(lp.x) < 0.035 && lp.y > 1.30 && lp.y < 1.46) c = vec3(0.05, 0.06, 0.10); if (abs(abs(lp.x) - 0.105) < 0.040 && abs(lp.y - 0.86) < 0.004) c *= 0.4; }   // lab coat
	if (r == 16 && fc < 0.5 && lp.y > 0.94 && lp.y < 1.47 && lp.z < 0.0) { if (abs(lp.x) < 0.075 && fract(lp.y * 15.0) < 0.22) c = vec3(0.75); if (abs(abs(lp.x) - 0.085) < 0.006) c = vec3(0.75); if (abs(lp.y - 0.98) < 0.02) c = vec3(0.75); }                                       // band uniform
	if (r == 17 && fc < 0.5 && lp.y > 0.10 && lp.y < 1.47) { float cr = sin(lp.y * 88.0 + sin(an * 7.0 + lp.y * 23.0) * 2.4) * sin(an * 9.0 - lp.y * 41.0); c *= 0.92 + 0.16 * cr; for (int s = 0; s < 5; s++) if (abs(lp.y - (0.30 + float(s) * 0.24)) < 0.0035) c *= 0.45; if (abs(abs(lp.x) - 0.10) < 0.016 && lp.y > 1.0) c = vec3(0.03); }                         // silver space suit, black harness
	if (r == 11 && fc < 0.5 && lp.y < 1.44) c *= 0.72 + 0.42 * smoothstep(-0.7, 0.7, sin(an * 9.0 + sin(lp.y * 3.0) * 1.2));      // hanging folds
	if (r == 18 && fc < 0.5) { if (lp.z < -0.03 && abs(lp.x) < 0.006 && lp.y > 0.86 && lp.y < 1.44) c *= 0.45; if (abs(lp.y - 0.975) < 0.016 && abs(lp.x) < 0.22) c *= 0.62; if (lp.z < -0.05 && abs(abs(lp.x) - 0.085) < 0.045 && (abs(lp.y - 1.30) < 0.004 || abs(lp.y - 1.22) < 0.004)) c *= 0.55; c *= 0.93 + 0.10 * sin(lp.y * 23.0 + sin(lp.x * 19.0) * 2.0) * sin(lp.x * 15.0 + lp.y * 7.0); }     // boiler suit: zip, belt seam, pockets
	return c;
}
// What the band wears, after their stage clothes of December 2025 and 2026 (docs/REFERENCES.md): red plaid overshirt, grey tee, dark flowered shirt, the ringed dress
float bar_(float x, float w) { return smoothstep(w, w - 0.10, abs(fract(x) - 0.5) * 2.0); }
vec3 clothes(vec3 c) {
	float w = length(fwidth(lp)), fine = smoothstep(0.004, 0.0008, w), an = atan(lp.x, -lp.z); bool front = lp.z < 0.0; float ax = abs(lp.x);
	if (c.r > c.b * 1.25) return c;                                    // skin
	if (play == 3) { vec2 q = vec2((lp.x * 1.05 + (front ? 0.0 : 0.075)) / 0.150, lp.y / 0.155); q.x += 0.5 * mod(floor(q.y), 2.0); float d = length((fract(q) - 0.5) * vec2(0.150, 0.155)); c = vec3(0.42, 0.030, 0.050); return mix(c, vec3(0.42, 0.47, 0.55), smoothstep(0.050, 0.048, d) * smoothstep(0.021, 0.023, d)) * (0.94 + 0.10 * fine * sin(lp.x * 2200.0) * sin(lp.y * 2200.0)); }
	if (lp.y < 0.94) {                                                 // trousers
		float tw = sin((lp.y + lp.x + lp.z) * 1500.0) * fine; c *= 0.88 + 0.12 * tw; if (play != 4) { c *= 0.78 + 0.55 * exp(-pow((ax - 0.095) / 0.05, 2.0)) * (front ? 1.0 : 0.4) * smoothstep(0.30, 0.60, lp.y) + 0.15 * hash1(floor(lp.y * 220.0) + floor(an * 60.0) * 7.0) * fine; if (abs(abs(an) - 1.57) < 0.02 && lp.y > 0.12) c *= 0.55; }
		if (front && ax < 0.005 && lp.y > 0.80) c *= 0.45; if (abs(lp.y - 0.125) < 0.004) c *= 0.6; return c;
	}
	if (abs(lp.y - 0.955) < 0.016 && ax < 0.24) return vec3(0.030, 0.018, 0.010) + (ax < 0.022 && front ? vec3(0.35, 0.32, 0.25) : vec3(0.0));
	if (play == 1) {                                                   // the overshirt hangs open over a pale tee
		float open = 0.050 + 0.030 * smoothstep(1.35, 0.98, lp.y) + 0.004 * sin(lp.y * 17.0), lap = 0.034 * smoothstep(1.24, 1.40, lp.y); if (front && ax < open && ax < 0.13) { float sh = smoothstep(open - 0.016, open, ax); return vec3(0.50, 0.53, 0.56) * (0.96 + 0.05 * fine * sin(lp.y * 2400.0)) * (1.0 - 0.55 * sh) * (lp.y > 1.436 ? 0.80 : 1.0); }
		vec2 q = ax > 0.21 ? vec2(lp.z + lp.x * 0.5, lp.y + ax * 0.5) : vec2(lp.x - 0.35 * lp.z, lp.y); q /= 0.082; if (front && ax < open + lap && lp.y > 1.24) q = q.yx * vec2(1.0, 1.3) + 0.2;
		vec3 red = vec3(0.36, 0.045, 0.030); float gx = bar_(q.x, 0.42), gy = bar_(q.y, 0.42), lx = bar_(q.x + 0.5, 0.10) + bar_(q.x + 0.32, 0.06) * 0.6, ly = bar_(q.y + 0.5, 0.10) + bar_(q.y + 0.32, 0.06) * 0.6; c = mix(red, vec3(0.045, 0.030, 0.055), 0.42 * (gx + gy)); c = mix(c, vec3(0.55, 0.47, 0.42), 0.36 * min(lx + ly, 1.4)); c *= 0.93 + 0.10 * sin((lp.x + lp.y) * 1900.0) * fine;
		if (front && (abs(ax - open) < 0.0016 || abs(ax - open - lap) < 0.0016 && lp.y > 1.24)) c *= 0.4; if (front && abs(ax - 0.115) < 0.040 && lp.y > 1.20 && lp.y < 1.31) { float e = min(0.040 - abs(ax - 0.115), min(lp.y - 1.20, 1.31 - lp.y)); if (e < 0.0018 || abs(lp.y - 1.283) < 0.0014) c *= 0.5; } return c;
	}
	if (play == 4) {                                                   // small pale and rose flowers on black
		vec2 q = vec2(ax > 0.21 ? lp.z * 1.2 + lp.x : an * mix(0.17, 0.10, smoothstep(1.34, 1.46, lp.y)), lp.y) * 24.0; q.x += 0.5 * mod(floor(q.y), 2.0); vec2 id = floor(q), g = fract(q) - 0.5; float r = hash1(id.x * 3.7 + id.y * 11.3); g += (vec2(r, fract(r * 7.7)) - 0.5) * 0.35; float d = length(g), a = atan(g.y, g.x) + r * 6.0, pet = 0.30 * (0.62 + 0.38 * abs(cos(a * 2.5))) * (0.7 + 0.4 * r); vec3 f = mix(vec3(0.42, 0.10, 0.13), vec3(0.45, 0.40, 0.38), step(0.55, fract(r * 5.3)));
		c = mix(c, f, smoothstep(pet + 0.03, pet - 0.03, d) * smoothstep(0.012, 0.003, w)); c = mix(c, vec3(0.40, 0.26, 0.05), smoothstep(0.07, 0.05, d)); vec2 lf = g - vec2(0.30, -0.18); if (abs(lf.x) + abs(lf.y) * 2.4 < 0.12) c = vec3(0.05, 0.11, 0.05);
		if (front && ax < 0.10) { if (abs(ax - 0.017) < 0.0012) c *= 0.5; float b = abs(fract(lp.y / 0.082) - 0.5) * 0.082; if (length(vec2(lp.x, b)) < 0.0055) c = vec3(0.30, 0.28, 0.26); } return c;
	}
	c *= 0.93 + 0.10 * fine * sin(lp.x * 1900.0) * sin(lp.y * 1900.0) + 0.05 * sin(lp.x * 310.0 + sin(lp.y * 90.0)) * sin(lp.y * 270.0) * fine;         // a plain grey tee
	return c;
}
void fragment() {
	vec2 st = vec2(0.5, 1.0); bool lock = fc > 1.5; if (lock) { st = fc > 9.5 ? strands(huv) : lock_at(huv, int(fc - 1.5)); if (st.y < (fc > 9.5 ? mix(0.34, 0.60, ragged(FRAGCOORD.xy)) : mix(0.16, 0.62, ragged(FRAGCOORD.xy))) * (1.0 - 0.045 * min(length(CAMERA_POSITION_WORLD - wp), 14.0))) discard; }
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (!FRONT_FACING && fc < 0.5) n = -n; float cloth_ao = 1.0; if (lock) n = normalize(n + (st.x - 0.5) * (fc > 9.5 ? 0.5 : 0.9) * vec3(0.0, 1.0, 0.0)); else if (fc < 0.5) { float fh = folds(lp, seed) * (lp.y < 0.93 ? 0.8 : 1.25) * (play > 0 ? 1.7 : 1.0) + (COLOR.r > COLOR.b * 1.7 ? 0.0 : play > 0 ? 0.9 : 0.55) * creases(lp, seed) + (play > 0 ? 0.0011 * sin(lp.y * 74.0 + sin(lp.x * 40.0 + lp.z * 30.0) * 2.0) * smoothstep(0.12, 0.24, abs(lp.x)) : 0.0); n = bump(n, wp, role == 21 ? fh + 0.006 * sin(lp.y * 130.0 + lp.z * 60.0) * sin(lp.x * 110.0 + lp.y * 40.0) : fh); cloth_ao = clamp(0.93 + fh * 45.0, 0.6, 1.1); } float k = max(dot(n, normalize(vec3(0.15, 0.75, 1.0))), 0.0), b = max(dot(n, normalize(vec3(-0.3, 0.6, -1.0))), 0.0); vec3 c = COLOR.rgb; if (golf) {                              // polo shirts, plaid trousers, bright socks, white caps
		float a = hash1(seed + 1.0), b2 = hash1(seed + 5.0); vec3 sh = a < 0.2 ? vec3(0.75) : a < 0.38 ? vec3(0.10, 0.50, 0.08) : a < 0.55 ? vec3(0.80, 0.62, 0.05) : a < 0.7 ? vec3(0.70, 0.12, 0.25) : a < 0.85 ? vec3(0.08, 0.28, 0.62) : vec3(0.45, 0.75, 0.80); vec3 sk = mix(vec3(0.62, 0.36, 0.24), vec3(0.20, 0.10, 0.06), hash1(seed + 8.0) * hash1(seed + 8.0));
		if (fc > 0.4 && fc < 0.6) c = b2 < 0.6 ? vec3(0.78) : sh; else if (fc < 0.5) { if (lp.y > 1.46) c = sk; else if (lp.y > 0.96) c = abs(lp.x) > 0.36 ? sk : (a > 0.5 ? mix(sh, vec3(0.8), step(0.55, fract(lp.y * 9.0))) : sh) * (lp.z < -0.05 && abs(lp.x) < 0.012 && lp.y > 1.28 ? 0.5 : 1.0); else if (lp.y > 0.42) { vec3 p1 = b2 < 0.35 ? vec3(0.55, 0.07, 0.06) : b2 < 0.7 ? vec3(0.62, 0.60, 0.52) : vec3(0.06, 0.16, 0.42); float q = step(0.62, fract(lp.y * 11.0)) + step(0.62, fract((lp.x + lp.z) * 11.0)); c = mix(p1, vec3(0.80, 0.78, 0.68), q * 0.38); } else if (lp.y > 0.10) c = mix(vec3(0.78), sh, step(0.5, fract(lp.y * 12.0))); else c = vec3(0.7); }
		else c = mix(c, sk * 1.15, 0.6);
	}
	if (suit) {                                                       // white shirt and red tie in the coat's opening, black cloth over the face
		c = vec3(0.085, 0.088, 0.105) * (0.75 + 0.35 * sin(lp.x * 26.0 + sin(lp.y * 9.0) * 1.2)); float op = 0.068 * smoothstep(1.02, 1.40, lp.y); if (fc < 0.5 && lp.z < 0.0 && lp.y > 1.02 && lp.y < 1.475 && abs(lp.x) < op) c = abs(lp.x) < 0.020 + 0.010 * smoothstep(1.30, 1.08, lp.y) || lp.y > 1.455 ? vec3(0.62, 0.02, 0.02) : vec3(0.56);
		if (fc < 0.5 && lp.z < 0.0 && lp.y > 1.02 && lp.y < 1.46 && abs(abs(lp.x) - op - 0.020) < 0.018) c = vec3(0.13, 0.13, 0.15); if (fc < 0.5 && lp.z < -0.02 && lp.y < 1.02 && lp.y > 0.50 && abs(lp.x) < 0.006) c *= 0.3; if (abs(lp.x) > 0.605 && abs(lp.x) < 0.650) c = vec3(0.60); else if (abs(lp.x) >= 0.650) c = vec3(0.42, 0.25, 0.17); if (fc > 0.5) c = vec3(0.085) * (0.8 + 0.5 * sin(lp.y * 160.0 + sin(lp.x * 40.0) * 2.0)); if (lp.y > 1.66 && lp.y < 1.695 && fc < 0.5) c = vec3(0.03);
	}
	if (role == 1) {                                                  // painted scales, pale belly, orange eyes with a slit
		float sc = sin(lp.x * 95.0 + lp.y * 60.0) * sin(lp.y * 95.0 - lp.x * 50.0 + lp.z * 60.0); if (fc < 0.5) { c *= 0.78 + 0.34 * smoothstep(-0.2, 0.5, sc); c = mix(c, vec3(0.06, 0.14, 0.02), 0.6 * step(0.72, sin(lp.y * 23.0 + sin(lp.x * 14.0) * 2.0) * sin(lp.x * 17.0 + lp.z * 19.0 + 1.0))); if (lp.z < -0.06 && abs(lp.x) < 0.10 && lp.y > 0.85 && lp.y < 1.42) c = mix(vec3(0.46, 0.52, 0.18), c, 0.25 + 0.4 * step(0.8, fract(lp.y * 16.0))); }
		if (lp.y > 1.63 && fc < 0.5) { vec3 e = vec3(abs(lp.x) - 0.118, lp.y - 1.855, lp.z + 0.072); if (length(e) < 0.040) c = abs(lp.z + 0.078) < 0.010 ? vec3(0.01) : vec3(0.85, 0.45, 0.04); if (lp.z < -0.06 && abs(lp.y - 1.712 - 0.10 * lp.x * lp.x) < 0.007) c = vec3(0.02, 0.03, 0.01); if (length(vec2(abs(lp.x) - 0.035, lp.y - 1.752)) < 0.010 && lp.z < -0.28) c = vec3(0.02); if (lp.y < 1.705) c = mix(c, vec3(0.50, 0.55, 0.22), 0.6); }
	}
	if (role == 2 || role == 4) {                                     // open plaid shirt over a tee
		if (fc < 0.5 && lp.y > 0.86 && lp.y < 1.47) { if (lp.z < -0.03 && abs(lp.x) < 0.055 + 0.02 * lp.y && lp.y > 0.93) c = role == 2 ? vec3(0.62) : vec3(0.03); else c = c * (0.55 + 0.75 * step(0.45, fract(lp.y * 11.0)) * step(0.45, fract((lp.x + lp.z) * 11.0))) + vec3(0.10, 0.08, 0.06) * step(0.86, fract(lp.y * 11.0)); }
		if (role == 2 && fc < 0.5 && lp.y < 0.52 && lp.y > 0.27) c = vec3(0.62, 0.40, 0.30);   // shorts
	}
	if (role == 3 && fc < 0.5) { if (lp.y > 0.27 && lp.y < 1.44 && abs(lp.x) < 0.17 && lp.z < 0.0) { c = vec3(0.36); vec2 q = vec2(lp.x, lp.y - 1.16); if (abs(q.x) + max(-q.y, 0.0) * 0.8 < 0.085 && q.y < 0.10) c = vec3(0.60, 0.48, 0.05); if (abs(lp.y - 0.97) < 0.022) c = vec3(0.13, 0.07, 0.03); } else if (abs(lp.x) > 0.16 || lp.y > 1.44) c = vec3(0.075) * (0.7 + 0.7 * step(0.0, sin(lp.x * 190.0) * sin(lp.y * 190.0))); }
	if (role == 5 && fc < 0.5) {                                      // knee-length maroon tunic over dark skirts with a blue side stripe
		if (lp.y > 0.52 && lp.y < 1.47 && abs(lp.x) < 0.30) { c = vec3(0.145, 0.006, 0.020) * (0.8 + 0.3 * sin(atan(lp.x, lp.z) * 9.0) * smoothstep(1.0, 0.6, lp.y)); if (lp.y < 0.55 || (lp.z < 0.0 && abs(lp.x) < 0.007)) c = vec3(0.03, 0.01, 0.015); if (abs(lp.y - 0.98) < 0.025) c = vec3(0.02); if (lp.y > 1.42) c = vec3(0.02, 0.015, 0.02); } else if (lp.y <= 0.52) c = abs(abs(atan(lp.x, -lp.z)) - 1.15) < 0.10 ? vec3(0.04, 0.07, 0.42) : vec3(0.016, 0.016, 0.030);
	}
	if (role == 6) {                                                  // white fleece suit, crossed black straps and belt, red-brown crest
		c *= 0.80 + 0.22 * sin(lp.x * 110.0) * sin(lp.y * 105.0 + lp.z * 90.0); if (fc < 0.5) { if (lp.y > 0.95 && lp.y < 1.47 && abs(lp.x) < 0.17 && min(abs(lp.x - (lp.y - 1.20) * 0.62), abs(lp.x + (lp.y - 1.20) * 0.62)) < 0.017) c = vec3(0.012); if (abs(lp.y - 0.965) < 0.020 && abs(lp.x) < 0.24) c = vec3(0.012); if (lp.y > 1.715 && abs(lp.x) < 0.062) c = vec3(0.30, 0.035, 0.022); }
		if (fc > 0.5) c = mix(c, vec3(0.10, 0.05, 0.03), step(0.026, abs(lp.x)) * step(abs(lp.y - 1.605 + abs(lp.x) * 0.3), 0.017));
	}
	if (role == 7 && fc < 0.5 && lp.y > 0.60 && lp.y < 1.405 && abs(lp.x) < 0.30 && c.b > c.r) { float sq = hash1(dot(floor(vec3(lp.xy, lp.z) * 85.0), vec3(1.0, 57.0, 113.0))); if (lp.y < 0.98) c = mix(c, vec3(0.35, 0.62, 0.72), 0.7 * step(0.55, fract(atan(lp.x, -lp.z) * 1.6))); c = c * 0.75 + vec3(0.5, 0.8, 0.9) * step(0.90, sq) * (0.5 + 0.5 * sin(show_t * 9.0 + sq * 300.0)); }
	if (role == 10 && fc < 0.5) { if (abs(lp.y - 0.97) < 0.026 && abs(lp.x) < 0.24) c = vec3(0.10, 0.05, 0.02); if (lp.z < 0.0 && lp.y > 0.97 && lp.y < 1.46 && abs(abs(lp.x) - 0.055 - 0.05 * (lp.y - 1.0)) < 0.010) c *= 0.45; }
	if (role >= 11) c = costume(c, role, seed);
	bool bare = fc < 0.5 && !lock && c.r > c.b * 1.7 && c.r > 0.2 && play > 0; if (play > 0 && fc < 0.5 && lp.y < 1.50) c = clothes(c);
	bool gear = fc > 0.65 && fc < 0.9; int gm = int(fc * 20.0 - 13.5); if (gear && (gm == 1 || gm == 2)) c *= wood_grain(gm == 1 ? vec2(dot(lp, vec3(-0.885, 0.450, -0.12)), dot(lp, vec3(0.454, 0.888, 0.0))) : lp.xy);
	if (crew) { if (fc > 0.4 && fc < 0.6) c = vec3(0.03, 0.03, 0.035) * (0.8 + 0.4 * sin(atan(lp.x, lp.z) * 46.0)); else if (fc < 0.5 && lp.y > 0.10 && lp.y < 1.47 && abs(lp.x) < 0.655) c = vec3(0.50, 0.018, 0.050) * (abs(lp.y - 0.98) < 0.022 ? 0.35 : 1.0); else if (lp.y <= 0.10) c = vec3(0.03); }
	if (lock) c = hair_look(golf || crew || suit || role == 1 ? vec3(0.07, 0.045, 0.03) : mix(COLOR.rgb, vec3(dot(COLOR.rgb, vec3(0.45, 0.40, 0.15))), 0.30), st.x); else if (fc > 0.9 && !suit && role != 6) { float wet; c = draw_face(c, vec3(lp.x, lp.y - 1.60, -lp.z - 0.02), seed, vec3(0.10, 0.06, 0.03), fid == 0 || fid == 6 || fid == 8 || fid == 9 || fid == 13, golf ? 1.0 : amount, fid, lp, wp, n, wet); k = max(dot(n, normalize(vec3(0.15, 0.75, 1.0))), 0.0); b = max(dot(n, normalize(vec3(-0.3, 0.6, -1.0))), 0.0); } else c *= cloth_ao;
	bool skinny = fc > 0.9 && fc < 1.5 || bare;
	if (play == 0 && !suit && (fc > 0.9 && fc < 1.5 || fc < 0.5 && abs(lp.x) > 0.64 && c.r > c.b * 1.4)) c *= 1.0 + 1.5 * smoothstep(0.17, 0.04, dot(c, vec3(0.3, 0.6, 0.1)));      // dark skin is exposed for, so a face stays a face under colored light
	if (role > 0 && play == 0) c *= role == 1 ? 2.0 : lock ? 1.0 : fc > 0.9 ? 1.05 : 1.35; if (suit) c += vec3(0.10) * pow(1.0 - max(dot(n, v), 0.0), 2.0);
	if (lock && fc < 9.5) n = normalize(mix(n, normalize(v + vec3(0.0, 0.6, 0.0)), 0.45));
	vec3 l = stage_light(wp, n) * (1.0 + 0.6 * ship) * 1.15 + (play == 0 ? vec3(0.16) * (0.3 + 0.7 * stage_power) : vec3(0.0));
	if (skinny) { vec3 l2 = stage_light(wp, normalize(n + 0.55 * normalize(wn))); l = vec3(mix(l.r, l2.r, 0.7) * 1.02 + 0.01, l.g, l.b); l = mix(l, vec3(dot(l, vec3(0.35, 0.50, 0.15))), 0.42); }
	if (fc > 9.5) l = mix(l, vec3(dot(l, vec3(0.35, 0.50, 0.15))), 0.38);      // pale hair keeps some of its own color under a colored lamp
	vec3 vr = reflect(-v, n); float ed = pow(1.0 - max(dot(n, v), 0.0), 3.0), h1_ = max(dot(vr, normalize(vec3(0.32, 0.55, 1.0))), 0.0), h2_ = max(dot(vr, normalize(vec3(-0.70, 0.50, -0.55))), 0.0), h3_ = max(dot(vr, normalize(vec3(0.70, 0.50, -0.55))), 0.0), on = 0.10 + 0.90 * stage_power; vec3 shine = vec3(0.0);
	if (gear) { float met = gm == 3 && COLOR.r > 0.2 ? 1.0 : 0.0; float dull = met < 0.5 && max(COLOR.r, max(COLOR.g, COLOR.b)) < 0.09 ? 1.0 : 0.0; vec3 en = room(vr, met > 0.5 ? 0.45 : mix(0.14, 0.9, dull)) * mix(fres(n, v, 0.05), 0.65, met) * (1.0 - 0.85 * dull); shine = en * mix(vec3(1.0), c * 1.4, met) + (vec3(1.0, 0.95, 0.88) * pow(h1_, 60.0) * 1.1 + stage_col.rgb * pow(h2_, 40.0) + stage_b.rgb * pow(h3_, 40.0)) * on * 0.8 * (1.0 - 0.9 * dull); }
	else if (lock) shine = (vec3(1.0, 0.92, 0.82) * pow(h1_, 7.0) * 0.30 + (stage_col.rgb * pow(h2_, 5.0) + stage_b.rgb * pow(h3_, 5.0)) * 0.55) * on * (0.2 + 1.6 * st.x * st.x) * (0.25 + 1.5 * c) * (fc > 9.5 ? 1.0 : 0.10);
	else if (skinny) shine = (vec3(1.0, 0.92, 0.82) * pow(h1_, 16.0) * 0.16 + (stage_col.rgb * pow(h2_, 10.0) + stage_b.rgb * pow(h3_, 10.0)) * 0.22) * on;
	shine += edge_col(n) * ed * on * (gear ? 0.15 * (max(COLOR.r, COLOR.g) < 0.09 ? 0.2 : 1.0) : lock ? (fc > 9.5 ? 0.25 : 0.08) : 0.42) * (0.25 + c) * smoothstep(-0.5, 0.6, n.y + abs(n.x) * 0.6);
	l += (glass.rgb * 0.7 + vec3(0.35)) * (0.25 + 0.75 * k) * glass.a * 1.3;
	vec3 o = c * l + shine; o /= 1.0 + 0.30 * max(o.r, max(o.g, o.b)); ALBEDO = haze(o, length(CAMERA_POSITION_WORLD - wp), wp);
}
