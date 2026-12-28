// The band playing: 1 guitar, 2 bass, 3 drums, 4 keys. Each wrist follows a target on the instrument, shoulder and elbow bend to reach it (two-bone solve).
// One shared beat, generic parts: nothing here is taken from a real song. Joints and targets come from tools/people.py and tools/gear.py; tools/play_check.py repeats the sums.
// Rest joints (shoulder, elbow, wrist) by instrument, right arm then left
const vec3 PS = vec3(0.183, 1.368, 0.030);
const vec3 PE[8] = vec3[](vec3(0.311, 1.228, -0.105), vec3(-0.301, 1.169, 0.037), vec3(0.317, 1.229, -0.102), vec3(-0.308, 1.172, 0.035), vec3(0.283, 1.178, -0.062), vec3(-0.283, 1.194, -0.092), vec3(0.237, 1.168, -0.066), vec3(-0.237, 1.168, -0.066));
const vec3 PW[8] = vec3[](vec3(0.192, 1.073, -0.247), vec3(-0.271, 1.129, -0.199), vec3(0.220, 1.058, -0.244), vec3(-0.331, 1.160, -0.206), vec3(0.208, 1.198, -0.293), vec3(-0.179, 1.300, -0.286), vec3(0.181, 1.107, -0.291), vec3(-0.181, 1.107, -0.291));
const vec3 NECK = vec3(-0.885, 0.451, -0.119); const vec3 ACROSS = vec3(0.439, 0.891, 0.111);      // toward the headstock; across the strings
const float BAR_STRUM[8] = float[](0.012, 0.045, 0.014, 0.050, 0.012, 0.012, 0.048, 0.030);
const float FRET[16] = float[](0.0, 0.0, -0.05, 0.05, 0.10, 0.10, 0.03, -0.03, -0.08, -0.05, 0.0, 0.06, 0.12, 0.06, 0.02, -0.04);
const float CHORD[16] = float[](0.0, 0.03, -0.05, -0.05, 0.05, 0.02, 0.0, -0.07, 0.0, 0.05, 0.05, -0.02, -0.06, -0.03, 0.02, 0.04);
// Drum heads as the stick tips meet them: 0 snare, 1-4 rack toms from the drummer's left, 5 floor tom, 6 ride cymbal; and how far the stick slopes down
const vec3 PAD[7] = vec3[](vec3(-0.060, 1.145, -0.478), vec3(-0.424, 1.257, -0.689), vec3(-0.155, 1.273, -0.771), vec3(0.126, 1.290, -0.759), vec3(0.410, 1.307, -0.653), vec3(0.641, 0.988, -0.380), vec3(0.891, 1.476, -0.289));
const float SLOPE[7] = float[](0.28, 0.15, 0.15, 0.15, 0.15, 0.28, -0.10);
const int FILLR[8] = int[](6, 6, 6, 6, 0, 3, 4, 5); const int FILLL[8] = int[](0, 0, 0, 0, 0, 1, 2, 3);
int pad_of(float k, bool right) { int e = int(mod(k, 8.0)); bool fill = mod(floor(k / 8.0), 4.0) > 2.5; return right ? (fill ? FILLR[e] : 6) : (fill ? FILLL[e] : 0); }
float lift_of(float k, bool right) { float e = mod(k, 4.0); bool fill = mod(floor(k / 8.0), 4.0) > 2.5 && mod(k, 8.0) > 3.5; return fill ? 0.17 : right ? (mod(k, 2.0) < 0.5 ? 0.10 : 0.07) : (e > 0.5 && e < 1.5 ? 0.22 : 0.05); }      // the backbeat is lifted for
mat3 turn_to(vec3 a, vec3 b) { vec3 v = cross(a, b); float c = dot(a, b), k = 1.0 / max(1.0 + c, 0.02); return mat3(vec3(v.x*v.x*k+c, v.y*v.x*k+v.z, v.z*v.x*k-v.y), vec3(v.x*v.y*k-v.z, v.y*v.y*k+c, v.z*v.y*k+v.x), vec3(v.x*v.z*k+v.y, v.y*v.z*k-v.x, v.z*v.z*k+c)); }
mat3 spin(vec3 u, float a) { float c = cos(a), s = sin(a), t = 1.0 - c; return mat3(vec3(t*u.x*u.x+c, t*u.x*u.y+s*u.z, t*u.x*u.z-s*u.y), vec3(t*u.x*u.y-s*u.z, t*u.y*u.y+c, t*u.y*u.z+s*u.x), vec3(t*u.x*u.z+s*u.y, t*u.y*u.z-s*u.x, t*u.z*u.z+c)); }
float hop_to(float a, float b, float fr, float len) { return mix(a, b, smoothstep(1.0 - len, 1.0, fr)); }
void play_target(int mode, bool right, float beat, out vec3 W, out mat3 H) {
	int at = (mode - 1) * 2 + (right ? 0 : 1); W = PW[at]; H = mat3(1.0); float s = right ? 1.0 : -1.0, slot = mode == 2 ? beat * 0.5 : beat, k = floor(slot), fr = fract(slot);
	if (mode <= 2) {
		if (right) { float bar = floor(beat / 4.0), A = hop_to(BAR_STRUM[int(mod(bar, 8.0))], BAR_STRUM[int(mod(bar + 1.0, 8.0))], fract(beat / 4.0), 0.10); if (mode == 2) A = 0.009; float q = sin(6.2832 * beat * (A < 0.02 ? 2.0 : 1.0)); W += ACROSS * q * A - NECK * 0.010 * sin(beat * 0.39); H = spin(NECK, -q * A * 4.5); }
		else { float o = hop_to(FRET[int(mod(k, 16.0))], FRET[int(mod(k + 1.0, 16.0))], fr, mode == 2 ? 0.14 : 0.25); W += NECK * (o + 0.0035 * sin(beat * 19.0) * smoothstep(0.2, 0.5, fr)); H = spin(NECK, 0.07 * sin(beat * 6.2832)); }
	} else if (mode == 4) {
		float h = right ? 0.0 : 5.0, o = hop_to(CHORD[int(mod(k + h, 16.0))], CHORD[int(mod(k + h + 1.0, 16.0))], fr, 0.30), run = right ? sin(beat * 1.5708) * smoothstep(0.3, 0.9, sin(beat * 0.3927)) * 0.05 : 0.0, e = fract(beat * (right ? 2.0 : 1.0));
		W += vec3(o + run, 0.026 * sin(e * 3.1416) * (right ? 0.7 : 1.0) - 0.004, 0.0); H = spin(vec3(0, 0, 1), 0.10 * sin(beat * (right ? 6.2832 : 3.1416))) * spin(vec3(1, 0, 0), 0.16 * sin(e * 3.1416) - 0.24);
	} else {
		float e8 = beat * 2.0, j = floor(e8), f = fract(e8); int p0 = pad_of(j, right), p1 = pad_of(j + 1.0, right); float m = smoothstep(0.05, 0.90, f), up = lift_of(j + 1.0, right) * sin(3.1416 * pow(f, 1.25)); vec3 S = vec3(s * PS.x, PS.yz), T = mix(PAD[p0], PAD[p1], m), rest = right ? vec3(-0.101, -0.079, -0.391) : vec3(0.096, -0.079, -0.399);
		vec3 d = T - S; d.y = 0.0; d = normalize(normalize(d) - vec3(0.0, mix(SLOPE[p0], SLOPE[p1], m), 0.0)); W = T - d * length(rest) + vec3(0.0, up * 0.40, 0.0); H = turn_to(normalize(rest), normalize(T + vec3(0.0, up, 0.0) - W));      // the tip rises more than the wrist
	}
}
void play_arm(inout vec3 v, inout vec3 n, vec2 uv, int mode, float beat) {        // uv = signed arm weight, forearm weight + hand weight
	bool right = uv.x > 0.0; float s = right ? 1.0 : -1.0, a = min(abs(uv.x), 1.0), fore = min(uv.y, 1.0), hand = clamp(uv.y - 1.0, 0.0, 1.0); int at = (mode - 1) * 2 + (right ? 0 : 1);
	vec3 S = vec3(s * PS.x, PS.yz), Q0 = PE[at], W = PW[at], W2; mat3 H; play_target(mode, right, beat, W2, H); float L1 = length(Q0 - S), L2 = length(W - Q0), D = clamp(length(W2 - S), abs(L1 - L2) + 0.02, L1 + L2 - 0.004); vec3 dir = normalize(W2 - S);
	float x = (L1 * L1 - L2 * L2 + D * D) / (2.0 * D); vec3 pole = vec3(s * 0.55, -1.0, 0.25); pole = normalize(pole - dir * dot(pole, dir)); if (mode != 3) { vec3 q = Q0 - S; pole = normalize(q - dir * dot(q, dir)); }
	vec3 Q2 = S + dir * x + pole * sqrt(max(L1 * L1 - x * x, 0.0)), W3 = S + dir * D; mat3 A = turn_to(normalize(Q0 - S), normalize(Q2 - S)), B = turn_to(normalize(W - Q0), normalize(W3 - Q2));
	if (uv.y > 2.01) {                                                 // fingers of their own: fretting fingers lift and press, keys go down one by one, the picking hand opens and closes a little
		float g = floor(uv.y - 2.0), c = fract(uv.y); c *= c; float t = beat * (mode == 2 ? 2.0 : 4.0) + g * 1.7 + s, j = floor(t), q = h1(j * 1.31 + g * 7.7 + s * 3.0), q1 = h1((j + 1.0) * 1.31 + g * 7.7 + s * 3.0), up = mix(step(0.5, q), step(0.5, q1), smoothstep(0.55, 1.0, fract(t)));
		if (mode == 4) v.y += c * (g < 0.5 ? 0.5 : 1.0) * mix(-0.010, 0.012, up); else if (mode < 3 && !right && g > 0.5) v += normalize(cross(ACROSS, NECK)) * c * up * -0.017 * sign(cross(ACROSS, NECK).z) + NECK * c * 0.006 * (up - 0.5); else if (mode < 3 && right) v += ACROSS * c * 0.007 * sin(beat * 12.566 + g * 0.9) * (mode == 2 && g > 0.5 && g < 2.5 ? 2.2 : 1.0); else if (mode == 3 && g > 0.5) v.y += c * 0.004 * sin(beat * 12.566 + g);
	}
	vec3 p = mix(mix(S + A * (v - S), Q2 + B * (v - Q0), fore), W3 + H * (v - W), hand); v = mix(v, p, a); n = normalize(mix(n, mix(mix(A * n, B * n, fore), H * n, hand), a));
}
