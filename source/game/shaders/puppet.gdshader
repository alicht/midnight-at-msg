shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
global uniform float show_t; uniform int kind = 1; uniform float glow = 0.0;
varying vec3 wp; varying vec3 wn; varying vec3 lp; varying vec2 tag;
// 1 Famous Mockingbird (wings beat in two sections), 2 multibeast (legs swing, neck sways), 3 Jimmy's bed, 4 banner cloth
void vertex() {
	vec3 v = VERTEX, n = NORMAL; tag = UV; lp = VERTEX; float t = show_t;
	if (kind == 1 && abs(UV.x) > 0.28 && UV.y < 0.5) {
		float s = sign(UV.x), q = abs(UV.x) - 0.28, a = 0.16 + 0.50 * sin(t * 3.7), b = 0.55 * sin(t * 3.7 - 1.0), d1 = min(q, 0.75), d2 = q - d1; float ang = a + b * smoothstep(0.6, 0.9, q);
		v.x = s * (0.28 + d1 * cos(a) + d2 * cos(a + b)); v.y += d1 * sin(a) + d2 * sin(a + b); v.z += 0.10 * q * cos(t * 3.7); float c = cos(ang * s), k = sin(ang * s); n = vec3(n.x * c - n.y * k, n.x * k + n.y * c, n.z);
	} else if (kind == 1 && UV.y > 0.5) v.z += 0.06 * sin(t * 1.9) ;
	if (kind == 2) {
		if (UV.x > 0.5 && UV.x < 1.5) { float ph = t * 4.2 + v.z * 2.4 + (v.x > 0.0 ? 3.1416 : 0.0); v.z += sin(ph) * 0.22 * UV.y; v.y += max(cos(ph), 0.0) * 0.10 * UV.y; }
		else if (UV.x > 1.5) { v.x += sin(t * 2.3) * 0.26 * UV.y; v.y += sin(t * 1.7) * 0.10 * UV.y; } else if (UV.y > 0.0) { v.x += sin(t * 0.9 + MODEL_MATRIX[3].z * 0.8) * 0.26 * UV.y * UV.y; v.y += sin(t * 2.1) * 0.06 * UV.y; v.z += sin(t * 1.3 + MODEL_MATRIX[3].z) * 0.14 * UV.y * UV.y; }
		v.y += abs(sin(t * 2.1)) * 0.03;
	}
	if (kind == 4) { float q = UV.x; v.z += sin(q * 6.0 - t * 5.0) * 0.13 * q; v.y += sin(q * 4.0 - t * 4.0) * 0.05 * q; n = normalize(vec3(-cos(q * 6.0 - t * 5.0) * 0.7 * q, 0.0, 1.0)); }
	wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * n); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() {
	vec3 n = normalize(wn), d = CAMERA_POSITION_WORLD - wp; float dist = length(d); vec3 v = d / dist; if (dot(n, v) < 0.0) n = -n; vec3 c = COLOR.rgb;
	if (kind == 1 && tag.y < 0.5 && abs(tag.x) < 0.01 && c.g > 0.5) { float y = fract(lp.z * 2.6 + 0.2), a = atan(lp.x, lp.y) * 1.6; c *= 1.0 - 0.16 * smoothstep(0.045, 0.02, min(y, 1.0 - y)) - 0.12 * smoothstep(0.05, 0.02, abs(fract(a) - 0.5)); }   // seams of the foam panels
	if (kind == 1 && tag.y < 0.5 && lp.z < -0.5 && lp.z > -1.0 && abs(tag.x) < 0.01) { float e = length(vec3(abs(lp.x) - 0.215, lp.y - 0.32, lp.z + 0.80)); if (e < 0.060) c = length(vec2(lp.y - 0.345, lp.z + 0.82)) < 0.013 ? vec3(0.9) : vec3(0.015); else if (e < 0.075) c = vec3(0.45, 0.40, 0.38); }
	if (kind == 2 && c.b > 0.05) c *= 0.74 + 0.36 * abs(sin(lp.x * 61.0 + lp.z * 53.0 + sin(lp.y * 9.0 + lp.z * 5.0) * 2.5));                                       // yarn and rag strips
	if (kind == 3 && tag.y > 0.5) { vec2 q = fract(vec2(lp.x, lp.z + lp.y * 0.8) * 2.3 + vec2(0.5 * floor((lp.z + lp.y * 0.8) * 2.3), 0.0)) - 0.5; c = abs(length(q) - 0.27) < 0.085 ? vec3(0.62, 0.06, 0.06) : vec3(0.12, 0.20, 0.34); }
	if (kind == 4) { if (tag.y > 1.0 - 0.96 * tag.x && tag.x > 0.04) discard; vec2 q = fract(vec2(tag.x * 4.4 + 0.5 * floor(tag.y * 3.6), tag.y * 3.6)) - 0.5; float d4 = length(q); c = d4 < 0.13 ? vec3(0.60, 0.05, 0.10) : abs(d4 - 0.29) < 0.055 ? vec3(0.80, 0.10, 0.04) : vec3(0.90, 0.36, 0.05); if (tag.x < 0.05 || abs(tag.y - 1.0 + 0.96 * tag.x) < 0.05 || tag.y < 0.04) c = vec3(0.60, 0.05, 0.03); }      // three-sided sails, orange with red rings
	float key = max(dot(n, normalize(vec3(0.2, 0.75, 0.9))), 0.0), back = max(dot(n, normalize(vec3(0.0, 0.5, -1.0))), 0.0), rim = pow(1.0 - max(dot(n, v), 0.0), 2.5);
	vec3 l = arena_light(wp, n, TIME) + (vec3(1.0, 0.96, 0.92) * (0.16 + key * 0.62) + stage_col.rgb * (0.10 + back * 0.7 + rim * 0.35)) * glow; ALBEDO = haze(c * l, dist * 0.6, wp);
}
