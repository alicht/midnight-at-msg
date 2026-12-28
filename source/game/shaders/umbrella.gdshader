shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
varying vec3 wp; varying vec3 wn; varying vec4 cs; varying vec3 lp;
// Sixteen lit umbrellas. UV.x runs 0-8 round the ribs, UV.y 0 at the tip to 1 at the hem; COLOR.r tells canopy (1), stick (.5) and lamp (0). INSTANCE_CUSTOM = light color, brightness.
void vertex() { cs = INSTANCE_CUSTOM; lp = VERTEX; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0); }
void fragment() {
	vec3 n = normalize(wn), d = CAMERA_POSITION_WORLD - wp; float dist = length(d); if (dot(n, d) < 0.0) n = -n; vec3 l = arena_light(wp, n, TIME); vec3 o; float k = COLOR.r;
	if (k > 0.75) { float u = UV.y, f = abs(fract(UV.x) - 0.5) * 2.0; vec3 g = mix(vec3(1.0), cs.rgb, 0.35 + 0.65 * smoothstep(0.0, 0.6, u)); o = vec3(0.62, 0.62, 0.66) * min(l, vec3(0.5)) * 0.45 + g * cs.a * (0.95 + 0.60 * exp(-u * u * 7.0)) * (1.0 + 0.5 * smoothstep(8.0, 22.0, dist)) * (0.90 + 0.10 * cos(f * 3.0)); o *= 1.0 - 0.38 * smoothstep(0.95, 0.985, f) - 0.25 * smoothstep(0.965, 0.98, u); }
	else if (k > 0.25) o = vec3(0.70, 0.70, 0.74) * (l * 0.8 + cs.rgb * cs.a * 0.55 * smoothstep(0.0, 0.9, lp.y));
	else o = vec3(0.5) * l + (cs.rgb * 0.4 + 0.9) * cs.a * 1.3;
	ALBEDO = haze(o, dist * 0.5, wp);
}
