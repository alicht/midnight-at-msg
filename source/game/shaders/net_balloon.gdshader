shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
// The balloons packed under the roof (nets.gd). Each is one flat square that always faces you and is shaded as a ball, so twenty thousand cost less than one person near the camera.
// Those marked loose (INSTANCE_CUSTOM.a > 0.5) come down at `release`, are batted about by the crowd, and are back up for the next show.
global uniform float show_t;
uniform float release = 1e9;
varying vec3 wp; varying vec3 mid; varying vec3 rt; varying vec3 up; varying vec3 fw; varying vec3 col; varying float hung;
float ground(vec2 p) {                                               // same bowl profile as arena.gd, plus head height
	float r = length(p); vec2 d = abs(p) / max(r, 0.01); float ri = pow(pow(d.x / 15.5, 5.0) + pow(d.y / 32.5, 5.0), -0.2); float t = (r - ri) / (60.0 - ri);
	if (t < 0.0) return 1.9; if (t < 0.42) return 3.2 + 7.7 * clamp((t - 0.02) / 0.38, 0.0, 1.0); return 14.0 + 10.0 * clamp((t - 0.45) / 0.35, 0.0, 1.0);
}
void vertex() {
	vec4 s = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; float size = length(MODEL_MATRIX[0].xyz); hung = 1.0;
	float t = s.a > 0.5 ? max(show_t - release - s.b * 3.5, 0.0) : 0.0;
	if (t > 0.0) {
		hung = 0.0; float sp = 1.7 * (0.75 + 0.6 * s.g), settle = min(t * 0.25, 1.0); o.xz += (s.rg - 0.5) * 9.0 * (1.0 - exp(-t * 0.35)); o.x += sin(t * 0.9 + s.b * 30.0) * 0.5 * settle; o.z += cos(t * 0.7 + s.r * 30.0) * 0.5 * settle;
		float g = ground(o.xz), tf = (o.y - g) / sp;
		if (t < tf) o.y -= sp * t; else { float q = t - tf; o.y = g + abs(sin(q * 1.35 + s.b * 6.0) - sin(s.b * 6.0) * exp(-q * 3.0)) * (0.7 + 1.5 * s.r); }
		size *= smoothstep(0.9, 3.0, distance(o, CAMERA_POSITION_WORLD));
	}
	mid = o; fw = normalize(CAMERA_POSITION_WORLD - o); rt = normalize(cross(vec3(0.0, 1.0, 0.001), fw)); up = cross(fw, rt);
	wp = o + (rt * VERTEX.x + up * VERTEX.y) * size; col = COLOR.rgb; UV = VERTEX.xy; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() {
	float r2 = dot(UV, UV); if (r2 > 1.0) discard;
	vec3 n = normalize(rt * UV.x + up * UV.y + fw * sqrt(1.0 - r2)); vec3 l = arena_light(wp, n, TIME); float under = mix(0.5 - 0.5 * n.y, 0.6 + 0.4 * n.y, 1.0 - hung);
	float spec = pow(max(dot(n, normalize(fw + normalize(vec3(0.0, 6.0, -16.0) - wp))), 0.0), 50.0) * stage_power;
	float edge = pow(1.0 - sqrt(1.0 - r2), 2.0);                    // light through the thin rubber at the rim
	ALBEDO = haze(col * (l * 1.5 + (0.10 + 0.42 * under + 0.25 * edge) * (0.25 + 0.75 * stage_power)) + spec * 0.55, length(CAMERA_POSITION_WORLD - wp), wp);
}
