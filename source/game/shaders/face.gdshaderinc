// Faces: skin, relief, brows, lashes and eyes unrolled round full-detail sculpted heads (tools/cast.py), looked up from the head's rest position, so a light mesh keeps a real face.
global uniform sampler2D face_skin; global uniform sampler2D face_relief; global uniform sampler2D face_marks; global uniform sampler2D band_skin; global uniform sampler2D band_relief; global uniform sampler2D band_marks;
float h1(float n) { return fract(sin(n * 91.345) * 47453.5453); }
const float LIPS[20] = float[](-0.0738, -0.0596, -0.0621, -0.0515, -0.0717, -0.0663, -0.0691, -0.0611, -0.0703, -0.0748, -0.0618, -0.0689, -0.0573, -0.0716, -0.0640, -0.0743, -0.0718, -0.0758, -0.0738, -0.0671);     // where each head's lips meet
// How far a mouth is open while singing, 0..1. Generic syllables on the shared beat, taken from no song: who = 0..3 for the band (they trade lines, then join in), 4 = always singing.
float syllable(float beat, int who, float s) {
	float ph = mod(floor(beat / 8.0), 4.0); bool on = who > 3 || ph == 1.0 || ph == 3.0 && who != 3 || ph == 0.0 && who == 1 || ph == 2.0 && who == 0; if (!on) return 0.0;
	float t = beat * 2.0 + (who > 3 ? h1(s) * 0.25 : 0.0), k = floor(t), f = fract(t), q = h1(k * 0.77 + 3.0), hold = h1(floor(k / 4.0) + 9.0) > 0.6 ? 1.0 : 0.0; if (hold > 0.5) { float g = fract(t / 4.0); return 0.85 * smoothstep(0.0, 0.10, g) * smoothstep(1.0, 0.80, g) * (0.92 + 0.08 * sin(beat * 40.0)); }
	return q < 0.18 ? 0.0 : mix(0.35, 1.0, q) * pow(sin(3.1416 * smoothstep(0.0, 1.0, f)), 0.7);
}
#ifdef PERFORMER
varying flat float jaw;
#endif
const float DROP = 0.0165;
float jaw_down(vec3 q, int id) { float z = LIPS[id]; return smoothstep(z, z - 0.014, q.y) * smoothstep(-0.150, -0.118, q.y) * smoothstep(0.015, 0.065, q.z); }
vec3 to_world(vec3 v, vec3 l, vec3 w) {                              // heads move rigidly, so screen derivatives give their rotation
	vec3 a = dFdx(l) * 1000.0, b = dFdy(l) * 1000.0, A = dFdx(w) * 1000.0, B = dFdy(w) * 1000.0, c = cross(a, b), C = cross(A, B); float k = dot(c, c) + 1e-9;
	return normalize(A * dot(v, cross(b, c)) / k + B * dot(v, cross(c, a)) / k + C * dot(v, c) / k);
}
vec3 draw_face(vec3 skin, vec3 q, float s, vec3 hairc, bool beard_ok, float joy, int id, vec3 lp, vec3 wp, inout vec3 n, out float wet) {   // q: x side, y up, z out of the face, metres from head centre
	vec3 q0 = q; float gape = 0.0, deep = 0.0, lid = 0.0;
	{ float t = TIME * 0.31 + h1(s + 41.0) * 9.0 + (id > 15 ? float(id) * 0.37 : 0.0), g = fract(t); lid = smoothstep(0.0, 0.018, g) * smoothstep(0.060, 0.030, g); if (h1(floor(t) + s) > 0.7) lid = max(lid, smoothstep(0.09, 0.108, g) * smoothstep(0.15, 0.12, g)); }
#ifdef PERFORMER
	if (jaw > 0.01 && q.z > 0.02 && q.y < LIPS[id] + 0.001 && q.y > -0.14) {
		float d = jaw * DROP, u = LIPS[id] - q.y, k = smoothstep(0.0, 0.014, u), wdt = mix(0.021, 0.0165, jaw), H = d * sqrt(max(1.0 - pow(abs(q.x) / wdt, 2.6), 0.0)), w0 = u + d * k, He = mix(H, d * k, k); gape = smoothstep(0.0, 0.0010, H - w0) * smoothstep(0.0004, 0.0016, H); deep = w0 / max(H, 0.001); q.y = LIPS[id] - max(w0 - He, 0.0);
	}
#endif
	wet = 0.0; float an = atan(q.x, q.z + 0.005), v = 1.0 - (q.y + 0.150) / 0.270; vec2 t = vec2(an / 4.10 + 0.5, v); float w = smoothstep(2.0, 1.75, abs(an)) * smoothstep(1.0, 0.90, v) * smoothstep(0.0, 0.06, v);
	bool own = id > 15; int k4 = id - 16; vec2 cell = own ? vec2(float(k4 % 2), float(k4 / 2)) : vec2(float(id % 4), float(id / 4)), uv = (clamp(t, 0.003, 0.997) + cell) * (own ? 0.5 : 0.25), gx = clamp(vec2(dFdx(q.x), dFdx(q.y)) * 3.0, -0.05, 0.05), gy = clamp(vec2(dFdy(q.x), dFdy(q.y)) * 3.0, -0.05, 0.05);
	vec3 r, f, d0; if (own) { r = textureGrad(band_relief, uv, gx * 0.6, gy * 0.6).rgb; f = textureGrad(band_marks, uv, gx * 0.6, gy * 0.6).rgb; d0 = textureGrad(band_skin, uv, gx * 0.6, gy * 0.6).rgb; } else { r = textureGrad(face_relief, uv, gx * 0.3, gy * 0.3).rgb; f = textureGrad(face_marks, uv, gx * 0.3, gy * 0.3).rgb; d0 = textureGrad(face_skin, uv, gx * 0.3, gy * 0.3).rgb; } d0 = pow(d0, vec3(2.2)) * 2.0; d0 = mix(vec3(1.0), d0, own ? 1.0 : 0.72) * 1.06; float x = abs(q.x), a = fwidth(q.x) + fwidth(q.y) + 0.0003;
	vec3 nl = vec3(r.r * 2.0 - 1.0, r.g * 2.0 - 1.0, 0.0); nl.z = -sqrt(max(1.0 - dot(nl.xy, nl.xy), 0.0)); vec3 nw = to_world(nl, lp, wp); if (nw.x == nw.x) n = normalize(mix(n, nw, w * 0.95 * smoothstep(1.45, 1.0, abs(an))));
	vec3 c = skin * mix(vec3(1.0), d0, w); float mouth = smoothstep(0.040, 0.030, x) * smoothstep(-0.088, -0.078, q.y) * smoothstep(-0.026, -0.034, q.y), lip = mouth * smoothstep(1.10, 1.32, d0.r / max(d0.g, 0.02)); if (!beard_ok) c = mix(c, c * mix(vec3(1.0), vec3(1.05, 0.50, 0.55), h1(s + 23.0)), lip * 0.8);
	float b = h1(s + 21.0);
	if (beard_ok && b > 0.42) {
		float g = sin(q.x * 900.0 + q.y * 300.0) * sin(q.y * 1100.0 + q.x * 200.0) * 0.003, top = -0.050 + 0.62 * max(x - 0.028, 0.0) + 0.16 * smoothstep(0.075, 0.095, x), hs = h1(floor(q.x * 1300.0 + sin(q.y * 240.0) * 1.5) + floor(q.y * 210.0) * 7.0);
		float m = smoothstep(0.007, -0.006, q.y - top + g) * smoothstep(-0.128, -0.100, q.y + 0.25 * max(0.05 - q.z, 0.0)) * smoothstep(-0.030, 0.010, q.z) * (1.0 - lip) * (1.0 - f.b) * smoothstep(0.10, 0.35, r.b); m *= mix(1.0, 0.35, smoothstep(0.010, 0.004, abs(q.y + 0.086)) * smoothstep(0.012, 0.005, x) * 0.0); bool full = b > 0.72; if (b > 0.93) m *= smoothstep(-0.052, -0.046, q.y) + smoothstep(0.024, 0.016, x) * smoothstep(-0.070, -0.080, q.y); c = mix(c, hairc * (0.45 + 1.0 * hs), m * (full ? 0.72 + 0.26 * hs : 0.16 + 0.30 * hs)); if (full) n = normalize(n + (hs - 0.5) * 0.5 * m * vec3(0.0, 1.0, 0.0));
	}
	float root = smoothstep(0.075, 0.100, q.y + 0.55 * max(0.062 - q.z, 0.0) * step(0.0, q.y) + 0.004 * sin(q.x * 500.0)) * smoothstep(0.0, 0.03, q.y); c = mix(c, hairc * 0.6, root * 0.70);                // scalp shows darker at the roots, so hairlines are not cut with a knife
	if (own) { c = skin * mix(vec3(1.0), d0, w); vec3 hc = k4 == 1 ? vec3(0.30, 0.165, 0.085) : k4 == 2 ? vec3(0.16) : vec3(0.050, 0.032, 0.022); if (k4 > 0) c = mix(c, hc, smoothstep(0.086, 0.100, q.y)); }     // scalp under the crown
	c = mix(c, hairc * 0.45, f.r * w * 0.88); wet = lip * 0.16;
	vec3 e = q.y > -0.02 ? vec3(0.34, 0.31, 0.29) * (0.45 + 0.55 * smoothstep(0.10, 0.45, skin.r)) : vec3(0.52, 0.48, 0.41); float near = clamp(0.005 / a, 0.0, 1.0);
	if (q.y > -0.02) { float gz = h1(floor(TIME * 0.7 + s * 5.0) + float(id)) - 0.5, side_ = q.x + (q.x > 0.0 ? -0.0315 : 0.0315) - gz * 0.0030, dy = q.y - 0.0068; float d = length(vec2(side_, dy)); e = mix(e, e * vec3(1.0, 0.70, 0.62), smoothstep(0.007, 0.014, abs(x - 0.0315))); vec3 ic = h1(s + 5.0) > 0.72 ? vec3(0.07, 0.12, 0.17) : h1(s + 5.0) > 0.52 ? vec3(0.10, 0.11, 0.045) : vec3(0.085, 0.035, 0.015); if (id == 2 || id == 3 || id == 4 || id == 5 || id == 11 || id == 12 || id > 13) ic = vec3(0.055, 0.022, 0.010); float fib = 0.75 + 0.5 * h1(floor(atan(dy, side_) * 14.0)); e = mix(e, ic * fib * (0.45 + 0.9 * (1.0 - smoothstep(0.003, 0.0062, d))), near * (1.0 - smoothstep(0.0056 - a, 0.0062 + a, d))); e = mix(e, vec3(0.006), near * (1.0 - smoothstep(0.0024 - a, 0.0028 + a, d))); e *= 0.55 + 0.45 * smoothstep(0.0115, 0.006, q.y); e = mix(e, vec3(0.9), near * (1.0 - smoothstep(0.0006, 0.0010 + a, length(vec2(side_ - 0.0018, dy - 0.0024))))); wet = mix(wet, -0.11, f.b * w); }
	if (q.y > -0.02) { float edge = q.y - (0.0160 - 0.0185 * lid); float shut = smoothstep(-0.0006, 0.0006, edge) * step(0.02, lid); e = mix(e, skin * vec3(0.80, 0.70, 0.66), shut); e = mix(e, vec3(0.02), smoothstep(0.0011, 0.0003, abs(edge)) * step(0.02, lid)); near = mix(near, 1.0, shut); }
	c = mix(c, e * mix(0.42, 1.0, near), f.b * w); c = mix(c, vec3(0.012, 0.008, 0.006), f.g * w * (beard_ok ? 0.55 : 0.85)); c *= mix(1.0, mix(r.b, sqrt(r.b), 0.6), w * smoothstep(1.5, 1.2, abs(an)));
	if (gape > 0.0) { vec3 in_ = mix(vec3(0.10, 0.018, 0.014), vec3(0.020, 0.004, 0.004), smoothstep(0.1, 0.6, deep)); float tth = smoothstep(0.0050, 0.0042, LIPS[id] - q0.y + deep * 0.0008) * smoothstep(0.0165, 0.0145, x); in_ = mix(in_, vec3(0.62, 0.58, 0.50) * (0.88 + 0.12 * smoothstep(0.0, 0.12, abs(fract(x / 0.0074 + 0.5) - 0.5))) * smoothstep(0.020, 0.004, x), tth * step(deep, 0.62)); in_ = mix(in_, vec3(0.30, 0.075, 0.065), smoothstep(0.70, 0.86, deep) * smoothstep(0.0135, 0.0095, x)); c = mix(c, in_, gape); n = normalize(mix(n, vec3(0.0, 0.0, 1.0), 0.0)); wet = mix(wet, 0.02, gape); }
#ifndef PERFORMER
	if (h1(s + 31.0) > 0.84 && q.z > 0.02) { vec2 e2 = vec2(x - 0.0325, q.y - 0.005); float g = abs(length(e2 / vec2(1.0, 0.84)) - 0.0215); g = min(g, max(abs(q.y - 0.011), x - 0.012)); c = mix(c, vec3(0.03), smoothstep(0.0013 + a, 0.0008, g)); }
#endif
	return c;
}
