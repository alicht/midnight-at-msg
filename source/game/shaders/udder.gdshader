shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
// 1997 projection sphere: milky fabric with liquid light, fried eggs, udder balls and olives crawling over it. The pictures are drawn from written accounts; no still of them was found.
global uniform float show_t; uniform float t0 = 0.0; varying vec3 lp; varying vec3 wp; varying vec3 wn;
void vertex() { lp = normalize(VERTEX); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
float hs(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
vec3 item(vec2 q, float kind, float s, out float m) {                // q in -1..1; returns colour, m = coverage
	float r = length(q), an = atan(q.y, q.x); vec3 c = vec3(0.0); m = 0.0;
	if (kind < 0.5) { float e = 0.72 + 0.10 * sin(an * 3.0 + s * 20.0 + show_t * 0.8) + 0.06 * sin(an * 5.0 - s * 9.0); m = smoothstep(e, e - 0.05, r); vec2 y = q - vec2(0.10, 0.06); float ry = length(y); c = vec3(0.96, 0.95, 0.90) * (0.82 + 0.18 * smoothstep(e, e * 0.6, r)); c = mix(c, vec3(1.0, 0.60, 0.04) * (1.15 - 0.6 * ry), smoothstep(0.33, 0.29, ry)); c += vec3(0.9) * smoothstep(0.09, 0.02, length(y - vec2(-0.10, 0.12))); }
	else if (kind < 1.5) { vec2 b = q * vec2(1.0, 1.08) - vec2(0.0, 0.14); float rb = length(b); m = smoothstep(0.62, 0.59, rb); c = mix(vec3(0.98, 0.62, 0.66), vec3(0.80, 0.30, 0.42), rb * 1.3); for (int i = 0; i < 4; i++) { float x = (float(i) - 1.5) * 0.24, y0 = -0.42 - 0.02 * abs(float(i) - 1.5) * -2.0 + 0.03 * sin(show_t * 3.0 + float(i)); vec2 d = (q - vec2(x, y0)) / vec2(0.085, 0.24); float t = smoothstep(1.0, 0.85, length(d)); c = mix(c, vec3(0.92, 0.42, 0.50) * (1.0 - 0.3 * abs(d.x)), t); m = max(m, t); } c += vec3(0.5) * smoothstep(0.16, 0.0, length(b - vec2(-0.22, 0.24))); }
	else { float o = length(q * vec2(0.82, 1.05)); m = smoothstep(0.60, 0.57, o); c = mix(vec3(0.46, 0.58, 0.12), vec3(0.20, 0.30, 0.04), o * 1.5); vec2 p = q - vec2(0.26, 0.04); float rp = length(p); c = mix(c, vec3(0.90, 0.12, 0.05), smoothstep(0.20, 0.17, rp)); c = mix(c, vec3(0.10, 0.14, 0.02), smoothstep(0.03, 0.0, abs(rp - 0.20))); c += vec3(0.55) * smoothstep(0.14, 0.0, length(q - vec2(-0.22, 0.24))); }
	return c;
}
void fragment() {
	float t = show_t - t0; vec3 d = lp; float spin = t * 0.10; d.xz = mat2(vec2(cos(spin), sin(spin)), vec2(-sin(spin), cos(spin))) * d.xz; float polar = acos(clamp(-d.y, -1.0, 1.0)), az = atan(d.z, d.x);
	float n = sin(d.x * 5.0 + t * 0.5 + sin(d.z * 4.0 - t * 0.4) * 2.0) * sin(d.z * 5.0 + t * 0.3 + sin(d.y * 5.0 + t * 0.6) * 2.0); vec3 liq = 0.5 + 0.5 * cos(vec3(0.0, 2.0, 4.2) + n * 2.6 + t * 0.35); vec3 fab = vec3(0.66, 0.60, 0.86); float show = smoothstep(1.5, 4.0, t); vec3 c = mix(fab * 0.35, mix(fab, liq, 0.34), show);
	float ring = polar < 0.52 ? 0.0 : polar < 1.02 ? 1.0 : 2.0, cnt = ring < 0.5 ? 1.0 : ring < 1.5 ? 6.0 : 10.0, a = (az / 6.283 + 0.5 + t * 0.012 * (ring - 0.8)) * cnt, id = ring < 0.5 ? 0.0 : floor(a); vec2 q = ring < 0.5 ? d.xz / 0.47 : vec2(fract(a) * 2.0 - 1.0, (polar - (ring < 1.5 ? 0.78 : 1.29)) / 0.25); if (ring > 0.5) q.x *= clamp(6.283 / cnt * 0.5 * sin(polar) / 0.25, 0.7, 1.4); 
	float scene = floor(t / 6.0), s = hs(vec2(id, ring + scene)), kind = t < 11.0 ? 0.0 : t < 16.0 ? 1.0 : t < 20.0 ? 2.0 : floor(hs(vec2(id + 3.0, ring)) * 2.99); float wob = 0.12 * sin(t * 1.3 + s * 20.0); q = mat2(vec2(cos(wob), sin(wob)), vec2(-sin(wob), cos(wob))) * q * (1.02 + 0.10 * sin(t * 2.0 + s * 9.0)); float m; vec3 k = item(q, kind, s, m); m *= smoothstep(4.0, 6.0, t); float cut = 1.0 - smoothstep(0.0, 0.35, min(min(abs(t - 11.0), abs(t - 16.0)), abs(t - 20.0))); m *= 1.0 - cut; c = mix(c * (1.0 - 0.25 * m), k * 1.05, m);
	vec3 nn = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); float edge = abs(dot(nn, v)), low = smoothstep(0.35, -0.9, lp.y); c *= (0.55 + 0.55 * low) * (0.65 + 0.35 * edge); float seam = smoothstep(0.985, 1.0, abs(sin(atan(lp.z, lp.x) * 9.0))); c *= 1.0 - 0.10 * seam; if (!FRONT_FACING) c *= 0.5;
	ALBEDO = haze(c * mix(0.35, 1.0, show), length(CAMERA_POSITION_WORLD - wp), wp); ALPHA = 0.97;
}
