shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
uniform bool donut = false; uniform float dist = 0.0; varying vec3 wp; varying vec3 wn; varying vec3 lp; varying float tag;
void vertex() { vec3 v = VERTEX, n = NORMAL; tag = UV.x; if (tag > 0.5 && tag < 2.5) { vec2 c = vec2(0.235, tag < 1.5 ? -0.80 : 0.80); float a = -dist / 0.235, k = cos(a), s = sin(a); vec2 q = v.yz - c; v.yz = c + vec2(q.x * k - q.y * s, q.x * s + q.y * k); n.yz = vec2(n.y * k - n.z * s, n.y * s + n.z * k); }
	lp = VERTEX; wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * n); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() {
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (dot(n, v) < 0.0) n = -n; vec3 c = COLOR.rgb; float gloss = tag > 2.5 ? 1.0 : 0.25;
	if (donut) {                                                      // Fishman's cart: donuts on the hood, a lime roof with a fringe
		if (tag > 2.5 && tag < 4.5 && lp.z < -0.50 && lp.y > 0.50) { vec2 q = lp.xz * vec2(1.0, 1.12) * 5.2; q.x += 0.5 * mod(floor(q.y), 2.0); float r = length(fract(q) - 0.5); c = r < 0.41 && r > 0.17 ? vec3(0.42, 0.95, 0.04) : vec3(0.004, 0.030, 0.008); }
		else if (tag > 4.5 && tag < 5.5) c = vec3(0.45, 0.95, 0.08) * (0.88 + 0.12 * sin(lp.x * 16.0)); }
	vec3 key = normalize(vec3(0.15, 0.55, 1.0)); vec3 l = arena_light(wp, n, TIME) * 1.1 + vec3(0.86, 1.0, 0.88) * (0.22 + 1.0 * max(dot(n, key), 0.0)) * (0.25 + 0.75 * stage_power);
	l = min(l, vec3(1.25, 1.25, 1.30)); vec3 o = c * l; vec3 h = normalize(v + normalize(vec3(2.0, 14.0, -14.0) - wp)), h2 = normalize(v + key); float fr = pow(1.0 - max(dot(n, v), 0.0), 4.0); vec3 rf = reflect(-v, n); float band = smoothstep(0.55, 0.9, sin(rf.x * 7.0 + 1.0) * sin(rf.y * 5.0 + 1.5));   // rows of show lights mirrored in the paint
	o += (stage_col.rgb * (pow(max(dot(n, h), 0.0), 70.0) * 1.6 + band * 0.10 * step(0.0, rf.y)) + vec3(1.0) * pow(max(dot(n, h2), 0.0), 60.0) * 0.7 + stage_col.rgb * fr * 0.35) * stage_power * gloss; if (tag > 5.5) o = vec3(2.2, 2.1, 1.7) * smoothstep(0.1, 0.4, stage_power);
	ALBEDO = haze(o, length(CAMERA_POSITION_WORLD - wp), wp);
}
