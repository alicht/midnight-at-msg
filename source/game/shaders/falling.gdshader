shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
// Balloons and confetti fall on the GPU: position is a pure function of show time, so nothing is simulated on the CPU.
global uniform float show_t;
uniform float release = 1e6; uniform float speed = 1.7; uniform float spread = 5.0; uniform bool confetti = false; uniform bool visible_before = false; uniform bool ribbon = false;
varying vec3 wp; varying vec3 wn; varying vec3 col;
float ground(vec2 p) {                                               // same bowl profile as arena.gd, plus head height
	float r = length(p); vec2 d = abs(p) / max(r, 0.01); float ri = pow(pow(d.x / 15.5, 5.0) + pow(d.y / 32.5, 5.0), -0.2); float t = (r - ri) / (60.0 - ri);
	if (t < 0.0) return 1.9; if (t < 0.42) return 3.2 + 7.7 * clamp((t - 0.02) / 0.38, 0.0, 1.0); return 14.0 + 10.0 * clamp((t - 0.45) / 0.35, 0.0, 1.0);
}
mat3 rot(vec3 e) { float a=cos(e.x),b=sin(e.x),c=cos(e.y),d=sin(e.y); return mat3(vec3(c,0,-d),vec3(0,1,0),vec3(d,0,c)) * mat3(vec3(1,0,0),vec3(0,a,b),vec3(0,-b,a)); }
void vertex() {
	vec4 s = INSTANCE_CUSTOM; float t = max(show_t - release - s.b * (confetti ? 6.0 : 4.0), 0.0); bool go = show_t > release + s.b * (confetti ? 6.0 : 4.0);
	mat3 m = mat3(MODEL_MATRIX); vec3 o = MODEL_MATRIX[3].xyz; float sp = speed * (0.75 + 0.5 * s.a), settle = min(t * 0.25, 1.0);
	o.xz += (s.rg - 0.5) * 2.0 * spread * (1.0 - exp(-t * 0.35)); o.x += sin(t * 0.9 + s.a * 30.0) * 0.5 * settle; o.z += cos(t * 0.7 + s.r * 30.0) * 0.5 * settle;
	float g = ground(o.xz); float tf = (o.y - g) / sp; float vis = (go || visible_before) ? 1.0 : 0.0;
	if (t < tf) o.y -= sp * t;
	else if (confetti) { o.y = g - (t - tf) * 0.8; vis *= step(t - tf, 1.6); }
	else { float q = t - tf; o.y = g + abs(sin(q * 1.35 + s.a * 6.0) - sin(s.a * 6.0) * exp(-q * 3.0)) * (0.7 + 1.5 * s.r); }   // batted back up by the crowd
	mat3 r = go ? rot(vec3(t * (confetti ? 5.0 : 0.9) + s.a * 6.0, t * (0.7 + s.g) + s.r * 6.0, 0.0) * settle) : mat3(1.0);
	if (ribbon) { r = mat3(vec3(cos(t * 0.5 + s.a * 6.0), 0.0, sin(t * 0.5 + s.a * 6.0)), vec3(0.0, 1.0, 0.0), vec3(-sin(t * 0.5 + s.a * 6.0), 0.0, cos(t * 0.5 + s.a * 6.0))); m = mat3(1.0); }
	if (!confetti) vis *= smoothstep(0.9, 3.0, distance(o, CAMERA_POSITION_WORLD));   // never fill the lens
	wp = o + r * (m * VERTEX) * vis; wn = r * normalize(m * NORMAL); col = COLOR.rgb; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() {
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (!FRONT_FACING) n = -n; vec3 l = arena_light(wp, n, TIME);
	float spec = confetti ? 0.0 : pow(max(dot(n, normalize(v + normalize(vec3(0.0, 14.0, -18.0) - wp))), 0.0), 60.0) * stage_power;
	float thru = confetti ? 0.5 : 0.25; ALBEDO = haze(col * (l * 1.6 + thru * stage_power) + spec * 0.8, length(CAMERA_POSITION_WORLD - wp), wp);
}
