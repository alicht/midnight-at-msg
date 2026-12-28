shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; uniform float t0 = 0.0; uniform float len = 5.0; uniform float power = 0.0; uniform float party_look = 0.0; varying vec3 wp; varying vec3 wn;
// The upper half: eight stretched panels with video thrown on them from all round. Six looks drawn from the stills; sand sinks in each one.
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); i.x = mod(i.x, 512.0); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p) { return ns(p) * 0.55 + ns(p * 2.1 + 7.0) * 0.28 + ns(p * 4.3 + 3.0) * 0.17; }
float bits(vec2 p, float sz, float amt, out float id) { vec2 i = floor(p), f = fract(p) - 0.5; id = h2(i + 3.0); if (h2(i) > amt) return 0.0; float a = id * 6.28 + show_t * (id - 0.5) * 1.6, c = cos(a), s = sin(a); f = vec2(f.x * c - f.y * s, f.x * s + f.y * c); vec2 q = abs(f) / (vec2(0.36, 0.06 + 0.20 * h2(i + 9.0)) * sz); return step(max(q.x, q.y), 1.0); }
vec3 scene(int k, vec2 p, float lv, float t) {                       // p.x runs 0-8 round the panels, p.y 0 at the waist to 1 at the rim; lv = sand level
	float id, dune = lv + (fb(vec2(p.x * 1.1 + t * 0.10, 2.0)) - 0.5) * 0.16, up = (p.y - lv) / max(1.0 - lv, 0.1); vec3 c; bool sand = p.y < dune; float w = fb(vec2(p.x * 1.2 + t * 0.05, p.y * 3.0 - t * 0.02));
	if (k == 0) {                                                    // violet sky, cyan splinters, layered peach desert
		c = mix(vec3(0.42, 0.20, 0.72), vec3(0.09, 0.05, 0.42), up); float b = bits(vec2(p.x * 1.5 + t * 0.06, p.y * 4.0 + t * 0.10), 1.15, 0.52, id); c = mix(c, id > 0.4 ? vec3(0.10, 0.85, 0.95) : vec3(0.35, 0.45, 0.95), b);
		if (sand) { float y = p.y * 11.0 + w * 4.0; c = mix(vec3(1.0, 0.52, 0.26), vec3(0.98, 0.70, 0.52), smoothstep(0.2, 0.8, fract(y))); c = mix(c, vec3(0.80, 0.22, 0.22), smoothstep(0.86, 0.97, fract(y)) * 0.8); c *= 0.85 + 0.4 * smoothstep(0.3, 0.0, p.y); }
	} else if (k == 1) {                                             // blue cloud, red slabs, green contour hills
		c = mix(vec3(0.10, 0.45, 0.50), vec3(0.04, 0.06, 0.26), up); c += vec3(0.05, 0.50, 0.55) * smoothstep(0.52, 0.66, fb(vec2(p.x * 1.6 - t * 0.08, p.y * 4.0))); float b = bits(vec2(p.x * 0.9 - t * 0.05, p.y * 3.4 + t * 0.12), 1.15, 0.42, id); c = mix(c, vec3(1.0, 0.12, 0.22), b);
		if (sand) { float y = fract(p.y * 20.0 + sin(p.x * 3.0 + sin(p.x * 1.7 + p.y * 9.0) * 2.0) * 1.6 + t * 0.2); c = mix(vec3(0.05, 0.88, 0.42), vec3(0.01, 0.26, 0.16), smoothstep(0.62, 0.78, y) * smoothstep(1.0, 0.9, y)); }
	} else if (k == 2) {                                             // paint: teal, yellow and magenta flames over purple
		float a = fb(vec2(p.x * 1.5, p.y * 3.4 - t * 0.35)), b = fb(vec2(p.x * 2.2 + 9.0, p.y * 6.0 + t * 0.25)); c = mix(vec3(0.03, 0.42, 0.50), vec3(0.22, 0.05, 0.55), smoothstep(0.42, 0.46, a)); if (b > 0.55) c = vec3(0.95, 0.06, 0.38); if (b > 0.63) c = vec3(1.0, 0.86, 0.16);
		if (sand) { c = mix(vec3(0.36, 0.06, 0.72), vec3(0.95, 0.10, 0.62), smoothstep(0.55, 0.60, w)); c = mix(c, vec3(0.16, 0.22, 0.90), smoothstep(0.60, 0.40, w) * 0.6); }
	} else if (k == 3) {                                             // pink evening with turquoise cloud and white birds of paper
		c = mix(vec3(0.95, 0.52, 0.72), vec3(0.40, 0.34, 0.86), up); c = mix(c, vec3(0.20, 0.78, 0.82), smoothstep(0.54, 0.62, fb(vec2(p.x * 1.3 + t * 0.12, p.y * 5.0)))); float b = bits(vec2(p.x * 1.8 + t * 0.2, p.y * 5.0), 0.9, 0.28, id); c = mix(c, vec3(1.0), b * 0.9);
		if (sand) c = mix(vec3(0.72, 0.52, 0.95), vec3(0.98, 0.72, 0.80), smoothstep(0.4, 0.6, fract(p.y * 7.0 + w * 3.0)));
	} else if (k == 4) {                                             // amber strata slipping down
		float y = fract(p.y * 8.0 + w * 2.2 + t * 0.35); c = mix(vec3(0.30, 0.10, 0.04), vec3(1.0, 0.60, 0.14), smoothstep(0.55, 0.7, y) * smoothstep(1.0, 0.86, y)); c += vec3(0.20, 0.10, 0.06); if (sand) c = mix(vec3(1.0, 0.50, 0.14), vec3(1.0, 0.76, 0.36), smoothstep(0.3, 0.7, w));
	} else {                                                         // midnight: a cone full of balloons
		c = vec3(0.62, 0.68, 0.74) * (0.7 + 0.5 * w); vec2 q = vec2(p.x * 3.2, p.y * 9.0 - t * 0.7), i = floor(q); vec2 f = fract(q) - 0.5 - (vec2(h2(i + 1.0), h2(i + 2.0)) - 0.5) * 0.4; float r = h2(i + 5.0); if (length(f) < 0.32 && r < 0.72) c = (r < 0.24 ? vec3(0.95, 0.12, 0.10) : r < 0.48 ? vec3(1.0, 0.78, 0.08) : vec3(0.30, 0.80, 0.16)) * (1.1 - length(f + 0.12));
	}
	return c;
}
void fragment() {
	float x = UV.x, v = UV.y, f = abs(fract(x) - 0.5) * 2.0, t = show_t - t0; float s = clamp(t / len, 0.0, 4.999), u = fract(s); int k = int(s); vec2 p = vec2(x, v);
	vec3 a; if (party_look > 0.5) a = scene(5, p, 0.0, show_t); else { a = scene(k, p, mix(0.66, 0.30, u), t); float m = smoothstep(0.86, 1.0, u); if (m > 0.0 && k < 4) a = mix(a, scene(k + 1, p, 0.66, t), m); if (t < 0.0) a = vec3(0.42, 0.46, 0.55); }
	vec3 n = normalize(wn); vec3 d = normalize(CAMERA_POSITION_WORLD - wp); float face = abs(dot(n, d)); a *= 0.62 + 0.5 * face; a *= FRONT_FACING ? 1.0 : 0.45;      // brightest where a panel faces you
	float pleat = 0.5 + 0.5 * sin(x * 75.0), edge = smoothstep(0.90, 1.0, v) + smoothstep(0.10, 0.0, v); a = mix(a, vec3(0.55, 0.56, 0.62) * (0.35 + 0.8 * pleat) * (0.4 + dot(a, vec3(0.33))), edge * 0.75);     // gathered cloth at both ends
	float rib = smoothstep(0.93, 0.965, f); a = mix(a, vec3(0.70, 0.74, 0.82) * (0.25 + dot(a, vec3(0.4))), rib * 0.85); a *= 1.0 - 0.45 * smoothstep(0.86, 0.93, f) * (1.0 - rib);
	vec3 off = vec3(0.60, 0.60, 0.62) * (0.85 + 0.15 * pleat * edge) * arena_light(wp, FRONT_FACING ? n : -n, TIME) * 0.7; ALBEDO = haze(off + a * power * 1.12, length(CAMERA_POSITION_WORLD - wp) * 0.45, wp);
}
